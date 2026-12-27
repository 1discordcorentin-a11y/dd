-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_panhard_vps/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )

if pod == self:GetRearGunnerSeat() then

if not pod:GetThirdPersonMode() then

local ID = self:LookupAttachment( "m2_eye" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

end
end

return pos, angles, fov
end
