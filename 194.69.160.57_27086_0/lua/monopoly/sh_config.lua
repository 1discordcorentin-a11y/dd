-- oink.industries
-- lua source: lua/monopoly/sh_config.lua
Monopoly = Monopoly or {}
Monopoly.Config = {}

-- [[ General Settings ]]
Monopoly.Config.Volume = 0.2        -- Sound effect volume (0.0 = Silent, 1.0 = Max)
Monopoly.Config.StartingMoney = 1500
Monopoly.Config.PassGoReward = 200
Monopoly.Config.MinPlayers = 2
Monopoly.Config.MaxPlayers = 8
Monopoly.Config.BankHouses = 32
Monopoly.Config.BankHotels = 12
Monopoly.Config.DebugMode = false

-- [[ Player Spawn Config ]]
Monopoly.Config.ForceDefaultWeapon = true
Monopoly.Config.DefaultWeaponClass = "none"

-- [[ Auction Settings ]]
Monopoly.Config.AuctionBaseTime = 15
Monopoly.Config.AuctionBidExtension = 10

-- [[ Token Positioning & Offset Config ]]
Monopoly.Config.TokenPositioning = {
    EdgeDistance = 15,   -- Distance tokens sit from inner edge
    ForwardOffset = 0,
    RightOffset = 0
}

-- [[ Building (House & Hotel) Positioning, Scaling & Rotation Config ]]
Monopoly.Config.BuildingPositioning = {
    HouseSpacing = 12,      -- Spacing between multiple houses on the same space
    House = {
        HeightOffset = 21.5,  -- Vertical height above the board surface
        DepthOffset = 22,    -- Distance pushed toward board center (+ = inward, - = outward)
        ShiftOffset = -5,    -- Distance shifted left/right along the property tile
        RotationOffset = 70, -- Additional yaw rotation offset in degrees
        Scale = 0.0015       -- Render scale factor for houses
    },
    Hotel = {
        HeightOffset = 21.5,  -- Vertical height above the board surface
        DepthOffset = 22,    -- Distance pushed toward board center (+ = inward, - = outward)
        ShiftOffset = -8,    -- Distance shifted left/right along the property tile
        RotationOffset = 0, -- Additional yaw rotation offset in degrees
        Scale = 0.004       -- Render scale factor for hotels
    }
}

-- [[ Ownership Indicator Relative Positioning Config ]]
Monopoly.Config.IndicatorPositioning = {
    DepthOffset = 19,        -- Relative distance pushed towards board center (+ = inward, - = outward)
    ShiftOffset = 0,        -- Relative distance shifted left/right along the property tile
    BasePush = 24,          -- Default outward push away from tile center
    Width = 22,             -- Indicator box width for side properties
    Height = 10             -- Indicator box height for side properties
}

function Monopoly.GetTokenOffset(spotIndex, posConfig)
    posConfig = posConfig or Monopoly.Config.TokenPositioning or {}
    local edgeDist = posConfig.EdgeDistance or 15
    local fwd = posConfig.ForwardOffset or 0
    local rt = posConfig.RightOffset or 0

    local offsets = {
        Vector(fwd, rt, 2),
        Vector(fwd + edgeDist, rt, 2),
        Vector(fwd - edgeDist, rt, 2),
        Vector(fwd, rt + edgeDist, 2),
        Vector(fwd, rt - edgeDist, 2),
        Vector(fwd + edgeDist, rt + edgeDist, 2)
    }
    return offsets[spotIndex] or Vector(0, 0, 2)
end

-- [[ HL2 SFX Configuration ]]
Monopoly.Config.SFX = {
    Click = "buttons/button14.wav",
    Coin = "items/battery_pickup.wav",
    DiceRoll = "physics/wood/wood_box_impact_hard2.wav",
    Jail = "ambient/machines/combine_door_lock_1.wav",
    Card = "items/medshot4.wav",
    Notify = "buttons/combine_button1.wav",
    Pass = "buttons/combine_button7.wav",
    Error = "buttons/button10.wav",
    Buy = "items/ammo_pickup.wav"
}

-- [[ Tab Icons Config ]]
Monopoly.Config.TabIcons = {
    Dashboard = "icon16/application_home.png",
    Assets = "icon16/house.png",
    Inventory = "icon16/briefcase.png",
    Manual = "icon16/book_open.png"
}

