-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/06-noms.lua










KAVEN.Noms = KAVEN.Noms or {}
local N = KAVEN.Noms



N.Armes = {

	keys                 = { "Clés", "CLE", "melee" },
	pocket               = { "Poche", "POC", "util" },
	lockpick             = { "Crochet", "CRO", "util" },
	arrest_stick         = { "Matraque d'arrestation", "ARR", "melee" },
	unarrest_stick       = { "Matraque de libération", "LIB", "melee" },
	stunstick            = { "Matraque électrique", "MAT", "melee" },
	door_ram             = { "Bélier", "BEL", "util" },
	weaponchecker        = { "Détecteur d'armes", "INS", "util" },
	med_kit              = { "Trousse de soins", "SOI", "util" },
	weapon_keypadchecker = { "Keypad Checker", "KPD", "tool" },

	dsr_keys             = { "Clés", "CLE", "melee" },
	kvn_menottes         = { "Menottes", "MEN", "util" },

	weapon_cuff_rope     = { "Corde", "COR", "util" },
	weapon_cuff_elastic  = { "Serflex", "SFX", "util" },
	weapon_handcuffed    = { "Mains liées", "LIE", "util" },
	kvn_serflex          = { "Serflex", "SFX", "util" },
	kvn_serflex_lie      = { "Mains liées", "LIE", "util" },
	dsr_lockpick         = { "Crochet", "CRO", "util" },
	dsr_medkit           = { "Trousse de soins", "SOI", "util" },
	dsr_megaphone        = { "Mégaphone", "MEG", "util" },
	dsr_metal_detector   = { "Détecteur de métaux", "DET", "util" },
	dsr_battering_ram    = { "Bélier", "BEL", "util" },
	dsr_taser            = { "Taser", "TAS", "pistol" },

	kvn_mains            = { "Mains", "MAI", "melee" },

	kvn_carte_kaven      = { "Carte KAVEN", "VIP", "util" },

	weapon_fists         = { "Poings", "POI", "melee" },

	weapon_kidnapper     = { "Matraque d'assommage", "ASS", "melee" },
	keypad_cracker       = { "Keypad Cracker", "PIR", "util" },
	sv_wrench            = { "Clé de réparation", "CLR", "util" },
	weapon_simrepair     = { "Outil de réparation", "REP", "util" },
	zrms_pickaxe         = { "Pioche", "PIO", "melee" },
	zrms_builder         = { "Outil de construction", "CON", "tool" },
	zfs_knife            = { "Couteau à fruits", "COU", "melee" },
	ztm_trashcollector   = { "Aspirateur à déchets", "ASP", "util" },

	jewelry_robbery_hammer     = { "Marteau de braqueur", "MAR", "melee" },
	advancedrobbery_cellphone  = { "Téléphone du receleur", "TEL", "util" },
	advancedrobbery_robbery_bag = { "Sac de braqueur", "SAC", "util" },
	ubs_cash                   = { "Liasse de billets", "LIA", "util" },

	gmod_cinematic_camera = { "Caméra de reportage", "CAM", "util" },

	badge_police_nationale  = { nil, "BAD", "util" },
	badge_police_municipale = { nil, "BAD", "util" },

	kvn_jumelles            = { "Jumelles", "JUM", "util" },

	weapon_vape              = { "Vapoteuse", "VAP", "util" },
	weapon_vape_juicy        = { "Vapoteuse fruitée", "VAP", "util" },
	weapon_vape_american     = { "Vapoteuse américaine", "VAP", "util" },
	weapon_vape_butterfly    = { "Vapoteuse papillon", "VAP", "util" },
	weapon_vape_hallucinogenic = { "Vapoteuse hallucinogène", "VAP", "util" },


}


N.Objets = {
	zyb_distillery_constructionkit = "Kit : condenseur",
	zyb_constructionkit_condenser  = "Kit : condenseur",
	zyb_constructionkit_cooler     = "Kit : refroidisseur",
	bodyman_closet                 = "Vestiaire",
}


KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
for classe, d in pairs(N.Armes) do
	KAVEN.ColumnsWeapons[classe] = { name = d[1], code = d[2], cat = d[3] }
end





function N.Appliquer()
	local n = 0
	local liste = list.GetForEdit("Weapon")
	for classe, d in pairs(N.Armes) do
		local swep = d[1] and weapons.GetStored(classe)
		if swep then
			swep.PrintName = d[1]
			if liste[classe] then liste[classe].PrintName = d[1] end
			n = n + 1
		end
	end
	for classe, nom in pairs(N.Objets) do
		local s = scripted_ents.GetStored(classe)
		local t = s and (s.t or s)
		if istable(t) then
			t.PrintName = nom
			n = n + 1
		end
	end


	local matraque = weapons.GetStored("weapon_kidnapper")
	if matraque then
		matraque.Instructions = "Approche-toi par derrière. Clic gauche : assommer. Clic droit : porter la personne."
		matraque.Purpose = ""
	end

	for _, w in ipairs(ents.GetAll()) do
		local d = w:IsWeapon() and N.Armes[w:GetClass()]
		if d and d[1] then w.PrintName = d[1] end
	end
	return n
end





local function appliquer() N.Appliquer() end
hook.Add("PostGamemodeLoaded", "kaven_noms", appliquer)
hook.Add("InitPostEntity", "kaven_noms", appliquer)
hook.Add("OnReloaded", "kaven_noms", appliquer)

if SERVER then return end




N.Outils = {
	textscreen    = "Panneau de texte",
	fading_door   = "Fading Door",
	precision     = "Précision",
	keypad_willox = "Keypad",
	keypad_willox_wire = "Keypad (Wire)",
	advdupe2      = "Duplicateur avancé",
}

