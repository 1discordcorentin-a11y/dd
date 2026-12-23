-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_08a5f486c482.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/darkrpmodification/lua/","darkrp_language/english.lua",[=[
--[[-----------------------------------------------------------------------
Fichier de langue de DarkRP (traduit en français)
---------------------------------------------------------------------------

Ce fichier contient tous les messages de DarkRP. À gauche du signe égal se trouve le nom
de la phrase : il ne faut JAMAIS le modifier. Seul le texte entre guillemets se traduit.

Les phrases sont enregistrées sous le code "en" (tout en bas du fichier) : c'est la langue
de secours de DarkRP. Tous les joueurs voient donc ces textes en français, quelle que soit
la langue de leur jeu (gmod_language).

= Règles à respecter =
- Garder les %s, %d et %% : ils sont remplacés par des noms, des montants ou des durées,
  et doivent rester dans le MÊME ORDRE qu'à l'origine.
- Garder les \n : ce sont des retours à la ligne.

= Attention =
Quand DarkRP est mis à jour, de nouvelles phrases peuvent apparaître : elles s'affichent
alors en anglais. Pour les lister, rejoignez le serveur, ouvrez la console et tapez :
    darkrp_getphrases "en"
puis copiez les phrases manquantes dans ce fichier et traduisez-les.
---------------------------------------------------------------------------]]

