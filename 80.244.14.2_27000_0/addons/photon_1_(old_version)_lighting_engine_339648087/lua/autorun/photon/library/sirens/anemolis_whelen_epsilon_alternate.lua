-- oink.industries
-- lua source: addons/photon_1_(old_version)_lighting_engine_339648087/lua/autorun/photon/library/sirens/anemolis_whelen_epsilon_alternate.lua
---Made by: anemolis72
if not EMVU then return end

EMVU.AddCustomSiren("whelen_epsilon_alternate", {
	Name = "Epsilon Alternate",
	Category = "Whelen",
	Set = {
		{ Name = "WAIL", Sound = "emv/sirens/whelen epsilon alternate/emv_wail.wav", Icon = "wail" },
		{ Name = "YELP", Sound = "emv/sirens/whelen epsilon alternate/emv_yelp.wav", Icon = "yelp" },
		{ Name = "PHASER", Sound = "emv/sirens/whelen epsilon alternate/emv_phaser.wav", Icon = "phaser" }
	},
	Horn = "emv/sirens/whelen epsilon alternate/emv_horn.wav",
	Volume = 100
})
