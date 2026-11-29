--!strict
--[=[
    CombatHealth owns three passive client health tracks. The local Ground
    avatar and current aircraft project from the live world; only the operator
    has a fixed compact meter because the inward camera hides its own plane.
    Inputs are the published round, role and health facts and the rendered camera.
    Reads and rendering are nonyielding and have no combat or collision authority.
]=]
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local PlayerPresentation = require(ReplicatedStorage.Shared.PlayerPresentation)
local CombatMeter = require(script.Parent.CombatMeter)

local CombatHealth = {}
-- Optional local sources let engine fixtures exercise real rendering without
-- changing the live role, aircraft, or controls while a smoke suite runs.
export type Sources = {
    member: Instance,
    character: () -> Model?,
    controls: Instance,
    aircraftModels: Instance,
    aircraftStatus: Instance,
}

local healthy = Color3.fromRGB(99, 221, 151)
local warning = Color3.fromRGB(245, 188, 92)
local critical = Color3.fromRGB(236, 96, 80)
local healing = Color3.fromRGB(177, 255, 180)
local AIRCRAFT_ANCHOR_HEIGHT = 12 -- studs above the canonical fuselage pivot
local SCREEN_GAP = 12 -- pixels beyond each projected world anchor
local INVENTORY_CLEARANCE = 52 -- pixels above the safe bottom for the stock hotbar

local function setHealth(meter: CombatMeter.Meter, fraction: number?, healed: boolean?)
    CombatMeter.update(meter, fraction)
    if fraction then
        meter.fill.BackgroundColor3 = if healed
            then healing
            elseif fraction <= 0.5 then critical:Lerp(warning, 2 * fraction)
            else warning:Lerp(healthy, 2 * fraction - 1)
    end
    meter.track:SetAttribute("Healing", if healed and fraction then true else nil)
end

local function intersects(minimum: Vector2, maximum: Vector2, item: GuiObject): boolean
    local otherMin = item.AbsolutePosition
    local otherMax = otherMin + item.AbsoluteSize
    return minimum.X < otherMax.X
        and maximum.X > otherMin.X
        and minimum.Y < otherMax.Y
        and maximum.Y > otherMin.Y
end

-- Commit a track position in GUI-content pixels only if it fits the safe
-- viewport and leaves the displayed controls and reticle unobstructed.
local function placeInSafeArea(
    meter: CombatMeter.Meter,
    canvas: Frame,
    controls: Instance,
    minimum: Vector2,
    size: Vector2
): boolean
    local maximum = minimum + size
    local origin = canvas.AbsolutePosition
    local edge = origin + canvas.AbsoluteSize
    if minimum.X < origin.X or minimum.Y < origin.Y or maximum.X > edge.X or maximum.Y > edge.Y then
        return false
    end
    for _, hudName in { "RoundHUD", "GroundCombatHUD" } do
        local hud = controls:FindFirstChild(hudName)
        if hud and hud:IsA("ScreenGui") and hud.Enabled then
            for _, item in hud:GetChildren() do
                if item:IsA("GuiObject") and item.Visible and intersects(minimum, maximum, item) then
                    return false
                end
            end
        end
    end
    local offset = minimum - origin
    meter.track.Position = UDim2.fromOffset(offset.X, offset.Y)
    return true
end