local my_language = {
    -- Administration
    need_admin = "Vous devez être administrateur pour pouvoir : %s",
    need_sadmin = "Vous devez être super-administrateur pour pouvoir : %s",
    no_privilege = "Vous n'avez pas les droits nécessaires pour faire cette action.",
    no_jail_pos = "Aucune position de prison.",
    invalid_x = "%s invalides ! %s",

    -- Menu F1
    f1ChatCommandTitle = "Commandes du chat",
    f1Search = "Rechercher...",

    -- Argent
    price = "Prix : %s%d",
    priceTag = "Prix : %s",
    reset_money = "%s a remis à zéro l'argent de tous les joueurs !",
    has_given = "%s vous a donné %s",
    you_gave = "Vous avez donné à %s : %s",
    npc_killpay = "%s pour avoir tué un PNJ !",
    profit = "bénéfice",
    loss = "perte",
    Donate = "Donner",
    you_donated = "Vous avez donné %s à %s !",
    has_donated = "%s a fait un don de %s !",

    -- Compatibilité avec les anciennes versions
    deducted_x = "Débité : %s%d",
    need_x = "Il vous manque %s%d",

    deducted_money = "Débité : %s",
    need_money = "Il vous manque %s",

    payday_message = "Jour de paie ! Vous avez reçu %s !",
    payday_unemployed = "Vous n'avez reçu aucun salaire car vous êtes sans emploi !",
    payday_missed = "Paie manquée ! (Vous êtes en prison)",

    property_tax = "Taxe foncière ! %s",
    property_tax_cant_afford = "Vous n'avez pas pu payer vos impôts ! Vos propriétés vous ont été retirées !",
    taxday = "Jour des impôts ! %s%% de vos revenus ont été prélevés !",

    found_cheque = "Vous avez trouvé un chèque de %s%s à votre nom, signé par %s.",
    cheque_details = "Ce chèque est au nom de %s.",
    cheque_torn = "Vous avez déchiré le chèque.",
    cheque_pay = "Payer : %s",
    signed = "Signé : %s",

    found_cash = "Vous avez ramassé %s%d !", -- compatibilité avec les anciennes versions
    found_money = "Vous avez ramassé %s !",

    owner_poor = "Le propriétaire (%s) est trop pauvre pour financer cette vente !",

    -- Police
    Wanted_text = "Recherché !",
    wanted = "Recherché par la police !\nRaison : %s",
    youre_arrested = "Vous avez été arrêté. Temps restant : %d secondes !",
    youre_arrested_by = "Vous avez été arrêté par %s.",
    youre_unarrested_by = "Vous avez été libéré par %s.",
    hes_arrested = "%s a été arrêté pour %d secondes !",
    hes_unarrested = "%s est sorti de prison !",
    warrant_ordered = "%s a demandé un mandat de perquisition contre %s. Raison : %s",
    warrant_request = "%s demande un mandat de perquisition contre %s\nRaison : %s",
    warrant_request2 = "Demande de mandat de perquisition envoyée au maire %s !",
    warrant_approved = "Mandat de perquisition accordé contre %s !\nRaison : %s\nDemandé par : %s",
    warrant_approved2 = "Vous pouvez maintenant perquisitionner son domicile.",
    warrant_denied = "Le maire %s a refusé votre demande de mandat de perquisition.",
    warrant_expired = "Le mandat de perquisition contre %s a expiré !",
    warrant_required = "Il vous faut un mandat pour pouvoir ouvrir cette porte.",
    warrant_required_unfreeze = "Il vous faut un mandat pour pouvoir dégeler ce prop.",
    warrant_required_unweld = "Il vous faut un mandat pour pouvoir dessouder ce prop.",
    wanted_by_police = "%s est recherché par la police !\nRaison : %s\nDemandé par : %s",
    wanted_by_police_print = "%s a lancé un avis de recherche contre %s, raison : %s",
    wanted_expired = "%s n'est plus recherché par la police.",
    wanted_revoked = "%s n'est plus recherché par la police.\nAnnulé par : %s",
    cant_arrest_other_cp = "Vous ne pouvez pas arrêter un autre membre des forces de l'ordre !",
    must_be_wanted_for_arrest = "Le joueur doit être recherché pour pouvoir être arrêté.",
    cant_arrest_fadmin_jailed = "Vous ne pouvez pas arrêter un joueur emprisonné par un administrateur.",
    cant_arrest_no_jail_pos = "Impossible d'arrêter qui que ce soit : aucune position de prison n'est définie !",
    cant_arrest_spawning_players = "Vous ne pouvez pas arrêter un joueur qui vient d'apparaître.",

    suspect_doesnt_exist = "Le suspect n'existe pas.",
    actor_doesnt_exist = "L'auteur de l'action n'existe pas.",
    get_a_warrant = "obtenir un mandat",
    remove_a_warrant = "annuler un mandat",
    make_someone_wanted = "lancer un avis de recherche",
    remove_wanted_status = "annuler un avis de recherche",
    already_a_warrant = "Il y a déjà un mandat de perquisition contre ce suspect.",
    not_warranted = "Il n'y a aucun mandat de perquisition contre cette personne.",
    already_wanted = "Le suspect est déjà recherché.",
    not_wanted = "Le suspect n'est pas recherché.",
    need_to_be_cp = "Vous devez faire partie des forces de l'ordre.",
    suspect_must_be_alive_to_do_x = "Le suspect doit être en vie pour pouvoir : %s.",
    suspect_already_arrested = "Le suspect est déjà en prison.",

    -- Joueurs
    health = "Vie : %s",
    job = "Métier : %s",
    salary = "Salaire : %s%s",
    wallet = "Portefeuille : %s%s",
    weapon = "Arme : %s",
    kills = "Meurtres : %s",
    deaths = "Morts : %s",
    rpname_changed = "%s a changé son nom RP en : %s",
    disconnected_player = "Joueur déconnecté",
    player = "joueur",

    -- Métiers
    need_to_be_before = "Vous devez d'abord être %s pour pouvoir devenir %s",
    need_to_make_vote = "Vous devez lancer un vote pour devenir %s !",
    team_limit_reached = "Impossible de devenir %s : la limite est atteinte.",
    wants_to_be = "%s\nveut devenir\n%s",
    has_not_been_made_team = "%s n'est pas devenu %s !",
    job_has_become = "%s est devenu %s !",

    -- Catastrophes
    meteor_approaching = "ATTENTION : une pluie de météores approche !",
    meteor_passing = "La pluie de météores s'éloigne.",
    meteor_enabled = "Les pluies de météores sont maintenant activées.",
    meteor_disabled = "Les pluies de météores sont maintenant désactivées.",
    earthquake_report = "Tremblement de terre de magnitude %s Mw signalé",
    earthtremor_report = "Secousse sismique de magnitude %s Mw signalée",

    -- Clés, véhicules et portes
    keys_allowed_to_coown = "Vous pouvez devenir copropriétaire\n(Rechargez avec les clés ou appuyez sur F2 pour devenir copropriétaire)\n",
    keys_other_allowed = "Copropriétaires autorisés :",
    keys_allow_ownership = "(Rechargez avec les clés ou appuyez sur F2 pour autoriser l'achat)",
    keys_disallow_ownership = "(Rechargez avec les clés ou appuyez sur F2 pour interdire l'achat)",
    keys_owned_by = "Propriétaire :",
    keys_unowned = "Sans propriétaire\n(Rechargez avec les clés ou appuyez sur F2 pour l'acheter)",
    keys_everyone = "(Rechargez avec les clés ou appuyez sur F2 pour l'ouvrir à tout le monde)",
    door_unown_arrested = "Vous ne pouvez pas acheter ou vendre de propriété en étant arrêté !",
    door_unownable = "Cette porte ne peut être ni achetée ni vendue !",
    door_sold = "Vous l'avez vendue pour %s",
    door_already_owned = "Cette porte appartient déjà à quelqu'un !",
    door_cannot_afford = "Vous n'avez pas les moyens d'acheter cette porte !",
    door_hobo_unable = "Un clochard ne peut pas acheter de porte !",
    vehicle_cannot_afford = "Vous n'avez pas les moyens d'acheter ce véhicule !",
    door_bought = "Vous avez acheté cette porte pour %s%s",
    vehicle_bought = "Vous avez acheté ce véhicule pour %s%s",
    door_need_to_own = "Vous devez posséder cette porte pour pouvoir : %s",
    door_rem_owners_unownable = "Impossible de retirer des propriétaires : cette porte ne peut pas être achetée !",
    door_add_owners_unownable = "Impossible d'ajouter des propriétaires : cette porte ne peut pas être achetée !",
    rp_addowner_already_owns_door = "%s possède déjà cette porte (ou est déjà autorisé à la posséder) !",
    add_owner = "Ajouter un propriétaire",
    remove_owner = "Retirer un propriétaire",
    coown_x = "Devenir copropriétaire (%s)",
    allow_ownership = "Autoriser l'achat",
    disallow_ownership = "Interdire l'achat",
    edit_door_group = "Modifier le groupe de la porte",
    door_groups = "Groupes de portes",
    door_group_doesnt_exist = "Ce groupe de portes n'existe pas !",
    door_group_set = "Groupe de portes appliqué.",
    sold_x_doors_for_y = "Vous avez vendu %d portes pour %s%d !", -- compatibilité avec les anciennes versions
    sold_x_doors = "Vous avez vendu %d portes pour %s !",
    no_doors_owned = "Vous ne possédez aucune porte !",

    -- Entités
    drugs = "drogue",
    Drugs = "Drogue",
    drug_lab = "Laboratoire de drogue",
    gun_lab = "Fabrique d'armes",
    any_lab = "un laboratoire",
    gun = "arme",
    microwave = "Micro-ondes",
    food = "nourriture",
    Food = "Nourriture",
    money_printer = "Imprimante à billets",
    tip_jar = "Pot à pourboires",

    sign_this_letter = "Signer cette lettre",
    signed_yours = "Cordialement,",

    money_printer_exploded = "Votre imprimante à billets a explosé !",
    money_printer_overheating = "Votre imprimante à billets surchauffe !",

    contents = "Contenu : ",
    amount = "Quantité : ",

    picking_lock = "Crochetage en cours",

    cannot_pocket_x = "Vous ne pouvez pas mettre ceci dans votre poche !",
    cannot_pocket_gravgunned = "Vous ne pouvez pas mettre ceci dans votre poche : quelqu'un le tient avec le gravity gun.",
    object_too_heavy = "Cet objet est trop lourd.",
    pocket_full = "Votre poche est pleine !",
    pocket_no_items = "Votre poche est vide.",
    drop_item = "Lâcher l'objet",

    bonus_destroying_entity = "la destruction de cette entité illégale",

    switched_burst = "Mode de tir : rafale.",
    switched_fully_auto = "Mode de tir : automatique.",
    switched_semi_auto = "Mode de tir : semi-automatique.",

    keypad_checker_shoot_keypad = "Tirez sur un digicode pour voir ce qu'il contrôle.",
    keypad_checker_shoot_entity = "Tirez sur une entité pour voir quels digicodes y sont reliés",
    keypad_checker_click_to_clear = "Clic droit pour effacer.",
    keypad_checker_entering_right_pass = "Saisie du bon code",
    keypad_checker_entering_wrong_pass = "Saisie d'un mauvais code",
    keypad_checker_after_right_pass = "après la saisie du bon code",
    keypad_checker_after_wrong_pass = "après la saisie d'un mauvais code",
    keypad_checker_right_pass_entered = "Bon code saisi",
    keypad_checker_wrong_pass_entered = "Mauvais code saisi",
    keypad_checker_controls_x_entities = "Ce digicode contrôle %d entités",
    keypad_checker_controlled_by_x_keypads = "Cette entité est contrôlée par %d digicodes",
    keypad_on = "ACTIVÉ",
    keypad_off = "DÉSACTIVÉ",
    seconds = "secondes",

    persons_weapons = "Armes de %s :",
    returned_persons_weapons = "Les armes confisquées de %s lui ont été rendues.",
    no_weapons_confiscated = "Aucune arme n'a été confisquée à %s !",
    no_illegal_weapons = "%s n'avait aucune arme.",
    confiscated_these_weapons = "Armes confisquées :",
    checking_weapons = "Confiscation des armes",

    shipment_antispam_wait = "Veuillez patienter avant de faire apparaître une autre cargaison.",
    createshipment = "Créer une cargaison",
    splitshipment = "Diviser cette cargaison",
    shipment_cannot_split = "Impossible de diviser cette cargaison.",

    -- Discussion
    hear_noone = "Personne ne peut vous entendre (%s) !",
    hear_everyone = "Tout le monde peut vous entendre !",
    hear_certain_persons = "Joueurs qui peuvent vous entendre (%s) : ",

    whisper = "chuchotement",
    yell = "cri",
    broadcast = "[Annonce !]",
    radio = "radio",
    request = "(DEMANDE !)",
    group = "(groupe)",
    demote = "(RÉTROGRADATION)",
    ooc = "HRP",
    radio_x = "Radio %d",

    talk = "discussion",
    speak = "micro",

    speak_in_ooc = "HRP",
    perform_your_action = "action /me",
    talk_to_your_group = "groupe",

    channel_set_to_x = "Canal réglé sur %s !",
    channel = "canal",

    -- Notifications
    disabled = "%s est désactivé ! %s",
    gm_spawnvehicle = "faire apparaître des véhicules",
    gm_spawnsent = "faire apparaître des entités scriptées (SENT)",
    gm_spawnnpc = "faire apparaître des PNJ",
    see_settings = "Voir les paramètres de DarkRP.",
    limit = "Vous avez atteint la limite : %s !",
    have_to_wait = "Vous devez encore attendre %d secondes avant d'utiliser %s !",
    must_be_looking_at = "Vous devez viser : %s !",
    incorrect_job = "Vous n'avez pas le bon métier pour : %s",
    unavailable = "Indisponible : %s",
    unable = "Impossible : %s. %s",
    cant_afford = "Vous n'avez pas les moyens : %s",
    created_x = "%s a créé : %s",
    cleaned_up = "Vos %s ont été supprimés.",
    you_bought_x = "Vous avez acheté %s pour %s%d.", -- compatibilité avec les anciennes versions
    you_bought = "Vous avez acheté %s pour %s.",
    you_got_yourself = "Vous avez obtenu : %s.",
    you_received_x = "Vous avez reçu %s pour %s.",

    created_first_jailpos = "Vous avez créé la première position de prison !",
    added_jailpos = "Vous avez ajouté une position de prison !",
    reset_add_jailpos = "Vous avez supprimé toutes les positions de prison et en avez ajouté une nouvelle ici.",
    created_spawnpos = "Vous avez ajouté un point d'apparition pour %s.",
    updated_spawnpos = "Vous avez supprimé tous les points d'apparition de %s et en avez ajouté un nouveau ici.",
    remove_spawnpos = "Vous avez supprimé tous les points d'apparition de %s.",
    do_not_own_ent = "Cette entité ne vous appartient pas !",
    cannot_drop_weapon = "Impossible de lâcher cette arme !",
    job_switch = "Échange de métier réussi !",
    job_switch_question = "Échanger votre métier avec %s ?",
    job_switch_requested = "Demande d'échange de métier envoyée.",
    switch_jobs = "échanger de métier",

    cooks_only = "Réservé aux cuisiniers.",

    -- Divers
    unknown = "Inconnu",
    arguments = "Arguments",
    no_one = "personne",
    door = "porte",
    vehicle = "véhicule",
    door_or_vehicle = "une porte ou un véhicule",
    driver = "Conducteur : %s",
    name = "Nom : %s",
    locked = "Verrouillé.",
    unlocked = "Déverrouillé.",
    player_doesnt_exist = "Ce joueur n'existe pas.",
    job_doesnt_exist = "Ce métier n'existe pas !",
    must_be_alive_to_do_x = "Vous devez être en vie pour : %s.",
    banned_or_demoted = "Banni/rétrogradé",
    wait_with_that = "Attendez un peu avant de refaire ça.",
    could_not_find = "Introuvable : %s",
    f3tovote = "Appuyez sur F3 pour voter",
    listen_up = "Écoutez bien :", -- Dans rp_tell ou rp_tellall
    nlr = "Règle de la nouvelle vie : ne vous vengez pas de votre arrestation ou de votre mort.",
    reset_settings = "Vous avez réinitialisé tous les paramètres !",
    must_be_x = "Vous devez être %s pour pouvoir : %s.",
    agenda = "agenda",
    agenda_updated = "L'agenda a été mis à jour",
    job_set = "%s a changé son métier en « %s »",
    demote_vote = "rétrogradation",
    demoted = "%s a été rétrogradé",
    demoted_not = "%s n'a pas été rétrogradé",
    demote_vote_started = "%s a lancé un vote pour rétrograder %s",
    demote_vote_text = "Proposé à la rétrogradation :\n%s", -- '%s' est ici la raison
    cant_demote_self = "Vous ne pouvez pas vous rétrograder vous-même.",
    i_want_to_demote_you = "Je veux vous rétrograder. Raison : %s",
    tried_to_avoid_demotion = "Vous avez tenté d'échapper à la rétrogradation. C'est raté : vous avez été rétrogradé.", -- petit malin !
    lockdown_started = "Le maire a déclenché un couvre-feu, rentrez chez vous !",
    lockdown_ended = "Le couvre-feu est terminé",
    gunlicense_requested = "%s a demandé un permis de port d'arme à %s",
    gunlicense_granted = "%s a accordé un permis de port d'arme à %s",
    gunlicense_denied = "%s a refusé un permis de port d'arme à %s",
    gunlicense_question_text = "Accorder un permis de port d'arme à %s ?",
    gunlicense_remove_vote_text = "%s a lancé un vote pour retirer le permis de port d'arme de %s",
    gunlicense_remove_vote_text2 = "Retirer le permis de port d'arme :\n%s", -- %s est la raison
    gunlicense_removed = "Le permis de %s a été retiré !",
    gunlicense_not_removed = "Le permis de %s n'a pas été retiré !",
    vote_specify_reason = "Vous devez préciser une raison !",
    vote_started = "Le vote a été lancé",
    vote_alone = "Vous avez gagné le vote car vous êtes seul sur le serveur.",
    you_cannot_vote = "Vous ne pouvez pas voter !",
    x_cancelled_vote = "%s a annulé le dernier vote.",
    cant_cancel_vote = "Impossible d'annuler le dernier vote : il n'y en a aucun !",
    jail_punishment = "Sanction pour déconnexion ! En prison pour : %d secondes.",
    admin_only = "Réservé aux admins !", -- Avec /addjailpos
    chief_or = "Chef ou ",-- Avec /addjailpos
    frozen = "Gelé.",
    recipient = "destinataire",
    forbidden_name = "Nom interdit.",
    illegal_characters = "Caractères interdits.",
    too_long = "Trop long.",
    too_short = "Trop court.",

    dead_in_jail = "Vous restez mort jusqu'à la fin de votre peine de prison !",
    died_in_jail = "%s est mort en prison !",

    credits_for = "CRÉDITS DE %s\n",
    credits_see_console = "Les crédits de DarkRP ont été affichés dans la console.",

    rp_getvehicles = "Véhicules disponibles pour les véhicules personnalisés :",

    data_not_loaded_one = "Vos données ne sont pas encore chargées. Veuillez patienter.",
    data_not_loaded_two = "Si le problème persiste, reconnectez-vous ou contactez un administrateur.",

    cant_spawn_weapons = "Vous ne pouvez pas faire apparaître d'armes.",
    drive_disabled = "La conduite est désactivée pour le moment.",
    property_disabled = "Cette propriété est désactivée pour le moment.",

    not_allowed_to_purchase = "Vous n'avez pas le droit d'acheter cet objet.",

    rp_teamban_hint = "rp_teamban [nom/ID du joueur] [nom/ID du métier]. Interdit un métier à un joueur.",
    rp_teamunban_hint = "rp_teamunban [nom/ID du joueur] [nom/ID du métier]. Lève l'interdiction d'un métier pour un joueur.",
    x_teambanned_y_for_z = "%s a interdit à %s d'être %s pendant %s minutes.",
    x_teamunbanned_y = "%s a de nouveau autorisé %s à être %s.",

    -- Compatibilité avec les anciennes versions :
    you_set_x_salary_to_y = "Vous avez réglé le salaire de %s à %s%d.",
    x_set_your_salary_to_y = "%s a réglé votre salaire à %s%d.",
    you_set_x_money_to_y = "Vous avez réglé l'argent de %s à %s%d.",
    x_set_your_money_to_y = "%s a réglé votre argent à %s%d.",

    you_set_x_salary = "Vous avez réglé le salaire de %s à %s.",
    x_set_your_salary = "%s a réglé votre salaire à %s.",
    you_set_x_money = "Vous avez réglé l'argent de %s à %s.",
    x_set_your_money = "%s a réglé votre argent à %s.",
    you_set_x_name = "Vous avez renommé %s en %s",
    x_set_your_name = "%s vous a renommé en %s",

    someone_stole_steam_name = "Quelqu'un utilise déjà votre nom Steam comme nom RP : un « 1 » a été ajouté après votre nom.", -- Aïe
    already_taken = "Déjà pris.",

    job_doesnt_require_vote_currently = "Ce métier ne nécessite pas de vote pour le moment !",

    x_made_you_a_y = "%s vous a fait devenir %s !",

    cmd_cant_be_run_server_console = "Cette commande ne peut pas être lancée depuis la console du serveur.",

    -- Loterie
    lottery_started = "Une loterie commence ! Participer pour %s%d ?", -- compatibilité avec les anciennes versions
    lottery_has_started = "Une loterie commence ! Participer pour %s ?",
    lottery_entered = "Vous participez à la loterie pour %s",
    lottery_not_entered = "%s ne participe pas à la loterie",
    lottery_noone_entered = "Personne n'a participé à la loterie",
    lottery_won = "%s a gagné la loterie ! Gain : %s",
    lottery = "loterie",
    lottery_please_specify_an_entry_cost = "Indiquez un prix de participation (%s-%s)",
    too_few_players_for_lottery = "Pas assez de joueurs pour lancer une loterie. Il en faut au moins %d",
    lottery_ongoing = "Impossible de lancer une loterie : une loterie est déjà en cours",

    -- Animations
    custom_animation = "Animation personnalisée !",
    bow = "Saluer",
    sexy_dance = "Danse sexy",
    follow_me = "Suivez-moi !",
    laugh = "Rire",
    lion_pose = "Pose du lion",
    nonverbal_no = "Non de la tête",
    thumbs_up = "Pouce levé",
    wave = "Faire coucou",
    dance = "Danser",

    -- Faim
    starving = "Vous mourez de faim !",

    -- AFK
    afk_mode = "Mode AFK",
    unable_afk_spam_prevention = "Veuillez patienter avant de repasser AFK.",
    salary_frozen = "Votre salaire est suspendu.",
    salary_restored = "Bon retour, votre salaire est rétabli.",
    no_auto_demote = "Vous ne serez pas rétrogradé automatiquement.",
    youre_afk_demoted = "Vous avez été rétrogradé pour être resté AFK trop longtemps. La prochaine fois, utilisez /afk.",
    hes_afk_demoted = "%s a été rétrogradé pour être resté AFK trop longtemps.",
    afk_cmd_to_exit = "Tapez /afk pour quitter le mode AFK.",
    player_now_afk = "%s est maintenant AFK.",
    player_no_longer_afk = "%s n'est plus AFK.",

    -- Menu des contrats
    hit = "contrat",
    hitman = "Tueur à gages",
    current_hit = "Contrat : %s",
    cannot_request_hit = "Impossible de demander un contrat ! %s",
    hitmenu_request = "Demander",
    player_not_hitman = "Ce joueur n'est pas un tueur à gages !",
    distance_too_big = "Vous êtes trop loin.",
    hitman_no_suicide = "Le tueur à gages ne va pas se tuer lui-même.",
    hitman_no_self_order = "Un tueur à gages ne peut pas commander un contrat pour lui-même.",
    hitman_already_has_hit = "Le tueur à gages a déjà un contrat en cours.",
    price_too_low = "Prix trop bas !",
    hit_target_recently_killed_by_hit = "La cible a récemment été tuée lors d'un contrat,",
    customer_recently_bought_hit = "Le client a récemment demandé un contrat.",
    accept_hit_question = "Accepter le contrat de %s\nsur %s pour %s%d ?", -- compatibilité avec les anciennes versions
    accept_hit_request = "Accepter le contrat de %s\nsur %s pour %s ?",
    hit_requested = "Contrat demandé !",
    hit_aborted = "Contrat annulé ! %s",
    hit_accepted = "Contrat accepté !",
    hit_declined = "Le tueur à gages a refusé le contrat !",
    hitman_left_server = "Le tueur à gages a quitté le serveur !",
    customer_left_server = "Le client a quitté le serveur !",
    target_left_server = "La cible a quitté le serveur !",
    hit_price_set_to_x = "Prix du contrat fixé à %s%d.", -- compatibilité avec les anciennes versions
    hit_price_set = "Prix du contrat fixé à %s.",
    hit_complete = "Contrat de %s rempli !",
    hitman_died = "Le tueur à gages est mort !",
    target_died = "La cible est morte !",
    hitman_arrested = "Le tueur à gages a été arrêté !",
    hitman_changed_team = "Le tueur à gages a changé de métier !",
    x_had_hit_ordered_by_y = "%s avait un contrat en cours commandé par %s",
    place_a_hit = "commander un contrat !",
    hit_cancel = "annulation du contrat !",
    hit_cancelled = "Le contrat a été annulé !",
    no_active_hit = "Vous n'avez aucun contrat en cours !",

    -- Restrictions de vote
    hobos_no_rights = "Les clochards n'ont pas le droit de vote !",
    gangsters_cant_vote_for_government = "Les gangsters ne peuvent pas voter pour ce qui concerne le gouvernement !",
    government_cant_vote_for_gangsters = "Les membres du gouvernement ne peuvent pas voter pour ce qui concerne les gangsters !",

    -- Interfaces, et encore un peu de portes et de véhicules
    vote = "Vote",
    time = "Temps : %d",
    yes = "Oui",
    no = "Non",
    ok = "D'accord",
    cancel = "Annuler",
    add = "Ajouter",
    remove = "Retirer",
    none = "Aucun",

    x_options = "Options (%s)",
    sell_x = "Vendre (%s)",
    set_x_title = "Nommer (%s)",
    set_x_title_long = "Donner un nom à l'élément que vous visez (%s).",
    jobs = "Métiers",
    buy_x = "Acheter %s",

    -- Menu F4
    ammo = "munitions",
    weapon_ = "arme",
    no_extra_weapons = "Ce métier n'a aucune arme supplémentaire.",
    become_job = "Choisir ce métier",
    create_vote_for_job = "Lancer un vote",
    shipment = "cargaison",
    Shipments = "Cargaisons",
    shipments = "cargaisons",
    F4guns = "Armes",
    F4entities = "Divers",
    F4ammo = "Munitions",
    F4vehicles = "Véhicules",

    -- Onglet 1
    give_money = "Donner de l'argent au joueur que vous visez",
    drop_money = "Jeter de l'argent",
    change_name = "Changer votre nom RP",
    go_to_sleep = "Dormir / se réveiller",
    drop_weapon = "Lâcher l'arme en main",
    buy_health = "Acheter de la vie (%s)",
    request_gunlicense = "Demander un permis de port d'arme",
    demote_player_menu = "Rétrograder un joueur",

    searchwarrantbutton = "Lancer un avis de recherche",
    unwarrantbutton = "Annuler l'avis de recherche d'un joueur",
    noone_available = "Personne n'est disponible",
    request_warrant = "Demander un mandat de perquisition contre un joueur",
    make_wanted = "Lancer un avis de recherche",
    make_unwanted = "Annuler un avis de recherche",
    set_jailpos = "Définir la position de la prison",
    add_jailpos = "Ajouter une position de prison",

    set_custom_job = "Définir un métier personnalisé (Entrée pour valider)",

    set_agenda = "Définir l'agenda (Entrée pour valider)",

    initiate_lockdown = "Déclencher un couvre-feu",
    stop_lockdown = "Arrêter le couvre-feu",
    start_lottery = "Lancer une loterie",
    give_license_lookingat = "Donner un permis de port d'arme à <lookingat>",

    laws_of_the_land = "LOIS DE LA VILLE",
    law_added = "Loi ajoutée.",
    law_removed = "Loi retirée.",
    law_reset = "Lois réinitialisées.",
    law_too_short = "Loi trop courte.",
    laws_full = "Le tableau des lois est plein.",
    default_law_change_denied = "Vous n'avez pas le droit de modifier les lois par défaut.",

    -- Deuxième onglet
    job_name = "Nom : ",
    job_description = "Description : ",
    job_weapons = "Armes : ",

    -- Onglet des entités
    buy_a = "Acheter %s : %s",

    -- Onglet des armes sous permis
    license_tab = [[Armes sous permis

    Cochez les armes que l'on peut obtenir SANS permis !
    ]],
    license_tab_other_weapons = "Autres armes :",
}

