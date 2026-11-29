--!strict
--[=[
    CombatRuntime: server engine adapter for aircraft shots, collision and health.
    Depends on MatchService, AircraftService, CombatService and workspace geometry.
    Clients supply only bounded target intent; all origins, collision and damage are
    computed on the server. Each round invalidates in-flight shots, effects and budgets.
    stop disconnects every listener and destroys owned replicated state and effects.
]=]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local RateLimit = require(ReplicatedStorage.Shared.RateLimit)
local AircraftService = require(script.Parent.AircraftService)
local MatchService = require(script.Parent.MatchService)
local CombatService = require(script.Parent.CombatService)
local CombatViewRules = require(script.Parent.CombatViewRules)
local DamageRules = require(script.Parent.DamageRules)
local DestructionRuntime = require(script.Parent.DestructionRuntime)
local BalanceSchema = require(game:GetService("ReplicatedStorage").Shared.BalanceSchema)
local BlastGeometry = require(script.Parent.BlastGeometry)
local CombatRuntime = {}
local WeaponSoundRules = require(game:GetService("ReplicatedStorage").Shared.WeaponSoundRules)
local WeaponImpactRules = require(ReplicatedStorage.Shared.WeaponImpactRules)

-- Impact is a server-resolved direct collision observation, never client authority.
-- panelId is nil for terrain/players or unregistered solids. Observers must not
-- mutate colliders; structural changes use the separate end-of-batch owner.
export type Impact = {
    roundId: number,
    shotId: number,
    weapon: string,
    position: Vector3,
    panelId: string?,
    time: number,
    firedAt: number,
}
export type Controller = {
    stop: () -> (),
    resources: () -> { connections: number, projectiles: number, effects: number },
    onImpact: (Impact) -> (),
    -- Synchronizes the round/reset generation and clears nonactive flights.
    maintain: (number) -> (),
    -- Resolves live shells against current cover. Managed frames flush cover
    -- after all gunship and ground collisions have finished.
    advance: (number, number) -> (),
}
type Projectile = {
    shot: CombatService.Shot,
    position: Vector3,
    direction: Vector3,
    remaining: number,
    visual: Part,
    marker: Part,
    awards: DamageRules.Controller,
    initialHit: BasePart?,
    embeddedInCover: boolean?,
}

-- Sweeps the finite shell radius through authoritative query geometry. A zero
-- displacement cannot produce a collision. The caller supplies engine-owned
-- query filters; this synchronous query never mutates the world or yields.
function CombatRuntime.sweep(
    origin: Vector3,
    radius: number,
    displacement: Vector3,
    params: RaycastParams
): RaycastResult?
    if displacement.Magnitude == 0 then
        return nil
    end
    return workspace:Spherecast(origin, radius, displacement, params)
end

-- Spherecast does not report parts already intersecting its starting volume.
-- This exact overlap query uses an owned, invisible spherical probe at the muzzle;
-- solid cover is prioritized over characters if both intersect simultaneously.
-- The caller parents/positions the probe in Workspace and owns its cleanup.
function CombatRuntime.initialOverlap(
    probe: BasePart,
    params: OverlapParams,
    battlefield: Instance
): BasePart?
    local characterHit: BasePart? = nil
    for _, part in workspace:GetPartsInPart(probe, params) do
        if part:IsDescendantOf(battlefield) then
            if part.CanCollide then
                return part
            end
        elseif not characterHit then
            characterHit = part
        end
    end
    return characterHit
end

-- Uses the same actual solid-cover query for splash as for engine acceptance.
-- Both points are world studs. A new hole cannot affect this result until the
-- batch owner flushes residual geometry. No health or geometry writes/yielding.
function CombatRuntime.coverAllows(origin: Vector3, target: Vector3, params: RaycastParams): boolean
    return workspace:Raycast(origin, target - origin, params) == nil
end

