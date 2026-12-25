-- oink.industries
-- lua source: lua/monopoly/sh_monopoly.lua
Monopoly = Monopoly or {}

Monopoly.StartingMoney = 1500
Monopoly.PassGoReward = 200

Monopoly.Tokens = {
    { name = "Horse Statue", model = "models/props_c17/statue_horse.mdl", scale = 0.012 },
    { name = "Wooden Barrel", model = "models/props_c17/oildrum001.mdl", scale = 0.02 },
    { name = "Water Jug",    model = "models/props_junk/GlassBottle01a.mdl", scale = 0.05 },
    { name = "Paint Can",    model = "models/props_junk/paintcan001a.mdl", scale = 0.04 },
    { name = "Coffee Mug",   model = "models/props_junk/garbage_coffeemug001a.mdl", scale = 0.05 },
    { name = "Soda Can",     model = "models/props_junk/PopCan01a.mdl", scale = 0.05 },
    { name = "Skull",        model = "models/Gibs/HGC_gib.mdl", scale = 0.04 }
}

Monopoly.Board = {
    [1]  = { name = "GO", type = "go" },
    [2]  = { name = "San Diego Drive", type = "property", group = "brown", price = 60, rent = 4, houseCost = 50 },
    [3]  = { name = "Community Chest", type = "chest" },
    [4]  = { name = "Kansas Drive", type = "property", group = "brown", price = 60, rent = 8, houseCost = 50 },
    [5]  = { name = "Income Tax", type = "tax", amount = 150 },
    [6]  = { name = "Beverly Railroad", type = "railroad", price = 200, rent = 25 },
    [7]  = { name = "Vermont Drive", type = "property", group = "lightblue", price = 100, rent = 6, houseCost = 50 },
    [8]  = { name = "Chance", type = "chance" },
    [9]  = { name = "Phoenix Drive", type = "property", group = "lightblue", price = 100, rent = 6, houseCost = 50 },
    [10] = { name = "Boston Drive", type = "property", group = "lightblue", price = 120, rent = 8, houseCost = 50 },
    [11] = { name = "In Jail", type = "jail" },
    [12] = { name = "Olivia Gardens", type = "property", group = "pink", price = 140, rent = 10, houseCost = 100 },
    [13] = { name = "Car Company", type = "utility", price = 150 },
    [14] = { name = "California Drive", type = "property", group = "pink", price = 140, rent = 10, houseCost = 100 },
    [15] = { name = "States Drive", type = "property", group = "pink", price = 160, rent = 12, houseCost = 100 },
    [16] = { name = "Manhattan Railroad", type = "railroad", price = 200, rent = 25 },
    [17] = { name = "Bethany Drive", type = "property", group = "orange", price = 180, rent = 14, houseCost = 100 },
    [18] = { name = "Community Chest", type = "chest" },
    [19] = { name = "New York Drive", type = "property", group = "orange", price = 180, rent = 14, houseCost = 100 },
    [20] = { name = "Atlanta Drive", type = "property", group = "orange", price = 200, rent = 16, houseCost = 100 },
    [21] = { name = "Free Parking", type = "parking" },
    [22] = { name = "Almond Drive", type = "property", group = "red", price = 220, rent = 18, houseCost = 150 },
    [23] = { name = "Chance", type = "chance" },
    [24] = { name = "Clement Drive", type = "property", group = "red", price = 220, rent = 18, houseCost = 150 },
    [25] = { name = "Pacific Drive", type = "property", group = "red", price = 240, rent = 20, houseCost = 150 },
    [26] = { name = "Water Works", type = "utility", price = 150 },
    [27] = { name = "Rodeo Drive", type = "property", group = "yellow", price = 260, rent = 22, houseCost = 150 },
    [28] = { name = "Nashville Drive", type = "property", group = "yellow", price = 260, rent = 22, houseCost = 150 },
    [29] = { name = "Railroad", type = "railroad", price = 200, rent = 25 },
    [30] = { name = "Oakville", type = "property", group = "yellow", price = 280, rent = 24, houseCost = 150 },
    [31] = { name = "Go To Jail", type = "goto_jail" },
    [32] = { name = "Atlantic Drive", type = "property", group = "green", price = 300, rent = 26, houseCost = 200 },
    [33] = { name = "Clement Drive", type = "property", group = "green", price = 300, rent = 26, houseCost = 200 },
    [34] = { name = "Community Chest", type = "chest" },
    [35] = { name = "Riverside", type = "property", group = "green", price = 320, rent = 28, houseCost = 200 },
    [36] = { name = "Short Line", type = "railroad", price = 200, rent = 25 },
    [37] = { name = "Chance", type = "chance" },
    [38] = { name = "Folklore Heights", type = "property", group = "darkblue", price = 350, rent = 35, houseCost = 200 },
    [39] = { name = "Luxury Tax", type = "tax", amount = 100 },
    [40] = { name = "Salt Lake", type = "property", group = "darkblue", price = 400, rent = 50, houseCost = 200 }
}