-- Le code de langue est le plus souvent (mais pas toujours) un code à deux lettres.
-- "en" est la langue de secours de DarkRP : l'enregistrer ici affiche ces textes à tout
-- le monde, quelle que soit la langue du jeu. Le code doit être une valeur valide de gmod_language.
DarkRP.addLanguage("en", my_language)
]=])
A("addons/darkrpmodification/lua/","darkrp_modules/extraf4tab/cl_fancytab.lua",[=[
--[[---------------------------------------------------------------------------
Module d'exemple : ajouter un onglet au menu F4.
---------------------------------------------------------------------------]]

if true then return end -- SUPPRIMEZ CETTE LIGNE POUR ACTIVER CE MODULE

local url = "https://darkrp.miraheze.org/wiki/Main_Page"
local tabName = "Accueil"

local function createF4MenuTab()
    -- DarkRP.switchTabOrder(2, 3) -- Retirez le "--" de cette ligne pour placer le troisième onglet à gauche du deuxième !
    -- DarkRP.removeF4MenuTab("Munitions") -- Retirez le "--" de cette ligne pour supprimer l'onglet des munitions !

    local webPage = vgui.Create("F1HTML")
    webPage:OpenURL(url)
    DarkRP.addF4MenuTab(tabName, webPage)
end
hook.Add("F4MenuTabs", "MyCustomF4MenuTab", createF4MenuTab)
]=])
A("addons/darkrpmodification/lua/","darkrp_modules/hudreplacement/cl_hudreplacement.lua",[=[
--[[---------------------------------------------------------------------------
Quels éléments du HUD par défaut faut-il masquer ?
---------------------------------------------------------------------------]]

local hideHUDElements = {
    -- Si DarkRP_HUD est à true, TOUT le HUD de DarkRP est désactivé : la barre de vie et le reste,
    -- mais aussi l'agenda, les icônes du chat vocal, le texte du couvre-feu, le texte « arrêté » et les noms au-dessus des joueurs
    ["DarkRP_HUD"] = false,

    -- DarkRP_EntityDisplay est le texte affiché au-dessus d'un joueur quand on le regarde.
    -- Il affiche aussi les informations des portes et des véhicules
    ["DarkRP_EntityDisplay"] = false,

    -- C'est sans doute le premier que vous voudrez remplacer
    -- DarkRP_LocalPlayerHUD est le HUD par défaut en bas à gauche de l'écran
    -- Il affiche votre vie, votre métier, votre salaire et votre portefeuille, mais PAS la faim (si hungermod est activé)
    ["DarkRP_LocalPlayerHUD"] = false,

    -- Si hungermod est activé, une barre de faim s'affiche dans DarkRP_LocalPlayerHUD
    -- Elle n'est pas masquée avec DarkRP_LocalPlayerHUD : il faut aussi désactiver DarkRP_Hungermod
    ["DarkRP_Hungermod"] = false,

    -- Affichage de l'agenda DarkRP
    ["DarkRP_Agenda"] = false,

    -- Informations du couvre-feu à l'écran
    ["DarkRP_LockdownHUD"] = false,

    -- Affichage « arrêté »
    ["DarkRP_ArrestedHUD"] = false,

    -- Liste des joueurs qui vous entendent, quand vous ouvrez le chat ou parlez au micro
    ["DarkRP_ChatReceivers"] = false,

    -- Liste des morts (kill feed) affichée en haut à droite. Élément moteur GMod,
    -- pas DarkRP. Mis à true pour le masquer.
    ["CHudDeathNotice"] = true,
}

-- Voici le code qui empêche réellement l'affichage.
hook.Add("HUDShouldDraw", "HideDefaultDarkRPHud", function(name)
    if hideHUDElements[name] then return false end
end)

if true then return end -- SUPPRIMEZ CETTE LIGNE POUR ACTIVER LE HUD PERSONNALISÉ CI-DESSOUS

--[[---------------------------------------------------------------------------
Le HUD personnalisé
n'affiche que la vie
---------------------------------------------------------------------------]]
local Health = 0
local function hudPaint()
    local x, y = 30, ScrH() - 20
    local localplayer = LocalPlayer()
    Health = math.min(100, (Health == localplayer:Health() and Health) or Lerp(0.1, Health, localplayer:Health()))

    local DrawHealth = math.Min(Health / GAMEMODE.Config.startinghealth, 1)
    local Border = math.Min(6, math.pow(2, math.Round(3 * DrawHealth)))
    draw.RoundedBox(Border, x + 4, y - 30, 200 - 8, 20, Color(0,0,0,200))
    draw.RoundedBox(Border, x + 5, y - 29, (200 - 9) * DrawHealth, 18, Color(140,0,0,180))

    draw.DrawText(math.Max(0, math.Round(localplayer:Health())), "DarkRPHUD2", x + 4 + (200 - 8) / 2, y - 32, Color(255, 255, 255, 200), 1)

    -- Armure
    local armor = localplayer:Armor()
    if armor ~= 0 then
        draw.RoundedBox(2, x + 4, y - 15, (200 - 8) * armor / 100, 5, Color(0, 0, 255, 255))
    end
end
hook.Add("HUDPaint", "DarkRP_Mod_HUDPaint", hudPaint)
]=])
A("addons/darkrpmodification/lua/","darkrp_modules/noignite/sh_init.lua",[=[
--[[---------------------------------------------------------------------------
    Retire l'option "Ignite" (enflammer) du menu contextuel (clic droit) pour
    les joueurs : evite qu'ils mettent le feu aux props.

    Par defaut les ADMINS la conservent (pratique pour le staff). Pour la retirer
    a TOUT LE MONDE (admins compris), passe ALLOW_ADMINS a false ci-dessous.

    Methode : on enrobe le Filter de la propriete "ignite".
    - Cote client : l'option n'apparait plus dans le menu pour les non-autorises.
    - Cote serveur : le Filter est revalide avant l'action, donc l'ignite est
      refuse meme si quelqu'un tente de forcer le net message (anti-contournement).
    Independant des hooks CanProperty d'autres addons (gProtect, DarkRP...).
---------------------------------------------------------------------------]]

local ALLOW_ADMINS = true -- false = personne ne peut ignite (admins inclus)

local function cz_RestrictIgnite()
    if not properties or not properties.List then return end

    local prop = properties.List["ignite"]
    if not prop or prop.cz_ignitePatched then return end -- evite un double-wrap (reload)
    prop.cz_ignitePatched = true

    local oldFilter = prop.Filter
    prop.Filter = function(self, ent, ply)
        if not (ALLOW_ADMINS and IsValid(ply) and ply:IsAdmin()) then
            return false
        end
        -- Autorise : on respecte le comportement d'origine (proprietaire, etc.)
        if oldFilter then return oldFilter(self, ent, ply) end
        return true
    end
end

-- Les proprietes du sandbox sont enregistrees tot ; InitPostEntity garantit
-- qu'elles existent au moment ou on patche (cote client comme serveur).
hook.Add("InitPostEntity", "DRPMod_RestrictIgnite", cz_RestrictIgnite)
-- Securite : si le fichier est recharge a chaud (autorefresh) apres InitPostEntity,
-- InitPostEntity ne refire pas -> on patche aussi immediatement.
cz_RestrictIgnite()
]=])
A("addons/darkrpmodification/lua/","darkrp_modules/weaponsettings/sh_weaponsettings.lua",[=[
-- Ne pas toucher à ces deux lignes :
local weapon = weapons.GetStored
local function edit()
--[[
---------------------------------------------------------------------------
Module de modification des réglages des armes
---------------------------------------------------------------------------

Ce module permet de modifier les réglages des armes. Voici comment ça marche.
On ajoute une ligne par arme et par réglage, sous cette forme :
weapon "NOM DE CLASSE DE L'ARME".REGLAGE = VALEUR



IMPORTANT :
    - Attention aux guillemets autour du nom de classe de l'arme !
    - Attention au '.' entre le nom de classe et le réglage !
    - La casse COMPTE. PrintName N'EST PAS la même chose que printname !
    - MODIFIER LES RÉGLAGES, CE N'EST PAS RECODER L'ARME. MERCI DE LAISSER LE CHAMP DES AUTEURS INTACT.
    - Techniquement, on peut modifier n'importe quel champ de l'arme. Les plus avancés peuvent même remplacer PrimaryAttack par exemple.
    - Ce système ne se limite pas aux armes fournies avec DarkRP.

Exemples :

-- Le principe : on remplace le "SWEP" au début de chaque réglage, comme dans SWEP.Primary.Ammo = "pistol",
par votre personnalisation dans ce fichier, par exemple "weapon_deagle2".Primary.Ammo = "ar2"

-- Renommer la matraque électrique en « Matraque ». Remarque : les guillemets sont importants !
weapon "stunstick".PrintName = "Matraque"

-- Changer les instructions de la matraque d'arrestation. Attention aux guillemets ! Le '\n' est un retour à la ligne.
weapon "arrest_stick".Instructions = "Clic gauche pour arrêter\nClic droit pour changer de matraque"

-- Régler les dégâts du P228 à 20 par balle. Remarque : PAS de guillemets autour de 20, c'est un simple nombre.
weapon "weapon_p2282".Primary.Damage = 20


LISTE DES ARMES PAR DÉFAUT DE DARKRP :
Les noms de classe des armes par défaut de DarkRP sont listés sur cette page :
https://github.com/FPtje/DarkRP/tree/master/entities/weapons

Documentation supplémentaire sur les fonctions des armes sur cette page :
https://github.com/FPtje/darkrpmodification/blob/master/lua/weapons/weapon_ak47custom/shared.lua

Ce sont les noms des dossiers qui comptent (les dossiers qui contiennent le shared.lua des armes), par ex. keys, med_kit, door_ram, weapon_m42, etc.

QUELQUES RÉGLAGES MODIFIABLES AVEC CETTE MÉTHODE :
    - PrintName
    - Instructions
    - Contact
    - Purpose
    - Category
    - Recoil
    - Damage
    - NumShots
    - Cone
    - ClipSize
    - Delay
    - DefaultClip

Cette liste n'est pas complète.

-- AJOUTEZ LES RÉGLAGES DES ARMES SOUS CETTE LIGNE
]] -----------------------------------------


--------------------------------------------
-- AJOUTEZ LES RÉGLAGES DES ARMES AU-DESSUS DE CETTE LIGNE
-- Ne pas toucher non plus aux lignes ci-dessous. Elles sont nécessaires au fonctionnement.
end
hook.Add("OnGamemodeLoaded", "weaponsettings", edit)
hook.Add("OnReloaded", "weaponsettings", edit)
]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/lang/cl_lang.lua",[=[
net.Receive("ashop_notify", function()
    local str
    if net.ReadBool() then
        local uid = net.ReadUInt(math.log(#ashop.lang.IDToStr, 2)+1)
        local tbl = {}

        for i = 1, net.ReadUInt(3) do
            table.insert(tbl, net.ReadString())
        end

        local good, res = pcall(function()
            return ashop.FormatLanguage(uid, unpack(tbl))
        end)

        if !good then
            notification.AddLegacy("[ashop] Issue while getting formatted string of: " .. ashop.lang.IDToStr[uid], 1, 4)
            return
        else
            str = res
        end
    else
        str = net.ReadString()
    end

    notification.AddLegacy(str, net.ReadInt(5) or 0, net.ReadInt(5) or 4)
end)]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/lang/sh_lang.lua",[=[
ashop.lang.StrToID = {}
ashop.lang.IDToStr = {}

for k, v in pairs(ashop.lang.l) do
	local place = #ashop.lang.IDToStr + 1
	ashop.lang.IDToStr[place] = k
	ashop.lang.StrToID[k] = place
end

function ashop.L(info, ...)
    local str = ashop.lang.IDToStr[info] or info

    if !ashop.lang.l[str] then
        print("[ashop] Not found: " .. str)
        return "[ashop] Not found: " .. str
    else
        return string.format(ashop.lang.l[str], ...)
    end
end]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/sh_cami.lua",[=[
--[[
CAMI - Common Admin Mod Interface.
Copyright 2020 CAMI Contributors

Makes admin mods intercompatible and provides an abstract privilege interface
for third party addons.

Follows the specification on this page:
https://github.com/glua/CAMI/blob/master/README.md

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

-- Version number in YearMonthDay format.
local version = 20211019

if CAMI and CAMI.Version >= version then return end

CAMI = CAMI or {}
CAMI.Version = version


--- @class CAMI_USERGROUP
--- defines the charactaristics of a usergroup
--- @field Name string @The name of the usergroup
--- @field Inherits string @The name of the usergroup this usergroup inherits from
--- @field CAMI_Source string @The source specified by the admin mod which registered this usergroup (if any, converted to a string)

--- @class CAMI_PRIVILEGE
--- defines the charactaristics of a privilege
--- @field Name string @The name of the privilege
--- @field MinAccess "'user'" | "'admin'" | "'superadmin'" @Default group that should have this privilege
--- @field Description string | nil @Optional text describing the purpose of the privilege
local CAMI_PRIVILEGE = {}
--- Optional function to check if a player has access to this privilege
--- (and optionally execute it on another player)
---
--- ⚠ **Warning**: This function may not be called by all admin mods
--- @param actor GPlayer @The player
--- @param target GPlayer | nil @Optional - the target
--- @return boolean @If they can or not
--- @return string | nil @Optional reason
function CAMI_PRIVILEGE:HasAccess(actor, target)
end

--- Contains the registered CAMI_USERGROUP usergroup structures.
--- Indexed by usergroup name.
--- @type CAMI_USERGROUP[]
local usergroups = CAMI.GetUsergroups and CAMI.GetUsergroups() or {
    user = {
        Name = "user",
        Inherits = "user",
        CAMI_Source = "Garry's Mod",
    },
    admin = {
        Name = "admin",
        Inherits = "user",
        CAMI_Source = "Garry's Mod",
    },
    superadmin = {
        Name = "superadmin",
        Inherits = "admin",
        CAMI_Source = "Garry's Mod",
    }
}

--- Contains the registered CAMI_PRIVILEGE privilege structures.
--- Indexed by privilege name.
--- @type CAMI_PRIVILEGE[]
local privileges = CAMI.GetPrivileges and CAMI.GetPrivileges() or {}

--- Registers a usergroup with CAMI.
---
--- Use the source parameter to make sure CAMI.RegisterUsergroup function and
--- the CAMI.OnUsergroupRegistered hook don't cause an infinite loop
--- @param usergroup CAMI_USERGROUP @The structure for the usergroup you want to register
--- @param source any @Identifier for your own admin mod. Can be anything.
--- @return CAMI_USERGROUP @The usergroup given as an argument
function CAMI.RegisterUsergroup(usergroup, source)
    if source then
        usergroup.CAMI_Source = tostring(source)
    end
    usergroups[usergroup.Name] = usergroup

    hook.Call("CAMI.OnUsergroupRegistered", nil, usergroup, source)
    return usergroup
end

--- Unregisters a usergroup from CAMI. This will call a hook that will notify
--- all other admin mods of the removal.
---
--- ⚠ **Warning**: Call only when the usergroup is to be permanently removed.
---
--- Use the source parameter to make sure CAMI.UnregisterUsergroup function and
--- the CAMI.OnUsergroupUnregistered hook don't cause an infinite loop
--- @param usergroupName string @The name of the usergroup.
--- @param source any @Identifier for your own admin mod. Can be anything.
--- @return boolean @Whether the unregistering succeeded.
function CAMI.UnregisterUsergroup(usergroupName, source)
    if not usergroups[usergroupName] then return false end

    local usergroup = usergroups[usergroupName]
    usergroups[usergroupName] = nil

    hook.Call("CAMI.OnUsergroupUnregistered", nil, usergroup, source)

    return true
end

--- Retrieves all registered usergroups.
--- @return CAMI_USERGROUP[] @Usergroups indexed by their names.
function CAMI.GetUsergroups()
    return usergroups
end

--- Receives information about a usergroup.
--- @param usergroupName string
--- @return CAMI_USERGROUP | nil @Returns nil when the usergroup does not exist.
function CAMI.GetUsergroup(usergroupName)
    return usergroups[usergroupName]
end

--- Checks to see if potentialAncestor is an ancestor of usergroupName.
--- All usergroups are ancestors of themselves.
---
--- Examples:
--- * `user` is an ancestor of `admin` and also `superadmin`
--- * `admin` is an ancestor of `superadmin`, but not `user`
--- @param usergroupName string @The usergroup to query
--- @param potentialAncestor string @The ancestor to query
--- @return boolean @Whether usergroupName inherits potentialAncestor.
function CAMI.UsergroupInherits(usergroupName, potentialAncestor)
    repeat
        if usergroupName == potentialAncestor then return true end

        usergroupName = usergroups[usergroupName] and
                         usergroups[usergroupName].Inherits or
                         usergroupName
    until not usergroups[usergroupName] or
          usergroups[usergroupName].Inherits == usergroupName

    -- One can only be sure the usergroup inherits from user if the
    -- usergroup isn't registered.
    return usergroupName == potentialAncestor or potentialAncestor == "user"
end

--- Find the base group a usergroup inherits from.
---
--- This function traverses down the inheritence chain, so for example if you have
--- `user` -> `group1` -> `group2`
--- this function will return `user` if you pass it `group2`.
---
--- ℹ **NOTE**: All usergroups must eventually inherit either user, admin or superadmin.
--- @param usergroupName string @The name of the usergroup
--- @return "'user'" | "'admin'" | "'superadmin'" @The name of the root usergroup
function CAMI.InheritanceRoot(usergroupName)
    if not usergroups[usergroupName] then return end

    local inherits = usergroups[usergroupName].Inherits
    while inherits ~= usergroups[usergroupName].Inherits do
        usergroupName = usergroups[usergroupName].Inherits
    end

    return usergroupName
end

--- Registers an addon privilege with CAMI.
---
--- ⚠ **Warning**: This should only be used by addons. Admin mods must *NOT*
---  register their privileges using this function.
--- @param privilege CAMI_PRIVILEGE
--- @return CAMI_PRIVILEGE @The privilege given as argument.
function CAMI.RegisterPrivilege(privilege)
    privileges[privilege.Name] = privilege

    hook.Call("CAMI.OnPrivilegeRegistered", nil, privilege)

    return privilege
end

--- Unregisters a privilege from CAMI.
--- This will call a hook that will notify any admin mods of the removal.
---
--- ⚠ **Warning**: Call only when the privilege is to be permanently removed.
--- @param privilegeName string @The name of the privilege.
--- @return boolean @Whether the unregistering succeeded.
function CAMI.UnregisterPrivilege(privilegeName)
    if not privileges[privilegeName] then return false end

    local privilege = privileges[privilegeName]
    privileges[privilegeName] = nil

    hook.Call("CAMI.OnPrivilegeUnregistered", nil, privilege)

    return true
end

--- Retrieves all registered privileges.
--- @return CAMI_PRIVILEGE[] @All privileges indexed by their names.
function CAMI.GetPrivileges()
    return privileges
end

--- Receives information about a privilege.
--- @param privilegeName string
--- @return CAMI_PRIVILEGE | nil
function CAMI.GetPrivilege(privilegeName)
    return privileges[privilegeName]
end

-- Default access handler
local defaultAccessHandler = {["CAMI.PlayerHasAccess"] =
    function(_, actorPly, privilegeName, callback, targetPly, extraInfoTbl)
        -- The server always has access in the fallback
        if not IsValid(actorPly) then return callback(true, "Fallback.") end

        local priv = privileges[privilegeName]

        local fallback = extraInfoTbl and (
            not extraInfoTbl.Fallback and actorPly:IsAdmin() or
            extraInfoTbl.Fallback == "user" and true or
            extraInfoTbl.Fallback == "admin" and actorPly:IsAdmin() or
            extraInfoTbl.Fallback == "superadmin" and actorPly:IsSuperAdmin())


        if not priv then return callback(fallback, "Fallback.") end

        local hasAccess =
            priv.MinAccess == "user" or
            priv.MinAccess == "admin" and actorPly:IsAdmin() or
            priv.MinAccess == "superadmin" and actorPly:IsSuperAdmin()

        if hasAccess and priv.HasAccess then
            hasAccess = priv:HasAccess(actorPly, targetPly)
        end

        callback(hasAccess, "Fallback.")
    end,
    ["CAMI.SteamIDHasAccess"] =
    function(_, _, _, callback)
        callback(false, "No information available.")
    end
}

--- @class CAMI_ACCESS_EXTRA_INFO
--- @field Fallback "'user'" | "'admin'" | "'superadmin'" @Fallback status for if the privilege doesn't exist. Defaults to `admin`.
--- @field IgnoreImmunity boolean @Ignore any immunity mechanisms an admin mod might have.
--- @field CommandArguments table @Extra arguments that were given to the privilege command.

--- Checks if a player has access to a privilege
--- (and optionally can execute it on targetPly)
---
--- This function is designed to be asynchronous but will be invoked
---  synchronously if no callback is passed.
---
--- ⚠ **Warning**: If the currently installed admin mod does not support
---                 synchronous queries, this function will throw an error!
--- @param actorPly GPlayer @The player to query
--- @param privilegeName string @The privilege to query
--- @param callback fun(hasAccess: boolean, reason: string|nil) @Callback to receive the answer, or nil for synchronous
--- @param targetPly GPlayer | nil @Optional - target for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
--- @return boolean | nil @Synchronous only - if the player has the privilege
--- @return string | nil @Synchronous only - optional reason from admin mod
function CAMI.PlayerHasAccess(actorPly, privilegeName, callback, targetPly,
extraInfoTbl)
    local hasAccess, reason = nil, nil
    local callback_ = callback or function(hA, r) hasAccess, reason = hA, r end

    hook.Call("CAMI.PlayerHasAccess", defaultAccessHandler, actorPly,
        privilegeName, callback_, targetPly, extraInfoTbl)

    if callback ~= nil then return end

    if hasAccess == nil then
        local err = [[The function CAMI.PlayerHasAccess was used to find out
        whether Player %s has privilege "%s", but an admin mod did not give an
        immediate answer!]]
        error(string.format(err,
            actorPly:IsPlayer() and actorPly:Nick() or tostring(actorPly),
            privilegeName))
    end

    return hasAccess, reason
end

--- Get all the players on the server with a certain privilege
--- (and optionally who can execute it on targetPly)
---
--- ℹ **NOTE**: This is an asynchronous function!
--- @param privilegeName string @The privilege to query
--- @param callback fun(players: GPlayer[]) @Callback to receive the answer
--- @param targetPly GPlayer | nil @Optional - target for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
function CAMI.GetPlayersWithAccess(privilegeName, callback, targetPly,
extraInfoTbl)
    local allowedPlys = {}
    local allPlys = player.GetAll()
    local countdown = #allPlys

    local function onResult(ply, hasAccess, _)
        countdown = countdown - 1

        if hasAccess then table.insert(allowedPlys, ply) end
        if countdown == 0 then callback(allowedPlys) end
    end

    for _, ply in ipairs(allPlys) do
        CAMI.PlayerHasAccess(ply, privilegeName,
            function(...) onResult(ply, ...) end,
            targetPly, extraInfoTbl)
    end
end

--- @class CAMI_STEAM_ACCESS_EXTRA_INFO
--- @field IgnoreImmunity boolean @Ignore any immunity mechanisms an admin mod might have.
--- @field CommandArguments table @Extra arguments that were given to the privilege command.

--- Checks if a (potentially offline) SteamID has access to a privilege
--- (and optionally if they can execute it on a target SteamID)
---
--- ℹ **NOTE**: This is an asynchronous function!
--- @param actorSteam string | nil @The SteamID to query
--- @param privilegeName string @The privilege to query
--- @param callback fun(hasAccess: boolean, reason: string|nil) @Callback to receive  the answer
--- @param targetSteam string | nil @Optional - target SteamID for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_STEAM_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
function CAMI.SteamIDHasAccess(actorSteam, privilegeName, callback,
targetSteam, extraInfoTbl)
    hook.Call("CAMI.SteamIDHasAccess", defaultAccessHandler, actorSteam,
        privilegeName, callback, targetSteam, extraInfoTbl)
end

--- Signify that your admin mod has changed the usergroup of a player. This
--- function communicates to other admin mods what it thinks the usergroup
--- of a player should be.
---
--- Listen to the hook to receive the usergroup changes of other admin mods.
--- @param ply GPlayer @The player for which the usergroup is changed
--- @param old string @The previous usergroup of the player.
--- @param new string @The new usergroup of the player.
--- @param source any @Identifier for your own admin mod. Can be anything.
function CAMI.SignalUserGroupChanged(ply, old, new, source)
    hook.Call("CAMI.PlayerUsergroupChanged", nil, ply, old, new, source)
end

--- Signify that your admin mod has changed the usergroup of a disconnected
--- player. This communicates to other admin mods what it thinks the usergroup
--- of a player should be.
---
--- Listen to the hook to receive the usergroup changes of other admin mods.
--- @param steamId string @The steam ID of the player for which the usergroup is changed
--- @param old string @The previous usergroup of the player.
--- @param new string @The new usergroup of the player.
--- @param source any @Identifier for your own admin mod. Can be anything.
function CAMI.SignalSteamIDUserGroupChanged(steamId, old, new, source)
    hook.Call("CAMI.SteamIDUsergroupChanged", nil, steamId, old, new, source)
end]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/sh_colors.lua",[=[
function ashop.GetColor(name, alpha)
    local clr = ashop.Config.colors[name]
    return alpha and ColorAlpha(clr, alpha) or clr
end]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/sh_object_types.lua",[=[
ashop.object_types = ashop.object_types or {}
local lock = false

local unloaded_types = {}
local nameToIndex = {}

function ashop.RegisterObjectType(t)
    assert(t and t.Name, "Trying to load a object_type without name")
    assert(t and t.UniqueIdentifier, "Trying to load a object_type without UniqueIdentifier: " .. t.Name)

    if lock then
        for k, v in pairs(ashop.object_types) do
            if v.UniqueIdentifier == t.UniqueIdentifier then
                print('[AShop] Merging the object_type ' .. t.UniqueIdentifier .. ' with the existing one.')
                table.Merge(ashop.object_types[k], t)

                if SERVER then
                    print("[AShop] Refresh object_type " .. t.UniqueIdentifier .. ", this only refresh functions.")
                end
                return
            end
        end

        error("Trying to register a object_type after loading")
    end

    t = hook.Run("ashop_preRegisterObjectType", t) or t

    if nameToIndex[t.UniqueIdentifier] then
        table.Merge(unloaded_types[nameToIndex[t.UniqueIdentifier]], t)
    else
        local index = table.insert(unloaded_types, t)
        nameToIndex[t.UniqueIdentifier] = index
    end
end

function ashop.GetUnloadedTypes()
    return unloaded_types
end

local uidToID = {}
function ashop.GetObjectTypeIDByUID(uid, noerror)
    local o = ashop.object_types[uidToID[uid]]

    if !noerror then
        assert(o, "This UID have no matching object_type")
    end
    return uidToID[uid], o
end

function ashop.refreshAShopIDTable()
    for k, v in pairs(ashop.object_types or {}) do
        uidToID[v.UniqueIdentifier] = k
    end
end
ashop.refreshAShopIDTable()

function ashop.VerifyInput(v, type, options)
    local isInt = string.find(type, "UInt")

    if options and options.required then
        if (isInt or type == "FLOAT") and (v == "" or !v) then
            return false, ashop.L('Input_MissingValue')
        end

        if type == TYPE_STRING and (v == "" or !v) then
            return false, ashop.L('Input_MissingValue')
        end

        if type == "ITEMID" and (v == "" or !v or !tonumber(v) or !ashop.items[tonumber(v)]) then
            return false, ashop.L('Input_NotExistingItem')
        end

        if type == "SELECT" and v == nil then
            return false, ashop.L('Input_MissingValue')
        end
    end

    if options and options.maxLength and (v and string.len(v) or 0) > options.maxLength then
        return false, ashop.L('TooLongText', options.maxLength)
    end

    if options and options.minLength and (v and string.len(v) or 0) < options.minLength then
        return false, ashop.L('Input_TooShortText', options.minLength)
    end

    if v and isInt then
        local n = tonumber(string.sub(type, 5))
        local limit = 2^n - 1

        if v < 0 then
            return false, ashop.L('Input_MoreThan0')
        end

        if v > limit then
            return false, ashop.L('Input_LessThanX', limit)
        end
    end

    if options and options.maxNumber and options.maxNumber < tonumber(v) then
        return false, ashop.L('Input_LessThanX', options.maxNumber)
    end

    if options and options.minNumber and options.minNumber < tonumber(v) then
        return false, ashop.L('Input_MoreThanX', options.minNumber)
    end

    if type == "ITEMID" and v != "" and (!tonumber(v) or !ashop.items[tonumber(v)]) then
        return false, ashop.L('Input_NotExistingItem')
    end

    if type == "LIST" and istable(v) then
        for i, j in ipairs(v) do
            // Not ipairs, since some values could be nil
            for kIndex, kValue in pairs(j) do
                local err, res = ashop.VerifyInput(kValue,
                    options.listObjects[kIndex][1], options.listObjects[kIndex][4])

                if err == false then
                    return err, res
                end
            end
        end
    end

    return true
end]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/sh_permissions.lua",[=[
function ashop.PermissionCreate(name, minAccess, desc)
    CAMI.RegisterPrivilege({
        Name = name,
        MinAccess = minAccess,
        Description = desc
    })
end]=])
A("addons/gms_ashop/lua/","ashop/code/_kernel/sh_utils.lua",[=[
// Calculate the perfect bits size required
ashop.itemCounter = 0

if ashop.items then
    for k, v in pairs(ashop.items) do
        if k > ashop.itemCounter then
            ashop.itemCounter = k
        end
    end
end

ashop.BitsItem = math.ceil(math.log(ashop.itemCounter, 2))

function ashop.NewItemBitsCounter(n)
    if n > ashop.itemCounter then
        ashop.itemCounter = n
        ashop.BitsItem = math.ceil(math.log(ashop.itemCounter, 2))
    end
end]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/integrations/sh_chcrypto.lua",[=[
hook.Add("InitPostEntity", "AShop_Crypto", function()
    if CH_CryptoCurrencies then
        for index, crypto in ipairs( CH_CryptoCurrencies.Config.Currencies ) do
            ashop.currencies.RegisterCurrency("Crypto - " .. crypto.Name, function(ply, amt)
                CH_CryptoCurrencies.GiveCrypto( ply, crypto.Currency, amt )
            end, function(ply)
                return ply.CH_CryptoCurrencies_Wallet[ index ]
            end, function(amt)
                return string.format( "%f", amt ) .. " ".. crypto.Currency
            end)
        end
    end
end)
]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/integrations/sh_darkrp.lua",[=[
hook.Add("DarkRPFinishedLoading", "AShop_currencies_darkrp", function()
    ashop.currencies.RegisterCurrency("DarkRP", function(ply, amt)
        ply:addMoney(amt)
    end, function(ply)
        return ply:getDarkRPVar("money")
    end, function(amt)
        return DarkRP.formatMoney(amt)
    end)
end)
]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/integrations/sh_flux.lua",[=[
// You won't find this gamemode online, it's my private gm
hook.Add("Flux_LoadedGamemode", "AShop_LoadGMFlux", function()
    ashop.currencies.RegisterCurrency("Flux", function(ply, amt)
        ply:ChangeMoney(amt)
    end, function(ply)
        return ply:GetMoney()
    end, function(amt)
        return Flux:FormatMoney(amt)
    end)
end)]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/integrations/sh_helix.lua",[=[
// I don't know if i'm dumb, but I didn't found any hooks post load
hook.Add("PostGamemodeLoaded", "AShop_GR_Helix", function()
    if ix then
        ashop.currencies.RegisterCurrency("Helix", function(ply, amt)
            local c = ply:GetCharacter()
            c:SetMoney(c:GetMoney() + amt)
        end, function(ply)
            return ply:GetCharacter():GetMoney()
        end, function(amt)
            return ix.currency.Get(amt)
        end)
    end
end)
]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/integrations/sh_nutscript.lua",[=[
hook.Add("PostGamemodeLoaded", "AShop_GR_Nut", function()
    if nut then
        ashop.currencies.RegisterCurrency("Nutscript", function(ply, amt)
            local c = ply:getChar()
            c:SetMoney(c:getMoney() + amt)
        end, function(ply)
            return ply:getChar():getMoney()
        end, function(amt)
            return nut.currency.get(amt)
        end)
    end
end)
]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/currencies/sh_init.lua",[=[
ashop.currencies = ashop.currencies or {
    list = {}
}

