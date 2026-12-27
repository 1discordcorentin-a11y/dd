-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_poses.lua



local P = ParadoxMRP.Parachute

local DIRECTIONS = {"upper", "fore", "hinge", "hand", "palm", "thigh", "calf", "foot"}
local VALUES = {"pitch", "arch", "head", "curl"}

local function pose(data)

data.hinge = data.fore:Cross(data.upper)

for _, key in ipairs(DIRECTIONS) do
data[key]:Normalize()
end

return data
end


P.ARM_SWEEP = {fore = Vector(0.15, 1, 0), hand = Vector(0.05, 1, 0)}

P.Poses = {

box = pose({
pitch = 90, arch = 25, head = 52, curl = 0.05,
upper = Vector(-0.10, 0.95, 0.20), fore = Vector(-0.20, 0.20, 0.96), hand = Vector(-0.04, -0.02, 1), palm = Vector(1, -0.05, 0.05),
thigh = Vector(-0.05, 0.33, -0.94), calf = Vector(-0.72, 0.14, -0.68), foot = Vector(-0.52, 0.12, -0.85),
}),

slow = pose({
pitch = 76, arch = 14, head = 46, curl = 0,
upper = Vector(-0.05, 0.90, 0.42), fore = Vector(-0.06, 0.62, 0.78), hand = Vector(-0.16, 0.46, 0.88), palm = Vector(0.98, 0.05, 0.18),
thigh = Vector(0.04, 0.46, -0.89), calf = Vector(-0.38, 0.34, -0.86), foot = Vector(0.02, 0.30, -0.95),
}),

dive = pose({
pitch = 127, arch = 7, head = 24, curl = 0.1,
sweep = P.ARM_SWEEP,
upper = Vector(-0.34, 0.40, -0.85), fore = Vector(-0.10, 0.40, -0.91), hand = Vector(-0.06, 0.12, -0.99), palm = Vector(0.86, -0.50, 0),
thigh = Vector(-0.04, 0.17, -0.98), calf = Vector(-0.15, 0.10, -0.98), foot = Vector(-0.20, 0.06, -0.98),
}),

thrown = pose({
pitch = 0, arch = -10, head = -14, curl = 0.15,
upper = Vector(0.80, 0.46, 0.08), fore = Vector(0.78, 0.04, 0.60), hand = Vector(0.90, -0.10, 0.38), palm = Vector(0.34, -0.22, -0.90),
thigh = Vector(0.62, 0.22, -0.76), calf = Vector(0.10, 0.10, -0.99), foot = Vector(0.78, 0.14, -0.60),
}),

hang = pose({
pitch = -4, arch = 3, head = 2, curl = 1,
upper = Vector(0.10, 0.80, -0.55), fore = Vector(0.20, 0.10, 0.97), hand = Vector(0.12, -0.08, 0.98), palm = Vector(0.88, -0.46, 0),
thigh = Vector(0.21, 0.13, -0.97), calf = Vector(-0.17, 0.02, -0.98), foot = Vector(0.70, 0.17, -0.69),
}),

reach = pose({
pitch = 86, arch = 22, head = 46, curl = 0.1,
upper = Vector(0.12, 0.62, 0.78), fore = Vector(0.22, -0.62, 0.75), hand = Vector(0.10, -0.55, 0.83), palm = Vector(0.96, 0.10, -0.05),
thigh = Vector(-0.05, 0.33, -0.94), calf = Vector(-0.66, 0.14, -0.74), foot = Vector(-0.52, 0.12, -0.85),
}),
}


function P.MixDirection(from, to, amount, sweep)
local direction = LerpVector(amount, from, to)

if sweep then direction = direction * (1 - 2 * amount * (1 - amount)) + sweep * (2 * amount * (1 - amount)) end

direction:Normalize()

return direction
end


function P.MixPose(out, from, to, amount)
local sweep = to.sweep

for _, key in ipairs(VALUES) do
out[key] = Lerp(amount, from[key], to[key])
end

for _, key in ipairs(DIRECTIONS) do
out[key] = P.MixDirection(from[key], to[key], amount, sweep and sweep[key])
end

return out
end


function P.Flutter(seed, time, speed)
return (math.sin(time * speed + seed) + 0.6 * math.sin(time * speed * 1.73 + seed * 2.1) + 0.4 * math.sin(time * speed * 2.89 + seed * 3.7)) / 2
end

