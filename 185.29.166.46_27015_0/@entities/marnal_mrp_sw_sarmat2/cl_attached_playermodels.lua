-- oink.industries
-- lua source: @entities/marnal_mrp_sw_sarmat2/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

local SEAT_POS_1 = Vector(0,0,-40)
local SEAT_ANG_1 = Angle(0,90,0)
local SEAT_POS_2 = Vector(-20,-25,25)
local SEAT_ANG_2 = Angle(-20,90,0)
local SEAT_POS_3 = Vector(-5,-5,-40)

function ENT:DrawGunner()
local pod = self:GetGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "passenger" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "passenger" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )
local ID2= self:LookupAttachment( "root" )
local Att2 = self:GetAttachment( ID2 )

if not Att then self:RemovePlayerModel( "passenger" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_1, SEAT_ANG_1, Att.Pos, Att.Ang )
local Pos2,Ang2 = LocalToWorld( SEAT_POS_2, SEAT_ANG_2, Att2.Pos, Att2.Ang )
local Pos3,Ang3 = LocalToWorld( SEAT_POS_3, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "passenger" )

if self:GetHatch() then
if self:GetLoadout() == 1 then
model:SetSequence( "idle_camera" )
else
model:SetSequence( "idle_dual" )
end
if self:GetLoadout() == 5 then
model:SetRenderOrigin( Pos3 )
model:SetRenderAngles( Ang3 )
else
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
end
else
model:SetSequence( "sit" )
model:SetRenderOrigin( Pos2 )
model:SetRenderAngles( Ang2 )
end
model:DrawModel()
end

function ENT:PreDraw()
self:DrawGunner()
return true
end

