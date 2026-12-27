-- oink.industries
-- lua source: @entities/marnal_centaure_lvs/cl_toit.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local glow=Material("sprites/light_glow02_add")
local groups={1,2,2,1}
local feux={"CentaureFeu1","CentaureFeu2","CentaureFeu3","CentaureFeu4"}
local halo,coeur=Color(32,106,255,235),Color(121,188,255,240)
local versVue,projection=Vector(),Vector()
local decalages={}


local allumes={}
function ENT:ClignotementToit()
local t=CurTime()%1
local flash=t%.5
self.PhaseBleus=self:GetNW2Bool("CentaureBleus") and
(flash<.105 or (flash>.18 and flash<.285)) and (t<.5 and 1 or 2) or 0
allumes[self]=self.PhaseBleus>0 or nil
end
local function dessinerFeu(car,point,eye,up)
local decalage=decalages[point]
if not decalage then
decalage=point.pos+Vector(0,0,2.50*point.scale)
decalages[point]=decalage
end
local centre=car:LocalToWorld(decalage)
versVue:Set(eye)
versVue:Sub(centre)
projection:Set(up)
projection:Mul(versVue:Dot(up))
versVue:Sub(projection)
versVue:Normalize()
versVue:Mul(4.44)
versVue:Mul(point.scale)
versVue:Add(centre)
render.DrawSprite(versVue,12.5*point.scale,10.5*point.scale,halo)
render.DrawSprite(versVue,5*point.scale,3.8*point.scale,coeur)
end
hook.Add("PostDrawTranslucentRenderables","Centaure.LampesProtegees",function(depth,sky)
if depth or sky or next(allumes)==nil then return end
render.SetMaterial(MarnalPackChemins.Material(glow))
local eye=EyePos()
for car in pairs(allumes) do
if not IsValid(car) then
allumes[car]=nil
elseif not car:IsDormant() and (car.PhaseBleus or 0)>0 and car:GetPos():DistToSqr(eye)<4000^2 then
local up=car:GetUp()
for i,point in ipairs(car.CentaureGyrophares) do
if groups[i]==car.PhaseBleus and IsValid(car:GetNW2Entity(feux[i])) then
dessinerFeu(car,point,eye,up)
end
end
end
end
end)

