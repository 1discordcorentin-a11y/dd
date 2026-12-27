-- oink.industries
-- lua source: addons/photon_1_(old_version)_lighting_engine_339648087/lua/autorun/photon/library/sirens/ancf_d&r_rds17.lua
if not EMVU then return end

EMVU.AddCustomSiren("ancf_d&r_rds_17", {
	Name = "RDS 17",
	Category = "D&R",
	Set = {
		{
			Name = "INTER-CLEAR",
			Sound = "emv/sirens/d&r/rds-17/inter-clear.wav",
			Icon = "phaser"
		},
		{
			Name = "WAIL",
			Sound = "emv/sirens/d&r/rds-17/wail.wav",
			Icon = "wail"
		},
		{
			Name = "YELP",
			Sound = "emv/sirens/d&r/rds-17/yelp.wav",
			Icon = "yelp"
		},
		{
			Name = "STINGER",
			Sound = "emv/sirens/d&r/rds-17/stinger.wav",
			Icon = "phaser"
		}
	},
	Horn = "emv/sirens/d&r/rds-17/airhorn.wav"
})
