-- oink.industries
-- lua source: @entities/lvs_amx10rc/sh_tracks.lua

if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 40

function ENT:TracksCreate( PObj )

local WheelModelB = "models/marnal/vehicules/amx_10rc/main/amx_10rc_wheel.mdl"
local WheelModelB1 = "models/props_vehicles/tire001b_truck.mdl"

local L1 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(50,44,27), mdl = WheelModelB, mdl_ang = Angle(0,90,0) } )
local L2 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-10,44,25), mdl = WheelModelB, mdl_ang = Angle(0,90,0) } )
local L3 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-73,44,25), mdl = WheelModelB, mdl_ang = Angle(0,90,0) } )

local L4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(50,50,27), mdl = WheelModelB1, mdl_ang = Angle(0,90,0) } )
local L5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-73,50,25), mdl = WheelModelB1, mdl_ang = Angle(0,90,0) } )

local LeftWheelChain = self:CreateWheelChain( {L1, L4, L2, L5, L3} )
self:SetTrackDriveWheelLeft( L2 )

local R1 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(50,-44,27), mdl = WheelModelB, mdl_ang = Angle(0,-90,0) } )
local R2 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-10,-44,25), mdl = WheelModelB, mdl_ang = Angle(0,-90,0) } )
local R3 = self:AddWheel( { hide = false, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-73,-44,25), mdl = WheelModelB, mdl_ang = Angle(0,-90,0) } )

local R4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(50,-50,27), mdl = WheelModelB1, mdl_ang = Angle(0,-90,0) } )
local R5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-73,-50,25), mdl = WheelModelB1, mdl_ang = Angle(0,-90,0) } )

local RightWheelChain = self:CreateWheelChain( {R1, R4, R2, R5, R3} )
self:SetTrackDriveWheelRight( R2 )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.7,
BrakeFactor = 0.5,
UseHandbrake = false,
},
Wheels = { R1, L1 },
Suspension = {
Height = 8,
MaxTravel = 10,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 2000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.7,
BrakeFactor = 0.5,
UseHandbrake = false,
},
Wheels = { R2, L2 },
Suspension = {
Height = 8,
MaxTravel = 10,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 2000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.7,
BrakeFactor = 0.5,
UseHandbrake = false,
},
Wheels = { L3, R3 },
Suspension = {
Height = 8,
MaxTravel = 10,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 2000,
SpringRelativeDamping = 2000,
},
} )




self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_FRONT,
SteerAngle = 40,
TorqueFactor = 0.7,
BrakeFactor = 0.5,
UseHandbrake = true,
},
Wheels = { L4, R4 },
Suspension = {
Height = 8,
MaxTravel = 10,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 2000,
SpringRelativeDamping = 2000,
},
} )

self:DefineAxle( {
Axle = {
ForwardAngle = Angle(0,0,0),
SteerType = LVS.WHEEL_STEER_REAR,
SteerAngle = 40,
TorqueFactor = 0,
BrakeFactor = 0.5,
UseHandbrake = false,
},
Wheels = { L5, R5 },
Suspension = {
Height = 8,
MaxTravel = 10,
ControlArmLength = 150,
SpringConstant = 20000,
SpringDamping = 2000,
SpringRelativeDamping = 2000,
},
} )
end

else

ENT.TrackSystemEnable = true
ENT.TrackLeftSubMaterialID = 100
ENT.TrackLeftSubMaterialMul = Vector(0,0.01515,0)

ENT.TrackRightSubMaterialID = 100
ENT.TrackRightSubMaterialMul = Vector(0,0.01515,0)

ENT.TrackPoseParameterLeft = "spin_wheels_left"
ENT.TrackPoseParameterLeftMul =  -1.252

ENT.TrackPoseParameterRight = "spin_wheels_right"
ENT.TrackPoseParameterRightMul =  -1.252

ENT.TrackSounds = " "
end
