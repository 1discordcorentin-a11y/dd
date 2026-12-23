-- oink.industries
-- lua source: addons/scp_career/lua/scp_career/sh_config.lua
--[[-------------------------------------------------------------------------
	SCP Career - Configuration
---------------------------------------------------------------------------]]
SCPC = SCPC or {}

SCPC.Config = {
	--[[ Progression
		Chaque département a son propre temps / niveau (clé = dept.id, pas le nom).
		Niveau global = temps de jeu total (affichage seul, pas de barre XP).
		Durée N → N+1 = BaseMinutes * Growth^(N-1)  (Growth = 1 → linéaire).
		Avec BaseMinutes = 60, Growth = 1 :
			Nv2 = 1h   Nv3 = 2h   Nv10 = 9h   Nv20 = 19h   Nv50 = 49h
	]]
	BaseMinutes    = 60, -- 1 heure par niveau
	Growth         = 1,  -- linéaire
	MaxLevel       = 100,
	PointsPerLevel = 1,

	TickInterval = 60,   -- secondes entre deux ajouts de temps de jeu
	AFKCheck     = true, -- pas de temps gagné si LD_AFK marque le joueur AFK
	SaveInterval = 300,  -- sauvegarde périodique des joueurs modifiés

	-- Touches
	OpenKey      = false, -- raccourci clavier de l'arbre de carrière désactivé
	AdminKey     = KEY_F6, -- editeur d'arbre (SCPC_Admin / superadmin)
	ChatCommands = { ["!carriere"] = true, ["/carriere"] = true, ["!career"] = true },
	ChatMessages = true,   -- notifications aussi dans le chat

	-- Editeur + commandes admin : permission SAM SCPC_Admin (defaut superadmin)
	IsAdmin = function(ply)
		if not IsValid(ply) then return false end
		if ply.HasPermission and ply:HasPermission("SCPC_Admin") then return true end
		if CAMI and CAMI.PlayerHasAccess then
			return CAMI.PlayerHasAccess(ply, "SCPC_Admin", nil, nil, { Fallback = "superadmin" })
		end
		return ply:IsSuperAdmin()
	end,
	-- true = les superadmins peuvent prendre un job verrouillé
	AdminBypass = false,

	-- ConVar serveur `scpc_bypass_unlocks` (replicated) : beta — tout le monde
	-- peut prendre / voir tous les métiers de l'arbre sans déblocage carrière.
	-- Voir SCPC.BypassUnlocks() dans sh_core.lua.

	Snap = 20, -- grille d'aimantation des jobs dans l'éditeur (pixels)
}

-- Noms d'affichage canoniques (alignés catégories DarkRP LockDown).
-- Utilisés par DefaultTree + migration Sanitize des anciens libellés.
SCPC.DeptDisplayNames = {
	science = "Scientifique",
	security = "Sécurité",
	administration = "Administratif",
	logistics = "Opérations",
	scp = "SCP",
	other = "Autres",
}

-- Anciens noms → remplacés au chargement / sauvegarde de l'arbre
SCPC.DeptLegacyNames = {
	science = {
		["Département Scientifique"] = true,
		["Science"] = true,
	},
	administration = {
		["Administration"] = true,
	},
	logistics = {
		["Logistique"] = true,
	},
	scp = {
		["Entités SCP"] = true,
	},
}

SCPC.ScienceDivisions = {
	{ id = "bio", name = "Biologie", icon = "biologie" },
	{ id = "chm", name = "Chimie", icon = "chimie" },
	{ id = "num", name = "Sciences numériques", icon = "numerique" },
	{ id = "phy", name = "Physique", icon = "physique" },
	{ id = "eng", name = "Ingénierie", icon = "ingenierie" },
	{ id = "soc", name = "Sciences sociales", icon = "social" },
}

SCPC.ScienceDivisionById = { common = true }
for _, division in ipairs(SCPC.ScienceDivisions) do
	division.material = "ld_content/icons/science_" .. division.icon .. ".png"
	SCPC.ScienceDivisionById[division.id] = division
