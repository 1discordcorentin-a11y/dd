-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/07-addons.lua



















KAVEN.Addons = KAVEN.Addons or {}
local A = KAVEN.Addons


local function equipes(...)
	local t = {}
	for _, e in ipairs({ ... }) do
		if isnumber(e) then t[#t + 1] = e end
	end
	return t
end


function A.Familles()
	return equipes(TEAM_MOCRO, TEAM_MACHE, TEAM_JACKSON, TEAM_CONSEIL, TEAM_PARABELLUM, TEAM_MARABUNTA, TEAM_HORD,
		TEAM_LADEPOP, TEAM_KENWAY, TEAM_SANTANA, TEAM_LEDOUX, TEAM_KOVACS, TEAM_PITCHOKOV, TEAM_MOUSTACHO, TEAM_KADARI, TEAM_BLACKMAFIA, TEAM_DIMITRESCU)
end















function A.Gangs()
	return equipes(TEAM_CHEFMAFIEUX, TEAM_CHEFYAKUZA, TEAM_CHEFBLOODZ, TEAM_CHEFCRIPZ,
		TEAM_MAFIEUX, TEAM_YAKUZA, TEAM_CRIPZ, TEAM_BLOODZ, TEAM_MOCRO, TEAM_MACHE, TEAM_JACKSON,
		TEAM_CONSEIL, TEAM_PARABELLUM, TEAM_MARABUNTA, TEAM_HORD, TEAM_LADEPOP, TEAM_KENWAY, TEAM_SANTANA, TEAM_LEDOUX,
		TEAM_KOVACS, TEAM_PITCHOKOV, TEAM_MOUSTACHO, TEAM_KADARI, TEAM_BLACKMAFIA, TEAM_DIMITRESCU)
end

function A.Police()
	return equipes(TEAM_COMMISSAIRE, TEAM_GIPN, TEAM_COLONEL_GIGN, TEAM_POLICE, TEAM_PSIG)
end









function A.GroupesVIP()
	local t = { "fondateur", "kvn_vip", "gerant", "responsable", "superadmin" }
	if KAVEN.Roles and KAVEN.Roles.Grades and KAVEN.Roles.Grades.vip then t[#t + 1] = "vip" end
	table.sort(t)
	return t
end



function A.EnsembleVIP()
	local t = {}
	for _, g in ipairs(A.GroupesVIP()) do t[g] = true end
	return t
end


local function ensemble(liste)
	local t = {}
	for _, e in ipairs(liste) do t[e] = true end
	return t
end



local function remplir(t, valeurs)
	if not istable(t) then return end
	for k in pairs(t) do t[k] = nil end
	for k, v in pairs(valeurs) do t[k] = v end
end















































local ONEPRINT = {
	revenu = 449,
	stock = 80500,
	serveurs = 5,
	serveursVIP = 6,
	chaleur = 13,

	prix = {
		ServerPrice = 4000, WatercoolingPrice = 3000, PowerPrice = 2000,
		OverclockingPrice = 5000, SecurityPrice = 4000, DefensePrice = 2000,
		SilencerPrice = 3000, HackNotifyPrice = 3000, LowHPNotifyPrice = 2000,
	},

	ordrePrix = { "ServerPrice", "DefensePrice", "WatercoolingPrice", "PowerPrice",
		"OverclockingPrice", "SecurityPrice", "SilencerPrice", "HackNotifyPrice", "LowHPNotifyPrice" },
	overclocking = 10,
	reparation = 5000,





	primePolice = 4000,
}



local ONEPRINT_FR = {



	["Scroll to unlock"] = "Vise ici pour ouvrir",
	["Show"] = "Voir",
	["Home"] = "Accueil",
	["Temperature"] = "Température",
	["Servers"] = "Serveurs",
	["Defense"] = "Défense",
	["Watercooling"] = "Refroidissement",
	["Security"] = "Sécurité",
	["Lights"] = "Lumières",
	["Lock"] = "VERROUILLER",


	["Locked"] = "INDISPONIBLE",
	["Unlock"] = "DÉVERROUILLER",
	["Stop"] = "ARRÊTER",
	["Lock printer"] = "Verrouiller l'imprimante",
	["Are you sure?"] = "Tu es sûr ?",
	["Change light"] = "Changer la lumière",
	["Choose a new light color"] = "Choisis une nouvelle couleur de lumière",
	["You paid %s to repair this printer"] = "Tu as payé %s pour réparer cette imprimante",
	["You were rewarded %s for destroying a printer"] = "Prime de %s pour avoir détruit une imprimante",
	["Your printer is in critical condition"] = "Ton imprimante est dans un état critique",
	["Your printer got hacked"] = "Ton imprimante a été piratée",
	["You must buy a server before"] = "Achète d'abord un serveur (onglet MAGASIN)",
	["You withdrew %s"] = "Tu as retiré %s",
	["You froze this printer"] = "Tu as gelé cette imprimante",
	["You unfroze this printer"] = "Tu as dégelé cette imprimante",
	["You started this printer"] = "Tu as démarré cette imprimante",
	["You stopped this printer"] = "Tu as arrêté cette imprimante",
	["Max watercooling"] = "MAX REFROIDISSEMENT",
}



local ONEPRINT_AMELIORATIONS = { "Servers", "Defense", "Watercooling", "Power", "Overclocking",
	"Security", "Silencer", "Hacking notification", "Low HP notification" }

function A.OnePrint()
	if not (istable(OnePrint) and istable(OnePrint.Cfg)) then return false end
	local cfg = OnePrint.Cfg
	cfg.ServerIncome = ONEPRINT.revenu
	cfg.ServerStorage = ONEPRINT.stock
	for cle, prix in pairs(ONEPRINT.prix) do cfg[cle] = prix end
	cfg.OverclockingIncome = ONEPRINT.overclocking
	cfg.RepairPrice = ONEPRINT.reparation
	cfg.CPDestroyReward = ONEPRINT.primePolice





	local limites = { user = ONEPRINT.serveurs, kvn_vip = ONEPRINT.serveursVIP }
	for id in pairs(KAVEN.Roles and KAVEN.Roles.Grades or {}) do
		limites[id] = (id == "vip" or id == "fondateur" or id == "responsable" or id == "gerant") and ONEPRINT.serveursVIP or ONEPRINT.serveurs
	end
	limites.superadmin = ONEPRINT.serveursVIP




	if CLIENT then for id in pairs(limites) do limites[id] = ONEPRINT.serveursVIP end end
	cfg.ServerLimit = limites


	cfg.HackingJobs = {}


	local IMP = KAVEN.Imprimantes
	if IMP and IMP.SansVerrou then cfg.HackingEnabled = false end



	if CLIENT then cfg.CommunityLogo = "asset://garrysmod/materials/kaven/logo.png" end



	local serveur = OnePrint.Upgrade and OnePrint.Upgrade[1]
	if serveur and serveur.mutators then
		serveur.mutators.income = cfg.ServerIncome
		serveur.mutators.storage = cfg.ServerStorage
		serveur.mutators.heat = ONEPRINT.chaleur
	end
	for i, cle in ipairs(ONEPRINT.ordrePrix) do
		local u = OnePrint.Upgrade and OnePrint.Upgrade[i]
		if istable(u) then u.price = cfg[cle] end
	end
	local oc = OnePrint.Upgrade and OnePrint.Upgrade[5]
	if oc and oc.mutators then oc.mutators.incomeP = cfg.OverclockingIncome end

	if istable(OnePrint.Lang) and cfg.Language == "fr" then
		for cle, texte in pairs(ONEPRINT_FR) do OnePrint.Lang[cle] = texte end
		if istable(OnePrint.Lang.Logs) then OnePrint.Lang.Logs[1] = "%s a retiré %s $" end
		for i, cle in ipairs(ONEPRINT_AMELIORATIONS) do
			local u = OnePrint.Upgrade and OnePrint.Upgrade[i]
			if u and OnePrint.Lang[cle] then u.name = OnePrint.Lang[cle] end
		end
	end
	return true
end



hook.Add("OnePrint_OnLoaded", "kaven_addons", function() A.OnePrint() end)




local SCB_FR = {
	save = "ENREGISTRER", cancel = "ANNULER", edit = "Modifier", search = "Rechercher...",
	team = "ÉQUIPE", dead = "*MORT* ", console = "Console", remove = "Retirer",
	type_something = "écris quelque chose...",
	settings_title = "Réglages", client_title = "Moi", tags_title = "Tags", emojis_title = "Émojis",
	show_avatars = "Afficher les avatars", show_time = "Afficher l'heure",
	disable_rainbow = "Couper les couleurs arc-en-ciel", disable_flashing = "Couper les textes qui clignotent",
	blur_theme = "Fond flou", join_messages = "Arrivées et départs", scale = "Taille",
	messages_fade = "Durée d'affichage des messages", max_messages = "Nombre de messages",
	reset_size = "Taille par défaut", reset_position = "Position par défaut",
	clear_reload = "Vider et recharger les images (si certaines sont vieilles ou ne chargent pas)",
	add_tag = "Ajouter un tag", tag_owner = "SteamID/SteamID64/Grade", tag = "Tag",
	add_emoji = "Ajouter un émoji", emoji_name = "Nom", emoji_url = "Adresse",
	copy_text = "Copier le texte", copy_message = "Copier le message",
	copy_steamid = "Copier le SteamID", copy_steamid64 = "Copier le SteamID64",
	show_profile = "Voir le profil", copy_time = "Copier l'heure", copy_url = "Copier l'adresse",
	bot_joined = "{#1773c4 NAME} a rejoint la ville",
	bot_left = "{#f44336 NAME} a quitté la ville",
	player_connecting = "{#1773c4 NAME} arrive en ville",
	player_left = "{#f44336 NAME} a quitté la ville : REASON",
}


local BITMINERS_FR = {
	["Your bitmining shelf is overheating!"] = "Ta baie de minage surchauffe !",
	["You have powered on your bitminers!"] = "Tu as allumé tes cartes de minage.",
	["Your bitminer has no active power source."] = "Ta baie n'est branchée sur aucune source de courant.",
	["You have shut down your bitminers!"] = "Tu as éteint tes cartes de minage.",

	["has been withdrawn from the bitminer!"] = "encaissés : tes bitcoins sont vendus !",
	["You have no bitcoins to exchange!"] = "Tu n'as aucun bitcoin à vendre.",
	["You need to install an RGB upgrade to enable this!"] = "Installe d'abord un kit RGB.",
	["You've reached the maximum amount of miners installed at once."] = "Ta baie est pleine : plus de place pour une carte.",
	["Upgrade with another UPS to install more miners."] = "Ajoute une alimentation pour brancher plus de cartes.",
	["You've reached the maximum amount of UPS upgrades for this mining shelf!"] = "Cette baie a déjà toutes ses alimentations.",
	["You've reached the highest level of ventilation on your miner."] = "Ta baie a déjà la meilleure ventilation.",
	["Your miner has a better ventilation system installed!"] = "Ta baie a déjà une ventilation plus puissante.",
	["RGB lightning upgrade has been successfully installed!"] = "Kit RGB installé !",
	["Your shelf already has RGB lights installed!"] = "Ta baie a déjà son kit RGB.",
	["Your bitmining shelf has exploded and caught fire due to taking an excessive amount of damage!"] = "Ta baie de minage a explosé et pris feu : trop de dégâts.",
	["Your bitmining shelf has exploded due to taking an excessive amount of damage!"] = "Ta baie de minage a explosé : trop de dégâts.",
	["The bitminer already has a power source connected!"] = "Cette baie est déjà branchée sur une source de courant.",
	["Please attach the cable to a power source first!"] = "Branche d'abord le câble sur une source de courant.",
	["Please attach the power combiner to a shelf first!"] = "Branche d'abord le répartiteur sur une baie.",
	["You have powered on the generator!"] = "Tu as démarré le groupe électrogène.",
	["The generator has no fuel!"] = "Le groupe électrogène n'a plus d'essence.",
	["The generator is already powered on!"] = "Le groupe électrogène tourne déjà.",
	["The generator has been turned off!"] = "Groupe électrogène arrêté.",
	["The generator is already turned off!"] = "Le groupe électrogène est déjà arrêté.",
	["Your generator has ran out of fuel!"] = "Ton groupe électrogène est à sec : remets de l'essence.",
	["Your generator is already full of fuel!"] = "Ton groupe électrogène a déjà le plein.",
}

function A.AuChargement()



	if CH_Bitminers and CH_Bitminers.Config then
		CH_Bitminers.Config.Language = "fr"
		local lang = CH_Bitminers.Config.Lang
		if istable(lang) then
			for cle, texte in pairs(BITMINERS_FR) do
				if istable(lang[cle]) then lang[cle].fr = texte end
			end
		end
	end



	if zrush and zrush.config then
		zrush.config.selectedLanguage = "fr"

		zrush.config.VCMod = false
		zrush.config.Currency = " $"
		if not A.ZrushFr then
			A.ZrushFr = true
			include("zrush_languages/sh_zrush_language_fr.lua")
		end
	end


	if scb and istable(scb.language) then
		for cle, texte in pairs(SCB_FR) do scb.language[cle] = texte end
	end
	if scb and istable(scb.config) then scb.config.timestamps_format = "%H:%M:%S" end




	if RCD and istable(RCD.Language) then
		for _, langue in ipairs({ "fr", "en" }) do
			if istable(RCD.Language[langue]) then
				RCD.Language[langue].cantSpawnVehicle2 = "Tu ne peux pas sortir de véhicule pendant un essai."
			end
		end
	end


	if LevelSystemConfiguration then


		LevelSystemConfiguration.KillModule = false


		LevelSystemConfiguration.BoughtXP = false




		LevelSystemConfiguration.TimerModule = false
		LevelSystemConfiguration.XPMult = 0.9
	end



	if BES and BES.CONFIG then





		local intouchables = { "commissaire", "raid", "colonelgign", "gendarme", "psig", "garde", "staff" }
		if BES.CONFIG.HandCuffs then BES.CONFIG.HandCuffs.JobBlacklist = table.Copy(intouchables) end
		if BES.CONFIG.Taser then BES.CONFIG.Taser.JobBlacklist = table.Copy(intouchables) end
	end

	A.Braquages(false)
	A.Monnaies()
end



function A.Monnaies()
	if zfs and zfs.config then zfs.config.Currency = " $" end
	if ztm and ztm.config then ztm.config.Currency = " $" end
	if zyb and zyb.config then
		zyb.config.Currency = " $"
		zyb.config.HeatUnit = "°C"
	end
	A.LanguesZero()
end






local ZERO_FR = {
	zyb = {
		General = {
			MissingCooler = "Il manque le refroidisseur !",
			MissingCondenser = "Il manque le condenseur !",
			YeastStew = "Moût",
			Shakeit = "Secoue-le !",
			Fermenting = "Fermentation...",
			Cleanit = "Nettoie-le !",
			WrongUserGroup = "Réservé à un autre grade.",
			NoMoney = "Tu n'as pas assez d'argent.",
			BuyInfo = "Tu as acheté l'amélioration $ItemName pour $ItemPrice$Currency.",
			SellInfo = "Tu as revendu l'amélioration $ItemName pour $ItemPrice$Currency.",
			ConstrtuctionCancelled = "Construction annulée.",
			MoonshineJars = "Bocaux d'alcool de contrebande",
			Collect = "Récupérer",
			Extract = "Extraire",
			Inventoryempty = "Tu n'as aucun bocal d'alcool sur toi.",
		},
		NPC = {
			Jar = "bocal",
			NoMoonshine = "Reviens quand tu auras quelque chose pour moi !",
			WrongJob = "Je ne fais pas affaire avec toi.",
			SellInfo = "Tu as vendu $Amount bocal(aux) d'alcool pour $MoneyAmount$Currency.",
		},
		VGUI = {
			UpgradeTypeLimitReached = "Tu as déjà le maximum d'améliorations de ce type.",
			UpgradeMenu = "Améliorations",
			Buy = "Acheter",
		},
	},


	zfs = {
		VGUI = { HealthBoni = "Bonus santé :" },
		Shop = {
			MixerWrongStage = "Pas maintenant : finis l'étape en cours.",
			StorageTitle = "Stock",
			MissingFruits = "Il te manque des fruits !",
			NotOwner = "Ce n'est pas à toi.",
			SellTableFull = "Ton comptoir est plein : attends qu'un smoothie soit vendu.",
			SelectTopping_WrongUlx01 = "Garniture réservée à : ",
			SelectTopping_WrongUlx02 = "Ton grade ne permet pas d'ajouter cette garniture.",
			ItemBought = "Tu as acheté $itemName pour $itemPrice$currency.",
			Screen_Info01 = "Prends un gobelet !",
			Screen_Info02 = "Tranche les \nfruits !",
			Screen_Info03 = "Lance le mixeur !",
			Screen_Info04 = "Choisis un\nédulcorant !",
			Screen_Wait = "Patiente...",
			Screen_Product_Select = "Choisis un smoothie",
			Screen_Product_Price = "Prix :",
			Screen_Product_Ingrediens = "Ingrédients :",
			Screen_Product_BasePrice = "Prix :",
			Screen_Product_FruitBoni = "Bonus fruits :",
			ChangePrice_PriceMinimum = "Le prix ne peut pas descendre sous ",
			ChangePrice_PriceMaximum = "Le prix ne peut pas dépasser ",
			ChangePrice_PriceChanged = "Nouveau prix : ",
			Screen_Confirm_Product = "Confirmer le smoothie",
			Screen_Topping_Select = "Choisis une garniture",
			Screen_Topping_Price = "Supplément :",
			Screen_Topping_Add_Restricted = "Garniture réservée à",
			Screen_Topping_Consum_Restricted = "À boire seulement par",
			Screen_Topping_NoRestricted = "Tout le monde",
			Item_InUse = "Quelqu'un s'en sert déjà !",
			Item_WrongUlx01 = "Smoothie réservé à : ",
			Item_WrongUlx02 = "Ton grade ne permet pas d'acheter ce smoothie.",
			Item_WrongJob01 = "Smoothie réservé à : ",
			Item_WrongJob02 = "Ton métier ne permet pas de boire ce smoothie.",
			Item_NoMoney = "Tu n'as pas assez d'argent !",
		},
		Benefit = {
			CantAdd_ExtraHealth = "Tu as déjà toute ta santé !",
			CantAdd_Speedboost = "Tu as déjà un bonus de vitesse !",
			CantAdd_AntiGravity = "Tu as déjà l'effet anti-gravité !",
			CantAdd_Ghost = "Tu as déjà l'effet fantôme !",
			CantAdd_Drugs = "Tu es déjà sous l'effet !",
			Start = "Effet $benefit : encore $benefitime secondes.",
			End = "L'effet $benefit est terminé.",
		},
	},
	ztm = {
		General = {
			TakeMoney = "Prendre ton argent",
			InsertRecycledTrash = "Insère des déchets recyclés",
			Start = "Démarrer",
			WrongRank = "Niveau insuffisant !",
			TrashbagLimit = "Tu as déjà trop de sacs poubelle.",
		},
	},
}

function A.LanguesZero()
	for addon, sections in pairs(ZERO_FR) do
		local langue = _G[addon] and _G[addon].language
		if istable(langue) then
			for section, textes in pairs(sections) do
				if istable(langue[section]) then
					for cle, texte in pairs(textes) do langue[section][cle] = texte end
				end
			end
		end
	end
end














































local function parOrdre(liste, valeurs)
	if not istable(liste) then return end
	for i, v in ipairs(valeurs) do
		if istable(liste[i]) then
			for cle, val in pairs(v) do liste[i][cle] = val end
		end
	end
end


















local function ecoBitcoin()
	local c = CH_Bitminers and CH_Bitminers.Config
	if not c then return end

























	c.BitcoinsMinedPer = 0.0013
	c.MaxBitcoinsMined = 1.95
	c.MinBitcoinRate = 90000
	c.MaxBitcoinRate = 110000
	c.TempToTakePerCooling = 0.6
	c.SolarPanelWattsMin, c.SolarPanelWattsMax = 600, 800
	c.GeneratorWattsMin, c.GeneratorWattsMax = 500, 700


	c.FuelConsumptionRate = 14
end

















local function ecoAlcool()
	local c = zyb and zyb.config
	if not c then return end



	if c.Condenser then c.Condenser.CondenseAmount = 0.4 end
	if c.FermBarrel then c.FermBarrel.FermentingTime = 60 end
	if c.FermBarrel then c.FermBarrel.YeastStew = 3000 end
	if c.Distillery then c.Distillery.FuelUsage, c.Distillery.FuelAmount = 2, 400 end
	if c.NPC then c.NPC.MinBuyRate, c.NPC.MaxBuyRate = 2700, 3300 end
	local vip = A.GroupesVIP()
	local ameliorations = {
		{ "Vitesse", "Le condenseur tourne 10 % plus vite.", 0.1, 10000, {} },
		{ "Vitesse VIP", "Le condenseur tourne 30 % plus vite. Réservé aux VIP.", 0.3, 25000, vip },
		{ "Production", "10 % d'alcool en plus.", 0.1, 10000, {} },
		{ "Production VIP", "30 % d'alcool en plus. Réservé aux VIP.", 0.3, 25000, vip },
	}
	for i, a in ipairs(ameliorations) do
		local u = istable(c.Upgrades) and c.Upgrades[i]
		if istable(u) then
			u.u_name, u.u_desc, u.u_amount, u.u_price = a[1], a[2], a[3], a[4]
			u.u_ranks = table.Copy(a[5])
		end
	end

	if TEAM_ALCOOL then c.MoonShine_Customer = { team.GetName(TEAM_ALCOOL) } end
end





local function ecoPetrole()
	if not zrush then return end



















	parOrdre(zrush.Fuel, {
		{ name = "Essence ordinaire", price = 72 }, { name = "Essence premium", price = 160 },
		{ name = "Essence ultra", price = 400 }, { name = "Diesel ordinaire", price = 72 },
		{ name = "Diesel premium", price = 160 }, { name = "Diesel ultra", price = 400 },
	})




	local profondeurs = { 12, 18, 22 }
	for i, p in ipairs(profondeurs) do
		if istable(zrush.Holes) and istable(zrush.Holes[i]) then zrush.Holes[i].depth = p end
	end
	local mach = zrush.config and zrush.config.Machine
	if istable(mach) then
		if mach.Drill then mach.Drill.Speed, mach.Drill.JamChance = 8, 25 end





		if mach.Pump then mach.Pump.Speed, mach.Pump.Amount, mach.Pump.JamChance = 4, 12, 25 end
		if mach.Burner then mach.Burner.Speed, mach.Burner.Amount, mach.Burner.OverHeat_Chance = 1, 4, 30 end
		if mach.Refinery then mach.Refinery.Speed, mach.Refinery.Amount, mach.Refinery.OverHeat_Chance = 1.5, 4, 30 end
	end
	if zrush.config and zrush.config.FuelBuyer then
		zrush.config.FuelBuyer.MinBuyRate, zrush.config.FuelBuyer.MaxBuyRate = 90, 110

		zrush.config.FuelBuyer.SellAmount = 200
	end







	local xp = zrush.config and zrush.config.Vrondakis
	if istable(xp) then
		local XP = { PumpingOil = 3.125, RefiningOil = 3.125, Selling = 3.125,
			DrillingPipe = 50, BurningGas = 12.5, ReachingOil = 100 }
		for cle, valeur in pairs(XP) do
			if istable(xp[cle]) then xp[cle].XP = valeur end
		end
	end


	parOrdre(zrush.Holes, {
		{ OilAmount = 650, GasAmount = 300 }, { OilAmount = 1300, GasAmount = 650 },
		{ OilAmount = 2750, GasAmount = 750 },
	})

	parOrdre(zrush.MachineShop, {
		{ name = "Tour de forage", price = 6000 }, { name = "Brûleur", price = 2000 },
		{ name = "Pompe", price = 6000 }, { name = "Raffinerie", price = 8000 },
	})







	local m = zrush.AbilityModules
	if istable(m) then
		local vip = A.GroupesVIP()

		local M = {
			{ "Vitesse", "La machine tourne 15 % plus vite.", 2000, 0.15, {} },
			{ "Rendement", "La machine produit 20 % de plus.", 2000, 0.2, {} },
			{ "Anti-blocage", "La machine se bloque bien moins souvent.", 2000, 0.4, {} },
			{ "Refroidissement", "La machine surchauffe bien moins souvent.", 2000, 0.4, {} },
			{ "Tuyaux en plus", "Cinq tuyaux de plus dans la file.", 2000, 5, {} },
			{ "Raffinage", "10 % de carburant en plus par unité de brut.", 2000, 0.1, {} },
			{ "Super vitesse", "La machine tourne 25 % plus vite.", 5000, 0.25, {} },
			{ "Super rendement", "La machine produit 35 % de plus.", 5000, 0.35, {} },
			{ "Super anti-blocage", "La machine ne se bloque presque plus.", 5000, 0.6, {} },
			{ "Super refroidissement", "La machine ne surchauffe presque plus.", 5000, 0.6, {} },
			{ "Super tuyaux", "Huit tuyaux de plus dans la file.", 5000, 8, {} },
			{ "Super raffinage", "20 % de carburant en plus par unité de brut.", 5000, 0.2, {} },
			{ "Xtreme vitesse", "La machine tourne 35 % plus vite. Réservé aux VIP.", 10000, 0.35, vip },
			{ "Xtreme rendement", "La machine produit 50 % de plus. Réservé aux VIP.", 10000, 0.5, vip },
			{ "Xtreme anti-blocage", "La machine ne se bloque plus. Réservé aux VIP.", 10000, 0.85, vip },
			{ "Xtreme refroidissement", "La machine ne surchauffe plus. Réservé aux VIP.", 10000, 0.85, vip },
			{ "Xtreme tuyaux", "Douze tuyaux de plus dans la file. Réservé aux VIP.", 10000, 12, vip },
			{ "Xtreme raffinage", "30 % de carburant en plus par unité de brut. Réservé aux VIP.", 10000, 0.3, vip },
		}
		for i, d in ipairs(M) do
			local u = m[i]
			if istable(u) then
				u.Name, u.Desc, u.Price = d[1], d[2], d[3]
				if d[4] then u.BoostAmount = d[4] end
				u.AllowedRank = table.Copy(d[5])
			end
		end
	end
end


















local function ecoMine()
	local c = zrmine and zrmine.config
	if not c then return end
	if c.BuilderSWEP then
		if istable(c.BuilderSWEP.entity_limit) then c.BuilderSWEP.entity_limit.zrms_crusher = 2 end
		local p = c.BuilderSWEP.entity_price
		if istable(p) then


			p.zrms_refiner_bronze, p.zrms_refiner_silver, p.zrms_refiner_gold = 4000, 5000, 6000
			p.zrms_sorter_bronze, p.zrms_sorter_silver, p.zrms_sorter_gold = 4000, 5000, 6000
		end
	end
	local f = c.Melter_Vars
	if istable(f) then
		if f.Gold then f.Gold.OreAmount, f.Gold.CoalAmount = 1, 20 end
		if f.Silver then f.Silver.CoalAmount = 20 end
		if f.Bronze then f.Bronze.CoalAmount = 20 end
		if f.Iron then f.Iron.CoalAmount = 10 end
	end





















	if istable(c.BarValue) then
		c.BarValue.Iron, c.BarValue.Bronze, c.BarValue.Silver, c.BarValue.Gold = 300, 400, 600, 850
	end


	c.Pickaxe_OreRestriction = { Coal = 0, Iron = 0, Bronze = 2, Silver = 3, Gold = 4, Random = 4 }



































































	c.Pickaxe_Lvl = {
		[0] = { NextXP = 200, HarvestAmount = 1, HarvestInterval = 1, OreInv = 60, FillCap = 30 },
		[1] = { NextXP = 400, HarvestAmount = 1.13, HarvestInterval = 0.9, OreInv = 70, FillCap = 35 },
		[2] = { NextXP = 600, HarvestAmount = 1.22, HarvestInterval = 0.8, OreInv = 80, FillCap = 40 },
		[3] = { NextXP = 800, HarvestAmount = 1.36, HarvestInterval = 0.7, OreInv = 90, FillCap = 45 },
		[4] = { NextXP = 1000, HarvestAmount = 1.44, HarvestInterval = 0.6, OreInv = 100, FillCap = 50 },
		[5] = { NextXP = 1200, HarvestAmount = 1.58, HarvestInterval = 0.5, OreInv = 120, FillCap = 60 },
	}



	c.Pickaxe_HarvestMul = {
		Coal = { Amount = 2.17, Speed = 1, XP = 1 },
		Iron = { Amount = 2, Speed = 1.4, XP = 1 },
		Bronze = { Amount = 1, Speed = 2, XP = 1 },
		Silver = { Amount = 0.95, Speed = 2.5, XP = 2 },
		Gold = { Amount = 0.49, Speed = 3.5, XP = 3 },
		Random = { Amount = 0.83, Speed = 2.6, XP = 2 },
	}
	if c.MetalBuyer then c.MetalBuyer.MinRate, c.MetalBuyer.MaxRate = 90, 110 end



	c.SharedOwnership = false



	c.Ore_RefreshAmount = 20

	if SERVER then hook.Remove("zrmine_OverrideEntityLimit", "zrmine_OverrideEntityLimit_test") end
end





local function ecoMeth()
	local c = zmlab2 and zmlab2.config
	if not c then return end
















	parOrdre(c.MethTypes, {
		{ price = 11 }, { price = 17 },
		{ price = 22, mix_time = 15, vent_time = 5, filter_time = 100, difficulty = 8 },
		{ price = 11 },
		{ price = 22, mix_time = 5, vent_time = 47, filter_time = 100, difficulty = 8 },
		{ price = 17 },
		{ price = 22, mix_time = 27, vent_time = 45, filter_time = 68, difficulty = 8 },
	})



	local vip = A.EnsembleVIP()
	for _, i in ipairs({ 3, 5, 7 }) do
		if istable(c.MethTypes) and istable(c.MethTypes[i]) then c.MethTypes[i].rank = table.Copy(vip) end
	end



	if c.NPC then c.NPC.SellRanks = { default = 1, user = 1 } end

	for _, t in pairs(istable(c.Tent) and c.Tent or {}) do
		if istable(t) then t.price = 0 end
	end


	local pollution = c.PollutionSystem
	if istable(pollution) and not pollution.KavenMasque then
		local origine = pollution.ImmunityCheck
		pollution.ImmunityCheck = function(ply)
			if KAVEN.Masque and KAVEN.Masque.Porte(ply) then return true end
			if isfunction(origine) then return origine(ply) end
		end
		pollution.KavenMasque = true
	end




	if istable(pollution) then pollution.Damage = { min = 0, max = 0 } end
	local P = SERVER and zmlab2.PollutionSystem
	if P and isfunction(P.DamagePlayer) and not P.KavenSansDegats then
		P.KavenSansDegats = P.DamagePlayer
		P.DamagePlayer = function() end
	end

	for _, item in pairs(c.Storage and istable(c.Storage.Shop) and c.Storage.Shop or {}) do
		if istable(item) and item.class == "zmlab2_item_autobreaker" then
			item.price = 24000
			item.rank = table.Copy(vip)
		end
	end
end












local SMOOTHIES = {
	{ Name = "Melon monstre", Price = 1000, Info = "Un melon qui pétille, avec des arcs-en-ciel dedans." },
	{ Name = "Banane générale", Price = 1500, Info = "Le smoothie banane, tout simplement." },
	{ Name = "Coupe Chianka", Price = 2700, Info = "Un cocktail tropical, sucré et frais." },
	{ Name = "Super fruits", Price = 5400, Info = "La bombe de vitamines ultime !" },
	{ Name = "Bombe à la fraise", Price = 1500, Info = "Rouge, sucrée, explosive." },
	{ Name = "Délice de lave", Price = 3600, Info = "La force de la terre dans un gobelet." },
	{ Name = "Vortex rouge", Price = 4800, Info = "Un tourbillon de fruits rouges." },
}


local GARNITURES = {
	["No Topping"] = { Name = "Sans garniture", Info = "Au moins, c'est gratuit.", ConsumInfo = "Délicieux !" },
	["Baby"] = { Name = "Élixir vital", ExtraPrice = 500, Info = "Un concentré qui redonne de la santé.", ConsumInfo = "Tu te sens en pleine forme !" },
	["Coffee"] = { Name = "Café", ExtraPrice = 500, Info = "Pas bon pour la santé,\nmais ça réveille !", ConsumInfo = "Tu débordes d'énergie !" },
	["Floating Orb"] = { Name = "Orbe flottant", ExtraPrice = 2000, Info = "Trouvé au fond d'un cratère.", ConsumInfo = "Tu te sens léger !" },



	["Old Skull"] = { Name = "Vieux crâne", ExtraPrice = 1000, Info = "On dit qu'il ouvre la porte\ndu monde des fantômes.", ConsumInfo = "Une énergie sombre t'envahit !", UlxGroup_create = { superadmin = true } },
	["Mis Hulala"] = { Name = "Mis Hulala", ExtraPrice = 2200, Info = "Il y a écrit « fête » dessous.", ConsumInfo = "Tout tourne autour de toi !" },
	["Cactus juice"] = { Name = "Jus de cactus", ExtraPrice = 2200, Info = "Le plus désaltérant du désert.", ConsumInfo = "Tu n'as jamais eu aussi peu soif !" },
	["Energy Drink"] = { Name = "Boisson énergisante", ExtraPrice = 1500, Info = "Pas bon pour la santé,\nmais ça réveille !", ConsumInfo = "Tu débordes d'énergie !" },
	["Helium"] = { Name = "Hélium", ExtraPrice = 300, Info = "La tête qui tourne un peu.", ConsumInfo = "Tu te sens léger !" },
	["Cough Syrup"] = { Name = "Sirop contre la toux", ExtraPrice = 200, Info = "Sans ordonnance.", ConsumInfo = "Tu te sens en pleine forme !" },
	["CTD"] = { Name = "CTD", ExtraPrice = 2000, Info = "Presque invisible.", ConsumInfo = "Tu es presque invisible !" },
}
local function ecoSmoothies()
	local c = zfs and zfs.config
	if not c then return end
	parOrdre(c.FruitCups, SMOOTHIES)
	local francais = {}
	for _, v in pairs(GARNITURES) do francais[v.Name] = v end
	for _, t in pairs(istable(c.Toppings) and c.Toppings or {}) do
		local v = istable(t) and (GARNITURES[t.Name] or francais[t.Name])
		if v then
			for cle, val in pairs(v) do t[cle] = val end
		end
	end

	c.MaxHealthCap = 100


	c.CustomPrice = false
	c.FruitMultiplicator = 0.5
	if TEAM_SMOOTHIE then c.AllowedJobs = { team.GetName(TEAM_SMOOTHIE) } end
end


















local function ecoDechets()
	local c = ztm and ztm.config
	if not c then return end
	if c.TrashBurner then c.TrashBurner.money_per_kg = 37 end
	parOrdre(c.Recycler and c.Recycler.recycle_types, {
		{ name = "Papier", money = 4300 }, { name = "Aluminium", money = 9300 },
		{ name = "Plastique", money = 15000 }, { name = "Verre", money = 21300 },
		{ name = "Métaux précieux", money = 46700 },
	})







	local recycle = c.Recycler and c.Recycler.recycle_types
	if istable(recycle) and istable(recycle[5]) then recycle[5].ranks = {} end
	if c.Manhole then
		c.Manhole.cooldown, c.Manhole.chance = 120, 100
		c.Manhole.min_amount, c.Manhole.max_amount = 60, 60
	end



	if c.LeafPile then
		c.LeafPile.trash_chance = 100
		c.LeafPile.trash_min, c.LeafPile.trash_max = 20, 40
		c.LeafPile.refresh_interval, c.LeafPile.refresh_count = 60, 5
	end
	if c.Trash and c.Trash.spawn then
		local avant = c.Trash.spawn.time
		c.Trash.spawn.time, c.Trash.spawn.count = 30, 8

		if SERVER and avant ~= 30 and ztm.f and ztm.f.Check_TrashSpawn_TimerExist then
			ztm.f.Check_TrashSpawn_TimerExist()
		end
	end
end













local FF_INGREDIENTS = { bun = 100, bun2 = 100, steak = 200, cheese = 150, onion = 150, tomato = 150, salad = 150,
	fries = 150, friesCup = 100, soda = 100 }

local FF_MISSIONS = { { price = 3000 }, { price = 5500 }, { price = 1200 }, { price = 1000 } }
local FF_BORNE = { fries = 400, tomato = 300, salad = 300, onion = 300, cheese = 400, steak = 600, soda = 400 }


local FF_REPAS = { rfs_cup = 20, rfs_sodacup = 20, rfs_fries = 30, rfs_friesbag = 30 }


local FF_FR = {
	emptyBasket = "Ton panier est vide", composeYourBurger = "Compose ton burger", composeYourOrder = "Compose ta commande",
	makeYourBurger = "Crée ton burger", makeYourOrder = "Passe ta commande", storeFood = "Range ta commande dans ton sac",
	firstInstruction = "Appuie pour commencer", friesDescription = "Combien de frites ?", sodaDescription = "Choisis un soda",
	payementDescription = "Ta commande est acceptée", recapDesc = "Le résumé de ta commande",
	configTerminalTitle = "Règle ta borne", configTerminalDesc = "Prix et quantités de ta borne",
	configScreenTitle = "Règle ton écran", configScreenDesc = "Qui peut prendre les commandes de ton écran",
	configurePrice = "Prix par ingrédient \n(%s au plus)", configureQuantity = "Quantité maximale \npar ingrédient (%s au plus)",
	manageUserDesc = "Qui peut changer \nles réglages de la borne.", managePriceDesc = "Le prix des ingrédients \ndes burgers, sodas et frites.",
	manageQuantityDesc = "La quantité des ingrédients \ndes burgers, sodas et frites.", manageUserTitle = "Accès",
	deliveryBox = "Boîte d'ingrédients", deliveryBoxDesc = "Tout ce qu'il faut pour cuisiner", closeBox = "FERMER LA BOÎTE",
	tooFar = "Tu es trop loin.", unlinkedScreen = "La borne n'est reliée à aucun écran.", commandAccepted = "Commande acceptée.",
	notEnoughMoney = "Tu n'as pas assez d'argent.", savedSettingsTerminal = "Réglages enregistrés.", claim = "PRENDRE",
	linkedScreen = "Écran relié à la borne.", unlikedTerminal = "Écran détaché de la borne.",
	noSpaceDistributor = "Le distributeur est plein : prends d'abord ta commande.", rightClick = "CLIC DROIT",
	leftClick = "CLIC GAUCHE", descRightClick = "ANNULER", noManage = "Aucun joueur à régler \npour ta borne",
	noManageScreen = "Aucun joueur à régler \npour ton écran", ingredientsList = "Ingrédients :", payObject = "Ingrédient payé %s",
	noCooker = "Un cuisinier est en service : commande-lui à la borne.", alreadyOnATerminal = "Tu es déjà sur cette borne.",
	purchasedItem = "%s acheté pour %s", cantSellOrderDistributor = "Un plat pris au distributeur ne se revend pas.",
	notCooker = "Réservé au Cuisinier.", disableDishes = "Fermer le service", enableDishes = "Ouvrir le service",
	finishDishesOrder = "Commande réussie à %s %% : +%s", permissionTerminal = "Les accès donnent le droit de changer\nles prix et les quantités",
	permissionScreen = "Les accès donnent le droit de\nprendre et de finir les commandes", terminalReward = "+%s pour la commande de ta borne",
	maxOrder = "Tu as déjà une commande en cours.", descLeftSwep = "Manger", descRightSwep = "Jeter",
	alreadyHaveSwep = "Tu as déjà ça en main.", youCannotDoThatHasCooker = "Pas en tant que cuisinier.",
	serviceOn = "Tu es en service", serviceOff = "Tu n'es pas en service", noIngredients = "Aucun ingrédient sur le burger",
	amountSteak = "Steak X%s", next = "Étape suivante", bun = "Pain du dessus", bun2 = "Pain du dessous",
	toolDesc = "Pose les objets de l'addon", toolLeft = "Clic gauche : poser l'objet", toolRight = "Clic droit : retirer l'objet visé",
	toolReload = "Recharger : changer d'objet",
}
local function ecoFastFood()
	if not istable(RFS) then return end
	RFS.Lang = "fr"
	if istable(RFS.Language) and istable(RFS.Language.fr) then
		for cle, texte in pairs(FF_FR) do RFS.Language.fr[cle] = texte end
	end

	if TEAM_CUISINIER then
		local nom = team.GetName(TEAM_CUISINIER)
		RFS.FastFoodJob = { [nom] = true }
		RFS.FastFoodJobDistributor = { [nom] = true }
	end


	RFS.AdminRank = { fondateur = true, superadmin = true }
	RFS.Mysql = false
	RFS.GiveHealth = false
	RFS.ServiceSystem = false
	RFS.MaxOrder = 1

	RFS.Currency = "$"
	if istable(RFS.Currencies) then
		RFS.Currencies["$"] = function(m)
			return (DarkRP and DarkRP.formatMoney) and DarkRP.formatMoney(tonumber(m) or 0) or (tostring(m) .. " $")
		end
	end
	if istable(RFS.PriceForCooker) then
		for cle, prix in pairs(FF_INGREDIENTS) do RFS.PriceForCooker[cle] = prix end
	end
	parOrdre(RFS.Missions, FF_MISSIONS)
	RFS.BasePriceWithoutIngredients = 1000
	if istable(RFS.MaxPrice) then
		for cle, prix in pairs(FF_BORNE) do RFS.MaxPrice[cle] = prix end
	end
	if istable(RFS.FoodPerModelBurger) then
		for modele in pairs(RFS.FoodPerModelBurger) do RFS.FoodPerModelBurger[modele] = 8 end
	end
	if istable(RFS.AmountFood) then
		for classe, points in pairs(FF_REPAS) do RFS.AmountFood[classe] = points end
		RFS.AmountFood.rfs_burger, RFS.AmountFood.rfs_hand_burger = 56, 56
	end
end
A.FastFoodRepas = FF_REPAS













local POIDS_WEED = 1
local WEED_SOUCHES = {
	["246224726"]  = { "OG Kush",     300, 1000, 1000, 5 },
	["052ddbd3bb"] = { "Lemon Kush",  450, 1000, 1000, 6 },
	["dc9e13b176"] = { "Purple Haze", 500, 2000, 1300, 6 },
	["18d12fa7f7"] = { "Icy Kush",    600, 2000, 1600, 6.5 },
	["587ccfc975"] = { "Dark Devil",  700, 2500, 1700, 8 },
}




local WEED_POTS = {
	["fsk48ffsf588"] = { "Pot simple", 500, 1, 1 },
	["7697hvhvbvhg"] = { "Pot automatique", 1500, 1, 1 },
	["dbab8a6f17"]   = { "Petit pot", 300, 1, 1 },
	["18bd29f248"]   = { "Sac de culture", 500, 1, 1 },
	["fd9e90ba2a"]   = { "Grand pot", 2500, 1.25, 1, true },
	["108f9d76a9"]   = { "Pot Valhalla", 3000, 1.3, 1, true },
	["e522a6e88d"]   = { "Pot en acier", 2500, 1, 1.25, true },
}
local WEED_LED = { fkf9848fhfg84 = true, fdbfskj459f = true, dkfk48548dhfd = true, ["498gj48fhs23"] = true }




local WEED_RETIRES = { zgo2_splicer = true }
local WEED_METIER = { zgo2_packer = true, zgo2_palette = true }

local function ecoWeed()
	local c = zgo2 and zgo2.config
	if not (c and istable(c.Plants)) then return end
	c.WeedPriceMultiplicator = POIDS_WEED
	for _, p in pairs(c.Plants) do
		local s = istable(p) and WEED_SOUCHES[tostring(p.uniqueid)]
		if s then
			p.name = s[1]
			p.grow = istable(p.grow) and p.grow or {}
			p.weed = istable(p.weed) and p.weed or {}
			p.sell = istable(p.sell) and p.sell or {}
			p.grow.time, p.grow.water, p.weed.amount, p.sell.value = s[2], s[3], s[4], s[5]

			p.jobs, p.ranks = {}, {}
		end
	end
	local vip = A.EnsembleVIP()
	for _, pot in pairs(istable(c.Pots) and c.Pots or {}) do
		local d = istable(pot) and WEED_POTS[tostring(pot.uniqueid)]
		if d then
			pot.name, pot.price, pot.boost_amount, pot.boost_time = d[1], d[2], d[3], d[4]
			pot.jobs, pot.ranks = {}, d[5] and table.Copy(vip) or {}
		end
	end
	for _, l in pairs(istable(c.Lamps) and c.Lamps or {}) do
		if istable(l) and WEED_LED[tostring(l.uniqueid)] then l.ranks = {} end
	end
	if istable(c.Seedbox) then c.Seedbox.Cost = 40 end
	if istable(c.NPC) and istable(c.NPC.QuickSell) then
		c.NPC.QuickSell.Rate, c.NPC.QuickSell.Amount, c.NPC.QuickSell.Cooldown = 100, 50000, 60
	end
	if istable(c.Marketplace) then
		if istable(c.Marketplace.Contracts) then c.Marketplace.Contracts.Enabled = false end
		if istable(c.Marketplace.Sell) then c.Marketplace.Sell.Min, c.Marketplace.Sell.Max = 90, 110 end
	end


	if istable(zclib) and istable(zclib.config) then

		zclib.config.Currency, zclib.config.CurrencyInvert = " $", true
		zclib.config.AdminRanks = { fondateur = true, superadmin = true }
	end





	if istable(zgo2.Shop) and isfunction(zgo2.Shop.Rebuild) and not zgo2.Shop.KavenRebuild then
		local origine = zgo2.Shop.Rebuild
		zgo2.Shop.KavenRebuild = origine
		zgo2.Shop.Rebuild = function(...)
			origine(...)
			for _, cat in pairs(istable(zgo2.Shop.List) and zgo2.Shop.List or {}) do
				if istable(cat) and istable(cat.items) then
					local garde = {}
					for _, it in ipairs(cat.items) do
						if not (istable(it) and WEED_RETIRES[it.class]) then
							if istable(it) and WEED_METIER[it.class] and TEAM_WEED then it.jobs = { [TEAM_WEED] = true } end
							garde[#garde + 1] = it
						end
					end
					cat.items = garde
				end
			end
		end
	end




	local meth = istable(zgo2.Cargo) and istable(zgo2.Cargo.List) and zgo2.Cargo.List.zmlab2_item_crate
	if istable(meth) then
		meth.CanSell = function() return false end
		meth.ContractCheck = function() return false end
	end
	if istable(zgo2.Shop) and isfunction(zgo2.Shop.Rebuild) then zgo2.Shop.Rebuild() end
end


hook.Add("zgo2_OnPlantConfigLoaded", "kaven_weed_economie", function() ecoWeed() end)
hook.Add("zgo2_OnPotConfigLoaded", "kaven_weed_economie", function() ecoWeed() end)


hook.Add("zgo2.Shop.OverwriteSpawnLimit", "kaven_weed_vip", function(ply, data, max)
	if not (istable(data) and data.class == "zgo2_pot") then return end
	local V = KAVEN.VIP
	if V and V.A and IsValid(ply) and V.A(ply, "farm") then return (tonumber(max) or 12) + 2 end
end)











local POIDS_VIN = 3
A.VigneModele = { cueillette = 2.5, fixe = 17, rendement = 0.75, bouteille = 750, cout = 150 }
local VINS = {
	{ "Vin rouge", 1950, 13 },
	{ "Vin blanc", 1850, 12 },
	{ "Vin rosé", 1750, 12 },
}


local GRAPPES = { "Merlot", "Pinot noir", "Cabernet", "Chardonnay", "Sauvignon", "Savagnin" }
A.VigneVins = VINS

local VIGNE_FR = {
	Yes = "Oui", No = "Non", Open = "Ouvrir", Close = "Fermer", Cancel = "Annuler", Equip = "Prendre", Inspect = "Regarder",
	Drag = "Glisser", Drop = "Poser", DropItem = "Poser %s", ItemDropped = "%s posé.", EquipItem = "Prendre %s",
	ItemEquipped = "%s en main.", Delete = "Supprimer", Destroy = "Jeter", DestroyItem = "Jeter %s ?", Exit = "Quitter",
	GrapeBucket = "Seau à raisin", Crate = "Caisse", Press = "Pressoir", Tank = "Cuve", Barrel = "Tonneau",
	Bottle = "Bouteille", Unit = "Unité", ContainsItems = "%s objets dedans", Empty = "Vide",
	ThisItemIsEmpty = "Rien dedans (%s).", BucketAlreadyEquipped = "Tu as déjà un seau en main.",
	EnableStackDrag = "Verser toutes les grappes d'un coup", DisableStackDrag = "Verser une grappe à la fois",
	Harvest = "Cueillir", Harvesting = "Cueillette", NotEnoughMoney = "Pas assez d'argent.",
	NotEnoughBucketSpace = "Ton seau est plein.", NotEnoughPressSpace = "Le pressoir est plein.",
	RestrictedByTeam = "Réservé au Vigneron.", SpawnLimitReached = "Tu ne peux plus acheter de %s.",
	PartialPurchase = "%s %s acheté(s) : limite atteinte.", GrapePickedUp = "Grappe de %s cueillie.",
	GrapeDestroyed = "Grappe(s) de %s jetée(s).", GrapeTransfered = "Une grappe de %s versée dans le pressoir.",
	GrapeTransferedAll = "Toutes tes grappes de %s versées dans le pressoir.", DestroyOne = "En jeter une",
	DestroyAll = "Tout jeter", DestroyGrapes = "Jeter les grappes de %s ?", DestroySelected = "Jeter la grappe choisie",
	DestroyedAmountItem = "Tu as jeté %s %s.",
	CantMixGrapes = "Pas de %s dans un pressoir qui contient déjà du %s : un cépage par pressée.",
	NPCName = "Négociant", ShopTitle = "Négociant en vins", ShopSubtitle = "Il rachète ton vin en bouteille.",
	NoSellableEntities = "Pose tes casiers ou tes bouteilles pleines à côté du %s.", ResellTools = "Revendre le matériel",
	Resale = "Revente", ToolsResoldFor = "Matériel revendu %s.", NothingToSell = "Tu n'as rien à vendre.",
	SellWine = "Vendre le vin (%s)", VisitShop = "Voir le magasin", Total = "Total", Buy = "Acheter",
	AreYouSure = "Tu es sûr ?", ItemsWillBeDestroyed = "Ce que tu as acheté avant sera détruit.",
	ThisWillCost = "Ça te coûtera %s.", EmptyCart = "Ton panier est vide.", ToolsBought = "Matériel acheté %s.",
	WineSold = "Vin vendu %s.", DonatorBonus = "", DrankWine = "Tu as bu du %s.", Fermentation = "Fermentation",
	SealBarrel = "Sceller le tonneau et lancer la fermentation ?", SealedBarrel = "Ce tonneau est scellé.",
	BarrelReady = "Prêt : vide-le dans la cuve", CloseValve = "Fermer la vanne", OpenValve = "Ouvrir la vanne",
	PurgeTank = "Vider la cuve", UpToGramsLost = "Jusqu'à %s perdus", TimeLeft = "Encore %s", Raw = "À presser",
	Process = "Presser", Processed = "Pressé", Bottles = "Bouteilles", Lost = "Perdu", Value = "Valeur",
	EntEditor = "Éditeur des vignes", Update = "Mettre à jour", Angle = "Angle", Position = "Position", Variety = "Cépage",
	AddedToMap = "posé sur", UpdatedOnMap = "mis à jour sur", RemovedOnMap = "retiré de", AreaObstructed = "Place prise par « %s ».",
	PhaseGrowth = "Pousse", PhaseHarvest = "À cueillir", PhaseRest = "Repos", LeaderboardTitle = "MEILLEURS VIGNERONS",
}

local function ecoVigne()
	local W = Winemaking
	if not (istable(W) and istable(W.Cfg)) then return end
	local c = W.Cfg

	if TEAM_VIGNERON then c.AllowedTeams = { [team.GetName(TEAM_VIGNERON)] = true } end

	c.AdminRanks = { fondateur = true, superadmin = true }

	c.DonatorRewards = {}


	c.EnableNPCShop, c.AllowItemResale, c.ItemResalePercentage = false, false, 0
	for _, it in pairs(istable(W.Item) and W.Item or {}) do if istable(it) then it.price = 0 end end


	c.AddedXP = 0


	c.PressProcessSpeed, c.TankProcessSpeed, c.FermentationTime = 500, 500, 60

	c.DrunkCam, c.HungerPerBottle, c.ThirstPerBottle = false, 0, 0
	c.NPCModel = "models/humans/group02/male_08.mdl"
	for i, v in ipairs(VINS) do
		local w = istable(W.WineVariety) and W.WineVariety[i]
		if istable(w) then w.name, w.sellPrice, w.alcoholVol = v[1], math.floor((v[2] - A.VigneModele.cout) * POIDS_VIN + A.VigneModele.cout), v[3] end
	end
	for i, nom in ipairs(GRAPPES) do
		local g = istable(W.GrapeVariety) and W.GrapeVariety[i]
		if istable(g) then g.name, g.fruitMinAmount, g.fruitMaxAmount = nom, 3, 8 end
	end

	W.Lang = istable(W.Lang) and W.Lang or {}
	for cle, texte in pairs(VIGNE_FR) do W.Lang[cle] = texte end
end

function A.Economie()
	ecoBitcoin()
	ecoAlcool()
	ecoPetrole()
	ecoMine()
	ecoMeth()
	ecoSmoothies()
	ecoDechets()
	ecoFastFood()
	ecoWeed()
	ecoVigne()
end






































local BIJOUX = {
	["models/sterling/ajr_stand_watch.mdl"]    = { "Montre",          16000, 1 },
	["models/sterling/ajr_stand_necklace.mdl"] = { "Collier",         24000, 2 },
	["models/sterling/ajr_ringbox.mdl"]        = { "Écrin de bagues", 36000, 3 },
}




function A.Braquages(apres)
	local gangs, police = A.Gangs(), A.Police()
	local policeMin = KAVEN.Braquages and KAVEN.Braquages.PoliceMin or 2

	if AdvancedRobbery and AdvancedRobbery.Config then
		local cfg = AdvancedRobbery.Config



		local noms = {}
		for _, g in ipairs(gangs) do noms[#noms + 1] = team.GetName(g) end
		cfg.IsRobberyLimitedToRobbers = true
		cfg.RobberTeams = noms
		cfg.isCPPolice = true
		cfg.OtherPoliceTeams = {}
		cfg.NPC_Model = "models/odessa.mdl"
		cfg.PercentageEarnedByPolice = 10
		cfg.TimeNPCWait = 180
		cfg.TimeBetween2CallNPC = 300
		cfg.TimeToResetEverything = 360


		cfg.TimeBetween2Robbery = 600
		cfg.TimeBrokenAlarmAdvert = 60
		cfg.NumberPoliceMin = policeMin
		cfg.TimeWanted = 300
	end

	if Jewelry_Robbery and Jewelry_Robbery.Config then
		local cfg = Jewelry_Robbery.Config
		cfg.Language = "fr"
		cfg.HealthGlass, cfg.HealthAlarm = 100, 1
		cfg.ListJewelry = {}
		for modele, b in pairs(BIJOUX) do
			cfg.ListJewelry[modele] = { name = b[1], model = modele, price_blackmarket = b[2], weight = b[3], scale = 1 }
		end
	end

	if SERVER and apres and AdvancedRobbery and AdvancedRobbery.SaveConfiguration then
		AdvancedRobbery:SaveConfiguration()
		if Jewelry_Robbery and Jewelry_Robbery.Config then
			AdvancedRobbery:SaveConfiguration(0, Jewelry_Robbery.Config)
			AdvancedRobbery:BroadcastConfig(0)
		end
	end



	if UBS_GLOBAL and UBS_GLOBAL.Cfg then
		local cfg = UBS_GLOBAL.Cfg
		cfg.ConveyorTeams = ensemble(equipes(TEAM_BRINKS))
		cfg.CopsTeams = ensemble(police)
		cfg.RaiderTeams = ensemble(gangs)
		cfg.DonatorRanks = A.EnsembleVIP()
		cfg.RaidMinimumCops = policeMin



		cfg.MissionReward = 16
		cfg.DonatorReward = 20





		cfg.VehicleSpawnPoints = { { Vector(-6464, 5760, 10), Angle(0, 90, 0) } }
	end
end



function A.ApresDemarrage()


	A.Passages = (A.Passages or 0) + 1
	local gangs, police = A.Gangs(), A.Police()











	A.HorsSac = {



		prefixes = { "zmlab2_", "zrms_", "zrush_", "zyb_", "zfs_", "rfs_", "ztm_", "oneprint", "custom_", "ubs_",
			"jewelryrobbery_", "advancedrobbery_", "rcd_", "bodyman_", "kidnapped_", "mocap_", "kvn_police_", "kvn_fx_presse", "zgo2_",
			"wms_" },
		classes = { lua_run = true, fadmin_motd = true, kvn_sac_banque = true },
	}








	A.SacToujours = { zmlab2_item_crate = true, zgo2_jar = true }




	A.SacSiens = { ztm_trashbag = true, wms_bucket = true, wms_container = true }
	local function horsSac(classe)
		if A.SacToujours[classe] or A.SacSiens[classe] then return false end
		if A.HorsSac.classes[classe] then return true end
		for _, p in ipairs(A.HorsSac.prefixes) do
			if string.StartWith(classe, p) then return true end
		end
		return false
	end
	local noire = GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.PocketBlacklist
	if noire then
		for classe in pairs(scripted_ents.GetList()) do
			if horsSac(classe) then noire[classe] = true end
		end

		for classe in pairs(A.SacToujours) do noire[classe] = nil end
		for classe in pairs(A.SacSiens) do noire[classe] = nil end
	end


	if KvnInv and KvnInv.ClasseAutorisee and not KvnInv.KavenHorsSac then
		KvnInv.KavenHorsSac = true
		local origine = KvnInv.ClasseAutorisee
		KvnInv.ClasseAutorisee = function(classe, ...)

			if isstring(classe) and (A.SacToujours[classe] or A.SacSiens[classe]) then return true end
			if isstring(classe) and horsSac(classe) then return false end
			return origine(classe, ...)
		end
	end





	if SERVER then
		local crochets = hook.GetTable().canPocket or {}
		local actuel = crochets.defaultRestrictions
		if isfunction(actuel) and actuel ~= A.MethSacEnveloppe then
			A.MethSacOrigine = actuel
			A.MethSacEnveloppe = function(ply, ent, ...)
				if IsValid(ent) and A.SacToujours[ent:GetClass()] and IsValid(ply) and ply:Alive()
					and not IsValid(ent:GetParent()) and not constraint.HasConstraints(ent) and not ent:IsPlayerHolding() then
					return true
				end
				return A.MethSacOrigine(ply, ent, ...)
			end
			hook.Add("canPocket", "defaultRestrictions", A.MethSacEnveloppe)
		end
	end



	if zmlab2 and zmlab2.config and zmlab2.config.Police then
		remplir(zmlab2.config.Police.Jobs, ensemble(police))
	end


	if zmlab2 and zmlab2.config and zmlab2.config.Lockpick then
		zmlab2.config.Lockpick.Wanted_msg = "Crochetage d'une tente de labo"
	end




	if ztm and ztm.config and TEAM_EBOUEUR then
		ztm.config.Jobs = { [TEAM_EBOUEUR] = true }
	end



	if zrmine and zrmine.config then
		local vendeurs = equipes(TEAM_MINEUR)
		for _, g in ipairs(gangs) do vendeurs[#vendeurs + 1] = g end
		zrmine.config.Jobs = ensemble(vendeurs)
		if zrmine.config.MetalBar_Stealing then zrmine.config.MetalBar_Stealing.Jobs = ensemble(gangs) end
	end






	if zgo2 and zgo2.config and istable(zgo2.config.NPC) then
		local vendeurs = equipes(TEAM_WEED)
		for _, g in ipairs(gangs) do vendeurs[#vendeurs + 1] = g end
		zgo2.config.NPC.jobs = istable(zgo2.config.NPC.jobs) and zgo2.config.NPC.jobs or {}
		remplir(zgo2.config.NPC.jobs, ensemble(vendeurs))
	end
	if zclib and zclib.config then
		if istable(zclib.config.Police) then
			zclib.config.Police.Jobs = istable(zclib.config.Police.Jobs) and zclib.config.Police.Jobs or {}
			remplir(zclib.config.Police.Jobs, ensemble(police))
		end
		if TEAM_STAFF and istable(zclib.config.CleanUp) then
			zclib.config.CleanUp.SkipOnTeamChange = istable(zclib.config.CleanUp.SkipOnTeamChange) and zclib.config.CleanUp.SkipOnTeamChange or {}
			remplir(zclib.config.CleanUp.SkipOnTeamChange, { [TEAM_STAFF] = true })
		end
	end
	if SERVER and A.WeedSaisie then A.WeedSaisie() end













	local ess = CUSTOM_ADDONS and CUSTOM_ADDONS.CONFIG and CUSTOM_ADDONS.CONFIG.ENTS
	if ess then
		local noms = {}
		for _, g in ipairs(gangs) do noms[#noms + 1] = team.GetName(g) end
		if ess.BankVault then
			ess.BankVault.RobbableTeams = table.Copy(noms)
			ess.BankVault.StartingAmount, ess.BankVault.Increase, ess.BankVault.MaxAmount = 400000, 0, 400000
			ess.BankVault.IncreaseTime = 60
			ess.BankVault.RobTime = 90



			ess.BankVault.MaxDistance = 1e9




			ess.BankVault.TimeBetweenRobberies = 1800
		end
		if ess.DepositBoxes then
			ess.DepositBoxes.RobbableTeams = table.Copy(noms)
			ess.DepositBoxes.MoneyReward = 40000
			ess.DepositBoxes.RobTime = 60
			ess.DepositBoxes.MaxDistance = 1e9
			ess.DepositBoxes.TimeBetweenRobberies = 600
		end
	end



	if POLICE_LEVELING and POLICE_LEVELING.CONFIG then
		local cfg = POLICE_LEVELING.CONFIG





		cfg.AllowedTeams = {}




		if cfg.Armory then
			cfg.Armory.RobberyTeams = gangs
			cfg.Armory.MoneyReward, cfg.Armory.WeaponRewardAmount = 0, 3
			cfg.Armory.ExperienceReward = 0
			cfg.Armory.Cooldown = 600
		end






		cfg.Weapons = {
			{ Name = "Fusil à pompe Nova", Weapon = "arc9_go_nova", Model = "models/weapons/w_shot_m3super90.mdl", Level = 2 },
			{ Name = "Fusil d'assaut M4A4", Weapon = "arc9_go_m4a4", Model = "models/weapons/w_rif_m4a1.mdl", Level = 5 },
		}
		cfg.Ammo = {
			{ Name = "Balles de pistolet", AmmoType = "pistol", Amount = 26, MaxAmount = 78, Model = "models/Items/BoxSRounds.mdl", Level = 1 },
			{ Name = "Balles de mitraillette", AmmoType = "smg1", Amount = 50, MaxAmount = 150, Model = "models/Items/BoxMRounds.mdl", Level = 1 },
			{ Name = "Cartouches", AmmoType = "buckshot", Amount = 16, MaxAmount = 48, Model = "models/Items/BoxBuckshot.mdl", Level = 2 },
			{ Name = "Balles de fusil", AmmoType = "ar2", Amount = 60, MaxAmount = 180, Model = "models/Items/combine_rifle_cartridge01.mdl", Level = 5 },
		}
		cfg.Gear = {
			{ Name = "Gilet léger", Amount = 50, Model = "models/combine_vests/bluevest.mdl", Level = 1 },
			{ Name = "Gilet pare-balles", Amount = 100, Model = "models/combine_vests/obseletevest.mdl", Level = 4 },
		}
	end


	if SERVER and AWarn and AWarn.Options and AWarn.Options.awarn_server_language then
		AWarn.Options.awarn_server_language.value = "FR"
	end





	if SERVER and AWarn and AWarn.Options then
		for _, nom in ipairs({ "awarn_joinmessageadmin", "awarn_joinmessageclient" }) do
			if AWarn.Options[nom] then AWarn.Options[nom].value = false end
		end
	end
	if AWarn and AWarn.Localization and AWarn.Localization.AddDefinition then
		AWarn.Localization:AddDefinition("FR", "joinmessage5", "Joueur connecté avec des avertissements en cours : ")
		AWarn.Localization:AddDefinition("FR", "customcommand", "Commande personnalisée")
		AWarn.Localization:AddDefinition("FR", "customcommandplaceholder", "Remplacements -- %n : nom du joueur, %s : SteamID, %i : SteamID64")
	end




	for _, munition in pairs(GAMEMODE and GAMEMODE.AmmoTypes or {}) do
		if munition.ammoType == "stungun" then

			if not munition.KvnPrixDouble and isnumber(munition.price) then
				munition.price, munition.KvnPrixDouble = munition.price * 2, true
			end
			munition.name = "Cartouches de taser"
			munition.category = "Munitions"
			munition.allowed = equipes(TEAM_COMMISSAIRE, TEAM_GIPN, TEAM_COLONEL_GIGN, TEAM_POLICE, TEAM_PSIG, TEAM_GARDE)
		end
	end
	if CLIENT then language.Add("stungun_ammo", "Cartouches de taser") end



	if SERVER then hook.Remove("PlayerInitialSpawn", "CinematicCameraSpawnAndSay") end

	A.OnePrint()
	A.AuChargement()
	A.Economie()
	A.Braquages(true)
end









if SERVER then
	hook.Add("onPocketItemDropped", "kaven_addons_sac", function(ply, ent)
		if not (IsValid(ply) and IsValid(ent)) then return end
		local classe = ent:GetClass()
		if zmlab2 and zmlab2.Player and zmlab2.Player.SetOwner and string.StartWith(classe, "zmlab2_") then
			zmlab2.Player.SetOwner(ent, ply)
		elseif classe == "ztm_trashbag" and ztm and ztm.f and ztm.f.SetOwner then
			ztm.f.SetOwner(ent, ply)
		elseif string.StartWith(classe, "zgo2_") and zclib and zclib.Player and zclib.Player.SetOwner then

			zclib.Player.SetOwner(ent, ply)
		end
	end)
end





local WEED_SAISIE = { zgo2_jar = true, zgo2_weedbranch = true, zgo2_baggy = true, zgo2_weedblock = true }
local function valeurWeed(e)
	local c, P = e:GetClass(), zgo2.Plant
	if c == "zgo2_jar" or c == "zgo2_baggy" then return P.GetSellValue(e:GetWeedID()) * (e:GetWeedAmount() or 0) end
	if c == "zgo2_weedbranch" then return P.GetSellValue(e:GetPlantID()) * (tonumber(e.WeedAmount) or 0) end
	if c == "zgo2_weedblock" then
		local g = zgo2.config.Packer and tonumber(zgo2.config.Packer.Capacity) or 0
		return P.GetSellValue(e:GetWeedID()) * g
	end
	return 0
end
if SERVER then
	function A.WeedSaisie()
		local D = zgo2 and zgo2.Destruction
		if not (D and isfunction(D.OnDamaged) and zgo2.Plant and zgo2.Plant.GetSellValue) or D.KavenSaisie then return end
		D.KavenSaisie = true
		local origine = D.OnDamaged
		D.OnDamaged = function(ent, dmg)
			local valeur = 0
			if IsValid(ent) and WEED_SAISIE[ent:GetClass()] and not ent.KavenSaisi and not ent.Destroyed then
				local ok, v = pcall(valeurWeed, ent)
				valeur = ok and tonumber(v) or 0
			end
			origine(ent, dmg)
			if valeur <= 0 or ent.KavenSaisi or not (IsValid(ent) and ent.Destroyed) then return end
			ent.KavenSaisi = true
			local flic = dmg:GetAttacker()
			if not (IsValid(flic) and flic:IsPlayer() and flic:Alive()) then return end
			local jobs = zclib and zclib.config and zclib.config.Police and zclib.config.Police.Jobs
			if not (istable(jobs) and jobs[flic:Team()]) then return end
			local part = math.floor(valeur * 0.5)
			if part <= 0 then return end
			local L = KAVEN.Ledger
			if L and L.Motifs then
				L.Motifs.police = L.Motifs.police or { sens = "+", texte = "prime de la police" }
				L.Motif("police")
			end
			flic:addMoney(part)
			if L then L.MotifAttendu = nil end
			DarkRP.notify(flic, 0, 4, "Saisie de weed : +" .. DarkRP.formatMoney(part))
		end
	end
end









if SERVER and KvnPerso and KvnPerso.Config then
	KvnPerso.Config.BloquerVestiaire = false
end













A.KCEchecs = {
	gen_fraude_proposee = { option = 1, txt = "Ta banque bloque les dépôts avant que tu touches un centime. Un dossier s'ouvre quelque part." },
	lieu_entrepot_conteneur = { option = 2, txt = "Le client ne paie jamais la prime. Trois jours plus tard, une voiture banalisée se gare devant tes quais." },
	lieu_casino_blanchiment = { option = 1, txt = "Le chèque part, sans la commission promise. Deux semaines plus tard, la brigade financière demande à te voir." },
}






A.KCStockDiviseur = 1.5

function A.KavenCapital()
	local KC = KavenCapital
	if not (KC and KC.Config) then return end
	KC.Config.CoutNiveaux = { 0.175, 0.35, 0.525, 0.7 }
	KC.Config.CoutSpeciale = 0.525
	if not (SERVER and KC.Evenements) then return end
	if isfunction(KC.RemiseMarchandise) and KC.RemiseMarchandise ~= A.KCRemiseEnveloppe then
		local origine = KC.RemiseMarchandise
		A.KCRemiseEnveloppe = function(affaire, d)
			return 1 - (1 - origine(affaire, d)) / A.KCStockDiviseur
		end
		KC.RemiseMarchandise = A.KCRemiseEnveloppe
	end




	hook.Remove("lockdownStarted", "KavenCapital_CouvreFeu")
	hook.Remove("lockdownEnded", "KavenCapital_CouvreFeu")
	local monde = KC.Monde
	if monde and istable(monde.news) then
		for i = #monde.news, 1, -1 do
			if monde.news[i].id == "couvre_feu" then table.remove(monde.news, i) end
		end
		monde.couvreFeu = false
	end
	for id, r in pairs(A.KCEchecs) do
		local ev = KC.Evenements[id]
		local o = ev and ev.options and ev.options[r.option]
		if o and istable(o.ko) and istable(o.ko.e) then
			o.ko.e.caisse = nil
			o.ko.txt = r.txt
		end
	end
end







A.RingIntervalle = 0

function A.Ring()
	local C = KvnCombat and KvnCombat.Config
	if not C then return end
	local ancien = tonumber(C.Intervalle) or A.RingIntervalle
	if ancien == A.RingIntervalle then return end
	C.Intervalle = A.RingIntervalle
	if SERVER and (KvnCombat.Prochain or 0) > 0 then
		KvnCombat.Prochain = KvnCombat.Prochain - (ancien - A.RingIntervalle)
	end
end

A.KavenCapital()
A.Ring()
hook.Add("InitPostEntity", "kaven_addons_kc_ring", function()
	timer.Simple(1, function() A.KavenCapital() A.Ring() end)
end)
hook.Add("OnReloaded", "kaven_addons_kc_ring", function() A.KavenCapital() A.Ring() end)








A.ScaleMax = 15
function A.SamScale()
	local cmd = sam and sam.command and isfunction(sam.command.get_command) and sam.command.get_command("scale")
	if not cmd or not istable(cmd.args) then return false end
	for _, a in ipairs(cmd.args) do
		if a.name == "number" then a.max = A.ScaleMax end
	end
	return true
end
A.SamScale()
hook.Add("InitPostEntity", "kaven_addons_sam_scale", function() A.SamScale() end)
hook.Add("OnReloaded", "kaven_addons_sam_scale", function() A.SamScale() end)



















if SERVER then
	A.MotifsGrandLivre = {
		banque_depot   = { sens = "=", texte = "depot au distributeur : de la poche vers la banque" },
		banque_retrait = { sens = "=", texte = "retrait au distributeur : de la banque vers la poche" },
		voiture        = { sens = "=", texte = "concessionnaire : achat, personnalisation, location, revente d'une voiture" },
		propriete      = { sens = "=", texte = "achat ou revente d'une propriete (portes de DarkRP)" },
	}
	A.EnveloppesMotifs = A.EnveloppesMotifs or setmetatable({}, { __mode = "k" })

	local function rendre(L, motif, ok, ...)
		if L.MotifAttendu == motif then L.MotifAttendu = nil end
		if not ok then error((...), 0) end
		return ...
	end


	local function avecMotif(motif, f, ...)
		local L = KAVEN.Ledger
		if not (L and isfunction(L.Motif) and L.Motifs and L.Motifs[motif]) then return f(...) end
		L.Motif(motif)
		return rendre(L, motif, pcall(f, ...))
	end

	local function marquer(f)
		A.EnveloppesMotifs[f] = true
		return f
	end



	function A.RCDDernierMontant(ply)
		local m = IsValid(ply) and ply.kvnRCDMouvement
		if m and m[2] == engine.TickCount() then return m[1] end
	end

	function A.PoserMotifs()
		local L = KAVEN.Ledger
		if not (L and L.Motifs) then return 0 end
		for cle, def in pairs(A.MotifsGrandLivre) do
			if L.Motifs[cle] == nil then L.Motifs[cle] = def end
		end
		local n = 0
		local cfg = SlownLS and SlownLS.ATM and SlownLS.ATM.Config
		local ajouter = cfg and cfg.AddMoney
		if isfunction(ajouter) and not A.EnveloppesMotifs[ajouter] then
			cfg.AddMoney = marquer(function(ply, montant, ...)
				return avecMotif((tonumber(montant) or 0) < 0 and "banque_depot" or "banque_retrait", ajouter, ply, montant, ...)
			end)
			n = n + 1
		end
		local meta = FindMetaTable("Player")
		local rcd = meta and meta.RCDAddMoney
		if isfunction(rcd) and not A.EnveloppesMotifs[rcd] then
			meta.RCDAddMoney = marquer(function(ply, prix, ...)
				if IsValid(ply) then ply.kvnRCDMouvement = { tonumber(prix) or 0, engine.TickCount() } end
				return avecMotif("voiture", rcd, ply, prix, ...)
			end)
			n = n + 1
		end
		for _, nom in ipairs({ "toggleown", "unownalldoors" }) do
			local c = DarkRP and DarkRP.getChatCommand and DarkRP.getChatCommand(nom)
			local cb = c and c.callback
			if isfunction(cb) and not A.EnveloppesMotifs[cb] then
				c.callback = marquer(function(ply, ...) return avecMotif("propriete", cb, ply, ...) end)
				n = n + 1
			end
		end
		return n
	end

	A.PoserMotifs()
	hook.Add("InitPostEntity", "kaven_addons_motifs", function() timer.Simple(2, function() A.PoserMotifs() end) end)
	hook.Add("OnReloaded", "kaven_addons_motifs", function() A.PoserMotifs() end)
end

A.AuChargement()
hook.Add("InitPostEntity", "kaven_addons", function()
	timer.Simple(1, A.ApresDemarrage)
end)
hook.Add("OnReloaded", "kaven_addons", function() A.ApresDemarrage() end)

if SERVER then return end




if BODYMAN then
	BODYMAN.French = true
	BODYMAN.ClosetName_Fr = "Vestiaire"
	BODYMAN.ClosetHelpText_Fr = "Appuie sur [E] pour changer\nd'apparence."
	if istable(BODYMAN.strings_fr) then
		BODYMAN.strings_fr.Playermodels = "Tenues"
		BODYMAN.strings_fr.Skins = "Skins"
		BODYMAN.strings_fr.Bodygroups = "Accessoires"
		BODYMAN.strings_fr.Remove_All = "Retirer tous les"
	end
	if BODYMAN.UseFrench then BODYMAN:UseFrench() end
end




local function smoothiesIngredients()
	local bar = scripted_ents.GetStored("zfs_shop")
	local t = bar and bar.t
	if not (t and isfunction(t.ui_ProductConfirmation)) or t.KavenIngredients then return end
	local origine = t.ui_ProductConfirmation
	t.ui_ProductConfirmation = function(self, ...)
		if self.StoredFruits == nil then self.StoredFruits = {} end
		return origine(self, ...)
	end
	t.KavenIngredients = true
end
smoothiesIngredients()



local VIGNE_BULLES = { Drink = "Boire" }
local function vigneBulles()

	hook.Remove("OnPlayerChat", "TLib_OnPlayerChat")
	if not (istable(TLib) and isfunction(TLib.KeyTooltip)) or TLib.KavenBulles then return end
	local origine = TLib.KeyTooltip
	TLib.KavenBulles = origine
	TLib.KeyTooltip = function(self, touche, texte, ...)
		return origine(self, touche, VIGNE_BULLES[texte] or texte, ...)
	end
end
vigneBulles()

hook.Add("InitPostEntity", "kaven_addons_client", function()
	smoothiesIngredients()
	vigneBulles()
	timer.Simple(0, function()
		local ply = LocalPlayer()


		if AWarn and IsValid(ply) then AWarn.SelectedLanguage = ply:GetPData("awarn3_lang", "FR") end





		local prone = GetConVar("prone_bindkey_enabled")
		if prone and cookie.GetString("kaven_prone_coupe", "") == "" then
			RunConsoleCommand("prone_bindkey_enabled", "0")
			cookie.Set("kaven_prone_coupe", "1")
		end





		if zrush then
			net.Receive("zrush_CloseFuelSplitUI_net", function(bits)
				local index = bits >= 32 and net.ReadFloat() or nil
				local moi = LocalPlayer()
				if index ~= nil and index ~= moi.zrush_BarrelIndex then return end
				if not (IsValid(zrush_BarrelMenu_panel) and zrush_BarrelMenu_panel:IsVisible()) then return end
				zrush_BarrelMenu_panel:SetVisible(false)
				net.Start("zrush_FuelSplitUIGotClosed_net")
				net.WriteFloat(moi.zrush_BarrelIndex or 0)
				net.SendToServer()
			end)
		end
	end)
end)

