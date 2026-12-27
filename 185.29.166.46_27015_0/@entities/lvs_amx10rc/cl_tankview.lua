-- oink.industries
-- lua source: @entities/lvs_amx10rc/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )
if ply == self:GetDriver() and not pod:GetThirdPersonMode() then
local vieworigin, found = self:GetTurretViewOrigin()

if found then pos = vieworigin end
elseif ply == self:GetDriver() and pod:GetThirdPersonMode() then
local ID = self:LookupAttachment( "turret" )
local Muzzle = self:GetAttachment( ID )
pos = Muzzle.Pos + Vector(0,0,20)
end

if pod == self:GetGunnerSeat() then

local ID = self:LookupAttachment( "turret" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos + Muzzle.Ang:Right()*(21) + Muzzle.Ang:Up()*(12) + Muzzle.Ang:Forward()*(7)
end
end

if pod == self:GetCommanderSeat() and not pod:GetThirdPersonMode() then
local ID = self:LookupAttachment( "turret" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos + Muzzle.Ang:Right()*(21) + Muzzle.Ang:Up()*(15) + Muzzle.Ang:Forward()*(-20)
end
end

if pod == self:GetLoaderSeat() and not pod:GetThirdPersonMode() then
local ID = self:LookupAttachment( "turret" )

local Muzzle = self:GetAttachment( ID )

if Muzzle then
pos =  Muzzle.Pos + Muzzle.Ang:Right()*(-21) + Muzzle.Ang:Up()*(15) + Muzzle.Ang:Forward()*(3)
end
end

return pos, angles, fov
end
