-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/sirens/sirene_samu.lua
EMVU.AddCustomSiren("2ton_smur", {
    Name = "Deux Tons SMUR", -- Name visible in the context menu and in the HUD
    Category = "Raytor - Sirène", -- Category in the context menu
    Set = {
        {
            Name = "Wail", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/sirène_wail.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
        {
            Name = "Sirène", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/sirène_samu.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
        {
            Name = "Sirne + Wail", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/sirène_smur_wail.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
    },
    Volume = 125 -- (Optional) Volume of the siren
})
