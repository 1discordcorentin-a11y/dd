-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/05-langue.lua























KAVEN.Traduction = KAVEN.Traduction or {}
local L = KAVEN.Traduction

L.DarkRP = {

	need_admin = "Réservé aux admins (%s).",
	need_sadmin = "Réservé aux super-admins (%s).",
	no_privilege = "Tu n'as pas les droits pour faire ça.",
	no_jail_pos = "Aucune cellule de prison n'est placée.",
	invalid_x = "Saisie invalide (%s). %s",


	f1ChatCommandTitle = "Commandes du chat",
	f1Search = "Rechercher...",


	price = "Prix : %s%d",
	priceTag = "Prix : %s",
	reset_money = "%s a remis à zéro l'argent de tous les joueurs !",
	has_given = "%s t'a donné %s.",
	you_gave = "Tu as donné à %s la somme de %s.",
	npc_killpay = "%s pour avoir tué un PNJ !",
	profit = "de bénéfice",
	loss = "de perte",
	Donate = "Donner",
	you_donated = "Tu as donné %s à %s !",
	has_donated = "%s a donné %s !",

	deducted_x = "Débité : %s%d",
	need_x = "Il manque %s%d",

	deducted_money = "Débité : %s",
	need_money = "Il manque %s",

	payday_message = "Jour de paie ! Tu as reçu %s.",
	payday_unemployed = "Pas de salaire : tu n'as pas de métier.",
	payday_missed = "Pas de paie : tu es en prison.",

	property_tax = "Taxe foncière : %s",
	property_tax_cant_afford = "Tu n'as pas pu payer la taxe foncière : tes biens t'ont été retirés !",
	taxday = "Jour des impôts ! %s%% de tes revenus ont été prélevés.",

	found_cheque = "Tu as trouvé un chèque de %s%s à ton nom, signé par %s.",
	cheque_details = "Ce chèque est au nom de %s.",
	cheque_torn = "Tu as déchiré le chèque.",
	cheque_pay = "Payer : %s",
	signed = "Signé : %s",

	found_cash = "Tu as ramassé %s%d !",
	found_money = "Tu as ramassé %s !",

	owner_poor = "Le propriétaire de %s est trop pauvre pour couvrir cette vente !",


	Wanted_text = "Recherché !",
	wanted = "Recherché par la police !\nMotif : %s",
	youre_arrested = "Tu es en prison. Il te reste %d secondes.",
	youre_arrested_by = "Tu as été arrêté par %s.",
	youre_unarrested_by = "Tu as été libéré par %s.",
	hes_arrested = "%s est en prison pour %d secondes !",
	hes_unarrested = "%s est sorti de prison !",
	warrant_ordered = "%s a lancé un mandat de perquisition contre %s. Motif : %s",
	warrant_request = "%s demande un mandat de perquisition contre %s\nMotif : %s",
	warrant_request2 = "Demande de mandat envoyée au maire %s !",
	warrant_approved = "Mandat de perquisition accordé contre %s !\nMotif : %s\nDemandé par : %s",
	warrant_approved2 = "Tu peux maintenant fouiller son domicile.",
	warrant_denied = "Le maire %s a refusé ta demande de mandat.",
	warrant_expired = "Le mandat de perquisition contre %s a expiré !",
	warrant_required = "Il te faut un mandat pour ouvrir cette porte.",
	warrant_required_unfreeze = "Il te faut un mandat pour débloquer cet objet.",
	warrant_required_unweld = "Il te faut un mandat pour détacher cet objet.",
	wanted_by_police = "%s est recherché par la police !\nMotif : %s\nDemandé par : %s",
	wanted_by_police_print = "%s a lancé un avis de recherche contre %s, motif : %s",
	wanted_expired = "%s n'est plus recherché par la police.",
	wanted_revoked = "%s n'est plus recherché par la police.\nLevé par : %s",
	cant_arrest_other_cp = "Tu ne peux pas arrêter un collègue !",
	must_be_wanted_for_arrest = "Le joueur doit être recherché pour que tu puisses l'arrêter.",
	cant_arrest_fadmin_jailed = "Tu ne peux pas arrêter un joueur emprisonné par un admin.",
	cant_arrest_no_jail_pos = "Impossible d'arrêter qui que ce soit : aucune cellule n'est placée !",
	cant_arrest_spawning_players = "Tu ne peux pas arrêter un joueur qui vient d'apparaître.",

	suspect_doesnt_exist = "Ce suspect n'existe pas.",
	actor_doesnt_exist = "Cet acteur n'existe pas.",
	get_a_warrant = "demander un mandat",
	remove_a_warrant = "retirer un mandat",
	make_someone_wanted = "lancer un avis de recherche",
	remove_wanted_status = "lever un avis de recherche",
	already_a_warrant = "Il y a déjà un mandat de perquisition contre ce suspect.",
	not_warranted = "Il n'y a pas de mandat de perquisition contre cette personne.",
	already_wanted = "Le suspect est déjà recherché.",
	not_wanted = "Le suspect n'est pas recherché.",
	need_to_be_cp = "Il faut faire partie des forces de l'ordre.",
	suspect_must_be_alive_to_do_x = "Le suspect doit être en vie pour ça (%s).",
	suspect_already_arrested = "Le suspect est déjà en prison.",


	health = "Santé : %s",
	job = "Métier : %s",
	salary = "Salaire : %s%s",
	wallet = "Portefeuille : %s%s",
	weapon = "Arme : %s",
	kills = "Éliminations : %s",
	deaths = "Morts : %s",
	rpname_changed = "%s s'appelle désormais %s.",
	disconnected_player = "Joueur déconnecté",
	player = "Joueur",


	need_to_be_before = "Tu dois d'abord être %s pour devenir %s.",
	need_to_make_vote = "Il faut un vote pour devenir %s !",
	team_limit_reached = "Plus de place pour devenir %s : la limite est atteinte.",
	wants_to_be = "%s\nveut devenir\n%s",
	has_not_been_made_team = "%s n'est pas devenu %s.",
	job_has_become = "%s est maintenant %s !",


	meteor_approaching = "ATTENTION : pluie de météores en approche !",
	meteor_passing = "La pluie de météores s'éloigne.",
	meteor_enabled = "Les pluies de météores sont activées.",
	meteor_disabled = "Les pluies de météores sont désactivées.",
	earthquake_report = "Séisme de magnitude %s Mw signalé",
	earthtremor_report = "Secousse de magnitude %s Mw signalée",


	keys_allowed_to_coown = "Tu peux en devenir copropriétaire\n(R avec les clés, ou F2)\n",
	keys_other_allowed = "Copropriétaires possibles :",
	keys_allow_ownership = "(R avec les clés, ou F2, pour autoriser l'achat)",
	keys_disallow_ownership = "(R avec les clés, ou F2, pour interdire l'achat)",
	keys_owned_by = "Propriétaire :",
	keys_unowned = "À vendre\n(R avec les clés, ou F2, pour l'acheter)",
	keys_everyone = "(R avec les clés, ou F2, pour l'ouvrir à tous)",
	door_unown_arrested = "Tu ne peux rien acheter ni vendre en prison !",
	door_unownable = "Cette porte ne s'achète pas et ne se vend pas !",


	door_sold = "Propriété revendue : %s te reviennent.",
	door_already_owned = "Cette propriété a déjà un propriétaire !",
	door_cannot_afford = "Tu n'as pas assez d'argent pour cette propriété !",
	door_hobo_unable = "Un sans-abri ne peut pas acheter de porte !",
	vehicle_cannot_afford = "Tu n'as pas assez d'argent pour ce véhicule !",
	door_bought = "Propriété achetée pour %s%s : toutes ses portes sont à toi.",
	vehicle_bought = "Véhicule acheté pour %s%s.",
	door_need_to_own = "Cette porte doit t'appartenir pour ça (%s).",
	door_rem_owners_unownable = "Impossible de retirer un propriétaire d'une porte qui ne se vend pas !",
	door_add_owners_unownable = "Impossible d'ajouter un propriétaire à une porte qui ne se vend pas !",
	rp_addowner_already_owns_door = "%s possède déjà cette porte (ou peut déjà l'acheter) !",
	add_owner = "Ajouter un propriétaire",
	remove_owner = "Retirer un propriétaire",
	coown_x = "Copropriété : %s",
	allow_ownership = "Autoriser l'achat",
	disallow_ownership = "Interdire l'achat",
	edit_door_group = "Changer le groupe de portes",
	door_groups = "Groupes de portes",
	door_group_doesnt_exist = "Ce groupe de portes n'existe pas !",
	door_group_set = "Groupe de portes enregistré.",
	sold_x_doors_for_y = "Tu as vendu %d portes pour %s%d !",
	sold_x_doors = "Tu as revendu %d propriété(s) pour %s !",
	no_doors_owned = "Tu n'as aucune propriété !",



	drugs = "Sachet de weed",
	Drugs = "Sachet de weed",
	drug_lab = "Labo de weed",
	gun_lab = "Atelier d'armes",
	any_lab = "Un labo",
	gun = "Arme",
	microwave = "Micro-ondes",
	food = "Nourriture",
	Food = "Nourriture",
	money_printer = "Imprimante à billets",
	tip_jar = "Pot à pourboires",

	sign_this_letter = "Signer cette lettre",
	signed_yours = "Bien à toi,",

	money_printer_exploded = "Ton imprimante à billets a explosé !",
	money_printer_overheating = "Ton imprimante à billets surchauffe !",

	contents = "Contenu : ",
	amount = "Quantité : ",

	picking_lock = "Crochetage en cours",

	cannot_pocket_x = "Ça ne rentre pas dans ta poche !",
	cannot_pocket_gravgunned = "Impossible de le mettre en poche : quelqu'un le tient au gravity gun.",
	object_too_heavy = "Cet objet est trop lourd.",
	pocket_full = "Ta poche est pleine !",
	pocket_no_items = "Ta poche est vide.",
	drop_item = "Lâcher l'objet",

	bonus_destroying_entity = "objet illégal détruit",

	switched_burst = "Mode rafale.",
	switched_fully_auto = "Mode automatique.",
	switched_semi_auto = "Mode semi-automatique.",

	keypad_checker_shoot_keypad = "Vise un keypad pour voir ce qu'il commande.",
	keypad_checker_shoot_entity = "Vise un objet pour voir les keypads qui le commandent.",
	keypad_checker_click_to_clear = "Clic droit pour effacer.",
	keypad_checker_entering_right_pass = "Bon code saisi",
	keypad_checker_entering_wrong_pass = "Mauvais code saisi",
	keypad_checker_after_right_pass = "après le bon code",
	keypad_checker_after_wrong_pass = "après un mauvais code",
	keypad_checker_right_pass_entered = "Bon code saisi",
	keypad_checker_wrong_pass_entered = "Mauvais code saisi",
	keypad_checker_controls_x_entities = "Ce keypad commande %d objets",
	keypad_checker_controlled_by_x_keypads = "Cet objet est commandé par %d keypads",
	keypad_on = "ON",
	keypad_off = "OFF",
	seconds = "secondes",

	persons_weapons = "Armes de %s :",
	returned_persons_weapons = "Armes confisquées rendues à %s.",
	no_weapons_confiscated = "Aucune arme n'avait été confisquée à %s !",
	no_illegal_weapons = "%s n'a pas d'arme.",
	confiscated_these_weapons = "Armes confisquées :",
	checking_weapons = "Confiscation des armes",

	shipment_antispam_wait = "Patiente un peu avant de sortir une autre cargaison.",
	createshipment = "Créer une cargaison",
	splitshipment = "Ouvrir cette cargaison",
	shipment_cannot_split = "Impossible d'ouvrir cette cargaison.",



	hear_noone = "Personne ne t'entend (%s) !",
	hear_everyone = "Tout le monde t'entend !",
	hear_certain_persons = "Ils t'entendent (%s) : ",

	whisper = "chuchotement",
	yell = "cri",
	broadcast = "[Annonce officielle]",
	radio = "radio",
	request = "(DEMANDE)",
	group = "(groupe)",
	demote = "(RÉTROGRADATION)",
	ooc = "HRP",
	radio_x = "Radio %d",

	talk = "parole",
	speak = "voix",

	speak_in_ooc = "HRP",
	perform_your_action = "action",
	talk_to_your_group = "groupe",

	channel_set_to_x = "Canal réglé sur %s !",
	channel = "Canal",


	disabled = "Désactivé : %s. %s",
	gm_spawnvehicle = "faire apparaître des véhicules",
	gm_spawnsent = "faire apparaître des objets scriptés",
	gm_spawnnpc = "faire apparaître des PNJ",
	see_settings = "Voir les réglages de DarkRP.",
	limit = "Limite atteinte : %s !",
	have_to_wait = "Attends encore %d secondes avant d'utiliser %s !",
	must_be_looking_at = "Regarde d'abord : %s.",
	incorrect_job = "Ton métier ne permet pas ça (%s).",
	unavailable = "Indisponible : %s.",
	unable = "Impossible (%s). %s",
	cant_afford = "Pas assez d'argent. %s",
	created_x = "%s a créé : %s",
	cleaned_up = "Nettoyage terminé : %s.",
	you_bought_x = "Tu as acheté %s pour %s%d.",
	you_bought = "Tu as acheté %s pour %s.",
	you_got_yourself = "C'est à toi : %s.",
	you_received_x = "Tu as reçu %s (%s).",

	created_first_jailpos = "Première cellule de prison placée !",
	added_jailpos = "Cellule de prison ajoutée !",
	reset_add_jailpos = "Toutes les cellules ont été retirées ; une nouvelle est placée ici.",
	created_spawnpos = "Point d'apparition ajouté pour %s.",
	updated_spawnpos = "Tous les points d'apparition de %s ont été retirés ; un nouveau est placé ici.",
	remove_spawnpos = "Tous les points d'apparition de %s ont été retirés.",
	do_not_own_ent = "Cet objet ne t'appartient pas !",
	cannot_drop_weapon = "Tu ne peux pas lâcher cette arme !",
	job_switch = "Métiers échangés !",
	job_switch_question = "Échanger ton métier avec %s ?",
	job_switch_requested = "Demande d'échange envoyée.",
	switch_jobs = "échange de métier",

	cooks_only = "Réservé aux cuisiniers.",


	unknown = "Inconnu",
	arguments = "arguments",
	no_one = "personne",
	door = "porte",
	vehicle = "véhicule",
	door_or_vehicle = "porte ou véhicule",
	driver = "Conducteur : %s",
	name = "Nom : %s",
	locked = "Verrouillé.",
	unlocked = "Déverrouillé.",
	player_doesnt_exist = "Ce joueur n'existe pas.",
	job_doesnt_exist = "Ce métier n'existe pas !",
	must_be_alive_to_do_x = "Tu dois être en vie pour ça (%s).",
	banned_or_demoted = "banni ou rétrogradé",
	wait_with_that = "Pas si vite.",
	could_not_find = "Introuvable : %s",
	f3tovote = "F3 pour voter",
	listen_up = "Écoutez bien :",
	nlr = "Nouvelle vie : pas de vengeance après ta mort ou ton arrestation.",
	reset_settings = "Tous les réglages ont été remis à zéro !",
	must_be_x = "Il faut être %s pour ça (%s).",
	agenda = "Agenda",
	agenda_updated = "L'agenda a été mis à jour.",
	job_set = "%s se présente désormais comme « %s ».",
	demote_vote = "Rétrogradation",
	demoted = "%s a été rétrogradé.",
	demoted_not = "%s n'a pas été rétrogradé.",
	demote_vote_started = "%s demande la rétrogradation de %s.",
	demote_vote_text = "Rétrogradation demandée :\n%s",
	cant_demote_self = "Tu ne peux pas te rétrograder toi-même.",
	i_want_to_demote_you = "Je demande ta rétrogradation. Motif : %s",
	tried_to_avoid_demotion = "Tu as voulu échapper à ta rétrogradation : c'est raté, tu es rétrogradé.",
	lockdown_started = "Couvre-feu décrété par le maire : rentre chez toi !",
	lockdown_ended = "Fin du couvre-feu.",
	gunlicense_requested = "%s demande un permis de port d'arme à %s.",
	gunlicense_granted = "%s a accordé un permis de port d'arme à %s.",
	gunlicense_denied = "%s a refusé un permis de port d'arme à %s.",
	gunlicense_question_text = "Accorder un permis de port d'arme à %s ?",
	gunlicense_remove_vote_text = "%s demande le retrait du permis de port d'arme de %s.",
	gunlicense_remove_vote_text2 = "Retrait du permis demandé :\n%s",
	gunlicense_removed = "%s a perdu son permis de port d'arme !",
	gunlicense_not_removed = "%s garde son permis de port d'arme.",
	vote_specify_reason = "Donne un motif !",
	vote_started = "Le vote est lancé.",
	vote_alone = "Tu remportes le vote : tu es seul sur le serveur.",
	you_cannot_vote = "Tu ne peux pas voter !",
	x_cancelled_vote = "%s a annulé le dernier vote.",
	cant_cancel_vote = "Aucun vote à annuler.",
	jail_punishment = "Déconnexion pendant ta peine : retour en prison pour %d secondes.",
	admin_only = "Admins uniquement !",
	chief_or = "Le chef de la gendarmerie ou ",
	frozen = "Figé.",
	recipient = "Destinataire",
	forbidden_name = "Nom interdit.",
	illegal_characters = "Caractères interdits.",
	too_long = "Trop long.",
	too_short = "Trop court.",

	dead_in_jail = "Tu restes mort jusqu'à la fin de ta peine !",
	died_in_jail = "%s est mort en prison !",

	credits_for = "CRÉDITS DE %s\n",
	credits_see_console = "Les crédits de DarkRP sont dans la console.",

	rp_getvehicles = "Véhicules disponibles :",

	data_not_loaded_one = "Tes données ne sont pas encore chargées. Patiente un instant.",
	data_not_loaded_two = "Si ça dure, reconnecte-toi ou préviens le staff.",

	cant_spawn_weapons = "Tu ne peux pas faire apparaître d'armes.",
	drive_disabled = "Conduite désactivée pour le moment.",
	property_disabled = "Propriétés désactivées pour le moment.",

	not_allowed_to_purchase = "Tu n'as pas le droit d'acheter cet objet.",

	rp_teamban_hint = "rp_teamban [joueur] [métier] : interdit un métier à un joueur.",
	rp_teamunban_hint = "rp_teamunban [joueur] [métier] : lève cette interdiction.",
	x_teambanned_y_for_z = "%s a interdit à %s d'être %s pendant %s minutes.",
	x_teamunbanned_y = "%s autorise de nouveau %s à être %s.",

	you_set_x_salary_to_y = "Tu as réglé le salaire de %s sur %s%d.",
	x_set_your_salary_to_y = "%s a réglé ton salaire sur %s%d.",
	you_set_x_money_to_y = "Tu as réglé l'argent de %s sur %s%d.",
	x_set_your_money_to_y = "%s a réglé ton argent sur %s%d.",

	you_set_x_salary = "Tu as réglé le salaire de %s sur %s.",
	x_set_your_salary = "%s a réglé ton salaire sur %s.",
	you_set_x_money = "Tu as réglé l'argent de %s sur %s.",
	x_set_your_money = "%s a réglé ton argent sur %s.",
	you_set_x_name = "Tu as renommé %s en %s.",
	x_set_your_name = "%s t'a renommé %s.",

	someone_stole_steam_name = "Ton nom Steam est déjà pris comme nom RP : on a ajouté un « 1 » à la fin.",
	already_taken = "Déjà pris.",

	job_doesnt_require_vote_currently = "Ce métier ne demande pas de vote pour le moment !",

	x_made_you_a_y = "%s t'a nommé %s !",

	cmd_cant_be_run_server_console = "Cette commande ne se lance pas depuis la console du serveur.",


	lottery_started = "Loterie ! Tu participes pour %s%d ?",
	lottery_has_started = "Loterie ! Tu participes pour %s ?",
	lottery_entered = "Tu participes à la loterie pour %s.",
	lottery_not_entered = "%s ne participe pas à la loterie.",
	lottery_noone_entered = "Personne n'a participé à la loterie.",
	lottery_won = "%s gagne la loterie et remporte %s !",
	lottery = "Loterie",
	lottery_please_specify_an_entry_cost = "Indique un prix d'entrée (%s à %s).",
	too_few_players_for_lottery = "Pas assez de joueurs pour une loterie : il en faut au moins %d.",
	lottery_ongoing = "Une loterie est déjà en cours.",


	custom_animation = "Animation !",
	bow = "Révérence",
	sexy_dance = "Danse sexy",
	follow_me = "Suivez-moi !",
	laugh = "Rire",
	lion_pose = "Pose du lion",
	nonverbal_no = "Non de la tête",
	thumbs_up = "Pouce levé",
	wave = "Saluer",
	dance = "Danser",


	starving = "Tu meurs de faim !",


	afk_mode = "Mode AFK",
	unable_afk_spam_prevention = "Attends un peu avant de repasser AFK.",
	salary_frozen = "Ton salaire est suspendu.",
	salary_restored = "Te revoilà : ton salaire reprend.",
	no_auto_demote = "Tu ne seras pas rétrogradé automatiquement.",
	youre_afk_demoted = "Rétrogradé : AFK trop longtemps. La prochaine fois, tape /afk.",
	hes_afk_demoted = "%s a été rétrogradé : AFK trop longtemps.",
	afk_cmd_to_exit = "Tape /afk pour quitter le mode AFK.",
	player_now_afk = "%s est AFK.",
	player_no_longer_afk = "%s n'est plus AFK.",


	hit = "Contrat",
	hitman = "Chasseur de primes",
	current_hit = "Contrat : %s",
	cannot_request_hit = "Impossible de commander ce contrat ! %s",
	hitmenu_request = "Commander",
	player_not_hitman = "Ce joueur n'est pas chasseur de primes !",
	distance_too_big = "Trop loin.",
	hitman_no_suicide = "Le chasseur de primes ne peut pas se viser lui-même.",
	hitman_no_self_order = "Un chasseur de primes ne se commande pas de contrat.",
	hitman_already_has_hit = "Ce chasseur de primes a déjà un contrat en cours.",
	price_too_low = "Prix trop bas !",
	hit_target_recently_killed_by_hit = "La cible vient déjà d'être éliminée par contrat,",
	customer_recently_bought_hit = "Ce client vient déjà de commander un contrat.",
	accept_hit_question = "Accepter le contrat de %s\nsur %s pour %s%d ?",
	accept_hit_request = "Accepter le contrat de %s\nsur %s pour %s ?",
	hit_requested = "Contrat demandé !",
	hit_aborted = "Contrat annulé ! %s",
	hit_accepted = "Contrat accepté !",
	hit_declined = "Le chasseur de primes a refusé le contrat !",
	hitman_left_server = "Le chasseur de primes a quitté le serveur !",
	customer_left_server = "Le client a quitté le serveur !",
	target_left_server = "La cible a quitté le serveur !",
	hit_price_set_to_x = "Prix des contrats : %s%d.",
	hit_price_set = "Prix des contrats : %s.",
	hit_complete = "Contrat rempli par %s !",
	hitman_died = "Le chasseur de primes est mort !",
	target_died = "La cible est morte !",
	hitman_arrested = "Le chasseur de primes a été arrêté !",
	hitman_changed_team = "Le chasseur de primes a changé de métier !",
	x_had_hit_ordered_by_y = "%s avait un contrat en cours, commandé par %s.",
	place_a_hit = "commander un contrat",
	hit_cancel = "Annulation du contrat",
	hit_cancelled = "Le contrat a été annulé !",
	no_active_hit = "Tu n'as aucun contrat en cours !",


	hobos_no_rights = "Les sans-abri ne votent pas !",
	gangsters_cant_vote_for_government = "Les gangsters ne votent pas pour les postes officiels !",
	government_cant_vote_for_gangsters = "Les fonctionnaires ne votent pas pour les gangs !",


	vote = "Vote",
	time = "Temps : %d",
	yes = "Oui",
	no = "Non",
	ok = "OK",
	cancel = "Annuler",
	add = "Ajouter",
	remove = "Retirer",
	none = "Aucun",

	x_options = "%s : options",
	sell_x = "Vendre : %s",
	set_x_title = "Changer le titre (%s)",
	set_x_title_long = "Donne un titre à ce que tu regardes (%s).",
	jobs = "Métiers",
	buy_x = "Acheter : %s",


	ammo = "Munitions",
	weapon_ = "Arme",
	no_extra_weapons = "Ce métier n'a pas d'arme en plus.",
	become_job = "Prendre ce métier",
	create_vote_for_job = "Lancer un vote",
	shipment = "Cargaison",
	Shipments = "Cargaisons",
	shipments = "Cargaisons",
	F4guns = "Armes",
	F4entities = "Objets",
	F4ammo = "Munitions",
	F4vehicles = "Véhicules",

	give_money = "Donner de l'argent au joueur que tu regardes",
	drop_money = "Poser de l'argent",
	change_name = "Changer ton nom RP",
	go_to_sleep = "Dormir / se réveiller",
	drop_weapon = "Lâcher ton arme",
	buy_health = "Acheter de la santé (%s)",
	request_gunlicense = "Demander un permis de port d'arme",
	demote_player_menu = "Rétrograder un joueur",

	searchwarrantbutton = "Lancer un avis de recherche",
	unwarrantbutton = "Lever un avis de recherche",
	noone_available = "Personne de disponible",
	request_warrant = "Demander un mandat de perquisition",
	make_wanted = "Lancer un avis de recherche",
	make_unwanted = "Lever un avis de recherche",
	set_jailpos = "Placer la cellule de prison",
	add_jailpos = "Ajouter une cellule de prison",

	set_custom_job = "Te présenter autrement (Entrée pour valider)",

	set_agenda = "Écrire l'agenda (Entrée pour valider)",

	initiate_lockdown = "Décréter un couvre-feu",
	stop_lockdown = "Lever le couvre-feu",
	start_lottery = "Lancer une loterie",
	give_license_lookingat = "Donner un permis de port d'arme à <lookingat>",

	laws_of_the_land = "LOIS DE LA VILLE",
	law_added = "Loi ajoutée.",
	law_removed = "Loi retirée.",
	law_reset = "Lois remises à zéro.",
	law_too_short = "Loi trop courte.",
	laws_full = "Le tableau des lois est plein.",
	default_law_change_denied = "Les lois de base ne se changent pas.",

	job_name = "Nom : ",
	job_description = "Description : ",
	job_weapons = "Armes : ",

	buy_a = "Acheter %s : %s",

	license_tab = [[Armes sans permis

    Coche les armes qu'on peut obtenir SANS permis de port d'arme !
    ]],
	license_tab_other_weapons = "Autres armes :",


	lvl_buy_entity = "Ton niveau est trop bas pour acheter ça !",
	lvl_take_job = "Ton niveau est trop bas pour ce métier !",
	lvl_kill_notify = "+%s XP et %s pour avoir tué %s",
	lvl_kill_notify2 = "+%s XP pour avoir tué %s",
	lvl_kill_notify3 = "Tu as tué %s",
	lvl_kill_npc = "+%s XP pour avoir tué un PNJ.",
	lvl_death = "Tu es mort et tu as perdu %s !",
	lvl_play_on = "+%s XP pour ton temps de jeu.",
	lvl_recieve_xp = "+%s XP !",
	lvl_reach_level = "%s passe au niveau %s !",
	lvl_book_notify = "+%s XP grâce au livre %s !",
	lvl_printer_use = "+%s XP et %s grâce à cette imprimante.",
	lvl_printer_level = "Ton niveau est trop bas pour t'en servir !",



	advert = "[Annonce]",
}