function ashop.currencies.RegisterCurrency(name, addMoney, getMoney, format)
    assert(name, "Currency must have a name")
    ashop.currencies.list[name] = {
        addMoney = addMoney,
        getMoney = getMoney,
        format = format
    }
end]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/logs_integration_name/sh_darkrp.lua",[=[
hook.Add("DarkRPFinishedLoading", "AShop_Name_DRP", function()
    hook.Add("onPlayerChangedName", "AShop_Name_DRP", function(ply, oldName, newName)
        ashop.Logs.RefreshName(ply, newName)
    end)

    hook.Remove("DarkRPFinishedLoading", "AShop_Name_DRP")
    hook.Remove("player_changename", "ashop_Name")
end)]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/logs_integration_name/sh_flux.lua",[=[
hook.Add("Flux_LoadedGamemode", "AShop_Name_Flux", function()
    hook.Add("Flux:ChangeName", "AShop_Name_Flux", function(ply, n)
        ashop.Logs.RefreshName(ply, n)
    end)

    hook.Remove("Flux_LoadedGamemode", "AShop_Name_Flux")
    hook.Remove("player_changename", "ashop_Name")
end)]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/logs_integration_name/sh_helix.lua",[=[
hook.Add("PostGamemodeLoaded", "AShop_Name_Helix", function()
    if ix then
        hook.Add("CharacterVarChanged", "AShop_Name_Helix", function(char, key, _, val)
            if ix and key == "Name" then
                ashop.Logs.RefreshName(char:GetPlayer(), val)
            end
        end)

        hook.Remove("PostGamemodeLoaded", "AShop_Name_Helix")
        hook.Remove("player_changename", "ashop_Name")
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/gamemodes/logs_integration_name/sh_nutscript.lua",[=[
hook.Add("PostGamemodeLoaded", "AShop_Name_Nut", function()
    if nut then
        hook.Add("OnCharVarChanged", "AShop_Name_Nut", function(char, key, _, val)
            if nut and key == "Name" then
                ashop.Logs.RefreshName(char:getPlayer(), val)
            end
        end)

        hook.Remove("PostGamemodeLoaded", "AShop_Name_Nut")
        hook.Remove("player_changename", "ashop_Name")
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/giveaway/cl_init.lua",[=[
//if true then return end
local circlePattern = Material('akulla/pattern_circle.png', "noclamp smooth")
local grad = Material('akulla/gradient-d.png')
local function spawnGiveawayPanel(itemName, restrictGroup, winnerPly, playerCountLoop, secExec)
    local pW = ashop.GetSize(12)
    local clrGrad1_0 = ashop.GetColor('Grad2_1')
    local fontSize = ashop.GetFontHeight('ashop_16')
    local clrStateOn = ashop.GetColor('StateOn', 125)
    local p = vgui.Create('EditablePanel')
    local wBarGrad = ashop.GetSize(10)
    p:SetSize(ScrW() * 0.4, ashop.GetSize(64) + fontSize * 2)
    p:SetPos(ScrW() / 2 - p:GetWide() / 2)

    local top = vgui.Create('EditablePanel', p)
    top:SetTall(p:GetTall() - fontSize * 2)
    top:Dock(TOP)

    function top:Paint(w, h)
        surface.SetDrawColor(clrGrad1_0)
        surface.DrawRect(0, 0, w, h)
    end

    function top:PaintOver(w, h)
        surface.SetDrawColor(color_white)
        surface.DrawRect(w/2-2, 0, 4, h)

        surface.SetMaterial(grad)
        surface.SetDrawColor(clrStateOn)
        surface.DrawTexturedRectRotated(w/2-2 - wBarGrad*0.5, h/2, h, wBarGrad, 90 )
        surface.DrawTexturedRectRotated(w/2+2 + wBarGrad*0.5, h/2, h, wBarGrad, 270 )
    end

    local bonusCountLoop = math.ceil(p:GetWide() / top:GetTall()) + 1

    local avatarPanel = vgui.Create('EditablePanel', top)
    avatarPanel:SetSize(top:GetTall() * (playerCountLoop+bonusCountLoop), top:GetTall())

    local bottom = vgui.Create('EditablePanel', p)
    bottom:Dock(FILL)
    bottom:DockPadding(fontSize, fontSize/2, fontSize, fontSize/2)

    function bottom:Paint(w, h)
        local rat = (w + h) / pW
        local bonus = (UnPredictedCurTime()*0.5 % 1)
        draw.RoundedBoxEx(8, 0, 0, w, h, clrGrad1_0, false, false, true, true)

        surface.SetMaterial(circlePattern)
        surface.SetDrawColor(ashop.GetColor('StateOn', 60))
        surface.DrawTexturedRectUV(0, 0, w + h, w + h, -bonus, bonus, rat-bonus, rat+bonus)

        surface.SetDrawColor(ashop.GetColor('StateOn'))
        surface.DrawRect(0, 0, w, 2)
    end

    if restrictGroup then
        local restrictedTo = vgui.Create('DLabel', bottom)
        restrictedTo:Dock(RIGHT)
        restrictedTo:SetFont('ashop_16_600')
        restrictedTo:SetTextColor(color_white)
        restrictedTo:SetText(ashop.L('RestrictedTo', restrictGroup))
        restrictedTo:SetWide(restrictedTo:GetContentSize())
    end

    local iconGift = vgui.Create('DLabel', bottom)
    iconGift:Dock(LEFT)
    iconGift:SetTextColor(color_white)
    iconGift:SetFont('ashop_icon_20')
    iconGift:SetText("3")
    iconGift:SetWide(iconGift:GetContentSize())
    iconGift:DockMargin(0, 0, fontSize, 0)

    local itemNameLabel = vgui.Create('DLabel', bottom)
    itemNameLabel:Dock(LEFT)
    itemNameLabel:SetTextColor(color_white)
    itemNameLabel:SetFont('ashop_16_600')
    itemNameLabel:SetText('"' .. itemName .. '"')
    itemNameLabel:SetWide(itemNameLabel:GetContentSize())

    local plys = {}
    for k, v in ipairs(player.GetHumans()) do
        if restrictGroup and ashop.groupranks[restrictGroup] and !ashop.groupranks[restrictGroup].ranks[v:GetUserGroup()] then continue end

        table.insert(plys, v)
    end

    // SUNSET PERF 22/12/2026 : 100 a 250 avatars crees dans la meme image = gel chez tout le monde. Ceux qu'on voit au depart
    // tout de suite, puis 10 par image ; le reste avant que la bande ne bouge (2 s plus tard).
    local iSuivant, iDernier = 0, playerCountLoop + bonusCountLoop
    local function creerAvatar(i)
        local ply = plys[math.random(#plys)]
        local avatar = vgui.Create('AvatarImage', avatarPanel)
        avatar:Dock(LEFT)

        if playerCountLoop == i then
            if IsValid(winnerPly) then avatar:SetPlayer(winnerPly, 184) end
        elseif IsValid(ply) then
            avatar:SetPlayer(ply, 184)
        end
        avatar:SetWide(top:GetTall())
    end

    local function creerJusqua(iFin)
        iFin = math.min(iFin, iDernier)
        while iSuivant <= iFin do
            creerAvatar(iSuivant)
            iSuivant = iSuivant + 1
        end
    end

    creerJusqua(bonusCountLoop)

    function p:Think()
        if iSuivant <= iDernier then creerJusqua(iSuivant + 9) end
    end

    local goodPos = playerCountLoop * top:GetTall()
    local randOffset = math.Rand(-top:GetTall()*0.45, top:GetTall()*0.45)

    timer.Simple(2, function()
        creerJusqua(iDernier)
        avatarPanel:MoveTo(-goodPos - top:GetTall()/2 + p:GetWide()/2 + randOffset, 0, secExec, 0, 0.5, function()
            p:MoveTo(p:GetX(), -p:GetTall(), 1, 3, 0.5, function()
                p:Remove()
            end)
            if !IsValid(winnerPly) then return end

            local winnerLabel = vgui.Create('DLabel', bottom)
            winnerLabel:SetTextColor(color_white)
            winnerLabel:SetFont('ashop_16_600')
            winnerLabel:SetText(ashop.L('WinnerIs', (IsValid(winnerPly) and winnerPly:Nick() or "Unknown")))
            winnerLabel:SetWide(winnerLabel:GetContentSize())
            winnerLabel:SetPos(-winnerLabel:GetWide()/2 + p:GetWide()/2, fontSize/2)
            winnerLabel:SetTall(fontSize)
            winnerLabel:SetAlpha(0)
            winnerLabel:AlphaTo(255, 0.5)
        end)
    end)

    p:SetY(-p:GetTall())
    p:MoveTo(p:GetX(), 0, 1, 0, 0.5)
end

net.Receive('ashop_giveaway', function()
    local ply = net.ReadEntity()
    local name = net.ReadString()
    local restrictGroup = net.ReadBool() and net.ReadUInt(8) or nil
    local playerCountLoop = net.ReadUInt(9)
    local secExec = net.ReadUInt(6)

    spawnGiveawayPanel(name, restrictGroup, ply, playerCountLoop, secExec)
end)

// spawnGiveawayPanel("The Nicest Accessory !", "Test Rank", LocalPlayer(), 100, 5)]=])
A("addons/gms_ashop/lua/","ashop/code/items/sh_init.lua",[=[
function ashop.GetItemAttribute(plyItem, item, attr)
    if plyItem.metadata and plyItem.metadata[attr] then
        return plyItem.metadata[attr]
    end
    
    if item.metadata and item.metadata[attr] then
        return item.metadata[attr]
    end
end

/*
    if item.sub_types then
        local o = ashop.object_types[item.object_types]

        if o and o.sub_cat[item.sub_types] and o.sub_cat[item.sub_types].metadata then
            
    end
*/
function ashop.GetSubTypeAttributeByRawItem(item, attr)
    return ashop.object_types[item.object_types].sub_cat[item.sub_types].metadata[attr]
end

function ashop.GetSubTypeAttributeByPlayerItem(item, attr)
    return ashop.GetSubTypeAttributeByRawItem(ashop.items[item.item_id], attr)
end

function ashop.FindFirstRarity()
    return next(ashop.rarity)
end]=])
A("addons/gms_ashop/lua/","ashop/code/logs/sh_init.lua",[=[
ashop.Logs = ashop.Logs or {}

ashop.Logs.CountPerPage = 17
ashop.Logs.IDs = {
    BuyItem = 1,
    BuyItemOffline = 2,

    ChangeUserMetadata = 3,
    ChangeMoney = 4,
    ChangeMoney_Offline = 7,

    RankGroupCreateBy = 5,
    RankGroupEditBy = 6,
    RankGroupDelete = 8,

    Rarity_Delete = 9,
    Rarity_Create = 10,

    Item_Delete = 11,
    Item_Update = 12,
    Item_Create = 36,

    ObjectType_Create = 13,
    ObjectType_Update = 14, //
    ObjectType_Delete = 15,

    Render_Edit = 16,
    Render_Create = 17,
    Render_Delete = 18,

    Pac3_Create = 19,
    Pac3_Update = 20,
    Pac3_Delete = 21,

    Currency_Used = 22,
    Currency_New = 23,
    Currency_Update = 24,
    Currency_Delete = 25,

    AdminInventory_Read = 26,
    AdminInventory_EditMoney = 27,
    AdminInventory_EditMoneyPremium = 37,
    AdminInventory_AddItem = 28,
    AdminInventory_RemoveItem = 29,
    AdminInventory_RemoveItemOffline = 38,

    WeaponMaterial_Update = 30,
    WeaponMaterial_Delete = 31,
    WeaponMaterial_Create = 32,

    RankPromotion_Create = 33,
    RankPromotion_Update = 34,
    RankPromotion_Delete = 35,

    CarMaterial_Update = 39,
    CarMaterial_Delete = 40,
    CarMaterial_Create = 41,
}]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/badges/cl_b.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Badges"
OBJECT_TYPE.UniqueIdentifier = "Badges"

function ashop.GetPlayerBadges(ply)
    local t = {}

    assert(IsValid(ply), 'Calling ashop.GetPlayerBadges without valid ply')

    if !ply.ashop_data or !ply.ashop_data.equipped then return t end

    local succ, id, tbl = pcall(ashop.GetObjectTypeIDByUID, "Badges")
    if !succ then return t end
    if !ply.ashop_data or !ply.ashop_data.equipped or !ply.ashop_data.equipped[id] then return t end


    for _, plyItemID in pairs(ply.ashop_data.equipped[id][0]) do
        local plyItem = ply.ashop_data.items[plyItemID]
        assert(plyItem, "Missing plyItem, while being equipped")

        local item = ashop.items[plyItem.item_id]
        local mat

        local ptrTbl = {
            name = item.name,
            desc = item.metadata[2],
            mat = function()
                return mat
            end,
        }

        ashop.ui.setMaterialByLink(item.metadata[1], nil, function(m)
            // Be cool with devs, don't make a painful api, even if this is a bit ugly
            if isfunction(m) then
                ptrTbl.mat = m
            else
                mat = m
            end
        end, 'UnlitGeneric')

        table.insert(t, ptrTbl)
    end

    return t
end

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)

    local c = math.min(math.max(w, h) * 0.6, 64)
    local sub = vgui.Create("EditablePanel", circleParent)
    sub:SetSize(c, c)
    sub:Center()

    local mat
    ashop.ui.setMaterialByLink(item.metadata[1], nil, function(fMat)
        mat = fMat
    end, 'UnlitGeneric')

    local r1
    function sub:Paint(w, h)
        if !r1 then
            r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
        end

        if !mat then return end

        ashop.StartStencil()
            surface.SetDrawColor(1,1,1,1)
            draw.NoTexture()
            surface.DrawPoly(r1)
        ashop.ReplaceStencil(1)
            surface.SetDrawColor(255, 255, 255)
            local m = mat

            if isfunction(mat) then
                m = mat()
            end

            surface.SetMaterial(m)
            surface.DrawTexturedRect(0, 0, w, h)
        ashop.EndStencil()
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/badges/sh_b.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Badges"
OBJECT_TYPE.UniqueIdentifier = "Badges"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('KillCard_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Description'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },
}

OBJECT_TYPE.DefaultRender = "Accessories"
OBJECT_TYPE.SlotDefault = 10

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/bundles/cl_bundles.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('Bundles')
OBJECT_TYPE.UniqueIdentifier = "Bundles"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)
end

OBJECT_TYPE.ExtraMenuOptions = {
    ['See package'] = function(plyItemTable, item)
        local marginVertical = ashop.GetSize(16)
        local case = vgui.Create('EditablePanel', ashop.menu)
        case:SetSize(ashop.menu:GetWide()/2, ashop.menu:GetTall()/2)
        case:Center()
        case:DockPadding(marginVertical, marginVertical, marginVertical, marginVertical)

        local header = vgui.Create('EditablePanel', case)
        header:Dock(TOP)
        header:SetTall(ashop.GetFontHeight('ashop_16') * 1.5)
        header:DockMargin(0, 0, 0, marginVertical)
        
        local title = vgui.Create('DLabel', header)
        title:Dock(LEFT)
        title:SetText('Items of the bundle')
        title:SetTextColor(color_white)
        title:SetFont("ashop_16")
        title:SetWide(title:GetContentSize())

        local close = vgui.Create('DButton', header)
        close:Dock(RIGHT)
        close:SetFont('ashop_16_600')
        close:SetText('x')
        close:SetPaintBackground(false)
        close:SetTextColor(color_white)
        close:SetWide(header:GetTall())

        function close:DoClick()
            case:Remove()
        end

        ashop.menu:PushFocus(case)

        function case:OnRemove()
            ashop.menu:PopFocus(self)
        end

        function case:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, ashop.GetColor('Grad2_0'))
        end

        local items = vgui.Create('DScrollPanel', case)
        items:Dock(FILL)
        ashop.ui.SkinScrollPanel(items)

        local itemList = vgui.Create('DIconLayout', items)
        itemList:Dock(FILL)
        itemList:SetSpaceX(5)
        itemList:SetSpaceY(5)

        local boxSize = (case:GetWide() - marginVertical*2 - 5 * 5 - 8) / 6

        for k, v in pairs(item.metadata[1]) do
            local p = vgui.Create("AShop_ShopItem", itemList)
            p:SetSize(boxSize, ashop.GetSize(189))
            
            function p:Paint()
                p:SetItem(nil, v[1], true)
            end
        end
    end,
}

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/bundles/sh_bundles.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('Bundles')
OBJECT_TYPE.DefaultRender = "Consumables"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('ListOfObjects'),
        type = 'LIST',
        options = {
            listObjects = {
                {"ITEMID", 'Item'},
                {"UInt8", 'Amount'},
            },
            required = true
        },
    },
}

