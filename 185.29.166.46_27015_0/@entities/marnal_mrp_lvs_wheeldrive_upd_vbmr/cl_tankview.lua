-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_vbmr/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )

if pod == self:GetGunnerSeat() then

angles = ply:EyeAngles()

if not pod:GetThirdPersonMode() then

local ID = self:LookupAttachment( "sight" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos = Muzzle.Pos
angles = Muzzle.Ang
end

end
end

return pos, angles, fov
end


local GriffonBaseTankView = ENT.CalcTankView
function ENT:CalcTankView( ply, pos, angles, fov, pod )
local view = GriffonBaseTankView( self, ply, pos, angles, fov, pod )
if pod == self:GetGunnerSeat() and not pod:GetThirdPersonMode() then
view.znear = 0.5
end
return view
end

