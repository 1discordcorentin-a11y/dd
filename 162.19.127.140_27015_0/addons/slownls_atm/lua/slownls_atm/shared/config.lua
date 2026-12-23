-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/shared/config.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local CONFIG = {}

CONFIG.Language = "fr"

-- Default account balance
CONFIG.DefaultBalance = 1000

-- Admin menu
CONFIG.Command = "/atm"

-- Time to disconnect user (AFK)
CONFIG.TimeAFK = 20 // In seconds

-- ATM Talk (Google API)
CONFIG.Talk = {
    enable = false, -- KAVEN 21/11/2026 : l'adresse du service de voix est vide (sound.PlayURL sur le texte seul a chaque retrait, aucun son)
    type = "female" // female only for the moment
}

-- Check if user has money
CONFIG.CanAfford = function(pPlayer, intAmount)
    return pPlayer:canAfford(intAmount)
end

-- Add money to user
CONFIG.AddMoney = function(pPlayer, intAmount)
    return pPlayer:addMoney(intAmount)
end

CONFIG.Colors = {
    primary = Color(32,32,32),
    secondary = Color(36,36,36),
    
    blue = Color(41,128,185),

    red = Color(190,71,71),
    red2 = Color(190,71,71,150),

    green = Color(29, 131, 72),
    green2 = Color(35, 155, 86),

    text = Color(188,188,188),
    outline = Color(44,44,44),
}

SlownLS.ATM.Config = CONFIG
