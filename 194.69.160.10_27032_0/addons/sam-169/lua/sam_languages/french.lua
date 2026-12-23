-- oink.industries
-- lua source: addons/sam-169/lua/sam_languages/french.lua
return {
	You = "Vous",
	Yourself = "Vous-même",
	Themself = "Lui-même",
	Everyone = "Tout le monde",

	cant_use_as_console = "Vous devez être un joueur pour utiliser la commande {S Red} !",
	no_permission = "Vous n'avez pas la permission d'utiliser '{S Red}' !",

	cant_target_multi_players = "Vous ne pouvez pas cibler plusieurs joueurs avec cette commande !",
	invalid_id = "ID invalide ({S Red}) !",
	cant_target_player = "Vous ne pouvez pas cibler {S Red} !",
	cant_target_self = "Vous ne pouvez pas vous cibler avec la commande {S Red} !",
	player_id_not_found = "Joueur avec l'ID {S Red} introuvable !",
	found_multi_players = "Plusieurs joueurs trouvés : {T} !",
	cant_find_target = "Impossible de trouver un joueur à cibler ({S Red}) !",

	invalid = "{S} invalide ({S_2 Red})",
	default_reason = "aucune",

	menu_help = "Ouvrir le menu de l'admin mod.",

	-- Chat Commands
	pm_to = "MP à {T} : {V}",
	pm_from = "MP de {A} : {V}",
	pm_help = "Envoyer un message privé (MP) à un joueur.",

	to_admins = "{A} aux admins : {V}",
	asay_help = "Envoyer un message aux admins.",

	mute = "{A} a mute {T} pour {V}. ({V_2})",
	mute_help = "Empêcher un/des joueur(s) d'écrire dans le chat.",

	unmute = "{A} a unmute {T}.",
	unmute_help = "Retirer le mute d'un/des joueur(s).",

	you_muted = "Vous êtes mute.",

	gag = "{A} a gag {T} pour {V}. ({V_2})",
	gag_help = "Empêcher un/des joueur(s) de parler au micro.",

	ungag = "{A} a ungag {T}.",
	ungag_help = "Retirer le gag d'un/des joueur(s).",

	-- Fun Commands
	slap = "{A} a giflé {T}.",
	slap_damage = "{A} a giflé {T} avec {V} dégâts.",
	slap_help = "Gifler un joueur.",

	slay = "{A} a tué {T}.",
	slay_help = "Tuer un/des joueur(s).",

	set_hp = "{A} a défini les PV de {T} à {V}.",
	hp_help = "Définir la santé d'un/des joueur(s).",

	set_armor = "{A} a défini l'armure de {T} à {V}.",
	armor_help = "Définir l'armure d'un/des joueur(s).",

	ignite = "{A} a enflammé {T} pour {V}.",
	ignite_help = "Enflammer un/des joueur(s).",

	unignite = "{A} a éteint {T}.",
	unignite_help = "Éteindre un/des joueur(s).",

	god = "{A} a activé le god mode pour {T}.",
	god_help = "Activer le god mode pour un/des joueur(s).",

	ungod = "{A} a désactivé le god mode pour {T}.",
	ungod_help = "Désactiver le god mode pour un/des joueur(s).",

	freeze = "{A} a gelé {T}.",
	freeze_help = "Geler un/des joueur(s).",

	unfreeze = "{A} a dégelé {T}.",
	unfreeze_help = "Dégeler un/des joueur(s).",

	cloak = "{A} a rendu {T} invisible.",
	cloak_help = "Rendre invisible un/des joueur(s).",

	uncloak = "{A} a rendu {T} visible.",
	uncloak_help = "Rendre visible un/des joueur(s).",

	jail = "{A} a mis {T} en jail pour {V}. ({V_2})",
	jail_help = "Mettre un/des joueur(s) en jail.",

	unjail = "{A} a sorti {T} de jail.",
	unjail_help = "Sortir un/des joueur(s) de jail.",

	strip = "{A} a retiré les armes de {T}.",
	strip_help = "Retirer les armes d'un/des joueur(s).",

	respawn = "{A} a respawn {T}.",
	respawn_help = "Faire respawn un/des joueur(s).",

	setmodel = "{A} a défini le modèle de {T} sur {V}.",
	setmodel_help = "Changer le modèle d'un/des joueur(s).",

	giveammo = "{A} a donné {V} munitions à {T}.",
	giveammo_help = "Donner des munitions à un/des joueur(s).",

	scale = "{A} a défini l'échelle du modèle de {T} à {V}.",
	scale_help = "Changer l'échelle d'un/des joueur(s).",

	freezeprops = "{A} a gelé tous les props.",
	freezeprops_help = "Gèle tous les props de la map.",

	-- Teleport Commands
	dead = "Vous êtes mort !",
	leave_car = "Sortez d'abord du véhicule !",

	bring = "{A} a téléporté {T}.",
	bring_help = "Téléporter un joueur vers vous.",

	goto = "{A} s'est téléporté vers {T}.",
	goto_help = "Se téléporter vers un joueur.",

	no_location = "Aucune position précédente pour renvoyer {T}.",
	returned = "{A} a renvoyé {T}.",
	return_help = "Renvoyer un joueur à sa position précédente.",

	-- User Management Commands
	setrank = "{A} a défini le grade de {T} sur {V} pour {V_2}.",
	setrank_help = "Définir le grade d'un joueur.",
	setrankid_help = "Définir le grade d'un joueur via son steamid/steamid64.",

	addrank = "{A} a créé un nouveau grade {V}.",
	addrank_help = "Créer un nouveau grade.",

	removerank = "{A} a supprimé le grade {V}.",
	removerank_help = "Supprimer un grade.",

	super_admin_access = "superadmin a accès à tout !",

	giveaccess = "{A} a accordé l'accès {V} à {T}.",
	givepermission_help = "Donner une permission à un grade.",

	takeaccess = "{A} a retiré l'accès {V} à {T}.",
	takepermission_help = "Retirer une permission d'un grade.",

	renamerank = "{A} a renommé le grade {T} en {V}.",
	renamerank_help = "Renommer un grade.",

	changeinherit = "{A} a changé l'héritage du grade {T} vers {V}.",
	changeinherit_help = "Changer le grade dont hérite un grade.",

	rank_immunity = "{A} a changé l'immunité du grade {T} à {V}.",
	changerankimmunity_help = "Changer l'immunité d'un grade.",

	rank_ban_limit = "{A} a changé la limite de ban du grade {T} à {V}.",
	changerankbanlimit_help = "Changer la limite de ban d'un grade.",

	changeranklimit = "{A} a changé la limite {V} de {T} à {V_2}.",
	changeranklimit_help = "Changer les limites d'un grade.",

	-- Utility Commands
	map_change = "{A} change la map vers {V} dans 10 secondes.",
	map_change2 = "{A} change la map vers {V} avec le gamemode {V_2} dans 10 secondes.",
	map_help = "Changer la map et le gamemode actuels.",

	map_restart = "{A} redémarre la map dans 10 secondes.",
	map_restart_help = "Redémarrer la map actuelle.",

	mapreset = "{A} a reset la map.",
	mapreset_help = "Reset la map.",

	kick = "{A} a kick {T} Raison : {V}.",
	kick_help = "Kick un joueur.",

	ban = "{A} a ban {T} pour {V} ({V_2}).",
	ban_help = "Ban un joueur.",

	banid = "{A} a ban ${T} pour {V} ({V_2}).",
	banid_help = "Ban un joueur via son steamid.",

	-- ban message when admin name doesn't exists
	ban_message = [[


		Vous êtes banni par : {S}

		Raison : {S_2}

		Vous serez débanni dans : {S_3}]],

	-- ban message when admin name exists
	ban_message_2 = [[


		Vous êtes banni par : {S} ({S_2})

		Raison : {S_3}

		Vous serez débanni dans : {S_4}]],

	unban = "{A} a unban {T}.",
	unban_help = "Unban un joueur via son steamid.",

	noclip = "{A} a basculé le noclip pour {T}.",
	noclip_help = "Activer/désactiver le noclip pour un/des joueur(s).",

	cleardecals = "{A} a nettoyé les ragdolls et decals pour tous les joueurs.",
	cleardecals_help = "Nettoyer les ragdolls et decals pour tous les joueurs.",

	stopsound = "{A} a arrêté tous les sons.",
	stopsound_help = "Arrêter tous les sons pour tous les joueurs.",

	not_in_vehicle = "Vous n'êtes pas dans un véhicule !",
	not_in_vehicle2 = "{S Blue} n'est pas dans un véhicule !",
	exit_vehicle = "{A} a forcé {T} à sortir d'un véhicule.",
	exit_vehicle_help = "Forcer un joueur à sortir d'un véhicule.",

	time_your = "Votre temps total est de {V}.",
	time_player = "Le temps total de {T} est de {V}.",
	time_help = "Voir le temps de jeu d'un joueur.",

	admin_help = "Activer le mode admin.",
	unadmin_help = "Désactiver le mode admin.",

	buddha = "{A} a activé le mode buddha pour {T}.",
	buddha_help = "Empêche un/des joueur(s) de mourir en dessous de 1 PV.",

	unbuddha = "{A} a désactivé le mode buddha pour {T}.",
	unbuddha_help = "Désactiver le mode buddha pour un/des joueur(s).",

	give = "{A} a donné {V} à {T}.",
	give_help = "Donner une arme/entité à un/des joueur(s)",

	-- DarkRP Commands
	arrest = "{A} a arrêté {T} pour toujours.",
	arrest2 = "{A} a arrêté {T} pour {V} secondes.",
	arrest_help = "Arrêter un/des joueur(s).",

	unarrest = "{A} a libéré {T}.",
	unarrest_help = "Libérer un/des joueur(s).",

	setmoney = "{A} a défini l'argent de {T} à {V}.",
	setmoney_help = "Définir l'argent d'un joueur.",

	addmoney = "{A} a ajouté {V} à {T}.",
	addmoney_help = "Ajouter de l'argent à un joueur.",

	door_invalid = "porte invalide à vendre.",
	door_no_owner = "personne ne possède cette porte.",

	selldoor = "{A} a vendu une porte/véhicule pour {T}.",
	selldoor_help = "Retirer la propriété de la porte/véhicule que vous regardez.",

	sellall = "{A} a vendu toutes les portes/véhicules de {T}.",
	sellall_help = "Vendre toutes les portes/véhicules possédés par un joueur.",

	s_jail_pos = "{A} a défini une nouvelle position de prison.",
	setjailpos_help = "Réinitialise toutes les positions de prison et en définit une nouvelle à votre emplacement.",

	a_jail_pos = "{A} a ajouté une nouvelle position de prison.",
	addjailpos_help = "Ajoute une position de prison à votre emplacement actuel.",

	setjob = "{A} a défini le job de {T} sur {V}.",
	setjob_help = "Changer le job d'un joueur.",

	shipment = "{A} a spawn un shipment {V}.",
	shipment_help = "Spawner un shipment.",

	forcename = "{A} a défini le nom de {T} sur {V}.",
	forcename_taken = "Nom déjà pris. ({V})",
	forcename_help = "Forcer le nom d'un joueur.",

	report_claimed = "{A} a pris en charge un report de {T}.",
	report_closed = "{A} a fermé un report de {T}.",
	report_aclosed = "Votre report est fermé. (Temps expiré)",

	rank_expired = "Le grade {V} de {T} a expiré.",

	-- TTT Commands
	setslays = "{A} a défini le nombre d'auto-slays de {T} à {V}.",
	setslays_help = "Définir le nombre de rounds d'auto-slay pour un joueur.",

	setslays_slayed = "{T} a été auto-slay, slays restants : {V}.",

	removeslays = "{A} a retiré les auto-slays de {T}.",
	removeslays_help = "Retirer les auto-slays d'un joueur."
}

