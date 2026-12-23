-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua














































DarkRP.createEntity("Tente de labo", {
	ent = "zmlab2_tent",
	model = "models/zerochain/props_methlab/zmlab2_tentkit.mdl",
	price = 8000,
	max = 1,
	cmd = "buytent",
	allowTools = true,
	allowed = { TEAM_METH },
	category = "Labo de méth",
})

DarkRP.createEntity("Caisse d'équipement", {
	ent = "zmlab2_equipment",
	model = "models/zerochain/props_methlab/zmlab2_chest.mdl",
	price = 8000,
	max = 1,
	cmd = "buyequipment",
	allowed = { TEAM_METH },
	category = "Labo de méth",
})




DarkRP.createEntity("Masque à gaz", {
	ent = "kvn_masque_gaz",
	model = "models/zerochain/props_methlab/zmlab2_gasmask.mdl",
	price = 3000,
	max = 2,
	cmd = "buymasquegaz",
	allowed = { TEAM_METH },
	category = "Labo de méth",
})





DarkRP.createEntity("Caisse de stockage", {
	ent = "zrms_storagecrate",
	model = "models/zerochain/props_mining/zrms_storagecrate.mdl",
	price = 200,
	max = 4,
	cmd = "buyzrms_storagecrate",
	allowed = { TEAM_MINEUR },
	category = "Mine",
})

DarkRP.createEntity("Caisse à gravier", {
	ent = "zrms_gravelcrate",
	model = "models/zerochain/props_mining/zrms_gravelcrate.mdl",
	price = 800,
	max = 4,
	cmd = "buyzrms_gravelcrate",
	allowed = { TEAM_MINEUR },
	category = "Mine",
})

DarkRP.createEntity("Panier de raffinerie", {
	ent = "zrms_basket",
	model = "models/zerochain/props_mining/zrms_refiner_basket.mdl",
	price = 800,

	max = 15,
	cmd = "buyzrms_basket",
	allowed = { TEAM_MINEUR },
	category = "Mine",
})

DarkRP.createEntity("Fonderie", {
	ent = "zrms_melter",
	model = "models/zerochain/props_mining/zrms_melter.mdl",
	price = 10000,
	max = 3,


	getMax = function(ply) return KAVEN.VIP and KAVEN.VIP.A and KAVEN.VIP.A(ply, "farm") and 3 or 2 end,
	kvnVip = { module = "farm", max = 3 },
	cmd = "buyzrms_melter",
	allowed = { TEAM_MINEUR },
	category = "Mine",
})

DarkRP.createEntity("Entrée de mine", {
	ent = "zrms_mineentrance_base",
	model = "models/zerochain/props_mining/mining_entrance.mdl",
	price = 25000,
	max = 1,
	cmd = "buyzrms_mineentrance_base",
	allowed = { TEAM_MINEUR },
	category = "Mine",
})






DarkRP.createEntity("Incinérateur", {
	ent = "ztm_trashburner",
	model = "models/zerochain/props_trashman/ztm_trashburner.mdl",
	price = 8000,
	max = 1,
	cmd = "buyztm_trashburner",
	allowed = { TEAM_EBOUEUR },
	category = "Recyclage",
})

DarkRP.createEntity("Recycleur", {
	ent = "ztm_recycler",
	model = "models/zerochain/props_trashman/ztm_recycler.mdl",
	price = 8000,
	max = 1,
	cmd = "buyztm_recycler",
	allowed = { TEAM_EBOUEUR },
	category = "Recyclage",
})












DarkRP.createEntity("Distillerie", {
	ent = "zyb_distillery",
	model = "models/zerochain/props_yeastbeast/yb_distillery_heater.mdl",
	price = 20000,
	max = 1,
	cmd = "buyzyb_distillery",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Distillerie - refroidisseur", {
	ent = "zyb_constructionkit_cooler",
	model = "models/zerochain/props_yeastbeast/yb_distillery_cooler.mdl",
	price = 12000,
	max = 1,
	cmd = "buyzyb_constructionkit_cooler",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Distillerie - condenseur", {
	ent = "zyb_constructionkit_condenser",
	model = "models/zerochain/props_yeastbeast/yb_distillery_condenser.mdl",
	price = 12000,
	max = 1,
	cmd = "buyzyb_constructionkit_condenser",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Tonneau de fermentation", {
	ent = "zyb_fermbarrel",
	model = "models/zerochain/props_yeastbeast/yb_barrel.mdl",
	price = 2000,
	max = 3,
	cmd = "buyzyb_fermbarrel",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Bois de chauffe", {
	ent = "zyb_fuel",
	model = "models/zerochain/props_yeastbeast/yb_wood.mdl",
	price = 40,
	max = 6,
	cmd = "buyzyb_fuel",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})