L.Commandes = {
	["/"] = "Chat global, hors RP.",
	a = "Chat global, hors RP.",
	ooc = "Chat global, hors RP.",
	addagenda = "Ajouter une ligne à l'agenda.",
	addjailpos = "Ajouter une cellule de prison là où tu te tiens.",
	addlaw = "Ajouter une loi au tableau des lois.",
	addmoney = "Ajouter de l'argent au portefeuille d'un joueur.",
	addowner = "Proposer la copropriété de la porte que tu regardes.",
	ao = "Proposer la copropriété de la porte que tu regardes.",
	addspawn = "Ajouter un point d'apparition à un métier (sa commande en argument).",
	admintell = "Envoyer un message privé, très officiel, à quelqu'un.",
	admintellall = "Envoyer un message très officiel à tout le monde.",
	advert = "Passer une annonce à toute la ville.",
	afk = "Passer AFK, ou revenir.",
	agenda = "Écrire l'agenda.",
	arrest = "Arrêter un joueur de force.",
	broadcast = "Faire une annonce officielle (maire).",
	buy = "Acheter une arme.",
	buyammo = "Acheter des munitions.",
	buyfood = "Acheter à manger.",
	buyshipment = "Acheter une cargaison.",
	buyvehicle = "Acheter un véhicule.",
	cancelhit = "Annuler ton contrat en cours.",
	channel = "Régler ta radio sur un canal.",
	check = "Faire un chèque à quelqu'un.",
	cheque = "Faire un chèque à quelqu'un.",
	credits = "Envoyer les crédits de DarkRP à quelqu'un.",
	demote = "Demander la rétrogradation d'un joueur.",
	demotelicense = "Demander par vote le retrait d'un permis de port d'arme.",
	disablestorm = "Couper les pluies de météores.",
	drop = "Lâcher l'arme que tu tiens.",
	dropweapon = "Lâcher l'arme que tu tiens.",
	weapondrop = "Lâcher l'arme que tu tiens.",
	dropmoney = "Poser de l'argent par terre.",
	moneydrop = "Poser de l'argent par terre.",
	enablestorm = "Lancer les pluies de météores.",
	forcecancelvote = "Annuler un vote de force.",
	forcelock = "Verrouiller de force la porte que tu regardes (enregistré).",
	forceunlock = "Déverrouiller de force la porte que tu regardes (enregistré).",
	forceown = "Donner de force la porte que tu regardes à un joueur.",
	forceremoveowner = "Retirer de force un propriétaire de la porte que tu regardes.",
	forcerpname = "Changer de force le nom RP d'un joueur.",
	forceunown = "Retirer de force tous les propriétaires de la porte que tu regardes.",
	forceunownall = "Retirer de force toutes les portes et tous les véhicules d'un joueur.",
	freerpname = "Libérer un nom RP pour qu'un autre joueur puisse le prendre.",
	g = "Parler à ton groupe.",
	give = "Donner de l'argent au joueur que tu regardes.",
	givelicense = "Donner un permis de port d'arme.",
	hitprice = "Fixer le prix de tes contrats.",
	jailpos = "Retirer les cellules de prison et en placer une là où tu te tiens.",
	setjailpos = "Retirer les cellules de prison et en placer une là où tu te tiens.",
	job = "Te présenter autrement (ton intitulé de métier).",
	jobswitch = "Échanger ton métier avec le joueur que tu regardes.",
	switchjob = "Échanger ton métier avec le joueur que tu regardes.",
	switchjobs = "Échanger ton métier avec le joueur que tu regardes.",
	lockdown = "Décréter un couvre-feu : tout le monde rentre.",
	unlockdown = "Lever le couvre-feu.",
	lottery = "Lancer une loterie.",
	makeshipment = "Faire une cargaison avec une arme posée par terre.",
	me = "Décrire une action que ton personnage fait.",
	name = "Changer ton nom RP.",
	nick = "Changer ton nom RP.",
	rpname = "Changer ton nom RP.",
	placelaws = "Poser un tableau des lois.",
	pm = "Envoyer un message privé.",
	price = "Fixer le prix du labo ou du micro-ondes que tu regardes.",
	setprice = "Fixer le prix du labo ou du micro-ondes que tu regardes.",
	radio = "Parler à la radio.",
	removelaw = "Retirer une loi du tableau.",
	removeletters = "Retirer toutes tes lettres.",
	removeowner = "Retirer un propriétaire de la porte que tu regardes.",
	ro = "Retirer un propriétaire de la porte que tu regardes.",
	removespawn = "Retirer un point d'apparition d'un métier (sa commande en argument).",
	requesthit = "Commander un contrat au joueur que tu regardes.",
	requestlicense = "Demander un permis de port d'arme.",
	resetlaws = "Remettre les lois à zéro.",
	setlicense = "Donner de force un permis à un joueur.",
	unsetlicense = "Retirer de force le permis d'un joueur.",
	setmoney = "Régler l'argent d'un joueur.",
	setspawn = "Remplacer le point d'apparition d'un métier par ta position (sa commande en argument).",
	splitshipment = "Ouvrir la cargaison que tu regardes.",
	teamban = "Interdire un métier à un joueur.",
	teamunban = "Lever l'interdiction d'un métier.",
	title = "Donner un titre à la porte que tu regardes.",
	togglegroupownable = "Rattacher cette porte à un groupe.",
	toggleown = "Acheter ou vendre la porte que tu regardes.",
	toggleownable = "Rendre cette porte achetable, ou non.",
	toggleteamownable = "Réserver cette porte à un métier, ou non.",
	type = "Écrire une lettre.",
	write = "Écrire une lettre.",
	unarrest = "Libérer un joueur de force.",
	unownalldoors = "Vendre toutes tes portes.",
	sellalldoors = "Vendre toutes tes portes.",
	unwanted = "Lever l'avis de recherche d'un joueur.",
	unwarrant = "Retirer le mandat de perquisition d'un joueur.",
	wanted = "Lancer un avis de recherche : il faut en avoir un pour arrêter quelqu'un.",
	warrant = "Demander un mandat de perquisition pour fouiller le domicile d'un joueur.",
	w = "Chuchoter.",
	y = "Crier.",
}





