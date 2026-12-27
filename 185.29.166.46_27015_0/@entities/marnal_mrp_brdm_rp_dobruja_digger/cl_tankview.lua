-- oink.industries
-- lua source: @entities/marnal_mrp_brdm_rp_dobruja_digger/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )
if ply == self:GetDriver() and not pod:GetThirdPersonMode() then
local ID = self:LookupAttachment( "cam" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

end

if pod == self:GetGunnerSeat() then

angles = ply:EyeAngles()

if not pod:GetThirdPersonMode() then
if ply:lvsKeyDown( "ZOOM" ) then

local ID = self:LookupAttachment( "sight" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

else

local ID = self:LookupAttachment( "gunner_eye" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos  - Muzzle.Ang:Forward() * -2
end

end
end
end

if pod == self:GetCommSeat() and not pod:GetThirdPersonMode() then
if ply:lvsKeyDown( "ZOOM" ) then

local ID = self:LookupAttachment( "pcam_zoom" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos = Muzzle.Pos
angles = Angle( Muzzle.Ang.p, Muzzle.Ang.y, 0 )
end

else

local ID = self:LookupAttachment( "pcam" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

end
end

return pos, angles, fov
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )
return self:CalcTankView( ply, pos, angles, fov, pod )
end

