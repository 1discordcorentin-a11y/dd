-- oink.industries
-- lua source: @marnal_caesar/cl_artillery.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local M = MarnalCaesar
local C = M.Config

function M.MapMetersPerUnit()
return M.F4Bounds and 1/52.5 or C.MetersPerUnit
end
local Solids = include("marnal_caesar/cl_bsp_solids.lua")
M.MapSolids=Solids
local green = Color(136, 204, 145)
local orange = Color(235, 170, 75)
local blocked = Color(244, 122, 111)
local active
local drawnFrame
local animatePDA = CreateClientConVar("marnal_caesar_pda_animation", "1", true, false,
"Jouer les animations de la tablette de tir")
local pdaPath = "models/marnal/vehicules/mrp/f020649e2433aaae3837621f.mdl"

local function motionEnabled()
local setting = GetConVar("marnal_ui_reduce_motion")
return animatePDA:GetBool() and (not setting or not setting:GetBool())
end

local function ease(value)
value = math.Clamp(value, 0, 1)
return value * value * (3 - 2 * value)
end

local function state(vehicle)
vehicle.MarnalMap = vehicle.MarnalMap or {
center = vehicle:GetPos() + vehicle:GetForward() * 2000,
height = 2600,
wantedHeight = 2600,
yaw = vehicle:GetAngles().y,
tilt = 56,
velocity = Vector(),
nextSend = 0,
focus = 0
}
return vehicle.MarnalMap
end

local function mapRequested(vehicle, ply)
return not M.Console and vehicle:GetSupports() and ply.lvsKeyDown and ply:lvsKeyDown("ZOOM")
end

local function pan(vehicle, s, offset)
local origin = vehicle:GetPos()
local nextCenter = (s.wantedCenter or s.center) + offset
local delta = nextCenter - origin
delta.z = 0
if delta:Length2DSqr() > M.MaxRange() ^ 2 then nextCenter = origin + delta:GetNormalized() * M.MaxRange() end
s.wantedCenter = nextCenter
end

hook.Add("InputMouseApply", "MarnalCaesar.TabletMouse", function(cmd, dx, dy)
local ply = LocalPlayer()
if not IsValid(ply) then return end
local vehicle = ply.lvsGetVehicle and ply:lvsGetVehicle()
if not IsValid(vehicle) or not vehicle.MarnalArtillery or ply:GetVehicle() ~= vehicle:GetGunnerSeat()
or vgui.CursorVisible() or not mapRequested(vehicle, ply) then return end
local s = state(vehicle)
if input.IsMouseDown(MOUSE_MIDDLE) then
s.wantedYaw = ((s.wantedYaw or s.yaw) - dx * .23) % 360
s.wantedTilt = math.Clamp((s.wantedTilt or s.tilt) + dy * .18, 38, 86)
else
local heading = Angle(0, s.yaw, 0)
local units = s.height / math.max(ScrH(), 1) * .9
pan(vehicle, s, heading:Right() * (dx * units)
- heading:Forward() * (dy * units / math.sin(math.rad(s.tilt))))
end
cmd:SetMouseX(0)
cmd:SetMouseY(0)
return true
end)

function M.View(vehicle, ply, pos, angles, fov, pod)
if M.Console then return M.Console.View(vehicle, ply, pos, angles, fov, pod) end
local requested = mapRequested(vehicle, ply)
local s = vehicle.MarnalMap
if not s and not requested then return vehicle:LVSCalcView(ply, pos, angles, fov, pod) end
s = s or state(vehicle)
local frame = FrameNumber()
local dt = math.min(RealFrameTime(), 0.05)
if s.frame ~= frame then
s.frame = frame
local desired = requested and 1 or 0
local elapsed = math.min(RealFrameTime(), .10)
s.focus = motionEnabled() and math.Approach(s.focus or 0, desired, elapsed / (requested and .84 or .55)) or desired
end
if not requested and s.focus == 0 then
if active == vehicle then active = nil end
return vehicle:LVSCalcView(ply, pos, angles, fov, pod)
end
active, drawnFrame = vehicle, frame

if requested and s.inputFrame ~= frame then
s.inputFrame = frame
local speed = C.MapSpeed * (input.IsKeyDown(KEY_LSHIFT) and 2 or 1)
local move = Vector()
if not vgui.CursorVisible() then
if input.IsKeyDown(KEY_W) or input.IsKeyDown(KEY_Z) then move.x = move.x + 1 end
if input.IsKeyDown(KEY_S) then move.x = move.x - 1 end
if input.IsKeyDown(KEY_A) or input.IsKeyDown(KEY_Q) then move.y = move.y + 1 end
if input.IsKeyDown(KEY_D) then move.y = move.y - 1 end
local turn = (input.IsKeyDown(KEY_RIGHT) and 1 or 0) - (input.IsKeyDown(KEY_LEFT) and 1 or 0)
local incline = (input.IsKeyDown(KEY_UP) and 1 or 0) - (input.IsKeyDown(KEY_DOWN) and 1 or 0)
s.wantedYaw = ((s.wantedYaw or s.yaw) + turn * 80 * dt) % 360
s.wantedTilt = math.Clamp((s.wantedTilt or s.tilt) + incline * 42 * dt, 38, 86)
end

if move:LengthSqr() > 0 then
move:Normalize()
move:Rotate(Angle(0, s.yaw or 0, 0))
end
local a = 1 - math.exp(-C.MapDamping * dt)
local nextCenter, nextVelocity = M.DampedMotion(s.center, s.velocity or vector_origin, move * speed, dt, C.MapDamping)
s.velocity = nextVelocity
pan(vehicle, s, nextCenter - s.center)
local tracking = 1 - math.exp(-38 * dt)
local wantedCenter = s.wantedCenter or s.center
s.center = wantedCenter:DistToSqr(s.center) < .25 and wantedCenter or LerpVector(tracking, s.center, wantedCenter)
local yaw = s.wantedYaw or s.yaw
local yawDelta = math.AngleDifference(yaw, s.yaw)
s.yaw = math.abs(yawDelta) < .01 and yaw or (s.yaw + yawDelta * tracking) % 360
local tilt = s.wantedTilt or s.tilt
s.tilt = math.abs(tilt - s.tilt) < .01 and tilt or Lerp(tracking, s.tilt, tilt)
s.height = math.abs(s.height - s.wantedHeight) < .5 and s.wantedHeight or Lerp(a, s.height, s.wantedHeight)
local now = RealTime()
if not s.tracedCenter or s.tracedCenter:DistToSqr(s.center) > .0001 then
local anchor = Vector(s.center.x, s.center.y, vehicle:GetPos().z)
local ground = M.TraceTerrain(anchor + Vector(0, 0, 4500), anchor - Vector(0, 0, 16000))
s.tracedCenter, s.lastPan = s.center, now
s.target = ground.Hit and not ground.StartSolid and not ground.HitSky and ground.HitPos or nil
end
if now >= s.nextSend and (s.sentTarget ~= s.target or now >= (s.resendTarget or 0)) then
s.nextSend, s.sentTarget, s.resendTarget = now + .12, s.target, now + .55
net.Start("MarnalCaesar.Target")
net.WriteEntity(vehicle)
net.WriteBool(s.target ~= nil)
if s.target then net.WriteVector(s.target) end
net.SendToServer()
end
elseif not requested then
s.velocity = vector_origin
s.wantedCenter, s.wantedYaw, s.wantedTilt = s.center, s.yaw, s.tilt
end


local look = motionEnabled() and ease((s.focus - .18) / .82) or 0
local view = vehicle:LVSCalcView(ply, pos, angles, fov, pod)
return {
origin = LerpVector(ease(s.focus * 2), view.origin, pos) + angles:Forward() * (2 * look),
angles = Angle(Lerp(look, angles.p, 16), angles.y, angles.r),
fov = fov, drawviewer = false
}
end

hook.Add("PlayerBindPress", "MarnalCaesar.Zoom", function(ply, bind, pressed)
local vehicle = ply.lvsGetVehicle and ply:lvsGetVehicle()
if not IsValid(vehicle) or not vehicle.MarnalArtillery or ply:GetVehicle() ~= vehicle:GetGunnerSeat() then return end
if not mapRequested(vehicle, ply) then return end
if bind == "+menu" or bind == "gmod_undo" then return true end
if not pressed then return end
local s = state(vehicle)
if string.find(bind, "invnext", 1, true) then
s.wantedHeight = math.Clamp(s.wantedHeight * 1.15, C.MinZoom, C.MaxZoom)
return true
end

if string.find(bind, "invprev", 1, true) then
s.wantedHeight = math.Clamp(s.wantedHeight / 1.15, C.MinZoom, C.MaxZoom)
return true
end
end)

