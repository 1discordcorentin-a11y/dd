-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/shared/config.lua
Aeris.StaffMenu.Config = Aeris.StaffMenu.Config or {}

local CFG = Aeris.StaffMenu.Config

CFG.BaseRank = "user"
CFG.ManagePermissions = {"manage_bans", "manage_players", "manage_ranks", "manage_config"}
CFG.MaxCommandLength = 450
CFG.MaxChoices = 200

CFG.Groups = {
	{
		name = "Dons",
		aligned = true,
		sections = {
			{name = "Argent", commands = {"addmoney", false, "setmoney"}},
			{name = "Diamants", commands = {"adddiamonds", "removediamonds", "setdiamonds"}},
			{name = "Diamants pour tous", commands = {"givealldiamonds"}},
			{name = "Objets", commands = {"giveitem", "removeitem", "lookinventory"}},
			{name = "Armes", commands = {"give", false, "giveammo"}},
			{name = "Caisse DarkRP", commands = {"shipment"}}
		}
	},
	{
		name = "Niveaux et points",
		aligned = true,
		sections = {
			{name = "Niveau du Pokémon", commands = {"addpokemonlevel", "setpokemonlevel"}},
			{name = "XP du Pokémon", commands = {"addpokemonxp"}},
			{name = "Niveau global", commands = {"addlevel", "setlevel"}},
			{name = "XP globale", commands = {"addexp", "setxp"}},
			{name = "Points de compétence", commands = {"addsp", "setsp"}},
			{name = "Points EV", commands = {"addevpoints", "setevpoints"}},
			{name = "Tokens IV", commands = {"addivtokens", "setivtokens"}},
			{name = "Tokens nature", commands = {"addnaturetokens", "setnaturetokens"}}
		}
	},
	{
		name = "Pokémon et personnage",
		sections = {
			{name = "Pokémon joué", commands = {"unlockpoke", "changepoke", "clearsurnom"}},
			{name = "Équipe du dresseur", commands = {"removefromteam", "resetpokemonslot", "unlinkpokemon"}},
			{name = "Personnage", commands = {"forcename", "setjob", "deletechar"}}
		}
	},
	{
		name = "Sanctions",
		sections = {
			{name = "Expulsion", commands = {"kick"}},
			{name = "Bannissement", commands = {"ban", "banid", "unban"}},
			{name = "Cage", commands = {"jail", "unjail"}},
			{name = "Chat", commands = {"mute", "unmute"}},
			{name = "Micro", commands = {"gag", "ungag"}},
			{name = "Votes", commands = {"votekick", "voteban", "votemute"}}
		}
	},
	{
		name = "Déplacement",
		sections = {
			{name = "Téléportation", commands = {"goto", "bring", "return"}},
			{name = "Joueur", commands = {"respawn", "exit", "noclip"}}
		}
	},
	{
		name = "État du joueur",
		sections = {
			{name = "Santé", commands = {"hp", "armor"}},
			{name = "Gel", commands = {"freeze", "unfreeze"}},
			{name = "Invincibilité", commands = {"god", "ungod"}},
			{name = "Minimum de 1 PV", commands = {"buddha", "unbuddha"}},
			{name = "Visibilité", commands = {"cloak", "uncloak"}},
			{name = "Feu", commands = {"ignite", "unignite"}},
			{name = "Punition", commands = {"slap", "slay", "strip"}},
			{name = "Apparence", commands = {"scale", "setmodel"}},
			{name = "Temps de jeu", commands = {"time"}}
		}
	},
	{
		name = "Messages",
		sections = {
			{name = "Écrire", commands = {"pm", "asay", "astuce"}},
			{name = "Astuces automatiques", commands = {"astuces"}},
			{name = "Vote", commands = {"vote", "endvote"}}
		}
	},
	{
		name = "Boss et camps",
		sections = {
			{name = "Combat de boss", commands = {"startboss", "stopboss", "togglebosses"}},
			{name = "Portails de boss", commands = {"addboss", "removeboss", "listboss"}},
			{name = "Salle de boss", commands = {"setbossarena"}},
			{name = "Mini-event", commands = {"startevent", "stopevent"}},
			{name = "Camps", commands = {"addcamp", "removecamp", "listcamps"}},
			{name = "Camp à thème", commands = {"addbiome"}}
		}
	},
	{
		name = "Police",
		sections = {
			{name = "Policier", commands = {"setpolice"}},
			{name = "Bornes", commands = {"addpoliceterminal", "removepoliceterminal"}},
			{name = "Cellules", commands = {"addpolicecell", "removepolicecell", "setpolicerelease"}},
			{name = "Prison DarkRP", commands = {"arrest", "unarrest"}},
			{name = "Positions de prison", commands = {"addjailpos", "setjailpos"}}
		}
	},
	{
		name = "Académie",
		sections = {
			{name = "Professeur", commands = {"professeur"}},
			{name = "Tableaux", commands = {"addtableau", "removetableau"}}
		}
	},
	{
		name = "Animation",
		sections = {
			{name = "Mes niveaux", commands = {"animlevel", "animpokemonlevel", "animsp"}},
			{name = "Mes dons", commands = {"animitem", "animmoney"}},
			{name = "Mon apparence", commands = {"animpoke", "modele"}}
		}
	},
	{
		name = "Météo et heure",
		sections = {
			{name = "Météo", commands = {"meteo", "meteoreset", "meteoinfo"}},
			{name = "Heure", commands = {"heure"}},
			{name = "Volcan", commands = {"eruption"}}
		}
	},
	{
		name = "Serveur",
		sections = {
			{name = "Outils", commands = {"logs", "equilibrage"}},
			{name = "Map", commands = {"map", "votemap"}},
			{name = "Redémarrage", commands = {"maprestart", "mapreset"}},
			{name = "Nettoyage", commands = {"cleardecals", "stopsound", "freezeprops"}},
			{name = "Portes", commands = {"selldoor", "sellall"}},
			{name = "Mode admin SAM", commands = {"admin", "unadmin"}}
		}
	},
	{
		name = "Rangs",
		sections = {
			{name = "Rang", commands = {"setrank", "setrankid"}}
		}
	}
}

