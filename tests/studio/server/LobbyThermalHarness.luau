--!strict
-- P39 test-only two-client coordinator for the real round, lobby protection,
-- operator-only presentation and replay. Owns the runtime and probe bridge.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")
local Server = game:GetService("ServerScriptService").Server
local GameRuntime = require(Server.GameRuntime)
local LobbyGeometry = require(Server.LobbyGeometry)
local MapRules = require(ReplicatedStorage.Shared.MapRules)
local Harness = {}

type Case = { name: string, passed: boolean, detail: string? }
type Reply = { ok: boolean, result: string }
type Fields = { [string]: unknown }
local coverOrigin = Vector3.new(216, 140, 288)
local interior = Vector3.new(520, 3, 0)
local portalOrigin = Vector3.new(490, 5, -23)
local portalEnd = Vector3.new(500, 5, -23)
local redCap = Color3.fromRGB(220, 37, 45)

local function waitFor(predicate: () -> boolean, description: string, timeout: number?)
    local deadline = os.clock() + (timeout or 12)
    repeat
        if predicate() then
            return
        end
        task.wait(0.05)
    until os.clock() >= deadline
    error("P39 timeout: " .. description)
end

-- Launch only in the isolated test place, with or without native SDK args.
-- Completes after the actual clients finish or after a bounded failed case.
function Harness.run(automated: boolean)
    assert(game.PlaceId == 0 and game.GameId == 0, "P39 requires the separate local test document")
    local transport = Instance.new("RemoteEvent")
    transport.Name = "P39Harness"
    local cases: { Case } = {}
    local observations: { unknown } = {}
    local clientSmoke: { [string]: Fields } = {}
    local expectedPlayer: Player? = nil
    local reply: Reply? = nil
    local sequence = 0
    local owner: GameRuntime.Controller? = nil
    local listener = transport.OnServerEvent:Connect(
        function(player, token: unknown, ok: unknown, result: unknown)
            if type(result) ~= "string" or #result > 4096 then
                return
            end
            if token == 0 and ok == true then
                local smoke = HttpService:JSONDecode(result)
                if type(smoke) == "table" and smoke.userId == player.UserId then
                    clientSmoke[tostring(player.UserId)] = smoke :: Fields
                end
            elseif token == sequence and player == expectedPlayer and not reply then
                reply = { ok = ok == true, result = result }
            end
        end
    )
    transport.Parent = ReplicatedStorage
    local function probe(player: Player, role: string, fov: number?, roundId: number?)
        sequence += 1
        reply, expectedPlayer = nil, player
        transport:FireClient(player, sequence, role, fov, roundId)
        waitFor(function()
            return reply ~= nil
        end, `client {player.Name} {role} FOV {tostring(fov)}`)
        local result = assert(reply, "missing client reply")
        assert(result.ok, result.result)
        table.insert(observations, HttpService:JSONDecode(result.result))
    end
    local function check(name: string, callback: () -> ())
        workspace:SetAttribute("P39Stage", name)
        local ok, err = pcall(function()
            callback()
            return true
        end)
        table.insert(cases, { name = name, passed = ok, detail = if ok then nil else tostring(err) })
        assert(ok, tostring(err))
    end
    local ok, failure = pcall(function()
        local roster: { Player } = {}
        check("P39 two actual clients pass smoke and spawn inside the protected lobby", function()
            waitFor(function()
                return #Players:GetPlayers() == 2
            end, "two actual clients", 60)
            roster = Players:GetPlayers()
            local runtime, reason = GameRuntime.start({
                automaticDeployment = false,
                minimumPlayers = 2,
                durationSeconds = 100,
                deploymentSeconds = 20,
                scatterSeconds = 0,
                resultsSeconds = 3,
                seed = 1,
            })
            assert(runtime, reason)
            owner = runtime
            local floors, floorReason = LobbyGeometry.read(workspace.World.Battlefield, MapRules.defaults)
            assert(floors, floorReason)
            waitFor(function()
                for _, player in roster do
                    local character = player.Character
                    if
                        not clientSmoke[tostring(player.UserId)]
                        or not character
                        or not character:FindFirstChild("StationProtection")
                        or not LobbyGeometry.contains(floors, character:GetPivot().Position)
                    then
                        return false
                    end
                end
                return true
            end, "two smoke reports and protected avatars", 65)
            for _, player in roster do
                local smoke = clientSmoke[tostring(player.UserId)]
                assert(
                    type(smoke) == "table"
                        and type(smoke.discovered) == "number"
                        and smoke.discovered > 0
                        and smoke.passed == smoke.discovered
                        and smoke.errors == 0
                        and smoke.skipped == 0
                        and smoke.failed == 0,
                    `client smoke did not pass for {player.Name}`
                )
                probe(player, "Waiting")
            end
        end)
        local runtime = assert(owner, "runtime disappeared after startup")
        local station = workspace.World.Battlefield.LobbyStation
        local function worldCheck(): string
            local wall = assert(station:FindFirstChild("P22_Room05_940_01", true), "masonry shell missing")
            local key = assert(station:FindFirstChild("BustKey", true), "bust key missing")
            local cap = assert(station:FindFirstChild("P36_DeployCap", true), "pedestal cap missing")
            local sign = assert(station:FindFirstChild("DeploySign", true), "deploy sign missing")
            assert(
                wall:IsA("MeshPart") and not wall:FindFirstChildOfClass("SurfaceAppearance"),
                "operator material reached the server"
            )
            assert(
                wall.TextureID == "rbxassetid://137566399521495"
                    and wall.Anchored
                    and not wall.CanCollide
                    and not wall.CanQuery
                    and not wall.CanTouch
                    and wall.Transparency == 0,
                "server masonry shell properties changed"
            )
            assert(
                key:IsA("SpotLight")
                    and key.Enabled
                    and key.Shadows
                    and math.abs(key.Brightness - 0.7) < 0.001,
                "server bust key changed"
            )
            assert(
                cap:IsA("BasePart") and cap.Color == redCap and not cap.CanQuery and not cap.CanCollide,
                "server pedestal properties changed"
            )
            assert(sign:IsA("SurfaceGui") and sign.Enabled, "deploy sign changed on the server")
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = { station.LobbyCollision }
            params.RespectCanCollide = true
            local solid = workspace:Raycast(coverOrigin, interior - coverOrigin, params)
            assert(
                solid
                    and solid.Instance.Name == "LobbyMainSouthWall"
                    and solid.Instance.CanCollide
                    and solid.Instance.CanQuery
                    and solid.Instance.CanTouch == false
                    and solid.Instance.Transparency == 1,
                "native shell did not block the lobby occupant"
            )
            assert(
                not workspace:Raycast(portalOrigin, portalEnd - portalOrigin, params),
                "native doorway was closed"
            )
            assert(
                runtime.destruction.identify(solid.Instance) == nil,
                "protected cover is registered for destruction"
            )
            assert(
                not runtime.aircraft.aimAllowed(interior),
                "protected lobby is a valid aircraft aim endpoint"
            )
            return solid.Instance.Name
        end
        local function deploy(): (Player, Player, number)
            assert(runtime.rounds.match.deploy(), "unable to deploy test roster")
            waitFor(function()
                return runtime.rounds.match.snapshot().phase == "Active"
            end, "combat entry", 30)
            local operator, ground = roster[1], roster[2]
            if operator:GetAttribute("Role") ~= "Gunship" then
                operator, ground = ground, operator
            end
            assert(
                operator:GetAttribute("Role") == "Gunship" and ground:GetAttribute("Role") == "Ground",
                "active role pair missing"
            )
            local character = assert(operator.Character, "protected operator avatar missing")
            local protection = character:FindFirstChild("StationProtection")
            assert(
                protection and protection:IsA("ForceField"),
                "active lobby occupant lost station protection"
            )
            local floors, reason = LobbyGeometry.read(workspace.World.Battlefield, MapRules.defaults)
            assert(floors, reason)
            assert(
                LobbyGeometry.contains(floors, character:GetPivot().Position),
                "operator avatar left the protected station"
            )
            return operator, ground, runtime.rounds.match.snapshot().roundId
        end
        local operator, ground: Player
        local firstRound = 0
        check(
            "P39 operator and Ground clients observe isolated lobby finishes and intact cover at both zooms",
            function()
                operator, ground, firstRound = deploy()
                probe(operator, "Gunship", 30, firstRound)
                probe(ground, "Ground", nil, firstRound)
                probe(operator, "Gunship", 40, firstRound)
                probe(ground, "Ground", nil, firstRound)
                table.insert(
                    observations,
                    { cover = worldCheck(), doorwayOpen = true, lobbyAimRejected = true }
                )
            end
        )
        check(
            "P39 lobby role loss restores the normal occupied interior and replay rotates the treatment",
            function()
                assert(runtime.rounds.match.abort(firstRound, "P39Replay"), "could not end the fixture round")
                waitFor(function()
                    return runtime.rounds.match.snapshot().phase == "Lobby"
                end, "replay lobby", 20)
                assert(
                    workspace.World.Battlefield.LobbyStation == station,
                    "replay replaced the protected lobby"
                )
                probe(operator, "Waiting")
                probe(ground, "Waiting")
                local nextOperator, nextGround, newRound = deploy()
                assert(
                    nextOperator == ground and nextGround == operator and newRound == firstRound + 1,
                    "replay failed to rotate the two actual roles"
                )
                probe(nextOperator, "Gunship", 30, newRound)
                probe(nextGround, "Ground", nil, newRound)
                table.insert(observations, { cover = worldCheck(), doorwayOpen = true, replay = newRound })
            end
        )
    end)
    listener:Disconnect()
    transport:Destroy()
    local runtime = owner
    if runtime then
        runtime.stop()
    end
    if not ok and #cases == 0 then
        table.insert(cases, { name = "harness startup", passed = false, detail = tostring(failure) })
    end
    local passed = 0
    for _, case in cases do
        if case.passed then
            passed += 1
        end
    end
    local report = {
        suite = "P39-lobby-thermal",
        environment = "Studio",
        clientCount = #Players:GetPlayers(),
        discovered = #cases,
        passed = passed,
        failed = #cases - passed,
        skipped = 0,
        cases = cases,
        observations = observations,
        clientSmoke = clientSmoke,
        serverSmoke = workspace:GetAttribute("ServerTestReport"),
        error = if ok then nil else tostring(failure),
    }
    workspace:SetAttribute("P39MultiplayerReport", HttpService:JSONEncode(report))
    if automated then
        StudioTestService:EndTest(report)
    else
        workspace:SetAttribute("ManualP39Report", HttpService:JSONEncode(report))
    end
end
return Harness