local function stroke(points, width, color)
surface.SetDrawColor(color)
draw.NoTexture()
for i = 2, #points do
local a, b = points[i - 1], points[i]
local dx, dy = b.x - a.x, b.y - a.y
local length = math.sqrt(dx * dx + dy * dy)
if length > .01 then
local x, y = -dy / length * width / 2, dx / length * width / 2
surface.DrawPoly({
{x = a.x - x, y = a.y - y}, {x = b.x - x, y = b.y - y},
{x = b.x + x, y = b.y + y}, {x = a.x + x, y = a.y + y}
})
end
end
end

local outline = Color(18, 19, 15, 230)
local function markedLine(points, width, color)
stroke(points, width + 3, outline)
stroke(points, width, color)
end

local function sectorOverview(vehicle, s, width, ui, theme, accent, font, targetColor)
local x, y, w, h = width - 232, 22, 208, 180
local plate = theme and theme.background or outline
if ui then ui.DrawPlate(x, y, w, h, plate) else draw.RoundedBox(8, x, y, w, h, plate) end
draw.SimpleText("SECTEUR DE TIR", font, x + 12, y + 10, accent)
draw.SimpleText("+X ↑  +Y ←", font, x + w - 12, y + 10, accent, TEXT_ALIGN_RIGHT)

