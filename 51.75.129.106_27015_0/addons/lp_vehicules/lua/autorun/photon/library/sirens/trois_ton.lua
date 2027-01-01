-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/sirens/trois_ton.lua
	EMVU.AddCustomSiren("ambulance", {
	Name = "Trois ton", -- The name that shows on the HUD.
	Category = "ParisCity Roleplay - Sirènes", -- The category the siren shows up under.
	Set = {
			{Name = "CODE 1", Sound = "emv/sirens/police_nationale/trois_ton.wav", Icon="wail"},
			{Name = "CODE 2", Sound = "emv/sirens/police_nationale/emv_wail.wav", Icon="yelp"},
			{Name = "CODE 3", Sound = "emv/sirens/police_nationale/emv_yelp.wav", Icon="wail"},
			{Name = "CODE 4", Sound = "emv/sirens/police_nationale/emv_hilo.wav", Icon="wail"},
	},
	Volume = 80
})
