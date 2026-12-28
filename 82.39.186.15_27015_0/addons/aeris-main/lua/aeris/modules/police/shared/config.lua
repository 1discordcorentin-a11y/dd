-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/shared/config.lua
Aeris.Police.Config = {
	TerminalClass = "ent_aeris_police_terminal",
	TerminalDistance = 130,
	FieldDistance = 130,

	Grades = {
		"Recrue",
		"Agent",
		"Lieutenant",
		"Commissaire",
	},

	Permissions = {
		EditAnyReport = 3,
		DeleteReport = 4,
		ManageWanted = 2,
		ManageComplaints = 2,
		Jail = 1,
		Release = 2,
		Recruit = 3,
	},

	Equipment = {
		menottes = "aeris_menottes",
		voltorbe_police = "aeris_police_voltorbe",
	},

	Reasons = {
		"Vol",
		"Agression",
		"Combat illégal",
		"Capture forcée",
		"Maltraitance de Pokémon",
		"Refus d'obtempérer",
		"Trouble à l'ordre public",
		"Dégradation",
		"Intrusion",
		"Escroquerie",
		"Trafic d'objets",
		"Usurpation d'identité",
	},

	Sanctions = {
		"Aucune",
		"Avertissement",
		"Amende",
		"Cellule",
		"Amende et cellule",
	},

	Dangers = {
		"Faible",
		"Modéré",
		"Élevé",
	},

	Limits = {
		Reasons = 6,
		Agents = 6,
		Story = 1500,
		MinStory = 10,
		WantedReason = 120,
		ComplaintTarget = 60,
		ComplaintText = 600,
		MinComplaint = 20,
		Backup = 100,
	},

	Fine = {
		Min = 50,
		Max = 10000,
		Suggestions = {250, 500, 1000, 2500},
		AnswerTime = 60,
		Cooldown = 5,
	},

	Jail = {
		Minutes = {2, 5, 10, 15},
		Radius = 150,
		StationDistance = 1500,
		SaveInterval = 15,
	},

	Alert = {
		Duration = 180,
		ReachDistance = 200,
		Cooldown = 30,
	},

	ComplaintCooldown = 300,
	BadgeCooldown = 3,
	DraftReuseTime = 1800,
	NearbyAgents = 600,
	EventRetentionDays = 60,
	PageSize = 30,

	EventTypes = {
		{id = "arrest", name = "Interpellations"},
		{id = "report", name = "Rapports"},
		{id = "fine", name = "Amendes"},
		{id = "jail", name = "Cellules"},
		{id = "wanted", name = "Avis"},
		{id = "alert", name = "Appels"},
		{id = "complaint", name = "Plaintes"},
		{id = "staff", name = "Effectifs"},
	},
}