-- Starts one engine owner. optional onImpact is called synchronously after resolution;
-- it must not yield or reenter the owner. A valid callback is not a destruction award.
-- Optional monotonic clock and heartbeat are injected boundaries; production defaults
-- use synchronized server seconds and RunService.Heartbeat. Caller owns the signal.
-- GameRuntime sets externallyStepped and owns both steps and final cover flush.
-- Optional emitSound relays cosmetic feedback after accepted fire and impact.
function CombatRuntime.start(
    match: MatchService.Controller,
    aircraft: AircraftService.Controller,
    onImpact: ((Impact) -> ())?,
    clock: (() -> number)?,
    heartbeat: RBXScriptSignal?,
    structure: DestructionRuntime.Controller?,
    externallyStepped: boolean?,
    emitSound: WeaponSoundRules.Emit?,
    emitImpact: WeaponImpactRules.Emit?,
    getBalance: (() -> BalanceSchema.Values)?
): (Controller?, string?)
    local aircraftState = ReplicatedStorage:FindFirstChild("AircraftState")
    if not aircraftState or aircraftState:FindFirstChild("FireWeapon") then
        return nil, "aircraft fire transport unavailable or owned"
    end
    local map, minimumY, maximumY = aircraft.level()
    local profiles = CombatService.profiles
    local combat = CombatService.new(map, minimumY, maximumY, profiles)
    local remote = Instance.new("RemoteEvent")
    remote.Name = "FireWeapon"
    remote.Parent = aircraftState
    local effects = Instance.new("Folder")
    effects.Name = "CombatEffects"
    effects.Parent = workspace
    local muzzleProbe = Instance.new("Part")
    muzzleProbe.Name = "CombatMuzzleProbe"
    muzzleProbe.Shape = Enum.PartType.Ball
    muzzleProbe.Size = Vector3.one * 0.1
    muzzleProbe.Transparency = 1
    muzzleProbe.Anchored = true
    muzzleProbe.CanCollide = false
    muzzleProbe.CanTouch = false
    muzzleProbe.CanQuery = false
    muzzleProbe.Parent = workspace
    local buckets: { [Player]: RateLimit.Bucket } = {}
    local connections: { RBXScriptConnection } = {}
    local projectiles: { Projectile } = {}
    local running = true
    local lastRound = -1
    local lastPhase = ""
    local lastReadiness = ""
    local lastAcceptedAt = -math.huge
    local lastAcceptedShotId = 0
    local lastSelected = aircraft.weapon()
    local emit = onImpact or function(_impact: Impact) end
    local now: () -> number = clock or function(): number
        return workspace:GetServerTimeNow()
    end
    local frameSignal = heartbeat or RunService.Heartbeat
    local function clearFlights()
        for _, projectile in projectiles do
            projectile.visual:Destroy()
            projectile.marker:Destroy()
        end
        table.clear(projectiles)
    end
    local function clear()
        clearFlights()
        table.clear(buckets)
        effects:ClearAllChildren()
    end
    local function publish(time: number)
        local gau = combat.readiness("GAU23", time)
        local heavy = combat.readiness("M102", time)
        if gau and heavy then
            local encoded = HttpService:JSONEncode({ GAU23 = gau, M102 = heavy })
            if encoded ~= lastReadiness then
                lastReadiness = encoded
                aircraftState:SetAttribute("Readiness", encoded)
            end
        end
    end
    local function geometry(): { Instance }
        local battlefield = workspace.World:FindFirstChild("Battlefield")
        return if battlefield then { battlefield, workspace.Terrain } else { workspace.Terrain }
    end
    local function rayParameters(includeCharacters: boolean): RaycastParams
        local roots = geometry()
        if includeCharacters then
            for _, player in Players:GetPlayers() do
                if
                    player.Character
                    and player:GetAttribute("Role") == "Ground"
                    and player:GetAttribute("Life") == "Alive"
                then
                    table.insert(roots, player.Character)
                end
            end
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = roots
        params.RespectCanCollide = not includeCharacters
        return params
    end
    local function outcome(projectile: Projectile, panelId: string?, blastPanelIds: { string }?)
        if structure then
            structure.resolve({
                roundId = projectile.shot.roundId,
                shotId = projectile.shot.shotId,
                weapon = projectile.shot.weapon,
                firedAt = projectile.shot.firedAt,
                panelId = panelId,
                blastPanelIds = blastPanelIds,
            })
        end
    end
    -- Resolve the entire impact against unchanged cover; no destructible mutation is
    -- performed here. One iteration per player ensures no direct-plus-splash award.
    local function impact(
        projectile: Projectile,
        position: Vector3,
        hit: Instance?,
        time: number,
        embeddedInCover: boolean?,
        contactNormal: Vector3?,
        surface: Enum.Material?
    ): boolean
        local state = match.snapshot()
        if
            state.phase ~= "Active"
            or state.roundId ~= projectile.shot.roundId
            or time >= state.deadlineSeconds
        then
            return false
        end
        local profile = profiles[projectile.shot.weapon]
        if not profile then
            return false
        end
        local panelId: string? = nil
        if structure then
            -- Actual live registry identity owns structural credit.
            panelId = structure.identify(hit)
        elseif hit then
            local id = hit:GetAttribute("PanelId")
            if type(id) == "string" then
                panelId = id
            end
        end
        local normal = contactNormal or -projectile.direction
        local visibilityOrigin = position + normal * 0.1
        local cover = rayParameters(false)
        local blastPanelIds: { string }? = nil
        local battlefield = workspace.World:FindFirstChild("Battlefield")
        if structure and battlefield and projectile.shot.weapon == "M102" and not embeddedInCover then
            blastPanelIds = BlastGeometry.exposedPanels(
                position,
                visibilityOrigin,
                profile.radius,
                battlefield,
                cover,
                structure.identify,
                panelId
            )
        end
        for _, player in Players:GetPlayers() do
            local member = state.members[player.UserId]
            local character = player.Character
            local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
            local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
            if
                not embeddedInCover
                and member
                and member.connected
                and member.role == "Ground"
                and member.life == "Alive"
                and humanoid
                and humanoid.Health > 0
                and root
                and root:IsA("BasePart")
            then
                local direct = hit ~= nil and character ~= nil and hit:IsDescendantOf(character)
                local distance = (root.Position - position).Magnitude
                if direct or CombatService.withinBlast(distance, profile.radius) then
                    local visible = CombatRuntime.coverAllows(visibilityOrigin, root.Position, cover)
                    if direct or visible then
                        local damage = projectile.awards.award(
                            player.UserId,
                            humanoid.Health,
                            humanoid.MaxHealth,
                            profile.damage
                        )
                        if damage then
                            humanoid:TakeDamage(damage)
                            if humanoid.Health <= 0 then
                                match.eliminate(player.UserId, state.roundId)
                            end
                        end
                    end
                end
            end
        end
        aircraftState:SetAttribute(
            "Impact",
            HttpService:JSONEncode({
                roundId = state.roundId,
                shotId = projectile.shot.shotId,
                weapon = projectile.shot.weapon,
                x = position.X,
                y = position.Y,
                z = position.Z,
                panelId = panelId,
                blastPanelIds = blastPanelIds,
            })
        )
        projectile.marker:Destroy()
        outcome(projectile, panelId, blastPanelIds)
        local surfaceKind = WeaponImpactRules.surface(surface, hit == workspace.Terrain, false)
        if emitImpact then
            emitImpact(
                if projectile.shot.weapon == "M102" then "M102" else "GAU23",
                state.roundId,
                tostring(projectile.shot.shotId),
                position,
                normal,
                surfaceKind,
                time
            )
        end
        if emitSound then
            emitSound(
                if projectile.shot.weapon == "M102" then "HeavyImpact" else "LightImpact",
                state.roundId,
                position,
                time,
                nil,
                surfaceKind
            )
        end
        emit({
            roundId = state.roundId,
            shotId = projectile.shot.shotId,
            weapon = projectile.shot.weapon,
            position = position,
            panelId = panelId,
            time = time,
            firedAt = projectile.shot.firedAt,
        })
        return true
    end
    table.insert(
        connections,
        remote.OnServerEvent:Connect(function(player: Player, payload: unknown)
            local time = now()
            local bucket = buckets[player]
            if not bucket then
                bucket = assert(RateLimit.new(12, 8, time), "valid fire budget")
                buckets[player] = bucket
            end
            if not RateLimit.take(bucket, time) then
                return
            end
            local state = match.snapshot()
            local member = state.members[player.UserId]
            local eligible = state.phase == "Active"
                and time < state.deadlineSeconds
                and member ~= nil
                and member.connected
                and member.role == "Gunship"
                and member.life == "Alive"
            -- Reject spectators, stale phases and deadline expiry before any
            -- camera geometry search or world query.
            if not eligible then
                return
            end
            local weapon = aircraft.weapon()
            if structure and weapon ~= lastSelected then
                structure.interrupt(lastAcceptedShotId)
                lastSelected = weapon
            end
            local muzzle = aircraft.muzzle(weapon)
            if not muzzle then
                return
            end
            local camera = aircraft.position()
            local command = CombatViewRules.validate(payload, map, weapon, camera.X, camera.Z)
            if not command then
                return
            end
            local shot =
                combat.fire(player.UserId, command, weapon, eligible, time, muzzle.X, muzzle.Y, muzzle.Z)
            if not shot then
                return
            end
            -- Selection/idle barriers refer to the previously accepted prefix.
            -- The ledger lets every accepted in-flight tail finish first; an
            -- exact nine-second burst can therefore complete after release.
            lastAcceptedAt = time
            lastAcceptedShotId = shot.shotId
            if emitSound then
                emitSound(
                    if shot.weapon == "M102" then "M102" else "GAU23",
                    shot.roundId,
                    muzzle,
                    time,
                    player.UserId
                )
            end
            local target = Vector3.new(shot.x, shot.y, shot.z)
            local delta = target - muzzle
            local visual = Instance.new("Part")
            visual.Name = "Projectile"
            visual:SetAttribute("Weapon", weapon)
            visual:SetAttribute("Stage", "Flight")
            visual.Size = if weapon == "M102" then Vector3.one * 4 else Vector3.new(7, 0.8, 0.8)
            visual.Shape = if weapon == "M102" then Enum.PartType.Ball else Enum.PartType.Cylinder
            visual.Material = Enum.Material.Neon
            visual.Color = if weapon == "M102"
                then Color3.fromRGB(255, 125, 35)
                else Color3.fromRGB(255, 242, 150)
            visual.Anchored = true
            visual.CanCollide = false
            visual.CanTouch = false
            visual.CanQuery = false
            visual.CFrame = CFrame.lookAt(muzzle, target) * CFrame.Angles(0, math.pi / 2, 0)
            visual.Parent = effects
            local marker = Instance.new("Part")
            marker.Name = "ImpactWarning"
            marker:SetAttribute("Weapon", weapon)
            marker:SetAttribute("Stage", "Warning")
            marker.Shape = Enum.PartType.Cylinder
            local blastRadius = profiles[weapon].radius
            marker.Size = if weapon == "M102"
                then Vector3.new(0.2, blastRadius * 2, blastRadius * 2)
                else Vector3.new(0.2, 5, 5)
            if weapon == "M102" then
                marker:SetAttribute("RadiusStuds", blastRadius)
            end
            marker.Material = Enum.Material.Neon
            marker.Color = visual.Color
            marker.Transparency = 0.88
            marker.Anchored = true
            marker.CanCollide = false
            marker.CanTouch = false
            marker.CanQuery = false
            marker.CFrame = CFrame.new(target + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            marker.Parent = effects
            local projectile: Projectile = {
                shot = shot,
                position = muzzle,
                direction = delta.Unit,
                -- Camera raycast endpoints lie on surfaces. Allow a small bounded
                -- continuation so floating-point rounding does not end the server
                -- sweep just short of that surface; only actual hits can detonate.
                remaining = math.min(delta.Magnitude + 0.25, profiles[weapon].range),
                visual = visual,
                marker = marker,
                awards = DamageRules.new(),
            }
            muzzleProbe.Position = muzzle
            local overlap = OverlapParams.new()
            overlap.FilterType = Enum.RaycastFilterType.Include
            overlap.FilterDescendantsInstances = rayParameters(true).FilterDescendantsInstances
            overlap.RespectCanCollide = false
            local battlefield = workspace.World:FindFirstChild("Battlefield")
            local initialHit = if battlefield
                then CombatRuntime.initialOverlap(muzzleProbe, overlap, battlefield)
                else nil
            -- Initial overlaps join the same Heartbeat batch as moving shells;
            -- even remote events arriving together cannot swap cover mid-batch.
            projectile.initialHit = initialHit
            projectile.embeddedInCover = initialHit ~= nil
                and battlefield ~= nil
                and initialHit:IsDescendantOf(battlefield)
            table.insert(projectiles, projectile)
            publish(time)
        end)
    )
    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player)
            local member = match.snapshot().members[player.UserId]
            if structure and member and member.role == "Gunship" then
                structure.interrupt(lastAcceptedShotId)
            end
            buckets[player] = nil
        end)
    )
    local function maintain(time: number)
        if not running then
            return
        end
        local state = match.snapshot()
        if structure then
            structure.sync(state.roundId)
        end
        if state.roundId ~= lastRound or (state.phase == "Lobby" and lastPhase ~= "Lobby") then
            clear()
            aircraftState:SetAttribute("Impact", nil)
            lastRound = state.roundId
            lastAcceptedShotId = 0
            lastAcceptedAt = -math.huge
            if getBalance then
                local preset = getBalance()
                local gau = table.clone(CombatService.profiles.GAU23)
                gau.cadence, gau.reload, gau.damage = preset.gauCadence, preset.gauReload, preset.gauDamage
                local m102 = table.clone(CombatService.profiles.M102)
                m102.cadence, m102.reload, m102.damage =
                    preset.m102Reload, preset.m102Reload, preset.m102Damage
                profiles = { GAU23 = gau, M102 = m102 }
            end
            aircraftState:SetAttribute("GAU23Interval", profiles.GAU23.cadence)
            aircraftState:SetAttribute("M102Interval", math.max(profiles.M102.cadence, profiles.M102.reload))
            for weapon, profile in profiles do
                aircraftState:SetAttribute(weapon .. "AmmoCapacity", profile.capacity)
                aircraftState:SetAttribute(weapon .. "Cadence", profile.cadence)
                aircraftState:SetAttribute(weapon .. "ReloadDuration", profile.reload)
            end
            combat = CombatService.new(map, minimumY, maximumY, profiles)
            combat.reset(lastRound)
            publish(time)
        end
        local previousPhase = lastPhase
        lastPhase = state.phase
        if state.phase ~= "Active" or time >= state.deadlineSeconds then
            -- The structural ledger already owns this round during preparation.
            -- Preserve it through Scatter so the first real flight can score.
            if structure and state.phase ~= "Deploying" and state.phase ~= "Scatter" then
                structure.cancel()
            end
            lastAcceptedShotId = 0
            lastAcceptedAt = -math.huge
            lastSelected = aircraft.weapon()
            if previousPhase == "Active" or #projectiles > 0 then
                clearFlights()
            end
            return
        end
    end
    local function advance(time: number, dt: number)
        if not running then
            return
        end
        local state = match.snapshot()
        if state.phase ~= "Active" or time >= state.deadlineSeconds then
            return
        end
        if structure then
            local selected = aircraft.weapon()
            if selected ~= lastSelected then
                structure.interrupt(lastAcceptedShotId)
            end
            lastSelected = selected
            if time - lastAcceptedAt > profiles.GAU23.cadence * 1.5 + 1e-7 then
                structure.interrupt(lastAcceptedShotId)
            end
        end
        for i = #projectiles, 1, -1 do
            local projectile = projectiles[i]
            if projectile.initialHit then
                if
                    not impact(
                        projectile,
                        projectile.position,
                        projectile.initialHit,
                        time,
                        projectile.embeddedInCover
                    )
                then
                    projectile.marker:Destroy()
                end
                projectile.visual:Destroy()
                table.remove(projectiles, i)
                continue
            end
            local profile = profiles[projectile.shot.weapon]
            local distance, expired = 0, true
            if profile then
                distance, expired =
                    CombatService.flight(profile, time - projectile.shot.firedAt, projectile.remaining, dt)
            end
            if expired then
                outcome(projectile, nil)
                projectile.visual:Destroy()
                projectile.marker:Destroy()
                table.remove(projectiles, i)
                continue
            end
            local step = projectile.direction * distance
            -- Sweep the physical shell volume through each frame. The finite
            -- radius catches shallow terrain contacts even when the aircraft
            -- moves between client surface sampling and the server launch.
            -- Empty-space endpoints still cannot create an impact.
            local hit = if profile
                then CombatRuntime.sweep(
                    projectile.position,
                    profile.collisionRadius,
                    step,
                    rayParameters(true)
                )
                else nil
            projectile.position = if hit then hit.Position else projectile.position + step
            projectile.remaining -= distance
            projectile.visual.Position = projectile.position
            if hit or projectile.remaining <= 0 then
                -- Client endpoints bound travel only; they do not create impacts.
                if not hit then
                    outcome(projectile, nil)
                end
                if
                    not hit
                    or not impact(
                        projectile,
                        projectile.position,
                        hit.Instance,
                        time,
                        nil,
                        hit.Normal,
                        hit.Material
                    )
                then
                    projectile.marker:Destroy()
                end
                projectile.visual:Destroy()
                table.remove(projectiles, i)
            end
        end
        publish(time)
    end
    if not externallyStepped then
        table.insert(
            connections,
            frameSignal:Connect(function(dt)
                local time = now()
                maintain(time)
                advance(time, dt)
                if structure then
                    structure.flush(time)
                end
            end)
        )
    end
    return {
        onImpact = emit,
        maintain = maintain,
        advance = advance,
        resources = function()
            return { connections = #connections, projectiles = #projectiles, effects = #effects:GetChildren() }
        end,
        stop = function()
            if not running then
                return
            end
            running = false
            for _, connection in connections do
                connection:Disconnect()
            end
            table.clear(connections)
            clear()
            remote:Destroy()
            muzzleProbe:Destroy()
            effects:Destroy()
            aircraftState:SetAttribute("Readiness", nil)
            aircraftState:SetAttribute("Impact", nil)
        end,
    },
        nil
end
return CombatRuntime
