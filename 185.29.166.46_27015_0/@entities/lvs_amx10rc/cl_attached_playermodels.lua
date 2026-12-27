-- oink.industries
-- lua source: @entities/lvs_amx10rc/cl_attached_playermodels.lua

include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")


local SEAT_POS_1, SEAT_ANG_1 = Vector(13,-20,48), Angle(0,0,0)
local SEAT_POS_2, SEAT_ANG_2 = Vector(10,20,50), Angle(0,0,0)
local SEAT_POS_3, SEAT_ANG_3 = Vector(-10,-20,53), Angle(0,-60,0)

function ENT:DrawGunner()
local pod = self:GetGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "gunner" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL) then self:RemovePlayerModel( "gunner" ) return end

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

function ENT:DrawComm()
local pod = self:GetCommanderSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "commander" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL) then self:RemovePlayerModel( "commander" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "commander" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_2, SEAT_ANG_2, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "commander" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end

function ENT:DrawLoader()
local pod = self:GetLoaderSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "loader" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL) then self:RemovePlayerModel( "loader" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "loader" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_3, SEAT_ANG_3, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "loader" )

model:SetSequence( "ACT_HL2MP_IDLE" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:DrawModel()
end


