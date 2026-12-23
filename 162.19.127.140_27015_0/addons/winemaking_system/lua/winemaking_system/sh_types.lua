-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/sh_types.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

    Winemaking.WineVariety[ ID ] = {            -- Wine ID (must be an unique integer, from 1 to 63)
        name = "Name your wine",                -- Wine name
        sellPrice = 1,                          -- Wine sell price (without donator bonus)
        alcoholVol = 15                         -- Volume of alcohol in a bottle (%/100 added to player drunkness)
    }

]]--

Winemaking.WineVariety[ 1 ] = {
    name = "Red Wine",
    sellPrice = 64,
    alcoholVol = 18
}
Winemaking.WineVariety[ 2 ] = {
    name = "White Wine",
    sellPrice = 32,
    alcoholVol = 18
}
Winemaking.WineVariety[ 3 ] = {
    name = "Rosé Wine",
    sellPrice = 16,
    alcoholVol = 15
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

--[[

    Winemaking.GrapeVariety[ ID ] = {           -- Variety ID (must be an unique integer, from 1 to 63)
        name = "",                              -- Variety name
        wineVariety = 1,                        -- Wine variety created by this grape [optionnal], default: 1
        color = color_white,                    -- Grape color [optionnal], default: Color( 255, 255, 255 )
        growTime = 60,                          -- Fruit grow time in seconds [optionnal], default: 60, can be a table of numbers if you want to generate random values
        lifeTime = 300,                      -- Fruit expiration time in seconds [optionnal], default: 300, can be a table of numbers if you want to generate random values
        restTime = 10,                          -- Tree rest time before producing new fruits [optionnal], default: 30, can be a table of numbers if you want to generate random values
        fruitAmount = 4,                        -- Amount of fruits on a tree of this variety [optionnal], default: { 4, 8 }, can be a table of numbers if you want to generate random values (max 8)
        weight = 300                            -- Grape weight in grams [optionnal], default: 300
    }

]]--

Winemaking.GrapeVariety[ 1 ] = {
    name = "Merlot",
    wineVariety = 1,
    color = Color( 108, 54, 87 ),
    growTime = { 20, 60 },
    lifeTime = { 30, 45 },
    restTime = { 5, 10 },
    fruitAmount = { 1, 8 },
    weight = 350
}
Winemaking.GrapeVariety[ 2 ] = {
    name = "Pinot noir",
    wineVariety = 1,
    color = Color( 100, 70, 175 ),
    growTime = { 20, 60 },
    lifeTime = { 30, 45 },
    restTime = { 10, 30 },
    weight = 300
}
Winemaking.GrapeVariety[ 3 ] = {
    name = "Cabernet",
    wineVariety = 1,
    color = Color( 105, 94, 206 ),
    growTime = { 20, 60 },
    lifeTime = { 30, 45 },
    restTime = { 10, 30 },
    weight = 400
}
Winemaking.GrapeVariety[ 4 ] = {
    name = "Chardonnay",
    wineVariety = 2,
    color = Color( 209, 235, 125 ),
    growTime = { 20, 60 },
    lifeTime = { 30, 45 },
    restTime = { 10, 30 },
    weight = 450
}
Winemaking.GrapeVariety[ 5 ] = {
    name = "Sauvignon",
    wineVariety = 2,
    color = Color( 185, 219, 75 ),
    growTime = { 20, 60 },
    lifeTime = { 30, 45 },
    restTime = { 10, 30 },
    weight = 460
}
Winemaking.GrapeVariety[ 6 ] = {
    name = "Sauvagnin",
    wineVariety = 3,
    color = Color( 203, 221, 124 ),
    growTime = { 20, 30 },
    lifeTime = { 30, 120 },
    restTime = { 10, 20 },
    weight = 500
}

--[[

    Winemaking.Item
    ( Only use this if "Winemaking.Cfg.EnableNPCShop = true" in config.lua )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    You can edit everything (name, price, ...) but DON'T CHANGE ITEMS IDs !! (Winemaking.Item[ ID ])

    1 : Bucket
    2 : Bottle
    3 : Container
    4 : Press
    5 : Tank
    6 : Barrel
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

]]--

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

Winemaking.Item[ 1 ] = { name = "Bucket", price = 80, limit = 1 }       -- wms_bucket
Winemaking.Item[ 2 ] = { name = "Bottle", price = 2, limit = 12 }       -- wms_bottle
Winemaking.Item[ 3 ] = { name = "Container", price = 12, limit = 6 }    -- wms_container
Winemaking.Item[ 4 ] = { name = "Press", price = 170, limit = 2 }       -- wms_press
Winemaking.Item[ 5 ] = { name = "Tank", price = 290, limit = 2 }        -- wms_tank
Winemaking.Item[ 6 ] = { name = "Barrel", price = 45, limit = 6 }       -- wms_barrel

