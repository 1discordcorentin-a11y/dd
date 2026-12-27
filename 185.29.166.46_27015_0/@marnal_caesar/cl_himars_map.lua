-- oink.industries
-- lua source: @marnal_caesar/cl_himars_map.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")


local RT_W, RT_H, MAP_TOP = 768, 508, 52
local fcs = {}
local function mapCenter(truck)
return fcs.pan or truck:GetPos()
end

local function worldFromScreen(px, py, truck)
local c = mapCenter(truck)
return Vector(c.x - (py - MAP_TOP - RT_H / 2) * fcs.zoom, c.y - (px - RT_W / 2) * fcs.zoom, c.z)
end

local function screenFromWorld(pos, truck)
local c = mapCenter(truck)
return RT_W / 2 - (pos.y - c.y) / fcs.zoom, MAP_TOP + RT_H / 2 - (pos.x - c.x) / fcs.zoom
end

local MAP_TILES, TILE_PX = 8, 512
local MAP_PX = MAP_TILES * TILE_PX
local MAP_RT = GetRenderTargetEx("marnal_caesar_himars_fcs_map_rt", MAP_PX, MAP_PX, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 780, 0, IMAGE_FORMAT_RGB888)
local TILE_RT = GetRenderTarget("marnal_caesar_himars_fcs_tile_rt", TILE_PX, TILE_PX)
local MAP_MAT = CreateMaterial("marnal_caesar_himars_fcs_map_mat", "UnlitGeneric", { ["$basetexture"] = MAP_RT:GetName(), ["$ignorez"] = "1" })
local TILE_MAT = CreateMaterial("marnal_caesar_himars_fcs_tile_mat", "UnlitGeneric", { ["$basetexture"] = TILE_RT:GetName(), ["$ignorez"] = "1" })
local worldMap = { tiles = 0 }
local nextCapture=0





local staticMaps = {
rp_highland_marnalrp = {
material = "paradox_mrp/maps/rp_highland_marnalrp.png",
minX = -15620, maxX = 15780, minY = -15500, maxY = 15900,
background = Color(35, 45, 48),
},
}
local static = staticMaps[string.lower((ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)())]
MarnalCaesar.F4Bounds = static
if static then

MarnalCaesar.MapSolids.Bounds = function() return {static.minX,static.maxX,static.minY,static.maxY} end
hook.Remove("Think", "MarnalCaesar.PreloadMap")
end

local function mapExtent()
if worldMap.size then return end
if static then
local size = math.max(static.maxX - static.minX, static.maxY - static.minY)
worldMap.size = size
worldMap.xmax = (static.minX + static.maxX) / 2 + size / 2
worldMap.ymax = (static.minY + static.maxY) / 2 + size / 2
worldMap.top = 16384
return
end
local world = game.GetWorld()
local mins = IsValid(world) and world:GetInternalVariable("m_WorldMins")
local maxs = IsValid(world) and world:GetInternalVariable("m_WorldMaxs")
if not isvector(mins) or not isvector(maxs) or (maxs - mins):Length2D() < 512 then
mins, maxs = Vector(-16384, -16384, -16384), Vector(16384, 16384, 16384)
end
local bounds=MarnalCaesar.MapSolids.Bounds()
if bounds then mins=Vector(bounds[1],bounds[3],mins.z) maxs=Vector(bounds[2],bounds[4],maxs.z) end
local size = math.max(maxs.x - mins.x, maxs.y - mins.y) + 256
worldMap.size = size
worldMap.xmax = (mins.x + maxs.x) / 2 + size / 2
worldMap.ymax = (mins.y + maxs.y) / 2 + size / 2
worldMap.top = maxs.z
end


local function viewHeight(x, y, truck)
local z = worldMap.top - 32
local pos, top = Vector(x, y, truck:GetPos().z + 64), Vector(x, y, worldMap.top + 256)
for _ = 1, 8 do
local tr = util.TraceLine({ start = pos, endpos = top, mask = MASK_SOLID_BRUSHONLY })
if tr.StartSolid then
if tr.AllSolid or tr.FractionLeftSolid >= 1 then break end
pos = pos + (top - pos) * tr.FractionLeftSolid + Vector(0, 0, 4)
elseif tr.HitSky or not tr.Hit then
z = tr.HitPos.z - 16
break
else
pos = tr.HitPos + Vector(0, 0, 4)
end
end
return z
end



