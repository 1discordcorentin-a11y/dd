-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/sirens/deux_ton_pn.lua
EMVU.AddCustomSiren("2ton_pn", {
    Name = "Deux Tons PN", -- Name visible in the context menu and in the HUD
    Category = "Raytor - Sirène", -- Category in the context menu
    Set = {
        {
            Name = "PN - Jour", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/pn_jour.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
        {
            Name = "PN - Nuit", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/pn_nuit.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
    },
    Volume = 125 -- (Optional) Volume of the siren
})
