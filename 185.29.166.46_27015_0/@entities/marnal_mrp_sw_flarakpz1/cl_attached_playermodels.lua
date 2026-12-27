-- oink.industries
-- lua source: @entities/marnal_mrp_sw_flarakpz1/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

local SEAT_POS_1 = Vector(-10,5,-25)
local SEAT_ANG_1 = Angle(0,0,0)

function ENT:DrawGunner()
local pod = self:GetGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "gunner" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "gunner" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "gunner" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_1, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "gunner" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:PreDraw()
self:DrawGunner()
return true
end
function ENT:PreDrawTranslucent()
self:DrawGunner()
return true
end

