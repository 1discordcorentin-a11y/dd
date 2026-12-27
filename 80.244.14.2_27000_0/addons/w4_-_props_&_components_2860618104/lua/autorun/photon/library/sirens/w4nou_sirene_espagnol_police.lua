-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/sirens/w4nou_sirene_espagnol_police.lua
EMVU.AddCustomSiren("w4nou_espagnol_policia", {
    Name = "Policia Nacional", -- Name visible in the context menu and in the HUD
    Category = "W4nou | Sirène", -- Category in the context menu
    Set = {
        {
            Name = "WAIL", -- Name visible in the HUD
            Sound = "emv/sirens/w4nou/espanol_wail.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
        {
            Name = "YELP", -- Name visible in the HUD
            Sound = "emv/sirens/w4nou/espanol_yelp.wav", -- Path to sound file (relative to the sound folder)
            Icon = "yelp" -- Icon visible in the HUD
        },
    },
    Volume = 75 -- (Optional) Volume of the siren
})
