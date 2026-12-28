-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/leveling/shared/config.lua
Aeris = Aeris or {}
Aeris.Leveling = Aeris.Leveling or {}

local CFG = {}

CFG.MaxLevel = 100

CFG.Curves = {
    global = {BaseXP = 22, XPExponent = 1.5},
    pokemon = {BaseXP = 32, XPExponent = 1.2},
}

CFG.AutoXP = {
    enabled = true,
    interval = 600,
    amount = 200,
    vipMultiplier = 1.25,
    vipPlusMultiplier = 1.75,
}

CFG.Regulator = {
    period = 12 * 60 * 60,
    maxXP = 50000,
    multiplier = 0.5,
    fullXP = {admin = true},
    uncounted = {admin = true},
}

CFG.LevelUpNotifyType = NOTIFY_HINT

Aeris.Leveling.Config = CFG

