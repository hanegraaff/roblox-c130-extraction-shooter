--!strict
--[=[
    Client-only witness shared by older native combat harnesses. Now that
    aircraft bars depend on visibility, frame the current aircraft in a clear
    sky view for its meter check and restore the prior camera afterward.
]=]
local RunService = game:GetService("RunService")
local CombatHudProbe = {}

-- Wait for the role-appropriate meter and its exact ratio. The temporary sky
-- camera on Ground isolates replication/ratio; it is not an operated aim test.
function CombatHudProbe.aircraftFraction(player: Player, expected: number): number
    local gunship = player:GetAttribute("Role") == "Gunship"
    local camera = assert(workspace.CurrentCamera, "camera for aircraft HUD missing")
    local previousKind, previousFrame = camera.CameraType, camera.CFrame
    local ok, failure = pcall(function(): boolean
        local deadline = os.clock() + 4
        repeat
            if not gunship then
                local plane = workspace:FindFirstChild("Aircraft")
                local pivot = if plane then plane:FindFirstChild("Hitbox") else nil
                if pivot and pivot:IsA("BasePart") then
                    local position = pivot.Position
                    camera.CameraType = Enum.CameraType.Scriptable
                    camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 110, 150), position)
                end
            end
            RunService.RenderStepped:Wait()
            RunService.RenderStepped:Wait()
            local health = player.PlayerGui:FindFirstChild("CombatHealth")
            local meter = if health
                then health:FindFirstChild(if gunship then "Operator" else "Aircraft")
                else nil
            local fill = if meter then meter:FindFirstChild("Fill") else nil
            if
                meter
                and meter:IsA("Frame")
                and meter.Visible
                and meter:GetAttribute("Fraction") == expected
                and fill
                and fill:IsA("Frame")
                and math.abs(fill.Size.X.Scale - expected) <= 0.001
            then
                return true
            end
        until os.clock() >= deadline
        error("expected visible aircraft meter at fraction " .. tostring(expected))
    end)
    if not gunship then
        camera.CameraType, camera.CFrame = previousKind, previousFrame
    end
    assert(ok, tostring(failure))
    return expected
end

return CombatHudProbe