CFG.ShortLabels = {
	addmoney = "Donner",
	setmoney = "Régler",
	adddiamonds = "Donner",
	removediamonds = "Retirer",
	setdiamonds = "Régler",
	givealldiamonds = "Donner",
	giveitem = "Donner",
	removeitem = "Retirer",
	lookinventory = "Voir l'inventaire",
	give = "Donner",
	strip = "Désarmer",
	giveammo = "Munitions",
	shipment = "Faire apparaître",
	addpokemonlevel = "Ajouter",
	setpokemonlevel = "Régler",
	addpokemonxp = "Ajouter",
	addlevel = "Ajouter",
	setlevel = "Régler",
	addexp = "Ajouter",
	setxp = "Régler",
	addsp = "Ajouter",
	setsp = "Régler",
	addevpoints = "Ajouter",
	setevpoints = "Régler",
	addivtokens = "Ajouter",
	setivtokens = "Régler",
	addnaturetokens = "Ajouter",
	setnaturetokens = "Régler",
	unlockpoke = "Débloquer",
	changepoke = "Changer",
	clearsurnom = "Effacer surnom",
	removefromteam = "Retirer",
	resetpokemonslot = "Vider un slot",
	unlinkpokemon = "Délier",
	forcename = "Changer le nom",
	setjob = "Changer métier",
	deletechar = "Supprimer",
	kick = "Expulser",
	ban = "Bannir",
	banid = "Bannir un ID",
	unban = "Débannir",
	jail = "Enfermer",
	unjail = "Libérer",
	mute = "Couper",
	unmute = "Rendre",
	gag = "Couper",
	ungag = "Rendre",
	votekick = "Expulser",
	voteban = "Bannir",
	votemute = "Faire taire",
	["goto"] = "Aller à",
	bring = "Amener",
	["return"] = "Renvoyer",
	respawn = "Réapparaître",
	exit = "Sortir véhicule",
	noclip = "Noclip",
	hp = "Régler PV",
	armor = "Régler armure",
	god = "Activer",
	ungod = "Retirer",
	buddha = "Activer",
	unbuddha = "Retirer",
	cloak = "Invisible",
	uncloak = "Visible",
	scale = "Taille",
	setmodel = "Modèle",
	time = "Voir",
	pm = "À un joueur",
	asay = "Au staff",
	astuce = "À tout le monde",
	astuces = "Gérer",
	vote = "Lancer",
	endvote = "Arrêter",
	startboss = "Lancer",
	stopboss = "Tout arrêter",
	startevent = "Lancer",
	stopevent = "Arrêter",
	togglebosses = "Activer / couper",
	addboss = "Placer",
	removeboss = "Supprimer",
	listboss = "Liste",
	setbossarena = "Placer",
	addcamp = "Placer",
	removecamp = "Supprimer",
	listcamps = "Liste",
	addbiome = "Placer",
	setpolice = "Nommer",
	addpoliceterminal = "Placer",
	removepoliceterminal = "Supprimer",
	addpolicecell = "Placer",
	removepolicecell = "Supprimer",
	setpolicerelease = "Placer la sortie",
	arrest = "Arrêter",
	unarrest = "Relâcher",
	addjailpos = "Ajouter",
	setjailpos = "Remplacer",
	professeur = "Nommer / retirer",
	addtableau = "Accrocher",
	removetableau = "Supprimer",
	animlevel = "Niveaux",
	animpokemonlevel = "Niveaux Pokémon",
	animsp = "Compétence",
	animitem = "Objet",
	animmoney = "Argent",
	animpoke = "Pokémon",
	modele = "Modèle",
	meteo = "Forcer",
	meteoreset = "Relancer",
	meteoinfo = "Voir",
	heure = "Régler",
	eruption = "Éruption",
	logs = "Journal",
	equilibrage = "Équilibrage",
	map = "Changer",
	votemap = "Lancer un vote",
	maprestart = "Relancer",
	mapreset = "Remettre à zéro",
	cleardecals = "Traces et corps",
	stopsound = "Sons",
	freezeprops = "Figer objets",
	selldoor = "Libérer la visée",
	sellall = "Tout libérer",
	admin = "Activer",
	unadmin = "Couper",
	setrank = "D'un joueur",
	setrankid = "D'un SteamID"
}