OBJECT_TYPE.UniqueIdentifier = "Bundles"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/car_dealer/cl_cd.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Cars"
OBJECT_TYPE.UniqueIdentifier = "Cars"

// It was... special to read in the simfphys code
local function createWheel(index, attachmentpos, height, swap_y, entList, ent, locaLAngForward, LocalAngRight)
    local mdl

    if entList.CustomWheelModel_R and (index > 2) then
        mdl = entList.CustomWheelModel_R
    elseif entList.CustomWheelModel then
        mdl = entList.CustomWheelModel
    else
        mdl = "models/props_vehicles/tire001c_car.mdl"
    end

    local fAng = ent:LocalToWorldAngles( locaLAngForward )
	local rAng = ent:LocalToWorldAngles( LocalAngRight )
	local Forward = fAng:Forward() 
	local Right = swap_y and -rAng:Forward() or rAng:Forward()
	local Up = ent:GetUp()

    if entList.CustomWheelModel then
        local ghostAng = Right:Angle()
        local mirAng = swap_y and 1 or -1
		ghostAng:RotateAroundAxis(Forward, entList.CustomWheelAngleOffset.p * mirAng)
		ghostAng:RotateAroundAxis(Right, entList.CustomWheelAngleOffset.r * mirAng)
		ghostAng:RotateAroundAxis(Up, -entList.CustomWheelAngleOffset.y)

        local Camber = entList.CustomWheelCamber or 0
		ghostAng:RotateAroundAxis(Forward, Camber * mirAng)
        fAng = ghostAng
    end

    local cm = ClientsideModel(mdl)
    cm:SetPos(attachmentpos - Up * height)
    cm:SetAngles(fAng)
    cm:Spawn()
    cm:SetParent(ent)
    cm:SetNoDraw(true)
    return cm
