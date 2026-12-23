-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zerosyeastbeast/sh/zyb_config.lua
zyb = zyb or {}
zyb.f = zyb.f or {}
zyb.config = zyb.config or {}

/////////////////////////////////////////////////////////////////////////////

// Bought by 76561198175653470
// Version 1.0.6

/////////////////////////// Zeros YeastBeast  /////////////////////////////

/////////////////////////////////////////////////////////////////////////////

// Developed by ZeroChain:
// http://steamcommunity.com/id/zerochain/
// https://www.gmodstore.com/users/view/76561198013322242

// If you wish to contact me:
// clemensproduction@gmail.com

/////////////////////////////////////////////////////////////////////////////

// This enables the Debug Mode
zyb.config.Debug = false

// This switches between fastdl and workshop download for the users
zyb.config.EnableResourceAddfile = false

// The Currency we want to display
zyb.config.Currency = "€"

// The unit to measure liquid
zyb.config.LiquidUnit = "l"

// The unit to measure heat
zyb.config.HeatUnit = "c"

// The language we want
zyb.config.SelectedLanguage = "fr" // en de fr hu pt pl es ru cn

// These Ranks are allowed to use the !savezyb chat command for saving buyer npcs
zyb.config.AdminRanks = {"superadmin","fondateur"}



// The Damage the entitys have do take before they get destroyed.
// Setting it to -1 disables it
zyb.config.Damageable = {
    ["zyb_fermbarrel"] = 100,
    ["zyb_distillery"] = 300,
    ["zyb_fuel"] = 25,
    ["zyb_jarpack"] = 50,
    ["zyb_paperbag"] = 25,
    ["zyb_sugar"] = 25,
    ["zyb_water"] = 25,
    ["zyb_yeast"] = 25,
    ["zyb_yeastgrinder"] = 100,
}




//Should the player drop all of the moonshine jars he has in his inventory on death
zyb.config.DropMoonshineOnDeath = true


zyb.config.YeastBlock = {
    Amount = 200, // The amount of  Yeast
}

zyb.config.Water = {
    Amount = 250, // The amount of Water
}

zyb.config.Sugar = {
    Amount = 100, // The amount of Sugar
}

zyb.config.Wood = {
    Amount = 100, // The amount of Wood
}

zyb.config.PaperBag = {
    Capacity = 200, // How much yeast can fit in to the bag
}

zyb.config.Grinder = {
    Interval = 1, // The interval at which we grind yeast in seconds
    GrindAmount = 15, // The amount of yeast that gets grinded
}

zyb.config.GrinderMotor = {
    Interval = 0.5, // If the grinder has a motor installed then this grind interval gets used
}

zyb.config.FermBarrel = {
    YeastAmount = 400, // How much yeast is needed
    WaterAmount = 500, // How much water is needed
    SugarAmount = 200, // How much sugar is needed
    ShakeCount = 5, // How often do we need to shake the barrel to mix it
    FermentingTime = 120, // How long does it take for the mixture to ferment?
    YeastStew = 1500, // How much femented YeastStew does it produce in the end

    DirtAmount = 100, // How much dirt need to be cleaned after the barrel got used, set it to -1 to disable the cleaning process
    CleanPerClick = 25, // How much dirt get removed per click
}

zyb.config.Distillery = {
    YeastStewAmount = 3000, // How much yeastew can fit in the distillery
    FuelAmount = 200, // How much wood can we put in the distillery
    FuelUsage = 5, // How much fuel get used every 3 seconds
    ProcessAmount = 15, // How much yeaststew can be processed per second
    BurnAmount = 3, // The yeaststew amount that gets destroyed when the distillery overheats
    DistillAmount = 0.7, // How much yeaststew will be distilled to steam, 0.7 = 70%
    PerfectHeatBoni = 1.5 // 1.25 = +25% How much extra yeastStew Steam are we producing if the Distillery has the perfect heat
}

zyb.config.Cooler = {
    CoolingSpeed = 2, // The interval at which it cools the liquid. This value gonna change depending on the water temperatur
    YeastSteamAmount = 500, // How much yeaststeam can be stored in the cooler tills its full
    WaterAmount = 500, // How much water can fit in the cooler
    ProcessAmount = 10,// How much yeaststewsteam can be processed per second
    CoolAmount = 0.5, // How much moonshine will be produced from the yeaststewsteam // 0.5 = 50%
    WeakMoonshineStorage = 100, // The amount of moonshine that can get stored in the cooler before it gets full
    HeatPenalty = 0.2 // If the water gets warmer then 40 degree then only this much moonshine will be produced 0.2 = 20%
}

