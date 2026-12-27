-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_lines.lua

local H = ParadoxMRP.Heliborne
local C, R = H.Config, H.Rope
local lines = {}


H.All = H.All or {}

local STYLE = {count = 36, radius = 1.15, sides = 8, texture = "models/prm/h06", tile = 11, screen = 0.0007}
local SMOOTH = 3
local LIGHT_PERIOD = 0.25
local VIEW_FAR = 9000 * 9000

local abs, sqrt, min, max, floor = math.abs, math.sqrt, math.min, math.max, math.floor
local scratch, lightPos, lightDir, groundEnd = Vector(), Vector(), Vector(), Vector()
local result = {}
local ground = {mask = MASK_SOLID_BRUSHONLY, output = result, endpos = groundEnd}
local ropeMaterial

local function material()
if ropeMaterial then return ropeMaterial end

ropeMaterial = CreateMaterial("marnal_heliborne_corde", "UnlitGeneric", {
["$basetexture"] = file.Exists("materials/" .. STYLE.texture .. ".vtf", "GAME") and STYLE.texture or "vgui/white",
["$vertexcolor"] = "1",
})

return ropeMaterial
end

local function bracketOf(state, model)
if IsValid(state.bracket) then return state.bracket end
if not util.IsValidModel(model) then return end

local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)

if not IsValid(ent) then return end

state.bracket = ent

return ent
end

local function stateOf(line)
local state = lines[line]

if state then return state end

local anchor = line:GetAnchor()
state = {
rope = R.New(STYLE.count, anchor.x, anchor.y, anchor.z), nextLight = 0, probe = 1,
light = {}, rx = {}, ry = {}, rz = {}, rv = {}, guide = 0,
}

for i = 1, 12 do state.light[i] = {0.5, 0.5, 0.5} end

lines[line] = state

return state
end

function H.ForgetLine(line)
H.All[line] = nil

local state = lines[line]

if not state then return end

SafeRemoveEntity(state.bracket)
lines[line] = nil
end


local function loadedPart(line, length)
local lowest = 0

for _, ply in player.Iterator() do
if H.Line(ply) == line then lowest = max(lowest, H.Along(ply) + C.handHeight) end
end

return min(lowest / max(length, 1), 1)
end


local function probeGround(state)
local rope = state.rope

for _ = 1, 4 do
local i = state.probe
state.probe = i % rope.count + 1
scratch:SetUnpacked(rope.x[i], rope.y[i], rope.z[i] + 60)
groundEnd:SetUnpacked(rope.x[i], rope.y[i], rope.z[i] - 160)
ground.start = scratch
util.TraceLine(ground)
rope.floor[i] = result.Hit and not result.StartSolid and result.HitPos.z + STYLE.radius or -1e9
end
end

local AXES = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}}

local function sampleLight(state, now)
if state.nextLight > now then return end

state.nextLight = now + LIGHT_PERIOD
local rope = state.rope

for band = 0, 2 do
local i = 1 + floor((rope.count - 1) * band / 2)
lightPos:SetUnpacked(rope.x[i], rope.y[i], rope.z[i] + 4)

for axis = 1, 4 do
lightDir:SetUnpacked(AXES[axis][1], AXES[axis][2], 0)
local color, slot = render.ComputeLighting(lightPos, lightDir), state.light[band * 4 + axis]
local dynamic = render.ComputeDynamicLighting(lightPos, lightDir)

slot[1] = min(max(color.x + dynamic.x, 0), 1) ^ 0.4545
slot[2] = min(max(color.y + dynamic.y, 0), 1) ^ 0.4545
slot[3] = min(max(color.z + dynamic.z, 0), 1) ^ 0.4545
end
end
end

local function lightAt(light, position, nx, ny)
local band = min(floor(position * 2), 1)
local mix = position * 2 - band
local a, b = nx > 0 and 1 or 3, ny > 0 and 2 or 4
local wa = nx * nx / max(nx * nx + ny * ny, 0.0001)
local r, g, bl = 0, 0, 0

for step = 0, 1 do
local w = step == 0 and 1 - mix or mix
local la, lb = light[(band + step) * 4 + a], light[(band + step) * 4 + b]
r = r + w * (la[1] * wa + lb[1] * (1 - wa))
g = g + w * (la[2] * wa + lb[2] * (1 - wa))
bl = bl + w * (la[3] * wa + lb[3] * (1 - wa))
end

return r * 255, g * 255, bl * 255
end

local COS, SIN = {}, {}

for sides = 3, 8 do
COS[sides], SIN[sides] = {}, {}

for i = 0, sides do
COS[sides][i], SIN[sides][i] = math.cos(i / sides * math.pi * 2), math.sin(i / sides * math.pi * 2)
end
end


