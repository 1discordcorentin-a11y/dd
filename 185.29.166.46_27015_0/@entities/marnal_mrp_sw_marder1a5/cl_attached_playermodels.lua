-- oink.industries
-- lua source: @entities/marnal_mrp_sw_marder1a5/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

local SEAT_POS_1 = Vector(25.5,-55,30)
local SEAT_ANG_1 = Angle(0,-90,0)
local SEAT_POS_2 = Vector(12,2,-28)
local SEAT_POS_3 = Vector(-12,2,-18)
local SEAT_POS_4 = Vector(-15,2,-18)
local SEAT_POS_5 = Vector(13,30,32)
local SEAT_ANG_2 = Angle(0,0,0)
local SEAT_POS_6 = Vector(13,42,32)
local SEAT_POS_7 = Vector(13,54,32)
local SEAT_POS_8 = Vector(3,72,32)
local SEAT_ANG_3 = Angle(0,180,0)
local SEAT_POS_9 = Vector(-13,56,32)
local SEAT_POS_10 = Vector(-13,43,32)

function ENT:DrawDriver()
local pod = self:GetDriverSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "driver" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "driver" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "driver" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_1, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "driver" )

model:SetSequence( "drive_jeep" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawGunner()
local pod = self:GetGunnerSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "gunner" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "gunner" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "gunner" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_2, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "gunner" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawCommander()
local pod = self:GetCommanderSeat()

if not IsValid( pod ) then self:RemovePlayerModel( "commander" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "commander" ) return end

local ID = self:LookupAttachment( "turret" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "commander" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_3, SEAT_ANG_1, Att.Pos, Att.Ang )
local Pos2,Ang2 = LocalToWorld( SEAT_POS_4, SEAT_ANG_1, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "commander" )

if self:GetHatchCommander() then
model:SetSequence( "idle_rpg" )
model:SetRenderOrigin( Pos2 )
model:SetRenderAngles( Ang2 )
else
model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
end
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass1()
local pod = self:GetPassSeat1()

if not IsValid( pod ) then self:RemovePlayerModel( "pass1" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass1" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass1" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_5, SEAT_ANG_2, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass1" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass2()
local pod = self:GetPassSeat2()

if not IsValid( pod ) then self:RemovePlayerModel( "pass2" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass2" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass2" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_6, SEAT_ANG_2, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass2" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass3()
local pod = self:GetPassSeat3()

if not IsValid( pod ) then self:RemovePlayerModel( "pass3" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass3" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass3" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_7, SEAT_ANG_2, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass3" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass4()
local pod = self:GetPassSeat4()

if not IsValid( pod ) then self:RemovePlayerModel( "pass4" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass4" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass4" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_8, SEAT_ANG_3, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass4" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass5()
local pod = self:GetPassSeat5()

if not IsValid( pod ) then self:RemovePlayerModel( "pass5" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass5" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass5" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_9, SEAT_ANG_3, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass5" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end
function ENT:DrawPass6()
local pod = self:GetPassSeat6()

if not IsValid( pod ) then self:RemovePlayerModel( "pass6" ) return end

local plyL = LocalPlayer()
local ply = pod:GetDriver()

if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "pass6" ) return end

local ID = self:LookupAttachment( "root" )
local Att = self:GetAttachment( ID )

if not Att then self:RemovePlayerModel( "pass6" ) return end

local Pos,Ang = LocalToWorld( SEAT_POS_10, SEAT_ANG_3, Att.Pos, Att.Ang )

local model = self:CreatePlayerModel( ply, "pass6" )

model:SetSequence( "sit" )
model:SetRenderOrigin( Pos )
model:SetRenderAngles( Ang )
model:SetModelScale(0.75)
model:DrawModel()
end

function ENT:PreDraw()
self:DrawDriver()
self:DrawGunner()
self:DrawCommander()

self:DrawPass1()
self:DrawPass2()
self:DrawPass3()
self:DrawPass4()
self:DrawPass5()
self:DrawPass6()
return true
end
function ENT:PreDrawTranslucent()
self:DrawDriver()
self:DrawGunner()
self:DrawCommander()

self:DrawPass1()
self:DrawPass2()
self:DrawPass3()
self:DrawPass4()
self:DrawPass5()
self:DrawPass6()
return true
end

