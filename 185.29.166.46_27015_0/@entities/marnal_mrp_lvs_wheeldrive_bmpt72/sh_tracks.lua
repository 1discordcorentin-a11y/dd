-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_bmpt72/sh_tracks.lua
if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 25

ENT.TrackGibs = {
["left"] = {
{
mdl = "models/marnal/vehicules/mrp/cbcb717bdadea6b2b75d160c.mdl",
pos = Vector(0,56,0),
ang = Angle(0,0,0),
},
},
["right"] = {
{
mdl = "models/marnal/vehicules/mrp/cbcb717bdadea6b2b75d160c.mdl",
pos = Vector(0,-56,0),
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
self:SetBodygroup(1,0)
end

function ENT:OnRightTrackDestroyed()
self:SetBodygroup(1,1)
end

function ENT:TracksCreate( PObj )
self:CreateTrackPhysics( "models/marnal/vehicules/mrp/5c9b050ad3acb5d7706e4b1d.mdl" )

local WheelModel = "models/props_wasteland/wheel01.mdl"

local L1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(102,56,34), mdl = WheelModel } )
local L2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(55,56,34), mdl = WheelModel } )
local L3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(8,56,34), mdl = WheelModel } )
local L4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-39,56,34), mdl = WheelModel } )
local L5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-85,56,34), mdl = WheelModel } )
local LeftWheelChain = self:CreateWheelChain( {L1, L2, L3, L4, L5, L6} )
self:SetTrackDriveWheelLeft( L4 )

local R1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(102,-56,34), mdl = WheelModel } )
local R2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(55,-56,34), mdl = WheelModel } )
local R3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(8,-56,34), mdl = WheelModel } )
local R4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-39,-56,34), mdl = WheelModel } )
local R5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-85,-56,34), mdl = WheelModel } )
local RightWheelChain = self:CreateWheelChain( {R1, R2, R3, R4, R5, R6} )
self:SetTrackDriveWheelRight( R4 )

local LeftTracksArmor = self:AddArmor( Vector(15,56,19), Angle(0,0,0), Vector(-131,-12,-26), Vector(131,12,26), 1000, self.Tracks )
self:SetTrackArmorLeft( LeftTracksArmor, LeftWheelChain )

local RightTracksArmor = self:AddArmor( Vector(15,-56,19), Angle(0,0,0), Vector(-131,-12,-26), Vector(131,12,26), 1000, self.Tracks )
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
Height = 10,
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
Height = 10,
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

ENT.TrackScrollTexture = "marnal/vehicules/bmpt90/829889dc/tracks"
ENT.ScrollTextureData = {
["$bumpmap"] = "marnal/vehicules/bmpt90/829889dc/tracks_nm",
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

ENT.TrackLeftSubMaterialID = 4
ENT.TrackLeftSubMaterialMul = Vector(0,0.0194,0)

ENT.TrackRightSubMaterialID = 3
ENT.TrackRightSubMaterialMul = Vector(0,0.0194,0)

ENT.TrackPoseParameterLeft = "spin_wheels_left"
ENT.TrackPoseParameterLeftMul = -1.252

ENT.TrackPoseParameterRight = "spin_wheels_right"
ENT.TrackPoseParameterRightMul = -1.252

ENT.TrackSounds = "lvs/vehicles/bmpt/tracks.wav"
ENT.TrackHull = Vector(20,20,20)
ENT.TrackData = {}
for i = 1, 6 do
for n = 0, 1 do
local LR = n == 0 and "l" or "r"
local LeftRight = n == 0 and "left" or "right"
local data = {
Attachment = {
name = "vehicle_suspension_"..LR.."_"..i,
toGroundDistance = 50,
traceLength = 100,
},
PoseParameter = {
name = "suspension_"..LeftRight.."_"..i,
rangeMultiplier = 1,
lerpSpeed = 25,
}
}
table.insert( ENT.TrackData, data )
end
end
end