local function languesDarkRP()
	if not (debug and debug.getupvalue and DarkRP and DarkRP.getPhrase) then return nil end
	for i = 1, 30 do
		local nom, valeur = debug.getupvalue(DarkRP.getPhrase, i)
		if not nom then return nil end
		if nom == "rp_languages" and istable(valeur) then return valeur end
	end
end












function L.AccorderNotifications()
	if not (KvnNotif and istable(KvnNotif.Phrases)) then return 0 end
	local n = 0
	for cle, texte in pairs(L.DarkRP) do
		if KvnNotif.Phrases[cle] ~= texte then
			KvnNotif.Phrases[cle] = texte
			n = n + 1
		end
	end
	if n > 0 then hook.Run("KvnNotif_PhrasesPretes") end
	return n
end




function L.AppliquerDarkRP()
	if not (DarkRP and DarkRP.addLanguage) then return 0 end
	L.AccorderNotifications()
	DarkRP.addLanguage("fr", table.Copy(L.DarkRP))
	DarkRP.addLanguage("en", table.Copy(L.DarkRP))
	local n = 2
	for code, t in pairs(languesDarkRP() or {}) do
		if code ~= "fr" and code ~= "en" and istable(t) then
			for cle, texte in pairs(L.DarkRP) do
				if t[cle] ~= nil then t[cle] = texte end
			end
			n = n + 1
		end
	end
	return n
