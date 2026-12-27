-- oink.industries
-- lua source: @marnal_caesar/cl_console_sector.lua
local M=MarnalCaesar
local C=M.Config
local Sector={}
local heights={8192,4096,2048,1024}

local function ground(point)
for _,height in ipairs(heights) do
local hit=M.TraceMapGround(point,height,16384)
if hit then return hit.HitPos end
end
end

function Sector.Prepare(s,vehicle)
local pos=vehicle:GetPos()
local yaw,halfArc,far=M.ConsoleSector(vehicle)
local columns=math.max(24,math.ceil(halfArc/2))
if far<=C.MinRange then s.terrainSector=nil return end
local sector=s.terrainSector
if not sector or sector.origin:DistToSqr(pos)>16^2 or math.abs(math.AngleDifference(sector.yaw,yaw))>.15 or sector.far~=far then
local rows={}
local function row(distance,major)
rows[#rows+1]={distance=distance,major=major,points={}}
end
row(C.MinRange)
local spacing=25/C.MetersPerUnit
for i=1,math.floor(far/spacing) do
local distance=i*spacing
if distance>C.MinRange+16 and distance<far-16 then row(distance,i%4==0) end
end
row(far)
sector={origin=pos,yaw=yaw,far=far,rows=rows,progress=0,columns=columns}
s.terrainSector=sector
end
local rows=sector.rows
local total=#rows*(columns+1)
local deadline=SysTime()+.00065
while sector.progress<total and SysTime()<deadline do
local i=math.floor(sector.progress/(columns+1))+1
local j=sector.progress%(columns+1)
local a=math.rad(sector.yaw-halfArc+2*halfArc*j/columns)
local row=rows[i]
local point=sector.origin+Vector(math.cos(a),math.sin(a),0)*row.distance
row.points[j+1]=ground(point)
sector.progress=sector.progress+1
end
end

function Sector.Draw(s,color,width,top,bottom,project,polygon,contour,stroke)
local sector=s.terrainSector
if not sector then return end
local columns=sector.columns
local rows=sector.rows
local fill=Color(color.r,color.g,color.b,16)
local guide=Color(color.r,color.g,color.b,90)
local previous
for i,row in ipairs(rows) do
local points={}
for j,p in pairs(row.points) do
local x,y=project(s,p)
points[j]={x=x,y=y}
end
for j=1,columns do
local a,b=points[j],points[j+1]
local c,d=previous and previous[j],previous and previous[j+1]
if a and b and c and d and math.max(a.x,b.x,c.x,d.x)>=0 and math.min(a.x,b.x,c.x,d.x)<=width
and math.max(a.y,b.y,c.y,d.y)>=top and math.min(a.y,b.y,c.y,d.y)<=bottom then
polygon({a,b,c},fill)
polygon({b,d,c},fill)
end
if a and b then
if i==1 or i==#rows then contour(a,b,color,2.2)
elseif row.major then stroke(a,b,1.3,guide) end
end
end
if previous then
for _,j in ipairs({1,columns+1}) do
if previous[j] and points[j] then contour(previous[j],points[j],color,2.5) end
end
end
previous=points
end
end

return Sector

