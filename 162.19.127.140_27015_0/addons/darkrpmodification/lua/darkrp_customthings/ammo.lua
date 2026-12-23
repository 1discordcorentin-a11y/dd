-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/ammo.lua




























local function munitions(calibre, nom, modele, nombre, prix, ordre)
	DarkRP.createAmmoType(calibre, {
		name = nom,
		model = modele,
		price = prix,
		amountGiven = nombre,
		category = "Munitions",
		sortOrder = ordre,
	})
end


local BOITES = {
	{ "pistol",                "Balles de pistolet",     "models/Items/BoxSRounds.mdl",                24, 2000, 10 },
	{ "357",                   "Balles de .357",         "models/Items/357ammo.mdl",                   14, 2000, 20 },
	{ "buckshot",              "Cartouches",             "models/Items/BoxBuckshot.mdl",               16, 2400, 30 },
	{ "smg1",                  "Balles de mitraillette", "models/Items/BoxMRounds.mdl",                60, 4800, 40 },
	{ "ar2",                   "Balles de fusil",        "models/Items/combine_rifle_cartridge01.mdl", 60, 7200, 50 },
	{ "sniperPenetratedRound", "Balles de sniper",       "models/Items/357ammobox.mdl",                10, 3000, 60 },
}
local GROSSE = 3


for _, b in ipairs(BOITES) do munitions(b[1], b[2], b[3], b[4], b[5], b[6]) end
for _, b in ipairs(BOITES) do munitions(b[1], "Grosse boîte · " .. b[2], b[3], b[4] * GROSSE, b[5] * GROSSE, b[6] + 5) end