zyb.config.Condenser = {
    ProcessSpeed = 2, // The Amount of time in seconds it takes to process weakmoonshine to moonshine
    WeakMoonshineStorage = 300, // The amount of uncondensed moonshine that can get stored in the condenser before it gets full
    MoonshineStorage = 300, // The amount of moonshine that can get stored in the condenser before it gets full
    ProcessAmount = 10,// How much WeakMoonShine can be processed per second
    CondenseAmount = 0.3 // How much Moonshine are we getting from 1l of weakmoonshine, 0.2 = 20%
}

// Should allow we that player can add more then one upgrade module of the same type to the condenser
zyb.config.UpgradeStacking = true

// If true then the upgrades get dirty over time and need to be cleaned to stay at maximal efficiency
zyb.config.UpgradeCleaning = true


zyb.config.Upgrades = {
    [1] = {
        u_name = "Basic Speed",
        u_desc = "Increases the speed a bit.",
        u_type = 1, // The type of the Upgrade, 1 = Speed, 2 = Production
        u_amount = 0.1, // 0.25 = +25%
        u_color = Color(242,108,79), // The color of the module
        u_ranks = {}, // What Ranks are allowed to buy this Upgrade, leave empty to allow it for everyone
        u_price = 1000, // The price of the upgrade
    },
    [2] = {
        u_name = "VIP Speed",
        u_desc = "Increases the speed a lot.",
        u_type = 1,
        u_amount = 0.5,
        u_color = Color(188,54,63),
        u_ranks = {"superadmin","fondateur","vip"},
        u_price = 5000,
    },
    [3] = {
        u_name = "Basic Production",
        u_desc = "Increases the produced moonshine a bit.",
        u_type = 2,
        u_amount = 0.1,
        u_color = Color(124,197,118),
        u_ranks = {},
        u_price = 1000,
    },
    [4] = {
        u_name = "VIP Production",
        u_desc = "Increases the produced moonshine a lot.",
        u_type = 2,
        u_amount = 0.5,
        u_color = Color(107,188,54),
        u_ranks = {"superadmin","fondateur","vip"},
        u_price = 5000,
    },
}

zyb.config.Jar = {
    MoonshineAmount = 50, // How much moonshine can fit in to the jar
    Health = 2, // How much should the players health change when he drinks the moonshine (This can also be a negative value)
    EffectDuration = 5, // How long should the drunk effect last, This value gets added to the allready existing effecttime.
}

zyb.config.ConstructionKit = {
    Data = {
        [1] = {
            class = "zyb_distillery_condenser",
            model = "models/zerochain/props_yeastbeast/yb_distillery_condenser.mdl",
        },
        [2] = {
            class = "zyb_distillery_cooler",
            model = "models/zerochain/props_yeastbeast/yb_distillery_cooler.mdl",
        }
    },
    AcceptKey = MOUSE_LEFT, // The Button which complets the action
    CancelKey = MOUSE_RIGHT, // The Button which cancels the action
    BuildDistance = 500,
}

zyb.config.NPC = {
    Model = "models/Eli.mdl" , // The model of the npc
    Capabilities = true, // Setting this to false will improve network performance but disables the npc reactions for the player
    MaxBuyRate = 2000, // The maximal money the player recieves per Moonshine Jar
    MinBuyRate = 1000, // The minimal money the player can receive per Moonshine Jar
    RefreshRate = 600, // The interval at which the sell price changes in seconds
}

// These jobs are allowed to sell moonshine to the npc, Leave empty to allow everyone to sell moonshine
// KAVEN (23/09/2026) : « Fabriquant » (faute) ne correspondait a aucun metier,
// personne ne pouvait vendre sa gnole au PNJ. C'est le nom exact du metier.
zyb.config.MoonShine_Customer = {"Fabricant d'alcool"}

// Do we have VrondakisLevelSystem installed?
zyb.config.VrondakisLevelSystem = false
zyb.config.Vrondakis = {}
zyb.config.Vrondakis["Producing"] = {XP = 25} // XP per produced Moonshine Jar
zyb.config.Vrondakis["Selling"] = {XP = 25}	// XP per Sold Moonshine Jar

