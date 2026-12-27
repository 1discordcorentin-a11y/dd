-- oink.industries
-- lua source: @entities/marnal_mrp_sw_marder1a5/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )
if pod == self:GetGunnerSeat() then

angles = ply:EyeAngles()
if not pod:GetThirdPersonMode() then
if ply:lvsKeyDown( "ZOOM" ) then

local ID = self:LookupAttachment( "view" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos
end

else

local ID = self:LookupAttachment( "turret" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos+Muzzle.Ang:Forward()*15.35-Muzzle.Ang:Up()*1.75+Muzzle.Ang:Right()*5
end

end
end
end
return pos, angles, fov
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )
return self:CalcTankView( ply, pos, angles, fov, pod )
end

