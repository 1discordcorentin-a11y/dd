-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
























































































local function salaire(parHeure)
	local cfg = (GAMEMODE or GM).Config or {}
	return math.floor(parHeure * (cfg.paydelay or 160) / 3600 + 0.5)
end



local function suite(prefixe, premiers, derniers, sexe)
	local t = {}
	for i = premiers, derniers do
		t[#t + 1] = string.format("models/player/%s/%s_%02d.mdl", prefixe, sexe, i)
	end
	return t
end

local function joindre(...)
	local t = {}
	for _, liste in ipairs({ ... }) do
		for _, m in ipairs(liste) do t[#t + 1] = m end
	end
	return t
end




local CITOYENS = suite("group01", 1, 9, "male")












local CIVILS = {
	"models/smalls_civilians/pack2/male/baseballtee/male_01_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_05_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_09_baseballtee_pm.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_06_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_08_flannel_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_02_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_05_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_07_jacketopen_pm.mdl",
	"models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_03_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_06_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_09_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_01_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_04_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_06_leather_jacket_pm.mdl",
}








local CIVILES = {
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl",
}


local function civils(...)
	local t = {}
	for _, p in ipairs({ ... }) do
		local motif = "/" .. p[1] .. "/male_" .. string.format("%02d", p[2]) .. "_"
		for _, m in ipairs(CIVILS) do
			if string.find(m, motif, 1, true) then t[#t + 1] = m break end
		end
	end
	return t
end
















local GENDARMES = {
	"models/player/eliot/gendmod_01.mdl",
	"models/player/eliot/gendmod_02.mdl",
	"models/player/eliot/gendmod_03.mdl",
}

local MEDECINS = suite("group03m", 1, 9, "male")

local OUVRIERS = {
	"models/player/group02/male_02.mdl", "models/player/group02/male_04.mdl",
	"models/player/group02/male_06.mdl", "models/player/group02/male_08.mdl",
}
















local function skin(atelier, repli)
	local trouves = {}
	for _, m in ipairs(atelier) do
		if util.IsValidModel(m) then trouves[#trouves + 1] = m end
	end
	if #trouves > 0 then return trouves end
	return repli
end






local SKINS = {


	TEAM_CITIZEN = joindre(CIVILS, CIVILES),

	TEAM_DEPANNEUR = {
		"models/player/mechanic.mdl",
	},






	TEAM_GUN = {
		"models/player/suits/group1/male_07_open_tie.mdl",
		"models/player/suits/group2/male_08_open.mdl",
	},

	TEAM_JOURNALISTE = joindre(civils({ "jacket_open", 2 }, { "flannel", 6 }, { "leatherjacket", 4 }), CIVILES),


	TEAM_ORGANISATEUR = {
		"models/player/suits/group3/male_09_shirt.mdl",
		"models/player/suits/group1/male_04_shirt.mdl",
		"models/player/suits/group2/male_06_shirt.mdl",
	},

	TEAM_ENTREPRENEUR = {
		"models/player/suits/group1/male_01_open_tie.mdl",
		"models/player/suits/group2/male_02_open_tie.mdl",
		"models/player/suits/group3/male_03_open.mdl",
	},

	TEAM_CASINO = {
		"models/player/tuxmale_01player.mdl",
		"models/player/tuxmale_02player.mdl",
		"models/player/tuxmale_03player.mdl",
		"models/player/tuxmale_04player.mdl",
		"models/player/tuxmale_05player.mdl",
		"models/player/tuxmale_06player.mdl",
		"models/player/tuxmale_07player.mdl",
		"models/player/tuxmale_08player.mdl",
		"models/player/tuxmale_09player.mdl",
	},

	TEAM_ALCOOL = joindre(civils({ "flannel", 2 }, { "baseballtee", 5 }, { "hoodie_sweatpants", 8 }), CIVILES),



	TEAM_SMOOTHIE = {
		"models/fearless/chef1.mdl",
	},

	TEAM_CUISINIER = {
		"models/fearless/chef1.mdl",
	},

	TEAM_MINEUR = {
		"models/cultist/miner_m.mdl",
	},

	TEAM_TRESOR = {
		"models/player/indiana_jones.mdl",
	},

	TEAM_POLICE = GENDARMES,

	TEAM_SECURITE = {
		"models/player/guard_pack/guard_01.mdl",
		"models/player/guard_pack/guard_02.mdl",
		"models/player/guard_pack/guard_03.mdl",
		"models/player/guard_pack/guard_04.mdl",
		"models/player/guard_pack/guard_05.mdl",
		"models/player/guard_pack/guard_06.mdl",
		"models/player/guard_pack/guard_07.mdl",
		"models/player/guard_pack/guard_08.mdl",
		"models/player/guard_pack/guard_09.mdl",
	},

	TEAM_BRINKS = {
		"models/brinks/security/guard_brinks_1.mdl",
		"models/brinks/security/guard_brinks_2.mdl",
		"models/brinks/security/guard_brinks_3.mdl",
		"models/brinks/security/guard_brinks_4.mdl",
		"models/brinks/security/guard_brinks_5.mdl",
		"models/brinks/security/guard_brinks_6.mdl",
		"models/brinks/security/guard_brinks_7.mdl",
		"models/brinks/security/guard_brinks_8.mdl",
		"models/brinks/security/guard_brinks_9.mdl",
	},

	TEAM_CHASSEUR = {
		"models/player/john_marston.mdl",
	},



	TEAM_MEDIC = {
		"models/player/paramed/m_pmd_1.mdl",
		"models/player/paramed/m_pmd_2.mdl",
		"models/player/paramed/m_pmd_3.mdl",
		"models/player/paramed/m_pmd_4.mdl",
		"models/player/paramed/m_pmd_5.mdl",
		"models/player/paramed/m_pmd_6.mdl",
		"models/player/paramed/m_pmd_7.mdl",
		"models/player/paramed/m_pmd_8.mdl",
		"models/player/paramed/m_pmd_9.mdl",
	},



	TEAM_POMPIER = {
		"models/pompiers_aalderson/male_01.mdl", "models/pompiers_aalderson/male_02.mdl",
		"models/pompiers_aalderson/male_03.mdl", "models/pompiers_aalderson/male_04.mdl",
		"models/pompiers_aalderson/male_05.mdl", "models/pompiers_aalderson/male_06.mdl",
		"models/pompiers_aalderson/male_07.mdl", "models/pompiers_aalderson/male_08.mdl",
		"models/pompiers_aalderson/male_09.mdl",
	},


	TEAM_BUS = {
		"models/worker/garbage_01.mdl",
		"models/worker/garbage_02.mdl",
		"models/worker/garbage_03.mdl",
		"models/worker/garbage_04.mdl",
		"models/worker/garbage_05.mdl",
		"models/worker/garbage_06.mdl",
		"models/worker/garbage_07.mdl",
		"models/worker/garbage_08.mdl",
		"models/worker/garbage_10.mdl",
		"models/worker/garbage_11.mdl",
	},



	TEAM_MAYOR = {
		"models/suits/male_01_mayor.mdl", "models/suits/male_02_mayor.mdl", "models/suits/male_03_mayor.mdl",
		"models/suits/male_04_mayor.mdl", "models/suits/male_05_mayor.mdl", "models/suits/male_06_mayor.mdl",
		"models/suits/male_07_mayor.mdl", "models/suits/male_08_mayor.mdl", "models/suits/male_09_mayor.mdl",

		"models/fearless/mayor1.mdl",
	},



	TEAM_GARDE = {
		"models/tchaek/agents_pon/agent_brown_pon_pm.mdl",
		"models/tchaek/agents_pon/agent_jones_pon_pm.mdl",
		"models/tchaek/agents_pon/agent_jackson_pon_pm.mdl",
		"models/tchaek/agents_pon/agent_johnson_pon_pm.mdl",
		"models/tchaek/agents_pon/agent_thompson_pon_pm.mdl",
		"models/tchaek/agents_pon/agent_white_pon_pm.mdl",
	},

	TEAM_BANQUIER = {
		"models/player/suits/group1/male_05_open_tie.mdl",
		"models/player/suits/group3/male_06_shirt_tie.mdl",
	},

	TEAM_URSSAF = {
		"models/player/suits/group1/male_05_open_tie.mdl",
		"models/player/suits/group3/male_06_shirt_tie.mdl",
	},


	TEAM_METH = civils({ "hoodie_sweatpants", 1 }, { "jacketvneck_sweatpants", 3 }, { "hoodie_jeans", 7 }),


	TEAM_HACKER = civils({ "hoodie_jeans", 3 }, { "hoodie_sweatpants", 8 }, { "jacket_open", 2 }),

	TEAM_WEED = civils({ "flannel", 8 }, { "baseballtee", 9 }, { "hoodie_sweatpants", 4 }),

	TEAM_VIGNERON = civils({ "flannel", 6 }, { "jacketvneck_sweatpants", 9 }, { "leatherjacket", 6 }),


	TEAM_MAFIEUX = {
		"models/humans/mafia/male_02.mdl",
		"models/humans/mafia/male_04.mdl",
		"models/humans/mafia/male_06.mdl",
		"models/humans/mafia/male_07.mdl",
		"models/humans/mafia/male_08.mdl",
		"models/humans/mafia/male_09.mdl",
	},

	TEAM_YAKUZA = {
		"models/player/voikanaa/kazuma_kiryu.mdl",
	},

	TEAM_CRIPZ = {
		"models/player/cripz/slow_1.mdl",
		"models/player/cripz/slow_2.mdl",
		"models/player/cripz/slow_3.mdl",
	},

	TEAM_BLOODZ = {
		"models/player/bloodz/slow_1.mdl",
		"models/player/bloodz/slow_2.mdl",
		"models/player/bloodz/slow_3.mdl",
	},

	TEAM_FOREUR = {
		"models/worker/garbage_07.mdl",
		"models/worker/garbage_08.mdl",
	},

	TEAM_BITCOIN = civils({ "hoodie_jeans", 3 }, { "baseballtee", 9 }, { "hoodie_jeans", 9 }),

	TEAM_CHEFMAFIEUX = {
		"models/player/tuxmale_01player.mdl",
		"models/humans/mafia/male_02.mdl",
	},

	TEAM_CHEFYAKUZA = {
		"models/player/voikanaa/kazuma_kiryu.mdl",
	},

	TEAM_CHEFBLOODZ = {
		"models/player/bloodz/slow_1.mdl",
	},

	TEAM_CHEFCRIPZ = {
		"models/player/cripz/slow_1.mdl",
	},

	TEAM_EBOUEUR = {
		"models/worker/garbage_01.mdl",
		"models/worker/garbage_02.mdl",
		"models/worker/garbage_03.mdl",
		"models/worker/garbage_05.mdl",
	},



	TEAM_COMMISSAIRE = GENDARMES,






	TEAM_GIGN_DEVOX = {
		"models/atuvi/nypd_swat_06.mdl",
	},





	TEAM_STAFF = {
		"models/player/anon/anon.mdl",
	},
}








local LEGAL   = Color( 34, 201, 190, 255)
local FARML   = Color(255, 209, 102, 255)
local FARMILL = Color(248, 144, 127, 255)
local CRIM    = Color(240, 106,  90, 255)
local SERVICE = Color( 78, 168, 240, 255)
local GOUV    = Color(183, 140, 242, 255)
local POLICE  = Color(140, 200, 255, 255)
local FAMILLE = Color(244, 154, 193, 255)









local function estVIP(ply, metier)
	if not IsValid(ply) then return false end
	if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end



	if KAVEN and KAVEN.VIP and KAVEN.VIP.MetierVIP then return KAVEN.VIP.MetierVIP(ply, metier) end
	local KR = KAVEN and KAVEN.Roles
	if KR and KR.Grade then
		local g = KR.Grade(ply)
		return g.genre == "vip" or g.genre == "staff"
	end
	local grp = ply.GetUserGroup and ply:GetUserGroup() or "user"
	return grp == "vip" or grp == "booster"
end
local VIP_MSG = "Métier VIP : il se débloque avec la Carte Gold, sur kavenrp.fr/boutique."



local function VIP_REFUS(ply, metier)


	local V = KAVEN and KAVEN.VIP
	if istable(metier) and metier.name == "URSSAF" and V and V.UrssafCandidature and V.UrssafCandidature(ply) then
		if SERVER and V.DireCandidatureUrssaf then
			V.DireCandidatureUrssaf(ply)
			return ""
		end
		return V.URSSAF_CANDIDATURE
	end
	if SERVER and KAVEN and KAVEN.Boutique and KAVEN.Boutique.Proposer and istable(metier) then
		local m = KAVEN.VIP and KAVEN.VIP.MetiersModules and KAVEN.VIP.MetiersModules[metier.name]



		local ou = KAVEN.VIP.OuLePrendre and KAVEN.VIP.OuLePrendre(m or "socle") or "avec la Carte Gold"
		KAVEN.Boutique.Proposer(ply, m and { m } or {}, "Le métier « " .. tostring(metier.name) .. " » se débloque " .. ou .. ".", "prop:metier")
		return ""
	end
	local m = istable(metier) and KAVEN and KAVEN.VIP and KAVEN.VIP.MetiersModules and KAVEN.VIP.MetiersModules[metier.name]
	local ou = KAVEN and KAVEN.VIP and KAVEN.VIP.OuLePrendre and KAVEN.VIP.OuLePrendre(m or "socle")
	return ou and ("Métier VIP : il se débloque " .. ou .. ", sur kavenrp.fr/boutique.") or VIP_MSG
end








local function bientot(metier)
	metier.kaven_bientot = true
	metier.customCheck = function() return false end metier.canSee = metier.customCheck
	metier.CustomCheckFailMsg = "Bientôt disponible."
	return metier
end









local function famille(metier)
	metier.kaven_wl = true
	metier.category = "Famille"
	metier.weapons = metier.weapons or {}
	if not table.HasValue(metier.weapons, "kaven_tablette") then metier.weapons[#metier.weapons + 1] = "kaven_tablette" end
	metier.customCheck = function(ply)
		local LB = KAVEN and KAVEN.ListeBlanche
		return LB ~= nil and LB.A(ply, metier.command)
	end
	metier.CustomCheckFailMsg = function()
		local LB = KAVEN and KAVEN.ListeBlanche
		return LB and LB.Refus or "Famille sur liste blanche."
	end
	return metier
end




























local function chefDeGang() return { "weapon_kidnapper", "kaven_tablette" } end
local function dotationPolice(...)








	local t = { "arc9_go_usp", "dsr_taser", "dsr_battering_ram" }
	for _, arme in ipairs({ ... }) do t[#t + 1] = arme end
	return t
end






TEAM_CITIZEN = DarkRP.createJob("Citoyen", {
	color = LEGAL,
	model = skin(SKINS.TEAM_CITIZEN, CITOYENS),
	description = [[Tu arrives en ville. Pas de patron, pas d'horaires : trouve un boulot, lance ton affaire, ou profite juste de la ville.]],
	weapons = {},
	command = "citoyen",
	max = 0,
	salary = salaire(5000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
})




TEAM_GUN = DarkRP.createJob("Vendeur d'armes", {
	color = LEGAL,
	model = skin(SKINS.TEAM_GUN, "models/player/monk.mdl"),
	description = [[Tu es le seul à pouvoir commander des armes. Ouvre ta boutique, fixe tes prix, choisis bien tes clients.

La police te surveille. Les gangs te font les yeux doux.]],
	weapons = {},
	command = "vendeurarmes",
	max = 3,
	salary = salaire(15000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_niveau = 4,
	category = "Légal",
})

TEAM_CASINO = DarkRP.createJob("Gérant du casino", {
	color = LEGAL,
	model = skin(SKINS.TEAM_CASINO, "models/player/gman_high.mdl"),
	description = [[Tu tiens le casino de la ville : les tables, les jetons, les gros joueurs.

Tout le monde finit par passer chez toi un soir. Et à la fin, c'est toujours la maison qui gagne.

Tu touches 5 % de chaque mise jouée chez toi, versés chaque minute.]],
	weapons = {},
	command = "casino",
	max = 1,
	salary = salaire(25000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_vip = true,
	customCheck = function(ply) return estVIP(ply, "Gérant du casino") end,
	CustomCheckFailMsg = VIP_REFUS,
	category = "Légal",
})


TEAM_DEPANNEUR = DarkRP.createJob("Dépanneur", bientot({
	color = LEGAL,
	model = skin(SKINS.TEAM_DEPANNEUR, OUVRIERS),
	description = [[Une voiture en panne, un accident, une fourrière ? C'est toi qu'on appelle.

Tu pars de ton garage, tu te déplaces, tu répares, tu factures.]],
	weapons = { "sv_wrench", "weapon_simrepair" },
	command = "depanneur",
	max = 3,
	salary = salaire(40000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
}))

TEAM_JOURNALISTE = DarkRP.createJob("Journaliste", {
	color = LEGAL,
	model = skin(SKINS.TEAM_JOURNALISTE, { "models/player/group01/male_03.mdl", "models/player/group01/male_06.mdl" }),
	description = [[Une fusillade, une élection, un scandale à la mairie ? Sois le premier sur place.

Caméra à l'épaule, tu filmes, tu interviewes, tu racontes la ville.

Sur ta tablette, tu publies tes articles : toute la ville les lit sur son téléphone.]],







	weapons = { "gmod_cinematic_camera", "kaven_tablette" },
	command = "journaliste",
	max = 2,
	salary = salaire(40000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
})









TEAM_ORGANISATEUR = DarkRP.createJob("Organisateur de combats", {
	color = LEGAL,
	model = skin(SKINS.TEAM_ORGANISATEUR, { "models/player/gman_high.mdl" }),
	description = [[Tu montes les combats du ring des égouts. F2 : tu choisis deux joueurs, ils acceptent sur leur téléphone, et toute la ville parie sur l'appli Le Ring.

Pas d'attente entre deux combats : dès qu'un combat est fini, tu peux lancer le suivant. Tu touches la moitié de la commission : 10 % de l'argent des perdants.]],

	weapons = { "dsr_megaphone" },
	command = "organisateur",
	max = 1,
	salary = salaire(15000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
})



TEAM_MINEUR = DarkRP.createJob("Mineur", {
	color = FARML,
	model = skin(SKINS.TEAM_MINEUR, suite("group03", 1, 4, "male")),
	description = [[Casse la roche à la pioche, broie, trie, fonds tes lingots.

Vends-les à l'acheteur de la zone industrielle : plus tu creuses, plus tu gagnes.]],
	weapons = { "zrms_pickaxe", "zrms_builder" },
	command = "mineur",
	max = 3,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})

TEAM_FOREUR = DarkRP.createJob("Foreur de pétrole", {
	color = FARML,
	model = skin(SKINS.TEAM_FOREUR, OUVRIERS),
	description = [[Monte ta tour de forage, fais jaillir le brut, raffine-le en carburant.

Les puits sont dans les champs de la ferme. Plus la pompe tourne, plus les barils tombent.]],
	weapons = {},
	command = "foreur",
	max = 2,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})

TEAM_TRESOR = DarkRP.createJob("Chercheur de trésor", bientot({
	color = FARML,
	model = skin(SKINS.TEAM_TRESOR, "models/player/odessa.mdl"),
	description = [[Pelle en main, tu fouilles le sable de la rivière.

Neuf trous pour rien, le dixième paie la semaine.]],
	weapons = {},
	command = "tresor",
	max = 3,
	salary = salaire(25000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
}))



TEAM_ALCOOL = DarkRP.createJob("Fabricant d'alcool", {
	color = FARMILL,
	model = skin(SKINS.TEAM_ALCOOL, { "models/player/group02/male_04.mdl", "models/player/group02/male_08.mdl" }),
	description = [[Fais fermenter ta levure, distille, remplis tes bocaux.

L'acheteur de la grange, à la ferme, te prend tout. Pas de questions.]],
	weapons = {},
	command = "alcool",
	max = 6,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm illégal",
})






TEAM_SMOOTHIE = DarkRP.createJob("Vendeur de smoothies", {
	color = FARML,
	model = skin(SKINS.TEAM_SMOOTHIE, CITOYENS),
	description = [[Monte ton bar à smoothies, découpe les fruits, mixe et vends aux passants.

Chaque smoothie vendu te rapporte 5 fois son prix : jusqu'à 300 000 $ de l'heure !]],
	weapons = { "zfs_knife" },
	command = "smoothie",
	max = 3,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})








TEAM_CUISINIER = DarkRP.createJob("Cuisinier", {
	color = LEGAL,
	model = skin(SKINS.TEAM_CUISINIER, "models/player/group01/male_07.mdl"),
	description = [[Tu tiens la cuisine du McDonald's.

Grille les steaks, monte les burgers, lance les frites et les sodas. Les commandes tombent sur ton passe-plats et sur l'écran de la cuisine : plus c'est juste et rapide, plus ça paie.]],
	weapons = {},
	command = "cuisinier",
	max = 2,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
})

TEAM_BITCOIN = DarkRP.createJob("Mineur de bitcoin", {
	color = FARML,
	model = skin(SKINS.TEAM_BITCOIN, CITOYENS),
	description = [[Branche tes baies, mine la crypto jour et nuit.

Ça chauffe, ça consomme, mais le cours grimpe, et toi avec.]],
	weapons = {},
	command = "bitcoin",
	max = 3,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})







TEAM_ENTREPRENEUR = DarkRP.createJob("Entrepreneur", {
	color = FARML,
	model = skin(SKINS.TEAM_ENTREPRENEUR, "models/player/magnusson.mdl"),
	description = [[Ce métier n'existe plus : monte ton entreprise.]],
	weapons = {},
	command = "entrepreneur",
	max = 0,
	salary = salaire(0),
	admin = 0,
	vote = false,
	hasLicense = false,
	customCheck = function() return false end,
	CustomCheckFailMsg = "Ce métier n'existe plus : les entreprises le remplacent.",
	canSee = function() return false end,
	category = "Farm légal",
})








TEAM_METH = DarkRP.createJob("Fabricant de meth", {
	color = FARMILL,
	model = skin(SKINS.TEAM_METH, "models/player/soldier_stripped.mdl"),
	description = [[Monte ta tente, installe tes machines, cuisine.

Le produit le plus pur de la ville sort de ton labo. Il rapporte gros. Une seule erreur, et tout saute.]],
	weapons = {},
	command = "meth",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm illégal",
})










TEAM_CHEFMAFIEUX = DarkRP.createJob("Parrain", {
	color = Color(196, 150, 92, 255),
	model = skin(SKINS.TEAM_CHEFMAFIEUX, "models/player/gman_high.mdl"),
	description = [[Tu diriges la famille. Donne les ordres, encaisse les parts, et fais tomber ceux qui parlent trop.

Tu as la matraque.
Ta tablette (clic gauche) : déclarer une guerre, accepter un casse.
Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = chefDeGang(),
	command = "parrain",
	max = 1,
	salary = salaire(20000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_niveau = 5,
	category = "Criminels",
})

TEAM_CHEFYAKUZA = DarkRP.createJob("Chef yakuza", {
	color = Color(226, 72, 116, 255),
	model = skin(SKINS.TEAM_CHEFYAKUZA, "models/player/leet.mdl"),
	description = [[Le clan t'obéit. Territoire, honneur, argent : tu décides qui monte et qui disparaît.

Tu as la matraque.
Ta tablette (clic gauche) : déclarer une guerre, accepter un casse.
Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = chefDeGang(),
	command = "chefyakuza",
	max = 1,
	salary = salaire(20000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_niveau = 5,
	category = "Criminels",
})

TEAM_CHEFBLOODZ = DarkRP.createJob("Chef bloodz", {
	color = Color(222, 50, 50, 255),
	model = skin(SKINS.TEAM_CHEFBLOODZ, "models/player/arctic.mdl"),
	description = [[Tu tiens le gang. Les rues, le business, les hommes : tout remonte jusqu'à toi.

Tu as la matraque.
Ta tablette (clic gauche) : déclarer une guerre, accepter un casse.
Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = chefDeGang(),
	command = "chefbloodz",
	max = 1,
	salary = salaire(20000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_niveau = 5,
	category = "Criminels",
})



TEAM_CHEFCRIPZ = DarkRP.createJob("Chef cripz", {
	color = Color(80, 96, 214, 255),
	model = skin(SKINS.TEAM_CHEFCRIPZ, "models/player/phoenix.mdl"),
	description = [[Tu tiens le gang. Les rues, le business, les hommes : tout remonte jusqu'à toi.

Tu as la matraque.
Ta tablette (clic gauche) : déclarer une guerre, accepter un casse.
Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = chefDeGang(),
	command = "chefcripz",
	max = 1,
	salary = salaire(20000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_niveau = 5,
	category = "Criminels",
})

TEAM_MAFIEUX = DarkRP.createJob("Mafieux", {
	color = Color(196, 150, 92, 255),
	model = skin(SKINS.TEAM_MAFIEUX, { "models/player/hostage/hostage_01.mdl", "models/player/hostage/hostage_04.mdl" }),
	description = [[La famille avant tout. Rackets, protection, affaires louches : on ne fait pas de bruit, on fait de l'argent.

Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = {},
	command = "mafieux",
	max = 4,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Criminels",
})

TEAM_YAKUZA = DarkRP.createJob("Yakuza", {
	color = Color(226, 72, 116, 255),
	model = skin(SKINS.TEAM_YAKUZA, "models/player/leet.mdl"),
	description = [[Le clan a ses règles, et tu les respectes. Honneur, territoire, et gare à celui qui trahit.

Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = {},
	command = "yakuza",
	max = 4,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Criminels",
})








TEAM_TUEUR = DarkRP.createJob("Tueur à gages", {
	color = Color(200, 52, 66, 255),
	model = skin({
		"models/player/suits/group3/male_06_shirt_tie.mdl",
		"models/player/suits/group2/male_08_open.mdl",
		"models/player/suits/group1/male_04_shirt.mdl",
	}, "models/player/group01/male_07.mdl"),
	description = [[Quelqu'un paie pour qu'une personne disparaisse. Le contrat arrive sur ta tablette : la cible, le prix, ce que le client sait.

Accepte, refuse ou fais ton prix. Repère la cible aux jumelles, choisis ton moment. L'argent tombe à l'instant où elle tombe.

Pas de commande ? La maison a toujours un témoin à faire taire.]],
	weapons = { "kvn_tueur_tablette", "kvn_tueur_jumelles", "kvn_tueur_mallette", "arc9_go_usp", "kvn_tueur_garrot",
		"kvn_tueur_poison", "kvn_tueur_balise", "kvn_tueur_micro", "kvn_grappin" },
	command = "tueur",
	max = 3,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	ammo = { ["pistol"] = 48 },
	kaven_vip = true,
	customCheck = function(ply) return estVIP(ply, "Tueur à gages") end,
	CustomCheckFailMsg = VIP_REFUS,
	category = "Criminels",
})





TEAM_HACKER = DarkRP.createJob("Hacker", {
	color = CRIM,
	model = skin(SKINS.TEAM_HACKER, "models/player/hostage/hostage_03.mdl"),
	description = [[Ton PC portable, un VPN, et le téléphone des autres.

Approche-toi d'une cible, force son code lettre par lettre avant que le VPN tombe. Réussi, c'est 50 000 $.

Raté, la police te suit à la trace pendant une minute. Garde tes distances.]],
	weapons = { "kvn_hacker_pc" },
	command = "hacker",
	max = 2,


	kvn_maxNormal = 2,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_vip = true,
	customCheck = function(ply) return estVIP(ply, "Hacker") end,
	CustomCheckFailMsg = VIP_REFUS,
	PlayerLoadout = function(ply) if KvnHacker and KvnHacker.Loadout then KvnHacker.Loadout(ply) end end,
	category = "Criminels",
})

TEAM_CRIPZ = DarkRP.createJob("Cripz", {
	color = Color(104, 116, 214, 255),
	model = skin(SKINS.TEAM_CRIPZ, "models/player/phoenix.mdl"),
	description = [[Le quartier est à vous. Tenez les rues, défendez votre territoire contre les Bloodz.

Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = {},
	command = "cripz",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Criminels",
})

TEAM_BLOODZ = DarkRP.createJob("Bloodz", {
	color = Color(222, 50, 50, 255),
	model = skin(SKINS.TEAM_BLOODZ, "models/player/arctic.mdl"),
	description = [[Le quartier est à vous. Tenez les rues, défendez votre territoire contre les Cripz.

Racket : arme en main, vise quelqu'un et appuie sur G (il faut au moins un policier en ville).]],
	weapons = {},
	command = "bloodz",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Criminels",
})





TEAM_MEDIC = DarkRP.createJob("Médecin", {
	color = SERVICE,
	model = skin(SKINS.TEAM_MEDIC, MEDECINS),
	description = [[Tu soignes les blessés et tu relèves ceux qui tombent. Les corps s'affichent sur ton écran, avec la distance.

Défibrillateur en main, vise le corps et garde le clic gauche 3 secondes : choc, il est debout. La ville te verse 2 000 $ par réanimation.

Ta trousse soigne les autres (clic gauche) ou toi (clic droit). Tant que t'es en service, les morts t'attendent une minute.]],
	weapons = { "dsr_medkit", "kvn_defibrillateur" },
	command = "medecin",
	max = 3,
	salary = salaire(60000),
	admin = 0,
	vote = false,
	hasLicense = false,
	medic = true,
	category = "Service public",
})







TEAM_POMPIER = DarkRP.createJob("Pompier", {
	color = SERVICE,
	model = skin(SKINS.TEAM_POMPIER, MEDECINS),
	description = [[Un feu prend quelque part en ville : ton bip sonne, tu prends le fourgon à la caserne et tu tires la lance. Plus tu traînes, plus il gagne le bâtiment.

Chaque feu éteint paie une prime, partagée entre ceux qui ont arrosé. Les voitures qui flambent, c'est pour toi aussi.

Ton temps de service te fait monter de Sapeur à Commandant : salaire, engins et matériel à chaque galon.]],
	weapons = { "kvn_pompiers_extincteur", "kvn_pompiers_hache" },
	command = "pompier",
	max = 6,
	salary = salaire(60000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Service public",
})

TEAM_URSSAF = DarkRP.createJob("URSSAF", {
	color = SERVICE,
	model = skin(SKINS.TEAM_URSSAF, "models/player/hostage/hostage_02.mdl"),
	description = [[Les farms vendent, et presque personne ne déclare. Toi, tu passes avec ton porte-bloc.

Tu remontes les dossiers jusqu'au fraudeur, tu épluches ses comptes au surligneur et tu tamponnes le redressement. S'il te glisse une enveloppe, c'est toi qui vois.

Avant de sanctionner, tu joues la scène : tu te présentes, tu expliques le contrôle, tu discutes. Pas de contrôle à la chaîne.

Le plus gros salaire de la ville, plus une part de tout ce que tu récupères.]],
	weapons = { "kvn_urssaf_bloc" },
	command = "urssaf",

	max = 4,
	salary = salaire(110000),
	admin = 0,
	vote = false,
	hasLicense = false,
	kaven_vip = true,
	customCheck = function(ply) return estVIP(ply, "URSSAF") end,
	CustomCheckFailMsg = VIP_REFUS,
	category = "Service public",
})

TEAM_BUS = DarkRP.createJob("Chauffeur de bus", {
	color = SERVICE,
	model = skin(SKINS.TEAM_BUS, {
		"models/player/group01/male_01.mdl", "models/player/group01/male_03.mdl",
		"models/player/group01/male_07.mdl", "models/player/group01/male_09.mdl",
	}),
	description = [[Tu fais rouler la ville. Prends ton service au F2, ton bus au dépôt de la gare routière, puis suis le tracé vert d'arrêt en arrêt.

Chaque arrêt desservi est payé, et la tournée bouclée rapporte une prime (plus forte si tu es à l'heure).]],
	weapons = {},
	command = "bus",
	max = 2,
	salary = salaire(40000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Service public",
})

TEAM_EBOUEUR = DarkRP.createJob("Éboueur", {
	color = SERVICE,
	model = skin(SKINS.TEAM_EBOUEUR, OUVRIERS),
	description = [[Ramasse les poubelles de la ville, vide les bouches d'égout, garde les rues propres.

Tout se revend au kilo, à la machine du garage des services.]],
	weapons = { "ztm_trashcollector" },
	command = "eboueur",
	max = 4,
	salary = salaire(15000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Service public",
})




TEAM_MAYOR = DarkRP.createJob("Maire", {
	color = GOUV,
	model = skin(SKINS.TEAM_MAYOR, "models/player/breen.mdl"),
	description = [[La ville est à toi. Écris les lois, fixe les taxes, décrète un couvre-feu.

Tu es élu : et tu peux être renversé.]],
	weapons = { "dsr_megaphone" },
	command = "maire",
	max = 1,


	salary = salaire(100000),
	admin = 0,
	hasLicense = false,
	kaven_niveau = 8,


	vote = false,
	mayor = true,
	category = "Gouvernement",
})

TEAM_GARDE = DarkRP.createJob("Garde du maire", {
	color = GOUV,
	model = skin(SKINS.TEAM_GARDE, "models/player/urban.mdl"),
	description = [[Tu ne lâches pas le maire. Tu sais toujours où il est, et quand on lui tire dessus, tu le sais avant lui.

Démocratie : USP-S et gilet léger. Dictature : M4A1-S, gilet lourd et tenue d'intervention.

Ton équipement ne se jette pas.]],




	weapons = { "kvn_menottes", "dsr_taser" },
	command = "garde",
	max = 3,
	salary = salaire(60000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 6,
	ammo = { ["stungun"] = 6 },

	customCheck = function(ply)
		if KvnMairie and KvnMairie.PeutEtreGarde then return KvnMairie.PeutEtreGarde(ply) end
		return team.NumPlayers(TEAM_MAYOR) > 0
	end,
	CustomCheckFailMsg = function(ply)
		if KvnMairie and KvnMairie.RaisonGarde then return KvnMairie.RaisonGarde(ply) end
		return "Il n'y a pas de maire à protéger pour l'instant."
	end,
	category = "Gouvernement",
})



















local NOMS_POLICE = KvnPolice and KvnPolice.Config and KvnPolice.Config.NomsMetiers or {}




TEAM_COMMISSAIRE = DarkRP.createJob(NOMS_POLICE.commissaire or "Commissaire", {
	color = POLICE,



	model = skin(SKINS.TEAM_COMMISSAIRE, skin(SKINS.TEAM_POLICE, "models/player/police.mdl")),
	description = [[Tu tiens le commissariat. Promotions, sanctions, cérémonies, convocations, la liste du GIGN : tout passe par ton ordinateur, dans le bureau de l'étage.

Sur liste blanche du staff.]],
	weapons = dotationPolice(),
	command = "commissaire",
	max = 2,
	salary = salaire(100000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 8,
	sortOrder = 4,

	chief = true,
	ammo = { ["pistol"] = 52, ["stungun"] = 6 },
	customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "commissaire") end,
	CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "commissaire") or "" end,
	category = "Police",
})





TEAM_GIPN = DarkRP.createJob("GIGN", {
	color = POLICE,
	model = skin(SKINS.TEAM_GIGN_DEVOX, "models/player/swat.mdl"),
	description = [[L'unité d'intervention. Assaut, tireur d'élite, brécheur ou médecin : tu prends ta place en entrant, et tu sors quand une patrouille ne suffit plus.

À partir de Lieutenant, sur candidature au Discord.]],
	weapons = dotationPolice(),
	command = "raid",
	max = 4,
	salary = salaire(83000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 8,
	sortOrder = 2,
	ammo = { ["pistol"] = 52, ["stungun"] = 6 },
	customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "gipn") end,
	CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "gipn") or "" end,
	category = "Police",
})






TEAM_COLONEL_GIGN = DarkRP.createJob(NOMS_POLICE.colonel or "Commandant du GIGN", {
	color = POLICE,
	model = skin(SKINS.TEAM_GIGN_DEVOX, "models/player/swat.mdl"),
	description = [[Tu commandes le GIGN : la liste de l'unité, ses promotions, ses instructeurs, ses assauts. Ton nom de code passe avant ton nom.

Sur liste blanche du staff.]],
	weapons = dotationPolice(),
	command = "colonelgign",
	max = 1,
	salary = salaire(100000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 8,
	sortOrder = 5,
	ammo = { ["pistol"] = 52, ["stungun"] = 6 },
	customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "colonel") end,
	CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "colonel") or "" end,
	category = "Police",
})

TEAM_POLICE = DarkRP.createJob("Gendarme", {
	color = POLICE,
	model = skin(SKINS.TEAM_POLICE, { "models/player/police.mdl" }),
	description = [[Tu patrouilles, tu verbalises, tu menottes. Chaque heure de service te rapproche du grade suivant, et chaque grade t'ouvre de nouvelles armes à l'armurerie.

Pour entrer : un test de 10 questions sur le règlement. F2 : ton menu. B maintenu : la radio.]],
	weapons = dotationPolice(),
	command = "gendarme",




	max = 10,
	salary = salaire(70000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 8,
	sortOrder = 1,
	ammo = { ["pistol"] = 52, ["stungun"] = 6 },
	customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "policier") end,
	CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "policier") or "" end,
	category = "Police",
})





TEAM_BAC = DarkRP.createJob("BAC", {
	color = LEGAL,



	model = skin(joindre(civils({ "baseballtee", 1 }, { "hoodie_jeans", 7 }, { "jacket_open", 7 },
			{ "jacketvneck_sweatpants", 9 }, { "leatherjacket", 6 }),
		SKINS.TEAM_MAFIEUX, { "models/player/tuxmale_01player.mdl" }, SKINS.TEAM_YAKUZA, SKINS.TEAM_CRIPZ, SKINS.TEAM_BLOODZ),
		"models/player/group01/male_07.mdl"),
	description = [[En civil, sous un faux nom, dans la tenue que tu choisis. Pour la ville, tu es un citoyen ; pour la gendarmerie, tu es celui qui voit tout.

À partir d'Aspirant.]],
	weapons = dotationPolice(),
	command = "bac",
	max = 2,
	salary = salaire(86000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 8,
	sortOrder = 3,
	ammo = { ["pistol"] = 52, ["stungun"] = 6 },


	customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "bac") end,
	CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "bac") or "" end,
	category = "Police",
})




TEAM_CHASSEUR = DarkRP.createJob("Chasseur de primes", {
	color = POLICE,
	model = skin(SKINS.TEAM_CHASSEUR, "models/player/guerilla.mdl"),
	description = [[Un avis de recherche tombe, ton téléphone vibre : tu sais qui c'est, combien il vaut et dans quel bâtiment il se planque.

Ramène-le menotté au geôlier du commissariat : prime entière. S'il te tire dessus et que tu l'abats : la moitié.

Chaque prime réussie te fait monter en grade. F2 : ta carrière.]],

	weapons = { "arc9_go_r8", "kvn_menottes", "dsr_taser", "dsr_battering_ram" },
	command = "chasseur",
	max = 2,
	salary = salaire(20000),
	admin = 0,
	vote = false,
	hasLicense = true,
	ammo = { ["357"] = 24, ["stungun"] = 6 },
	kaven_vip = true,
	customCheck = function(ply) return estVIP(ply, "Chasseur de primes") end,
	CustomCheckFailMsg = VIP_REFUS,
	category = "Police",
})

TEAM_SECURITE = DarkRP.createJob("Agent de sécurité", {
	color = POLICE,
	model = skin(SKINS.TEAM_SECURITE, "models/player/barney.mdl"),
	description = [[Un commerce, un chantier, un événement veut être protégé ? Tu te fais embaucher, tu surveilles, tu dissuades.

Tu n'es pas la police : tu ne peux arrêter personne.]],

	weapons = { "arc9_go_p250", "dsr_metal_detector" },
	command = "securite",
	max = 4,
	salary = salaire(35000),
	admin = 0,
	vote = false,
	hasLicense = true,


	kaven_niveau = 8,
	ammo = { ["pistol"] = 60 },
	category = "Police",
})





TEAM_BRINKS = DarkRP.createJob("Brinks", {
	color = POLICE,
	model = skin(SKINS.TEAM_BRINKS, { "models/player/swat.mdl", "models/player/riot.mdl" }),


	description = [[Tu transportes l'argent de la ville. Des banques aux commerces, chaque trajet est une cible : ne t'arrête jamais en route.

Dans le fourgon blindé fermé à clé, tu n'es pas soumis au FearRP.]],
	weapons = { "arc9_go_fiveseven", "arc9_go_nova" },
	command = "brinks",
	max = 2,


	salary = salaire(100000),
	admin = 0,
	vote = false,
	hasLicense = true,
	kaven_niveau = 5,
	ammo = { ["pistol"] = 120, ["buckshot"] = 32 },
	category = "Police",
})




TEAM_BANQUIER = DarkRP.createJob("Banquier", {
	color = LEGAL,
	model = skin(SKINS.TEAM_BANQUIER, "models/player/breen.mdl"),
	description = [[Tu tiens la banque de la ville. L'accueil, les bureaux, la salle forte : tu as toutes les clés.

Tu reçois les clients, tu surveilles les coffres, et quand ça tourne mal, c'est toi que la police appelle.]],
	weapons = {},
	command = "banquier",
	max = 2,
	salary = salaire(45000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Légal",
})


















DarkRP.createJob("Métier retiré", {
	color = FAMILLE,
	model = { "models/player/gman_high.mdl" },
	description = [[Ce métier n'existe plus.]],
	weapons = {},
	command = "kvn_metier_retire_1",
	max = 0,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	customCheck = function() return false end,
	CustomCheckFailMsg = "Ce métier n'existe plus.",
	canSee = function() return false end,
	category = "Staff",
})






TEAM_STAFF = DarkRP.createJob("Staff", {
	color = Color(127, 232, 220, 255),
	model = skin(SKINS.TEAM_STAFF or {}, "models/player/combine_super_soldier.mdl"),
	description = [[Tu es en service staff : tu règles les situations, tu réponds aux joueurs, tu ne fais pas de RP.

Invincible, V pour voler, STAFF au-dessus de la tête. 2 000 $ à chaque paie, et des Kristaux pour la boutique (la jauge en haut à droite).
Défibrillateur : relève un joueur à terre (sans prime).]],













	weapons = { "kvn_defibrillateur", "weaponchecker", "keypad_cracker", "dsr_lockpick", "weapon_keypadchecker", "kvn_menottes" },
	command = "staff",
	max = 0,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	customCheck = function(ply) return KvnStaff ~= nil and KvnStaff.EstStaff(ply) end,
	CustomCheckFailMsg = "Réservé au staff.",
	canSee = function(ply) return KvnStaff ~= nil and KvnStaff.EstStaff(ply) end,
	category = "Staff",
})







TEAM_MOCRO = DarkRP.createJob("Mocro Mafia", famille({
	color = FAMILLE,
	model = skin({
		"models/player/pd2_dallas_p.mdl", "models/player/pd2_chains_p.mdl",
		"models/player/pd2_hoxton_p.mdl", "models/player/pd2_wolf_p.mdl",
	}, SKINS.TEAM_MAFIEUX),
	description = [[La famille ne se rejoint pas, elle te choisit. Masques sur le visage, contrats dans la poche : on travaille propre, on encaisse ensemble.]],






	weapons = { "dsr_lockpick", "keypad_cracker" },
	command = "mocro",

	max = 10,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))
















TEAM_MACHE = DarkRP.createJob("Famille Mache", famille({
	color = FAMILLE,
	model = skin({
		"models/player/tuxmale_01player.mdl", "models/player/tuxmale_02player.mdl",
		"models/player/tuxmale_03player.mdl", "models/player/tuxmale_04player.mdl",
		"models/player/tuxmale_05player.mdl", "models/player/tuxmale_06player.mdl",
		"models/player/tuxmale_07player.mdl", "models/player/tuxmale_08player.mdl",
		"models/player/tuxmale_09player.mdl",
	}, "models/player/gman_high.mdl"),
	description = [[La Famille Mache est née d'un serment : ne jamais abandonner les siens. Forgée par les épreuves, la loyauté et le respect, elle avance aujourd'hui avec une seule ambition : faire de son nom une légende, et de son histoire un héritage que personne n'oubliera.]],
	weapons = { "dsr_lockpick", "keypad_cracker" },
	command = "mache",
	max = 10,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))







TEAM_WEED = DarkRP.createJob("Fabricant de weed", {
	color = FARMILL,
	model = skin(SKINS.TEAM_WEED, "models/player/group03/male_04.mdl"),
	description = [[Plante tes graines, arrose, éclaire, récolte, fais sécher, mets en bocaux.

Ton outil (clic droit) livre tout le matériel. Le dealer rachète tes bocaux cash. Plus la souche est dure à faire pousser, plus elle paie.

La police est prévenue à chaque vente.]],
	weapons = { "zgo2_multitool", "zgo2_backpack" },
	command = "weed",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm illégal",
})











TEAM_JACKSON = DarkRP.createJob("Les Jackson", famille({
	color = FAMILLE,
	model = skin({ "models/majka/half-life_2/slavic_father_pm.mdl" }, "models/player/gman_high.mdl"),
	description = [[Les Jackson, c'est une famille soudée qui avance toujours ensemble. On se respecte, on se protège et surtout, on ne laisse jamais tomber un membre de la famille.

On cherche juste à se faire une place en ville, tranquillement, tout en restant unis.

Famille, respect, loyauté.]],
	weapons = {},
	command = "jackson",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))










TEAM_CONSEIL = DarkRP.createJob("Le Conseil", famille({
	color = FAMILLE,
	model = skin({ "models/grim/isa/isa_sniper.mdl" }, "models/player/gman_high.mdl"),
	description = [[Ceux qui parlent trop finissent par se taire.]],
	weapons = {},
	command = "conseil",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))








TEAM_AFK = DarkRP.createJob("AFK", {
	color = LEGAL,
	model = skin(SKINS.TEAM_CITIZEN or {}, CITOYENS),
	description = [[Tu t'absentes un moment ? Tape /afk : tu disparais de la ville, personne ne peut te toucher, et ton écran te montre ce que tu gagnes.

12 750 $ toutes les 15 minutes au départ, ×1,25 après 1 h et ×1,5 après 2 h, plus le bonus de ta carte VIP. 15 Kristaux par heure pour la boutique, et un jackpot qui peut tomber à tout moment. Ouvert jour et nuit.
Pour passer le temps : le Snake, avec le classement de la semaine. Le bouton « Revenir en ville », ou /afk encore, te rend ton métier.]],
	weapons = {},
	command = "afk",
	max = 0,




	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	customCheck = function(ply) return KAVEN.Terminal ~= nil and KAVEN.Terminal.AfkPossible(ply) end,
	CustomCheckFailMsg = function(ply) return KAVEN.Terminal and KAVEN.Terminal.AfkRefus(ply) or "Indisponible." end,
	category = "Légal",
})















TEAM_PARABELLUM = DarkRP.createJob("Poire Family", famille({
	color = FAMILLE,
	model = skin({ "models/player/p2_chell.mdl" }, "models/player/gman_high.mdl"),
	description = [[La Poire Family qui fait pleurer les hommes.]],
	weapons = { "dsr_lockpick", "keypad_cracker" },
	command = "parabellum",
	max = 10,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))













TEAM_MARABUNTA = DarkRP.createJob("La Marabunta", famille({
	color = FAMILLE,
	model = skin({
		"models/sentry/gtav/salvagang/salbosspm.mdl",
		"models/sentry/gtav/salvagang/salgoon2pm.mdl",
		"models/sentry/gtav/salvagang/salgoon1pm.mdl",
		"models/sentry/gtav/salvagang/salgoon3pm.mdl",
	}, "models/player/gman_high.mdl"),
	description = [[La règle des trois singes : rien vu, rien dit, rien entendu.]],
	weapons = { "dsr_lockpick", "keypad_cracker" },
	command = "marabunta",
	max = 10,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
	PlayerSpawn = function(ply)
		if string.find(ply:GetModel() or "", "salvagang", 1, true) then
			ply:SetSkin((tonumber(string.sub(ply:SteamID64() or "0", -4)) or 0) % 3)
		end
	end,
}))




TEAM_VIGNERON = DarkRP.createJob("Vigneron", {
	color = FARML,
	model = skin(SKINS.TEAM_VIGNERON, "models/player/group02/male_06.mdl"),
	description = [[Cueille le raisin de tes vignes, presse-le, fais fermenter ton vin en tonneau, mets-le en bouteilles.

Tes vignes sont en haut, près des chalets, au bord du petit étang. Installe ton pressoir et tes tonneaux devant les rangs. Le négociant t'attend au bout des rangs, côté chalets, et rachète tes casiers de 6 bouteilles cash. Rouge, blanc ou rosé : chaque rang de vigne donne son vin.]],
	weapons = {},
	command = "vigneron",
	max = 3,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})











TEAM_HORD = DarkRP.createJob("Hord", famille({
	color = FAMILLE,
	model = skin({ "models/fiileri/characters/tesv_primenightingale.mdl" }, "models/player/gman_high.mdl"),
	description = [[Anciens militaires abandonnés après une mission qui a mal tourné, ces hommes sont devenus mercenaires pour survivre. Unis par leur passé et leur fraternité, ils se battent désormais pour l'argent, sans oublier les valeurs qui font d'eux des hommes.]],
	weapons = {},
	command = "hord",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Famille",
}))














do
	local ART = "models/player/fortnite_horror_v9/art.mdl"
	local SOURIRE = { JawOpen = 0.32, right_Smile = 0.7, left_Smile = 0.7, right_blink = -0.8, left_blink = -0.8,
		right_BrowInV = -0.1, left_BrowInV = -0.1 }
	TEAM_LADEPOP = DarkRP.createJob("Ladepop", famille({
		color = FAMILLE,
		model = skin({ ART }, "models/player/gman_high.mdl"),
		description = [[Ladepop est une famille soudée et ambitieuse, basée sur l'entraide, le respect et la bonne humeur. Ensemble, nous avançons, nous nous soutenons et nous faisons grandir notre famille. Une famille, une équipe, une seule vision.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "ladepop",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
		PlayerSpawn = function(ply)

			timer.Simple(0, function()
				if not (IsValid(ply) and ply:GetModel() == ART) then return end
				ply:SetSkin(0)
				ply:SetFlexScale(1)
				for i = 0, math.min(ply:GetFlexNum(), 96) - 1 do
					local bas, haut = ply:GetFlexBounds(i)
					local v = SOURIRE[ply:GetFlexName(i)] or 0
					ply:SetFlexWeight(i, haut > bas and math.Clamp((v - bas) / (haut - bas), 0, 1) or 0)
				end
			end)
		end,
	}))
end
















do
	local REID = "models/players/mj_vp_jonathan.mdl"
	local SHEVA = "models/player/axelnoir/resident_evil_5/nativepc_mt/image/archive/event/ev100_03/sheva_alomar_pm.mdl"
	local tenues = skin({ REID, SHEVA }, "models/player/gman_high.mdl")
	TEAM_KENWAY = DarkRP.createJob("Famille Kenway", famille({
		color = FAMILLE,
		model = tenues,
		description = [[La famille Kenway règne par la manipulation, l'influence et les jeux de pouvoir. Stratèges de l'ombre, ils s'entourent d'ambitieux, d'influents et de puissants, et placent les bonnes personnes aux bons endroits. Ils ne gouvernent pas au grand jour : ils tirent les ficelles. Car pour les Kenway, le véritable pouvoir n'appartient pas à ceux qui occupent le sommet, mais à ceux qui décident qui y accède.]],
		weapons = {},
		command = "kenway",
		max = 5,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
		PlayerSetModel = function(ply)
			if not istable(tenues) then return end
			local d = KvnPerso and isfunction(KvnPerso.Get) and KvnPerso.Get(ply)
			if not d then return end
			local m = d.sexe == "F" and SHEVA or REID
			if table.HasValue(tenues, m) then return m end
		end,
	}))
end













do
	local TENUE = "models/dorkports/black_powder_red_earth/characters/ember_assaulter/grunt_pm.mdl"
	TEAM_SANTANA = DarkRP.createJob("Famille Santana", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[La famille Santana avance en unité : casque, gilet, lunettes rouges, et personne ne parle. Discipline, loyauté, silence. Quand les Santana débarquent dans un quartier, tout le monde sait qui le tient.]],
		weapons = {},
		command = "santana",
		max = 5,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end



















do
	local DOSSIER = "models/player/ledoux/"
	local TENUES = {
		chef = { H = DOSSIER .. "ledoux_chef.mdl", F = DOSSIER .. "ledoux_femme_chef.mdl" },
		souschef = { H = DOSSIER .. "ledoux_souschef.mdl", F = DOSSIER .. "ledoux_femme_souschef.mdl" },
		membre = { H = DOSSIER .. "ledoux_famille.mdl", F = DOSSIER .. "ledoux_femme.mdl" },
	}
	local tenues = skin({ TENUES.membre.H, TENUES.souschef.H, TENUES.chef.H, TENUES.membre.F, TENUES.souschef.F,
		TENUES.chef.F }, "models/player/gman_high.mdl")
	TEAM_LEDOUX = DarkRP.createJob("Famille Ledoux", famille({
		color = FAMILLE,
		model = tenues,
		description = [[Sous la capuche, on ne voit que deux yeux rouges dans l'ombre. Les Ledoux sont une vieille famille, soudée par le sang et liée par l'honneur : on ne trahit pas les siens, on ne laisse jamais une dette impayée.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "ledoux",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
		PlayerSetModel = function(ply)
			if not istable(tenues) then return end
			local LB = KAVEN and KAVEN.ListeBlanche
			local F = KvnFamilles
			local rang = "membre"
			if LB and LB.Chef and LB.Chef(ply, "ledoux") then
				rang = "chef"
			elseif F and F.EstBrasDroit and F.EstBrasDroit(ply, "ledoux") then
				rang = "souschef"
			end
			local d = KvnPerso and isfunction(KvnPerso.Get) and KvnPerso.Get(ply)
			local t = TENUES[rang]
			local m = (d and d.sexe == "F") and t.F or t.H
			if table.HasValue(tenues, m) then return m end

			if table.HasValue(tenues, t.H) then return t.H end
			if table.HasValue(tenues, TENUES.membre.H) then return TENUES.membre.H end
		end,
	}))
end












do
	local TENUE = "models/wick_chapter2/wick_chapter2.mdl"
	TEAM_KOVACS = DarkRP.createJob("Famille Kovacs", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[Les ombres n'ont pas de visage.]],
		weapons = {},
		command = "kovacs",
		max = 5,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end










do
	local DOSSIER = "models/sentry/sentryoldmob/mafia/sentrymobmale"
	local TENUES = {}
	for _, visage in ipairs({ 2, 4, 6, 7, 8, 9 }) do TENUES[#TENUES + 1] = DOSSIER .. visage .. "pm.mdl" end
	TEAM_PITCHOKOV = DarkRP.createJob("Famille Pitchokov", famille({
		color = FAMILLE,
		model = skin(TENUES, "models/player/gman_high.mdl"),
		description = [[Nés dans l’ombre des montagnes du Caucase, les Pitchokov ont bâti leur empire dans le silence. Trois générations, aucune trahison oubliée. Respect, loyauté et pouvoir sont leurs seules lois. On peut négocier avec eux… jamais les défier deux fois.]],
		weapons = {},
		command = "pitchokov",
		max = 5,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end













do
	local PSIG = { "models/kaven/psig/psig.mdl" }
	TEAM_PSIG = DarkRP.createJob(NOMS_POLICE.psig or "PSIG", {
		color = POLICE,
		model = skin(PSIG, skin(SKINS.TEAM_POLICE, { "models/player/police.mdl" })),
		description = [[Le peloton d'intervention de la gendarmerie. Tu patrouilles comme un gendarme, mais quand ça tire, c'est toi qu'on appelle : tu arrives le premier, tu tiens la zone, et si ça dépasse, tu demandes le GIGN.

Fusil d'assaut dès l'entrée, bouclier léger, 200 de kevlar.
À partir d'Aspirant, sur la liste du commandement.]],
		weapons = dotationPolice(),
		command = "psig",
		max = 3,
		salary = salaire(84000),
		admin = 0,
		vote = false,
		hasLicense = true,
		kaven_niveau = 8,
		sortOrder = 1.5,
		ammo = { ["pistol"] = 52, ["stungun"] = 6 },
		customCheck = function(ply) return not KvnPolice or not KvnPolice.PeutPrendre or KvnPolice.PeutPrendre(ply, "psig") end,
		CustomCheckFailMsg = function(ply) return KvnPolice and KvnPolice.Raison and KvnPolice.Raison(ply, "psig") or "" end,
		category = "Police",
	})
end















do
	local TENUE = "models/arty/mgsdelta/ocelot unit/grunt_pm.mdl"
	TEAM_MOUSTACHO = DarkRP.createJob("Crimson Moustacho", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[De part son nom et son histoire les Moustacho sont nées dans le crime, ce sont des enfants de tueur.. Nous nous distinguons d'un béret rouge ayant causé la mort de tout ceux l'ayant aperçu. Nous sommes les Crime-Son Moustacho.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "moustacho",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end













do
	local TENUE = "models/bala/chaosmerchant.mdl"
	TEAM_KADARI = DarkRP.createJob("Famille Clinton", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[La famille Clinton est une famille soudée, ambitieuse et respectée. Nous avançons ensemble, avec loyauté, respect et détermination. Notre nom représente la force, l'unité et la solidarité. Chez les Clinton, la famille passe avant tout.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "kadari",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end









do
	local TENUE = "models/code_gs/vendetta/vendettaplayer.mdl"
	TEAM_BLACKMAFIA = DarkRP.createJob("Black Mafia", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[La Black Mafia est une organisation criminelle fondée sur la loyauté, le respect et la confiance. Notre objectif est de bâtir un véritable empire dans la ville, développer nos affaires et imposer notre réputation.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "blackmafia",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end









do
	local TENUE = "models/player/bobert/akmharley.mdl"
	TEAM_DIMITRESCU = DarkRP.createJob("Famille Dimitrescu", famille({
		color = FAMILLE,
		model = skin({ TENUE }, "models/player/gman_high.mdl"),
		description = [[FAMILLE DIMITRESCU

« Un nom, un héritage, une famille. »

Bienvenue chez les Dimitrescu, une famille au caractère unique, mêlant élégance, mystère et folie.

Notre nom représente la loyauté, le respect et la solidarité. Ici, la famille passe avant tout et chaque membre contribue à faire vivre notre héritage.

Nous ne cherchons pas à ressembler aux autres. Nous avons notre identité, nos valeurs et notre réputation.

Dimitrescu : l’élégance dans l’ombre, la folie dans le sang.]],
		weapons = { "dsr_lockpick", "keypad_cracker" },
		command = "dimitrescu",
		max = 10,
		salary = salaire(10000),
		admin = 0,
		vote = false,
		hasLicense = false,
		category = "Famille",
	}))
end











TEAM_BUCHERON = DarkRP.createJob("Bûcheron", {
	color = FARML,
	model = skin({ "models/player/group01/male_07.mdl" }, "models/player/group01/male_07.mdl"),
	description = [[Plante tes graines dans ta parcelle, abats tes arbres, débite, scie, fabrique et vends ta production.

Ton champ est juste en face de la station essence, de l'autre côté de la route : ton matériel (parcelle, établi, ligne de sciage, chariots, remorque) s'achète au carnet. Les graines et les grosses commandes sont dans ton champ, contre la falaise, à côté du tunnel : la pépinière et le négociant. Le bois se revend à l'acheteur de cordes, au virage de la route près de l'étang du nord, au pied de la falaise. Attelle ta remorque et prends la voiture (téléphone, appli Plans : Revente du bois).

F2 ou /foret ouvre ton carnet.]],
	weapons = {},
	command = "bucheron",
	max = 5,
	salary = salaire(10000),
	admin = 0,
	vote = false,
	hasLicense = false,
	category = "Farm légal",
})




GAMEMODE.DefaultTeam = TEAM_CITIZEN












GAMEMODE.CivilProtection = {
	[TEAM_COMMISSAIRE] = true,
	[TEAM_GIPN] = true,
	[TEAM_COLONEL_GIGN] = true,
	[TEAM_POLICE] = true,
	[TEAM_PSIG] = true,
	[TEAM_BAC] = true,
	[TEAM_GARDE] = true,
	[TEAM_MAYOR] = true,
}











TEAM_ZYB_DISTILLER        = TEAM_ALCOOL
TEAM_ZYB_MASTER_DISTILLER = TEAM_ALCOOL
TEAM_ZRUSH_FUELPRODUCER   = TEAM_FOREUR
TEAM_ZFRUITSLICER         = TEAM_SMOOTHIE
TEAM_ZTM_TRASHMAN         = TEAM_EBOUEUR


TEAM_ZGO2_AMATEUR         = TEAM_WEED
TEAM_ZGO2_BASIC           = TEAM_WEED
TEAM_ZGO2_PRO             = TEAM_WEED

TEAM_RFSCOOK              = TEAM_CUISINIER

TEAM_WINEMAKER            = TEAM_VIGNERON



TEAM_CONVEYOR             = TEAM_BRINKS