-- [[ Visual Models Config ]]
Monopoly.Config.Models = {
    House = "models/house_pack_3/cafe_2.mdl",
    Hotel = "models/joe/props_promontory/house.mdl"
}

Monopoly.Tokens = {
    { name = "Horse Statue", model = "models/props_c17/statue_horse.mdl", scale = 0.012 },
    { name = "Wooden Barrel", model = "models/props_c17/oildrum001.mdl", scale = 0.02 },
    { name = "Water Jug",    model = "models/props_junk/GlassBottle01a.mdl", scale = 0.2 },
    { name = "Tea Pot",      model = "models/props_interiors/pot01a.mdl", scale = 0.1 },
    { name = "Coffee Mug",   model = "models/props_junk/garbage_coffeemug001a.mdl", scale = 0.2 },
    { name = "Soda Can",     model = "models/props_junk/PopCan01a.mdl", scale = 0.15 },
    { name = "Hula Doll",    model = "models/props_lab/huladoll.mdl", scale = 0.3 },
    { name = "Skull",        model = "models/Gibs/HGIBS.mdl", scale = 0.18 }
}

-- [[ Property Group Colors ]]
Monopoly.Config.GroupColors = {
    ["brown"]     = Color(139, 69, 19),
    ["lightblue"] = Color(173, 216, 230),
    ["pink"]      = Color(255, 105, 180),
    ["orange"]    = Color(255, 140, 0),
    ["red"]       = Color(220, 20, 60),
    ["yellow"]    = Color(255, 215, 0),
    ["green"]     = Color(34, 139, 34),
    ["darkblue"]  = Color(0, 0, 139)
}

-- [[ Custom Board Configuration ]]
Monopoly.Board = {
    [1]  = { name = "GO", type = "go" },
    [2]  = { name = "Flatgrass", type = "property", group = "brown", price = 60, rent = 2, houseCost = 50 },
    [3]  = { name = "Community Chest", type = "chest" },
    [4]  = { name = "Construct", type = "property", group = "brown", price = 90, rent = 4, houseCost = 50 },
    [5]  = { name = "Income Tax", type = "tax", amount = 150 },
    [6]  = { name = "C17 Railroad", type = "railroad", price = 200 },
    [7]  = { name = "Station 6", type = "property", group = "lightblue", price = 120, rent = 6, houseCost = 50 },
    [8]  = { name = "Chance", type = "chance" },
    [9]  = { name = "Route Canal", type = "property", group = "lightblue", price = 130, rent = 8, houseCost = 50 },
    [10] = { name = "Black Mesa East", type = "property", group = "lightblue", price = 150, rent = 10, houseCost = 50 },
    [11] = { name = "Jail / Just Visiting", type = "jail" },
    [12] = { name = "Ravenholm", type = "property", group = "pink", price = 140, rent = 10, houseCost = 100 },
    [13] = { name = "Car Company", type = "utility", price = 150 },
    [14] = { name = "The Graveyard", type = "property", group = "pink", price = 160, rent = 12, houseCost = 100 },
    [15] = { name = "Old Mines", type = "property", group = "pink", price = 140, rent = 10, houseCost = 100 },
    [16] = { name = "Route Canal Railroad", type = "railroad", price = 200 },
    [17] = { name = "Coast 17", type = "property", group = "orange", price = 180, rent = 14, houseCost = 100 },
    [18] = { name = "Community Chest", type = "chest" },
    [19] = { name = "Lighthouse", type = "property", group = "orange", price = 200, rent = 16, houseCost = 100 },
    [20] = { name = "New Odessa", type = "property", group = "orange", price = 200, rent = 16, houseCost = 100 },
    [21] = { name = "Free Parking", type = "parking" },
    [22] = { name = "Sandtraps", type = "property", group = "red", price = 240, rent = 18, houseCost = 150 },
    [23] = { name = "Chance", type = "chance" },
    [24] = { name = "Antlion Hive", type = "property", group = "red", price = 200, rent = 18, houseCost = 150 },
    [25] = { name = "The Bridge", type = "property", group = "red", price = 260, rent = 20, houseCost = 150 },
    [26] = { name = "Rebel Train", type = "railroad", price = 60 },
    [27] = { name = "Depot", type = "property", group = "yellow", price = 260, rent = 22, houseCost = 150 },
    [28] = { name = "Cell Block A3", type = "property", group = "yellow", price = 260, rent = 22, houseCost = 150 },
    [29] = { name = "Railroad", type = "utility", price = 130 },
    [30] = { name = "Nova Prospekt", type = "property", group = "yellow", price = 320, rent = 24, houseCost = 150 },
    [31] = { name = "Go To Jail", type = "goto_jail" },
    [32] = { name = "C17 Plaza", type = "property", group = "green", price = 300, rent = 26, houseCost = 200 },
    [33] = { name = "Nexus", type = "property", group = "green", price = 300, rent = 26, houseCost = 200 },
    [34] = { name = "Community Chest", type = "chest" },
    [35] = { name = "Citadel Core", type = "property", group = "green", price = 250, rent = 28, houseCost = 200 },
    [36] = { name = "Razor Train", type = "railroad", price = 200 },
    [37] = { name = "Chance", type = "chance" },
    [38] = { name = "Zirsk", type = "property", group = "darkblue", price = 200, rent = 35, houseCost = 200 },
    [39] = { name = "Luxury Tax", type = "tax", amount = 220 },
    [40] = { name = "Downtown", type = "property", group = "darkblue", price = 350, rent = 50, houseCost = 200 }
}