CFG.Labels = {
	kick = "Expulser un joueur",
	ban = "Bannir un joueur",
	banid = "Bannir un SteamID",
	unban = "Débannir un SteamID",
	jail = "Mettre en cage",
	unjail = "Sortir de la cage",
	mute = "Couper le chat d'un joueur",
	unmute = "Rendre le chat",
	gag = "Couper le micro d'un joueur",
	ungag = "Rendre le micro",
	votekick = "Vote pour expulser",
	voteban = "Vote pour bannir",
	votemute = "Vote pour couper la parole",
	["goto"] = "Aller à un joueur",
	bring = "Amener à soi",
	["return"] = "Renvoyer à sa place",
	noclip = "Activer ou couper le noclip",
	exit = "Sortir d'un véhicule",
	respawn = "Faire réapparaître",
	hp = "Régler les PV",
	armor = "Régler l'armure",
	freeze = "Geler",
	unfreeze = "Dégeler",
	god = "Rendre invincible",
	ungod = "Retirer l'invincibilité",
	buddha = "Empêcher de mourir (1 PV minimum)",
	unbuddha = "Retirer le minimum de 1 PV",
	cloak = "Rendre invisible",
	uncloak = "Rendre visible",
	slay = "Tuer",
	slap = "Gifler",
	ignite = "Enflammer",
	unignite = "Éteindre",
	strip = "Retirer les armes",
	scale = "Changer la taille",
	setmodel = "Changer le modèle",
	give = "Donner une arme ou une entité",
	giveammo = "Donner des munitions",
	setmoney = "Régler l'argent",
	addmoney = "Donner de l'argent",
	forcename = "Changer le nom RP",
	setjob = "Changer le métier",
	time = "Voir le temps de jeu",
	arrest = "Arrêter (DarkRP)",
	unarrest = "Relâcher (DarkRP)",
	setjailpos = "Remplacer les positions de prison",
	addjailpos = "Ajouter une position de prison",
	selldoor = "Libérer la porte visée",
	sellall = "Libérer toutes les portes d'un joueur",
	shipment = "Faire apparaître une caisse",
	pm = "Message privé",
	asay = "Écrire au staff",
	vote = "Lancer un vote",
	endvote = "Arrêter le vote",
	map = "Changer de map",
	votemap = "Vote pour changer de map",
	maprestart = "Relancer la map",
	mapreset = "Remettre la map à zéro",
	cleardecals = "Effacer les traces et les corps",
	stopsound = "Arrêter tous les sons",
	freezeprops = "Figer les objets",
	admin = "Activer le mode admin de SAM",
	unadmin = "Couper le mode admin de SAM",
	setrank = "Changer le rang d'un joueur",
	setrankid = "Changer le rang d'un SteamID",
	addtableau = "Accrocher un tableau",
	removetableau = "Supprimer le tableau proche",
	professeur = "Nommer ou retirer un professeur",
	togglebosses = "Activer ou couper les boss",
	addboss = "Placer un portail de boss",
	removeboss = "Supprimer le portail proche",
	listboss = "Liste des portails de boss",
	startboss = "Lancer le boss proche",
	stopboss = "Arrêter les combats de boss",
	setbossarena = "Placer la salle de boss",
	startevent = "Lancer un mini-event",
	stopevent = "Arrêter le mini-event",
	addcamp = "Placer un camp",
	addbiome = "Placer un camp à thème",
	removecamp = "Supprimer le camp proche",
	listcamps = "Liste des camps",
	deletechar = "Supprimer un personnage",
	clearsurnom = "Effacer le surnom d'un Pokémon",
	equilibrage = "Équilibrage des attaques",
	giveitem = "Donner un objet",
	removeitem = "Retirer un objet",
	lookinventory = "Voir l'inventaire d'un joueur",
	addexp = "Ajouter de l'XP globale",
	addlevel = "Ajouter des niveaux globaux",
	addpokemonxp = "Ajouter de l'XP Pokémon",
	addpokemonlevel = "Ajouter des niveaux Pokémon",
	setxp = "Régler l'XP globale",
	setlevel = "Régler le niveau global",
	setpokemonlevel = "Régler le niveau du Pokémon",
	addsp = "Ajouter des points de compétence",
	setsp = "Régler les points de compétence",
	logs = "Journal du serveur",
	unlockpoke = "Débloquer un Pokémon",
	changepoke = "Changer le Pokémon",
	resetpokemonslot = "Vider un slot d'équipe",
	unlinkpokemon = "Délier de son dresseur",
	removefromteam = "Retirer un Pokémon de l'équipe",
	setpolice = "Nommer un policier",
	addpoliceterminal = "Placer une borne de police",
	removepoliceterminal = "Supprimer la borne proche",
	addpolicecell = "Placer une cellule",
	removepolicecell = "Supprimer la cellule proche",
	setpolicerelease = "Placer la sortie de prison",
	adddiamonds = "Ajouter des diamants",
	removediamonds = "Retirer des diamants",
	setdiamonds = "Régler les diamants",
	givealldiamonds = "Diamants à tout le monde",
	addivtokens = "Ajouter des tokens IV",
	setivtokens = "Régler les tokens IV",
	addnaturetokens = "Ajouter des tokens nature",
	setnaturetokens = "Régler les tokens nature",
	addevpoints = "Ajouter des points EV",
	setevpoints = "Régler les points EV",
	astuce = "Message à l'écran de tous",
	astuces = "Gérer les astuces",
	meteo = "Forcer la météo",
	meteoreset = "Relancer la météo",
	heure = "Régler l'heure",
	meteoinfo = "Météo en cours",
	animlevel = "Animation : niveaux",
	animpokemonlevel = "Animation : niveaux Pokémon",
	animsp = "Animation : points de compétence",
	animitem = "Animation : objet",
	animmoney = "Animation : argent",
	animpoke = "Animation : changer de Pokémon",
	modele = "Animation : changer de modèle",
	eruption = "Déclencher une éruption"
}

