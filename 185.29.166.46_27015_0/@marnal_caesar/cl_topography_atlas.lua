-- oink.industries
-- lua source: @marnal_caesar/cl_topography_atlas.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local M = MarnalCaesar
local Data = M.MapSolids
local Style = Data.Style
local Satellite = include("marnal_caesar/cl_himars_map.lua")
local A = {Satellite = Satellite, Stats = {renders = 0, maxCPU = 0, resources = 4}}

local rasterWidth, rasterHeight = 1024, 512
local contours = GetRenderTarget("marnal_topography_lines", rasterWidth, rasterHeight)
local relief = GetRenderTarget("marnal_topography_lighting", rasterWidth, rasterHeight)
local bloom = GetRenderTarget("marnal_topography_bloom", 512, 256)
local effects = GetRenderTarget("marnal_topography_effects", rasterWidth, rasterHeight)

local function material(name, texture, additive)
return CreateMaterial(name, "UnlitGeneric", {
["$basetexture"] = texture:GetName(),
["$additive"] = additive and "1" or "0",
["$vertexcolor"] = "1",
["$vertexalpha"] = "1",
["$ignorez"] = "1",
})
end

local contourDisplay = material("marnal_topography_lines_display", contours, true)
local bloomDisplay = material("marnal_topography_bloom_display", bloom, true)
local effectDisplay = material("marnal_topography_effects_display", effects, true)
local sprite = Material("sprites/light_glow02")

local composite, blurHorizontal, blurVertical, horizontalTarget
local shader = "marnal_topography_digital_ps20b"
local blurShader = "marnal_topography_blur_ps20b"
if file.Exists("shaders/fxc/" .. shader .. ".vcs", "GAME")
and file.Exists("shaders/fxc/" .. blurShader .. ".vcs", "GAME") then
composite = CreateMaterial("marnal_topography_preset_composite", "screenspace_general", {
["$pixshader"] = shader,
["$vertextransform"] = "1",
["$basetexture"] = Satellite.texture:GetName(),
["$texture1"] = relief:GetName(),
["$texture2"] = contours:GetName(),
["$texture3"] = bloom:GetName(),
["$linearread_basetexture"] = "1",
["$linearread_texture1"] = "1",
["$linearread_texture2"] = "1",
["$linearread_texture3"] = "1",
["$linearwrite"] = "1",
["$ignorez"] = "1",
})
if composite:IsError() then composite = nil end
if composite then
horizontalTarget = GetRenderTarget("marnal_topography_bloom_horizontal", 512, 256)
local function blurMaterial(name, texture)
return CreateMaterial(name, "screenspace_general", {
["$pixshader"] = blurShader,
["$vertextransform"] = "1",
["$basetexture"] = texture:GetName(),
["$linearread_basetexture"] = "1",
["$linearwrite"] = "1",
["$ignorez"] = "1",
})
end
blurHorizontal = blurMaterial("marnal_topography_blur_h", contours)
blurVertical = blurMaterial("marnal_topography_blur_v", horizontalTarget)
A.Stats.resources = 5
end
end
A.Stats.shader = composite ~= nil
local wave
if composite and file.Exists("shaders/fxc/marnal_topography_wave_ps20b.vcs", "GAME") then
wave = CreateMaterial("marnal_topography_contour_wave", "screenspace_general", {
["$pixshader"] = "marnal_topography_wave_ps20b",
["$basetexture"] = contours:GetName(),
["$vertextransform"] = "1", ["$ignorez"] = "1",
["$linearread_basetexture"] = "1", ["$linearwrite"] = "1",
["$alpha_blend"] = "1", ["$alphablend"] = "1",
})
if wave:IsError() then wave = nil end
end
A.Stats.wave = wave ~= nil

local raster, sourceUV, lastView, movedAt
local function reproject(center, angles, zoom, w, h)
if not raster or raster.angles ~= angles then return end
local delta = center - raster.center
local factor = zoom / raster.zoom
local u = (1 - factor) / 2 + delta:Dot(angles:Right()) / (w * raster.zoom)
local v = (1 - factor) / 2 - delta:Dot(angles:Up()) / (h * raster.zoom)
if u < -1e-5 or v < -1e-5 or u + factor > 1.00001 or v + factor > 1.00001 then return end
return {u * w / rasterWidth, v * h / rasterHeight, factor * w / rasterWidth, factor * h / rasterHeight}
end
local identity = Matrix()
local function openTerrain(s, w, h)
local center, angles, scale = M.ConsoleFrame(s, w, h)
local halfW, halfH = w * s.zoom / 2, h * s.zoom / 2
cam.Start({
type = "3D", origin = center - angles:Forward() * 52000, angles = angles,
x = 0, y = 0, w = w, h = h, aspect = w / h, znear = 1, zfar = 104000,
ortho = {left = -halfW, right = halfW, top = -halfH, bottom = halfH},
})
cam.PushModelMatrix(identity, false)
local count, previous = Data.PushEdgeClips(center, halfW * 2, halfH * 2)
return center, scale, count, previous
end

