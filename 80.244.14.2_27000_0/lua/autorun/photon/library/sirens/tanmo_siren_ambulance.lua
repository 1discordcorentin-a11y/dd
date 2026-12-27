-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/tanmo_siren_ambulance.lua
EMVU.AddCustomSiren("tanmo_siren_ambulance", {
    Name = "Ambulance", 
    Category = "Tanmo",
    Set = {
        {
            Name = "WAIL", 
            Sound = "emv/sirens/tanmo/ambulance.wav",
            Icon = "wail" 
        },
        {
            Name = "YELP",
            Sound = "emv/sirens/tanmo/yelp.wav",
            Icon = "yelp"
        },
        {
            Name = "HILO",
             Sound = "emv/sirens/tanmo/hilo.wav",
            Icon = "hilo"
        },
        {
            Name = "SWEP",
            Sound = "emv/sirens/tanmo/swep.wav",
            Icon = "phaser"
        },
        {
            Name = "EVACUATE",
            Sound = "emv/sirens/tanmo/evacuate.wav",
            Icon = "phaser"
        },
        {
            Name = "AREA",
            Sound = "emv/sirens/tanmo/clear.wav",
            Icon = "phaser"
        },
    },
    Horn = "emv/sirens/tanmo/horn.wav", 
    Manual = "emv/sirens/tanmo/ambulance.wav",
    Volume = 80 
})
