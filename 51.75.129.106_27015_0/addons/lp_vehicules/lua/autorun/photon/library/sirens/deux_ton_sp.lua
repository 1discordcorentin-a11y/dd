-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/sirens/deux_ton_sp.lua
EMVU.AddCustomSiren("2ton_sp", {
    Name = "Deux Tons SP", -- Name visible in the context menu and in the HUD
    Category = "Raytor - Sirène", -- Category in the context menu
    Set = {
        {
            Name = "Deux Tons", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/sp.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
        {
            Name = "Deux Tons + Klaxon", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/sp_klaxon.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
    },
    Volume = 125 -- (Optional) Volume of the siren
})
