-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/shared/config.lua
Aeris = Aeris or {}
Aeris.Stats = Aeris.Stats or {}

local CFG = {}

CFG.StatOrder = { "pv", "attack", "defense", "speed", "crit" }

CFG.Stats = {
    ["pv"] = {
        order = 1,
        name = "PV",
        iv_max = 31,
        ev_max = 252,
        color = Color(99, 193, 56),
    },
    ["attack"] = {
        order = 2,
        name = "ATTACK",
        iv_max = 31,
        ev_max = 252,
        color = Color(249, 194, 112),
    },
    ["defense"] = {
        order = 3,
        name = "DEFENSE",
        iv_max = 31,
        ev_max = 252,
        color = Color(103, 187, 227),
    },
    ["speed"] = {
        order = 4,
        name = "VITESSE",
        iv_max = 31,
        ev_max = 252,
        color = Color(241, 192, 52),
    },
    ["crit"] = {
        order = 5,
        name = "% CRIT",
        iv_max = 31,
        ev_max = 252,
        color = Color(196, 151, 232),
    },
}

CFG.EVTotalMax = 630


CFG.NatureBonus = 0.10
CFG.NatureMalus = 0.10

CFG.DefaultNature = "hardi"



CFG.Starting = {
    iv_tokens = 0,      
    nature_tokens = 1,  
    ev_points = 0,      
}

CFG.Costs = {
    reroll_iv = 1,
    reroll_nature = 1,
    upgrade_ev = 1,
}


CFG.Evolution = {
    ev_points_bonus = 0,
    nature_tokens_bonus = 0,
}


CFG.Combat = {
    
    
    IVMultMax = {
        pv = 1.3,
        attack = 1.25,
        defense = 1.25,
        speed = 1.25,
        crit = 1.25,
    },
    EVMultMax = {
        pv = 2.0,
        attack = 1.5,
        defense = 1.5,
        speed = 1.5,
        crit = 1.5,
    },
    BaseMaxHealth = 100, 
    BaseWalkSpeed = 200,
    BaseRunSpeed = 400,
    CritChanceBase = 0.05,
    CritChanceCap = 0.5,
    CritDamageMult = 1.3,
}



CFG.Natures = {
    
    ["hardi"]   = { name = "Hardi",   up = "pv",      down = "pv" },      
    ["solo"]    = { name = "Solo",    up = "pv",      down = "attack" },
    ["rigide"]  = { name = "Rigide",  up = "pv",      down = "defense" },
    ["mauvais"] = { name = "Mauvais", up = "pv",      down = "speed" },
    ["brave"]   = { name = "Brave",   up = "pv",      down = "crit" },

    
    ["assure"]  = { name = "Assuré",  up = "attack",  down = "pv" },
    ["docile"]  = { name = "Docile",  up = "attack",  down = "attack" },  
    ["malin"]   = { name = "Malin",   up = "attack",  down = "defense" },
    ["lache"]   = { name = "Lâche",   up = "attack",  down = "speed" },
    ["relax"]   = { name = "Relax",   up = "attack",  down = "crit" },

    
    ["modeste"] = { name = "Modeste", up = "defense", down = "pv" },
    ["doux"]    = { name = "Doux",    up = "defense", down = "attack" },
    ["pudique"] = { name = "Pudique", up = "defense", down = "defense" }, 
    ["foufou"]  = { name = "Foufou",  up = "defense", down = "speed" },
    ["discret"] = { name = "Discret", up = "defense", down = "crit" },

    
    ["calme"]   = { name = "Calme",   up = "speed",   down = "pv" },
    ["gentil"]  = { name = "Gentil",  up = "speed",   down = "attack" },
    ["prudent"] = { name = "Prudent", up = "speed",   down = "defense" },
    ["bizarre"] = { name = "Bizarre", up = "speed",   down = "speed" },   
    ["malpoli"] = { name = "Malpoli", up = "speed",   down = "crit" },

    
    ["timide"]  = { name = "Timide",  up = "crit",    down = "pv" },
    ["presse"]  = { name = "Pressé",  up = "crit",    down = "attack" },
    ["jovial"]  = { name = "Jovial",  up = "crit",    down = "defense" },
    ["naif"]    = { name = "Naïf",    up = "crit",    down = "speed" },
    ["serieux"] = { name = "Sérieux", up = "crit",    down = "crit" },    
}

Aeris.Stats.Config = CFG

