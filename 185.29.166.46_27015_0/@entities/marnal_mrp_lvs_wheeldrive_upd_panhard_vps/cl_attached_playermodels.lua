-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_panhard_vps/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")


local SEAT_POS_1, SEAT_ANG_1 = Vector(-6,-25,0), Angle(0,0,-90)

function ENT:DrawDriver()
local pod = self:GetRearGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "passenger" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "passenger" ) return end

local ID = self:LookupAttachment( "m2_gunner" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "passenger" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_1, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "passenger" )

model:SetSequence( "run_camera" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:PreDraw()
self:DrawDriver()
return true
end