CFG.Gives = {
	addmoney = true,
	adddiamonds = true,
	givealldiamonds = true,
	giveitem = true,
	give = true,
	giveammo = true,
	shipment = true,
	addpokemonlevel = true,
	addpokemonxp = true,
	addlevel = true,
	addexp = true,
	addsp = true,
	addevpoints = true,
	addivtokens = true,
	addnaturetokens = true,
	unlockpoke = true
}

CFG.Dangerous = {
	kick = true,
	ban = true,
	banid = true,
	slay = true,
	strip = true,
	setrank = true,
	setrankid = true,
	setmoney = true,
	setdiamonds = true,
	removediamonds = true,
	givealldiamonds = true,
	removeitem = true,
	deletechar = true,
	changepoke = true,
	resetpokemonslot = true,
	removefromteam = true,
	unlinkpokemon = true,
	setxp = true,
	setlevel = true,
	setpokemonlevel = true,
	setsp = true,
	setivtokens = true,
	setnaturetokens = true,
	setevpoints = true,
	removeboss = true,
	stopboss = true,
	stopevent = true,
	togglebosses = true,
	removecamp = true,
	removepoliceterminal = true,
	removepolicecell = true,
	setjailpos = true,
	removetableau = true,
	sellall = true,
	map = true,
	maprestart = true,
	mapreset = true
}