end




local function decrire(commande, anglais)
	if L.Commandes[commande] then return L.Commandes[commande] end
	if not isstring(anglais) then return nil end
	local nom = anglais:match("^Vote to become (.+)%.$")
	if nom then return "Voter pour devenir " .. nom .. "." end
	nom = anglais:match("^Become (.+) and skip the vote%.$")
	if nom then return "Devenir " .. nom .. " sans vote." end
	nom = anglais:match("^Become (.+)%.$")
	if nom then return "Devenir " .. nom .. "." end
	nom = anglais:match("^Purchase an? (.+)$")
	if nom then return "Acheter : " .. nom end
end




function L.AppliquerCommandes()
	if not (DarkRP and DarkRP.getChatCommands) then return 0 end
	L.Passages = (L.Passages or 0) + 1
	local traduites, n = {}, 0
	for commande, t in pairs(DarkRP.getChatCommands()) do
		local fr = istable(t) and decrire(commande, t.description)
		if fr then
			t.description = fr
			traduites[commande] = fr
			n = n + 1
		end
	end
	if DarkRP.addChatCommandsLanguage then
		DarkRP.addChatCommandsLanguage("fr", traduites)
		DarkRP.addChatCommandsLanguage("en", traduites)
	end
	return n
end



L.AppliquerDarkRP()



local function repasser()
	L.AppliquerDarkRP()
	L.AppliquerCommandes()
end
hook.Add("InitPostEntity", "kaven_langue", function()
	repasser()
	timer.Simple(10, repasser)
end)

hook.Add("OnReloaded", "kaven_langue", repasser)

if CLIENT then



	local function annonce()
		local texte = net.ReadString()
		local ply = net.ReadEntity()
		if not (IsValid(ply) and ply:IsPlayer()) then return end
		local couleur = team.GetColor(ply:Team())
		chat.PlaySound()
		chat.AddText(couleur, "[Annonce] ", couleur, ply:Nick(), color_white, " :", Color(255, 255, 0), texte)
	end
	net.Receive("DarkRP_Advert", annonce)
	hook.Add("InitPostEntity", "kaven_langue_annonce", function()
		net.Receive("DarkRP_Advert", annonce)
	end)
end

