--!strict
-- P39 test-only actual client. Checks this player's camera and native lobby
-- properties after production role/weapon state replicates across the bridge.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Harness = {}
local redCap = Color3.fromRGB(220, 37, 45)

local function waitFor(predicate: () -> boolean, description: string)
    local deadline = os.clock() + 8
    repeat
        if predicate() then
            return
        end
        task.wait()
    until os.clock() >= deadline
    error("P39 client did not observe " .. description)
end

local function colorNear(actual: Color3, expected: Color3): boolean
    return math.abs(actual.R - expected.R) <= 1 / 255
        and math.abs(actual.G - expected.G) <= 1 / 255
        and math.abs(actual.B - expected.B) <= 1 / 255
end

-- Waits for a test-only bridge after client smoke passes. Production rendering
-- remains the only tint owner and acknowledges actual weapon selection.
function Harness.run()
    local bridge = ReplicatedStorage:WaitForChild("P39Harness", 100)
    assert(bridge and bridge:IsA("RemoteEvent"), "missing P39 test bridge")
    local player = Players.LocalPlayer
    local function inspect(role: string, fov: number?, roundId: number?): unknown
        local thermal = role == "Gunship"
        waitFor(function()
            local camera = workspace.CurrentCamera
            return camera ~= nil
                and (camera:FindFirstChild("OperatorThermal") ~= nil) == thermal
                and player:GetAttribute("Role") == role
        end, `role {role} and its thermal grade`)
        local camera = assert(workspace.CurrentCamera, "local camera missing after role secured")
        if fov == 40 then
            local selectWeapon = ReplicatedStorage.AircraftState:FindFirstChild("SelectWeapon")
            assert(
                selectWeapon and selectWeapon:IsA("RemoteEvent") and roundId,
                "missing native weapon selection"
            )
            selectWeapon:FireServer({ roundId = roundId, sequence = 1, weapon = "M102" })
        end
        if fov then
            waitFor(function()
                return camera.FieldOfView == fov
            end, `acknowledged FOV {fov}`)
        end
        local station = workspace.World.Battlefield.LobbyStation
        local key = assert(station:FindFirstChild("BustKey", true), "lobby key missing")
        local sign = assert(station:FindFirstChild("DeploySign", true), "deploy sign missing")
        local shell = assert(station:FindFirstChild("LobbyMainSouthWall", true), "lobby shell missing")
        local cap = assert(station:FindFirstChild("P36_DeployCap", true), "pedestal cap missing")
        local multiplier = station:GetAttribute("ThermalBrightness")
        assert(type(multiplier) == "number" and multiplier > 0 and multiplier < 1, "invalid lobby tint")
        local tinted = multiplier * 0.45
        local localColor = if thermal then redCap:Lerp(Color3.new(), 1 - tinted) else redCap
        assert(
            key:IsA("SpotLight") and sign:IsA("SurfaceGui") and cap:IsA("BasePart") and shell:IsA("BasePart"),
            "lobby witnesses have unexpected classes"
        )
        waitFor(function()
            return key.Enabled == not thermal
                and sign.Enabled == not thermal
                and colorNear(cap.Color, localColor)
        end, `scoped key, sign and cap for {role}`)
        assert(key.Shadows and math.abs(key.Brightness - 0.7) < 0.001 and key.Range == 22, "bust key changed")
        assert(
            shell.CanCollide
                and shell.CanQuery
                and shell.LocalTransparencyModifier == 0
                and shell.Transparency == 1,
            "replicated lobby cover changed"
        )
        local tintCount = 0
        for _, name in { "P22_Room05_940_01", "P22_Room01_137_01", "P22_Room05_910_01", "P22_Portrait_04" } do
            local mesh = assert(station:FindFirstChild(name, true), `missing native lobby mesh {name}`)
            assert(
                mesh:IsA("MeshPart") and mesh.Transparency == 0 and mesh.LocalTransparencyModifier == 0,
                `native render depth changed for {name}`
            )
            local id =
                assert(mesh.TextureID:match("^rbxassetid://([1-9]%d*)$"), `native texture missing on {name}`)
            local material = mesh:FindFirstChildOfClass("SurfaceAppearance")
            if thermal then
                assert(
                    material
                        and material.Name == id
                        and colorNear(material.Color, Color3.new(tinted, tinted, tinted)),
                    `local native color-map tint missing for {name}`
                )
                tintCount += 1
            else
                assert(not material, `local palette leaked to {role}: {name}`)
            end
        end
        local targetCount = 0
        for _, child in camera:GetChildren() do
            if child:IsA("Highlight") and child.Name == "OperatorThermalTarget" then
                local adornee = child.Adornee
                local target = if adornee and adornee:IsA("Model")
                    then Players:GetPlayerFromCharacter(adornee)
                    else nil
                assert(
                    thermal
                        and child.DepthMode == Enum.HighlightDepthMode.Occluded
                        and child.FillColor == Color3.new(1, 1, 1)
                        and target ~= nil
                        and target:GetAttribute("Role") == "Ground",
                    "white highlight lost occlusion or included a protected occupant"
                )
                targetCount += 1
            end
        end
        assert(targetCount == (if thermal then 1 else 0), "active Ground target or role cleanup missing")
        return {
            userId = player.UserId,
            role = role,
            roundId = roundId,
            fov = fov,
            surfaceWitnesses = tintCount,
            whiteOccludedGroundTargets = targetCount,
            bustKeyEnabled = key.Enabled,
            signEnabled = sign.Enabled,
            cap = { cap.Color.R, cap.Color.G, cap.Color.B },
        }
    end
    local listener = bridge.OnClientEvent:Connect(
        function(token: number, role: string, fov: number?, roundId: number?)
            local ok, result = pcall(inspect, role, fov, roundId)
            bridge:FireServer(token, ok, if ok then HttpService:JSONEncode(result) else tostring(result))
        end
    )
    bridge.Destroying:Connect(function()
        listener:Disconnect()
    end)
    bridge:FireServer(0, true, script.Parent:GetAttribute("ClientTestReport"))
end
return Harness
