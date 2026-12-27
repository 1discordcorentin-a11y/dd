-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_rope.lua

local H = ParadoxMRP.Heliborne
local R = {}
H.Rope = R

R.STEP = 1 / 60
local GRAVITY = 600
local sqrt, exp, sin = math.sqrt, math.exp, math.sin

function R.New(count, x, y, z)
local rope = {count = count, time = 0, left = 0, x = {}, y = {}, z = {}, ox = {}, oy = {}, oz = {}, floor = {}}

for i = 1, count do
rope.x[i], rope.y[i], rope.z[i] = x, y, z - i * 0.1
rope.ox[i], rope.oy[i], rope.oz[i] = rope.x[i], rope.y[i], rope.z[i]
rope.floor[i] = -1e9
end

return rope
end



function R.Step(rope, length, fixed, ax, ay, az, tx, ty, tz, guide, wash)
local n, dt = rope.count, R.STEP
local x, y, z, ox, oy, oz, floor = rope.x, rope.y, rope.z, rope.ox, rope.oy, rope.oz, rope.floor
local rest = length / (n - 1)
local slow = exp(-0.9 * dt)
local stiff = rest * 1.85
rope.time = rope.time + dt
local t = rope.time

for i = 1, n do
local vx, vy, vz = (x[i] - ox[i]) * slow, (y[i] - oy[i]) * slow, (z[i] - oz[i]) * slow
ox[i], oy[i], oz[i] = x[i], y[i], z[i]


local force = wash * (i / n) * dt * dt
x[i] = x[i] + vx + sin(t * 3.1 - i * 0.45) * force
y[i] = y[i] + vy + sin(t * 2.3 - i * 0.38 + 1.7) * force
z[i] = z[i] + vz - GRAVITY * dt * dt

if z[i] < floor[i] then
z[i] = floor[i]

ox[i], oy[i] = x[i] - (x[i] - ox[i]) * 0.35, y[i] - (y[i] - oy[i]) * 0.35
oz[i] = z[i]
end
end


local gx, gy, gz = tx - ax, ty - ay, tz - az
local reach = sqrt(gx * gx + gy * gy + gz * gz)

if reach > 0.01 then gx, gy, gz = gx / reach, gy / reach, gz / reach end

for _ = 1, 8 do
if fixed then x[1], y[1], z[1] = ax, ay, az end

for i = 2, n do
local a = i - 1
local dx, dy, dz = x[i] - x[a], y[i] - y[a], z[i] - z[a]
local distance = sqrt(dx * dx + dy * dy + dz * dz)

if distance > rest and distance > 0.0001 then
local pull = (distance - rest) / distance
local up = a == 1 and fixed and 0 or 0.5
local down = 1 - up
x[a], y[a], z[a] = x[a] + dx * pull * up, y[a] + dy * pull * up, z[a] + dz * pull * up
x[i], y[i], z[i] = x[i] - dx * pull * down, y[i] - dy * pull * down, z[i] - dz * pull * down
end
end


for i = 3, n do
local a = i - 2
local dx, dy, dz = x[i] - x[a], y[i] - y[a], z[i] - z[a]
local distance = sqrt(dx * dx + dy * dy + dz * dz)

if distance < stiff and distance > 0.0001 then
local push = (stiff - distance) / distance * 0.25
x[a], y[a], z[a] = x[a] - dx * push, y[a] - dy * push, z[a] - dz * push
x[i], y[i], z[i] = x[i] + dx * push, y[i] + dy * push, z[i] + dz * push
end
end
end

if fixed then
x[1], y[1], z[1] = ax, ay, az

for i = 2, n do
local along = rest * (i - 1)


local dx, dy, dz = x[i] - ax, y[i] - ay, z[i] - az
local distance = sqrt(dx * dx + dy * dy + dz * dz)

if distance > along and distance > 0.0001 then
local scale = along / distance
x[i], y[i], z[i] = ax + dx * scale, ay + dy * scale, az + dz * scale
end

if (i - 1) / (n - 1) <= guide then
x[i] = x[i] + (ax + gx * along - x[i]) * 0.85
y[i] = y[i] + (ay + gy * along - y[i]) * 0.85
z[i] = z[i] + (az + gz * along - z[i]) * 0.85
end
end
end

for i = fixed and 2 or 1, n do
if z[i] < floor[i] then z[i] = floor[i] end
end
end

function R.Advance(rope, dt, ...)
rope.left = math.min(rope.left + dt, R.STEP * 5)

while rope.left >= R.STEP do
rope.left = rope.left - R.STEP
R.Step(rope, ...)
end
end

