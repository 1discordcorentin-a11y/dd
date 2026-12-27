-- oink.industries
-- lua source: @marnal_caesar/cl_bsp_solids.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

local M = {}
local Style=include("marnal_caesar/cl_topography_style.lua")
M.Style=Style
local material = CreateMaterial("marnal_caesar_world_brushes", "UnlitGeneric", {
["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$nocull"] = "1"
})
local source
local reader, worldFile, readFrame, deadline
local tileSize = 1024
local background = Color(26, 31, 27)

local function edgeDistance(bounds, x, y)
if not bounds then return math.huge end
return math.min(x - bounds[1], bounds[2] - x, y - bounds[3], bounds[4] - y)
end

function M.EdgeDistance(x, y)
return edgeDistance(source and source.bounds, x, y)
end

function M.EdgeColor(shade, distance, ground)
local width = ground and 850 or 300
if distance >= width then return shade end
local fade = math.Clamp(distance / width, 0, 1)
fade = fade * fade * (3 - 2 * fade)
return Color(Lerp(fade, background.r, shade.r), Lerp(fade, background.g, shade.g),
Lerp(fade, background.b, shade.b))
end

local function groundTexture(name)
local leaf = name:match("[^/]+$") or name
return name:find("grass", 1, true) or name:find("dirt", 1, true)
or leaf:find("snow", 1, true)
or name:find("nature/", 1, true) or name:find("ground", 1, true)
or name:find("road", 1, true)
end

local function brushColor(name, normal, ground)
local wood = name:find("wood", 1, true)
local brick = name:find("brick", 1, true)
local metal = name:find("metal", 1, true)
local upward = math.abs(normal.z) > .65
local light = math.Clamp((normal.z * .45 + normal.x * .22 - normal.y * .33), -.7, .7) * 36
if ground then return Color(62 + light, 73 + light, 56 + light) end
if wood then return Color(131 + light, 104 + light, 72 + light) end
if brick then return Color(129 + light, 93 + light, 75 + light) end
if metal then return Color(113 + light, 110 + light, 97 + light) end
if upward then return Color(132 + light, 114 + light, 86 + light) end
return Color(101 + light, 101 + light, 86 + light)
end

local function openWorld()
local map = game.GetMap()
if not map:match("^[%w_%-]+$") then return end
local bsp = file.Open("maps/" .. map .. ".bsp", "rb", "GAME")
if not bsp then return end
worldFile = bsp
local function yieldIfNeeded()
if SysTime() >= deadline then coroutine.yield() end
end
local size = bsp:Size()
local function parse()
if size < 1036 or bsp:Read(4) ~= "VBSP" then return end
local version = bsp:ReadLong()
if version < 19 or version > 21 then return end
local function lump(id, stride, maxRecords)
bsp:Seek(8 + id * 16)
local offset, length = bsp:ReadLong(), bsp:ReadLong()
bsp:ReadLong()
local compressed = bsp:ReadLong()
if compressed ~= 0 or offset < 1036 or length < stride or offset + length > size
or length % stride ~= 0 or length / stride > maxRecords then return end
return offset, length / stride
end
local verticesAt, vertexCount = lump(3, 12, 200000)
local edgesAt, edgeCount = lump(12, 4, 500000)
local surfaceAt, surfaceCount = lump(13, 4, 800000)
local facesAt, faceCount = lump(7, 56, 150000)
local modelAt, modelCount = lump(14, 48, 20000)
local entityAt, entityLength = lump(0, 1, 4000000)
local dispAt, dispCount = lump(26, 176, 8000)
local dispVertsAt, dispVertCount = lump(33, 20, 1000000)
local dispTrisAt, dispTriCount = lump(48, 2, 1800000)
local infoAt, infoCount = lump(6, 72, 50000)
local texAt, texCount = lump(2, 32, 10000)
local stringsAt, stringSize = lump(43, 1, 2000000)
local stringTableAt, stringCount = lump(44, 4, 10000)
if not (verticesAt and edgesAt and surfaceAt and facesAt and modelAt
and infoAt and texAt and stringsAt and stringTableAt) then return end
bsp:Seek(modelAt)
local worldMinX, worldMinY = bsp:ReadFloat(), bsp:ReadFloat()
bsp:ReadFloat()
local worldMaxX, worldMaxY = bsp:ReadFloat(), bsp:ReadFloat()
bsp:Seek(modelAt + 40)
local firstFace, worldFaces = bsp:ReadLong(), bsp:ReadLong()
if firstFace < 0 or worldFaces < 1 or firstFace + worldFaces > faceCount then return end

