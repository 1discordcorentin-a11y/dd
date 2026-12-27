-- oink.industries
-- lua source: @marnal_caesar/cl_scorpion_radar.lua
local Radar = {ButtonHeight = 1.5324}
local green, red, amber = Color(88, 240, 149), Color(242, 70, 64), Color(247, 173, 56)
local shell, glass = Color(26, 33, 29), Color(6, 18, 13)
local grid = Color(51, 94, 66)
local left, top, width, height = 568, -282, 254, 228
local keyX, keyY, keyW, keyH = 38, 182, 176, 35
local scopeX, scopeY, radius = 127, 99, 66
local rings = {}
for i = 0, 48 do
local a = i * math.pi / 24
rings[i] = {math.cos(a), math.sin(a)}
end

function Radar.Button(x, y)
return x ~= nil and x >= left + keyX and x <= left + keyX + keyW
and y >= top + keyY and y <= top + keyY + keyH
end

local function signal(vehicle)
if not vehicle:GetNW2Bool("MarnalConsolePower") or not vehicle:GetNW2Bool("MarnalConsoleRadar") then
return red, "ARRÊT"
end
if vehicle:GetNW2Bool("MarnalScorpionJammed") then return amber, "BROUILLÉ" end
local scorpion = MarnalScorpion
local feed = scorpion and scorpion.GetFeed(vehicle)
return green, feed and feed.linked and "LIAISON" or "EN ATTENTE", feed and feed.linked and feed or nil
end

local function drawCircle(x, y, r)
for i = 1, 48 do
local a, b = rings[i - 1], rings[i]
surface.DrawLine(x + a[1] * r, y + a[2] * r, x + b[1] * r, y + b[2] * r)
end
end

local function contacts(feed, callback)
if not feed then return end
local age = RealTime() - feed.time
for _, contact in ipairs(feed.contacts) do
if contact.kind == MarnalScorpion.Kinds.armor
or contact.kind >= MarnalScorpion.Kinds.laser and contact.remaining > age then
callback(contact, contact.kind >= MarnalScorpion.Kinds.laser and amber or green)
end
end
end

function Radar.DrawMap(vehicle, project, mapW, mapTop, mapBottom)
local _, _, feed = signal(vehicle)
contacts(feed, function(contact, color)
local x, y = project(contact.position)
if x < 8 or x > mapW - 8 or y < mapTop + 8 or y > mapBottom - 8 then return end
surface.SetDrawColor(8, 15, 12, 240)
surface.DrawRect(x - 6, y - 5, 12, 10)
surface.SetDrawColor(color)
surface.DrawOutlinedRect(x - 6, y - 5, 12, 10, 1.5)
surface.DrawLine(x - 3, y + 2, x + 3, y - 2)
end)
end

local caseModel,keyModel
local function body(corner,angle,scale,pressed,color)
if not IsValid(caseModel) then
caseModel=ClientsideModel("models/marnal/vehicules/mrp/377a95a0ad88842401be5d7e.mdl",RENDERGROUP_OPAQUE)
if IsValid(caseModel) then caseModel:SetNoDraw(true) end
end
if not IsValid(keyModel) then
keyModel=ClientsideModel("models/marnal/vehicules/mrp/0eb164eef2a6e71d467f03ae.mdl",RENDERGROUP_OPAQUE)
if IsValid(keyModel) then keyModel:SetNoDraw(true) end
end
local modelAngle=Angle(angle.p,angle.y,angle.r)
modelAngle:RotateAroundAxis(angle:Up(),-90)
if IsValid(caseModel) then
caseModel:SetPos(corner)
caseModel:SetAngles(modelAngle)
caseModel:SetupBones()
caseModel:DrawModel()
end
local depression=pressed and .07 or 0
if IsValid(keyModel) then
keyModel:SetPos(corner-angle:Up()*depression)
keyModel:SetAngles(modelAngle)
keyModel:SetupBones()
keyModel:DrawModel()
end
return corner+angle:Up()*(.180-depression)
end
hook.Add("ShutDown","MarnalScorpion.RadarMeshCleanup",function()
if IsValid(caseModel) then caseModel:Remove() end
if IsValid(keyModel) then keyModel:Remove() end
end)

