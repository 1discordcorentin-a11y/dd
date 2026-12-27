-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/tanmo_siren_ambupv.lua
EMVU.AddCustomSiren("tanmo_siren_ambupv", {
    Name = "Ambulance Privée", 
    Category = "Tanmo",
    Set = {
        {
            Name = "Trois Tons", 
            Sound = "emv/sirens/tanmo/ambupv.wav",
            Icon = "wail" 
        },
        {
            Name = "SAMU",
            Sound = "emv/sirens/tanmo/samupv.wav",
            Icon = "yelp"
        },
        {
            Name = "SAMU AM",
             Sound = "emv/sirens/tanmo/samupvam.wav",
            Icon = "hilo"
        },
    },
    Horn = "emv/sirens/tanmo/horn.wav", 
    Manual = "emv/sirens/tanmo/ambupv.wav", 
})
