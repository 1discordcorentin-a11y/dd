-- oink.industries
-- lua source: @marnal_caesar/cl_topography_style.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

local S={Color=Color(70,255,67),Brightness=1.55,Glow=.75*.35,LineWidth=1.1,Intro=2.8}
local material=CreateMaterial("marnal_topography_native_lines","UnlitGeneric",{
["$basetexture"]="marnal/vehicules/caesar/atlas/contour_profile",["$vertexcolor"]="1",["$vertexalpha"]="1",["$translucent"]="1",["$nocull"]="1"})
local bounds=setmetatable({}, {__mode="k"})
function S.Index(object, vertices, pause)
local loX,loY,loZ=math.huge,math.huge,math.huge
local hiX,hiY,hiZ=-math.huge,-math.huge,-math.huge
for i,v in ipairs(vertices) do
local x,y,z=v.pos.x,v.pos.y,v.pos.z
loX,loY,loZ=math.min(loX,x),math.min(loY,y),math.min(loZ,z)
hiX,hiY,hiZ=math.max(hiX,x),math.max(hiY,y),math.max(hiZ,z)
if pause and i%512==0 then pause() end
end
bounds[object]={center=Vector((loX+hiX)/2,(loY+hiY)/2,(loZ+hiZ)/2),
half=Vector((hiX-loX)/2,(hiY-loY)/2,(hiZ-loZ)/2)}
end
function S.Visibility(center,angles,w,h)
local right,up=angles:Right(),angles:Up()
local absRight=Vector(math.abs(right.x),math.abs(right.y),math.abs(right.z))
local absUp=Vector(math.abs(up.x),math.abs(up.y),math.abs(up.z))
return function(object)
local box=bounds[object]
if not box then return true end
local delta=box.center-center
return math.abs(delta:Dot(right))<=w/2+box.half:Dot(absRight)+4
and math.abs(delta:Dot(up))<=h/2+box.half:Dot(absUp)+4
end
end

local function flush(job,lod)
local vertices=job.buffers[lod]
if #vertices==0 then return end
local object=Mesh(material) object:BuildFromTriangles(vertices)
job.contours[lod][#job.contours[lod]+1]=object
S.Index(object,vertices,function() if SysTime()>=job.deadline then coroutine.yield() end end)
job.buffers[lod]={}
end
function S.Begin(job)
job.buffers,job.contours,job.segments={},{},0
for i=1,5 do job.buffers[i]={} job.contours[i]={} end
end
local function segment(job,lod,a,b,band,lighting)
local delta=b-a
local length=delta:Length2D()
if length<.02 then return end
local unit=Vector(-delta.y/length,delta.x/length,0)
local units=2^lod
local major=band%5==0
local inner=S.LineWidth*.5*units*(major and 1.35 or 1)
local outer=inner+.65*units
local strength=math.Clamp(lighting*S.Brightness*.68, .35,1)
local color=Color(70*strength,255*strength,67*strength,major and 230 or 155)
local offset=unit*outer

local overlap=delta*(math.min(length*.16,units*.19)/length)
a,b=a-overlap,b+overlap
local lift=Vector(0,0,3.2)

local a0={pos=a-offset+lift,color=color,u=0,v=.5}
local a1={pos=a+offset+lift,color=color,u=1,v=.5}
local b0={pos=b-offset+lift,color=color,u=0,v=.5}
local b1={pos=b+offset+lift,color=color,u=1,v=.5}
local vertices=job.buffers[lod]
local n=#vertices
vertices[n+1],vertices[n+2],vertices[n+3]=a0,b0,b1
vertices[n+4],vertices[n+5],vertices[n+6]=a0,b1,a1
if #vertices>=12000 then flush(job,lod) end
end
function S.AddContour(job,a,b,band,lighting)
job.segments=job.segments+1
if job.recordSegment then job.recordSegment(job,a,b,band,lighting) end
for lod=1,5 do
local stride=2^(lod-1)
if band%stride==0 then segment(job,lod,a,b,band/stride,lighting) end
end
end
function S.Triangle(job,va,vb,vc)
local a,b,c=va.pos,vb.pos,vc.pos
local normal=(b-a):Cross(c-a):GetNormalized()

if math.abs(normal.z)<.18 then return end
local lo,hi=math.min(a.z,b.z,c.z),math.max(a.z,b.z,c.z)
if hi-lo<.01 then return end
local unit=1/MarnalCaesar.Config.MetersPerUnit
local first,last=math.ceil(lo/unit),math.floor((hi-.001)/unit)
local lighting=.65+.3*math.abs(normal.z)+.1*normal.x-.08*normal.y
local edgeStart,edgeEnd={a,b,c},{b,c,a}
for k=first,last do
local z=k*unit
local firstPoint,secondPoint
for edge=1,3 do
local p,q=edgeStart[edge],edgeEnd[edge]
if (p.z<=z and q.z>z) or (q.z<=z and p.z>z) then
local point=LerpVector((z-p.z)/(q.z-p.z),p,q)
if firstPoint then secondPoint=point break end
firstPoint=point
end
end
if secondPoint then
S.AddContour(job,firstPoint,secondPoint,k,lighting)
end
if k%16==0 and SysTime()>=job.deadline then coroutine.yield() end
end
end
function S.Finish(job)
for i=1,5 do flush(job,i) end
job.buffers=nil
end
function S.Select(job,scale)
local lod=math.Clamp(math.floor(math.log(1/scale)/math.log(2)+.5),1,5)
return job.contours[lod],2^(lod-1),lod
end
function S.Draw(job,scale,visible)
render.SetMaterial(MarnalPackChemins.Material(material))
local meshes=S.Select(job,scale)
local drawn=0
for _,object in ipairs(meshes) do
if not visible or visible(object) then object:Draw() drawn=drawn+1 end
end
return #meshes-drawn
end
return S

