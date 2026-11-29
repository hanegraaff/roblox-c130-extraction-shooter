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
local PlayerPresentation = require(ReplicatedStorage.Shared.PlayerPresentation)
local CombatMeter = require(script.Parent.CombatMeter)

local CombatHealth = {}
local healthy = Color3.fromRGB(99, 221, 151)
local warning = Color3.fromRGB(245, 188, 92)
local critical = Color3.fromRGB(236, 96, 80)
local healing = Color3.fromRGB(177, 255, 180)
local AIRCRAFT_ANCHOR_HEIGHT = 12 -- studs above the canonical fuselage pivot
local SCREEN_GAP = 12 -- pixels beyond each projected world anchor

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

-- Center the track below the avatar or above the aircraft. Skip markers that
-- would be clipped or cover an actionable control. Never clamp a world marker
-- to an edge, where it would imply the target is at the wrong location.
local function place(
    meter: CombatMeter.Meter,
    camera: Camera,
    canvas: Frame,
    playerGui: PlayerGui,
    point: Vector3,
    below: boolean
): boolean
    local position, onScreen = camera:WorldToScreenPoint(point)
    if not onScreen or position.Z <= 0 then
        return false
    end
    local anchor = Vector2.new(position.X, position.Y + (if below then SCREEN_GAP else -SCREEN_GAP))
    local size = Vector2.new(meter.track.Size.X.Offset, meter.track.Size.Y.Offset)
    local minimum = anchor - Vector2.new(size.X / 2, if below then 0 else size.Y)
    local maximum = minimum + size
    local origin = canvas.AbsolutePosition
    local edge = origin + canvas.AbsoluteSize
    if minimum.X < origin.X or minimum.Y < origin.Y or maximum.X > edge.X or maximum.Y > edge.Y then
        return false
    end
    for _, hudName in { "RoundHUD", "GroundCombatHUD" } do
        local hud = playerGui:FindFirstChild(hudName)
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

-- Creates local-only tracks in this player's PlayerGui and samples after
-- camera/reticle updates. Current-round equality prevents stale objects from
-- showing during replication or a role swap. Return idempotent cleanup.
function CombatHealth.start(
    player: Player,
    playerGui: PlayerGui,
    state: Instance,
    getView: () -> PlayerPresentation.View,
    operatorReady: (number) -> boolean
): () -> ()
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

    local function render()
        local view = getView()
        local phase = state:GetAttribute("Phase")
        local roundId = state:GetAttribute("RoundId")
        local currentMember = type(roundId) == "number" and player:GetAttribute("RoundId") == roundId
        local camera = workspace.CurrentCamera
        local alive = player:GetAttribute("Life") == "Alive"
        local role = player:GetAttribute("Role")
        local ground = camera
            and currentMember
            and alive
            and role == "Ground"
            and (phase == "Active" or phase == "Scatter")
        local personalFraction: number? = nil
        local aircraftFraction: number? = nil
        local operatorFraction: number? = nil
        local healed = false
        if ground and camera then
            local character = player.Character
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
                    if
                        place(personal, camera, canvas, playerGui, foot, true)
                        and visible(camera, root.Position)
                    then
                        personalFraction =
                            PlayerPresentation.gaugeFraction(humanoid.Health, humanoid.MaxHealth)
                        local untilSeconds = humanoid:GetAttribute("MedkitHealUntil")
                        healed = type(untilSeconds) == "number"
                            and workspace:GetServerTimeNow() < untilSeconds
                    end
                end
            end
        end

        if currentMember and phase == "Active" then
            local status = ReplicatedStorage:FindFirstChild("AircraftState")
            local plane = workspace:FindFirstChild("Aircraft")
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
                            and place(aircraft, camera, canvas, playerGui, anchor, false)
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
            screen:Destroy()
        end
    end
end

return CombatHealth
