-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/tanmo_siren_gendarmerie.lua
EMVU.AddCustomSiren("tanmo_siren_gendarmerie", {
    Name = "Gendarmerie", 
    Category = "Tanmo",
    Set = {
        {
            Name = "GN JOUR", 
            Sound = "emv/sirens/tanmo/gendarmerie.wav",
            Icon = "wail" 
        },
        {
            Name = "GN NUIT", 
            Sound = "emv/sirens/tanmo/gendarmerienuit.wav",
            Icon = "wail" 
        },
    },
    Horn = "emv/sirens/tanmo/horn.wav", 
    Manual = "emv/sirens/tanmo/gendarmerie.wav",
    Volume = 80 
})
