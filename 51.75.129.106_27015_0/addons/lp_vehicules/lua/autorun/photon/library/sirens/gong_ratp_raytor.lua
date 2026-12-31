-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/sirens/gong_ratp_raytor.lua
EMVU.AddCustomSiren("gong_ratp_raytor", {
    Name = "RATP", -- Name visible in the context menu and in the HUD
    Category = "Raytor - Sirène", -- Category in the context menu
    Set = {
        {
            Name = "GONG", -- Name visible in the HUD
            Sound = "emv/sirens/raytor/gong_ratp_raytor.wav", -- Path to sound file (relative to the sound folder)
            Icon = "wail" -- Icon visible in the HUD
        },
    },
    Volume = 75 -- (Optional) Volume of the siren
})