local function buildRings(state, fixed, anchor, tip, length)
local rope, rx, ry, rz, rv = state.rope, state.rx, state.ry, state.rz, state.rv
local n = rope.count
local px, py, pz = state.px or {}, state.py or {}, state.pz or {}
state.px, state.py, state.pz = px, py, pz
local mix = rope.left / R.STEP

for i = 1, n do
px[i] = rope.ox[i] + (rope.x[i] - rope.ox[i]) * mix
py[i] = rope.oy[i] + (rope.y[i] - rope.oy[i]) * mix
pz[i] = rope.oz[i] + (rope.z[i] - rope.oz[i]) * mix
end

if fixed then
px[1], py[1], pz[1] = anchor.x, anchor.y, anchor.z
local reach = anchor:Distance(tip)


for i = 2, n do
local at = (i - 1) / (n - 1)

if at > state.guide then break end

local along = min(at * length / max(reach, 1), 1)
px[i] = anchor.x + (tip.x - anchor.x) * along
py[i] = anchor.y + (tip.y - anchor.y) * along
pz[i] = anchor.z + (tip.z - anchor.z) * along
end
end

local count = 0

for i = 1, n - 1 do
local a, d = max(i - 1, 1), min(i + 2, n)

local parts = i / (n - 1) < state.guide and 1 or SMOOTH

for step = 0, parts - 1 do
local t = step / parts
local t2, t3 = t * t, t * t * t
local wa, wb = -0.5 * t3 + t2 - 0.5 * t, 1.5 * t3 - 2.5 * t2 + 1
local wc, wd = -1.5 * t3 + 2 * t2 + 0.5 * t, 0.5 * t3 - 0.5 * t2
count = count + 1
rv[count] = (i - 1 + t) / (n - 1)
rx[count] = px[a] * wa + px[i] * wb + px[i + 1] * wc + px[d] * wd
ry[count] = py[a] * wa + py[i] * wb + py[i + 1] * wc + py[d] * wd
rz[count] = pz[a] * wa + pz[i] * wb + pz[i + 1] * wc + pz[d] * wd
end
end

count = count + 1
rx[count], ry[count], rz[count], rv[count] = px[n], py[n], pz[n], 1

return count
end

local previous, current = {}, {}

for i = 0, 8 do previous[i], current[i] = {}, {} end

local function vertex(point, u, v)
scratch:SetUnpacked(point[1], point[2], point[3])
mesh.Position(scratch)
mesh.TexCoord(0, u, v)
mesh.Color(point[4], point[5], point[6], 255)
mesh.AdvanceVertex()
end

local function drawTube(state, count, length, eye)
local rx, ry, rz = state.rx, state.ry, state.rz
local middle = floor(count * 0.5)
local dx, dy, dz = rx[middle] - eye.x, ry[middle] - eye.y, rz[middle] - eye.z
local sides = dx * dx + dy * dy + dz * dz > 4000000 and 4 or STYLE.sides
local cos, sin = COS[sides], SIN[sides]
local tile, rv = length / STYLE.tile, state.rv


local ux, uy, uz = 1, 0, 0
render.SetMaterial(material())
mesh.Begin(MATERIAL_QUADS, (count - 1) * sides)

for ring = 1, count do
local a, b = max(ring - 1, 1), min(ring + 1, count)
local tx, ty, tz = rx[b] - rx[a], ry[b] - ry[a], rz[b] - rz[a]
local size = sqrt(tx * tx + ty * ty + tz * tz)

if size < 0.001 then tx, ty, tz = 0, 0, -1 else tx, ty, tz = tx / size, ty / size, tz / size end

local dot = ux * tx + uy * ty + uz * tz
ux, uy, uz = ux - tx * dot, uy - ty * dot, uz - tz * dot
size = sqrt(ux * ux + uy * uy + uz * uz)

if size < 0.05 then

if abs(tx) < 0.8 then ux, uy, uz = 1 - tx * tx, -tx * ty, -tx * tz else ux, uy, uz = -ty * tx, 1 - ty * ty, -ty * tz end

size = sqrt(ux * ux + uy * uy + uz * uz)
end

ux, uy, uz = ux / size, uy / size, uz / size
local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
local cx, cy, cz = rx[ring], ry[ring], rz[ring]
dx, dy, dz = cx - eye.x, cy - eye.y, cz - eye.z
local radius = max(STYLE.radius, sqrt(dx * dx + dy * dy + dz * dz) * STYLE.screen)

