-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/shared/config.lua
Aeris.Rollers = Aeris.Rollers or {}
Aeris.Rollers.Config = Aeris.Rollers.Config or {}

local tConfig = Aeris.Rollers.Config

tConfig.ItemClass = "rollers"

tConfig.ToggleKey = KEY_X

tConfig.SpeedMultiplier = 1.6
tConfig.SprintMaxMultiplier = 2.4
tConfig.SprintRampTime = 3.5
tConfig.SprintDecayTime = 1.6
tConfig.CrouchMinMultiplier = 0.5
tConfig.CrouchDecayTime = 2.5
tConfig.RecoverTime = 1

tConfig.Accel = 420
tConfig.AirAccelScale = 0.25
tConfig.CrouchAccelScale = 0.35
tConfig.Friction = 0.8
tConfig.CrouchFriction = 0.3
tConfig.StopSpeed = 40
tConfig.SprintMinSpeed = 20

tConfig.JumpMultiplier = 1
tConfig.CrouchJumpMultiplier = 1.6
tConfig.JumpDetectSpeed = 100

tConfig.ToggleCooldown = 1

tConfig.CheckInterval = 1

tConfig.Models = {
	left = "models/aeris/rollers/roller_l.mdl",
	right = "models/aeris/rollers/roller_r.mdl"
}

tConfig.FootBones = {
	left = {
		"ValveBiped.Bip01_L_Foot",
		"Bip01_L_Foot",
		"Bip01 L Foot",
		"L_Foot",
		"foot_l",
		"LeftFoot"
	},
	right = {
		"ValveBiped.Bip01_R_Foot",
		"Bip01_R_Foot",
		"Bip01 R Foot",
		"R_Foot",
		"foot_r",
		"RightFoot"
	}
}

tConfig.BoneOffset = Vector(1, 0, -3.5)
tConfig.AngleOffset = Angle(0, 0, 0)

tConfig.FallbackSideOffset = 4

tConfig.AnimGlide = "roller_glide"
tConfig.AnimIdle = "roller_idle"
tConfig.AnimSprint = "roller_sprint"
tConfig.AnimCrouch = "roller_crouch"
tConfig.AnimJump = "roller_jump"
tConfig.AnimBrake = "roller_brake"
tConfig.AnimSprintSpeedRatio = 1.1
tConfig.AnimSprintRefSpeed = 400
tConfig.AnimSprintMinRate = 0.8
tConfig.AnimSprintMaxRate = 1.6
tConfig.AnimGlideMinSpeed = 20
tConfig.AnimGlideRefSpeed = 260
tConfig.AnimGlideMinRate = 0.6
tConfig.AnimGlideMaxRate = 1.5

tConfig.BrakeMinSpeed = 150
tConfig.BrakeExitSpeed = 15
tConfig.BrakeFriction = 1.6
tConfig.BrakeDecel = 160

tConfig.SlopeForce = 500
tConfig.SlopeMinSin = 0.1
tConfig.SlopeMaxMultiplier = 3.2
tConfig.SlopeExcessDecel = 250
tConfig.SlopeTraceDepth = 24

tConfig.LeanScale = 0.04
tConfig.LeanMax = 18
tConfig.LeanMinSpeed = 120
tConfig.LeanSmooth = 8
tConfig.LeanAxis = 2
tConfig.LeanSign = 1
tConfig.LeanBones = {
	{name = "ValveBiped.Bip01_Pelvis", share = 0.3},
	{name = "ValveBiped.Bip01_Spine", share = 0.4},
	{name = "ValveBiped.Bip01_Spine1", share = 0.3}
}

tConfig.BrakeDecal = "SmallScorch"
tConfig.BrakeMarkSize = 0.2
tConfig.BrakeMarkInterval = 0.05
tConfig.BrakeMarkMinDist = 14
tConfig.BrakeSparks = false

tConfig.SoundsEnabled = true
tConfig.SoundLoop = "aeris/rollers/roller_loop.mp3"
tConfig.SoundJump = "aeris/rollers/roller_jump.mp3"
tConfig.SoundBrake = "aeris/rollers/roller_brake.mp3"
tConfig.SoundLoopMinSpeed = 40
tConfig.SoundLoopMaxSpeed = 500
tConfig.SoundLoopLayers = 1
tConfig.SoundLoopVolumeMin = 0.7
tConfig.SoundLoopVolumeMax = 1
tConfig.SoundLoopPitchMin = 70
tConfig.SoundLoopPitchMax = 130
tConfig.SoundLoopFade = 0.25
tConfig.SoundLoopSmooth = 0.15
tConfig.SoundJumpVolume = 0.8
tConfig.SoundJumpMinVelZ = 100
tConfig.SoundJumpCooldown = 0.3
tConfig.SoundBrakeVolume = 0.9
tConfig.SoundBrakeFade = 0.15
tConfig.SoundLevel = 70
tConfig.SoundMaxDistance = 1500