local function closeTerrain(count, previous)
render.OverrideDepthEnable(false, false)
Data.PopEdgeClips(count, previous)
cam.PopModelMatrix()
cam.End3D()
end

local function blurTo(target, shaderMaterial, u, v, dx, dy)
shaderMaterial:SetFloat("$c0_x", u)
shaderMaterial:SetFloat("$c0_y", v)
shaderMaterial:SetFloat("$c0_z", dx)
shaderMaterial:SetFloat("$c0_w", dy)
render.PushRenderTarget(target, 0, 0, 512, 256)
cam.Start2D()
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(MarnalPackChemins.Material(shaderMaterial))
surface.DrawTexturedRectUV(0, 0, 512, 256, 0, 0, 1, 1)
cam.End2D()
render.PopRenderTarget()
end

local function buildBloom(w, h)
local u, v = w / rasterWidth, h / rasterHeight
if composite then
blurTo(horizontalTarget, blurHorizontal, u, v, 2.4 / rasterWidth, 0)
blurTo(bloom, blurVertical, 1, 1, 0, 1.2 / 256)
return
end

render.PushRenderTarget(bloom, 0, 0, 512, 256)
render.Clear(0, 0, 0, 255)
cam.Start2D()
surface.SetMaterial(MarnalPackChemins.Material(contourDisplay))
for x = -1, 1 do for y = -1, 1 do
local du, dv = x * 3 / rasterWidth, y * 3 / rasterHeight
surface.SetDrawColor(255, 255, 255, x == 0 and y == 0 and 45 or 26)
surface.DrawTexturedRectUV(0, 0, 512, 256, du, dv, u + du, v + dv)
end end
cam.End2D()
render.PopRenderTarget()
end

local function buildLayers(s, w, h)
render.PushRenderTarget(contours, 0, 0, w, h)
render.Clear(0, 0, 0, 255, true, true)
local center, scale, count, previous = openTerrain(s, w, h)
local _,angles=M.ConsoleFrame(s,w,h)
local visible=Style.Visibility(center,angles,w*s.zoom,h*s.zoom)
render.OverrideDepthEnable(true, true)
local culled=Data.Draw({solids = Data.All.meshes},visible)
local models, pending
if s.mode == 2 and composite then

local extent = math.max(w, h) * s.zoom + 1800
local right,up=angles:Right(),angles:Up()
local halfW,halfH=w*s.zoom/2,h*s.zoom/2
models,pending=M.DrawStaticArchitecture(center,extent,extent,function(pos,radius)
if not radius then return true end
local delta=pos-center
return math.abs(delta:Dot(right))<=halfW+radius and math.abs(delta:Dot(up))<=halfH+radius
end)
end
closeTerrain(count, previous)
if composite then render.CopyRenderTargetToTexture(relief) end

render.Clear(0, 0, 0, 255, false, false)
local _, _, contourClips, oldClipping = openTerrain(s, w, h)
render.OverrideDepthEnable(true, false)
culled=culled+Style.Draw(Data.All, scale, visible)
A.Stats.culled=(A.Stats.culled or 0)+culled
closeTerrain(contourClips, oldClipping)
render.PopRenderTarget()

buildBloom(w, h)
return pending, models
end

local dots = {}
local dotCount = 0
local heights={8192,4096,2048,1024,512}
local function findDot(x, y, z, budget)
local key = x .. ":" .. y
if dots[key] ~= nil then return dots[key] end
if budget.remaining==0 or SysTime()>=budget.deadline then return end
budget.remaining=budget.remaining-1
if dotCount >= 4096 then dots, dotCount = {}, 0 end
local bottom = Vector(x, y, -16380)
for _, offset in ipairs(heights) do
local hit = M.TraceMapSurface(Vector(x, y, z + offset), bottom)
if hit and hit.HitNormal.z > .25 then
dots[key] = hit.HitPos + Vector(0, 0, 4)
break
end
end
dots[key] = dots[key] or false
dotCount = dotCount + 1
return dots[key]
end