end

local ang0900 = Angle(0,90,0)
local function createWheels(entList, ent)
    local t = {}
    for k, v in ipairs({"FL", "FR", "RL", "RR"}) do
        local completeName = "CustomWheelPos" .. v

        if entList[completeName] then
            t[v] = ent:LocalToWorld( entList[completeName] )
        else
            t[v] = ent:GetAttachment( ent:LookupAttachment( "wheel_" .. string.lower(v) ) ).Pos
        end
    end

    local pAngL = ent:WorldToLocalAngles( ((t['FL'] + t['FR']) / 2 - (t['RL'] + t['RR']) / 2):Angle() )
    pAngL.r = 0
    pAngL.p = 0

    local yAngL = pAngL - ang0900
    yAngL:Normalize()

    local wheels = {}

    for k, v in ipairs({"FL", "FR", "RL", "RR", "ML", "MR"}) do
        local completeName = "CustomWheelPos" .. v

        if entList[completeName] or (v != "ML" and v != "MR") then
            table.insert(wheels, createWheel(k,
                entList[completeName] and ent:LocalToWorld( entList[completeName] ) or ent:GetAttachment( ent:LookupAttachment( "wheel_" .. string.lower(v) ) ).Pos, 
                k <= 2 and entList.FrontHeight or entList.RearHeight,
                v[2] == "R",
                entList,
                ent,
                pAngL, yAngL))
        end
    end

    return wheels
end

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local id = item.metadata[2] or item.metadata[1]
    local isSimfphys = string.find(id, "sim_fphys")
    local car

    if isSimfphys then
        car = list.Get("simfphys_vehicles")[id]
    else
        car = list.Get("Vehicles")[id]
    end

    if !car then return end

    local m = vgui.Create( "DModelPanel" , pnl ) -- SpawnIcon
    m:Dock(FILL)
    m:SetModel( car.Model ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    m.FarZ = 4096*10

    local wheels

    if isSimfphys then
        wheels = createWheels(car.Members, m.Entity)
    end

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    m:SetFOV( 45 )
    m:SetLookAt( (mn + mx) * 0.5 )
    m:SetCamPos( Vector(size, size, size))

    function m:LayoutEntity() end

    function m:PreDrawModel(ent)
        render.SetLightingMode(1)
    end

    function m:PostDrawModel(ent)
        render.SetLightingMode(0)

        if !wheels then return end
        for k, v in ipairs(wheels) do
            v:DrawModel()
        end
    end

    function m:OnRemove()
        if !wheels then return end
        for k, v in ipairs(wheels) do
            v:Remove()
        end
    end

    if item.metadata[4] then
        m:SetCamPos(item.metadata[4])
    end

    return true, {m}
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/car_dealer/sh_cd.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Cars"
OBJECT_TYPE.UniqueIdentifier = "Cars"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('CarDealer_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('CarDealer_2'),
        type = TYPE_STRING
    }
}

OBJECT_TYPE.DefaultRender = "Consumables"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/car_skins/cl_carskin.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('CarSkins')
OBJECT_TYPE.UniqueIdentifier = "CarSkin"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.4

    // What an hack...
    local SpawnI = vgui.Create( "DPanel" , circleParent ) -- SpawnIcon
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    
    local r1
    function SpawnI:Paint(w, h)
        if !r1 then
            r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
        end

        ashop.StartStencil()
            surface.SetDrawColor(1,1,1,1)
            draw.NoTexture()
            surface.DrawPoly(r1)
        ashop.ReplaceStencil(1)
            surface.SetDrawColor(255, 255, 255)
            surface.SetTexture(surface.GetTextureID(item.metadata[1]))
            surface.DrawTexturedRect(0, 0, w, h)
        ashop.EndStencil()
    end
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if !item.metadata[1] then return end
    ply.ashop_carskin = item.metadata[1]
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    ply.ashop_carskin = nil
end


ashop.vehiclesSkinTrack = ashop.vehiclesSkinTrack or {}
hook.Add("PostRender", "ashop_setVehicleSkin", function()
    if table.IsEmpty(ashop.vehiclesSkinTrack) then return end

    for k, v in pairs(ashop.vehiclesSkinTrack) do
        v()
    end
end)

hook.Add('EntityRemoved', 'ashop_clearVehicleSkin', function(ent)
    ashop.vehiclesSkinTrack[ent] = nil
end)

net.Receive('ashop_CarMaterial_Ping', function()
    local ply = net.ReadEntity()
    local vehIndex = net.ReadUInt(13)
    local vehClass = net.ReadString()
    local n = 'ashop_waitveh_' .. ply:EntIndex()

    timer.Create(n, 0.25, 20, function()
        if !IsValid(ply) then
            timer.Remove(n)
            return
        end

        local veh = Entity(vehIndex)
        if IsValid(veh) and ashop.carmaterials then
            local vehSkinTable = ashop.carmaterials[vehClass]
            if !vehSkinTable then return end

            local b = ashop.GetObjectTypeIDByUID('CarSkin')
            local equipped = ply:AShop_SlotStateGet(b)
            local plyitemID = -1

            for k, v in pairs(equipped or {}) do
                local plyItem = ply.ashop_data.items[v]
                local item = ashop.items[plyItem.item_id]
    
                if !item.metadata[2] or table.IsEmpty(item.metadata[2]) then
                    plyitemID = v
                    break
                else
                    for _, d in ipairs(item.metadata[2]) do
                        if d[1] != vehClass then continue end
                        plyitemID = v
                        break
                    end
                end
            end

            // 76561197987428944
            local matToSet = plyitemID != -1 and ashop.items[ply.ashop_data.items[plyitemID].item_id].metadata[1] or ""

            // SUNSET 22/12/2026 : sinon le skin anime du conducteur d'avant se remettait par-dessus celui-ci
            ashop.vehiclesSkinTrack[veh] = nil

            if string.StartWith(matToSet, "ht") then
                ashop.ui.setMaterialByLink(matToSet, nil, function(m)
                    // SUNSET 22/12/2026 : vehicule retire pendant le telechargement de l'image
                    if !IsValid(veh) then return end

                    if isfunction(m) then
                        local oldMat

                        ashop.vehiclesSkinTrack[veh] = function()
                            local newMat = m()

                            if oldMat == newMat then return end

                            oldMat = newMat
                            local n = newMat:GetName()

                            for k, v in pairs(vehSkinTable) do
                                veh:SetSubMaterial(k, "!" .. n)
                            end
                        end
                    else
                        for i = 1, #veh:GetMaterials() do
                            veh:SetSubMaterial(i-1, vehSkinTable[i-1] and "!" .. m:GetName() or "")
                        end
                    end
                end, 'VertexLitGeneric')
            else
                for i = 1, #veh:GetMaterials() do
                    veh:SetSubMaterial(i-1, vehSkinTable[i-1] and matToSet or "")
                end
            end

            timer.Remove(n)
            return
        end
    end)
end)

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/car_skins/sh_carskin.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('CarSkins')
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('CarSkin_1'),
        type = TYPE_STRING,
    },

    [2] = {
        name = ashop.L('CarSkin_2'),
        type = 'LIST',
        options = {
            listObjects = {
                {TYPE_STRING, "List of vehicle that can use this skin"},
            },
            required = true
        },
    }
}

OBJECT_TYPE.SlotDefault = 5
OBJECT_TYPE.UniqueIdentifier = "CarSkin"
OBJECT_TYPE.NoChild = true

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/case_opening/cl_caseopening.lua",[=[
local OBJECT_TYPE = {}
local methods = include('sh_hiddenmethods.lua')

OBJECT_TYPE.Name = "Case Opening"
OBJECT_TYPE.UniqueIdentifier = "CaseOpening"
OBJECT_TYPE.HideOnUse = true

local bg -- SUNSET PERF 17/12/2026 : chargee a la premiere ouverture (image de 5,5 Mo), plus a la connexion

local function findMat(mdl, name)
    for k, v in ipairs(mdl:GetMaterials()) do
        if string.find(v, name) then
            return k
        end
    end