-- Normal chase views keep the real world anchor. A cropped personal bar
-- may use the visible torso at the same horizontal position in the lower
-- safe area. The aircraft never receives a substitute edge marker.
local function place(
    meter: CombatMeter.Meter,
    camera: Camera,
    canvas: Frame,
    controls: Instance,
    point: Vector3,
    below: boolean,
    torso: BasePart?
): boolean
    local pointOnScreen, inFrame = camera:WorldToScreenPoint(point)
    local size = Vector2.new(meter.track.Size.X.Offset, meter.track.Size.Y.Offset)
    if inFrame and pointOnScreen.Z > 0 then
        local minimum = Vector2.new(
            pointOnScreen.X - size.X / 2,
            pointOnScreen.Y + (if below then SCREEN_GAP else -SCREEN_GAP - size.Y)
        )
        if placeInSafeArea(meter, canvas, controls, minimum, size) then
            return true
        end
    end
    if not torso or torso.Transparency >= 0.95 or torso.LocalTransparencyModifier >= 0.95 then
        return false
    end
    local body, bodyInFrame = camera:WorldToScreenPoint(torso.Position)
    if not bodyInFrame or body.Z <= 0 then
        return false
    end
    local edge = canvas.AbsolutePosition + canvas.AbsoluteSize
    local firstRow = math.max(body.Y + SCREEN_GAP, edge.Y - canvas.AbsoluteSize.Y * 0.27)
    local lastRow = edge.Y - INVENTORY_CLEARANCE - size.Y
    local x = body.X - size.X / 2
    return firstRow <= lastRow
        and (
            placeInSafeArea(meter, canvas, controls, Vector2.new(x, firstRow), size)
            or (
                lastRow > firstRow
                and placeInSafeArea(meter, canvas, controls, Vector2.new(x, lastRow), size)
            )
        )
end