DarkRP.createEntity("Lot de bocaux", {
	ent = "zyb_jarpack",
	model = "models/zerochain/props_yeastbeast/yb_jarpack.mdl",
	price = 160,
	max = 4,
	cmd = "buyzyb_jarpack",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Caisse de bocaux", {
	ent = "zyb_jarcrate",
	model = "models/zerochain/props_yeastbeast/yb_jarcrate.mdl",
	price = 160,
	max = 3,
	cmd = "buyzyb_jarcrate",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Broyeur à levure", {
	ent = "zyb_yeastgrinder",
	model = "models/zerochain/props_yeastbeast/yb_grinder.mdl",
	price = 8000,
	max = 1,
	cmd = "buyzyb_yeastgrinder",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Moteur de broyeur", {
	ent = "zyb_motor",
	model = "models/zerochain/props_yeastbeast/yb_motor.mdl",
	price = 16000,
	max = 1,
	cmd = "buyzyb_motor",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Sac en papier", {
	ent = "zyb_paperbag",
	model = "models/zerochain/props_yeastbeast/yb_paperbag.mdl",
	price = 40,
	max = 6,
	cmd = "buyzyb_paperbag",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Sucre", {
	ent = "zyb_sugar",
	model = "models/zerochain/props_yeastbeast/yb_sugar.mdl",
	price = 40,
	max = 6,
	cmd = "buyzyb_sugar",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Eau", {
	ent = "zyb_water",
	model = "models/zerochain/props_yeastbeast/yb_water.mdl",
	price = 40,
	max = 6,
	cmd = "buyzyb_water",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})

DarkRP.createEntity("Levure", {
	ent = "zyb_yeast",
	model = "models/zerochain/props_yeastbeast/yb_yeast.mdl",
	price = 40,
	max = 6,
	cmd = "buyzyb_yeast",
	allowed = { TEAM_ALCOOL },
	category = "Distillerie",
})


DarkRP.createEntity("Kit de construction", {
	ent = "zrush_machinecrate",
	model = "models/zerochain/props_oilrush/zor_machinecrate.mdl",
	price = 1000,
	max = 8,
	cmd = "buyzrushmachinecrate",
	allowed = { TEAM_FOREUR },
	category = "Pétrole",
})

DarkRP.createEntity("Baril", {
	ent = "zrush_barrel",
	model = "models/zerochain/props_oilrush/zor_barrel.mdl",
	price = 400,
	max = 6,
	cmd = "buyzrushbarrel",
	allowed = { TEAM_FOREUR },
	category = "Pétrole",
})

DarkRP.createEntity("Tuyaux de forage (x10)", {
	ent = "zrush_drillpipe_holder",
	model = "models/zerochain/props_oilrush/zor_drillpipe_holder.mdl",
	price = 400,
	max = 6,
	cmd = "buyzrushdrillpipeholder",
	allowed = { TEAM_FOREUR },
	category = "Pétrole",
})


DarkRP.createEntity("Bar à smoothies", {
	ent = "zfs_shop",
	model = "models/zerochain/fruitslicerjob/fs_shop.mdl",
	price = 5000,
	max = 1,
	cmd = "buyzfs_shop",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
	sortOrder = 0,
})

