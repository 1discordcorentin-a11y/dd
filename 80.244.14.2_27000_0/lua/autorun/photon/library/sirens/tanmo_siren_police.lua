-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/tanmo_siren_police.lua
EMVU.AddCustomSiren("tanmo_siren_police", {
    Name = "Police", 
    Category = "Tanmo",
    Set = {
        {
            Name = "WAIL", 
            Sound = "emv/sirens/tanmo/wail.wav",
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
            Name = "STOP",
            Sound = "emv/sirens/tanmo/stop.wav",
            Icon = "phaser"
        },
        {
            Name = "AREA",
            Sound = "emv/sirens/tanmo/clear.wav",
            Icon = "phaser"
        },
    },
    Horn = "emv/sirens/tanmo/horn.wav", 
    Manual = "emv/sirens/tanmo/wail.wav",
    Volume = 80 
})
