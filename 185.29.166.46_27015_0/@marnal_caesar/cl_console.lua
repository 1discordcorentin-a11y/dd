-- oink.industries
-- lua source: @marnal_caesar/cl_console.lua

local M = MarnalCaesar
local Panel = include("marnal_caesar/cl_himars_panel.lua")
local Radar = include("marnal_caesar/cl_scorpion_radar.lua")
local W,H = Panel.Width,Panel.Height
local mapTop, mapBottom = 52, 560
local centerY = (mapTop + mapBottom) / 2
local white = color_white
local green, dim = Color(158, 229, 161), Color(83, 143, 98)
local amber, red = Color(247, 191, 99), Color(243, 109, 91)
local dark = Color(11, 20, 15)
local controller = {}
M.Console = controller
local state, panel, lastVehicle, lastKey
local useHeld=false
local openSession=0
local function systemName(vehicle) return vehicle.ConsoleVehicleName or (vehicle:GetClass()=="marnal_mrp_sw_caesar_ru" and "TSAR" or "CAESAR") end
local paintActive, projected
local Atlas=include("marnal_caesar/cl_topography_atlas.lua")
M.ConsoleAtlas=Atlas

for name, size in pairs({Title=27, Text=20, Small=16, Button=22, Boot=58}) do
surface.CreateFont("MarnalFCS" .. name, {font="Consolas", size=size, weight=700})
end

local function displayMaterial(name, target)
return CreateMaterial(name, "UnlitGeneric", {["$basetexture"]=target:GetName(), ["$vertexcolor"]="0", ["$model"]="1", ["$nocull"]="1"})
end
local screen = GetRenderTarget("marnal_caesar_console_screen",1024,1024)
local screenMaterial = displayMaterial("marnal_caesar_himars_display",screen)
local standby = GetRenderTarget("marnal_caesar_console_standby",1024,1024)
local standbyMaterial = displayMaterial("marnal_caesar_console_standby_display",standby)
local standbyReady


local function neutralExposure(material)
local scale=render.GetHDREnabled() and render.GetToneMappingScaleLinear().x or 1
local exposure=math.max(scale,.05)^(-1/2.2)
material:SetVector("$color2",Vector(exposure,exposure,exposure))
end
local function prepareStandby()
if standbyReady then return end
render.PushRenderTarget(standby,0,0,W,H)
render.Clear(6,13,10,255)
cam.Start2D()
draw.SimpleText("CONDUITE DE TIR","MarnalFCSTitle",W/2,234,green,TEXT_ALIGN_CENTER)
draw.SimpleText("SOUS TENSION  •  APPUIS DÉPLOYÉS","MarnalFCSText",W/2,293,dim,TEXT_ALIGN_CENTER)
cam.End2D()
render.PopRenderTarget()
standbyReady=true
end
local function mapPoint(s,x,y)
if s.digital and M.ConsoleReliefWorld then return M.ConsoleReliefWorld(s,x,y-mapTop,W,mapBottom-mapTop) end
return s.center
end
local function mapPixel(s,pos)
local view=s.paintProjection
if view then
local delta=pos-view.center
return W/2+delta:Dot(view.right)*view.scale,centerY-delta:Dot(view.up)*view.scale
end
if s.digital and M.ConsoleReliefPixel then
local x,y=M.ConsoleReliefPixel(s,pos,W,mapBottom-mapTop)
return x,y+mapTop
end
return W/2,centerY
end

local function drawAtlas(s)
Atlas.Draw(s,W,mapBottom-mapTop,mapTop)
end

local buttons = {
{name="POWER", cx=-185.59, cy=419.91, w=120, h=105, action=2, bone="key_power", toggle=true},
{name="−", cx=166.66, cy=638.75, w=82, h=65, zoom=1.25, bone="key_zoom_out"},
{name="+", cx=253.59, cy=638.75, w=82, h=65, zoom=.8, bone="key_zoom_in"},
{name="CARTE", cx=427.47, cy=638.75, w=86, h=65, mode=true, bone="key_map_mode"},
{name="FIRE", cx=953.59, cy=227.79, w=120, h=105, action=4, bone="key_launch", toggle=false}
}

local function consoleStatus(vehicle)
local notice = vehicle:GetNW2String("MarnalConsoleNotice")
if notice ~= "" then return notice,red end
if not vehicle:GetNW2Bool("MarnalConsolePower") then return "APPUIS RELEVÉS",dim end
if not vehicle:GetSupports() then return "APPUIS NON DÉPLOYÉS",red end
if vehicle:GetNW2Float("MarnalConsoleDeployUntil") > CurTime() then return "DÉPLOIEMENT DES APPUIS",amber end
if not vehicle:GetNW2Bool("MarnalConsoleTarget") then return "CLIQUER SUR LA CARTE", green end
local status, tone, reload = M.TabletStatus(vehicle)
if reload > 0 then return string.format("RECHARGEMENT   %.0f s", reload),red end
return status, tone == "positive" and green or tone == "waiting" and amber or red
end