local function drawDots(s, w, h, center, now)
local spacing = 2 ^ math.ceil(math.log(math.max(256, s.zoom * 70)) / math.log(2))
local gx, gy = math.floor(center.x / spacing), math.floor(center.y / spacing)
surface.SetMaterial(MarnalPackChemins.Material(sprite))
local budget={remaining=4,deadline=SysTime()+.00030}
local _,angles,scale=M.ConsoleFrame(s,w,h)
local right,up=angles:Right(),angles:Up()
local function pixel(pos)
local d=pos-center
return w/2+d:Dot(right)*scale,h/2-d:Dot(up)*scale
end
for x = gx - 6, gx + 6 do
for y = gy - 6, gy + 6 do
if (x * 13 + y * 7) % 3 == 0 then continue end
local wx = (x + ((x * 7 + y * 3) % 11) / 23) * spacing
local wy = (y + ((y * 5 + x * 2) % 13) / 27) * spacing
local horizontal = Vector(wx, wy, center.z)
local px, py = pixel(horizontal)
if px < -40 or px > w + 40 or py < -160 or py > h + 160 then continue end
local point = findDot(wx, wy, center.z, budget)
if not point then continue end
local highlight = s.mapHover and math.max(0, 1 - point:Distance(s.mapHover) / (s.zoom * h * .25)) or 0
local alpha = 93 + 30 * math.sin(now * 1.75 + x * 2.4 + y) + highlight * 64
local diameter = 6 + highlight * 2
px, py = pixel(point)
surface.SetDrawColor(70, 255, 67, alpha)
surface.DrawTexturedRect(px - diameter / 2, py - diameter / 2, diameter, diameter)
surface.SetDrawColor(110, 255, 106, alpha * .85)
surface.DrawRect(px - .65, py - .65, 1.3, 1.3)
end
end
end

local function drawPulses(s, w, h, now)
if not s.pulses then return end
for i = #s.pulses, 1, -1 do
local pulse = s.pulses[i]
local t = (now - pulse.time) / 1.6
if t >= 1 then table.remove(s.pulses, i) continue end
local radius = (3 + 37 * t) / M.Config.MetersPerUnit
surface.SetDrawColor(70, 255, 67, 218 * (1 - t) ^ 1.5)
local px, py
for step = 0, 64 do
local angle = step * math.pi / 32
local point = pulse.pos + Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0)
local x, y = M.ConsoleReliefPixel(s, point, w, h)
if px then surface.DrawLine(px, py, x, y) end
px, py = x, y
end
end
end

local function drawEffects(s, w, h, now)
render.PushRenderTarget(effects, 0, 0, w, h)
render.Clear(0, 0, 0, 255)
cam.Start2D()
local center = M.ConsoleFrame(s, w, h)
drawDots(s, w, h, center, now)
if not composite and s.mapHover then
local x, y = M.ConsoleReliefPixel(s, s.mapHover, w, h)
surface.SetMaterial(MarnalPackChemins.Material(sprite))
surface.SetDrawColor(70, 255, 67, 36)
surface.DrawTexturedRect(x - 84, y - 84, 168, 168)
end
if not wave then drawPulses(s, w, h, now) end
cam.End2D()
render.PopRenderTarget()
end

function A.Ready(s)
if Satellite.static then return Satellite.extent.ready == true end
return Data.All and Data.All.ready and (s.mode == 2 or Satellite.extent.ready)
end