local fallbackMatrix=Matrix()
fallbackMatrix:SetTranslation(Vector(0,0,-8))
local function drawSatelliteFill(depthPass,skyPass,sky3D)
if depthPass or skyPass or sky3D then return end
local solids=MarnalCaesar.MapSolids
local atlas=solids.All
if not atlas or not atlas.ready then return end
cam.PushModelMatrix(fallbackMatrix)
render.OverrideDepthEnable(true,true)
solids.Draw({solids=atlas.meshes})
render.OverrideDepthEnable(false,false)
cam.PopModelMatrix()
end
local function shootDown(rt, px, x, y, half, truck)
render.PushRenderTarget(rt)
render.Clear(0, 0, 0, 255, true, true)
local hidden={}
MarnalCaesar.SatelliteCapture=true
for _,entity in ents.Iterator() do
if IsValid(entity) and not entity:IsWorld() and entity:GetClass()~="func_brush" and not entity:GetNoDraw() then
entity:SetNoDraw(true) hidden[#hidden+1]=entity
end
end
hook.Add("PostDrawOpaqueRenderables","MarnalCaesar.SatelliteFill",drawSatelliteFill)
local ok,err=xpcall(function() render.RenderView({
origin = Vector(x, y, viewHeight(x, y, truck)), angles = Angle(90, 0, 0),
x = 0, y = 0, w = px, h = px,
ortho = { left = -half, right = half, top = -half, bottom = half },
drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false, bloomtone = false,
znear = 8, zfar = 60000,
}) end,debug.traceback)
for _,entity in ipairs(hidden) do if IsValid(entity) then entity:SetNoDraw(false) end end
hook.Remove("PostDrawOpaqueRenderables","MarnalCaesar.SatelliteFill")
MarnalCaesar.SatelliteCapture=false
render.PopRenderTarget()


if not ok then
worldMap.captureErrors=(worldMap.captureErrors or 0)+1
worldMap.lastError=tostring(err)
if (worldMap.nextErrorLog or 0)<=RealTime() then
worldMap.nextErrorLog=RealTime()+10
ErrorNoHalt("[CAESAR satellite] "..tostring(err).."\n")
end
end
return ok
end

local function captureTile(truck)
mapExtent()
local k = worldMap.tiles
local i, j = k % MAP_TILES, math.floor(k / MAP_TILES)
local step = worldMap.size / MAP_TILES
if not shootDown(TILE_RT, TILE_PX, worldMap.xmax - (j + 0.5) * step, worldMap.ymax - (i + 0.5) * step, step / 2, truck) then return false end
render.PushRenderTarget(MAP_RT)
if k == 0 and not worldMap.ready then render.Clear(0, 0, 0, 255) end
cam.Start2D()
surface.SetDrawColor(255, 255, 255, 255)
surface.SetMaterial(MarnalPackChemins.Material(TILE_MAT))
surface.DrawTexturedRect(i * TILE_PX, j * TILE_PX, TILE_PX, TILE_PX)
cam.End2D()
render.PopRenderTarget()
worldMap.tiles = k + 1
worldMap.lastError=nil
return true
end



local function paintStatic()
if worldMap.ready and static.mat and not static.mat:IsError() then return true end
worldMap.ready = false
if RealTime() < nextCapture then return false end
nextCapture = RealTime() + .5
local ctf = ParadoxMRP and ParadoxMRP.CapturePoints
local data = ctf and ctf.GetTopoData and ctf.GetTopoData()
if data and data.ready and data.mat and not data.mat:IsError()
and data.minX and data.maxX and data.minY and data.maxY
and data.maxX > data.minX and data.maxY > data.minY then
static.minX, static.maxX = data.minX, data.maxX
static.minY, static.maxY = data.minY, data.maxY
static.mat = data.mat
else
if not file.Exists("materials/" .. static.material, "GAME") then return false end
local mat = Material(static.material, "smooth mips")
if not mat or mat:IsError() then return false end
static.mat = mat
end
worldMap.size = nil
mapExtent()
worldMap.ready = true
nextCapture = 0
return true
end

local function drawStaticMap(s)
surface.SetDrawColor(static.background)
surface.DrawRect(0, MAP_TOP, RT_W, RT_H)
if not paintStatic() then return end
local x,y = MarnalCaesar.ConsoleReliefPixel(s, Vector(static.minX,static.maxY,s.center.z),RT_W,RT_H)
local w,h = (static.maxX-static.minX)/s.zoom, (static.maxY-static.minY)/s.zoom
local l,t,r,b = math.max(0,x),math.max(0,y),math.min(RT_W,x+w),math.min(RT_H,y+h)
if r<=l or b<=t then return end
surface.SetMaterial(static.mat)
surface.SetDrawColor(255,255,255,255)
surface.DrawTexturedRectUV(l,MAP_TOP+t,r-l,b-t,(l-x)/w,(t-y)/h,(r-x)/w,(b-y)/h)
end

local function drawWorldMap(truck)
surface.SetDrawColor(0, 0, 0, 255)
surface.DrawRect(0, MAP_TOP, RT_W, RT_H)
if worldMap.tiles == 0 then return end
local c, S, z = mapCenter(truck), worldMap.size, fcs.zoom
local u0, u1 = (worldMap.ymax - c.y - RT_W / 2 * z) / S, (worldMap.ymax - c.y + RT_W / 2 * z) / S
local v0, v1 = (worldMap.xmax - c.x - RT_H / 2 * z) / S, (worldMap.xmax - c.x + RT_H / 2 * z) / S
local cu0, cu1 = math.max(u0, 0), math.min(u1, 1)
local cv0, cv1 = math.max(v0, 0), math.min(v1, 1)
if cu1 <= cu0 or cv1 <= cv0 then return end
local x0, x1 = (cu0 - u0) / (u1 - u0) * RT_W, (cu1 - u0) / (u1 - u0) * RT_W
local y0, y1 = (cv0 - v0) / (v1 - v0) * RT_H, (cv1 - v0) / (v1 - v0) * RT_H
if static then surface.SetDrawColor(255, 255, 255, 255) else surface.SetDrawColor(88, 125, 87, 255) end
surface.SetMaterial(MarnalPackChemins.Material(MAP_MAT))
surface.DrawTexturedRectUV(x0, MAP_TOP + y0, x1 - x0, y1 - y0, cu0, cv0, cu1, cv1)
end

local function selectMap(state)
fcs.pan, fcs.zoom = state.center, state.zoom
end

local F=MarnalCaesar.AtlasFiles
hook.Add("PreRender","MarnalCaesar.SatellitePreload",function()
if MarnalCaesar.SatelliteCapture or RealTime()<nextCapture or not MarnalCaesar.MapSolids.DisplayInUse() then return end
if static then
if not paintStatic() then return end
hook.Remove("PreRender","MarnalCaesar.SatellitePreload")
return
end
if F.Waiting(2) then return end
local solids=MarnalCaesar.MapSolids
if not solids.Bounds() and not solids.Available() and not solids.SourceFailed() then return end


if not F.Find(2) and not solids.SourceFailed() and not (solids.All and (solids.All.ready or solids.All.error)) then return end
mapExtent()
local path=F.Paths(2)
if not worldMap.checked then
worldMap.checked=true
local image,realm=F.Find(2)
local materialPath=image and (realm=="GAME" and string.sub(image,11) or "../data/"..image)
local texture=materialPath and Material(MarnalPackChemins.Material(materialPath),"smooth")
if texture and not texture:IsError() then
render.PushRenderTarget(MAP_RT) render.Clear(0,0,0,255)
cam.Start2D() surface.SetDrawColor(255,255,255) surface.SetMaterial(MarnalPackChemins.Material(texture))
surface.DrawTexturedRect(0,0,MAP_PX,MAP_PX) cam.End2D() render.PopRenderTarget()
worldMap.tiles=MAP_TILES*MAP_TILES
worldMap.cached=realm
end
end
if worldMap.tiles<MAP_TILES*MAP_TILES then
local start=SysTime()
local captured=captureTile(LocalPlayer())
worldMap.maxCapture=math.max(worldMap.maxCapture or 0,SysTime()-start)
nextCapture=RealTime()+(captured and .06 or 1)
return
end
worldMap.ready=true
worldMap.path=path
if path and not worldMap.cached then
file.CreateDir(F.Folder)
render.PushRenderTarget(MAP_RT)
local jpeg=render.Capture({format="jpeg",quality=92,x=0,y=0,w=MAP_PX,h=MAP_PX})
render.PopRenderTarget()
if jpeg then file.Write(path,jpeg) end
end
hook.Remove("PreRender","MarnalCaesar.SatellitePreload")
end)

return {
static = static ~= nil,
texture = MAP_RT,
uv = function(state)
if not worldMap.size then return end
local c, z, size = state.center, state.zoom, worldMap.size
return (worldMap.ymax - c.y - RT_W / 2 * z) / size,
(worldMap.xmax - c.x - RT_H / 2 * z) / size,
RT_W * z / size, RT_H * z / size
end,
extent = worldMap,
mapExtent = mapExtent,
viewHeight = viewHeight,
captureTile = captureTile,
total = MAP_TILES * MAP_TILES,
draw = function(state)
selectMap(state)
if static then return drawStaticMap(state) end
drawWorldMap(state.vehicle)
end,
world = function(state,x,y)
selectMap(state)
if static then return MarnalCaesar.ConsoleReliefWorld(state,x,y-MAP_TOP,RT_W,RT_H) end
return worldFromScreen(x,y,state.vehicle)
end,
pixel = function(state,pos)
selectMap(state)
if static then
local x,y=MarnalCaesar.ConsoleReliefPixel(state,pos,RT_W,RT_H)
return x,MAP_TOP+y
end
return screenFromWorld(pos,state.vehicle)
end,
}

