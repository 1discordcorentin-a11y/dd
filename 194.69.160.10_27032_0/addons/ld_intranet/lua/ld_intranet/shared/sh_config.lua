-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_config.lua
-- LD Intranet · A.R.O.S. · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

LD_Intranet.Config = {
	-- Acces joueur: SWEP. SuperAdmin: aussi commandes intranet / aros
	WeaponClass = "weapon_ld_intranet",
	UseCooldown = 0.5,

	-- Historique alertes / news / agenda (hub departement)
	AlertHistoryLimit = 20,
	AlertHistoryHours = 24, -- affichage + purge DB au-dela
	NewsLimit = 15,
	-- Fenetre timeline hub (heures reelles)
	AgendaPastHours = 6,
	AgendaFutureHours = 24,
	AgendaListLimit = 80,
	AgendaDefaultDurationMin = 60,

	-- Jobs DarkRP (command) autorises a creer des evenements agenda (SA toujours OK)
	-- Completer selon le staff IC ; l'API serveur LD_Intranet.AgendaAdd reste ouverte aux addons.
	AgendaCreateCommands = {
		administrateur = true,
		ia = true,
		superviseur = true,
		ChefGarde = true,
		ae = true,
		logistique = true,
	},
	-- Admins GMod (IsAdmin) peuvent aussi creer
	AgendaCreateAdmins = true,

	-- Gestion alarmes tablette : direction du site et des pôles, IA, commandement IT.
	AlertManageCommands = {
		administrateur = true,
		ia = true,
		chefmtf = true,
		cs = true,
		logistique = true,
		superviseur = true,
	},
	-- Grades SAM autorisés quel que soit le métier DarkRP courant.
	AlertManageGroups = {
		["Modérateur"] = true,
		senior = true,
		administrateur = true,
		responsable = true,
	},

	-- Gestion escouades (module Securite)
	SquadManageCommands = {
		cs = true,
		ChefGarde = true,
		chefmtf = true,
		ltnmtf = true,
		sgtmtf = true,
		ae = true,
		superviseur = true,
	},
	SquadManageAdmins = true,
	-- Categorie DarkRP des jobs assignables (exact match)
	SquadJobCategory = "Sécurité",
	SquadMaxCount = 12,
	SquadMaxMembers = 8,
	-- Sync canaux scp_radio (tag ld_squad:<id>, jobs categorie Securite uniquement)
	SquadRadioSync = true,
	SquadRadioPrefix = "Esc. ",
	SquadRadioColor = { 50, 130, 255 },
	SquadRadioTagPrefix = "ld_squad:",

	-- Gestion budget site reservee a l'Administrateur du site
	BudgetManageCommands = {
		administrateur = true,
	},
	-- Bouton UI : reset cooldown (admins GMod autorises a gerer le budget)
	BudgetClearCdAdmins = true,
	-- Cooldown entre deux changements de repartition (secondes)
	BudgetChangeCooldown = 900,
	-- Dotation site affichee (IC) — pas la liquidite DarkRP joueurs
	BudgetGlobalPool = 600000000,
	-- Fluctuation autour de la dotation (0.18 = ±18 %)
	BudgetGlobalFluctuation = 0.18,
	-- Intervalle de maj de la dotation (secondes)
	BudgetGlobalTick = 45,
	-- Statuts IC (id stable)
	SquadStatuses = {
		{ id = "ready", label = "Disponible", tone = "ok" },
		{ id = "patrol", label = "Patrouille", tone = "teal" },
		{ id = "response", label = "Intervention", tone = "warn" },
		-- violet distinct (info/teal = meme teinte, a eviter)
		{ id = "standby", label = "Stand-by", tone = "standby" },
		{ id = "offline", label = "Hors service", tone = "dim" },
		{ id = "research", label = "Experience", tone = "teal" },
	},

	-- Experiences recherche (stems: exact ou stem_*)
	ExperienceCreateStems = { "sci", "superviseur" },
	ExperienceAssistStems = { "assistant" },
	ExperienceValidateStems = { "superviseur" },
	ExperienceValidateAdmins = true,
	ExperienceStrictStems = { "superviseur" },
	ExperienceClassDStems = { "classed", "classedc" },
	ExperienceScienceCategory = "Scientifique",
	ExperienceDefaultScpClearance = 3,
	ExperienceValidateMinLevel = 8,
	ExperienceRequireProtocolApproval = false, -- true pour retablir la validation avant recrutement
	ExperienceFastTrackMinLevel = 5,
	ExperienceFastTrackMaxClearance = 2,
	ExperienceStandardMaxClearance = 3,
	-- Cout par niveau cible, de 1 a 10. Au-dela, le dernier cout se repete.
	ExperienceXPLevelCosts = { 60, 70, 80, 90, 100, 120, 140, 160, 180, 200 },
	ExperienceGrantBase = 20,
	ExperienceLeadMult = 1.5,
	ExperienceSelfValidateXP = 6,
	ExperienceReportBonus = 10,
	ExperienceMinDurationSec = 600,
	ExperienceWarnDurationSec = 600,
	ExperienceMaxLivePerLead = 1,
	ExperienceMaxLiveSite = 3,
	ExperienceEndCooldownSec = 60,
	ExperienceDCallTimeout = 90,
	ExperienceDRejoinCooldown = 180,
	ExperienceProtocolMax = 4000,
	ExperienceBoardCarouselSec = 10,

	-- Kill-switch nouveaux modules (false = pas d'onglet / net metier inerte)
	-- Soft-deps: ld_identity (wiki/Class-D), ld_docs (clearance), ld_armurerie (ledger)
	Modules = {
		map = true,
		posture = true,
		maint = true,
		dprogram = true,
		armory_ledger = true,
		security_careers = true,
		detention = false, -- casiers retires (peu d'interet IC)
		hr = true,
		scp_fiche = true,
		research_board = true,
		stock = false, -- desactive pour le moment
		wellness = true, -- minijeux "dev. personnel" + classements
	},

	-- Posture site : globaux (toutes zones) + exclusifs par zone
	-- Staff OOC = IsAdmin / categorie DarkRP "Staff"
	PostureGlobalStems = { "ia", "administrateur", "cs", "chefmtf" },
	PosturePenitencierStems = { "ChefGarde" }, -- uniquement zone penitencier
	PostureResearchStems = { "superviseur" }, -- uniquement zone rech
	PostureManageAdmins = true,

	-- Tickets maintenance (ops)
	MaintCreateStems = { "tech", "techs", "logistique", "ae", "superviseur" },
	MaintAssignStems = { "tech", "techs", "logistique", "ae", "superviseur" },
	MaintManageAdmins = true,

	-- Programme penitencier (boucle longue, chaque action <= BlockMax)
	DProgramManageStems = { "cs", "ChefGarde", "ae", "superviseur", "chefmtf", "ltnmtf" },
	DProgramChoreStems = { "tech", "techs", "logistique", "udd", "ae", "superviseur" },
	DProgramClassDStems = { "classed", "classedc" },
	DProgramManageAdmins = true,
	-- Boucle complete (minutes reelles) ; chaque bloc est plafonne a BlockMaxMin
	DProgramCyclePeriodMin = 120,
	DProgramBlockMaxMin = 20,

	-- Armurerie ledger (vue IC)
	ArmoryLedgerManageStems = { "cs", "ChefGarde", "ae", "chefmtf", "superviseur" },
	ArmoryLedgerManageAdmins = true,

	-- Detention / casiers
	DetentionManageStems = { "cs", "ChefGarde", "ae", "superviseur", "chefmtf" },
	DetentionManageAdmins = true,

	-- RH / fiches personnel IC (warns staff OOC = hors module)
	-- Defauts ; SuperAdmin peut modifier in-game (RH → Droits jobs), persiste sv.db
	HrManageStems = { "ae", "superviseur" },
	-- Commentaires + signalements IC (CS / MTF / AE)
	HrReportStems = { "cs", "ChefGarde", "ae", "chefmtf", "ltnmtf", "sgtmtf", "superviseur" },
	HrWarnStems = { "cs", "ChefGarde", "ae", "chefmtf", "ltnmtf", "sgtmtf", "superviseur" }, -- compat
	HrManageAdmins = true,

	-- Fiches SCP (catalogue meta)
	ScpFicheManageStems = { "sci", "superviseur" },
	-- Suppression + changement accreditation : SA + superviseur
	ScpFicheEditStems = { "superviseur" },
	ScpFicheManageAdmins = true,
	ScpWikiUrlPattern = "https://fondationscp.wikidot.com/scp-%s",

	-- Stocks / logistique
	StockManageStems = { "logistique", "ae", "superviseur" },
	StockRequestStems = { "sci", "tech", "techs", "assistant", "cs", "ChefGarde", "ae" },
	StockManageAdmins = true,

	-- Presets alarmes rapides (icone = ld_content/icons/<name>.png)
	AlertPresets = {
		{
			id = "info",
			label = "Avis",
			text = "AVIS SITE — Consultez votre tablette A.R.O.S.",
			severity = 1,
			alarmLevel = 1,
			color = "teal",
			icon = "bell",
		},
		{
			id = "yellow",
			label = "Code Jaune",
			text = "CODE JAUNE — Restriction sectorielle en cours",
			severity = 2,
			alarmLevel = 2,
			color = "warn",
			icon = "signal-bars",
		},
		{
			id = "red",
			label = "Code Rouge",
			text = "CODE ROUGE — Confinement total du site",
			severity = 3,
			alarmLevel = 3,
			color = "danger",
			icon = "lock",
		},
		{
			id = "lockdown",
			label = "Quarantaine",
			text = "QUARANTAINE — Suivez les consignes de la Sécurité.",
			severity = 3,
			color = "danger",
			protocol = true,
		},
		{
			id = "evac",
			label = "Évacuation classe B et supérieure",
			text = "ÉVACUATION — Personnel de classe B et supérieure, suivez les consignes de la Sécurité.",
			severity = 3,
			color = "danger",
			protocol = true,
		},
		{
			id = "drill",
			label = "Exercice",
			text = "EXERCICE — Simulation alerte, pas d'urgence réelle",
			severity = 0,
			color = "info",
			icon = "cellphone",
		},
	},
}

--[[
Departements A.R.O.S. (ids stables pour agenda / filtres / hub).
hub=false : pas sur le radial tablette (agenda / filtres seulement).
]]
LD_Intranet.Departments = {
	admin = {
		id = "admin",
		title = "Administration",
		short = "Admin",
		blurb = "Personnel, procédures et gouvernance du site.",
		color = Color(194, 59, 59), -- rouge
	},
	secu = {
		id = "secu",
		title = "Sécurité",
		short = "Sécurité",
		blurb = "Accès, protocoles et posture de confinement.",
		color = Color(52, 118, 210), -- bleu securite
	},
	rech = {
		id = "rech",
		title = "Recherche",
		short = "Recherche",
		blurb = "Documentation scientifique et projets de containment.",
		color = Color(72, 148, 148),
	},
	ops = {
		id = "ops",
		title = "Opérations",
		short = "Ops",
		blurb = "Coordination terrain, planning et logistique.",
		color = Color(212, 160, 23), -- jaune
	},
	meta = {
		id = "meta",
		title = "META",
		short = "META",
		blurb = "Infos staff, events et annonces hors-RP.",
		color = Color(168, 120, 196), -- violet staff
		hub = false,
	},
}

-- L agenda utilise les commandes exactes des six divisions scientifiques.
for _, domain in ipairs({ "bio", "chm", "num", "phy", "eng", "soc" }) do
	for grade = 1, 9 do
		local command = string.format("sci_%s_%02d", domain, grade)
		LD_Intranet.Config.AgendaCreateCommands[command] = true
	end
end

-- Hub radial tablette (4 depts IC)
LD_Intranet.DeptOrder = { "admin", "secu", "rech", "ops" }
-- Agenda : filtres + creation (inclut META staff)
LD_Intranet.AgendaDeptOrder = { "admin", "secu", "rech", "ops", "meta" }

