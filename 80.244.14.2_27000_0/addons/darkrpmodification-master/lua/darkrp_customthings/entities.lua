-- oink.industries
-- lua source: addons/darkrpmodification-master/lua/darkrp_customthings/entities.lua
--[[---------------------------------------------------------------------------
DarkRP custom entities
---------------------------------------------------------------------------

This file contains your custom entities.
This file should also contain entities from DarkRP that you edited.

Note: If you want to edit a default DarkRP entity, first disable it in darkrp_config/disabled_defaults.lua
    Once you've done that, copy and paste the entity to this file and edit it.

The default entities can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomEntityFields

Add entities under the following line:
---------------------------------------------------------------------------]]
local equipements = {
    {"Munitions Winchester", "m9k_ammo_winchester", 150},
    {"Munitions PM", "m9k_ammo_smg", 150},
    {"Munitions pompe", "m9k_ammo_buckshot", 150},
    {"Munitions assault", "m9k_ammo_ar2", 150},
    {"Munitions sniper", "m9k_ammo_sniper_rounds", 150},
    {"Munitions pistolet", "m9k_ammo_pistol", 150},
    {"Munitions 357", "m9k_ammo_357", 150},
    {"Gilet leger", "light kevlar armor", 1500},
    {"Gilet moyen", "medium kevlar armor", 2000},
    {"Gilet lourd", "heavy kevlar armor", 4000}
}

for i, v in ipairs(equipements) do
    DarkRP.createEntity(v[1], {
        ent = v[2],
        model = "models/Items/BoxSRounds.mdl",
        price = v[3],
        max = 10,
        cmd = "parisrpequipement" .. i,
        allowed = {TEAM_VENDEURARMES, TEAM_ARMURIERPOLICE}
    })
end

local nourriture = {
    {"Burger", "mcdburger", 25},
    {"Double Burger", "mcdburger2", 30},
    {"Boite Double Burger", "mcdburgerbox2", 30},
    {"Boite Burger", "mcdburgerbox", 25},
    {"Poulet", "mcdchick", 20},
    {"Frites", "mcdfries", 10},
    {"Menu McDonald's 2", "mcdmeal2", 50},
    {"Menu McDonald's", "mcdmeal", 45},
    {"Soda", "mcdsoda", 10}
}

for i, v in ipairs(nourriture) do
    DarkRP.createEntity(v[1], {
        ent = v[2],
        model = "models/props_junk/garbage_takeoutcarton001a.mdl",
        price = v[3],
        max = 10,
        cmd = "floridarpmcdo" .. i,
        allowed = {TEAM_EMPLOYE_POLYVALENT}
    })
end
