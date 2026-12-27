-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_vbci/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )

if pod == self:GetGunnerSeat() then

angles = ply:EyeAngles()

if not pod:GetThirdPersonMode() then

local ID = self:LookupAttachment( "sight" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

end
end

if pod == self:GetCommSeat() then

if not pod:GetThirdPersonMode() then

local ID = self:LookupAttachment( "comm_cam" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

end
end

return pos, angles, fov
end
