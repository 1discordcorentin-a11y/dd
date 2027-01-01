-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/w4nou_sirene_vsav_vtu_vlcg.lua
EMVU.AddCustomSiren("w4nou_vsav", {
    Name = "VSAV/VTU/VLCG", -- Name visible in the context menu and in the HUD
    Category = "W4nou | Sirène", -- Category in the context menu
    Set = {
        {
            Name = "WAIL", -- Name visible in the HUD
            Sound = "emv/sirens/w4nou/vsav_vtu.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
    },
    Volume = 75 -- (Optional) Volume of the siren
})