DarkRP.createEntity("Caisse de melons", {
	ent = "zfs_fruitbox_melon",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_melon",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de bananes", {
	ent = "zfs_fruitbox_banana",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_banana",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de noix de coco", {
	ent = "zfs_fruitbox_coconut",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_coconut",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de grenades", {
	ent = "zfs_fruitbox_pomegranate",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_pomegranate",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de fraises", {
	ent = "zfs_fruitbox_strawberry",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_strawberry",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de kiwis", {
	ent = "zfs_fruitbox_kiwi",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_kiwi",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de citrons", {
	ent = "zfs_fruitbox_lemon",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_lemon",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse d'oranges", {
	ent = "zfs_fruitbox_orange",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_orange",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})

DarkRP.createEntity("Caisse de pommes", {
	ent = "zfs_fruitbox_apple",
	model = "models/zerochain/fruitslicerjob/fs_cardboardbox.mdl",
	price = 100,
	max = 3,
	cmd = "buyzfs_fruitbox_apple",
	allowed = { TEAM_SMOOTHIE },
	category = "Smoothies",
})





DarkRP.createEntity("Passe-plats", {
	ent = "rfs_dishes",
	model = "models/realistic_food_system/dishes.mdl",
	price = 1000,
	max = 1,
	cmd = "buyrfs_dishes",
	allowed = { TEAM_CUISINIER },
	category = "Cuisine",
	sortOrder = 0,
})

DarkRP.createEntity("Plateau", {
	ent = "rfs_tray",
	model = "models/realistic_food_system/tray.mdl",
	price = 100,
	max = 4,
	cmd = "buyrfs_tray",
	allowed = { TEAM_CUISINIER },
	category = "Cuisine",
})

DarkRP.createEntity("Sac de commande", {
	ent = "rfs_bag",
	model = "models/realistic_food_system/paper_bag.mdl",
	price = 150,
	max = 2,
	cmd = "buyrfs_bag",
	allowed = { TEAM_CUISINIER },
	category = "Cuisine",
})




DarkRP.createEntity("Seau à raisin", {
	ent = "wms_bucket",
	model = "models/sterling/wms_bucket_container.mdl",
	price = 1000,
	max = 1,
	cmd = "buywms_bucket",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 0,
})

DarkRP.createEntity("Pressoir", {
	ent = "wms_press",
	model = "models/sterling/wms_winepress.mdl",
	price = 6000,
	max = 2,
	cmd = "buywms_press",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 1,
})

DarkRP.createEntity("Tonneau", {
	ent = "wms_barrel",
	model = "models/sterling/wms_winebarrel.mdl",
	price = 2500,
	max = 3,
	cmd = "buywms_barrel",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 2,
})

DarkRP.createEntity("Cuve", {
	ent = "wms_tank",
	model = "models/sterling/wms_fermentation_tank.mdl",
	price = 8000,
	max = 1,
	cmd = "buywms_tank",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 3,
})


DarkRP.createEntity("Casier à bouteilles", {
	ent = "wms_container",
	model = "models/sterling/wms_winebottle_container.mdl",
	price = 300,
	max = 4,
	cmd = "buywms_container",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 4,
})



DarkRP.createEntity("Carton de 6 bouteilles", {
	ent = "wms_bottle",
	model = "models/sterling/wms_winebottle_01.mdl",
	price = 600,
	max = 2,
	cmd = "buywms_bottles",
	allowed = { TEAM_VIGNERON },
	category = "Vigne",
	sortOrder = 5,
	customCheck = function(ply)
		if CLIENT then return true end
		local n = 0
		for _, e in ipairs(ents.FindByClass("wms_bottle")) do
			if e.SID == ply.SID and not (e.GetFilled and e:GetFilled()) then n = n + 1 end
		end
		return n < 12
	end,
	CustomCheckFailMsg = "Tu as déjà 12 bouteilles vides : remplis-les d'abord.",
	spawn = function(ply, tr, tblE)
		local base = tr.HitPos + tr.HitNormal * 12
		local premiere
		for i = 1, 6 do
			local b = ents.Create("wms_bottle")
			if IsValid(b) then
				b:SetPos(base + Vector(((i - 1) % 3 - 1) * 8, i > 3 and 6 or -6, 0))
				b.SID = ply.SID
				b:Spawn()
				b:Activate()
				if b.CPPISetOwner then b:CPPISetOwner(ply) end
				premiere = premiere or b
			end
		end
		return premiere
	end,
})



















local IMPRIMEURS = {}
for _, t in ipairs({ TEAM_CITIZEN, TEAM_CHEFMAFIEUX, TEAM_CHEFYAKUZA, TEAM_CHEFBLOODZ, TEAM_CHEFCRIPZ,
	TEAM_MAFIEUX, TEAM_YAKUZA, TEAM_CRIPZ, TEAM_BLOODZ }) do
	IMPRIMEURS[#IMPRIMEURS + 1] = t
end
if isnumber(TEAM_METH) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_METH end
if isnumber(TEAM_ALCOOL) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_ALCOOL end


if isnumber(TEAM_WEED) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_WEED end


if isnumber(TEAM_BANQUIER) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_BANQUIER end
if isnumber(TEAM_MOCRO) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_MOCRO end

if isnumber(TEAM_MACHE) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_MACHE end

if isnumber(TEAM_JACKSON) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_JACKSON end

if isnumber(TEAM_CONSEIL) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_CONSEIL end

if isnumber(TEAM_PARABELLUM) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_PARABELLUM end

if isnumber(TEAM_MARABUNTA) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_MARABUNTA end

if isnumber(TEAM_HORD) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_HORD end

if isnumber(TEAM_LADEPOP) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_LADEPOP end

if isnumber(TEAM_KENWAY) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_KENWAY end

if isnumber(TEAM_SANTANA) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_SANTANA end

if isnumber(TEAM_LEDOUX) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_LEDOUX end

if isnumber(TEAM_KOVACS) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_KOVACS end

if isnumber(TEAM_PITCHOKOV) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_PITCHOKOV end

if isnumber(TEAM_MOUSTACHO) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_MOUSTACHO end

if isnumber(TEAM_KADARI) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_KADARI end

if isnumber(TEAM_BLACKMAFIA) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_BLACKMAFIA end

if isnumber(TEAM_DIMITRESCU) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_DIMITRESCU end



local IMPRIMEURS_DICTATURE = {}
if isnumber(TEAM_MAYOR) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_MAYOR IMPRIMEURS_DICTATURE[TEAM_MAYOR] = true end
if isnumber(TEAM_GARDE) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_GARDE IMPRIMEURS_DICTATURE[TEAM_GARDE] = true end



if isnumber(TEAM_STAFF) then IMPRIMEURS[#IMPRIMEURS + 1] = TEAM_STAFF end
local function imprimeurAutorise(ply)
	if not IMPRIMEURS_DICTATURE[ply:Team()] then return true end
	return KvnMairie ~= nil and isfunction(KvnMairie.EstDictature) and KvnMairie.EstDictature() == true
end







DarkRP.createEntity("Pot à pourboires", {
	ent = "darkrp_tip_jar",
	model = "models/props_lab/jar01a.mdl",
	price = 0,
	max = 1,
	cmd = "tipjar",
	allowTools = true,
	allowed = { TEAM_SMOOTHIE, TEAM_CASINO },
	category = "Commerce",
})







local function estVIP(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local KR = KAVEN and KAVEN.Roles
	if not (KR and KR.Grade) then return false end
	local g = KR.Grade(ply)
	return g.genre == "vip" or g.genre == "staff"
end
for _, e in ipairs(DarkRPEntities) do
	if e.ent == "oneprint" then
		e.name = "Imprimante d'argent"
		e.allowed = IMPRIMEURS


		local verif = e.customCheck
		e.customCheck = function(ply)
			if not imprimeurAutorise(ply) then return false end
			return not isfunction(verif) or verif(ply)
		end
		e.CustomCheckFailMsg = "Le Maire et son garde ne posent d'imprimante qu'en dictature."
		e.category = "Imprimantes"
		e.price = 8000



		e.max = 2
		e.getMax = function(ply)
			if KAVEN.VIP and KAVEN.VIP.A then return KAVEN.VIP.A(ply, "farm") and 2 or 1 end
			return estVIP(ply) and 2 or 1
		end
		e.kvnVip = { module = "farm", max = 2 }





		e.kvnVitrine = function(ply)
			local m = RPExtraTeams and RPExtraTeams[ply:Team()]
			local c = m and m.category
			return c ~= nil and c ~= "Police" and c ~= "Gouvernement" and c ~= "Staff"
		end

		e.kvnVitrineRaison = "les imprimantes se posent en Citoyen, en Banquier ou dans un métier illégal (gang, famille, meth, alcool, weed), et en dictature, chez le Maire et son garde"
	end
end










hook.Remove("loadCustomDarkRPItems", "CH_BITMINERS_DarkRPEntities")
local function bitminer(nom, ent, modele, prix, max, cmd)
	DarkRP.createEntity(nom, {
		ent = ent,
		model = "models/craphead_scripts/bitminers/" .. modele,
		price = prix,
		max = max,
		cmd = cmd,
		allowed = { TEAM_BITCOIN },
		category = "Minage de crypto",
	})
end














bitminer("Baie de minage",             "ch_bitminer_shelf",                "rack/rack.mdl",                     7000,  2,  "buyminingshelf")
bitminer("Carte de minage",            "ch_bitminer_upgrade_miner",        "utility/miner_solo.mdl",            700 ,  32, "buysingleminer")
bitminer("Câble d'alimentation",       "ch_bitminer_power_cable",          "utility/plug.mdl",                  300 ,  2,  "buypowercable")
bitminer("Groupe électrogène",         "ch_bitminer_power_generator",      "power/generator.mdl",               3500,  2,  "buypowergenerator")
bitminer("Jerrican d'essence",         "ch_bitminer_power_generator_fuel", "utility/jerrycan.mdl",              200 ,  6,  "buygeneratorfuel")
bitminer("Panneau solaire",            "ch_bitminer_power_solar",          "power/solar_panel.mdl",             7000,  2,  "buysolarpanel")
bitminer("Alimentation (onduleur)",    "ch_bitminer_upgrade_ups",          "utility/ups_solo.mdl",              700 ,  6,  "buyupsupgrade")
bitminer("Refroidissement niveau 1 (5 cartes)", "ch_bitminer_upgrade_cooling1", "utility/cooling_upgrade_1.mdl", 1000, 2, "buycooling1")
bitminer("Refroidissement niveau 2 (10 cartes)", "ch_bitminer_upgrade_cooling2", "utility/cooling_upgrade_2.mdl", 2000, 2, "buycooling2")
bitminer("Refroidissement niveau 3 (16 cartes)", "ch_bitminer_upgrade_cooling3", "utility/cooling_upgrade_3.mdl", 3500, 2, "buycooling3")
bitminer("Kit RGB",                    "ch_bitminer_upgrade_rgb",          "utility/rgb_kit.mdl",               1600,  2,  "buyrgbkit")





hook.Remove("loadCustomDarkRPItems", "manolis:MVLevels:CustomLoad")





DarkRP.createEntity("Station de soin", {
	ent = "custom_health_station",
	model = "models/props_c17/consolebox03a.mdl",
	price = 15000,
	max = 1,
	cmd = "buystationsoin",
	allowed = { TEAM_MEDIC },
	category = "Soins",
})









DarkRP.createEntity("Kit de réparation", {
	ent = "kvn_kit_reparation",
	model = "models/props_c17/tools_wrench01a.mdl",
	description = "Pose-le contre ton véhicule abîmé et appuie sur E : 6 secondes plus tard, il est comme neuf.",
	price = 2500,
	max = 2,
	cmd = "buykitreparation",
	category = "Véhicules",
})









local PRIX_ARMURIER = 2
local function gilet(nom, ent, modele, prix, max, cmd, armure)
	DarkRP.createEntity(nom, {
		ent = ent,
		model = modele,
		price = prix * PRIX_ARMURIER,
		max = max,
		cmd = cmd,
		allowed = { TEAM_GUN },
		category = "Protection",
		kvnArmure = armure,
	})
end
gilet("Gilet pare-balles léger (100)",   "light kevlar armor",  "models/combine_vests/bluevest.mdl",     15000,  5, "buygiletleger", 100)
gilet("Gilet pare-balles moyen (150)",   "medium kevlar armor", "models/combine_vests/obseletevest.mdl", 25000, 3, "buygiletmoyen", 150)
gilet("Gilet pare-balles lourd (250)",   "heavy kevlar armor",  "models/combine_vests/bogvest.mdl",      40000, 2, "buygiletlourd", 250)






DarkRP.createEntity("Sac de braqueur", {
	ent = "jewelryrobbery_bag_1",
	model = "models/sterling/ajr_backpack.mdl",
	price = 3000 * PRIX_ARMURIER,
	max = 1,
	cmd = "buysacbraqueur",

	allowed = { TEAM_GUN },
	category = "Braquage",
})



DarkRP.createEntity("Gants", {
	ent = "kvn_enquete_gants",
	model = "models/props_junk/cardboard_box004a.mdl",
	price = 1500 * PRIX_ARMURIER,
	max = 4,
	cmd = "buygants",
	allowed = { TEAM_GUN },
	category = "Braquage",
})









do
	local metiers = {}
	for i, job in pairs(RPExtraTeams or {}) do
		if (i == TEAM_CITIZEN or job.category == "Légal") and i ~= TEAM_AFK and job.command ~= "afk" then
			metiers[#metiers + 1] = i
		end
	end
	table.sort(metiers)
	local T = KvnEntreprises and KvnEntreprises.Config and KvnEntreprises.Config.Tablette or {}
	DarkRP.createEntity("Tablette d'entreprise", {
		ent = T.classe or "kvn_ent_tablette",
		model = "models/props_lab/clipboard.mdl",
		description = "Ton ordinateur de patron dans la poche : commandes, caisse, stock, équipe, matériel. Tu gères tout de partout, sans revenir à ton bureau.",
		kvnDetails = { "Payée une fois", "Gardée à la mort", "Clic gauche" },
		price = T.prix or 250000,
		max = 1,
		cmd = T.commande or "tabletteentreprise",
		allowed = metiers,
		category = "Entreprise",
		canSee = function(ply) return IsValid(ply) and ply:GetNW2Bool("kvn_ent_a", false) end,
		customCheck = function(ply)
			local E = KvnEntreprises
			return E ~= nil and E.Monde ~= nil and (CLIENT or E.Tablette ~= nil)
		end,
		CustomCheckFailMsg = "Les entreprises ne sont pas encore ouvertes.",
		spawn = function(ply, tr, item) return KvnEntreprises.Tablette.SpawnF4(ply, tr, item) end,
	})
end