for side = 0, sides do
local nx = ux * cos[side] + wx * sin[side]
local ny = uy * cos[side] + wy * sin[side]
local nz = uz * cos[side] + wz * sin[side]
local point = current[side]
point[1], point[2], point[3] = cx + nx * radius, cy + ny * radius, cz + nz * radius
point[4], point[5], point[6] = lightAt(state.light, rv[ring], nx, ny)
end

if ring > 1 then
local v0, v1 = rv[ring - 1] * tile, rv[ring] * tile

for side = 0, sides - 1 do
local u0, u1 = side / sides, (side + 1) / sides

vertex(current[side], u0, v1)
vertex(current[side + 1], u1, v1)
vertex(previous[side + 1], u1, v0)
vertex(previous[side], u0, v0)
end
end

previous, current = current, previous
end

mesh.End()
end

local function placeBracket(line, state)
local vehicle = line:GetVehicle()
local spec = H.Spec(vehicle)
local bracket = spec and bracketOf(state, spec.bracket)

if not bracket then return end

local mount = spec.brackets[line:GetSlot()]
state.mountAngle = state.mountAngle or Angle(0, mount[2], 0)
bracket:SetPos(vehicle:LocalToWorld(mount[1]))
bracket:SetAngles(vehicle:LocalToWorldAngles(state.mountAngle))
end

local lastFrame = -1

local function advance(now, dt)
for line, state in pairs(lines) do
if not IsValid(line) then
H.ForgetLine(line)

continue
end

local cut = line:GetCutAt() > 0
local anchor, tip = line:GetAnchor(), line:GetPos()
local length = max(line:GetLength(), 2)

state.guide = math.Approach(state.guide, cut and 0 or loadedPart(line, length), dt * 2.5)
state.fixed, state.anchor, state.tip, state.length = not cut, anchor, tip, length
probeGround(state)
R.Advance(state.rope, dt, length, state.fixed, anchor.x, anchor.y, anchor.z,
tip.x, tip.y, tip.z, state.guide, cut and 0 or 95)
sampleLight(state, now)

if cut then SafeRemoveEntity(state.bracket) else placeBracket(line, state) end
end
end

hook.Add("PreRender", "ParadoxMRP:HeliborneLines", function()
for line in pairs(H.All) do
if IsValid(line) and line:GetSlot() > 0 and (line:GetCutAt() > 0 or IsValid(line:GetVehicle())) then stateOf(line) end
end

if next(lines) == nil or lastFrame == FrameNumber() then return end

lastFrame = FrameNumber()
advance(CurTime(), min(FrameTime(), 0.1))
end)

hook.Add("PostDrawOpaqueRenderables", "ParadoxMRP:HeliborneLines", function(depth, skybox)
if depth or skybox or next(lines) == nil then return end

local eye = EyePos()

for line, state in pairs(lines) do
if state.anchor and eye:DistToSqr(state.tip) < VIEW_FAR then
local count = buildRings(state, state.fixed, state.anchor, state.tip, state.length)
drawTube(state, count, state.length, eye)
end
end
end)


local PUFFS, RING = 34, 257
local SMOKE = {}

for i = 1, 9 do SMOKE[i] = "particle/smokesprites_000" .. i end


local function lift(height)
return function(puff)
local position = puff:GetPos()
local first, grown = puff:GetStartSize(), puff:GetLifeTime() / puff:GetDieTime()
position.z = height + (first + (puff:GetEndSize() - first) * grown) * 0.68
puff:SetPos(position)
puff:SetNextThink(CurTime())
end
end

net.Receive("ParadoxMRP:HeliborneSmoke", function()
local origin = net.ReadVector()
local emitter = ParticleEmitter(origin)

if not emitter then return end

local wind = VectorRand() * 14
wind.z = 2

for i = 1, PUFFS do
local angle = i / PUFFS * math.pi * 2 + math.Rand(-0.1, 0.1)
local out = Vector(math.cos(angle), math.sin(angle), 0)
local puff = emitter:Add(SMOKE[math.random(#SMOKE)], origin + out * 40 + Vector(0, 0, 20))

if puff then
local shade = math.random(178, 205)

puff:SetVelocity(out * RING * math.Rand(0.95, 1.2) * 1.6 + wind)
puff:SetAirResistance(90)
puff:SetDieTime(math.Rand(7, 9.5))
puff:SetStartAlpha(150)
puff:SetEndAlpha(0)
puff:SetStartSize(30)
puff:SetEndSize(math.Rand(95, 125))
puff:SetRoll(math.Rand(0, 360))
puff:SetRollDelta(math.Rand(-0.12, 0.12))
puff:SetColor(shade, shade, shade)
puff:SetLighting(false)
puff:SetThinkFunction(lift(origin.z + math.Rand(-4, 8)))
puff:SetNextThink(CurTime())
end
end

emitter:Finish()
end)