function Radar.Draw(origin,angle,scale,screenW,screenH,vehicle,pressed)
local corner=origin+angle:Forward()*(left-screenW/2)*scale
+angle:Right()*(top-screenH/2)*scale+angle:Up()*1.778
local color,status,feed=signal(vehicle)
local keyPlane=body(corner,angle,scale,pressed,color)
cam.Start3D2D(corner,angle,scale)
draw.NoTexture()
surface.SetDrawColor(3,12,13)
surface.DrawRect(12,12,width-24,164)
surface.SetDrawColor(66,92,86)
surface.DrawOutlinedRect(12,12,width-24,164,1)
draw.SimpleText("SCORPION","MarnalFCSText",23,20,Color(194,225,216))
surface.SetDrawColor(color.r,color.g,color.b,42)
drawCircle(width-29,28,9)
draw.NoTexture()
local lamp={}
for i=0,24 do
local a=i*math.pi/12
lamp[#lamp+1]={x=width-29+math.cos(a)*4,y=28+math.sin(a)*4}
end
surface.SetDrawColor(color)
surface.DrawPoly(lamp)
local cx,cy,r=127,103,59
local active=color==green
local ink=active and Color(43,94,80) or Color(31,49,46)
surface.SetDrawColor(ink)
for i=1,3 do drawCircle(cx,cy,r*i/3) end
for i=0,35 do
local a=i*math.pi/18
local inner=i%3==0 and r-5 or r-2
surface.DrawLine(cx+math.cos(a)*inner,cy+math.sin(a)*inner,cx+math.cos(a)*r,cy+math.sin(a)*r)
end
surface.SetDrawColor(ink.r,ink.g,ink.b,130)
surface.DrawLine(cx-r,cy,cx+r,cy)
surface.DrawLine(cx,cy-r,cx,cy+r)
draw.SimpleText("N","MarnalFCSSmall",cx,40,Color(155,190,177),TEXT_ALIGN_CENTER)
local count=0
if active then
local sweep=RealTime()*.85
draw.NoTexture()
for i=1,32 do
local a,b=sweep-i*.035,sweep-(i-1)*.035
surface.SetDrawColor(57,230,150,55*(1-(i-1)/32)^2)
surface.DrawPoly({{x=cx,y=cy},{x=cx+math.cos(a)*r,y=cy+math.sin(a)*r},{x=cx+math.cos(b)*r,y=cy+math.sin(b)*r}})
end
surface.SetDrawColor(132,255,196,210)
surface.DrawLine(cx,cy,cx+math.cos(sweep)*r,cy+math.sin(sweep)*r)
contacts(feed,function(contact,tint)
local delta=contact.position-feed.origin
local range=math.max(feed.range/MarnalScorpion.Meters,1)
if delta:Length2DSqr()>range^2 then return end
count=count+1
local x,y=-delta.y/range*(r-4),-delta.x/range*(r-4)
local strength=100+155*math.exp(-((sweep-math.atan2(y,x))%(math.pi*2))*.8)
surface.SetDrawColor(tint.r,tint.g,tint.b,strength*.3)
drawCircle(cx+x,cy+y,6)
surface.SetDrawColor(tint.r,tint.g,tint.b,strength)
surface.DrawOutlinedRect(cx+x-3,cy+y-3,6,6,1)
end)
elseif color==amber then
surface.SetDrawColor(amber.r,amber.g,amber.b,110)
for i=0,5 do
local y=68+i*13
local x=cx+math.sin(RealTime()*2+i*3)*15
surface.DrawLine(x-24,y,x+24,y)
end
end
surface.SetDrawColor(active and green or ink)
surface.DrawLine(cx-3,cy+3,cx,cy-4)
surface.DrawLine(cx,cy-4,cx+3,cy+3)
local text=Color(140,179,164)
draw.SimpleText(feed and string.format("%.0f m",feed.range) or "— m","MarnalFCSSmall",23,153,text)
draw.SimpleText(string.format("%02d",count),"MarnalFCSSmall",width-23,153,text,TEXT_ALIGN_RIGHT)
cam.End3D2D()
cam.Start3D2D(keyPlane,angle,scale)
draw.NoTexture()
surface.SetDrawColor(color.r,color.g,color.b,180)
surface.DrawRect(keyX+11,keyY+10,3,keyH-20)
draw.SimpleText("RADAR  "..status,"MarnalFCSSmall",width/2+5,keyY+keyH/2,color,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
cam.End3D2D()
end

return Radar