-- Creates local-only tracks in this player's PlayerGui and samples after
-- camera/reticle updates. Current-round equality prevents stale objects from
-- showing during replication or a role swap. Optional sources isolate the
-- native rendering fixture from concurrent replication and must not yield.
-- Cleanup idempotently releases the local native Health display and our GUI.
function CombatHealth.start(
    player: Player,
    playerGui: PlayerGui,
    state: Instance,
    getView: () -> PlayerPresentation.View,
    operatorReady: (number) -> boolean,
    sources: Sources?
): () -> ()
    local member = if sources then sources.member else player
    local controls = if sources then sources.controls else playerGui
    local aircraftModels = if sources then sources.aircraftModels else workspace
    local aircraftStatus = if sources then sources.aircraftStatus else ReplicatedStorage
    local screen = Instance.new("ScreenGui")
    screen.Name = "CombatHealth"
    screen.ResetOnSpawn = false
    screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    screen.ClipToDeviceSafeArea = true
    local canvas = Instance.new("Frame")
    canvas.Name = "Viewport"
    canvas.BackgroundTransparency = 1
    canvas.Size = UDim2.fromScale(1, 1)
    canvas.Parent = screen

    local personal = CombatMeter.new(screen, "Personal", healthy)
    personal.track.Size = UDim2.fromOffset(54, 6)
    local aircraft = CombatMeter.new(screen, "Aircraft", healthy)
    aircraft.track.Size = UDim2.fromOffset(70, 6)
    local operator = CombatMeter.new(screen, "Operator", healthy)
    operator.track.Size = UDim2.fromOffset(64, 6)
    operator.track.Position = UDim2.fromOffset(8, 30)
    screen.Parent = playerGui

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.RespectCanCollide = true
    local world: Instance? = nil
    local function visible(camera: Camera, target: Vector3): boolean
        local currentWorld = workspace:FindFirstChild("World")
        if currentWorld ~= world or world == nil then
            world = currentWorld
            params.FilterDescendantsInstances = if world
                then { world, workspace.Terrain }
                else { workspace.Terrain }
        end
        local origin = camera.CFrame.Position
        return workspace:Raycast(origin, target - origin, params) == nil
    end

    local previousCoreHealth: boolean? = nil
    local function setNativeHealthSuppressed(suppressed: boolean)
        local prior = previousCoreHealth
        if suppressed and prior == nil then
            previousCoreHealth = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
        elseif not suppressed and prior ~= nil then
            previousCoreHealth = nil
            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, prior)
        end
    end

    local function render()
        local view = getView()
        local phase = state:GetAttribute("Phase")
        local roundId = state:GetAttribute("RoundId")
        local currentMember = type(roundId) == "number" and member:GetAttribute("RoundId") == roundId
        local camera = workspace.CurrentCamera
        local alive = member:GetAttribute("Life") == "Alive"
        local role = member:GetAttribute("Role")
        local ground = camera
            and currentMember
            and alive
            and role == "Ground"
            and (phase == "Active" or phase == "Scatter")
        local personalFraction: number? = nil
        local aircraftFraction: number? = nil
        local operatorFraction: number? = nil
        local healed = false
        local ownsPersonalHealth = false
        if ground and camera then
            local character = if sources then sources.character() else player.Character
            if character and character:IsDescendantOf(workspace) then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local root = character:FindFirstChild("HumanoidRootPart")
                if humanoid and root and root:IsA("BasePart") and humanoid.Health > 0 then
                    local leg = if humanoid.RigType == Enum.HumanoidRigType.R6
                        then character:FindFirstChild("Left Leg")
                        else nil
                    local legs = if leg and leg:IsA("BasePart") then leg.Size.Y else 0
                    local foot = root.Position
                        - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2 + legs, 0)
                    local health = PlayerPresentation.gaugeFraction(humanoid.Health, humanoid.MaxHealth)
                    ownsPersonalHealth = health ~= nil
                    local torsoPart = character:FindFirstChild("UpperTorso")
                        or character:FindFirstChild("Torso")
                    local torso = if torsoPart and torsoPart:IsA("BasePart") then torsoPart else nil
                    if
                        health
                        and place(personal, camera, canvas, controls, foot, true, torso)
                        and visible(camera, root.Position)
                    then
                        personalFraction = health
                        local untilSeconds = humanoid:GetAttribute("MedkitHealUntil")
                        healed = type(untilSeconds) == "number"
                            and workspace:GetServerTimeNow() < untilSeconds
                    end
                end
            end
        end

        setNativeHealthSuppressed(ownsPersonalHealth)
        if currentMember and phase == "Active" then
            local status = aircraftStatus:FindFirstChild("AircraftState")
            local plane = aircraftModels:FindFirstChild("Aircraft")
            local hitbox = if plane then plane:FindFirstChild("Hitbox") else nil
            if
                status
                and status:GetAttribute("HealthRoundId") == roundId
                and status:GetAttribute("Destroyed") ~= true
                and plane
                and plane:GetAttribute("RoundId") == roundId
                and hitbox
                and hitbox:IsA("BasePart")
            then
                local fraction = PlayerPresentation.gaugeFraction(
                    status:GetAttribute("Health"),
                    status:GetAttribute("MaxHealth")
                )
                if fraction and fraction > 0 then
                    if
                        view == "Operator"
                        and alive
                        and role == "Gunship"
                        and type(roundId) == "number"
                        and operatorReady(roundId)
                    then
                        operatorFraction = fraction
                    elseif camera and (ground or view == "Spectator") then
                        local pivot = hitbox.Position
                        local anchor = pivot + Vector3.new(0, AIRCRAFT_ANCHOR_HEIGHT, 0)
                        local _, fuselageOnScreen = camera:WorldToScreenPoint(pivot)
                        if
                            fuselageOnScreen
                            and place(aircraft, camera, canvas, controls, anchor, false, nil)
                            and visible(camera, pivot)
                        then
                            aircraftFraction = fraction
                        end
                    end
                end
            end
        end
        if personalFraction and aircraftFraction then
            local minimum = personal.track.AbsolutePosition
            if intersects(minimum, minimum + personal.track.AbsoluteSize, aircraft.track) then
                aircraftFraction = nil
            end
        end
        setHealth(personal, personalFraction, healed)
        setHealth(aircraft, aircraftFraction)
        setHealth(operator, operatorFraction)
    end

    local binding = "CombatHealth-" .. HttpService:GenerateGUID(false)
    RunService:BindToRenderStep(binding, Enum.RenderPriority.Camera.Value + 4, render)
    local running = true
    return function()
        if running then
            running = false
            RunService:UnbindFromRenderStep(binding)
            setNativeHealthSuppressed(false)
            screen:Destroy()
        end
    end
end

return CombatHealth
