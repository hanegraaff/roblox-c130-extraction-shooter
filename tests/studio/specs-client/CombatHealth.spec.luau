--!strict
--[=[
    P38 A1/A2 client smoke for real GUI, Humanoid, camera, raycast and
    replacement Instances. Published facts are local controlled fixtures.
    The two-client playtest verifies server-to-client behavior separately.
]=]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

type View = "Ground" | "GroundScatter" | "Operator" | "RoundLobby" | "Spectator"
type Fixture = {
    player: Player,
    state: Folder,
    camera: Camera,
    status: Folder,
    gui: ScreenGui,
    makeBody: (Vector3) -> (Model, Humanoid),
    makePlane: (number, Vector3) -> (Model, BasePart),
    makeCover: (Vector3) -> BasePart,
    setView: (View) -> (),
    setReady: (boolean) -> (),
}
local height = 1600
local roundId = 38001

local function frames()
    for _ = 1, 3 do
        RunService.RenderStepped:Wait()
    end
end

local function namedFrame(root: Instance, name: string): Frame
    local item = root:FindFirstChild(name)
    assert(item and item:IsA("Frame"), "missing Frame " .. name)
    return item
end

local function fraction(meter: Frame, expected: number?)
    assert(meter.Visible == (expected ~= nil), "unexpected visibility for " .. meter.Name)
    assert(meter:GetAttribute("Fraction") == expected, "wrong fraction for " .. meter.Name)
    assert(math.abs(namedFrame(meter, "Fill").Size.X.Scale - (expected or 0)) < 0.001, "wrong fill width")
end

local function withFixture(check: (Fixture) -> ())
    local player = Players.LocalPlayer
    local playerGui = player.PlayerGui
    local controller = require(player.PlayerScripts.Client.CombatHealth)
    local camera = assert(workspace.CurrentCamera, "camera missing")
    local initialCameraKind, initialCameraFrame = camera.CameraType, camera.CFrame
    local oldCharacter = player.Character
    local oldRole, oldLife, oldRound =
        player:GetAttribute("Role"), player:GetAttribute("Life"), player:GetAttribute("RoundId")
    local oldAircraft, oldStatus =
        workspace:FindFirstChild("Aircraft"), ReplicatedStorage:FindFirstChild("AircraftState")
    local owned: { Instance } = {}
    local function folder(name: string, parent: Instance?): Folder
        local item = Instance.new("Folder")
        item.Name = name
        item.Parent = parent
        table.insert(owned, item)
        return item
    end
    local function model(name: string): Model
        local item = Instance.new("Model")
        item.Name = name
        table.insert(owned, item)
        return item
    end
    local function part(name: string, position: Vector3, size: Vector3, parent: Instance): BasePart
        local item = Instance.new("Part")
        item.Name = name
        item.Size = size
        item.Position = position
        item.Anchored = true
        item.Parent = parent
        return item
    end
    if oldAircraft then
        oldAircraft.Name = "P38PreservedAircraft"
    end
    if oldStatus then
        oldStatus.Name = "P38PreservedAircraftState"
    end
    local state = folder("P38Fixture")
    state:SetAttribute("Phase", "Active")
    state:SetAttribute("RoundId", roundId)
    local status = folder("AircraftState", ReplicatedStorage)
    status:SetAttribute("MaxHealth", 1000)
    status:SetAttribute("Health", 1000)
    status:SetAttribute("HealthRoundId", roundId)
    status:SetAttribute("Destroyed", false)
    player:SetAttribute("Role", "Ground")
    player:SetAttribute("Life", "Alive")
    player:SetAttribute("RoundId", roundId)
    camera.CameraType = Enum.CameraType.Scriptable
    local view: View = "Ground"
    local ready = true
    local stop = controller.start(player, playerGui, state, function()
        return view
    end, function(id)
        return ready and id == state:GetAttribute("RoundId")
    end)
    local ok, failure = pcall(function()
        local gui = playerGui:FindFirstChild("CombatHealth")
        assert(gui and gui:IsA("ScreenGui"), "local health screen missing")
        check({
            player = player,
            state = state,
            camera = camera,
            status = status,
            gui = gui,
            makeBody = function(position)
                local body = model("P38FixtureBody")
                part("HumanoidRootPart", position, Vector3.new(2, 2, 1), body)
                part("Head", position + Vector3.new(0, 2, 0), Vector3.one, body)
                local humanoid = Instance.new("Humanoid")
                humanoid.RequiresNeck = false
                humanoid.HipHeight = 2
                humanoid.Parent = body
                body.Parent = workspace
                player.Character = body
                return body, humanoid
            end,
            makePlane = function(id, position)
                local plane = model("Aircraft")
                local pivot = part("Hitbox", position, Vector3.new(12, 10, 46), plane)
                plane.PrimaryPart = pivot
                plane:SetAttribute("RoundId", id)
                plane.Parent = workspace
                return plane, pivot
            end,
            makeCover = function(position)
                local world = assert(workspace:FindFirstChild("World"), "test world missing")
                local blocker = part("P38Blocker", position, Vector3.new(28, 40, 4), world)
                table.insert(owned, blocker)
                return blocker
            end,
            setView = function(nextView)
                view = nextView
            end,
            setReady = function(nextReady)
                ready = nextReady
            end,
        })
    end)
    stop()
    stop()
    player.Character = oldCharacter
    player:SetAttribute("Role", oldRole)
    player:SetAttribute("Life", oldLife)
    player:SetAttribute("RoundId", oldRound)
    camera.CameraType, camera.CFrame = initialCameraKind, initialCameraFrame
    for _, item in owned do
        item:Destroy()
    end
    if oldAircraft then
        oldAircraft.Name = "Aircraft"
    end
    if oldStatus then
        oldStatus.Name = "AircraftState"
    end
    assert(not playerGui:FindFirstChild("CombatHealth"), "local health UI survived cleanup")
    assert(ok, tostring(failure))
