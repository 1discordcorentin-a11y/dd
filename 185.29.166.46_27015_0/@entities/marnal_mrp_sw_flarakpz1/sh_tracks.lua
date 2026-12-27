-- oink.industries
-- lua source: @entities/marnal_mrp_sw_flarakpz1/sh_tracks.lua
if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 60

function ENT:OnLeftTrackRepaired()
self:SetBodygroup(4,0)
end

function ENT:OnLeftTrackDestroyed()
self:SetBodygroup(4,1)
end

function ENT:OnRightTrackRepaired()
self:SetBodygroup(3,0)
end

function ENT:OnRightTrackDestroyed()
self:SetBodygroup(3,1)
end

function ENT:TracksCreate( PObj )
self:CreateTrackPhysics( "models/marnal/vehicules/mrp/ef42dfee5431d06a86877d28.mdl" )
local WheelModel = "models/props_vehicles/tire001c_car.mdl"

local L1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(80.6,55,15.85), mdl = WheelModel } )
local L2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(49.3,55,15.85), mdl = WheelModel } )
local L3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(18,55,15.85), mdl = WheelModel } )
local L4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-13.25,55,15.85), mdl = WheelModel } )
local L5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-44.5,55,15.85), mdl = WheelModel } )
local L6 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-75.8,55,15.85), mdl = WheelModel } )
local LeftWheelChain = self:CreateWheelChain( {L1, L2, L3, L4, L5, L6 } )
self:SetTrackDriveWheelLeft( L1 )

local R1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(85.85,-55,15.85), mdl = WheelModel } )
local R2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(54.65,-55,15.85), mdl = WheelModel } )
local R3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(23.4,-55,15.85), mdl = WheelModel } )
local R4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-8,-55,15.85), mdl = WheelModel } )
local R5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-39.3,-55,15.85), mdl = WheelModel } )
local R6 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-70.5,-55,15.85), mdl = WheelModel} )
local RightWheelChain = self:CreateWheelChain( {R1, R2, R3, R4, R5, R6 } )
self:SetTrackDriveWheelRight( R1 )

local LeftTracksArmor = self:AddArmor( Vector(5,52.5,24), Angle(0,0,0), Vector(-128,-11,-26), Vector(128,11,26), 500, 4500 )
self:SetTrackArmorLeft( LeftTracksArmor, LeftWheelChain )

local RightTracksArmor = self:AddArmor( Vector(5,-52.5,24), Angle(0,0,0), Vector(-128,-11,-26), Vector(128,11,26), 500, 4500 )
self:SetTrackArmorRight( RightTracksArmor, RightWheelChain )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_FRONT,
SteerAngle = 25,
TorqueFactor = 0.5,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R1, L1 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 20000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
SteerAngle = 25,
TorqueFactor = 0.25,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R2, L2 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 21500,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.15,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R3, L3 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 23000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.15,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R4, L4 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 24500,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
SteerAngle = 25,
TorqueFactor = 0.25,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R5, L5 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 26000,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_REAR,
SteerAngle = 25,
TorqueFactor = 0.5,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { R6, L6 },
Suspension = {
Height = 7,
MaxTravel = 15,
ControlArmLength = 100,
SpringConstant = 27500,
SpringDamping = 1000,
SpringRelativeDamping = 2000,
},
} )
end

else
ENT.TrackSystemEnable = true

ENT.TrackScrollTexture = "marnal/vehicules/flarakpz1/b52459f4/m_track"
ENT.ScrollTextureData = {
["$phong"] = "1",
["$phongboost"] = "0.02",
["$phongexponent"] = "3",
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

ENT.TrackLeftSubMaterialID = 11
ENT.TrackLeftSubMaterialMul = Vector(0,-0.011,0)

ENT.TrackRightSubMaterialID = 10
ENT.TrackRightSubMaterialMul = Vector(0,-0.011,0)

ENT.TrackPoseParameterLeft = "spin_l"
ENT.TrackPoseParameterLeftMul =  1.4

ENT.TrackPoseParameterRight = "spin_r"
ENT.TrackPoseParameterRightMul =  1.4

ENT.TrackSounds = "lvs/vehicles/sherman/tracks_loop.wav"
ENT.TrackHull = Vector(5,5,5)
ENT.TrackData = {}
for i = 1, 6 do
for n = 0, 1 do
local LR = n == 0 and "l" or "r"
local data = {
Attachment = {
name = "sus_att_"..LR..""..i,
toGroundDistance = 36,
traceLength = 100,
},
PoseParameter = {
name = "sus_"..LR..""..i,
rangeMultiplier = -0.8,
lerpSpeed = 25,
}
}
table.insert( ENT.TrackData, data )
end
end
end