Monopoly.Cards = {
    c_advance_go = { title = "Report to Terminal", description = "Report to the terminal and collect $200 rations.", action = "move", target = 1 },
    c_bank_error = { title = "Abandoned Cache", description = "You found an abandoned rebel cache. Collect $200.", action = "money", reward = 200 },
    c_sale_stock = { title = "Black Market Trade", description = "Sold stolen Combine tech on the black market. Collect $50.", action = "money", reward = 50 },
    c_holiday = { title = "Vortigaunt Blessing", description = "The Vortigaunts heal your ailments. Receive $100.", action = "money", reward = 100 },
    c_tax_refund = { title = "Resistance Bounty", description = "Rebel bounty payout. Collect $20.", action = "money", reward = 20 },
    c_inherit = { title = "Fallen Comrade", description = "Inherited supplies from a fallen freedom fighter. Collect $100.", action = "money", reward = 100 },
    c_beauty = { title = "Lambda Cache", description = "Discovered a hidden Lambda cache. Collect $10.", action = "money", reward = 10 },
    c_jailfree = { title = "Rebel Escape Pass", description = "This card may be kept until needed or sold to avoid Jail.", inventory = true, action = "none" },
    c_doc_fees = { title = "Emergency Medkit", description = "Pay $50 for emergency medical supplies.", action = "money", reward = -50 },
    c_school_tax = { title = "Civil Protection Tax", description = "Pay transit tax of $150.", action = "money", reward = -150 },
    c_hosp_fees = { title = "Headcrab Extermination", description = "Pay $100 to clear headcrabs from your sector.", action = "money", reward = -100 },
    c_street_rep = { title = "Combine Lockdown", description = "City 17 civil restructuring assessment. $40 per house, $115 per hotel.", action = "repairs", house = 40, hotel = 115 },
    c_goto_jail = { title = "Picked Up by Protection", description = "Pick up that can. Go directly to Jail. Do not pass GO.", action = "jail" },
    c_illinois = { title = "Advance to The Bridge", description = "Advance to The Bridge. If you pass GO, collect $200.", action = "move", target = 25 },
    c_boardwalk = { title = "Head for Downtown", description = "Advance straight to Downtown City 17.", action = "move", target = 40 },
    c_back_3 = { title = "Headcrab Ambush", description = "Flee from a headcrab jump. Go back 3 spaces.", action = "move_relative", amount = -3 }
}

Monopoly.ChanceDeck = { "c_advance_go", "c_illinois", "c_boardwalk", "c_back_3", "c_goto_jail", "c_street_rep", "c_bank_error", "c_jailfree", "c_sale_stock" }
Monopoly.ChestDeck = { "c_advance_go", "c_bank_error", "c_holiday", "c_tax_refund", "c_inherit", "c_beauty", "c_doc_fees", "c_hosp_fees", "c_school_tax", "c_goto_jail", "c_jailfree" }