local vertices, edgeA, edgeB, surface, textureIDs, textures, tileFaces = {}, {}, {}, {}, {}, {}, {}
bsp:Seek(verticesAt)
for i = 0, vertexCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
vertices[i] = Vector(bsp:ReadFloat(), bsp:ReadFloat(), bsp:ReadFloat())
end
bsp:Seek(edgesAt)
for i = 0, edgeCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
edgeA[i], edgeB[i] = bsp:ReadUShort(), bsp:ReadUShort()
end
bsp:Seek(surfaceAt)
for i = 0, surfaceCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
surface[i] = bsp:ReadLong()
end

bsp:Seek(stringsAt)
local strings = bsp:Read(stringSize)
local names = {}
bsp:Seek(stringTableAt)
for i = 0, stringCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
local index = bsp:ReadLong() + 1
if index > 0 and index <= #strings then
local ending = strings:find("\0", index, true)
if ending then names[i] = strings:sub(index, ending - 1):lower() end
end
end
for i = 0, texCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
bsp:Seek(texAt + i * 32 + 12)
textureIDs[i] = names[bsp:ReadLong()]
end
local skies = {}
for i = 0, infoCount - 1 do
if i % 128 == 0 then yieldIfNeeded() end
bsp:Seek(infoAt + i * 72 + 64)
local flags, tex = bsp:ReadLong(), bsp:ReadLong()
local name = textureIDs[tex]
skies[i] = bit.band(flags, 6) ~= 0

if name and bit.band(flags, 2 + 4 + 16 + 128 + 256 + 512) == 0
and not name:StartWith("tools/") then textures[i] = name end
end

