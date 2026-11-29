--!strict
--[=[
    CombatMeter creates passive, local GUI tracks for health, ammo and readiness.
    It renders a caller-supplied fraction with no text, input, or gameplay state.
    The GUI parent owns lifetime, and all operations are nonyielding.
]=]
local CombatMeter = {}

export type Meter = { track: Frame, fill: Frame }

-- Creates a hidden passive track and its proportional fill.
function CombatMeter.new(parent: Instance, name: string, color: Color3): Meter
    local track = Instance.new("Frame")
    track.Name = name
    track.BackgroundColor3 = Color3.fromRGB(20, 27, 31)
    track.BorderSizePixel = 0
    track.Active = false
    track.ClipsDescendants = true
    track.Visible = false
    track.Parent = parent
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.BackgroundColor3 = color
    fill.BorderSizePixel = 0
    fill.Active = false
    fill.Parent = track
    return { track = track, fill = fill }
end

-- Nil hides an unavailable meter. Zero leaves an empty track visible.
function CombatMeter.update(meter: Meter, fraction: number?)
    meter.track.Visible = fraction ~= nil
    meter.track:SetAttribute("Fraction", fraction)
    meter.fill.Size = UDim2.fromScale(fraction or 0, 1)
end

-- Ammo is the larger track. The lower, thinner amber track fills while a
-- weapon is becoming ready and recedes once the deadline is reached.
function CombatMeter.weapon(parent: Instance): (Meter, Meter)
    local ammo = CombatMeter.new(parent, "Ammo", Color3.fromRGB(205, 228, 237))
    ammo.track.Position = UDim2.new(0, 0, 1, -8)
    ammo.track.Size = UDim2.new(1, 0, 0, 4)
    local readiness = CombatMeter.new(parent, "Readiness", Color3.fromRGB(255, 192, 100))
    readiness.track.Position = UDim2.new(0, 0, 1, -2)
    readiness.track.Size = UDim2.new(1, 0, 0, 2)
    return ammo, readiness
end

return CombatMeter