local function updateEffects(s, w, h, now, moved)
if s.pendingPulse and s.vehicle:GetNW2Bool("MarnalConsoleTarget") then
local target = s.vehicle:GetNW2Vector("MarnalCaesarTarget")
if target:DistToSqr(s.pendingPulse) < 64 ^ 2 then
s.pulses = s.pulses or {}
if #s.pulses >= 4 then table.remove(s.pulses, 1) end
s.pulses[#s.pulses + 1] = {pos = target, time = now}
s.pendingPulse = nil
end
end
if moved or (s.nextEffects or 0) <= now then
s.nextEffects = now + 1 / 30
drawEffects(s, w, h, now)
end
end


local function prepareStatic(s, w, h)
if not Satellite.extent.ready then return end
local now = RealTime()
local center, angles = M.ConsoleFrame(s, w, h)
local moved = not lastView or lastView.center ~= center or lastView.angles ~= angles or lastView.zoom ~= s.zoom
if moved then
lastView = {center = center, angles = angles, zoom = s.zoom}
movedAt = now
end
updateEffects(s, w, h, now, moved)
end

function A.Prepare(s, w, h)
if Satellite.static then return prepareStatic(s, w, h) end
local ready = Data.All and Data.All.ready
if s.mode == 2 and (not ready or not composite) then M.PrepareConsoleRelief(s, w, h) end
if not ready then return end

local started, now = SysTime(), RealTime()
local center, angles = M.ConsoleFrame(s, w, h)
local moved = not lastView or lastView.center ~= center or lastView.angles ~= angles or lastView.zoom ~= s.zoom
if moved then
lastView = {center = center, angles = angles, zoom = s.zoom}
movedAt = now
end
local dragging = s.drag and s.drag.moved or now - movedAt < .16
sourceUV = reproject(center, angles, s.zoom, w, h)
local settled = not dragging and raster and
(raster.zoom ~= s.zoom or raster.center ~= center)
if not sourceUV or raster.pending or settled then

local frame = s
if dragging then
local margin=s.mode==1 and 1.72 or 1.42
local zoom=math.min(s.zoom*margin,math.max(s.zoom,40000/math.max(w,h)))
if s.wheelZoom and s.wheelZoom.goal>s.zoom then zoom=math.max(zoom,s.wheelZoom.goal*1.08) end
frame={vehicle=s.vehicle,center=s.center,mode=s.mode,tilt=s.tilt,yaw=s.yaw,zoom=zoom}
if s.orbit then frame.zoom=s.zoom end
end
local pending, models = buildLayers(frame, w, h)
raster = {center = center, angles = angles, zoom = frame.zoom, pending = pending}
sourceUV = reproject(center, angles, s.zoom, w, h)
A.Stats.renders = A.Stats.renders + 1
if models then A.Stats.models = models end
elseif moved then
A.Stats.reused = (A.Stats.reused or 0) + 1
end

updateEffects(s, w, h, now, moved)
A.Stats.maxCPU = math.max(A.Stats.maxCPU, (SysTime() - started) * 1000)
end

local registers = {
{"$c0_x", "$c0_y", "$c0_z", "$c0_w"},
{"$c1_x", "$c1_y", "$c1_z", "$c1_w"},
{"$c2_x", "$c2_y", "$c2_z", "$c2_w"},
{"$c3_x", "$c3_y", "$c3_z", "$c3_w"},
}
local function constants(material, register, x, y, z, w)
local names = registers[register]
material:SetFloat(names[1], x)
material:SetFloat(names[2], y)
material:SetFloat(names[3], z)
material:SetFloat(names[4], w)
end

local function drawWaves(s, w, h, top, u, v, du, dv)
if not wave or not s.pulses then return end
local now = RealTime()
local _, angle = M.ConsoleFrame(s,w,h)
local tilt = math.sin(math.rad(angle.p))
constants(wave, 1, u, v, du, dv)
surface.SetDrawColor(255,255,255)
surface.SetMaterial(MarnalPackChemins.Material(wave))
for i = #s.pulses,1,-1 do
local pulse = s.pulses[i]
local t = (now - pulse.time) / 1.6
if t >= 1 then table.remove(s.pulses,i) continue end
local x,y = M.ConsoleReliefPixel(s,pulse.pos,w,h)
local radius = (1 + 44*t) / M.Config.MetersPerUnit / s.zoom
constants(wave,2,x,y,radius,(1-t)^.82)
constants(wave,3,w,h,tilt,math.Clamp(radius*.32+12,12,40))
surface.DrawTexturedRectUV(0,top,w,h,0,0,1,1)
end
end

local function drawLandmarks(s, w, h, top)

if Satellite.static and s.zoom > 30 then return end
for _, landmark in ipairs(M.StaticLandmarks()) do
local x, y = M.ConsoleReliefPixel(s, landmark.pos, w, h)
if x > 8 and x < w - 110 and y > 35 and y < h - 16 then
draw.SimpleTextOutlined(landmark.label, "MarnalFCSSmall", x + 6, top + y,
Color(196, 236, 177), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black)
end
end
end


local function drawStatic(s, w, h, top, booting, intro)
Satellite.draw(s)
if not Satellite.extent.ready then
if booting then return end
local label = "CHARGEMENT DE LA CARTE"
surface.SetFont("MarnalFCSText")
local tw, th = surface.GetTextSize(label)
surface.SetDrawColor(6, 15, 13, 235)
surface.DrawRect((w - tw) / 2 - 16, top + h / 2 - th / 2 - 12, tw + 32, th + 24)
draw.SimpleText(label, "MarnalFCSText", w / 2, top + h / 2, Color(158, 229, 161), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
return
end
surface.SetDrawColor(255, 255, 255, 255 * intro)
surface.SetMaterial(MarnalPackChemins.Material(effectDisplay))
surface.DrawTexturedRectUV(0, top, w, h, 0, 0, w / rasterWidth, h / rasterHeight)
if booting then return end
drawLandmarks(s, w, h, top)
end

function A.Draw(s, w, h, top, booting)
local t = s.bootAt and math.Clamp((RealTime() - s.bootAt) / Style.Intro, 0, 1) or 1
local intro = t * t * (3 - 2 * t)
if Satellite.static then return drawStatic(s, w, h, top, booting, intro) end
local ready = Data.All and Data.All.ready and sourceUV
local u0,v0,du,dv = 0,0,w/rasterWidth,h/rasterHeight
if ready then u0,v0,du,dv = unpack(sourceUV) end
if composite and ready and (s.mode == 2 or Satellite.extent.ready) then
local u, v, photoW, photoH = Satellite.uv(s)
constants(composite, 1, u or 0, v or 0, photoW or 0, photoH or 0)
constants(composite, 2, du, dv, Style.Glow, intro)
local hx, hy = 0, 0
if s.mapHover then hx, hy = M.ConsoleReliefPixel(s, s.mapHover, w, h) end
constants(composite, 3, hx / w, hy / h, .28, s.mapHover and 1.5 or 0)
local mapMeters = (Satellite.extent.size or 0) * M.Config.MetersPerUnit
constants(composite, 4, mapMeters, s.mode == 2 and 1 or 0, u0, v0)
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(MarnalPackChemins.Material(composite))
surface.DrawTexturedRectUV(0, top, w, h, 0, 0, 1, 1)
drawWaves(s,w,h,top,u0,v0,du,dv)
else
if s.mode == 2 then M.DrawConsoleRelief(s, w, h, top) else Satellite.draw(s) end
if ready then
surface.SetDrawColor(255, 255, 255, 255 * intro)
if s.mode ~= 2 then
surface.SetMaterial(MarnalPackChemins.Material(contourDisplay))
surface.DrawTexturedRectUV(0, top, w, h, u0, v0, u0+du, v0+dv)
end
surface.SetDrawColor(255, 255, 255, 255 * Style.Glow * intro)
surface.SetMaterial(MarnalPackChemins.Material(bloomDisplay))
surface.DrawTexturedRectUV(0, top, w, h, u0*rasterWidth/w, v0*rasterHeight/h,
(u0+du)*rasterWidth/w, (v0+dv)*rasterHeight/h)
end
end
if not booting and (not ready or s.mode~=2 and not Satellite.extent.ready) then
local received,total=M.AtlasFiles.Progress()
local label="PRÉPARATION DE LA CARTE"
if received and total and total>0 then
label=string.format("RÉCEPTION DE LA CARTE  •  %d %%",math.floor(received/total*100))
elseif not ready then
label="PRÉPARATION DU RELIEF"
elseif not Satellite.extent.ready then
label=string.format("PRÉPARATION SATELLITE  •  %d / %d",Satellite.extent.tiles or 0,Satellite.total)
end
surface.SetFont("MarnalFCSText")
local tw,th=surface.GetTextSize(label)
surface.SetDrawColor(6,15,13,235)
surface.DrawRect((w-tw)/2-16,top+h/2-th/2-12,tw+32,th+24)
draw.SimpleText(label,"MarnalFCSText",w/2,top+h/2,Color(158,229,161),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
if not ready then return end
surface.SetDrawColor(255, 255, 255, 255 * intro)
surface.SetMaterial(MarnalPackChemins.Material(effectDisplay))
surface.DrawTexturedRectUV(0, top, w, h, 0, 0, w / rasterWidth, h / rasterHeight)
if booting or not composite and s.mode == 2 then return end
for _, landmark in ipairs(M.StaticLandmarks()) do
local x, y = M.ConsoleReliefPixel(s, landmark.pos, w, h)
if x > 8 and x < w - 110 and y > 35 and y < h - 16 then
draw.SimpleTextOutlined(landmark.label, "MarnalFCSSmall", x + 6, top + y,
Color(196, 236, 177), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black)
end
end
end

return A