local function readFace(i)
bsp:Seek(facesAt + i * 56 + 4)
local start, count = bsp:ReadLong(), bsp:ReadShort()
local tex, displacement = bsp:ReadShort(), bsp:ReadShort()
if not (textures[tex] or skies[tex]) or count < 3 or count > 128
or start < 0 or start + count > surfaceCount then return end
local polygon = {}
for j = start, start + count - 1 do
local edge = surface[j]
local vertex = vertices[edge < 0 and edgeB[-edge] or edgeA[edge]]
if not vertex then return end
polygon[#polygon + 1] = vertex
end
return polygon, textures[tex], displacement, skies[tex]
end

local function range(points)
local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
for _, point in ipairs(points) do
minX, maxX = math.min(minX, point.x), math.max(maxX, point.x)
minY, maxY = math.min(minY, point.y), math.max(maxY, point.y)
end
return minX, maxX, minY, maxY
end


local planes = {{}, {}, {}, {}}
for i = firstFace, firstFace + worldFaces - 1 do
if i % 128 == 0 then yieldIfNeeded() end
bsp:Seek(facesAt + i * 56 + 10)
if not skies[bsp:ReadShort()] then continue end
local points = readFace(i)
if not points then continue end
local minX, maxX, minY, maxY = range(points)
local axis, coordinate, low, high
if maxX - minX < .5 then
axis, coordinate, low, high = minX < (worldMinX + worldMaxX) / 2 and 1 or 2, minX, minY, maxY
elseif maxY - minY < .5 then
axis, coordinate, low, high = minY < (worldMinY + worldMaxY) / 2 and 3 or 4, minY, minX, maxX
else
continue
end
bsp:Seek(facesAt + i * 56 + 24)
local area = bsp:ReadFloat()
local plane = planes[axis][coordinate]
if plane then
plane.low, plane.high = math.min(plane.low, low), math.max(plane.high, high)
plane.area = plane.area + area
else
planes[axis][coordinate] = {low = low, high = high, area = area}
end
end
local bounds = {}
for axis, candidates in ipairs(planes) do
local worldSpan = axis <= 2 and worldMaxY - worldMinY or worldMaxX - worldMinX
local best = 0
for coordinate, plane in pairs(candidates) do
local span = plane.high - plane.low
if span > worldSpan * .80 and plane.area > math.max(best, span * 1024) then
bounds[axis], best = coordinate, plane.area
end
end
end
if not (bounds[1] and bounds[2] and bounds[3] and bounds[4]) then bounds = nil end

local function indexFace(face, minX, maxX, minY, maxY)
if bounds and (maxX < bounds[1] or minX > bounds[2] or maxY < bounds[3] or minY > bounds[4]) then return end
local lowX, highX = math.floor(minX / tileSize), math.floor(maxX / tileSize)
local lowY, highY = math.floor(minY / tileSize), math.floor(maxY / tileSize)
for x = lowX, highX do
tileFaces[x] = tileFaces[x] or {}
for y = lowY, highY do
local tile = tileFaces[x][y] or {}
tileFaces[x][y] = tile
tile[#tile + 1] = face
end
end
end

local function displacementGrid(points, index)
if not (dispAt and dispVertsAt and dispTrisAt) or index >= dispCount or #points ~= 4 then return end
bsp:Seek(dispAt + index * 176)
local start = Vector(bsp:ReadFloat(), bsp:ReadFloat(), bsp:ReadFloat())
local firstVertex, firstTri, power = bsp:ReadLong(), bsp:ReadLong(), bsp:ReadLong()
if power < 2 or power > 4 then return end
local cells = 2 ^ power
local side = cells + 1
if firstVertex < 0 or firstVertex + side * side > dispVertCount or firstTri < 0
or firstTri + cells * cells * 2 > dispTriCount then return end
local corner, nearest = 1, math.huge
for i, point in ipairs(points) do
local distance = point:DistToSqr(start)
if distance < nearest then corner, nearest = i, distance end
end
local a, b, c, d = points[corner], points[corner % 4 + 1], points[(corner + 1) % 4 + 1], points[(corner + 2) % 4 + 1]
local grid, tags = {}, {}
bsp:Seek(dispVertsAt + firstVertex * 20)
for y = 0, cells do
local left, right = LerpVector(y / cells, a, b), LerpVector(y / cells, d, c)
for x = 0, cells do
local direction = Vector(bsp:ReadFloat(), bsp:ReadFloat(), bsp:ReadFloat())
local distance = bsp:ReadFloat()
bsp:ReadFloat()
grid[#grid + 1] = LerpVector(x / cells, left, right) + direction * distance
end
end
bsp:Seek(dispTrisAt + firstTri * 2)
for i = 1, cells * cells * 2 do tags[i] = bit.band(bsp:ReadUShort(), 32) == 0 end
return grid, side, tags
end

local hasDisplacements = false
local function addFace(i, origin, angles)
local points, name, displacement = readFace(i)
if not name then return end
if origin then
for k, vertex in ipairs(points) do points[k] = LocalToWorld(vertex, angle_zero, origin, angles) end
end
local normal = (points[3] - points[1]):Cross(points[2] - points[1]):GetNormalized()
if normal:LengthSqr() < .1 then return end
local minX, maxX, minY, maxY = range(points)
local ground = groundTexture(name)
if bounds and ground and math.abs(normal.z) < .15 and (maxX - minX > 900 or maxY - minY > 900)
and math.max(edgeDistance(bounds, minX, minY), edgeDistance(bounds, maxX, maxY)) < 900
then return end
local side, tags
if displacement >= 0 then
if origin then return end
points, side, tags = displacementGrid(points, displacement)
if not points then return end
hasDisplacements = true
minX, maxX, minY, maxY = range(points)
end
indexFace({points = points, shade = brushColor(name, normal, ground), terrain = side and name, ground = ground,
side = side, tags = tags}, minX, maxX, minY, maxY)
end
for i = firstFace, firstFace + worldFaces - 1 do
yieldIfNeeded()
addFace(i)
end

if entityAt then
bsp:Seek(entityAt)
local entities = bsp:Read(entityLength)
for block in entities:gmatch("{%s*([^{}]-)%s*}") do
yieldIfNeeded()
local fields = {}
for key, value in block:gmatch('"([^"\r\n]*)"%s*"([^"\r\n]*)"') do fields[key:lower()] = value end
if fields.classname ~= "func_brush" or fields.startdisabled == "1"
or fields.rendermode and fields.rendermode ~= "0" then continue end
local index = tonumber((fields.model or ""):match("^%*(%d+)$"))
if not index or index < 1 or index >= modelCount then continue end
local x, y, z = (fields.origin or ""):match("^(%S+)%s+(%S+)%s+(%S+)$")
local pitch, yaw, roll = (fields.angles or ""):match("^(%S+)%s+(%S+)%s+(%S+)$")
local origin = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
local angles = Angle(tonumber(pitch) or 0, tonumber(yaw) or 0, tonumber(roll) or 0)
bsp:Seek(modelAt + index * 48 + 40)
local start, count = bsp:ReadLong(), bsp:ReadLong()
if start < 0 or count < 1 or start + count > faceCount then continue end
for i = start, start + count - 1 do addFace(i, origin, angles) end
end
end
return next(tileFaces) and {tiles = tileFaces, bounds = bounds, hasDisplacements = hasDisplacements} or nil
end
return parse()
end

function M.HasDisplacements()
return source and source.hasDisplacements
end

local normals = {Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0)}
function M.PushEdgeClips(center, extentX, extentY)
if not source or not source.bounds then return end
local bounds = source.bounds
local x, y = center.x - bounds[1] < bounds[2] - center.x and 1 or 2,
center.y - bounds[3] < bounds[4] - center.y and 3 or 4
local distances = {bounds[1], -bounds[2], bounds[3], -bounds[4]}
local previous = render.EnableClipping(true)
local count = 0
for _, index in ipairs({x, y}) do
if normals[index]:Dot(center) - distances[index] > (index <= 2 and extentX or extentY) + tileSize then continue end
render.PushCustomClipPlane(normals[index], distances[index])
count = count + 1
end
return count, previous
end

function M.PopEdgeClips(count, previous)
if not count then return end
for _ = 1, count do render.PopCustomClipPlane() end
render.EnableClipping(previous)
end

function M.Available()
if M.CacheReading or MarnalCaesar.AtlasFiles.Waiting(1) then return false end
if source ~= nil then return source ~= false end
local frame = FrameNumber()
if readFrame == frame then return false end
readFrame = frame
if not reader then
M.BSPParsed=true
reader=coroutine.create(openWorld)
end
deadline = SysTime() + .0015
local ok, result = coroutine.resume(reader)
if not ok or coroutine.status(reader) == "dead" then
if worldFile then worldFile:Close() end
worldFile, reader = nil, nil
source = ok and result or false
end
return source ~= nil and source ~= false
end

hook.Add("ShutDown", "MarnalCaesar.CloseBSP", function()
if worldFile then worldFile:Close() end
end)

local function buildMeshes(job, x0, x1, y0, y1)
local vertices, seen = {}, {}
local function flush()
if #vertices == 0 then return end
if job.recordSolid then job.recordSolid(job,vertices) end
local mesh = Mesh(material)
mesh:BuildFromTriangles(vertices)
job.meshes[#job.meshes + 1] = mesh
if job.global then
Style.Index(mesh,vertices,function() if SysTime()>=job.deadline then coroutine.yield() end end)
end
vertices = {}
end
local count, displacementCount = 0, 0
local function vertexAt(point, shade, ground)
return {pos = point, u = 0, v = 0, color = M.EdgeColor(shade, M.EdgeDistance(point.x, point.y), ground)}
end
local function emit(a, b, c, ground)
if job.global then
if SysTime()>=job.deadline then coroutine.yield() end
Style.Triangle(job,a,b,c,ground)
end
vertices[#vertices + 1] = a
vertices[#vertices + 1] = b
vertices[#vertices + 1] = c
if #vertices >= 45000 then flush() end
end
for i = x0, x1 do
for j = y0, y1 do
for _, face in ipairs(source.tiles[i] and source.tiles[i][j] or {}) do
if seen[face] then continue end
if SysTime() >= job.deadline then coroutine.yield() end
seen[face] = true
count = count + 1
local polygon = face.points
local rendered = {}
if face.side then
displacementCount = displacementCount + 1
local side, tag = face.side, 1
for p, point in ipairs(polygon) do
local x, y = (p - 1) % side, math.floor((p - 1) / side)
local dx = polygon[p + (x < side - 1 and 1 or 0)] - polygon[p - (x > 0 and 1 or 0)]
local dy = polygon[p + (y < side - 1 and side or 0)] - polygon[p - (y > 0 and side or 0)]
local shade = brushColor(face.terrain, dx:Cross(dy):GetNormalized(), face.ground)
rendered[p] = vertexAt(point, shade, true)
end
for row = 0, side - 2 do
for column = 0, side - 2 do
local p = row * side + column + 1
local a, b, c, d = rendered[p], rendered[p + side], rendered[p + side + 1], rendered[p + 1]
if p % 2 == 0 then a, b, c, d = b, c, d, a end
if face.tags[tag] then emit(a, b, c, face.ground) end
if face.tags[tag + 1] then emit(a, c, d, face.ground) end
tag = tag + 2
end
end
else
for k, point in ipairs(polygon) do rendered[k] = vertexAt(point, face.shade, face.ground) end
for k = 2, #polygon - 1 do emit(rendered[1], rendered[k], rendered[k + 1], face.ground) end
end
end
end
end
flush()
job.faceCount, job.displacements = count, displacementCount
end

function M.Prepare(cache, x, y, extentX, extentY)
if M.All and M.All.ready then
if not cache.shared then M.Clear(cache) end
cache.solids,cache.solidsKey,cache.shared=M.All.meshes,"whole-map",true
return
end
local job = cache.solidsBuild
if not job then
local x0, x1 = math.floor((x - extentX) / tileSize), math.floor((x + extentX) / tileSize)
local y0, y1 = math.floor((y - extentY) / tileSize), math.floor((y + extentY) / tileSize)
local key = string.format("%d %d %d %d", x0, x1, y0, y1)
if cache.solidsKey == key then return end
job = {key = key, meshes = {}}
job.thread = coroutine.create(function() buildMeshes(job, x0, x1, y0, y1) end)
cache.solidsBuild = job
end
job.deadline = SysTime() + .0018
local ok = coroutine.resume(job.thread)
if ok and coroutine.status(job.thread) ~= "dead" then return end
cache.solidsBuild = nil
if not ok then
for _, mesh in ipairs(job.meshes) do mesh:Destroy() end
cache.solidsKey = job.key
return
end
for _, mesh in ipairs(cache.solids or {}) do mesh:Destroy() end
cache.solids, cache.solidsKey, cache.solidFaces = job.meshes, job.key, job.faceCount
cache.displacementFaces = job.displacements
end

function M.Draw(cache, visible)
render.SetMaterial(MarnalPackChemins.Material(material))
local culled=0
for _, mesh in ipairs(cache.solids or {}) do
if not visible or visible(mesh) then mesh:Draw() else culled=culled+1 end
end
return culled
end

function M.Clear(cache)
if cache.shared then cache.solids,cache.solidsKey,cache.shared=nil,nil,nil return end
for _, mesh in ipairs(cache.solids or {}) do mesh:Destroy() end
if cache.solidsBuild then
for _, mesh in ipairs(cache.solidsBuild.meshes) do mesh:Destroy() end
cache.solidsBuild = nil
end
cache.solids, cache.solidsKey, cache.solidFaces = nil, nil, nil
cache.displacementFaces = nil
end


local F=MarnalCaesar.AtlasFiles
local magic="MARNALATLAS4"
local function slice(job)
if SysTime()>=job.deadline then coroutine.yield() end
end
local function close(job)
if job.handle then job.handle:Close() job.handle=nil end
end
local function destroy(job)
for _,object in ipairs(job.meshes or {}) do object:Destroy() end
for _,level in pairs(job.contours or {}) do
for _,object in ipairs(level) do object:Destroy() end
end
close(job)
end
local function recordSolid(job,vertices)
local stream=job.handle
if not stream then return end
stream:WriteByte(1)
stream:WriteULong(#vertices)
for index,vertex in ipairs(vertices) do
local p,c=vertex.pos,vertex.color
stream:WriteFloat(p.x) stream:WriteFloat(p.y) stream:WriteFloat(p.z)
stream:WriteByte(c.r) stream:WriteByte(c.g) stream:WriteByte(c.b) stream:WriteByte(c.a)
if index%256==0 then slice(job) end
end
end
local function recordSegment(job,a,b,band,lighting)
local stream=job.handle
if not stream then return end
stream:WriteByte(2)
stream:WriteFloat(a.x) stream:WriteFloat(a.y)
stream:WriteFloat(b.x) stream:WriteFloat(b.y)
stream:WriteLong(band)
stream:WriteFloat(lighting)
end
local function beginSave(job)
local path=F.Paths(1)
if not path or not source.bounds or #source.bounds~=4 then return end
file.CreateDir(F.Folder)
job.path=path
job.temporary=path..".part.dat"
job.handle=file.Open(job.temporary,"wb","DATA")
if not job.handle then return end
job.handle:Write(magic)
for _,value in ipairs(source.bounds) do job.handle:WriteFloat(value) end
job.handle:WriteByte(source.hasDisplacements and 1 or 0)
job.recordSolid,job.recordSegment=recordSolid,recordSegment
end
local function finishSave(job)
if not job.handle then return end
job.handle:WriteByte(0)
close(job)
file.Delete(job.path)
file.Rename(job.temporary,job.path)
job.saved=file.Exists(job.path,"DATA")
end
local function number(bytes,offset)
local a,b,c,d=string.byte(bytes,offset,offset+3)
local exponent=(d%128)*2+math.floor(c/128)
if exponent==0 then return 0 end
local mantissa=1+(a+b*256+(c%128)*65536)/8388608
local value=math.ldexp(mantissa,exponent-127)*(d<128 and 1 or -1)
assert(math.abs(value)<100000,"Atlas coordinate invalid")
return value
end
local function unsigned(bytes,offset)
local a,b,c,d=string.byte(bytes,offset,offset+3)
return a+b*256+c*65536+d*16777216
end
local function load(job)
local stream=job.handle
local size=stream:Size()
assert(size>=#magic+18 and size<=32*1024*1024,"Atlas size invalid")
local bytes=stream:Read(size)
close(job)
assert(bytes and #bytes==size and string.sub(bytes,1,#magic)==magic,"Atlas signature invalid")
local offset=#magic+1
local bounds={number(bytes,offset),number(bytes,offset+4),number(bytes,offset+8),number(bytes,offset+12)}
assert(bounds[1]<bounds[2] and bounds[3]<bounds[4],"Atlas bounds invalid")
local displacements=string.byte(bytes,offset+16)==1
offset=offset+17
job.bounds=bounds
while offset<=size do
local tag=string.byte(bytes,offset)
offset=offset+1
if tag==0 and offset==size+1 and #job.meshes>0 then
Style.Finish(job)
source={bounds=bounds,hasDisplacements=displacements}
return
elseif tag==1 then
assert(offset+3<=size,"Atlas mesh truncated")
local count=unsigned(bytes,offset)
offset=offset+4
assert(count>=3 and count<=45000 and count%3==0 and offset+count*16<=size,"Atlas mesh invalid")
local vertices={}
for i=1,count do
local p=Vector(number(bytes,offset),number(bytes,offset+4),number(bytes,offset+8))
local c=Color(string.byte(bytes,offset+12,offset+15))
offset=offset+16
vertices[i]={pos=p,color=c,u=0,v=0}
if i%256==0 then slice(job) end
end
local object=Mesh(material)
object:BuildFromTriangles(vertices)
job.meshes[#job.meshes+1]=object
Style.Index(object,vertices,function() slice(job) end)
elseif tag==2 then
assert(offset+24<=size,"Atlas contour truncated")
local x1,y1=number(bytes,offset),number(bytes,offset+4)
local x2,y2=number(bytes,offset+8),number(bytes,offset+12)
local band,lighting=unsigned(bytes,offset+16),number(bytes,offset+20)
if band>=2147483648 then band=band-4294967296 end
offset=offset+24
assert(math.abs(band)<1024 and lighting>=0 and lighting<=2,"Atlas contour invalid")
local z=band/MarnalCaesar.Config.MetersPerUnit
Style.AddContour(job,Vector(x1,y1,z),Vector(x2,y2,z),band,lighting)
else
error("Atlas record invalid")
end
slice(job)
end
error("Atlas incomplete")
end

function M.Bounds()
return source and source.bounds or M.All and M.All.bounds
end
function M.SourceFailed() return source==false end


function M.DisplayInUse()
local ply = LocalPlayer()
if not IsValid(ply) or not ply:InVehicle() or not ply.lvsGetVehicle then return false end
local vehicle = ply:lvsGetVehicle()
return IsValid(vehicle) and vehicle.MarnalArtillery
end

local triedCache=false
function M.Preload()
if M.All and (M.All.ready or M.All.error) then return true end
if not M.All and not triedCache then
if F.Waiting(1) then return end
triedCache=true
local path,realm=F.Find(1)
local handle=path and file.Open(path,"rb",realm)
if handle then
local job={handle=handle,loaded=realm,meshes={},started=SysTime(),cpu=0,slices=0,maxSlice=0}
Style.Begin(job)
job.thread=coroutine.create(function() load(job) end)
M.All=job
M.CacheReading=true
end
end
if not M.All then
if not M.Available() then return source==false end
local x0,x1,y0,y1=math.huge,-math.huge,math.huge,-math.huge
for x,rows in pairs(source.tiles) do
x0,x1=math.min(x0,x),math.max(x1,x)
for y in pairs(rows) do y0,y1=math.min(y0,y),math.max(y1,y) end
end
local job={global=true,meshes={},started=SysTime(),cpu=0,slices=0,maxSlice=0}
Style.Begin(job)
job.thread=coroutine.create(function()
beginSave(job)
buildMeshes(job,x0,x1,y0,y1)
Style.Finish(job)
finishSave(job)
end)
M.All=job
end
local job=M.All
local started=SysTime()
job.deadline=started+.001
local ok,err=coroutine.resume(job.thread)
local elapsed=SysTime()-started
job.cpu=job.cpu+elapsed job.slices=job.slices+1 job.maxSlice=math.max(job.maxSlice,elapsed)
if not ok then
destroy(job)
if job.temporary then file.Delete(job.temporary) end
if M.CacheReading then
M.CacheReading=false
M.All=nil
return
end
job.error=tostring(err)
job.meshes={} job.contours={} job.thread=nil
ErrorNoHalt("[CAESAR atlas] "..job.error.."\n")
return true
end
if coroutine.status(job.thread)=="dead" then
M.CacheReading=false
job.ready=true job.elapsed=SysTime()-job.started job.thread=nil
MarnalCaesar.MapReady=true
return true
end
end
hook.Add("Think","MarnalCaesar.PreloadMap",function()
if not M.DisplayInUse() then return end
if M.Preload() then hook.Remove("Think","MarnalCaesar.PreloadMap") end
end)
hook.Add("ShutDown","MarnalCaesar.FreeMap",function()
if not M.All then return end
destroy(M.All)
M.All=nil
end)

return M


