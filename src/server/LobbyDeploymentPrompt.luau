--!strict
--[=[
    LobbyDeploymentPrompt: server-side native Deploy Now interaction. It binds
    one prompt instance to one intermission ID and uses the owned lobby avatar
    to check server-observed reach and solid-world line of sight. MatchService
    separately owns eligibility, the threshold, and the pending start.
]=]
local Players = game:GetService("Players")

local LobbyDeploymentPrompt = {}
local reachStuds = 8

export type Controller = {
    -- Pass the eligible intermission's ID, or zero to remove the interaction.
    sync: (number) -> (),
    -- Invalidates callbacks and releases the instance. Safe to call repeatedly.
    clear: () -> (),
    connections: () -> number,
}

local function findAnchor(): Attachment?
    local world = workspace:FindFirstChild("World")
    local battlefield = if world then world:FindFirstChild("Battlefield") else nil
    local lobby = if battlefield then battlefield:FindFirstChild("LobbyStation") else nil
    local collision = if lobby then lobby:FindFirstChild("LobbyCollision") else nil
    local pedestal = if collision then collision:FindFirstChild("DeployPedestal") else nil
    local anchor = if pedestal and pedestal:IsA("BasePart")
        then pedestal:FindFirstChild("DeployNowAnchor")
        else nil
    return if anchor and anchor:IsA("Attachment") then anchor else nil
end

-- Creates an inactive, nonyielding owner. The caller supplies a live lobby
-- root and handles the result of the attempt through its normal match frame.
function LobbyDeploymentPrompt.new(
    lobbyRoot: (Player) -> BasePart?,
    request: (number, number) -> (boolean, string?)
): Controller
    local prompt: ProximityPrompt? = nil
    local trigger: RBXScriptConnection? = nil
    local currentId = 0
    local function clear()
        currentId = 0
        if trigger then
            trigger:Disconnect()
            trigger = nil
        end
        if prompt then
            prompt:Destroy()
            prompt = nil
        end
    end
    return {
        sync = function(intermissionId)
            if intermissionId == 0 then
                clear()
                return
            end
            if intermissionId == currentId and prompt and prompt:IsDescendantOf(workspace) then
                return
            end
            clear()
            local anchor = findAnchor()
            if not anchor then
                return
            end
            local action = Instance.new("ProximityPrompt")
            action.Name = "DeployNowPrompt"
            action.ActionText = "Deploy Now"
            action.MaxActivationDistance = reachStuds
            action.HoldDuration = 0
            action.RequiresLineOfSight = true
            action.ClickablePrompt = true
            currentId = intermissionId
            prompt = action
            trigger = action.Triggered:Connect(function(player: Player)
                if
                    action ~= prompt
                    or not action.Enabled
                    or action.Parent ~= anchor
                    or not anchor:IsDescendantOf(workspace)
                    or player.Parent ~= Players
                then
                    return
                end
                local root = lobbyRoot(player)
                if not root then
                    return
                end
                local direction = anchor.WorldPosition - root.Position
                -- The inclusive check also rejects nonfinite replicated positions.
                if not (direction.Magnitude <= reachStuds) then
                    return
                end
                local character, pedestal = root.Parent, anchor.Parent
                if not character or not pedestal then
                    return
                end
                if direction.Magnitude > 0 then
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances = { character, pedestal }
                    params.RespectCanCollide = true
                    params.CollisionGroup = "RoundCharacters"
                    if workspace:Raycast(root.Position, direction, params) then
                        return
                    end
                end
                if request(player.UserId, intermissionId) then
                    clear()
                end
            end)
            action.Parent = anchor
        end,
        clear = clear,
        connections = function()
            return if trigger then 1 else 0
        end,
    }
end

return LobbyDeploymentPrompt
