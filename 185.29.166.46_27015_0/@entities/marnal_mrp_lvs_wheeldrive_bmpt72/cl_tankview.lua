-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_bmpt72/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride(ply,pos,angles,fov,pod)
if pod==self:GetDriverSeat() and not pod:GetThirdPersonMode() then

pos=self:LocalToWorld(Vector(86,0,70))
end
return pos,angles,fov
end

local nativeTankView=ENT.CalcTankView
function ENT:CalcTankView(ply,pos,angles,fov,pod)
if pod~=self:GetDriverSeat() or not pod:GetThirdPersonMode() then
return nativeTankView(self,ply,pos,angles,fov,pod)
end
local focus=self:LocalToWorld(Vector(0,0,78))
local orbit=self:WorldToLocalAngles(angles)
orbit.p=math.Clamp(orbit.p,-10,80)
orbit=self:LocalToWorldAngles(orbit)
local radius=math.max(300,(self:OBBMaxs()-self:OBBMins()):Length()*.85)
local distance=radius*math.max(.7,1+pod:GetCameraDistance())
local endpoint=focus-orbit:Forward()*distance+self:GetUp()*(65+radius*pod:GetCameraHeight())
local tr=util.TraceHull({start=focus,endpos=endpoint,mins=Vector(-6,-6,-6),maxs=Vector(6,6,6),
filter=function(e)
local c=e:GetClass()
return not e.LVS and not e:IsVehicle() and not c:StartWith('lvs_') and not c:StartWith('player') and not c:StartWith('prop_') and c~='marnal_mrp_vehicle_parity_part'
end})
local origin=tr.HitPos+(tr.Hit and tr.HitNormal*6 or vector_origin)
return {origin=origin,angles=(focus-origin):Angle(),fov=fov,drawviewer=true}
end