CFG.ClosesMenu = {
	logs = true,
	equilibrage = true,
	astuces = true,
	lookinventory = true
}

CFG.Arguments = {
	player = "Joueur",
	rank = "Rang",
	length = "Durée",
	map = "Map",
	steamid = "SteamID",
	number = "Nombre",
	text = "Texte",
	reason = "Raison",
	message = "Message",
	amount = "Quantité",
	level = "Niveau",
	team_slot = "Emplacement dans l'équipe",
	montant = "Montant",
	count = "Quantité",
	damage = "Dégâts",
	seconds = "Secondes",
	time = "Secondes",
	model = "Modèle",
	job = "Métier",
	name = "Nom",
	weapon = "Arme",
	["weapon/entity"] = "Arme ou entité",
	title = "Question",
	option = "Réponse",
	gamemode = "Mode de jeu",
	classname = "Objet",
	pokemon_id = "Pokémon",
	type = "Météo",
	biome = "Biome"
}

CFG.Suggestions = {
	classname = function() return Aeris.Items end,
	pokemon_id = function() return Aeris.Config.Pokemons end,
	type = function() return Aeris.Weather.Config.Types end,
	biome = function() return Aeris.Weather.Config.Biomes end
}

CFG.Durations = {
	{label = "10 min", minutes = 10},
	{label = "1 h", minutes = 60},
	{label = "1 jour", minutes = 1440},
	{label = "1 semaine", minutes = 10080},
	{label = "1 mois", minutes = 43800},
	{label = "Définitif", minutes = 0}
}

CFG.DurationUnits = {
	{one = "an", many = "ans", minutes = 525600},
	{one = "mois", many = "mois", minutes = 43800},
	{one = "jour", many = "jours", minutes = 1440},
	{one = "heure", many = "heures", minutes = 60},
	{one = "minute", many = "minutes", minutes = 1}
}

CFG.DurationAliases = {
	min = "m",
	j = "d",
	jour = "d",
	jours = "d",
	s = "w",
	sem = "w",
	semaine = "w",
	semaines = "w",
	heure = "h",
	heures = "h",
	minutes = "m",
	mois = "mo",
	a = "y",
	an = "y",
	ans = "y"
}

CFG.QuickActions = {
	{
		title = "Déplacement",
		actions = {
			{command = "goto", label = "Aller à"},
			{command = "bring", label = "Amener"},
			{command = "return", label = "Renvoyer"}
		}
	},
	{
		title = "État",
		actions = {
			{
				command = "hp",
				label = "Soigner",
				arguments = function(target) return target:GetMaxHealth() end
			},
			{command = "respawn", label = "Faire réapparaître"},
			{
				command = "freeze",
				label = "Geler",
				visible = function(target) return not target:sam_get_nwvar("frozen") end
			},
			{
				command = "unfreeze",
				label = "Dégeler",
				visible = function(target) return target:sam_get_nwvar("frozen") end
			}
		}
	},
	{
		title = "Parole",
		actions = {
			{command = "pm", label = "Message privé", form = true},
			{command = "mute", label = "Couper le chat", form = true},
			{command = "unmute", label = "Rendre le chat"},
			{command = "gag", label = "Couper le micro", form = true},
			{command = "ungag", label = "Rendre le micro"}
		}
	},
	{
		title = "Suivi et sanctions",
		actions = {
			{command = "lookinventory", label = "Voir l'inventaire"},
			{
				label = "Avertir",
				check = function(ply) return Aeris.Warn:CanUse(ply) end,
				run = function(target) Aeris.Warn:OpenMenu(target) end
			},
			{
				command = "jail",
				label = "Mettre en cage",
				form = true,
				visible = function(target) return not target:sam_get_nwvar("jailed") end
			},
			{
				command = "unjail",
				label = "Sortir de la cage",
				visible = function(target) return target:sam_get_nwvar("jailed") end
			},
			{command = "kick", label = "Expulser", form = true},
			{command = "ban", label = "Bannir", form = true},
			{command = "setrank", label = "Changer le rang", form = true}
		}
	}
}

