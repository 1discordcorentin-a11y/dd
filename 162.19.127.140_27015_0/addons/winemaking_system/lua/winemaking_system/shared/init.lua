-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/shared/init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

if not Winemaking then
    Winemaking = {}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

local tEntries = {
    "Cfg",
    "Item",
    "Bottle",
    "GrapeVariety",
    "WineVariety",
    "Inventories",
    "InvSetup",
    "Leaderboard"
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

for _, sEntry in ipairs( tEntries ) do
    if not Winemaking[ sEntry ] then
        Winemaking[ sEntry ] = {}
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

tEntries = nil