local function line(x1,y1,x2,y2,color)
surface.SetDrawColor(color)
surface.DrawLine(x1,y1,x2,y2)
end



local function visibleSegment(a,b,margin)
return not ((a.x < -margin and b.x < -margin) or (a.x > W+margin and b.x > W+margin)
or (a.y < mapTop-margin and b.y < mapTop-margin) or (a.y > mapBottom+margin and b.y > mapBottom+margin))
end
local function polygon(points,color)
local area=0
for i,a in ipairs(points) do local b=points[i%#points+1] area=area+a.x*b.y-b.x*a.y end
if area<0 then
for i=1,math.floor(#points/2) do
local j=#points+1-i
points[i],points[j]=points[j],points[i]
end
end
draw.NoTexture()
surface.SetDrawColor(color)
surface.DrawPoly(points)
end
local function stroke(a,b,width,color)
if not visibleSegment(a,b,width) then return end
local dx,dy=b.x-a.x,b.y-a.y
local length=math.sqrt(dx*dx+dy*dy)
if length<.01 then return end
local nx,ny=-dy/length*width/2,dx/length*width/2
polygon({{x=a.x+nx,y=a.y+ny},{x=b.x+nx,y=b.y+ny},{x=b.x-nx,y=b.y-ny},{x=a.x-nx,y=a.y-ny}},color)
end
local ink=Color(5,12,10,235)
local function contour(a,b,color,width)
stroke(a,b,(width or 2.4)+3,ink)
stroke(a,b,width or 2.4,color)
end
local function badge(text,x,y,color,align)
surface.SetFont("MarnalFCSText")
local width,height=surface.GetTextSize(text)
x=math.Clamp(x-(align==TEXT_ALIGN_RIGHT and width or 0),8,W-width-8)
y=math.Clamp(y,mapTop+6,mapBottom-height-8)
draw.RoundedBox(3,x-6,y-4,width+12,height+8,Color(4,13,10,225))
draw.SimpleText(text,"MarnalFCSText",x,y,color)
end
local function gridCode(pos)
local d=M.F4Bounds
if not d or not pos or pos.x<d.minX or pos.x>d.maxX or pos.y<d.minY or pos.y>d.maxY then return end
local col=math.min(9,math.floor((pos.x-d.minX)*10/(d.maxX-d.minX)))
local row=math.min(9,math.floor((d.maxY-pos.y)*10/(d.maxY-d.minY)))
return string.char(65+col)..(row+1)
end

local function radioGrid(s)
local d=M.F4Bounds
if not d or not Atlas.Ready(s) then return end
local x,y=mapPixel(s,Vector(d.minX,d.maxY,s.center.z))
local dx,dy=(d.maxX-d.minX)/(10*s.zoom),(d.maxY-d.minY)/(10*s.zoom)
local l,r=math.max(0,x),math.min(W,x+10*dx)
local t,b=math.max(mapTop,y),math.min(mapBottom,y+10*dy)
if r-l<32 or b-t<32 then return end
local function label(str,px,py)
surface.SetDrawColor(5,18,15,220)
surface.DrawRect(px-12,py-10,24,20)
draw.SimpleText(str,"MarnalFCSText",px,py,green,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
surface.SetDrawColor(235,249,241,80)
for i=0,10 do
local u,v=x+i*dx,y+i*dy
if u>=l and u<=r then surface.DrawRect(u,t,1,b-t) end
if v>=t and v<=b then surface.DrawRect(l,v,r-l,1) end
end
for i=0,9 do
local a,c=math.max(l,x+i*dx),math.min(r,x+(i+1)*dx)
if c-a>=30 then label(string.char(65+i),(a+c)/2,b-13) end

local margin=l>=30 or r<=W-30
local rowX=l>=30 and l-15 or r<=W-30 and r+15 or l+14
if rowX<240 and r<=W-30 then rowX=r+15 end
a,c=math.max(t,y+i*dy),math.min(b,y+(i+1)*dy)
if not margin then c=math.min(c,b-26) end
if rowX<240 then a=math.max(a,mapTop+42) end
if c-a>=22 then label(tostring(i+1),rowX,(a+c)/2) end
end
end


local function friendly(faction)
local ply=LocalPlayer()
local character=IsValid(ply) and ply.GetChar and ply:GetChar()
return character and isstring(faction) and faction~="" and character:GetFaction()==faction
end
local function mapZones()
local ctf=ParadoxMRP and ParadoxMRP.CapturePoints
return ctf and ctf.GetOrderedZones and ctf.GetOrderedZones() or {},ctf
end
local function zoneDistance(zone,pos)
if zone.shape=="box" and zone.minPos and zone.maxPos then
local dx=math.max(zone.minPos.x-pos.x,0,pos.x-zone.maxPos.x)
local dy=math.max(zone.minPos.y-pos.y,0,pos.y-zone.maxPos.y)
return math.sqrt(dx*dx+dy*dy)
end
return math.max(0,math.sqrt((pos.x-zone.pos.x)^2+(pos.y-zone.pos.y)^2)-(zone.radius or 0))
end

local bases={{id="russie",name="BASE RUSSE"},{id="france",name="BASE FRANÇAISE"}}
local function baseOutline(base)
local bounds,source=M.F4Bounds,MarnalMiradors and MarnalMiradors.zones and MarnalMiradors.zones[base.id]
if not bounds or not source then return end
if base.source~=source then
base.source,base.points=source,{}
local x,y=0,0
for i,p in ipairs(source) do
local point=Vector(bounds.minX+p[1]*(bounds.maxX-bounds.minX)/2048,bounds.maxY-p[2]*(bounds.maxY-bounds.minY)/2048,0)
base.points[i],x,y=point,x+point.x,y+point.y
end
base.center=Vector(x/#source,y/#source,0)
end
return base.points
end
local function drawBases(s)
local _,ctf=mapZones()
for _,base in ipairs(bases) do
local points=baseOutline(base)
if points then
local color=ctf and ctf.GetFactionColor and ctf.GetFactionColor(base.id) or white
local previous
for i=0,#points do
local x,y=mapPixel(s,points[i==0 and #points or i])
local current={x=x,y=y}
if previous then contour(previous,current,color,2) end
previous=current
end
local x,y=mapPixel(s,base.center)
if x>0 and x<W and y>mapTop and y<mapBottom then
surface.SetFont("MarnalFCSText")
badge(base.name,x-surface.GetTextSize(base.name)/2,y-10,color)
end
end
end
end
local function drawZones(s)
local zones,ctf=mapZones()
for index,zone in ipairs(zones) do
local x,y=mapPixel(s,zone.pos)
local color=ctf.GetFactionColor(zone.ownerFaction)
local radius=math.max((zone.radius or 0)/s.zoom,11)
local points={}
if zone.shape=="box" and zone.minPos and zone.maxPos then
local l,t=mapPixel(s,Vector(zone.minPos.x,zone.maxPos.y,0))
local r,b=mapPixel(s,Vector(zone.maxPos.x,zone.minPos.y,0))
points={{x=l,y=t},{x=r,y=t},{x=r,y=b},{x=l,y=b}}
radius=(b-t)/2
x,y=(l+r)/2,(t+b)/2
else
for i=1,32 do
local a=i*math.pi/16
points[i]={x=x+math.cos(a)*radius,y=y+math.sin(a)*radius}
end
end
if x>-radius and x<W+radius and y>mapTop-radius and y<mapBottom+radius then
polygon(points,Color(color.r,color.g,color.b,48))
for i,a in ipairs(points) do contour(a,points[i%#points+1],color,2) end
if x>0 and x<W and y>mapTop and y<mapBottom then
local name=string.upper(zone.name or ctf.GetZoneLetter(zone,index))
surface.SetFont("MarnalFCSText")
badge(name,x-surface.GetTextSize(name)/2,y-radius-32,color)
end
end
end
end

local function placeName(pos)
local inside=MarnalMiradors and MarnalMiradors.inside
local nearest,best=nil,100/M.MapMetersPerUnit()
for _,zone in ipairs((mapZones())) do
local distance=zoneDistance(zone,pos)
if distance<best then nearest,best=zone,distance end
end
if nearest and best<=0 then return string.upper(nearest.name),friendly(nearest.ownerFaction) end
for _,base in ipairs(bases) do
if inside and baseOutline(base) and inside(base.id,pos) then return base.name,friendly(base.id) end
end
if nearest then
return string.format("%s À %d m",string.upper(nearest.name),math.Round(best*M.MapMetersPerUnit())),
friendly(nearest.ownerFaction) and best<=M.Config.Radius
end
end

local function reticle(s,pos,color,size,fraction)
local x,y=mapPixel(s,pos)
if size>=20 then
local impact = s.impactRing
if not impact or impact.target:DistToSqr(pos)>1 then
impact={target=Vector(pos.x,pos.y,pos.z),points={},next=0}
s.impactRing=impact
end
local segments, radius = 48, M.Config.Radius
if s.mode==2 and impact.next < segments then
local deadline=SysTime()+.00055
for i=impact.next,math.min(impact.next+5,segments-1) do
local a=i*math.pi*2/segments
local sample=pos+Vector(math.cos(a),math.sin(a),0)*radius
local ground=M.TraceMapSurface(sample+Vector(0,0,radius*2+128),sample-Vector(0,0,8192))
impact.points[i]=ground and ground.HitPos or sample
impact.next=i+1
if SysTime()>=deadline then break end
end
end
local previous
local tint=Color(color.r,color.g,color.b,178)
for i=0,segments do
local a=i*math.pi*2/segments
local sample=s.mode==2 and impact.points[i%segments] or nil
if not sample then sample=pos+Vector(math.cos(a),math.sin(a),0)*radius end
local px,py=mapPixel(s,sample)
local current={x=px,y=py}
if previous then contour(previous,current,tint,1.25) end
previous=current
end
end
if x<14 or x>W-14 or y<mapTop+14 or y>mapBottom-14 then return end
local radius=size>=20 and 8 or 9
for _,axis in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
contour({x=x+axis[1]*5,y=y+axis[2]*5},{x=x+axis[1]*(radius+7),y=y+axis[2]*(radius+7)},color,3)
end
if size>=20 then
local distance=math.Round(M.HorizontalRange(s.vehicle,pos)*M.MapMetersPerUnit())
badge((gridCode(pos) and gridCode(pos).."  •  " or "")..string.format("%d m  •  IMPACT ~%d m",distance,math.Round(M.Config.Radius*M.MapMetersPerUnit())),x+25,y+24,color)
local place,ours=placeName(pos)
if place then badge(ours and "TIR AMI : "..place or place,x+25,y+54,ours and red or white) end
if fraction then
for i=1,64 do
local a,b=(i-1)*math.pi/32-math.pi/2,i*math.pi/32-math.pi/2
stroke({x=x+math.cos(a)*25,y=y+math.sin(a)*25},{x=x+math.cos(b)*25,y=y+math.sin(b)*25},4,i/64<=fraction and color or ink)
end
end
else
badge(systemName(s.vehicle),x+16,y+16,green)
end
end
local Sector=include("marnal_caesar/cl_console_sector.lua")

local function drawSector(s,vehicle,color)
if s.mode==2 then
Sector.Draw(s,color,W,mapTop,mapBottom,mapPixel,polygon,contour,stroke)
return
end
local position=vehicle:GetPos()
local heading,traverse,far=M.ConsoleSector(vehicle)
local function point(angle,distance)
local a=math.rad(heading+angle)
local x,y=mapPixel(s,position+Vector(math.cos(a),math.sin(a),0)*distance)
return {x=x,y=y}
end
local near=M.Config.MinRange
if far <= near then return end

local arc=math.rad(2*traverse)
local function subdivisions(radius)
return math.Clamp(math.ceil(arc*math.sqrt(radius/(s.zoom*3.6))),12,96)
end
local steps=subdivisions(far)
local fill=Color(color.r,color.g,color.b,22)
local a,b=point(-traverse,near),point(-traverse,far)
local firstA,firstB=a,b
for i=1,steps do
local angle=-traverse+2*traverse*i/steps
local c,d=point(angle,near),point(angle,far)
if math.max(a.x,b.x,c.x,d.x)>=0 and math.min(a.x,b.x,c.x,d.x)<=W
and math.max(a.y,b.y,c.y,d.y)>=mapTop and math.min(a.y,b.y,c.y,d.y)<=mapBottom then
polygon({a,b,d,c},fill)
end
contour(a,c,color,2.2)
contour(b,d,color,2.2)
a,b=c,d
end
contour(firstA,firstB,color,3)
contour(a,b,color,3)

for meters=100,math.floor(far*M.MapMetersPerUnit()),100 do
local distance=meters/M.MapMetersPerUnit()
if distance<=near or distance>=far then continue end
local previous=point(-traverse,distance)
local samples,tint=subdivisions(distance),Color(color.r,color.g,color.b,85)
for i=1,samples do
local p=point(-traverse+traverse*2*i/samples,distance)
stroke(previous,p,1.3,tint)
previous=p
end
local p=point(traverse*.65,distance)
if p.x>35 and p.x<W-70 and p.y>mapTop+45 and p.y<mapBottom-35 then
badge(meters.." m",p.x,p.y,color)
end
end
end


local function buttonAt(x,y)
for _, button in ipairs(buttons) do
if math.abs(x-button.cx)<=button.w/2 and math.abs(y-button.cy)<=button.h/2 then return button end
end
end

local function drawScreen(vehicle, s)
local status, tone = consoleStatus(vehicle)
surface.SetDrawColor(dark)
surface.DrawRect(0,0,W,H)
draw.SimpleText(vehicle.ConsoleTitle or "155 MM  /  CONDUITE DE TIR","MarnalFCSTitle",22,22,green,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
draw.SimpleText(status,"MarnalFCSText",W-22,22,tone,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
if s and s.open then
drawAtlas(s)
Radar.DrawMap(vehicle,function(pos) return mapPixel(s,pos) end,W,mapTop,mapBottom)
surface.SetDrawColor(4,16,12,s.digital and 12 or 105)
surface.DrawRect(0,mapTop,W,mapBottom-mapTop)
local sectorColor = vehicle:GetNW2Bool("MarnalConsoleTarget") and tone or amber
local center,angles,scale=M.ConsoleFrame(s,W,mapBottom-mapTop)
s.paintProjection={center=center,right=angles:Right(),up=angles:Up(),scale=scale}
render.SetScissorRect(0,mapTop,W,mapBottom,true)
drawSector(s,vehicle,sectorColor)
if M.F4Bounds then
drawBases(s)
drawZones(s)
end
radioGrid(s)
if MarnalLaser and MarnalLaser.Linked(vehicle) then
MarnalLaser.Draw(function(pos) return mapPixel(s,pos) end,W,mapTop,mapBottom,false)
end
if MarnalLaser and not vehicle:GetNW2Bool("MarnalConsoleRadar") then
badge("DÉSIGNATIONS LASER : ALLUMER LE RADAR",16,mapBottom-60,amber)
end
reticle(s,vehicle:GetPos(),green,13)
if vehicle:GetNW2Bool("MarnalConsoleTarget") then
local left = vehicle:GetNW2Float("MarnalCaesarNextFire")-CurTime()
local progress = left > 0 and math.Clamp(1-left/M.Config.Reload,0,1) or nil
reticle(s,vehicle:GetNW2Vector("MarnalCaesarTarget"),progress and red or tone,24,progress)
end
if s.orbit and s.orbit.terrain then
local x,y=mapPixel(s,s.orbit.anchor)
surface.SetDrawColor(dark)
surface.DrawOutlinedRect(x-5,y-5,11,11,3)
surface.SetDrawColor(green)
surface.DrawOutlinedRect(x-5,y-5,11,11)
end
render.SetScissorRect(0,0,0,0,false)
s.paintProjection=nil
local impact = vehicle:GetNW2Float("MarnalConsoleImpact")-CurTime()
if impact > 0 then
draw.SimpleText(string.format("IMPACT %.1f s",impact),"MarnalFCSButton",W-16,mapTop+10,amber,TEXT_ALIGN_RIGHT)
end
local mode = Atlas.Satellite.static and "CARTE 2D" or "SATELLITE • TOPO"
local relief=s.reliefState and s.reliefState.relief
if not Atlas.Ready(s) then mode=mode.." • PRÉPARATION" end
local cell=gridCode(s.mapHover)
if cell then
local place=placeName(s.mapHover)
mode=mode.."  •  "..cell..(place and "  •  "..place or "")
end
badge(mode,16,mapTop+12,green)
local _,halfArc,maximum=M.ConsoleSector(vehicle)
local label = vehicle.ConsoleSectorLabel or "SECTEUR"
draw.SimpleText(string.format("%s ±%d°  •  %.0f–%.0f m",label,halfArc,
M.Config.MinRange*M.MapMetersPerUnit(),maximum*M.MapMetersPerUnit()),
"MarnalFCSText",16,mapBottom+5,green)
if s.digital then
draw.SimpleText("CARTE : RECENTRER","MarnalFCSText",W-16,mapBottom+5,green,TEXT_ALIGN_RIGHT)
end
end
line(0,mapTop-1,W,mapTop-1,dim)
line(0,mapBottom,W,mapBottom,dim)
end

local bootStages = {"INITIALISATION", "NAVIGATION INERTIELLE", "RELIEF / CARTOGRAPHIE", "CONDUITE DE TIR", "SYSTÈME OPÉRATIONNEL"}
local function bootDisplay(progress,state)
surface.SetDrawColor(6,15,13,255)
surface.DrawRect(0,0,W,H)
for x=0,W,32 do line(x,0,x,H,Color(29,54,43,120)) end
for y=0,H,32 do line(0,y,W,y,Color(29,54,43,120)) end
if progress > .18 then
Atlas.Draw(state,W,mapBottom-mapTop,mapTop,true)
surface.SetDrawColor(6,15,13,210-progress*58)
surface.DrawRect(0,mapTop,W,mapBottom-mapTop)
end
draw.SimpleText(systemName(state.vehicle),"MarnalFCSBoot",W/2,265,green,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
draw.SimpleText("CONDUITE DE TIR • CARTOGRAPHIE TACTIQUE","MarnalFCSText",W/2,310,green,TEXT_ALIGN_CENTER)
local width,y=420,373
surface.SetDrawColor(37,63,49) surface.DrawRect((W-width)/2,y,width,5)
surface.SetDrawColor(green) surface.DrawRect((W-width)/2,y,width*progress,5)
draw.SimpleText(bootStages[math.min(#bootStages,math.floor(progress*#bootStages)+1)],"MarnalFCSSmall",W/2,y+25,green,TEXT_ALIGN_CENTER)
draw.SimpleText(string.format("%02d %%",math.floor(progress*100)),"MarnalFCSText",W/2,y+55,dim,TEXT_ALIGN_CENTER)
end

local advanceWheelZoom
hook.Add("PreRender","MarnalCaesar.ConsoleScreen",function()
if M.SatelliteCapture then return end
prepareStandby()
if not state or not state.open or not IsValid(state.vehicle) then return end
local powered = state.vehicle:GetNW2Bool("MarnalConsolePower")
if powered and not state.powered then state.bootAt = RealTime() end
if not powered then state.bootAt = nil end
state.powered = powered
advanceWheelZoom(state)
if powered then
Atlas.Prepare(state,W,mapBottom-mapTop)
if state.mode==2 then Sector.Prepare(state,state.vehicle) end
end
render.PushRenderTarget(screen,0,0,W,H)


render.Clear(0,0,0,255,true)
cam.Start2D()
local elapsed = state.bootAt and RealTime()-state.bootAt or math.huge
if powered and elapsed < 2.8 then
bootDisplay(elapsed/2.8,state)
elseif powered then
drawScreen(state.vehicle,state)
else
local message = state.vehicle:GetNW2String("MarnalConsoleNotice")
if message == "" then message = "POWER  /  APPUIS ET CANON" end
draw.SimpleText(message,"MarnalFCSText",W/2,H/2,dim,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
cam.End2D()
render.PopRenderTarget()
state.rendered=true
end)

local function mount(vehicle)
local seat = vehicle:GetGunnerSeat()
if not IsValid(seat) then return end

local position = vehicle.ConsoleMountPosition or (vehicle.MarnalKamazCab and Vector(160,-26,91.5) or Vector(119,-22,78.5))
local origin = vehicle:LocalToWorld(position)
local yaw = vehicle.ConsoleMountYaw or 0
local angle = vehicle:LocalToWorldAngles(Angle(-18,180+yaw,0))
local facing = vehicle:LocalToWorldAngles(Angle(0,yaw,0))
return origin, facing:Right():AngleEx(angle:Forward())
end
controller.Mount = mount

local function send(vehicle, action, target)
net.Start("MarnalCaesar.Console")
net.WriteEntity(vehicle)
net.WriteUInt(action,3)
if action==0 then net.WriteUInt(openSession,24) end
if target then net.WriteVector(target) end
net.SendToServer()
end

local function pointer(x,y,height)
local p = projected
if not p then return end
local direction=gui.ScreenToVector(x,y)
local hit=util.IntersectRayWithPlane(EyePos(),direction,p.origin+p.normal*(height or 0),p.normal)
if not hit or (hit-EyePos()):Dot(direction)<=0 then return end
local offset=hit-p.origin
return offset:Dot(p.right)/p.scale,offset:Dot(p.down)/p.scale
end

local function radarPointer()
local mx,my=gui.MousePos()
return pointer(mx,my,Radar.ButtonHeight)
end

local function zoom(s, factor, x, y)
local target = mapPoint(s,x,y)
s.zoom = math.Clamp(s.zoom*factor,2,M.F4Bounds and 64 or 32)
s.center = s.center + target - mapPoint(s,x,y)
end

local function clampMap(s)
local bounds=M.MapSolids.Bounds()
if bounds then
s.center.x=math.Clamp(s.center.x,bounds[1],bounds[2])
s.center.y=math.Clamp(s.center.y,bounds[3],bounds[4])
return
end
local delta = s.center-s.vehicle:GetPos()
delta.z = 0
if delta:LengthSqr() > M.MaxRange()^2 then
s.center = s.vehicle:GetPos()+delta:GetNormalized()*M.MaxRange()
end
end

advanceWheelZoom = function(s)
local wheel=s.wheelZoom
if not wheel then return end
local t=math.Clamp((RealTime()-wheel.at)/.105,0,1)
local nextZoom=Lerp(1-(1-t)^3,wheel.from,wheel.goal)
s.zoom=nextZoom
s.center=s.center+wheel.anchor-mapPoint(s,wheel.x,wheel.y)
clampMap(s)
if t>=1 then s.wheelZoom=nil end
end

local function clickTarget(s, x, y)
if s.digital and M.ConsoleReliefPick then
local point=M.ConsoleReliefPick(s,x,y-mapTop,W,mapBottom-mapTop)
if M.F4Bounds and (not Atlas.Ready(s) or not gridCode(point)) then return end
if point then send(s.vehicle,3,point) s.pendingPulse=point end
return
end

end

local function close(fromServer)
if not state or not state.open then return end
if not fromServer and IsValid(state.vehicle) then send(state.vehicle,1) end
if M.ClearConsoleRelief then M.ClearConsoleRelief(state) end
state.open, state.drag, state.hover, state.orbit = false,nil,nil,nil
state.mapHover,state.wheelZoom=nil,nil
projected = nil
if IsValid(panel) then panel:Remove() end
panel = nil
useHeld=input.IsKeyDown(KEY_E)
gui.EnableScreenClicker(false)
end

local function open(vehicle)
if state and state.open then close() return end
if not state or state.vehicle~=vehicle then
local heading,_,maximum=M.ConsoleSector(vehicle)
local initialRange=math.min(math.max(1300,M.Config.MinRange*1.4),maximum)

if M.F4Bounds then initialRange=maximum/2 end
state = {vehicle=vehicle, center=vehicle:GetPos()+Angle(0,heading,0):Forward()*initialRange,
zoom=M.F4Bounds and 32 or 6,digital=true,mode=1,yaw=0,tilt=37}
end
state.open,state.openedAt,state.blend,state.rendered=true,RealTime(),0,false
state.powered=vehicle:GetNW2Bool("MarnalConsolePower")
if not state.powered then state.bootAt=nil end
state.pendingPulse=nil
openSession=openSession%16777215+1
send(vehicle,0)
gui.EnableScreenClicker(true)
panel = vgui.Create("DPanel")
panel:SetSize(ScrW(),ScrH())
panel:SetMouseInputEnabled(true)
panel:SetKeyboardInputEnabled(false)
panel.Paint = function() end
panel.Think = function(self)
local x,y = pointer(gui.MousePos())
if not x then return end
local s = state
local orbit=s.orbit
if orbit then
local yaw=orbit.yaw+(x-orbit.x)*.24
local tilt=math.Clamp(orbit.tilt+(y-orbit.y)*.18,35,85)
if yaw~=s.yaw or tilt~=s.tilt then
s.yaw,s.tilt=yaw,tilt
s.center=orbit.center
local world=M.ConsoleReliefWorld(s,orbit.x,orbit.y-mapTop,W,mapBottom-mapTop,orbit.anchor.z)
s.center=orbit.center+orbit.anchor-world

if not orbit.terrain then clampMap(s) end
s.lastPan=RealTime()
end
end
if s.drag then
local drag = s.drag
if math.abs(x-drag.x)+math.abs(y-drag.y) > 7 then drag.moved = true end
if drag.moved then
s.center=drag.center
local at=mapPoint(s,x,y)
s.center=drag.center+drag.world-at
s.lastPan=RealTime()
clampMap(s)
end
end
s.hover = buttonAt(x,y) or Radar.Button(radarPointer())
if x>=0 and x<W and y>=mapTop and y<mapBottom and not s.drag and not s.orbit then
if (s.nextHover or 0)<RealTime() then
s.nextHover=RealTime()+.05
s.mapHover=M.ConsoleReliefPick(s,x,y-mapTop,W,mapBottom-mapTop)
end
else s.mapHover=nil end
self:SetCursor(s.drag and s.drag.moved and "sizeall" or s.hover and "hand" or "crosshair")
end
panel.OnMousePressed = function(self, code)
if code == MOUSE_RIGHT then
if RealTime()-state.openedAt >= .14 then
lastKey = true
close()
end
return
end
if code==MOUSE_MIDDLE and state.mode==2 then
if state.drag or state.orbit then return end
local x,y=pointer(gui.MousePos())
if x and x>=0 and x<=W and y>=mapTop and y<=mapBottom then
state.wheelZoom=nil
local surface=M.ConsoleOrbitPick(state,x,y-mapTop,W,mapBottom-mapTop)
local anchor=surface or M.ConsoleReliefWorld(state,x,y-mapTop,W,mapBottom-mapTop)
state.orbit={x=x,y=y,yaw=state.yaw,tilt=state.tilt,
center=state.center,anchor=anchor,terrain=surface~=nil}
self:MouseCapture(true)
end
return
end
if code ~= MOUSE_LEFT or state.orbit then return end
local x,y = pointer(gui.MousePos())
if not x then return end
local s = state
if Radar.Button(radarPointer()) then
s.radarPressed=RealTime()
send(vehicle,5)
surface.PlaySound("buttons/button14.wav")
return
end
local button = buttonAt(x,y)
if button then
s.pressed = s.pressed or {}
s.pressed[button] = RealTime()
s.wheelZoom=nil
if button.zoom then zoom(s,button.zoom,W/2,centerY)
elseif button.mode then

s.center=s.vehicle:GetPos()
clampMap(s)
s.drag,s.orbit=nil,nil
self:MouseCapture(false)
elseif button.action == 2 or consoleStatus(vehicle) == "PRÊT" then send(vehicle,button.action) end
surface.PlaySound("buttons/button14.wav")
elseif x >= 0 and x <= W and y >= mapTop and y <= mapBottom then
s.wheelZoom=nil
s.drag = {x=x,y=y,center=s.center,world=mapPoint(s,x,y)}
self:MouseCapture(true)
end
end
panel.OnMouseReleased = function(self, code)
if code==MOUSE_MIDDLE and state.orbit then state.orbit=nil self:MouseCapture(false) return end
if code ~= MOUSE_LEFT or not state.drag then return end
local drag = state.drag
state.drag = nil
self:MouseCapture(false)
if not drag.moved and vehicle:GetNW2Bool("MarnalConsolePower") then clickTarget(state,drag.x,drag.y) end
end
panel.OnMouseWheeled = function(_, delta)
local x,y = pointer(gui.MousePos())
if x and x >= 0 and x <= W and y >= mapTop and y <= mapBottom and not state.drag and not state.orbit then
local s=state
local previousGoal=s.wheelZoom and s.wheelZoom.goal or s.zoom
local goal=math.Clamp(previousGoal*(delta>0 and .8 or 1.25),2,M.F4Bounds and 64 or 32)
if goal~=s.zoom then
s.wheelZoom={at=RealTime(),from=s.zoom,goal=goal,x=x,y=y,anchor=mapPoint(s,x,y)}
else
s.wheelZoom=nil
end
return true
end
end
end
controller.Toggle = open
controller.Close = close

net.Receive("MarnalCaesar.ConsoleClosed",function()
local vehicle=net.ReadEntity()
local session=net.ReadUInt(24)
if state and state.vehicle==vehicle and session==openSession then close(true) end
end)
controller.IsOpen = function(vehicle) return state and state.open and state.vehicle == vehicle end

hook.Add("Think","MarnalCaesar.ConsoleFocus",function()
local ply = LocalPlayer()
local vehicle = IsValid(ply) and ply:lvsGetVehicle()
local pod = IsValid(ply) and ply:GetVehicle()
if not IsValid(vehicle) or not vehicle.MarnalArtillery or pod ~= vehicle:GetGunnerSeat() then
close()
if state then state.blend=0 end
lastVehicle,lastKey = nil,false
return
end
local use=input.IsKeyDown(KEY_E)
if state and state.open and use and not useHeld then close() end
useHeld=use
local key = ply:lvsKeyDown("ZOOM")
if key and not lastKey and lastVehicle == vehicle then open(vehicle) end
lastVehicle,lastKey = vehicle,key
end)

hook.Add("PlayerBindPress","MarnalCaesar.ConsoleUse",function(ply,bind,pressed)
if bind:lower():find("+use",1,true) and state and state.open then
if pressed then close() end
return true
end
end)

function controller.View(vehicle, ply, pos, angles, fov, pod)
local base = vehicle:LVSCalcView(ply,pos,angles,fov,pod)
if not state or state.vehicle ~= vehicle or state.blend <= 0 and not state.open then return base end
local frame = FrameNumber()
if state.viewFrame ~= frame then
state.viewFrame = frame
state.blend = math.Approach(state.blend,state.open and 1 or 0,math.min(RealFrameTime(),.05)*4.8)
end
local origin, angle = mount(vehicle)
if not origin then return base end
local focus = origin+angle:Right()*2.85
local goal = origin+angle:Up()*22.5-angle:Right()*1.4
local look = (focus-goal):Angle()
local t = state.blend^2*(3-2*state.blend)
return {origin=LerpVector(t,pos,goal),angles=LerpAngle(t,angles,look),fov=Lerp(t,fov,86),drawviewer=false}
end

function controller.Draw(vehicle)
if M.SatelliteCapture or paintActive or EyePos():DistToSqr(vehicle:GetPos()) > 450^2 then return end
local origin,angle = mount(vehicle)
if not origin then return end
local s = state and state.vehicle == vehicle and state or nil
local _,tone = consoleStatus(vehicle)
local powered=vehicle:GetNW2Bool("MarnalConsolePower")
local display=s and s.open and s.rendered and screenMaterial or powered and standbyReady and standbyMaterial or nil
if display then neutralExposure(display) end
local hitPlane = Panel.Draw(origin,angle,s,{
vehicle=vehicle,buttons=buttons,screenMaterial=display,
power=powered,tone=tone,
})
Radar.Draw(origin,angle,Panel.Scale,W,H,vehicle,s and s.radarPressed and RealTime()-s.radarPressed<.16)
if s and s.open then projected=hitPlane end
end
hook.Add("HUDPaint","MarnalCaesar.ConsoleHint",function()
local ply = LocalPlayer()
local vehicle = IsValid(ply) and ply:lvsGetVehicle()
if not IsValid(vehicle) or not vehicle.MarnalArtillery or ply:GetVehicle() ~= vehicle:GetGunnerSeat() then return end
local zoom = ply:lvsGetControls().ZOOM
local key = zoom == MOUSE_RIGHT and "Clic droit" or (zoom and input.GetKeyName(zoom)) or "Zoom LVS"
local label = controller.IsOpen(vehicle) and "Glisser pour déplacer  ·  Molette ou + / − pour zoomer  ·  CARTE : recentrer  ·  E / clic droit : quitter"
or key .. "   ·   Ouvrir la console"
draw.SimpleTextOutlined(label,"Trebuchet18",ScrW()/2,ScrH()-30,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,color_black)
end)
hook.Add("ShutDown","MarnalCaesar.ConsoleCleanup",function()
close()
Panel.Remove()
end)








