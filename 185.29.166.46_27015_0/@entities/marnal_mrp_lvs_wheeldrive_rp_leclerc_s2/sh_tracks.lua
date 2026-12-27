-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_rp_leclerc_s2/sh_tracks.lua
if SERVER then AddCSLuaFile("marnal_mrp/tank_balance/cl_track_contact.lua") end
if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 25

ENT.TrackGibs = {
["left"] = {
{
mdl = "models/marnal/vehicules/mrp/0485a45b4878357a0967d167.mdl",
pos = Vector(0,53,0),
ang = Angle(0,0,0),
},
},
["right"] = {
{
mdl = "models/marnal/vehicules/mrp/0485a45b4878357a0967d167.mdl",
pos = Vector(0,-53,0),
ang = Angle(0,0,0),
},
}
}

function ENT:OnLeftTrackRepaired()
self:SetBodygroup(2,0)
end

function ENT:OnLeftTrackDestroyed()
self:SetBodygroup(2,1)
end

function ENT:OnRightTrackRepaired()
self:SetBodygroup(3,0)
end

function ENT:OnRightTrackDestroyed()
self:SetBodygroup(3,1)
end

function ENT:TracksCreate( PObj )
self:CreateTrackPhysics( "models/marnal/vehicules/mrp/0b31995b8c845366213054b5.mdl" )

local WheelModel = "models/props_wasteland/wheel01.mdl"

local L1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(107,54,35), mdl = WheelModel } )
local L2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(59,54,35), mdl = WheelModel } )
local L3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(13,54,35), mdl = WheelModel } )
local L4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-73,54,35), mdl = WheelModel } )
local L5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-133,54,35), mdl = WheelModel } )
local LeftWheelChain = self:CreateWheelChain( {L1, L2, L3, L4, L5} )
self:SetTrackDriveWheelLeft( L4 )

local R1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(107,-54,35), mdl = WheelModel } )
local R2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(59,-54,35), mdl = WheelModel } )
local R3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(13,-54,35), mdl = WheelModel } )
local R4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-73,-54,35), mdl = WheelModel } )
local R5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-133,-54,35), mdl = WheelModel } )
local RightWheelChain = self:CreateWheelChain( {R1, R2, R3, R4, R5} )
self:SetTrackDriveWheelRight( R4 )

local LeftTracksArmor = self:AddArmor( Vector(0,53.5,20), Angle(0,0,0), Vector(-142,-13.5,-50), Vector(142,13.5,28), 1000, self.Tracks )
self:SetTrackArmorLeft( LeftTracksArmor, LeftWheelChain )

local RightTracksArmor = self:AddArmor( Vector(0,-53.5,20), Angle(0,0,0), Vector(-142,-13.5,-50), Vector(142,13.5,28), 1000, self.Tracks )
self:SetTrackArmorRight( RightTracksArmor, RightWheelChain )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_FRONT,
SteerAngle = 30,
TorqueFactor = 0,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R1, L1, R2, L2 },
Suspension = {
Height = 15,
MaxTravel = 15,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 1,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R3, L3, L4, R4 },
Suspension = {
Height = 15,
MaxTravel = 15,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_REAR,
SteerAngle = 30,
TorqueFactor = 0,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R5, L5 },
Suspension = {
Height = 15,
MaxTravel = 15,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )
end

else

ENT.TrackSystemEnable = true

ENT.TrackScrollTexture = "marnal/vehicules/leclerc_s2/c034aea5/tracks"
ENT.ScrollTextureData = {
["$bumpmap"] = "marnal/vehicules/leclerc_s2/c034aea5/tracks_nm",
["$phong"] = "1",
["$alphatest"] = "1",
["$nocull"] = "1",
["$phongboost"] = "0.5",
["$phongexponent"] = "10",
["$phongfresnelranges"] = "[1 1 1]",
["$translate"] = "[0.0 0.0 0.0]",
["$colorfix"] = "{255 255 255}",
["Proxies"] = {
["TextureTransform"] = {
["translateVar"] = "$translate",
["centerVar"]    = "$center",
["resultVar"]    = "$basetexturetransform",
},
["Equals"] = {
["srcVar1"] =  "$colorfix",
["resultVar"] = "$color",
}
}
}

ENT.TrackLeftSubMaterialID = 8
ENT.TrackLeftSubMaterialMul = Vector(0.016,0,0)

ENT.TrackRightSubMaterialID = 9
ENT.TrackRightSubMaterialMul = Vector(0.016,0,0)

ENT.TrackPoseParameterLeft = "spin_wheels_left"
ENT.TrackPoseParameterLeftMul = -1.252

ENT.TrackPoseParameterRight = "spin_wheels_right"
ENT.TrackPoseParameterRightMul = -1.252

ENT.TrackSounds = "lvs/vehicles/type10/type10_tracks.wav"
ENT.TrackHull = Vector(2,2,1)
ENT.TrackData = {}
for i = 1, 6 do
for n = 0, 1 do
local LR = n == 0 and "l" or "r"
local LeftRight = n == 0 and "left" or "right"
local data = {
Attachment = {
name = "vehicle_suspension_"..LR.."_"..i,
toGroundDistance = 49.04,
traceLength = 100,
},
PoseParameter = {
name = "!suspension_"..LeftRight.."_"..i,
range = 32,
rangeMultiplier = 1,
lerpSpeed = 25,
}
}
table.insert( ENT.TrackData, data )
end
end
end
