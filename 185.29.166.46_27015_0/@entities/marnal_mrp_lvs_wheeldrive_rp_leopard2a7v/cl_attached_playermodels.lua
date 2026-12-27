-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_rp_leopard2a7v/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")


local SEAT_POS_1, SEAT_ANG_1 = Vector(-2,-4,-1), Angle(-5,0,-90)
local SEAT_POS_2, SEAT_ANG_2 = Vector(-3,-5,0), Angle(0,0,-90)
local SEAT_POS_3, SEAT_ANG_3 = Vector(-5,5,-6), Angle(-141,0,-90)
local SEAT_POS_4, SEAT_ANG_4 = Vector(8,-45,0), Angle(0,0,-90)

function ENT:DrawGunner()
local pod = self:GetGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "gunner" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "gunner" ) return end

local ID = self:LookupAttachment( "gunner_seat" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "gunner" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_1, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "gunner" )

model:SetSequence( "sit_passive" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:DrawComm()
local pod = self:GetCommSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "commander" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "commander" ) return end

local ID = self:LookupAttachment( "comm_seat" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "commander" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_2, SEAT_ANG_2, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "commander" )

model:SetSequence( "sit_slam" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:DrawLoader()
local pod = self:GetLoaderSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "loader" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "loader" ) return end

local ID = self:LookupAttachment( "loader" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "loader" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_3, SEAT_ANG_3, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "loader" )

model:SetSequence( "idle_knife" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:DrawTopGunner()
local pod = self:GetTopGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "topgunner" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "topgunner" ) return end

local ID = self:LookupAttachment( "mg_gunner_seat" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "topgunner" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_4, SEAT_ANG_4, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "topgunner" )

model:SetSequence( "idle_all_01" )
model:SetRenderOrigin( Pos - Ang:Forward() * 5 )
model:SetRenderAngles( Ang )
model:DrawModel()
end

