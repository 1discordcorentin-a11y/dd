-- oink.industries
-- lua source: @entities/marnal_mrp_sw_flarakpz1/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )
if pod == self:GetGunnerSeat() then
angles = ply:EyeAngles()
if not pod:GetThirdPersonMode() then
local ID = self:LookupAttachment( "view" )
local Muzzle = self:GetAttachment( ID )
if Muzzle then
pos =  Muzzle.Pos
end
end
elseif pod == self:GetCommanderSeat() then
angles = ply:EyeAngles()
if not pod:GetThirdPersonMode() then
pos = self:LocalToWorld(Vector(-10,-6,72.5))
end
end
return pos, angles, fov
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )
return self:CalcTankView( ply, pos, angles, fov, pod )
end