N.TextesOutils = {
	["tool.textscreen.name"]   = "Panneau de texte",
	["tool.textscreen.desc"]   = "Pose un panneau de texte : plusieurs lignes, couleurs et tailles.",
	["tool.textscreen.left"]   = "Poser un panneau.",
	["tool.textscreen.right"]  = "Mettre à jour le panneau avec ces réglages.",
	["tool.textscreen.reload"] = "Copier le panneau.",
	["Undone.textscreens"]     = "Panneau de texte retiré",
	["Undone_textscreens"]     = "Panneau de texte retiré",
	["Cleanup.textscreens"]    = "Panneaux de texte",
	["Cleanup_textscreens"]    = "Panneaux de texte",
	["Cleaned.textscreens"]    = "Tous les panneaux de texte sont retirés",
	["Cleaned_textscreens"]    = "Tous les panneaux de texte sont retirés",
	["SBoxLimit.textscreens"]  = "Tu as atteint la limite de panneaux de texte !",
	["Undone.textscreens"]     = "Panneau de texte annulé",
	["Undone_textscreens"]     = "Panneau de texte annulé",
	["Cleanup.textscreens"]    = "Panneaux de texte",
	["Cleanup_textscreens"]    = "Panneaux de texte",
	["Cleaned.textscreens"]    = "Tous les panneaux de texte sont retirés.",
	["Cleaned_textscreens"]    = "Tous les panneaux de texte sont retirés.",
	["SBoxLimit_textscreens"]  = "Tu as atteint la limite de panneaux de texte !",

	["Fading Doors"]           = "Fading Doors",
	["Tool.fading_door.name"]  = "Fading Door",
	["Tool.fading_door.desc"]  = "Transforme un objet en fading door : il disparaît quand on l'ouvre.",
	["Tool.fading_door.0"]     = "Clic gauche : en faire une porte. Clic droit : copier ses réglages. R : la retirer.",

	["Precision"]              = "Précision",
	["Tool.precision.name"]    = "Précision",
	["Tool.precision.desc"]    = "Déplace et attache les objets au millimètre.",
	["Tool.precision.0"]       = "Clic gauche : déplacer / appliquer | Clic droit : pousser | R : tirer",
	["Tool.precision.1"]       = "Vise le second objet. Si c'est activé, le premier s'y déplace. (Change d'arme pour annuler.)",
	["Tool.precision.2"]       = "Rotation : tourne à gauche ou à droite pour faire pivoter l'objet (R ou clic droit pour les autres axes).",

	["tool.keypad_willox.name"] = "Keypad",
	["tool.keypad_willox.0"]    = "Clic gauche : poser | Clic droit : mettre à jour",
	["tool.keypad_willox.desc"] = "Pose un keypad pour protéger un accès.",
	["tool.keypad_willox_wire.name"] = "Keypad (Wire)",
	["tool.keypad_willox_wire.0"]    = "Clic gauche : poser | Clic droit : mettre à jour",
	["tool.keypad_willox_wire.desc"] = "Pose un keypad pour protéger un accès.",
	["Undone_Keypad"]          = "Keypad annulé",
	["Cleanup_keypads"]        = "Keypads",
	["Cleaned_keypads"]        = "Tous les keypads sont retirés.",
	["SBoxLimit_keypads"]      = "Tu as atteint la limite de keypads !",

	["Tool.advdupe2.name"]            = "Duplicateur avancé",
	["Tool.advdupe2.desc"]            = "Copie et colle des constructions.",
	["Tool.advdupe2.left"]            = "Coller",
	["Tool.advdupe2.right"]           = "Copier",
	["Tool.advdupe2.right_world"]     = "Vise le sol pour tout sélectionner ou désélectionner",
	["Tool.advdupe2.right_shift"]     = "Maj pour copier une zone",
	["Tool.advdupe2.right_alt"]       = "Copier une zone",
	["Tool.advdupe2.reload_alt"]      = "Sauvegarder une zone automatiquement",
	["Tool.advdupe2.right_shift_alt"] = "Maj pour annuler",
	["Undone_AdvDupe2"]               = "Collage annulé",
}





local function francaisDuJeu()
	local cv = GetConVar("gmod_language")
	if cv and cv:GetString() == "fr" then return 0 end
	local n = 0
	local dossier = "resource/localization/fr/"
	for _, f in ipairs(file.Find(dossier .. "*.properties", "GAME") or {}) do
		local texte = file.Read(dossier .. f, "GAME") or ""
		texte = texte:gsub("^\239\187\191", "")
		for ligne in texte:gmatch("[^\r\n]+") do
			local cle, valeur = ligne:match("^%s*([^#=%s][^=]-)%s*=%s*(.-)%s*$")
			if cle and valeur ~= "" then
				language.Add(cle, valeur)
				n = n + 1
			end
		end
	end
	return n
end

local function outils()
	for cle, texte in pairs(N.TextesOutils) do language.Add(cle, texte) end
	local swep = weapons.GetStored("gmod_tool")
	local t = swep and swep.Tool
	if not t then return end
	for mode, nom in pairs(N.Outils) do
		if t[mode] then t[mode].Name = nom end
	end


	if t.advdupe2 and t.kvn_duplicateur then
		t.advdupe2.AddToMenu = GetGlobalBool("kvn_dupe_ancien_ouvert", false)
	end
end

hook.Add("InitPostEntity", "kaven_noms_client", function()
	francaisDuJeu()
	outils()
end)

hook.Add("PreReloadToolsMenu", "kaven_noms_client", outils)