end

return function()
    local test = getfenv().it :: (string, () -> ()) -> ()
    test(
        "P38 personal health follows the local living avatar through damage, healing, and replacement",
        function()
            withFixture(function(fixture)
                local position = Vector3.new(0, height, 0)
                local personal = namedFrame(fixture.gui, "Personal")
                local body, humanoid = fixture.makeBody(position)
                fixture.camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 5, 17), position)
                frames()
                fraction(personal, 1)
                assert(personal.Position.Y.Offset > fixture.gui.AbsoluteSize.Y * 0.5, "bar not below avatar")
                assert(
                    not body:FindFirstChildWhichIsA("BillboardGui", true),
                    "health marker attached to a shared rig"
                )
                humanoid.Health = 75
                frames()
                fraction(personal, 0.75)
                humanoid.Health = 90
                humanoid:SetAttribute("MedkitHealUntil", workspace:GetServerTimeNow() + 2)
                frames()
                fraction(personal, 0.9)
                assert(personal:GetAttribute("Healing") == true, "healing accent absent")
                humanoid:SetAttribute("MedkitHealUntil", 0)
                humanoid.MaxHealth, humanoid.Health = 200, 100
                frames()
                fraction(personal, 0.5)
                assert(personal:GetAttribute("Healing") == nil, "healing accent outlived the cue")
                humanoid.Health = 0
                frames()
                fraction(personal, nil)
                local _, replacement = fixture.makeBody(position + Vector3.new(4, 0, 0))
                replacement.MaxHealth, replacement.Health = 125, 100
                frames()
                fraction(personal, 0.8)
                assert(
                    personal.Position.X.Offset > fixture.gui.AbsoluteSize.X * 0.5,
                    "bar follows old avatar"
                )
                fixture.player:SetAttribute("Life", "Eliminated")
                fixture.setView("Spectator")
                frames()
                fraction(personal, nil)
            end)
        end
    )

    test("P38 aircraft meters follow this round and respect camera cover and role", function()
        withFixture(function(fixture)
            local position = Vector3.new(0, height, 0)
            local plane, pivot = fixture.makePlane(roundId, position)
            fixture.camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 0, 150), position)
            local aircraft = namedFrame(fixture.gui, "Aircraft")
            local operator = namedFrame(fixture.gui, "Operator")
            fixture.state:SetAttribute("Phase", "Scatter")
            frames()
            fraction(aircraft, nil)
            fixture.state:SetAttribute("Phase", "Active")
            frames()
            fraction(aircraft, 1)
            local first = aircraft.Position
            assert(first.Y.Offset < fixture.gui.AbsoluteSize.Y * 0.5, "bar not above aircraft")
            fixture.status:SetAttribute("MaxHealth", 9000)
            pivot.Position += Vector3.new(30, 0, 0)
            frames()
            fraction(aircraft, 1 / 9)
            assert(aircraft.Position.X.Offset > first.X.Offset, "bar did not track motion")
            local blocker = fixture.makeCover(Vector3.new(15, height, 75))
            frames()
            fraction(aircraft, nil)
            blocker:Destroy()
            fixture.status:SetAttribute("MaxHealth", 10000)
            frames()
            fraction(aircraft, 0.1)
            fixture.player:SetAttribute("Role", "Gunship")
            fixture.setView("Operator")
            fixture.setReady(false)
            frames()
            fraction(aircraft, nil)
            fraction(operator, nil)
            fixture.setReady(true)
            frames()
            fraction(operator, 0.1)
            fixture.status:SetAttribute("Destroyed", true)
            frames()
            fraction(operator, nil)
            plane:Destroy()
            fixture.state:SetAttribute("RoundId", roundId + 1)
            fixture.player:SetAttribute("RoundId", roundId + 1)
            fixture.player:SetAttribute("Role", "Ground")
            fixture.setView("Ground")
            fixture.makePlane(roundId + 1, position)
            fixture.status:SetAttribute("Destroyed", false)
            frames()
            fraction(aircraft, nil)
            fixture.status:SetAttribute("HealthRoundId", roundId + 1)
            fixture.status:SetAttribute("MaxHealth", 1000)
            frames()
            fraction(aircraft, 1)
            fixture.player:SetAttribute("Role", "Spectator")
            fixture.setView("RoundLobby")
            frames()
            fraction(aircraft, nil)
            fixture.setView("Spectator")
            frames()
            fraction(aircraft, 1)
            fraction(namedFrame(fixture.gui, "Personal"), nil)
        end)
    end)
end