end

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.6

    local SpawnI = vgui.Create( "DModelPanel" , circleParent ) -- SpawnIcon
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    SpawnI:SetModel( item.metadata[1] ) -- Model we want for this spawn icon
    SpawnI:SetMouseInputEnabled(false)
    SpawnI:SetPaintedManually(true)

    local mn, mx = SpawnI.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    SpawnI:SetFOV( 45 )
    SpawnI:SetCamPos( Vector( -size, size, size ) )
    SpawnI:SetLookAt( (mn + mx) * 0.5 )

    if item.metadata[5] then
        SpawnI.Entity.AShopCase = item.metadata[5]
    end

    if item.metadata[6] then
        SpawnI.Entity.AShopCase2 = item.metadata[5]
    end

    function SpawnI:LayoutEntity(ent)
        return 
    end

    for k, v in pairs({
        [4] = {findMat(SpawnI:GetEntity(), "sticker")},
        [7] = {findMat(SpawnI:GetEntity(), "body")},
        [8] = {findMat(SpawnI:GetEntity(), "colorized")}
    }) do
        if item.metadata[k] and IsValid(SpawnI) then
            local removeFunc = ashop.ui.setMaterialByLink(item.metadata[k], {
                ["$translucent"] = 1,
                ["$vertexalpha"] = 1,
                ["$vertexcolor"] = 1
            }, function(mat)
                mat = mat

                if isfunction(mat) then
                    local thinkFunc = SpawnI.LayoutEntity

                    function SpawnI:LayoutEntity(ent)
                        local mat = mat()

                        for i, j in ipairs(v) do
                            ent:SetSubMaterial(j-1, "!" .. mat:GetName())
                        end

                        if thinkFunc then
                            return thinkFunc(self, ent)
                        end
                    end
                else
                    if !IsValid(SpawnI.Entity) then return end

                    for i, j in ipairs(v) do
                        SpawnI.Entity:SetSubMaterial(j-1, "!" .. mat:GetName())
                    end
                end
            end)

            if removeFunc then
                local f = SpawnI.OnRemove
                function SpawnI:OnRemove()
                    removeFunc()

                    if f then f(self) end
                end
            end
        end
    end

    SpawnI.Entity.AShopCase = item.metadata[5]
    SpawnI.Entity.AShopCase2 = item.metadata[6]

    return true, {SpawnI}, circleParent
end

local grad = Material('akulla/gradient-d25.png')
local eyePos = Vector()
local ang = Angle(0, 0, 0)
local matCircle = Material('akulla/circle.png')

local caseStartPos = Vector(150, 100, -10)
local caseStartAng = Angle(15, 245, 15)
caseStartAng:RotateAroundAxis(caseStartAng:Up(), -90)

local caseEndPos = Vector(100, 0, -60)
local caseEndAng = Angle(0, 180, 0)
caseEndAng:RotateAroundAxis(caseEndAng:Up(), -90)

local function createPnl(item, plyItem)
    local marginVertical = ashop.GetSize(16)
    local rarity = ashop.rarity[item.rarity]
    local caseClr = item.metadata[5] or rarity.clr

    // We want to make it not completely bright
    local h, s, v = ColorToHSV(caseClr)

    s = math.min(1, s)
    v = math.min(0.5, v)
    caseClr = HSVToColor(h, s, v)
    local caseClr25 = ColorAlpha(caseClr, 255*0.25)

    local case = vgui.Create('EditablePanel', ashop.menu)
    case:SetSize(ashop.menu:GetSize())
    case:DockPadding(ashop.menu:GetWide()*0.1, ashop.menu:GetTall()*0.25, ashop.menu:GetWide()*0.1, ashop.menu:GetTall()*0.25)

    ashop.menu:PushFocus(case)

    local mdl = ClientsideModel(item.metadata[1], RENDERGROUP_OTHER)
    mdl:SetNoDraw( true )
    mdl:SetPos(caseStartPos)
    mdl:SetAngles(caseStartAng)
    mdl:ResetSequence('open')

    if item.metadata[5] then
        mdl.AShopCase = item.metadata[5]
    else
        mdl.AShopCase = rarity.clr
    end

    if item.metadata[6] then
        mdl.AShopCase2 = item.metadata[6]
    end

    mdl:SetRenderMode(RENDERMODE_TRANSCOLOR)
    mdl:Spawn()
    //mdl:Spawn()

    local particleEmitter, particleEmitterItem

    function case:OnRemove()
        // SUNSET PERF 22/12/2026 : les deux emetteurs de particules restaient en memoire apres chaque caisse
        if IsValid(particleEmitter) then particleEmitter:Finish() end
        if IsValid(particleEmitterItem) then particleEmitterItem:Finish() end

        ashop.menu:PopFocus(self)

        if IsValid(mdl) then
            mdl:Remove()
        end
    end

    local p = eyePos + ang:Forward()*70 + ang:Up()*15
    particleEmitter = ParticleEmitter(p)
    particleEmitter:SetNoDraw(true)

    particleEmitterItem = ParticleEmitter(caseEndPos)
    particleEmitterItem:SetNoDraw(true)

    local hue, sat, val = ColorToHSV(caseClr)
    sat = math.max(sat/2, 0)
    val = 1

    local clrEffect = HSVToColor(hue, sat, val)
    local itemEntity

    local display = vgui.Create('EditablePanel', case)
    display:Dock(LEFT)
    display:SetWide(case:GetTall()*0.5)

    local container = vgui.Create('EditablePanel', case)
    container:Dock(RIGHT)
    container:SetWide(case:GetWide() - case:GetWide()*0.3 - case:GetTall()*0.5)

    local title = vgui.Create('DLabel', container)
    title:Dock(TOP)
    title:SetText(item.name)
    title:SetFont('ashop_60_600')
    title:SetTall(select(2, title:GetContentSize()))
    title:SetTextColor(ashop.GetColor('White'))

    local desc = vgui.Create('DLabel', container)
    desc:Dock(TOP)
    desc:SetText((item.metadata[3] or ""))
    desc:SetFont('ashop_30_600')
    desc:SetTall(select(2, title:GetContentSize()))
    desc:SetTextColor(ashop.GetColor('White'))

    local itemPerRow = 4
    local itemWidth = math.floor((container:GetWide() - math.ceil(marginVertical * (itemPerRow-1)))/itemPerRow) - 3

    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(TOP)
    scroll:SetTall(ashop.GetSize(189))
    scroll:DockMargin(0, marginVertical, 0, marginVertical)
    ashop.ui.SkinScrollPanel(scroll)

    local vbar = scroll:GetVBar()
    local clrw = ColorAlpha(color_white, 40)
    function vbar:Paint(w, h)
        draw.RoundedBox(2, w - 2, 8, 2, h-16, clrw)
    end

    local itemList = vgui.Create("DIconLayout", scroll)
    itemList:Dock(TOP)
    itemList:SetSpaceY(marginVertical)
    itemList:SetSpaceX(marginVertical)

    for k, v in SortedPairsByMemberValue(item.metadata[2], 2, false) do
        local p = vgui.Create("AShop_ShopItem", itemList)
        p:SetSize(itemWidth, ashop.GetSize(189))

        function p:Paint()
            if v[1] and not ashop.items[v[1]] then p:Remove() return end
            p:SetItem(nil, v[1], true)
        end
    end

    local buttons = vgui.Create('EditablePanel', container)
    buttons:Dock(TOP)
    buttons:SetTall(ashop.GetFontHeight('ashop_16') * 1.5)

    local close = vgui.Create('DButton', buttons)
    close:SetWide(itemWidth)
    close:Dock(LEFT)
    close:SetFont('ashop_16')
    close:SetText(ashop.L('Close'))

    function close:OnCursorEntered()
        self.clr = ashop.GetColor('White')
        self:SetTextColor(caseClr)
    end

    function close:OnCursorExited()
        self.clr = nil
        self:SetTextColor(ashop.GetColor('White'))
    end

    function close:DoClick()
        case:Remove()
    end

    local h,s,v = ColorToHSV(caseClr)
    s = 0.8
    v = 0.2
    local blackClr = HSVToColor(h,s,v)
    function close:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, self.clr or blackClr or ashop.GetColor('Grad1_0'))
    end

    if plyItem then
        local open = vgui.Create('DButton', buttons)
        open:SetWide(itemWidth)
        open:Dock(LEFT)
        open:DockMargin(marginVertical, 0, 0, 0)
        open:SetText(ashop.L('Open'))
        open:SetFont('ashop_16_600')
        open:SetTextColor(ashop.GetColor('White'))

        function open:OnCursorEntered()
            self.clr = ashop.GetColor('White')
            self:SetTextColor(caseClr)
        end

        function open:OnCursorExited()
            self.clr = nil
            self:SetTextColor(ashop.GetColor('White'))
        end

        function open:DoClick()
            net.Start('ashop_PlayerEquippedItem')
                net.WriteUInt(plyItem.id, ashop.Config.BitsPlyItemID)
                net.WriteBool(false)
            net.SendToServer()

            net.Receive('AShop_CaseOpening', function()
                local id = net.ReadUInt(ashop.Config.BitsItemID)
                local timerFloat = net.ReadFloat()

                if IsValid(case) then
                    case:StartCaseTransition(id, timerFloat)
                end
            end)
        end
        
        function open:Paint(w, h)
            draw.RoundedBox(ashop.Config.round, 0, 0, w, h, self.clr or caseClr)
        end

        case.OpenButton = open -- utilisé par ashop.OpenCaseNow (ouverture directe)
    end
    case.InfoContainer = container

    // Put these functions at the end
    function case:StartCaseTransition(itemID, timerFloat)
        local itemTable = ashop.items[itemID]
        local rarity = ashop.rarity[itemTable.rarity]
        local rarityItemClr = rarity.clr

        local hue, sat, val = ColorToHSV(rarityItemClr)
        sat = math.max(sat/2, 0)
        val = 0.5

        local rarityItemClrHSV = HSVToColor(hue, sat, val)

        local pX, pY = container:LocalToScreen(0, 0)
        container:SetParent(case)

        local cursorX, cursorY = case:ScreenToLocal(pX, pY)
        container:SetPos(cursorX, cursorY)

        container:MoveTo(case:GetWide(), cursorY, 1, 0, 0.5)
        container:AlphaTo(0, 0.5, 0)

        local c = CurTime()

        local oldSelf = self.Think
        function self:Think()
            self.LastPaint = RealTime()
            local Cur = CurTime()
            local ratio = Cur - c

            if ratio < 1 then
                local r = math.ease.InOutSine(math.min(Cur - c, 1))
                mdl:SetPos(LerpVector(r, caseStartPos, caseEndPos))
                mdl:SetAngles(LerpAngle(r, caseStartAng, caseEndAng))
            else
                mdl:SetAngles(caseEndAng)
            end

            mdl:FrameAdvance( ( RealTime() - self.LastPaint )  )

            if oldSelf then oldSelf() end
        end

        timer.Simple(1, function()
            if !IsValid(case) or !IsValid(mdl) then return end
            mdl:ResetSequence(2)
        end)

        timer.Simple(2, function()
            if !IsValid(case) then return end

            local wBarGrad = ashop.GetSize(10)
            local itemWidth = ashop.GetSize(150)
            local gradWidth = ashop.GetSize(40)
            case:Clear()
            local holder = vgui.Create('EditablePanel', case)
            holder:Dock(TOP)
            holder:SetTall(ashop.GetSize(189))

            function holder:PaintOver(w, h)
                //ashop.EndStencil()

                DisableClipping(true)
                    surface.SetDrawColor(caseClr)
                    surface.DrawLine(-1, -1, -1, h+2)

                    surface.SetDrawColor(caseClr)
                    surface.DrawLine(w+1, -1, w+1, h+2)

                    surface.SetMaterial(grad)
                    surface.SetDrawColor(caseClr)
                    surface.DrawTexturedRectRotated(-gradWidth/2, h/2, h, gradWidth, 90 )

                    surface.SetMaterial(grad)
                    surface.SetDrawColor(caseClr)
                    surface.DrawTexturedRectRotated(w+gradWidth/2, h/2, h, gradWidth, 270 )
                DisableClipping(false)

                surface.SetDrawColor(color_white)
                surface.DrawRect(w/2 - 2, 0, 4, h)

                surface.SetDrawColor(caseClr)
                surface.DrawTexturedRectRotated(w/2-2 - wBarGrad*0.5, h/2, h, wBarGrad, 90 )
                surface.DrawTexturedRectRotated(w/2+2 + wBarGrad*0.5, h/2, h, wBarGrad, 270 )
            end

            local itemScroller = vgui.Create('EditablePanel', holder)
            itemScroller:SetPos(self:GetWide(), 0)

            local itemNum = math.random(30, 60)
            itemScroller:SetSize(itemWidth * (itemNum + 10), holder:GetTall())

            local generatedItems = methods.GetCaseLuck(item.metadata[2], itemNum + 10)
            generatedItems[itemNum] = itemID

            local pnls = {}

            // We want to put the cursor at the center.
            local itemX = itemNum * itemWidth - case:GetWide()/2 + math.random(itemWidth * 0.25, itemWidth * 0.75)
            // math.random(6, 12)
            itemScroller:MoveTo(-itemX, 0, timerFloat, 0, 0.23, function()
                local white50 = ashop.GetColor('White50', 255*0.5)

                local winPnl = pnls[itemNum]
                local pX, pY = winPnl:LocalToScreen(0, 0)
                //winPnl:Dock(NODOCK)
                //winPnl:SetParent(case)

                local cursorX, cursorY = case:ScreenToLocal(pX, pY)
                winPnl:SetPos(cursorX, cursorY)

                // I need to create a new panel, since removing it from the ItemScroller would shift others panels
                local p = vgui.Create("AShop_ShopItem", case)
                p:SetSize(itemWidth, ashop.GetSize(189))
                p:SetPos(cursorX, cursorY)

                function p:Paint()
                    p:SetItem(nil, itemID, true)
                end

                if rarity.notif_unboxsound then
                    if string.StartsWith(rarity.notif_unboxsound, "http") then
                        sound.PlayURL(rarity.notif_unboxsound, "", function(station, errorID, errorName)
                            if IsValid(station) then
                                station:Play()
                            else
                                print("[AShop] Invalid case opening URL: ", errorID, errorName)
                            end
                        end)
                    else
                        surface.PlaySound(rarity.notif_unboxsound)
                    end
                end

                holder:MoveTo(case:GetWide()/2, holder:GetY(), 0.75)
                itemScroller:MoveTo(itemScroller:GetX() - case:GetWide()/2 + itemWidth, 0, 0.75)
                holder:SizeTo(0, -1, 0.75, 0, nil, function()
                    itemScroller:Remove()
                    holder:Remove()

                    p:MoveTo(case:GetWide()/2 - itemWidth/2, p:GetY(), 0.4, 0, 0.5)
                    local c = CurTime()

                    local quitButton = vgui.Create('DButton', case)
                    quitButton:SetPos(case:GetWide()/2 - itemWidth/2, p:GetY() + p:GetTall() + case:GetTall() * 0.02)
                    quitButton:SetFont('ashop_16')
                    quitButton:SetText(ashop.L('Close'))
                    quitButton:SetTextColor(ashop.GetColor('White'))
                    quitButton:SetSize(itemWidth, select(2, quitButton:GetContentSize()) * 1.5)

                    local h,s,v = ColorToHSV(caseClr)
                    s = 0.8
                    v = 0.2
                    local blackClr = HSVToColor(h,s,v)
                    function quitButton:Paint(w, h)
                        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, blackClr or ashop.GetColor('Grad1_0'))
                    end
                    
                    function quitButton:DoClick()
                        case:Remove()
                    end

                    function quitButton:OnCursorEntered()
                        self.clr = ashop.GetColor('White')
                        self:SetTextColor(caseClr)
                    end
            
                    function quitButton:OnCursorExited()
                        self.clr = nil
                        self:SetTextColor(ashop.GetColor('White'))
                    end

                    function quitButton:Paint(w, h)
                        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, self.clr or caseClr)
                    end

                    function case:PaintOver(w, h)
                        local r = math.min(1, (CurTime() - c)*4)
                        // Detach our item panel
                        white50.a = math.ease.InOutQuad(r) * 200 + 55
                        draw.SimpleText(ashop.L('Obtained'), 'ashop_60_600', w/2, p:GetY() - h*0.02, white50, 1, 4)

                        local part = particleEmitterItem:Add( matCircle, caseEndPos + Vector(0, 0, 80) ) -- Create a new particle at pos
                        if ( part ) then
                            part:SetDieTime( 3 ) -- How long the particle should "live"
                        
                            part:SetStartAlpha( math.Rand(20, 150) ) -- Starting alpha of the particle
                            part:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime
                        
                            part:SetStartSize( math.Rand(0.3, 0.4) ) -- Starting size
                            part:SetEndSize( 0 ) -- Size when removed

                            local clr = (Color(rarityItemClrHSV.r, rarityItemClrHSV.g, rarityItemClrHSV.b):ToVector():GetNormalized() * math.random(-15, 15)):ToColor()
                            part:SetColor(clr.r + rarityItemClrHSV.r, clr.g + rarityItemClrHSV.g, clr.b + rarityItemClrHSV.b)
                        
                            part:SetGravity( Vector( 0, 0, 0 ) ) -- Gravity of the particle
                
                            local vec = VectorRand(-15, 15)
                            //vec.y = -5
                            part:SetVelocity( vec ) -- Initial velocity of the particle
                        end
                    end
                end)
            end)

            for i=0, itemNum + 9 do
                local p = vgui.Create("AShop_ShopItem", itemScroller)
                p:Dock(LEFT)
                p.OutlineOverride = 0
                p:SetSize(itemWidth, ashop.GetSize(189))
                
                function p:Paint()
                    p:SetItem(nil, generatedItems[i+1], true)
                end

                pnls[i+1] = p
            end
        end)
    end

    local findStickersMat = "models/akulla/case/shared/sticker"
    for k, v in ipairs(mdl:GetMaterials()) do
        if v == findStickersMat then
            findStickersMat = v
            break
        end
    end

    for k, v in pairs({
        [4] = {findMat(mdl, "sticker")},
        [7] = {findMat(mdl, "body")},
        [8] = {findMat(mdl, "colorized")}
    }) do
        if item.metadata[k] then
            local removeFunc = ashop.ui.setMaterialByLink(item.metadata[k], {
                ["$translucent"] = 1,
                ["$vertexalpha"] = 1,
                ["$vertexcolor"] = 1
            }, function(mat)
                mat = mat

                if isfunction(mat) then
                    local thinkFunc = case.Think
                    function case:Think()
                        local mat = mat()

                        for i, j in ipairs(v) do
                            mdl:SetSubMaterial(j-1, "!" .. mat:GetName())
                        end

                        if thinkFunc then
                            thinkFunc(self)
                        end
                    end
                else
                    for i, j in ipairs(v) do
                        mdl:SetSubMaterial(j-1, "!" .. mat:GetName())
                    end
                end
            end, 'UnlitGeneric')

            if removeFunc then
                local f = case.OnRemove
                function case:OnRemove()
                    removeFunc()

                    if f then f(self) end
                end
            end
        end
    end

    function case:Paint(w, h)
        // Get Imgur link
        bg = bg or Material('akulla/case_texture.jpg')
        surface.SetMaterial(bg)
        surface.SetDrawColor(255, 255, 255, 255*0.1*ashop.menu.formAlpha)
        surface.DrawTexturedRect(0, 0, w, h)

        surface.SetMaterial(grad)
        surface.SetDrawColor(caseClr)
        surface.DrawTexturedRect(0, h*0.7, w, h*0.3 )

        //local c = mdl:GetColor()
        //render.SetColorModulation( c.r/255, c.g/255, c.b/255 )
        render.SuppressEngineLighting( true )

        local xS, yS = self:LocalToScreen(0, 0)
        cam.Start3D(eyePos, ang, 110, xS, yS, w, h)
            local part = particleEmitter:Add( matCircle, p + Vector(0, math.random(-100, 105), -70) ) -- Create a new particle at pos
            if ( part ) then
                part:SetDieTime( 3 ) -- How long the particle should "live"
            
                part:SetStartAlpha( math.Rand(20, 170) ) -- Starting alpha of the particle
                part:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime
            
                part:SetStartSize( math.Rand(0.2, 0.6) ) -- Starting size
                part:SetEndSize( 0 ) -- Size when removed
                part:SetColor(clrEffect.r, clrEffect.g, clrEffect.b)
            
                part:SetGravity( Vector( 0, 0, 0.5 ) ) -- Gravity of the particle
    
                local vec = VectorRand(-5, 5)
                vec.z = math.Rand(2, 10)
                //vec.y = -5
                part:SetVelocity( vec ) -- Initial velocity of the particle
            end
    
            particleEmitter:Draw()
            particleEmitterItem:Draw()

            render.SuppressEngineLighting( false )
            cam.IgnoreZ(true)

            render.SuppressEngineLighting( true )

            render.SetLightingOrigin( eyePos )
            render.ResetModelLighting( 0.01, 0.01, 0.01 )
            render.SetColorModulation( 1, 1, 1 )
            render.SetBlend(1)

            render.SetModelLighting( BOX_TOP, 1, 1, 1 )
            render.SetModelLighting( BOX_BACK, 0.3, 0.3, 0.3 )
            render.SetModelLighting( BOX_LEFT, 1, 1, 1 )

            mdl:DrawModel()

            cam.IgnoreZ(false)
            render.SuppressEngineLighting( false )
        cam.End3D()

        //render.SetColorModulation( 1, 1, 1 )

    end

    return case