local cx, cy = x + w / 2, y + h / 2 + 8
local radius = 53
local heading = vehicle:GetAngles().y
local function point(degrees, r)
local a = math.rad(degrees)
return {x = cx - math.sin(a) * r, y = cy - math.cos(a) * r}
end
local arc = {}
for i = 0, 20 do arc[i + 1] = point(heading + C.MaxTraverse * (i / 10 - 1), radius) end
local origin = {x = cx, y = cy}
surface.SetDrawColor(accent.r, accent.g, accent.b, 74)
draw.NoTexture()
for i = 2, #arc do surface.DrawPoly({origin, arc[i], arc[i - 1]}) end
markedLine(arc, 2, accent)
markedLine({arc[1], origin, arc[#arc]}, 2, accent)
surface.SetDrawColor(accent)
surface.DrawRect(cx - 2, cy - 2, 4, 4)

if s.target then
local relative = s.target - vehicle:GetPos()
local cursor = point(relative:Angle().y, radius * math.Clamp(relative:Length2D() / M.MaxRange(), .04, 1))
surface.SetDrawColor(targetColor)
surface.DrawRect(cursor.x - 2, cursor.y - 2, 5, 5)
end
draw.SimpleText(string.format("±%d°   •   Portée max. %.0f m", C.MaxTraverse, M.MaxRange() * M.MapMetersPerUnit()),
font, cx, y + h - 24, accent, TEXT_ALIGN_CENTER)
end

local function terrainAt(x, y, reference)
local tr = M.TraceTerrain(Vector(x, y, reference + 4500), Vector(x, y, math.max(reference - 16000, -16382)))
if tr.StartSolid or tr.HitSky then
tr = M.TraceTerrain(Vector(x, y, reference + 1024), Vector(x, y, math.max(reference - 16000, -16382)))
end
if not tr.Hit or tr.HitSky or tr.StartSolid then return false end
local texture = string.lower(tr.HitTexture or "")
if texture == "**displacement**" or bit.band(tr.DispFlags or 0, 1) ~= 0 then
return {z = tr.HitPos.z, natural = true}
end
local roof = texture:find("roof", 1, true) or texture:find("shingle", 1, true)
local built = tr.MatType == MAT_CONCRETE or tr.MatType == MAT_METAL or tr.MatType == MAT_WOOD
or tr.MatType == MAT_TILE or texture:find("building", 1, true)
return {z = tr.HitPos.z, roof = roof, flat = built and tr.HitNormal.z > .95}
end

local terrainMaterial = CreateMaterial("marnal_caesar_relief", "UnlitGeneric", {
["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$nocull"] = "1"
})
local identityMatrix = Matrix()
local terrainTarget, terrainTexture, terrainRaster
local contourMaterial = CreateMaterial("marnal_caesar_contours", "UnlitGeneric", {
["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
["$translucent"] = "1", ["$nocull"] = "1"
})
local directions = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
local landmarks
local architecture = {}
local matteScenery = CreateMaterial("marnal_caesar_matte_scenery", "VertexLitGeneric", {
["$basetexture"] = "vgui/white", ["$model"] = "1"
})
local landmarkNames = {
guardtower_top_cone = "MIRADOR", radio_tower = "TOUR RADIO",
watertower = "CHÂTEAU D’EAU", roof_tower = "TOUR", silo_01 = "SILO"
}

local architectureNames = {
"guardtower_", "building", "barrack", "hangar", "house", "roof", "city_walls_", "warehouse",
"shootingrang_detail_wall", "farm_", "supportwall_", "metalcanopy", "shed_frame", "bunker", "bridge"
}

local excludedScenery = {
"interior", "foliage", "/tree", "_tree", "pine", "spruce", "bush", "shrub", "vehicle", "carriage",
"truck", "jeep", "aircraft", "helicopter", "bus_", "wreck", "prop_ragdoll", "rock", "boulder", "cliff"
}

local function largeScenery(path)
local mdl = file.Open(path, "rb", "GAME")
if not mdl then return false end
local extent
if mdl:Size() >= 152 and mdl:Read(4) == "IDST" then

mdl:Seek(104)
local low = Vector(mdl:ReadFloat(), mdl:ReadFloat(), mdl:ReadFloat())
local high = Vector(mdl:ReadFloat(), mdl:ReadFloat(), mdl:ReadFloat())
if M.FiniteVector(low) and M.FiniteVector(high) then extent = high - low end
end
mdl:Close()
if not extent then return false end
local width, length = math.min(extent.x, extent.y), math.max(extent.x, extent.y)
return width > 0 and extent.z >= 0 and (length >= 384 and (width >= 128 or extent.z >= 128)
or extent.z >= 300 and width >= 50)
end

local function sceneryEntry(path, label)
if not path:match("^models/[%w_/%.%-]+%.mdl$") or path:find("..", 1, true) then return end
for _, pattern in ipairs(excludedScenery) do
if path:find(pattern, 1, true) then return end
end
if label then return {path = path, label = label} end
local name = path:match("/([^/]+)%.mdl$")
for _, pattern in ipairs(architectureNames) do
if name:find(pattern, 1, true) then return {path = path} end
end
if largeScenery(path) then return {path = path} end
end

local function staticLandmarks()
if landmarks then return landmarks end
landmarks = {}
local map = game.GetMap()
if not map:match("^[%w_%-]+$") then return landmarks end
local bsp = file.Open("maps/" .. map .. ".bsp", "rb", "GAME")
if not bsp then return landmarks end
local size = bsp:Size()
local function readProps()
if size < 1036 or bsp:Read(4) ~= "VBSP" then return end
bsp:Seek(8 + 35 * 16)
local gameOffset, gameSize = bsp:ReadLong(), bsp:ReadLong()
if gameOffset < 1036 or gameSize < 4 or gameOffset + gameSize > size then return end
bsp:Seek(gameOffset)
local count = bsp:ReadLong()
if count < 1 or count > 256 or 4 + count * 16 > gameSize then return end
for _ = 1, count do
local id, flags = bsp:Read(4), bsp:ReadUShort()
local version, offset, length = bsp:ReadUShort(), bsp:ReadLong(), bsp:ReadLong()
if id ~= "prps" or flags ~= 0 or version < 4 or version > 13 then continue end
local endOffset = offset + length
if offset < 1036 or length < 12 or endOffset > size then return end
bsp:Seek(offset)
local names = bsp:ReadLong()
if names < 1 or names > 4096 or offset + 12 + names * 128 > endOffset then return end
local match = {}
for i = 0, names - 1 do
local path = bsp:Read(128):match("^[^%z]*"):lower()
local label
for model, caption in pairs(landmarkNames) do
if path:find(model, 1, true) then label = caption break end
end
match[i] = sceneryEntry(path, label)
end
if not next(match) then return end
local leaves = bsp:ReadLong()
local propsOffset = bsp:Tell() + leaves * 2
if leaves < 0 or propsOffset + 4 > endOffset then return end
bsp:Seek(propsOffset)
local props = bsp:ReadLong()
if props < 1 or props > 50000 then return end
local stride = (endOffset - propsOffset - 4) / props
if stride % 1 ~= 0 or stride < 56 or stride > 128 then return end
for i = 0, props - 1 do
local record = propsOffset + 4 + i * stride
bsp:Seek(record + 24)
local model = match[bsp:ReadUShort()]
if not model then continue end
bsp:Seek(record)
local position = Vector(bsp:ReadFloat(), bsp:ReadFloat(), bsp:ReadFloat())
if M.FiniteVector(position) then
local angles = Angle(bsp:ReadFloat(), bsp:ReadFloat(), bsp:ReadFloat())
local entry = {pos = position, angles = angles, label = model.label, path = model.path}
architecture[#architecture + 1] = entry
if entry.label then landmarks[#landmarks + 1] = entry end
end
end
return
end
end
readProps()
bsp:Close()
return landmarks
end

local function drawStaticArchitecture(center, extentX, extentY, visible)
staticLandmarks()
local drawn, loading, loadBudget = 0, false, 2
local red, green, blue = render.GetColorModulation()
render.SuppressEngineLighting(true)
render.ResetModelLighting(.43, .41, .37)
render.SetModelLighting(BOX_TOP, .79, .74, .64)
render.SetModelLighting(BOX_FRONT, .64, .59, .50)
render.MaterialOverride(matteScenery)
for _, entry in ipairs(architecture) do
if math.abs(entry.pos.x - center.x) > extentX or math.abs(entry.pos.y - center.y) > extentY then continue end
if Solids.EdgeDistance(entry.pos.x, entry.pos.y) < -512 then continue end
if entry.model == nil then
if loadBudget == 0 then loading = true continue end
loadBudget = loadBudget - 1
entry.model = false
if file.Exists(entry.path, "GAME") then
local model = ClientsideModel(MarnalPackChemins.Model(entry.path), RENDERGROUP_OTHER)
if IsValid(model) then
model:SetNoDraw(true)
model:SetPos(entry.pos)
model:SetAngles(entry.angles)
if model.SetLOD then model:SetLOD(0) end
entry.model = model
local mins,maxs=model:GetRenderBounds()
entry.radius=Vector(math.max(math.abs(mins.x),math.abs(maxs.x)),
math.max(math.abs(mins.y),math.abs(maxs.y)),math.max(math.abs(mins.z),math.abs(maxs.z))):Length()
end
end
end
if IsValid(entry.model) and (not visible or visible(entry.pos,entry.radius)) then
if entry.path:find("roof", 1, true) or entry.path:find("guardtower_top_cone", 1, true) then
render.SetColorModulation(.80, .70, .54)
else
render.SetColorModulation(.80, .79, .70)
end
entry.model:DrawModel()
drawn = drawn + 1
end
end
render.MaterialOverride()
render.SetColorModulation(red, green, blue)
render.SuppressEngineLighting(false)
return drawn, loading
end

hook.Add("ShutDown", "MarnalCaesar.ClearStaticArchitecture", function()
for _, entry in ipairs(architecture) do
if IsValid(entry.model) then entry.model:Remove() end
end
end)

local function addContours(bands, a, b, c, interval, field)
local low, high = math.min(a[field], b[field], c[field]), math.max(a[field], b[field], c[field])
if field == "roof" then high = math.min(high, .5) end
local stride = high - low > interval * 40 and 5 or 1
local first = (math.floor(low / (interval * stride)) + 1) * stride
for band = first, math.floor(high / interval), stride do
local level = band * interval
local line = bands[band] or {}
bands[band] = line
local function edge(u, v)
if (u[field] < level) == (v[field] < level) then return end
local t = (level - u[field]) / (v[field] - u[field])
local x, y = Lerp(t, u.x, v.x), Lerp(t, u.y, v.y)
local key = string.format("%.2f %.2f", x + .001, y + .001)
local node = line[key] or {x = x, y = y, z = Lerp(t, u.z, v.z), neighbors = {}}
line[key] = node
return node
end
local p = edge(a, b)
local q = edge(b, c)
local r = edge(c, a)
local from, to = p or q, r or q
if from and to and from ~= to then
local link = {}
from.neighbors[#from.neighbors + 1] = {point = to, link = link}
to.neighbors[#to.neighbors + 1] = {point = from, link = link}
end
end
end

local function roundContours(bands, roof, pause)
local lines = {}
for band, nodes in pairs(bands) do
local function trace(first)
local points = {first}
local node = first
while true do
local nextPoint
for _, neighbor in ipairs(node.neighbors) do
if not neighbor.link.used then
neighbor.link.used = true
nextPoint = neighbor.point
break
end
end
if not nextPoint then break end
points[#points + 1] = nextPoint
node = nextPoint
if node == first then break end
end
if #points < 2 then return end
local closed = points[#points] == first


for _ = 1, roof and 1 or 2 do
local smooth = closed and {} or {points[1]}
for i = 2, #points do
local a, b = points[i - 1], points[i]
smooth[#smooth + 1] = {x = Lerp(.20, a.x, b.x), y = Lerp(.20, a.y, b.y), z = Lerp(.20, a.z, b.z)}
smooth[#smooth + 1] = {x = Lerp(.80, a.x, b.x), y = Lerp(.80, a.y, b.y), z = Lerp(.80, a.z, b.z)}
end
smooth[#smooth + 1] = closed and smooth[1] or points[#points]
points = smooth
end
lines[#lines + 1] = {major = band % 5 == 0, points = points, roof = roof}
end
for _, node in pairs(nodes) do
if #node.neighbors == 1 then trace(node) end
end
for _, node in pairs(nodes) do
pause()
trace(node)
end
end
return lines
end

local function contourMeshes(lines, roofs, scale, meshes, pause)
local vertices = {}
local function flush()
if #vertices == 0 then return end
local object = Mesh(contourMaterial)
object:BuildFromTriangles(vertices)
meshes[#meshes + 1] = object
vertices = {}
end
local function normal(a, b)
local dx, dy = b.x - a.x, b.y - a.y
local length = math.max(.001, math.sqrt(dx * dx + dy * dy))
return -dy / length, dx / length
end
local function strokePath(line)
local points = line.points
local closed = points[1] == points[#points]
local color = line.roof and Color(244, 198, 127, 208)
or line.major and Color(227, 220, 167, 185) or Color(190, 194, 139, 126)
local transparent = Color(color.r, color.g, color.b, 0)
local inner = (line.roof and .65 or line.major and .45 or .25) / scale
local outer = inner + .85 / scale
local previous
for i, point in ipairs(points) do
if i % 64 == 0 then pause() end
local a = points[i - 1] or (closed and points[#points - 1] or point)
local b = points[i + 1] or (closed and points[2] or point)
local ax, ay = normal(a, point)
local bx, by = normal(point, b)
local nx, ny = ax + bx, ay + by
local length = math.max(.001, math.sqrt(nx * nx + ny * ny))
local current = {}
for j, width in ipairs({-outer, -inner, inner, outer}) do
current[j] = {pos = Vector(point.x + nx / length * width, point.y + ny / length * width, point.z + 8),
u = 0, v = 0, color = (j == 1 or j == 4) and transparent or color}
end
if previous then
for j = 1, 3 do
local count = #vertices
vertices[count + 1], vertices[count + 2], vertices[count + 3] = previous[j], current[j], current[j + 1]
vertices[count + 4], vertices[count + 5], vertices[count + 6] = previous[j], current[j + 1], previous[j + 1]
end
if #vertices >= 45000 then flush() end
end
previous = current
end
end
for _, line in ipairs(lines) do pause() strokePath(line) end
for _, line in ipairs(roofs) do pause() strokePath(line) end
flush()
return meshes
end

local function highStructures(nodes, nx, ny, step)
local structures = {}
for i = 0, nx do
for j = 0, ny do
local first = nodes[i][j]
if not first or first.roof == 0 or first.visited then continue end
first.visited = true
local queue, cursor = {{i, j}}, 1
local xMin, xMax, yMin, yMax, zMax = first.x, first.x, first.y, first.y, first.z
local drop = 0
while queue[cursor] do
local x, y = unpack(queue[cursor])
local node = nodes[x][y]
xMin, xMax = math.min(xMin, node.x), math.max(xMax, node.x)
yMin, yMax = math.min(yMin, node.y), math.max(yMax, node.y)
zMax = math.max(zMax, node.z)
drop = math.max(drop, node.drop)
for _, offset in ipairs(directions) do
local u, v = x + offset[1], y + offset[2]
local neighbor = nodes[u] and nodes[u][v]
if neighbor and neighbor.roof == 1 and not neighbor.visited then
neighbor.visited = true
queue[#queue + 1] = {u, v}
end
end
cursor = cursor + 1
end
local width, depth = xMax - xMin + step, yMax - yMin + step
if drop >= 195 and math.max(width, depth) <= 420 and math.max(width, depth) <= math.min(width, depth) * 2.5 then
structures[#structures + 1] = {x = (xMin + xMax) / 2, y = (yMin + yMax) / 2, z = zMax, height = drop * .0254}
end
end
end
return structures
end

local function reliefGeometry(job, baseZ)
local step, x0, y0, nx, ny = job.step, job.x, job.y, job.nx, job.ny
local exact = job.exact
local function pause()
if SysTime() >= job.deadline then coroutine.yield() end
end
local nodes, vertices, bands, roofBands = {}, {}, {}, {}
local function sample(x, y)
local row = job.heights[x]
return row and row[y]
end
local function height(x, y)
local point = sample(x, y)
return point and point.z
end
for i = 0, nx do
pause()
nodes[i] = {}
for j = 0, ny do
local x, y = x0 + i, y0 + j
local point = sample(x, y)
if not point then continue end
local z = point.z
local dx = (height(x + 1, y) or z) - (height(x - 1, y) or z)
local dy = (height(x, y + 1) or z) - (height(x, y - 1) or z)
local light = math.Clamp((dx - dy) / (2 * step) * 18, -19, 25)
local elevation = math.Clamp((z - baseZ) / 1250, -.60, 1.25)
local drop = 0
local roof = point.roof
if step <= 64 and (roof or point.flat) then
for _, offset in ipairs(directions) do
for distance = 1, 4 do
local nearby = height(x + offset[1] * distance, y + offset[2] * distance) or z
drop = math.max(drop, z - nearby)
end
end
roof = roof or drop > 100
end
local shade = roof and Color(131 + light * .45, 104 + light * .40, 67 + light * .36)
or Color(57 + elevation * 39 + light, 69 + elevation * 25 + light, 50 + elevation * 20 + light)
local wx, wy = x * step, y * step
local edge = Solids.EdgeDistance(wx, wy)
shade = Solids.EdgeColor(shade, edge, not roof)
nodes[i][j] = {x = wx, y = wy, z = z, roof = roof and 1 or 0, drop = drop, natural = point.natural, edge = edge,
vertex = {pos = Vector(wx, wy, z), u = 0, v = 0, color = shade}}
end
end
local function flushTerrain()
if #vertices == 0 then return end
local object = Mesh(terrainMaterial)
object:BuildFromTriangles(vertices)
job.terrainMeshes[#job.terrainMeshes + 1] = object
vertices = {}
end
local nativeTerrain = exact and Solids.HasDisplacements()
local function triangle(a, b, c)
if exact then
if not (a.natural or b.natural or c.natural) then return end
if not (a.natural and b.natural and c.natural)
and math.max(a.z, b.z, c.z) - math.min(a.z, b.z, c.z) > 100 then return end
end
if not nativeTerrain then
vertices[#vertices + 1] = a.vertex
vertices[#vertices + 1] = b.vertex
vertices[#vertices + 1] = c.vertex
end
if math.min(a.edge, b.edge, c.edge) > 100 then
addContours(bands, a, b, c, job.interval, "z")
addContours(roofBands, a, b, c, .5, "roof")
end
if #vertices >= 45000 then flushTerrain() end
end
for i = 1, nx do
pause()
for j = 1, ny do
local a, b, c, d = nodes[i][j], nodes[i - 1][j], nodes[i - 1][j - 1], nodes[i][j - 1]
if not (a and b and c and d) then
if a and b and c then triangle(a, b, c)
elseif a and b and d then triangle(a, b, d)
elseif a and c and d then triangle(a, c, d)
elseif b and c and d then triangle(b, c, d) end
continue
end

if math.abs(a.z - c.z) <= math.abs(b.z - d.z) then
triangle(a, b, c)
triangle(a, c, d)
else
triangle(a, b, d)
triangle(b, c, d)
end
end
end
flushTerrain()
job.lines = roundContours(bands, false, pause)
job.roofs = roundContours(roofBands, true, pause)
contourMeshes(job.lines, job.roofs, job.strokeScale, job.strokes, pause)
pause()
job.structures = highStructures(nodes, nx, ny, step)
end

local function drawReliefMesh(cache, center, angles, sx, sy, scale, extentX, extentY)
if not cache.terrainMeshes or #cache.terrainMeshes == 0 and not (cache.exact and cache.solids) then return end
terrainTarget = terrainTarget or GetRenderTarget("marnal_caesar_relief_view", 2048, 1024)
terrainTexture = terrainTexture or CreateMaterial("marnal_caesar_relief_view", "UnlitGeneric", {
["$basetexture"] = terrainTarget:GetName(), ["$ignorez"] = "1"
})
local fit = math.min(1, 2048 / sx, 1024 / sy)
local w, h = math.floor(sx * fit), math.floor(sy * fit)
local halfWidth, halfHeight = sx / (2 * scale), sy / (2 * scale)
local raster = terrainRaster
if not raster or raster.cache ~= cache or raster.meshes ~= cache.terrainMeshes or raster.solids ~= cache.solids
or raster.center:DistToSqr(center) > .0001 or raster.angles ~= angles
or raster.scale ~= scale or raster.w ~= w or raster.h ~= h then
render.PushRenderTarget(terrainTarget, 0, 0, w, h)
render.Clear(26, 31, 27, 255, true, true)
cam.Start({
type = "3D", origin = center - angles:Forward() * 52000, angles = angles,
x = 0, y = 0, w = w, h = h, aspect = w / h, znear = 1, zfar = 104000,
ortho = {left = -halfWidth, right = halfWidth, top = -halfHeight, bottom = halfHeight}
})
cam.PushModelMatrix(identityMatrix, false)
local clipCount, previousClipping = Solids.PushEdgeClips(center, extentX, extentY)
cache.edgeClips = clipCount or 0
render.OverrideDepthEnable(true, true)
render.SetMaterial(MarnalPackChemins.Material(terrainMaterial))
for _, mesh in ipairs(cache.terrainMeshes) do mesh:Draw() end
local loading
if cache.exact and cache.solids then
Solids.Draw(cache)
cache.architectureDrawn, loading = drawStaticArchitecture(center, extentX + 800, extentY + 800)
end
render.OverrideDepthEnable(true, false)
render.SetMaterial(MarnalPackChemins.Material(contourMaterial))
for _, mesh in ipairs(cache.strokes) do mesh:Draw() end
render.OverrideDepthEnable(false, false)
Solids.PopEdgeClips(clipCount, previousClipping)
cam.PopModelMatrix()
cam.End3D()
render.PopRenderTarget()
terrainRaster = not loading and {cache = cache, meshes = cache.terrainMeshes, solids = cache.solids,
center = center, angles = angles, scale = scale, w = w, h = h} or nil
end

surface.SetDrawColor(color_white)
surface.SetMaterial(MarnalPackChemins.Material(terrainTexture))
surface.DrawTexturedRectUV(0, 0, sx, sy, 0, 0, w / 2048, h / 1024)
end

local function topography(s, base, center, angles, project, sx, sy, scale, accent, font)
local right, forward = angles:Right(), Angle(0, angles.y, 0):Forward()
local horizontal = sx / (2 * scale)
local vertical = sy / (2 * scale * math.sin(math.rad(angles.p)))
local extentX = math.abs(right.x) * horizontal + math.abs(forward.x) * vertical + s.height * .23
local extentY = math.abs(right.y) * horizontal + math.abs(forward.y) * vertical + s.height * .23
local cache = s.relief or {heights = {}, count = 0, nextBuild = 0}
s.relief = cache
if Solids.All and Solids.All.ready then
if not cache.shared then
for _,object in ipairs(cache.terrainMeshes or {}) do object:Destroy() end
for _,object in ipairs(cache.strokes or {}) do object:Destroy() end
if cache.geometryJob then
for _,object in ipairs(cache.geometryJob.terrainMeshes or {}) do object:Destroy() end
for _,object in ipairs(cache.geometryJob.strokes or {}) do object:Destroy() end
end
cache.geometryJob=nil
end
Solids.Prepare(cache,center.x,center.y,extentX,extentY)
cache.strokes,cache.meters=Solids.Style.Select(Solids.All,scale)
cache.terrainMeshes=cache.terrainMeshes or {}
cache.exact,cache.complete=true,true
else
local exact = Solids.Available() and s.height <= (cache.exact and 7050 or 6100)
local resolution = math.max(s.height / 28, math.max(extentX, extentY) / 42)
local step = math.Clamp(2 ^ math.floor(math.log(resolution) / math.log(2) + .5), 16, 4096)
if cache.step and resolution > cache.step * .62 and resolution < cache.step * 1.62 then step = cache.step end
local meters = step < 64 and 1 or step < 128 and 2 or step < 256 and 4 or step < 512 and 8 or 16
local margin = math.max(step * 3, s.height * .12)
extentX, extentY = extentX + margin, extentY + margin
local x0 = math.floor((center.x - extentX) / step) - 1
local y0 = math.floor((center.y - extentY) / step) - 1
local nx = math.ceil(extentX * 2 / step) + 4
local ny = math.ceil(extentY * 2 / step) + 4
if cache.step ~= step or cache.count > 36000 then
cache.step, cache.heights, cache.count, cache.dirty = step, {}, 0, true
end

local budget = 112
local sampleDeadline = SysTime() + .0014
local middle = x0 + math.floor(nx / 2)
for index = 0, nx + 4 do


local offset = math.floor((index + 1) / 2) * (index % 2 == 0 and -1 or 1)
local gx = middle + offset
if gx < x0 - 1 or gx > x0 + nx + 1 then continue end
local row = cache.heights[gx] or {}
cache.heights[gx] = row
for gy = y0 - 1, y0 + ny + 1 do
if row[gy] ~= nil then continue end
if budget == 0 then break end
local wx, wy = gx * step, gy * step
row[gy] = Solids.EdgeDistance(wx, wy) >= 0 and terrainAt(wx, wy, base.z) or false
cache.count = cache.count + 1
cache.dirty = true
budget = budget - 1
end
if budget == 0 or SysTime() >= sampleDeadline then budget = 0 break end
end
cache.complete = budget > 0
local now = RealTime()
local panning = s.lastPan and now - s.lastPan < .10
if exact then
if not panning or cache.solidsBuild or not cache.solids then
Solids.Prepare(cache, center.x, center.y, extentX + 256, extentY + 256)
end
elseif not cache.exact and (cache.solids or cache.solidsBuild) then
Solids.Clear(cache)
end
local native = exact and cache.solids ~= nil
local sameStep = cache.geometryStep == step
local newArea = sameStep and cache.x and (math.abs(cache.x - x0) > 3 or math.abs(cache.y - y0) > 3
or math.abs(cache.nx - nx) > 6 or math.abs(cache.ny - ny) > 6)
local resized = not cache.strokeScale or math.abs(scale / cache.strokeScale - 1) > .18
local job = cache.geometryJob
if not job and cache.complete and now >= cache.nextBuild
and (not sameStep or newArea or resized or native ~= cache.exact or cache.dirty and not cache.terrainMeshes)
and (not panning or not cache.terrainMeshes or newArea) then
job = {x = x0, y = y0, nx = nx, ny = ny, step = step, heights = cache.heights, meters = meters,
interval = meters / .0254, strokeScale = scale, exact = native, terrainMeshes = {}, strokes = {}}
job.thread = coroutine.create(function() reliefGeometry(job, base.z) end)
cache.geometryJob = job
cache.nextBuild = now + .18
cache.dirty = false
end
if job then
job.deadline = SysTime() + .0018
local ok = coroutine.resume(job.thread)
if not ok or coroutine.status(job.thread) == "dead" then
cache.geometryJob = nil
if ok then
for _, mesh in ipairs(cache.terrainMeshes or {}) do mesh:Destroy() end
for _, mesh in ipairs(cache.strokes or {}) do mesh:Destroy() end
cache.terrainMeshes, cache.strokes = job.terrainMeshes, job.strokes
cache.lines, cache.roofs, cache.structures = job.lines, job.roofs, job.structures
cache.x, cache.y, cache.nx, cache.ny = job.x, job.y, job.nx, job.ny
cache.geometryStep, cache.strokeScale, cache.exact, cache.meters = job.step, job.strokeScale, job.exact, job.meters
if not cache.exact and not exact then Solids.Clear(cache) end
else
for _, mesh in ipairs(job.terrainMeshes) do mesh:Destroy() end
for _, mesh in ipairs(job.strokes) do mesh:Destroy() end
end
end
end

end

drawReliefMesh(cache, center, angles, sx, sy, scale, extentX, extentY)
local roofColor = Color(244, 198, 127)
local function structureMark(x, y, text)
markedLine({{x = x - 4, y = y + 5}, {x = x - 4, y = y - 3}, {x = x, y = y - 7},
{x = x + 4, y = y - 3}, {x = x + 4, y = y + 5}, {x = x - 4, y = y + 5}}, 1.4, roofColor)
draw.SimpleTextOutlined(text, font, x + 8, y, roofColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, outline)
end
local marked = {}
if cache.exact and cache.solids then
for _, landmark in ipairs(staticLandmarks()) do
local pos = project(landmark.pos.x, landmark.pos.y, landmark.pos.z)
if pos.x < 12 or pos.x > sx - 100 or pos.y < 14 or pos.y > sy - 14 then continue end
structureMark(pos.x, pos.y, landmark.label)
marked[#marked + 1] = landmark.pos
end
end
cache.landmarksVisible = #marked
if cache.structures and s.height <= 4600 then
for _, structure in ipairs(cache.structures) do
local pos = project(structure.x, structure.y, structure.z)
local x, y = pos.x, pos.y
if x < 12 or x > sx - 105 or y < 14 or y > sy - 14 then continue end
local nearby
for _, mark in ipairs(marked) do
if math.abs(mark.x - structure.x) < 190 and math.abs(mark.y - structure.y) < 190 then nearby = true break end
end
if not nearby then structureMark(x, y, string.format("POINT HAUT  +%.0f m", structure.height)) end
end
end
if s.consoleMode then return end
local reliefLabel = cache.meters and string.format("RELIEF  •  COURBES TOUS LES %d m", cache.meters) or "CHARGEMENT DU RELIEF"
draw.SimpleTextOutlined(reliefLabel, font, 24, 22,
accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, outline)
draw.SimpleTextOutlined(string.format("ORIENTATION %03d°   •   INCLINAISON %02d°", math.floor(angles.y) % 360,
math.floor(angles.p)), font, 24, 82, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, outline)
if cache.exact and cache.solids or cache.roofs and #cache.roofs > 0 then
draw.SimpleTextOutlined(cache.exact and cache.solids and "BÂTIMENTS  •  GÉOMÉTRIE BSP" or "OCRE  •  TOITURES", font, 24, 62,
roofColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, outline)
end
end


local function consoleFrame(s,w,h)
local center=Vector(s.center.x,s.center.y,s.vehicle:GetPos().z)
local angles=M.F4Bounds and Angle(90,90,0) or Angle(s.mode==2 and (s.tilt or 55) or 90,s.mode==2 and (s.yaw or 0) or 0,0)
return center,angles,1/s.zoom
end
function M.ConsoleReliefPixel(s,pos,w,h)
local center,angles,scale=consoleFrame(s,w,h)
local delta=pos-center
return w/2+delta:Dot(angles:Right())*scale,h/2-delta:Dot(angles:Up())*scale
end
function M.ConsoleReliefWorld(s,x,y,w,h,altitude)
local center,angles,scale=consoleFrame(s,w,h)
local dz=altitude and altitude-center.z or 0

local along=((h/2-y)/scale-dz*angles:Up().z)/math.sin(math.rad(angles.p))
return center+angles:Right()*((x-w/2)/scale)
+Angle(0,angles.y,0):Forward()*along+Vector(0,0,dz)
end
local function consoleRay(s,x,y,w,h)
local center,angles,scale=consoleFrame(s,w,h)
local plane=center+angles:Right()*((x-w/2)/scale)+angles:Up()*((h/2-y)/scale)
return plane,angles:Forward()
end

local pickHeights={16384,8192,4096,2048,1024,512}

local function traceConsoleRay(plane, direction)
local bottom=plane+direction*32768
for _,height in ipairs(pickHeights) do
local trace=M.TraceMapSurface(plane-direction*height,bottom)
if trace then return trace end
end
end

function M.ConsoleReliefPick(s,x,y,w,h)
local trace=traceConsoleRay(consoleRay(s,x,y,w,h))
if not trace then return end
if trace.HitNormal.z>.15 then return trace.HitPos end

local ground=M.TraceMapGround(trace.HitPos+trace.HitNormal*2,4,16384)
return ground and ground.HitPos
end

local modelTriangles={}
local function orbitModelHit(entry, start, direction, limit)
local model=entry.model
local mins,maxs=model:GetRenderBounds()
if not util.IntersectRayWithOBB(start,direction*limit,entry.pos,entry.angles,mins,maxs) then return end
local triangles=modelTriangles[entry.path]
if triangles==nil then
local meshes=util.GetModelMeshes(entry.path,0,0)
triangles={}
for _,mesh in ipairs(meshes or {}) do
local points=mesh.triangles
for i=1,#points,3 do
local a,b,c=points[i].pos,points[i+1].pos,points[i+2].pos
triangles[#triangles+1]={a,b-a,c-a}
end
end
modelTriangles[entry.path]=triangles
end
local a=WorldToLocal(start,angle_zero,entry.pos,entry.angles)
local b=WorldToLocal(start+direction,angle_zero,entry.pos,entry.angles)
local ray=(b-a):GetNormalized()
local nearest
for _,triangle in ipairs(triangles) do
local edgeA,edgeB=triangle[2],triangle[3]
local p=ray:Cross(edgeB)
local det=edgeA:Dot(p)
if math.abs(det)<.00001 then continue end
local t=a-triangle[1]
local u=t:Dot(p)/det
if u<0 or u>1 then continue end
local q=t:Cross(edgeA)
local v=ray:Dot(q)/det
if v<0 or u+v>1 then continue end
local distance=edgeB:Dot(q)/det
if distance>0 and distance<limit then limit,nearest=distance,distance end
end
return nearest
end

function M.ConsoleOrbitPick(s,x,y,w,h)
local plane,direction=consoleRay(s,x,y,w,h)
local trace=traceConsoleRay(plane,direction)
local start=plane-direction*32768
local nearest=trace and (trace.HitPos-start):Dot(direction) or 65536
local hit=trace and trace.HitPos

for _,entry in ipairs(architecture) do
if not IsValid(entry.model) or not entry.radius then continue end
local delta=entry.pos-plane
if delta:Cross(direction):LengthSqr()>entry.radius^2 then continue end
local distance=orbitModelHit(entry,start,direction,nearest)
if distance then nearest,hit=distance,start+direction*distance end
end

return hit and M.ConsoleReliefWorld(s,x,y,w,h,hit.z)
end
M.ConsoleFrame=consoleFrame
M.StaticLandmarks=staticLandmarks
M.DrawStaticArchitecture=drawStaticArchitecture
local consoleTarget,consoleTexture
function M.PrepareConsoleRelief(s,w,h)
local center,angles,scale=consoleFrame(s,w,h)
local cache=s.reliefState or {consoleMode=true}
s.reliefState=cache
cache.height,cache.lastPan=h*s.zoom,s.lastPan
local function project(x,y,z)
local px,py=M.ConsoleReliefPixel(s,Vector(x,y,z or center.z),w,h)
return {x=px,y=py}
end
consoleTarget=consoleTarget or GetRenderTarget("marnal_console_static_relief",1024,512)
consoleTexture=consoleTexture or CreateMaterial("marnal_console_static_relief","UnlitGeneric",{["$basetexture"]=consoleTarget:GetName(),["$ignorez"]="1"})
render.PushRenderTarget(consoleTarget,0,0,w,h)
render.Clear(26,31,27,255,true,true)
cam.Start2D()
topography(cache,s.vehicle:GetPos(),center,angles,project,w,h,scale,Color(157,199,164),"MarnalFCSSmall")
cam.End2D()
render.PopRenderTarget()
end
function M.DrawConsoleRelief(s,w,h,top)
if not consoleTexture then return end
surface.SetDrawColor(255,255,255)
surface.SetMaterial(MarnalPackChemins.Material(consoleTexture))
surface.DrawTexturedRectUV(0,top,w,h,0,0,w/1024,h/512)
end
function M.ClearConsoleRelief(s)
local cache=s.reliefState and s.reliefState.relief
if not cache then return end
if cache.shared then s.reliefState=nil return end
for _,m in ipairs(cache.terrainMeshes or {}) do m:Destroy() end
for _,m in ipairs(cache.strokes or {}) do m:Destroy() end
local job=cache.geometryJob
if job then
for _,m in ipairs(job.terrainMeshes or {}) do m:Destroy() end
for _,m in ipairs(job.strokes or {}) do m:Destroy() end
end
Solids.Clear(cache)
s.reliefState=nil
end

local impactSpokes = 64
local emptyFootprint = {}
local function impactFootprint(s)
if s.lastPan and RealTime() - s.lastPan < .095 then return emptyFootprint, emptyFootprint end
local target = s.target
local footprint = s.footprint
if not footprint or footprint.center:DistToSqr(target) > 4 then
footprint = {center = target, radii = {}, elevations = {}, next = 0}
s.footprint = footprint
end
for i = footprint.next, math.min(footprint.next + 7, impactSpokes - 1) do
local angle = math.pi * 2 * i / impactSpokes
local dx, dy = math.cos(angle), math.sin(angle)
local function inside(distance)
local x, y = target.x + dx * distance, target.y + dy * distance
if Solids.EdgeDistance(x, y) < 0 then return false end
local tr = M.TraceTerrain(Vector(x, y, target.z + C.Radius + 8), Vector(x, y, target.z - C.Radius - 8))
if not tr.Hit or tr.HitSky or tr.StartSolid then return false end
return distance * distance + (tr.HitPos.z - target.z) ^ 2 <= C.Radius ^ 2, tr.HitPos.z
end
local reach, z = C.Radius, target.z
for sample = 1, 8 do
local hi = C.Radius * sample / 8
local hit, height = inside(hi)
if hit then z = height continue end
local lo = C.Radius * (sample - 1) / 8
for _ = 1, 4 do
local middle = (lo + hi) * .5
local within, altitude = inside(middle)
if within then lo, z = middle, altitude else hi = middle end
end
reach = lo
break
end
footprint.radii[i] = reach
footprint.elevations[i] = z
footprint.next = i + 1
end
if footprint.next < impactSpokes then return emptyFootprint, emptyFootprint, 0 end
footprint.finished = footprint.finished or RealTime()
return footprint.radii, footprint.elevations, ease((RealTime() - footprint.finished) / .13)
end

local friendlyMark = Color(185, 226, 159)
local laserMark = Color(255, 173, 103)
local function scorpionOverlay(vehicle, project, sx, sy, font)
if MarnalLaser and MarnalLaser.Linked(vehicle) then
MarnalLaser.Draw(function(pos)
local p=project(pos.x,pos.y,pos.z)
return p.x,p.y
end,sx,0,sy,false)
end
local scorpion = MarnalScorpion
if not scorpion or not scorpion.GetFeed then return end
local feed = scorpion.GetFeed(vehicle)
local status = "SCORPION  •  EN ATTENTE"
if feed and feed.linked then
local allies, laser = 0, 0
local age = RealTime() - feed.time
for _, contact in ipairs(feed.contacts) do
local kind = contact.kind
local remaining = contact.remaining - age
local designated = kind == scorpion.Kinds.laser
if designated and remaining <= 0 then continue end
local p = project(contact.position.x, contact.position.y, contact.position.z)
if p.x < 10 or p.y < 10 or p.x > sx - 10 or p.y > sy - 10 then continue end
local x, y = p.x, p.y
if designated then
laser = laser + 1
markedLine({{x = x, y = y - 8}, {x = x + 8, y = y}, {x = x, y = y + 8},
{x = x - 8, y = y}, {x = x, y = y - 8}}, 2, laserMark)
draw.SimpleTextOutlined(string.format("LASER  %ds", math.ceil(remaining)), font, x + 12, y,
laserMark, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, outline)
elseif kind == scorpion.Kinds.infantry or kind == scorpion.Kinds.armor then
allies = allies + 1
local w = kind == scorpion.Kinds.armor and 13 or 7
surface.SetDrawColor(outline)
surface.DrawRect(x - w / 2 - 1, y - 5, w + 2, 10)
surface.SetDrawColor(friendlyMark)
surface.DrawOutlinedRect(x - w / 2, y - 4, w, 8, 2)
end
end
status = string.format("SCORPION  •  ALLIÉS %d   LASER %d", allies, laser)
elseif feed then
status = "SCORPION  •  HORS RÉSEAU"
end
draw.SimpleTextOutlined(status, font, 24, 42, feed and feed.linked and friendlyMark or orange,
TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, outline)
end

local function mapOverlay(vehicle, s, accent, color, font, sx, sy, onTablet)
local base = vehicle:GetPos()
local heading = vehicle:GetAngles().y
local scale = sy / s.height
local angles = Angle(s.tilt or 56, s.yaw or 0, 0)
local right, up = angles:Right(), angles:Up()
local center = Vector(s.center.x, s.center.y, s.target and s.target.z or base.z)
local function project(worldX, worldY, worldZ)
local x, y, z = worldX - center.x, worldY - center.y, (worldZ or center.z) - center.z
return {x = sx / 2 + (x * right.x + y * right.y) * scale,
y = sy / 2 - (x * up.x + y * up.y + z * up.z) * scale}
end
surface.SetDrawColor(26, 31, 27, 255)
surface.DrawRect(0, 0, sx, sy)

if onTablet then
surface.SetDrawColor(accent.r, accent.g, accent.b, 20)
local spacing = 48
for x = sx / 2 % spacing, sx, spacing do surface.DrawRect(x, 0, 1, sy) end
for y = sy / 2 % spacing, sy, spacing do surface.DrawRect(0, y, sx, 1) end
else
topography(s, base, center, angles, project, sx, sy, scale, accent, font)
end
local function point(relative, distance)
local angle = math.rad(heading + relative)
return project(base.x + math.cos(angle) * distance, base.y + math.sin(angle) * distance, base.z)
end


local inner, outer = {}, {}
for i = 0, 24 do
local angle = C.MaxTraverse * (i / 12 - 1)
inner[i + 1], outer[i + 1] = point(angle, C.MinRange), point(angle, M.MaxRange())
end
surface.SetDrawColor(accent.r, accent.g, accent.b, 27)
draw.NoTexture()
for i = 2, #outer do
surface.DrawPoly({inner[i], outer[i], outer[i - 1], inner[i - 1]})
end
markedLine(outer, 2, accent)
markedLine(inner, 2, accent)
markedLine({inner[1], outer[1]}, 2, accent)
markedLine({inner[#inner], outer[#outer]}, 2, accent)
for distance = 100, 500, 100 do
local units = distance / M.MapMetersPerUnit()
local a, b = point(-1.5, units), point(1.5, units)
markedLine({a, b}, 1, accent)
draw.SimpleTextOutlined(distance .. " m", font, b.x + 9, b.y, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, outline)
end

if not s.target then
scorpionOverlay(vehicle, project, sx, sy, font)
return
end
local radii, elevations, blend = emptyFootprint, emptyFootprint, 0
if not onTablet then radii, elevations, blend = impactFootprint(s) end
local points, impactCenter = {}, project(s.target.x, s.target.y, s.target.z)
local canFill = true
for i = 0, impactSpokes do
local a = math.pi * 2 * i / impactSpokes
local sample = i % impactSpokes
local r = Lerp(blend or 0, C.Radius, radii[sample] or C.Radius)
local z = Lerp(blend or 0, s.target.z, elevations[sample] or s.target.z)
local p = project(s.target.x + math.cos(a) * r, s.target.y + math.sin(a) * r, z)
points[i + 1] = p
if i > 0 then
local q = points[i]
local cross = (p.x - impactCenter.x) * (q.y - impactCenter.y) - (p.y - impactCenter.y) * (q.x - impactCenter.x)
canFill = canFill and cross >= 0
end
end
if canFill then
surface.SetDrawColor(color.r, color.g, color.b, 32)
draw.NoTexture()
for i = 2, #points do surface.DrawPoly({impactCenter, points[i], points[i - 1]}) end
end
markedLine(points, 3, color)
for i = 0, 3 do
local a = math.pi * i / 2
local reach = Lerp(blend or 0, C.Radius, radii[i * impactSpokes / 4] or C.Radius)
local z = Lerp(blend or 0, s.target.z, elevations[i * impactSpokes / 4] or s.target.z)
local dx, dy = math.cos(a) * reach, math.sin(a) * reach
markedLine({
project(s.target.x + dx * .91, s.target.y + dy * .91, z),
project(s.target.x + dx * 1.09, s.target.y + dy * 1.09, z)
}, 2, color)
end
scorpionOverlay(vehicle, project, sx, sy, font)
end

local mouseLabels = {[MOUSE_LEFT] = "Clic gauche", [MOUSE_RIGHT] = "Clic droit", [MOUSE_MIDDLE] = "Clic molette"}
local function keyLabel(command, fallback)
local ply = LocalPlayer()
local controls = IsValid(ply) and ply.lvsGetControls and ply:lvsGetControls()
local key = controls and controls[command]
local name = key and input.GetKeyName(key)
return key and mouseLabels[key] or name and name:upper() or fallback
end

function M.TabletStatus(vehicle, map)
local remaining = math.max(0, vehicle:GetNW2Float("MarnalCaesarNextFire") - CurTime())
if not vehicle:GetSupports() then return "DÉPLOYER LES APPUIS", "negative", remaining end
local pod = vehicle:GetGunnerSeat()
local weapon = IsValid(pod) and pod:lvsGetWeapon()
if IsValid(weapon) and weapon:GetNWAmmo() == 0 then return "PLUS D’OBUS", "negative", remaining end
if remaining > 0 then return "RECHARGEMENT", "negative", remaining end
if map then
local reason = M.MapTargetBlock(vehicle, map.target)
if reason then return reason, "negative", remaining end
if map.lastPan and RealTime() - map.lastPan < .10
or map.target:DistToSqr(vehicle:GetNW2Vector("MarnalCaesarTarget")) > 32 ^ 2 then
return "POINTAGE", "waiting", remaining
end
end
local status = vehicle:GetNW2String("MarnalCaesarStatus", "POINTAGE")
local tone = status == "PRÊT" and "positive" or status == "POINTAGE" and "waiting" or "negative"
return status, tone, remaining
end

function M.HUD(vehicle, map, width, height, onTablet)
if M.Console and M.Console.IsOpen(vehicle) then return end
width, height = width or ScrW(), height or ScrH()
local ui = MarnalUI
local theme = ui and (ui.Themes[vehicle.MarnalNation] or ui.Themes.all)
local font = ui and ui.Font.text or "Trebuchet18"
local detail = ui and ui.Font.detail or "Trebuchet18"
local accent = theme and theme.accent or green
local status, tone, remaining = M.TabletStatus(vehicle, map)
local color = tone == "positive" and (ui and ui.StatusColors.positive or green)
or tone == "waiting" and orange or blocked
if not map and active == vehicle and drawnFrame == FrameNumber() then return end
if map then
mapOverlay(vehicle, map, accent, color, detail, width, height, onTablet)
sectorOverview(vehicle, map, width, ui, theme, accent, detail, color)
local x, y = width / 2, height / 2
markedLine({{x = x - 19, y = y}, {x = x - 5, y = y}}, 2, color)
markedLine({{x = x + 5, y = y}, {x = x + 19, y = y}}, 2, color)
markedLine({{x = x, y = y - 19}, {x = x, y = y - 5}}, 2, color)
markedLine({{x = x, y = y + 5}, {x = x, y = y + 19}}, 2, color)
end

local x, y = 24, height - (map and 222 or 220)
local panelHeight = map and 202 or 145
local panelWidth = math.min(width - 48, 458)
if ui then
ui.DrawPlate(x, y, panelWidth, panelHeight, theme.background)
ui.DrawStatus(status, tone, x + 15, y + 35, theme)
else
draw.RoundedBox(8, x, y, panelWidth, panelHeight, outline)
draw.SimpleText(status, detail, x + 15, y + 39, color)
end
draw.SimpleText("ARTILLERIE 155", font, x + 15, y + 11, accent)
local pitch = C.RestElevation + vehicle:GetNW2Float("MarnalCaesarPitch")
local yaw = -vehicle:GetNW2Float("MarnalCaesarYaw")
draw.SimpleText(string.format("Élévation %.1f°   •   Azimut relatif %+.1f°  /  ±%d°", pitch, yaw, C.MaxTraverse),
detail, x + 15, y + 68, color_white)
local timing = remaining > 0 and string.format("Recharge restante  %.1f s", remaining)
or string.format("Temps de vol  %.1f s", vehicle:GetNW2Float("MarnalCaesarFlight"))
draw.SimpleText(timing, detail, x + 15, y + 88, remaining > 0 and color or color_white)
if remaining > 0 and ui then
local reloadTheme = {card = theme.card, accent = blocked}
ui.DrawProgress(x + 205, y + 94, panelWidth - 220, 5, 1 - remaining / C.Reload, reloadTheme)
end
local openKey = keyLabel("ZOOM", "Clic droit")
local fireKey = keyLabel("ATTACK", "Clic gauche")
if not map then
local guidance = vehicle:GetSupports() and (openKey .. "  •  Ouvrir la console")
or ("Conducteur  •  Arme 2 puis " .. fireKey:lower() .. " pour les appuis")
draw.SimpleText(guidance, detail, x + 15, y + 113, accent)
return
end

if map.target then
local target = map.target
local range = M.HorizontalRange(vehicle, target) * M.MapMetersPerUnit()
draw.SimpleText(string.format("Cible   X %.0f   Y %.0f   Z %.0f  (unités carte)", target.x, target.y, target.z),
detail, x + 15, y + 108, color_white)
draw.SimpleText(string.format("Distance %.0f m   •   Rayon d'impact %.0f m", range, C.Radius * M.MapMetersPerUnit()),
detail, x + 15, y + 126, color_white)
else
draw.SimpleText("Cible hors surface", detail, x + 15, y + 108, color)
end
draw.SimpleText("Souris  déplacer la visée   •   Molette  zoom", detail, x + 15, y + 149, accent)
draw.SimpleText("Clic molette maintenu + souris  tourner / incliner", detail, x + 15, y + 167, accent)
draw.SimpleText(fireKey .. "  tirer   •   Relâcher " .. openKey:lower() .. "  quitter",
detail, x + 15, y + 185, accent)
end

local pda, preloadVehicle, preloadAt
local screenTarget, screenMaterial
local screenOffset = Matrix()
screenOffset:SetTranslation(Vector(4, 436, 0))

local function removePDA()
if not pda then return end
if IsValid(pda.hands) then pda.hands:Remove() end
if IsValid(pda.model) then pda.model:Remove() end
pda = nil
end

local function createPDA(vehicle)
if not file.Exists(pdaPath, "GAME") then return end
local model = ClientsideModel(MarnalPackChemins.Model(pdaPath), RENDERGROUP_OTHER)
if not IsValid(model) then return end
model:SetNoDraw(true)
local drawSequence = model:LookupSequence("draw")
if drawSequence < 0 then
model:Remove()
return
end
pda = {vehicle = vehicle, model = model}
model:ResetSequence(drawSequence)
screenTarget = screenTarget or GetRenderTarget("marnal_caesar_pda_screen", 2048, 1024)
screenMaterial = screenMaterial or CreateMaterial("marnal_caesar_pda_map", "UnlitGeneric", {
["$basetexture"] = screenTarget:GetName(), ["$model"] = "1"
})
for i, name in ipairs(model:GetMaterials()) do
if string.find(name, "mi_pda_screen", 1, true) then
model:SetSubMaterial(i - 1, MarnalPackChemins.Material("!" .. screenMaterial:GetName()))
break
end
end
local source = LocalPlayer():GetHands()
if IsValid(source) and source:GetModel() then
local hands = ClientsideModel(MarnalPackChemins.Model(source:GetModel()), RENDERGROUP_OTHER)
if IsValid(hands) then
hands:SetNoDraw(true)
hands:SetParent(model)
hands:AddEffects(EF_BONEMERGE)
hands:SetSkin(source:GetSkin())
for i = 0, source:GetNumBodyGroups() - 1 do hands:SetBodygroup(i, source:GetBodygroup(i)) end
pda.hands = hands
end
end
return pda
end

local function drawPDA(progress)
local model = pda.model
model:SetCycle(Lerp(ease(progress), .035, .72))
model:InvalidateBoneCache()


render.ClearDepth()
local raise = ease((progress - .45) / .55)
cam.Start3D(Vector(-2.5 + 3 * raise, 0, -2 - 2 * raise), angle_zero, Lerp(raise, 82, 73), 0, 0, ScrW(), ScrH(), .5, 512)
render.SuppressEngineLighting(true)
render.SetLightingOrigin(vector_origin)
render.ResetModelLighting(.72, .72, .72)
model:SetupBones()
model:DrawModel()
if IsValid(pda.hands) then
pda.hands:SetupBones()
pda.hands:DrawModel()
end
render.SuppressEngineLighting(false)
cam.End3D()
end

local function drawPDAScreen(vehicle)
render.PushRenderTarget(screenTarget)
render.Clear(25, 31, 27, 255, true, true)
cam.Start2D()
cam.PushModelMatrix(screenOffset)
render.SetScissorRect(4, 436, 1060, 1022, true)
M.HUD(vehicle, state(vehicle), 1056, 586, true)
render.SetScissorRect(0, 0, 0, 0, false)
cam.PopModelMatrix()
cam.End2D()
render.PopRenderTarget()
end

hook.Add("Think", "MarnalCaesar.PrepareTablet", function()
local ply = LocalPlayer()
if not IsValid(ply) then return end
local pod = ply:GetVehicle()
local vehicle = IsValid(pod) and pod:GetParent()

if not IsValid(vehicle) or not vehicle.MarnalArtillery or vehicle:GetGunnerSeat() ~= pod or not motionEnabled() then
if pda then removePDA() end
preloadVehicle, preloadAt = nil, nil
return
end
if preloadVehicle ~= vehicle then
if pda then removePDA() end
preloadVehicle, preloadAt = vehicle, RealTime() + .15
end
if preloadAt and RealTime() >= preloadAt then
preloadAt = nil
createPDA(vehicle)
end
end)

hook.Add("PostDrawHUD", "MarnalCaesar.PlottingScreen", function()
local ply = LocalPlayer()
if not IsValid(ply) then return end
local pod = ply:GetVehicle()
local open = IsValid(active) and drawnFrame == FrameNumber() and pod == active:GetGunnerSeat()
if not open then
if pda then pda.nextScreen = nil end
return
end
local progress = state(active).focus
if progress >= 1 then
M.HUD(active, state(active))
return
end
if not pda or pda.vehicle ~= active then
if preloadVehicle == active and not preloadAt then M.HUD(active, state(active)) end
return
end
if not pda.nextScreen or RealTime() >= pda.nextScreen then
drawPDAScreen(active)
pda.nextScreen = RealTime() + .10
end
drawPDA(progress)
end)
hook.Add("ShutDown", "MarnalCaesar.RemovePDA", removePDA)

function M.Pose(vehicle)
local a = 1 - math.exp(-18 * math.min(FrameTime(), .1))
vehicle.MarnalDrawPitch = Lerp(a, vehicle.MarnalDrawPitch or 0, vehicle:GetNW2Float("MarnalCaesarPitch"))
vehicle.MarnalDrawYaw = Lerp(a, vehicle.MarnalDrawYaw or 0, vehicle:GetNW2Float("MarnalCaesarYaw"))
vehicle:SetPoseParameter("pitch", vehicle.MarnalDrawPitch)
vehicle:SetPoseParameter("yaw", vehicle.MarnalDrawYaw)
M.Hydraulics(vehicle, vehicle.MarnalDrawPitch)
end



function M.Hydraulics(vehicle, degrees)
if vehicle.MarnalKamazCab then return end
local p = math.rad(degrees)
local y = -37.517357 + 75.879051 * math.cos(p) - 12.280136 * math.sin(p)
local z = 23.278217 + 75.879051 * math.sin(p) + 12.280136 * math.cos(p)
local rest = math.atan2(23.278217 + 12.280136 - 8.672127, -37.517357 + 75.879051 - 1.491535)
local correction = math.deg(math.atan2(z - 8.672127, y - 1.491535) - rest) - degrees
vehicle.MarnalHydraulicBones = vehicle.MarnalHydraulicBones or {vehicle:LookupBone("pitch_piston_1"), vehicle:LookupBone("pitch_piston_2")}
for _, bone in ipairs(vehicle.MarnalHydraulicBones) do
vehicle:ManipulateBoneAngles(bone, Angle(0, 0, correction))
end
end

local koreanFlag = Material("marnal/vehicules/emblems/00f4ccdf/kp")
function M.Markings(vehicle)
if vehicle.MarnalNation ~= "kp" then return end
render.SetMaterial(MarnalPackChemins.Material(koreanFlag))
for _, side in ipairs({-1, 1}) do
local pos = vehicle:LocalToWorld(Vector(22, side * 45.12, 67.5))
render.DrawQuadEasy(pos, vehicle:GetRight() * -side, 20, 20, Color(145, 145, 135), 0)
end
end