end

SCPC.Shapes   = { "circle", "square", "diamond", "hexagon", "pentagon" }
SCPC.Patterns = { "grid", "dots", "lines", "hex", "circuit", "noise" }

--[[-------------------------------------------------------------------------
	Arbre par défaut (créé au premier lancement, ou avec "scpc_loaddefault").
	job = commande OU nom exact du job DarkRP.
	Ensuite tout se modifie en jeu avec l'éditeur (F6).
---------------------------------------------------------------------------]]
local nodes = {}
local function N(id, dept, job, label, cost, parents, shape, icon, x, y, desc, extra)
	local n = { id = id, dept = dept, job = job, label = label, cost = cost, parents = parents,
		shape = shape, icon = "icon16/" .. icon .. ".png", x = x, y = y, desc = desc, all = true, line = "solid" }
	if extra then for k, v in pairs(extra) do n[k] = v end end
	nodes[#nodes + 1] = n
end
local DASH = { line = "dashed" }

-- Les grades scientifiques sont ajoutés à l'arbre par le serveur.
N(1, "science", "assistant", "", 1, {}, "circle", "user", 100, 100, "")
N(6, "science", "superviseur", "", 1, {}, "circle", "star", 1400, 100, "")
-- Sécurité
N(7,  "security", "Recrue Sécurité",     "Recrue Sécurité",    0, {},        "circle",   "user",          300, 100, "Nouvelle recrue. Accès zones communes.")
N(8,  "security", "Agent de Sécurité",   "Agent de Sécurité",  2, { 7 },     "square",   "shield",        200, 280, "Garde les couloirs. Formé aux protocoles de confinement.")
N(9,  "security", "Garde Armé",          "Garde Armé",         3, { 8 },     "square",   "gun",           100, 460, "Armement lourd autorisé.\nIntervention en cas de brèche.")
N(10, "security", "Unité Tactique",      "Unité Tactique",     4, { 9 },     "diamond",  "bomb",          100, 640, "Spécialiste neutralisations.\nÉquipement militaire avancé.", DASH)
N(11, "security", "Lieutenant Sécurité", "Lieutenant",         4, { 8 },     "pentagon", "medal_gold_1",  400, 460, "Commande une escouade.\nPeut déclencher les protocoles d'urgence.")
N(12, "security", "Capitaine Sécurité",  "Capitaine",          7, { 10, 11 }, "hexagon", "star",          270, 800, "Chef des forces de sécurité.\nAutorité sur toutes les unités.")
-- Administration
N(13, "administration", "Commis Administratif", "Commis",              0, {},     "circle",   "page",        300, 100, "Gestion des documents et archives.\nAccès dossiers non-classifiés.")
N(14, "administration", "Analyste",             "Analyste",            2, { 13 }, "square",   "chart_curve", 300, 280, "Analyse les rapports d'incidents.\nConseille les supérieurs.")
N(15, "administration", "Agent Administratif",  "Agent Administratif", 3, { 14 }, "diamond",  "folder_user", 180, 460, "Représentant officiel de la Fondation.\nPeut signer des autorisations.")
N(16, "administration", "Directeur Adjoint",    "Directeur Adjoint",   5, { 15 }, "pentagon", "user_suit",   300, 640, "Second de la direction du site.\nAccès à toutes les zones administratives.")
N(17, "administration", "Directeur de Site",    "Directeur de Site",   9, { 16 }, "hexagon",  "building",    300, 820, "Autorité suprême sur le site.\nContrôle absolu sur toutes les opérations.")
-- Opérations (id stable: logistics)
N(18, "logistics", "Technicien",              "Technicien",        0, {},         "circle",   "wrench", 300, 100, "Maintenance des installations. Réparations basiques.")
N(19, "logistics", "Agent Approvisionnement", "Approvisionnement", 2, { 18 },     "square",   "box",    140, 280, "Gère les stocks et la distribution.\nAccès aux entrepôts.", DASH)
N(20, "logistics", "Ingénieur",               "Ingénieur",         3, { 18 },     "diamond",  "cog",    460, 280, "Conception et maintenance avancée.\nIntervention sur systèmes critiques.")
N(21, "logistics", "Médecin",                 "Médecin",           3, { 19 },     "circle",   "heart",  140, 460, "Soins du personnel.\nGestion des expositions aux anomalies.")
N(22, "logistics", "Chef Logistique",         "Chef Logistique",   6, { 20, 21 }, "pentagon", "lorry",  300, 640, "Supervision de toute la chaîne logistique.\nCoordination inter-départements.")
-- Entités SCP
N(23, "scp", "SCP-173", "SCP-173", 5, {},         "circle",   "eye",         150, 150, "La Sculpture.\nNe peut se déplacer que si non observé.\nClasse : Euclide.", { color = { 200, 180, 140 } })
N(24, "scp", "SCP-049", "SCP-049", 5, {},         "diamond",  "user_gray",   420, 150, "Le Médecin de la Peste.\nCapacité de réanimation.\nClasse : Euclide.", { color = { 80, 200, 120 }, line = "dashed" })
N(25, "scp", "SCP-096", "SCP-096", 6, { 23 },     "square",   "exclamation", 150, 370, "L'Être Timide.\nRéaction violente si son visage est observé.\nClasse : Euclide.", { color = { 200, 100, 100 } })
N(26, "scp", "SCP-106", "SCP-106", 7, { 24 },     "hexagon",  "lightning",   420, 370, "L'Ancien.\nCapacité de traverser la matière solide.\nClasse : Keter.", { color = { 120, 80, 200 }, line = "dashed" })
N(27, "scp", "SCP-939", "SCP-939", 8, { 25, 26 }, "pentagon", "sound",       280, 580, "Avec Beaucoup de Voix.\nImite la voix humaine.\nClasse : Keter.", { color = { 200, 140, 0 } })
-- Autres
N(28, "other", "Citoyen",       "Citoyen",       0, {},     "circle",   "user",            300, 120, "Personnel civil non-classifié.\nAccès limité aux zones communes.")
N(29, "other", "Journaliste",   "Journaliste",   2, { 28 }, "square",   "page_white_text", 160, 310, "Accrédité presse. Documentation officielle.", DASH)
N(30, "other", "Insurgé Chaos", "Insurgé Chaos", 4, { 28 }, "diamond",  "bomb",            440, 310, "Membre de l'Insurrection du Chaos.\nS'oppose aux opérations de la Fondation.", { color = { 220, 80, 0 }, line = "dashed" })
N(31, "other", "Agent GOC",     "Agent GOC",     5, { 28 }, "pentagon", "shield",          300, 490, "Coalition Mondiale de l'Occulte.\nNeutralise les anomalies indépendamment.", { color = { 0, 160, 220 } })

SCPC.DefaultTree = {
	version = 2,
	nextId = #nodes + 1,
	-- start = points offerts à chaque joueur dans ce département
	depts = {
		{ id = "science",        name = SCPC.DeptDisplayNames.science,        color = { 63, 168, 160 },  pattern = "grid",    start = 3 },
		{ id = "security",       name = SCPC.DeptDisplayNames.security,       color = { 59, 111, 160 },  pattern = "circuit", start = 3 },
		{ id = "administration", name = SCPC.DeptDisplayNames.administration, color = { 194, 59, 59 },   pattern = "lines",   start = 3 },
		{ id = "logistics",      name = SCPC.DeptDisplayNames.logistics,      color = { 212, 160, 23 },  pattern = "dots",    start = 3 },
		{ id = "scp",            name = SCPC.DeptDisplayNames.scp,            color = { 160, 36, 42 },   pattern = "hex",     start = 2 },
		{ id = "other",          name = SCPC.DeptDisplayNames.other,          color = { 150, 150, 150 }, pattern = "noise",   start = 3 },
	},
	nodes = nodes,
}

