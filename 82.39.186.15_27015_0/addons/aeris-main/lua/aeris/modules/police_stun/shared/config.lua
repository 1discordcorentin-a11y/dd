-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/shared/config.lua
Aeris.PoliceStun.Config = {
	Item = "voltorbe_police",
	Weapon = "aeris_police_voltorbe",
	Projectile = "ent_aeris_police_voltorbe",
	Model = "models/aeris/police/voltorbe_service.mdl",
	Icon = "aeris/police/voltorbe_service.png",

	MaxCharges = 2,
	RechargeTime = 25,

	Throw = {
		Animation = "ald_customman_etc_emotion_baseball_type01_end retarget",
		AnimationRate = 1.6,
		Delay = 0.5,
		Cooldown = 2,
		Range = 650,
		Speed = 780,
		MinDuration = 0.3,
		HeightScale = 0.1,
		MinHeight = 8,
		MaxHeight = 70,
		HullSize = 5,
	},

	ImpactRadius = 80,
	ImpactLifetime = 1.9,

	Duration = 7,
	SpeedMultiplier = 0.3,
	FirstLock = 1.6,
	LockInterval = 1.8,
	LockLength = 0.6,
	ImmunityTime = 20,

	Sounds = {
		Throw = "aeris/ui/pokeball/throw.wav",
		Cry = "aeris/cries/voltorbe.ogg",
		Impact = "aeris/attacks/electrik/electric_impact.wav",
		Loop = "aeris/attacks/electrik/electric_loop.wav",
		Recall = "aeris/ui/pokeball/out.mp3",
	},
}

