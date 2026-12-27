-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_themes.lua
--[[
    lovelyHud – Built-in themes
    Players can copy any of these in the editor and change every color and the style.
    Style: the shape of boxes and bars (cl_styles.lua). Radius: roundness, or the corner cut.
]]

-- Color slots in the order the editor shows them
LovelyHud.ColorSlots = {
    { key = "Background",  label = "Background" },
    { key = "Text",        label = "Text" },
    { key = "TextDim",     label = "Secondary text" },
    { key = "Track",       label = "Empty bar" },
    { key = "Health",      label = "Health" },
    { key = "HealthGhost", label = "Health lost" },
    { key = "Armor",       label = "Armor" },
    { key = "ArmorGhost",  label = "Armor lost" },
    { key = "Hunger",      label = "Hunger" },
    { key = "Money",       label = "Money" },
    { key = "License",     label = "Gun license" },
    { key = "Accent",      label = "Accent" },
    { key = "LowAmmo",     label = "Low ammo" },
}

LovelyHud.ThemeOrder = { "Lovely", "Midnight", "Mint", "Sunset", "Mono", "Daylight", "Cyberpunk", "Netrunner", "Tactical", "Hero" }

LovelyHud.Themes = {
    Lovely = { Style = "soft", Radius = 14, Colors = {
        Background = Color(24, 19, 30, 225), Text = Color(255, 255, 255), TextDim = Color(196, 184, 208),
        Track = Color(255, 255, 255, 18), Health = Color(255, 94, 140), HealthGhost = Color(255, 196, 214),
        Armor = Color(140, 164, 255), ArmorGhost = Color(206, 216, 255), Hunger = Color(255, 186, 120),
        Money = Color(124, 230, 170), License = Color(255, 210, 120), Accent = Color(255, 94, 140),
        LowAmmo = Color(255, 94, 140),
    } },

    Midnight = { Style = "soft", Radius = 10, Colors = {
        Background = Color(12, 16, 30, 230), Text = Color(235, 240, 255), TextDim = Color(150, 165, 200),
        Track = Color(255, 255, 255, 16), Health = Color(255, 86, 110), HealthGhost = Color(255, 190, 200),
        Armor = Color(80, 170, 255), ArmorGhost = Color(190, 225, 255), Hunger = Color(255, 196, 110),
        Money = Color(110, 220, 255), License = Color(255, 205, 110), Accent = Color(80, 170, 255),
        LowAmmo = Color(255, 86, 110),
    } },

    Mint = { Style = "soft", Radius = 14, Colors = {
        Background = Color(14, 30, 28, 225), Text = Color(240, 255, 250), TextDim = Color(160, 200, 190),
        Track = Color(255, 255, 255, 18), Health = Color(255, 112, 122), HealthGhost = Color(255, 200, 200),
        Armor = Color(90, 225, 185), ArmorGhost = Color(200, 245, 230), Hunger = Color(255, 210, 120),
        Money = Color(170, 240, 130), License = Color(255, 220, 120), Accent = Color(90, 225, 185),
        LowAmmo = Color(255, 112, 122),
    } },

    Sunset = { Style = "soft", Radius = 14, Colors = {
        Background = Color(34, 20, 24, 225), Text = Color(255, 245, 235), TextDim = Color(215, 180, 170),
        Track = Color(255, 255, 255, 18), Health = Color(255, 96, 80), HealthGhost = Color(255, 200, 180),
        Armor = Color(255, 180, 70), ArmorGhost = Color(255, 225, 170), Hunger = Color(150, 220, 120),
        Money = Color(255, 214, 102), License = Color(255, 150, 110), Accent = Color(255, 140, 80),
        LowAmmo = Color(255, 96, 80),
    } },

    Mono = { Style = "soft", Radius = 4, Colors = {
        Background = Color(10, 10, 10, 210), Text = Color(255, 255, 255), TextDim = Color(170, 170, 170),
        Track = Color(255, 255, 255, 22), Health = Color(245, 245, 245), HealthGhost = Color(150, 150, 150),
        Armor = Color(160, 160, 160), ArmorGhost = Color(90, 90, 90), Hunger = Color(205, 205, 205),
        Money = Color(255, 255, 255), License = Color(200, 200, 200), Accent = Color(255, 255, 255),
        LowAmmo = Color(255, 80, 80),
    } },

    Daylight = { Style = "soft", Radius = 14, Colors = {
        Background = Color(250, 246, 252, 235), Text = Color(40, 30, 52), TextDim = Color(115, 100, 128),
        Track = Color(40, 20, 60, 22), Health = Color(240, 70, 120), HealthGhost = Color(255, 180, 205),
        Armor = Color(95, 120, 240), ArmorGhost = Color(190, 200, 255), Hunger = Color(230, 140, 40),
        Money = Color(30, 170, 105), License = Color(225, 150, 30), Accent = Color(240, 70, 120),
        LowAmmo = Color(240, 70, 120),
    } },

    -- Neon red with cyan and yellow, like Night City
    Cyberpunk = { Style = "cyberpunk", Radius = 10, Colors = {
        Background = Color(16, 6, 10, 195), Text = Color(255, 232, 226), TextDim = Color(255, 104, 96),
        Track = Color(255, 72, 72, 38), Health = Color(255, 72, 72), HealthGhost = Color(128, 28, 34),
        Armor = Color(94, 246, 255), ArmorGhost = Color(28, 92, 104), Hunger = Color(255, 160, 60),
        Money = Color(252, 238, 10), License = Color(252, 238, 10), Accent = Color(255, 72, 72),
        LowAmmo = Color(252, 238, 10),
    } },

    -- The green of a netrunner's scan
    Netrunner = { Style = "cyberpunk", Radius = 10, Colors = {
        Background = Color(4, 16, 10, 195), Text = Color(214, 255, 226), TextDim = Color(88, 230, 140),
        Track = Color(80, 255, 140, 34), Health = Color(90, 255, 150), HealthGhost = Color(30, 96, 60),
        Armor = Color(120, 255, 230), ArmorGhost = Color(36, 96, 86), Hunger = Color(220, 255, 120),
        Money = Color(200, 255, 120), License = Color(200, 255, 120), Accent = Color(90, 255, 150),
        LowAmmo = Color(255, 90, 90),
    } },

    -- Olive dark with orange, like a military shooter
    Tactical = { Style = "tactical", Radius = 0, Colors = {
        Background = Color(14, 16, 14, 205), Text = Color(236, 240, 228), TextDim = Color(160, 168, 148),
        Track = Color(255, 255, 255, 26), Health = Color(232, 236, 222), HealthGhost = Color(120, 124, 112),
        Armor = Color(126, 178, 255), ArmorGhost = Color(60, 84, 120), Hunger = Color(240, 190, 70),
        Money = Color(150, 210, 110), License = Color(240, 190, 70), Accent = Color(255, 150, 40),
        LowAmmo = Color(255, 72, 60),
    } },

    -- White and orange on navy, like a hero shooter
    Hero = { Style = "hero", Radius = 6, Colors = {
        Background = Color(20, 24, 40, 215), Text = Color(255, 255, 255), TextDim = Color(196, 206, 230),
        Track = Color(255, 255, 255, 34), Health = Color(250, 250, 250), HealthGhost = Color(255, 110, 90),
        Armor = Color(255, 190, 60), ArmorGhost = Color(150, 110, 40), Hunger = Color(120, 220, 255),
        Money = Color(255, 200, 70), License = Color(255, 200, 70), Accent = Color(255, 156, 30),
        LowAmmo = Color(255, 80, 70),
    } },
}