Monopoly.Cards = {
    -- === CHANCE CARDS ===
    ch_boardwalk = { title = "Advance to Boardwalk", description = "Advance to Salt Lake.", inventory = false, action = "move", target = 40 },
    ch_go = { title = "Advance to GO", description = "Advance to GO (Collect $200)", inventory = false, action = "move", target = 1 },
    ch_illinois = { title = "Advance to Illinois Ave", description = "Advance to Pacific Drive. If you pass GO, collect $200.", inventory = false, action = "move", target = 25 },
    ch_stcharles = { title = "Advance to St. Charles Place", description = "Advance to Olivia Gardens. If you pass GO, collect $200.", inventory = false, action = "move", target = 12 },
    ch_railroad1 = { title = "Nearest Railroad", description = "Advance to nearest Railroad. Pay owner twice the rent, or buy if unowned.", inventory = false, action = "nearest_rr" },
    ch_railroad2 = { title = "Nearest Railroad", description = "Advance to nearest Railroad. Pay owner twice the rent, or buy if unowned.", inventory = false, action = "nearest_rr" },
    ch_utility = { title = "Nearest Utility", description = "Advance token to nearest Utility. Pay owner 10x amount thrown, or buy if unowned.", inventory = false, action = "nearest_util" },
    ch_dividend = { title = "Bank Dividend", description = "Bank pays you dividend of $50.", inventory = false, action = "money", reward = 50 },
    ch_jailfree = { title = "Get Out of Jail Free", description = "Keep this card until needed to escape jail.", inventory = true },
    ch_back3 = { title = "Go Back 3 Spaces", description = "Move your token back 3 spaces.", inventory = false, action = "move_relative", amount = -3 },
    ch_jail = { title = "Go directly to Jail", description = "Do not pass GO, do not collect $200.", inventory = false, action = "jail" },
    ch_repairs = { title = "General Repairs", description = "Make general repairs on all property: $25 per house, $100 per hotel.", inventory = false, action = "repairs", house = 25, hotel = 100 },
    ch_speeding = { title = "Speeding Fine", description = "Pay $15.", inventory = false, action = "money", reward = -15 },
    ch_reading = { title = "Trip to Reading Railroad", description = "Advance to Beverly Railroad. If you pass GO, collect $200.", inventory = false, action = "move", target = 6 },
    ch_chairman = { title = "Elected Chairman", description = "You have been elected Chairman of the Board. Pay each player $50.", inventory = false, action = "pay_players", amount = 50 },
    ch_loan = { title = "Building Loan", description = "Your building loan matures. Collect $150.", inventory = false, action = "money", reward = 150 },

    -- === COMMUNITY CHEST CARDS ===
    cc_go = { title = "Advance to GO", description = "Advance to GO (Collect $200).", inventory = false, action = "move", target = 1 },
    cc_error = { title = "Bank Error", description = "Bank error in your favor. Collect $200.", inventory = false, action = "money", reward = 200 },
    cc_doctor = { title = "Doctor's Fees", description = "Pay $50.", inventory = false, action = "money", reward = -50 },
    cc_stock = { title = "Sale of Stock", description = "From sale of stock you get $50.", inventory = false, action = "money", reward = 50 },
    cc_jailfree = { title = "Get Out of Jail Free", description = "Keep this card until needed to escape jail.", inventory = true },
    cc_jail = { title = "Go directly to Jail", description = "Do not pass GO, do not collect $200.", inventory = false, action = "jail" },
    cc_holiday = { title = "Holiday Fund", description = "Holiday fund matures. Receive $100.", inventory = false, action = "money", reward = 100 },
    cc_taxrefund = { title = "Tax Refund", description = "Income tax refund. Collect $20.", inventory = false, action = "money", reward = 20 },
    cc_birthday = { title = "Happy Birthday!", description = "It is your birthday. Collect $10 from every player.", inventory = false, action = "collect_players", amount = 10 },
    cc_insurance = { title = "Life Insurance", description = "Life insurance matures. Collect $100.", inventory = false, action = "money", reward = 100 },
    cc_hospital = { title = "Hospital Fees", description = "Pay hospital fees of $100.", inventory = false, action = "money", reward = -100 },
    cc_school = { title = "School Fees", description = "Pay school fees of $50.", inventory = false, action = "money", reward = -50 },
    cc_consult = { title = "Consultancy Fee", description = "Receive $25 consultancy fee.", inventory = false, action = "money", reward = 25 },
    cc_street = { title = "Street Repairs", description = "You are assessed for street repairs. $40 per house. $115 per hotel.", inventory = false, action = "repairs", house = 40, hotel = 115 },
    cc_beauty = { title = "Beauty Contest", description = "You have won second prize in a beauty contest. Collect $10.", inventory = false, action = "money", reward = 10 },
    cc_inherit = { title = "Inheritance", description = "You inherit $100.", inventory = false, action = "money", reward = 100 }
}

Monopoly.ChanceDeck = { "ch_boardwalk", "ch_go", "ch_illinois", "ch_stcharles", "ch_railroad1", "ch_railroad2", "ch_utility", "ch_dividend", "ch_jailfree", "ch_back3", "ch_jail", "ch_repairs", "ch_speeding", "ch_reading", "ch_chairman", "ch_loan" }
Monopoly.ChestDeck = { "cc_go", "cc_error", "cc_doctor", "cc_stock", "cc_jailfree", "cc_jail", "cc_holiday", "cc_taxrefund", "cc_birthday", "cc_insurance", "cc_hospital", "cc_school", "cc_consult", "cc_street", "cc_beauty", "cc_inherit" }
