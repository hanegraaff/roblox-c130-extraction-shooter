--!strict
--[=[
    P38 A1/A2 client smoke for real GUI, Humanoid, camera, raycast and
    replacement Instances. Published facts are local controlled fixtures.
    The two-client playtest verifies server-to-client behavior separately.
]=]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

type View = "Ground" | "GroundScatter" | "Operator" | "RoundLobby" | "Spectator"
type Fixture = {
    member: Folder,
    state: Folder,
    camera: Camera,
    status: Folder,
    gui: ScreenGui,
    makeBody: (Vector3) -> (Model, Humanoid),
    makePlane: (number, Vector3) -> (Model, BasePart),
    makeCover: (Vector3) -> BasePart,
    setCamera: (CFrame) -> (),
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
    local observed = meter:GetAttribute("Fraction")
    assert(
        meter.Visible == (expected ~= nil),
        string.format(
            "%s visibility %s at fraction %s (expected fraction %s)",
            meter.Name,
            tostring(meter.Visible),
            tostring(observed),
            tostring(expected)
        )
    )
    assert(
        observed == expected,
        string.format("%s fraction expected %s, got %s", meter.Name, tostring(expected), tostring(observed))
    )
    assert(math.abs(namedFrame(meter, "Fill").Size.X.Scale - (expected or 0)) < 0.001, "wrong fill width")
end

local function withFixture(check: (Fixture) -> (), coreHealthEnabled: boolean?)
    local player = Players.LocalPlayer
    local playerGui = player.PlayerGui
    local client = player.PlayerScripts:WaitForChild("Client", 10)
    assert(client and client:IsA("LocalScript"), "mapped client entrypoint unavailable")
    local combatHealth = client:WaitForChild("CombatHealth", 10)
    assert(combatHealth and combatHealth:IsA("ModuleScript"), "mapped health controller unavailable")
    local controller = require(player.PlayerScripts.Client.CombatHealth)
    local camera = assert(workspace.CurrentCamera, "camera missing")
    local initialCameraKind, initialCameraFrame = camera.CameraType, camera.CFrame
    local previousCoreHealth = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
    local fixtureCoreHealth = if coreHealthEnabled ~= nil then coreHealthEnabled else previousCoreHealth
    local fixtureBody: Model? = nil
    local ownedGui: ScreenGui? = nil
    local existingGuis: { [Instance]: boolean } = {}
    for _, existing in playerGui:GetChildren() do
        existingGuis[existing] = true
    end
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
    local sources = folder("P38HealthSources", workspace)
    local member = folder("Member", sources)
    local state = folder("P38Fixture")
    state:SetAttribute("Phase", "Active")
    state:SetAttribute("RoundId", roundId)
    local status = folder("AircraftState", sources)
    status:SetAttribute("MaxHealth", 1000)
    status:SetAttribute("Health", 1000)
    status:SetAttribute("HealthRoundId", roundId)
    status:SetAttribute("Destroyed", false)
    member:SetAttribute("Role", "Ground")
    member:SetAttribute("Life", "Alive")
    member:SetAttribute("RoundId", roundId)
    local cameraPose = initialCameraFrame
    local function holdCamera()
        -- Local avatar startup can restore Roblox's Custom camera. Reapply the
        -- fixture pose after stock camera updates and before CombatHealth.
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = cameraPose
    end
    local cameraBinding = "P38CombatHealthFixtureCamera"
    RunService:BindToRenderStep(cameraBinding, Enum.RenderPriority.Camera.Value + 3, holdCamera)
    local view: View = "Ground"
    local ready = true
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, fixtureCoreHealth)
    local testSources: controller.Sources = {
        member = member,
        character = function()
            return fixtureBody
        end,
        controls = sources,
        aircraftModels = sources,
        aircraftStatus = sources,
    }
    local stop = controller.start(player, playerGui, state, function()
        return view
    end, function(id)
        return ready and id == state:GetAttribute("RoundId")
    end, testSources)
    local ok, failure = pcall(function()
        for _, candidate in playerGui:GetChildren() do
            if
                not existingGuis[candidate]
                and candidate.Name == "CombatHealth"
                and candidate:IsA("ScreenGui")
            then
                ownedGui = candidate
                break
            end
        end
        local gui = assert(ownedGui, "fixture health screen missing")
        check({
            member = member,
            state = state,
            camera = camera,
            status = status,
            gui = gui,
            makeBody = function(position)
                local body = model("P38FixtureBody")
                part("HumanoidRootPart", position, Vector3.new(2, 2, 1), body)
                part("Head", position + Vector3.new(0, 2, 0), Vector3.one, body)
                part("Torso", position, Vector3.new(2, 2, 1), body)
                local humanoid = Instance.new("Humanoid")
                humanoid.RequiresNeck = false
                humanoid.HipHeight = 2
                humanoid.Parent = body
                body.Parent = workspace
                fixtureBody = body
                return body, humanoid
            end,
            makePlane = function(id, position)
                local plane = model("Aircraft")
                local pivot = part("Hitbox", position, Vector3.new(12, 10, 46), plane)
                plane.PrimaryPart = pivot
                plane:SetAttribute("RoundId", id)
                plane.Parent = sources
                return plane, pivot
            end,
            makeCover = function(position)
                local world = assert(workspace:FindFirstChild("World"), "test world missing")
                local blocker = part("P38Blocker", position, Vector3.new(28, 40, 4), world)
                table.insert(owned, blocker)
                return blocker
            end,
            setCamera = function(pose)
                cameraPose = pose
                holdCamera()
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
    RunService:UnbindFromRenderStep(cameraBinding)
    local restoredCoreHealth = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, previousCoreHealth)
    camera.CameraType, camera.CFrame = initialCameraKind, initialCameraFrame
    for _, item in owned do
        item:Destroy()
    end
    assert(not ownedGui or ownedGui.Parent == nil, "fixture health UI survived cleanup")
    assert(restoredCoreHealth == fixtureCoreHealth, "cleanup did not restore the prior CoreGui Health state")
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
                fixture.setCamera(CFrame.lookAt(position + Vector3.new(0, 5, 17), position))
                frames()
                fraction(personal, 1)
                assert(personal.Position.Y.Offset > fixture.gui.AbsoluteSize.Y * 0.5, "bar not below avatar")
                assert(
                    not body:FindFirstChildWhichIsA("BillboardGui", true),
                    "health marker attached to a shared rig"
                )
                humanoid.Health = 75
                frames()
                assert(
                    humanoid.Health == 75,
                    "isolated Humanoid changed its assigned 75 HP: " .. tostring(humanoid.Health)
                )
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
                fixture.member:SetAttribute("Life", "Eliminated")
                fixture.setView("Spectator")
                frames()
                fraction(personal, nil)
                assert(
                    not StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health),
                    "role exit enabled previously hidden native health"
                )
            end, false)
        end
    )

    test("P38 close views keep personal health below the visible torso and lease native health", function()
        withFixture(function(fixture)
            local position = Vector3.new(0, height, 0)
            local body, humanoid = fixture.makeBody(position)
            local personal = namedFrame(fixture.gui, "Personal")
            local canvas = namedFrame(fixture.gui, "Viewport")
            local torso = body:FindFirstChild("Torso")
            assert(torso and torso:IsA("BasePart"), "fixture torso missing")
            -- A close level camera crops the feet while a real torso is visible.
            fixture.setCamera(CFrame.lookAt(position + Vector3.new(0, 0, 3), position))
            local foot, footInFrame = fixture.camera:WorldToScreenPoint(position - Vector3.new(0, 3, 0))
            local torsoPixels, torsoInFrame = fixture.camera:WorldToScreenPoint(torso.Position)
            assert(
                torsoInFrame
                    and (not footInFrame or foot.Y > canvas.AbsolutePosition.Y + canvas.AbsoluteSize.Y),
                "fixture must crop feet and retain the torso"
            )
            humanoid.Health = 75
            humanoid:SetAttribute("MedkitHealUntil", workspace:GetServerTimeNow() + 5)
            frames()
            fraction(personal, 0.75)
            local barTop = personal.AbsolutePosition
            local barRight = barTop.X + personal.AbsoluteSize.X
            assert(math.abs((barTop.X + barRight) / 2 - torsoPixels.X) <= 1, "close-view bar left the avatar")
            assert(
                barTop.Y > torsoPixels.Y
                    and barTop.Y + personal.AbsoluteSize.Y
                        < canvas.AbsolutePosition.Y + canvas.AbsoluteSize.Y,
                "close-view bar is not below the torso in the safe area"
            )
            assert(personal:GetAttribute("Healing") == true, "close-view healing accent missing")
            assert(
                not StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health),
                "native duplicate health stays enabled"
            )
            local blocker = fixture.makeCover(position + Vector3.new(0, 0, 2))
            blocker.Size = Vector3.new(10, 10, 0.5)
            frames()
            fraction(personal, nil)
            blocker:Destroy()
            fixture.member:SetAttribute("Life", "Eliminated")
            fixture.setView("RoundLobby")
            frames()
            assert(
                StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health),
                "role exit kept native health hidden"
            )
            fixture.member:SetAttribute("Life", "Alive")
            fixture.setView("Ground")
            frames()
            fraction(personal, 0.75)
            assert(
                not StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health),
                "Ground reentry did not suppress native HP"
            )
        end, true)
    end)

    test("P38 aircraft meters follow this round and respect camera cover and role", function()
        withFixture(function(fixture)
            local position = Vector3.new(0, height, 0)
            local plane, pivot = fixture.makePlane(roundId, position)
            fixture.setCamera(CFrame.lookAt(position + Vector3.new(0, 0, 150), position))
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
            fixture.member:SetAttribute("Role", "Gunship")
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
            fixture.member:SetAttribute("RoundId", roundId + 1)
            fixture.member:SetAttribute("Role", "Ground")
            fixture.setView("Ground")
            fixture.makePlane(roundId + 1, position)
            fixture.status:SetAttribute("Destroyed", false)
            frames()
            fraction(aircraft, nil)
            fixture.status:SetAttribute("HealthRoundId", roundId + 1)
            fixture.status:SetAttribute("MaxHealth", 1000)
            frames()
            fraction(aircraft, 1)
            fixture.member:SetAttribute("Role", "Spectator")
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