end

-- Ouverture DIRECTE d'une caisse possédée (boutique Sunset : bouton « Ouvrir »
-- et ouverture automatique juste après l'achat) : même écran que « Inspecter »,
-- mais les infos sont masquées et l'ouverture part tout de suite.
function ashop.OpenCaseNow(plyItem)
    local item = istable(plyItem) and ashop.items[plyItem.item_id]
    if not item or not IsValid(ashop.menu) then return false end

    local case = createPnl(item, plyItem)
    if not IsValid(case) or not IsValid(case.OpenButton) then return false end

    if IsValid(case.InfoContainer) then case.InfoContainer:SetAlpha(0) end
    case.OpenButton:DoClick()
    return true
end

-- Contenu d'une caisse, achetée ou non (boutique Sunset : bouton « Contenu »).
-- Sans plyItem, l'écran n'a pas de bouton Ouvrir : juste les lots et Fermer.
function ashop.InspectCaseNow(itemID, plyItem)
    local item = ashop.items[itemID]
    if not item or not IsValid(ashop.menu) then return false end

    return IsValid(createPnl(item, plyItem))
end

OBJECT_TYPE.ExtraMenuOptions = {
    [ashop.L('Inspect')] = function(plyItemTable, item, displayer, p)
        createPnl(item, plyItemTable)
    end,
}

matproxy.Add({
    name = "AShopCase", 
    init = function( self, mat, values )
        -- Store the name of the variable we want to set
        self.ResultTo = values.resultvar
    end,
    bind = function( self, mat, ent )
        if ( ent.AShopCase ) then
            mat:SetVector( self.ResultTo, ent.AShopCase:ToVector() )
        end
    end 
})

matproxy.Add({
    name = "AShopCase2", 
    init = function( self, mat, values )
        -- Store the name of the variable we want to set
        self.ResultTo = values.resultvar
    end,
    bind = function( self, mat, ent )
        if ( ent.AShopCase2 ) then
            mat:SetVector( self.ResultTo, ent.AShopCase2:ToVector() )
        end
    end 
})

//
local itemBgClr = ashop.GetColor('ItemBg')
local itemBgClrR, itemBgClrG, itemBgClrB = ashop.GetColor('ItemBg'):Unpack()
local white = ashop.GetColor('White')

local grad = Material('akulla/gradient-d')
local circle = Material('akulla/circle.png', 'smooth')

net.Receive("AShop_CaseOpeningAlert", function()
    local ply = net.ReadPlayer()

    if !IsValid(ply) then return end

    local itemID = net.ReadUInt(ashop.Config.BitsItemID)
    local obtainedItem = ashop.items[itemID]
    local rarity = ashop.rarity[obtainedItem.rarity]
    local rarityStyle = ashop.itemShopEffects[rarity.style]
    local cR = ashop.rarity[obtainedItem.rarity]
    local objectType = ashop.object_types[obtainedItem.object_types]

    if ashop.Config.UnboxChatPrint then
        chat.AddText(ashop.L("Unbox", ply:Nick()), ":", Color(rarity.r, rarity.g, rarity.b), obtainedItem.name)
        return
    end

    local textSizeMain = draw.GetFontHeight('ashop_32_600')
    local textSizeSub = draw.GetFontHeight('ashop_24_600')
    local m = ashop.GetSize(8)

    surface.SetFont("ashop_32_600")
    local w = surface.GetTextSize(obtainedItem.name)

    surface.SetFont("ashop_16")
    local w2 = surface.GetTextSize(ashop.L("Unbox", ply:Nick()))
    local h = textSizeMain + textSizeSub + m * 4

    local p = vgui.Create('EditablePanel')
    p:SetSize(m * 4 + math.max(w, w2) + h + m * 2, h)
    p:DockPadding(m * 2, m * 2, m * 2, m * 2)
    local y = ScrH()*0.25 - p:GetTall()/2
    p:SetPos(-p:GetWide(), y)

    local start = CurTime()
    local time = ashop.Config.notif_time or 5
    local holdDiv = ashop.Config.notif_holdDiv or 5
    local holdPart = ashop.Config.notif_holdPart or 3

    if rarity.notif_unboxsound and (ply != LocalPlayer() or !IsValid(ashop.menu)) then
        if string.StartsWith(rarity.notif_unboxsound, "http") then
            sound.PlayURL(rarity.notif_unboxsound, "", function(station, errorID, errorName)
                if IsValid(station) then
                    station:Play()
                else
                    print("[AShop] Invalid case opening URL: ", errorID, errorName)
                end
            end)
        else
            surface.PlaySound(rarity.notif_unboxsound)
        end
    end

    function p:Think()
        local diff = 1 - (start + time - CurTime()) / time
        local value = 0

        if diff < 1 / holdDiv then
            value = math.ease.InOutCubic(diff * holdDiv) / 2
        elseif diff > 1 / holdDiv * (holdPart + (holdDiv - holdPart) / 2) then
            local cur = diff - (1 / holdDiv) * (holdPart + (holdDiv - holdPart) / 2)
            local localDiff = cur * holdDiv

            value = 0.5 + math.ease.InOutCubic(localDiff) / 2
        else
            value = 0.5
        end

		self:SetX((ScrW() + self:GetWide()) * value - self:GetWide())
	end

    timer.Simple(time, function()
        p:Remove()
    end)

    local container = vgui.Create('EditablePanel', p)
    container:Dock(LEFT)
    container:SetWide(h - m * 4)
    container:DockMargin(0, 0, m, 0)

    if obtainedItem.picture_link then
        local mat
        function container:Paint(w, h)
            local m = isfunction(mat) and mat() or mat
    
            if m and !m:IsError() then
                local mW = math.min(w*0.6, h*0.6)
                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(m)
                surface.DrawTexturedRect((w - mW)/2, h*0.2, mW, mW)
            end
        end
                
        local removeFunc = ashop.ui.setMaterialByLink(obtainedItem.picture_link, {
            ["$translucent"] = 1,
            ["$vertexalpha"] = 1,
            ["$vertexcolor"] = 1
        }, function(m)
            mat = m
        end, 'UnlitGeneric')
    
        if removeFunc then
            function container:OnRemove()
                removeFunc()
            end
        end
    elseif objectType.UI_FILL then
        local ModelDrawTable = nil
        _, ModelDrawTable = objectType.UI_FILL(nil, obtainedItem, container, container, h - m * 4,
            h - m * 4, false, true)
        container.ModelDrawTable = ModelDrawTable
    end

    local title = vgui.Create('DLabel', p)
    title:Dock(TOP)
    title:SetText(ashop.L("Unbox", ply:Nick()))
    title:SetFont('ashop_16')
    title:SetTextColor(ColorAlpha(color_white, 120))
    title:SetTall(textSizeSub)
    title:SetContentAlignment(2)
    //title:DockMargin(0, 0, 0, m)

    local title2 = vgui.Create('DLabel', p)
    title2:Dock(TOP)
    title2:SetText(obtainedItem.name)
    title2:SetFont('ashop_32_600')
    title2:SetTextColor(color_white)
    title2:SetTall(textSizeMain)
    title2:SetContentAlignment(8)

    function p:Paint(w, h)
        if !p.outlinedItemBox then
            p.outlinedItemBox, p.polyshape = ashop.ui.RoundedBoxOutlined(p.OutlineOverride or ashop.Config.round, 0, 0, w, h, itemBgClr, rarity.clr, 2, function()
                surface.SetMaterial(grad)
                surface.SetDrawColor(cR.r, cR.g, cR.b, 25)
                surface.DrawTexturedRect(0, h*0.6, w, h*0.4 )
            end)
        end

        if rarityStyle and rarityStyle.preDraw then
			if !self.isEquipped then
				ashop.StartStencil()
					draw.NoTexture()
					surface.SetDrawColor(itemBgClrR, itemBgClrG, itemBgClrB)
					surface.DrawPoly(self.polyshape)
			end

			ashop.ReplaceStencil(1)

			if rarityStyle then
				rarityStyle.preDraw(self, w, h, self.isEquipped, rarity.clr)
			end

			surface.SetDrawColor(cR.r, cR.g, cR.b, 20)
			surface.SetMaterial(circle)
			surface.DrawTexturedRect(w*0.1, h*0.1, w*0.8, w*0.8)
        end

        self.outlinedItemBox(tobool((rarityStyle and rarityStyle.preDraw) or self.isEquipped))
    end
end)

ashop.RegisterObjectType(OBJECT_TYPE)]=])

