-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_language/francais.lua
--[[-----------------------------------------------------------------------
    Liberty Paris : traduction française complète des messages de DarkRP (03/11/2026)
    Fichier : darkrpmodification/lua/darkrp_language/francais.lua

    - Toutes les phrases de DarkRP (version du 26/07/2026, 448 phrases) ; les %s / %d sont gardés dans le même ordre.
    - Enregistrée pour « fr » ET à la place de l'anglais (« en ») : tout le monde voit le français, même avec
      Garry's Mod en anglais (DarkRP choisit la langue d'après gmod_language du joueur).
    - Pour revenir à l'anglais : supprimer ce fichier.
    - Phrases manquantes après une mise à jour de DarkRP (console client) : darkrp_getphrases "fr"
---------------------------------------------------------------------------]]

local fr = {
    -- Administration
    need_admin = "Il faut être administrateur pour %s",
    need_sadmin = "Il faut être super-administrateur pour %s",
    no_privilege = "Tu n'as pas les droits pour faire ça",
    no_jail_pos = "Aucune position de prison",
    invalid_x = "%s invalide ! %s",

    -- Menu F1
    f1ChatCommandTitle = "Commandes du chat",
    f1Search = "Rechercher…",

    -- Argent
    price = "Prix : %s%d",
    priceTag = "Prix : %s",
    reset_money = "%s a remis à zéro l'argent de tous les joueurs !",
    has_given = "%s t'a donné %s",
    you_gave = "Tu as donné à %s : %s",
    npc_killpay = "%s pour avoir tué un PNJ !",
    profit = "bénéfice",
    loss = "perte",
    Donate = "Donner",
    you_donated = "Tu as donné %s à %s !",
    has_donated = "%s a donné %s !",

    -- rétrocompatibilité
    deducted_x = "%s%d débités",
    need_x = "Il manque %s%d",

    deducted_money = "%s débités",
    need_money = "Il te faut %s",

    payday_message = "Jour de paie ! Tu as reçu %s !",
    payday_unemployed = "Pas de salaire : tu es sans emploi !",
    payday_missed = "Paie manquée ! (Tu es en prison)",

    property_tax = "Taxe foncière ! %s",
    property_tax_cant_afford = "Tu n'as pas pu payer les taxes ! Tes biens t'ont été retirés !",
    taxday = "Jour des impôts ! %s%% de tes revenus ont été prélevés !",

    found_cheque = "Tu as trouvé un chèque de %s%s à ton nom, de la part de %s.",
    cheque_details = "Ce chèque est à l'ordre de %s.",
    cheque_torn = "Tu as déchiré le chèque.",
    cheque_pay = "Payer : %s",
    signed = "Signé : %s",

    found_cash = "Tu as ramassé %s%d !", -- rétrocompatibilité
    found_money = "Tu as ramassé %s !",

    owner_poor = "Le propriétaire de %s est trop pauvre pour financer cette vente !",

    -- Police
    Wanted_text = "Recherché !",
    wanted = "Recherché par la police !\nMotif : %s",
    youre_arrested = "Tu as été arrêté. Temps restant : %d secondes !",
    youre_arrested_by = "Tu as été arrêté par %s.",
    youre_unarrested_by = "Tu as été libéré par %s.",
    hes_arrested = "",
    hes_unarrested = "",
    warrant_ordered = "%s a délivré un mandat de perquisition contre %s. Motif : %s",
    warrant_request = "%s demande un mandat de perquisition contre %s\nMotif : %s",
    warrant_request2 = "Demande de mandat envoyée au maire %s !",
    warrant_approved = "Mandat de perquisition accordé contre %s !\nMotif : %s\nDemandé par : %s",
    warrant_approved2 = "Tu peux maintenant perquisitionner son logement.",
    warrant_denied = "Le maire %s a refusé ta demande de mandat.",
    warrant_expired = "Le mandat de perquisition contre %s a expiré !",
    warrant_required = "Il faut un mandat pour ouvrir cette porte.",
    warrant_required_unfreeze = "Il faut un mandat pour débloquer cet objet.",
    warrant_required_unweld = "Il faut un mandat pour détacher cet objet.",
    wanted_by_police = "%s est recherché par la police !\nMotif : %s\nDemandé par : %s",
    wanted_by_police_print = "%s a déclaré %s recherché, motif : %s",
    wanted_expired = "%s n'est plus recherché par la police.",
    wanted_revoked = "%s n'est plus recherché par la police.\nAnnulé par : %s",
    cant_arrest_other_cp = "Tu ne peux pas arrêter un autre policier !",
    must_be_wanted_for_arrest = "Le joueur doit être recherché pour pouvoir être arrêté.",
    cant_arrest_fadmin_jailed = "Tu ne peux pas arrêter un joueur emprisonné par un administrateur.",
    cant_arrest_no_jail_pos = "Impossible d'arrêter : aucune position de prison n'est définie !",
    cant_arrest_spawning_players = "Tu ne peux pas arrêter un joueur qui vient d'apparaître.",

    suspect_doesnt_exist = "Le suspect n'existe pas.",
    actor_doesnt_exist = "L'auteur n'existe pas.",
    get_a_warrant = "obtenir un mandat",
    remove_a_warrant = "retirer un mandat",
    make_someone_wanted = "déclarer quelqu'un recherché",
    remove_wanted_status = "retirer l'avis de recherche",
    already_a_warrant = "Il y a déjà un mandat de perquisition contre ce suspect.",
    not_warranted = "Il n'y a aucun mandat de perquisition contre cette personne.",
    already_wanted = "Le suspect est déjà recherché.",
    not_wanted = "Le suspect n'est pas recherché.",
    need_to_be_cp = "Tu dois faire partie des forces de l'ordre.",
    suspect_must_be_alive_to_do_x = "Le suspect doit être en vie pour %s.",
    suspect_already_arrested = "Le suspect est déjà en prison.",

    -- Joueurs
    health = "Santé : %s",
    job = "Métier : %s",
    salary = "Salaire : %s%s",
    wallet = "Portefeuille : %s%s",
    weapon = "Arme : %s",
    kills = "Victimes : %s",
    deaths = "Morts : %s",
    rpname_changed = "%s a changé son nom RP en : %s",
    disconnected_player = "Joueur déconnecté",
    player = "joueur",

    -- Métiers
    need_to_be_before = "Tu dois d'abord être %s pour pouvoir devenir %s",
    need_to_make_vote = "Il faut lancer un vote pour devenir %s !",
    team_limit_reached = "Impossible de devenir %s : nombre maximum atteint",
    wants_to_be = "%s\nveut devenir\n%s",
    has_not_been_made_team = "%s n'est pas devenu %s !",
    job_has_become = "%s est maintenant %s !",

    -- Catastrophes
    meteor_approaching = "ATTENTION : pluie de météores en approche !",
    meteor_passing = "La pluie de météores est passée.",
    meteor_enabled = "Les pluies de météores sont activées.",
    meteor_disabled = "Les pluies de météores sont désactivées.",
    earthquake_report = "Séisme de magnitude %sMw signalé",
    earthtremor_report = "Secousse de magnitude %sMw signalée",

    -- Clés, véhicules et portes
    keys_allowed_to_coown = "Tu peux en devenir copropriétaire\n(R avec les clés ou F2 pour devenir copropriétaire)\n",
    keys_other_allowed = "Copropriétaires autorisés :",
    keys_allow_ownership = "(R avec les clés ou F2 pour autoriser la propriété)",
    keys_disallow_ownership = "(R avec les clés ou F2 pour interdire la propriété)",
    keys_owned_by = "Appartient à :",
    keys_unowned = "Sans propriétaire\n(R avec les clés ou F2 pour l'acheter)",
    keys_everyone = "(R avec les clés ou F2 pour l'ouvrir à tous)",
    door_unown_arrested = "Tu ne peux rien acheter ni vendre en étant arrêté !",
    door_unownable = "Cette porte ne peut être ni achetée ni vendue !",
    door_sold = "Tu l'as vendu pour %s",
    door_already_owned = "Cette porte appartient déjà à quelqu'un !",
    door_cannot_afford = "Tu n'as pas les moyens d'acheter cette porte !",
    door_hobo_unable = "Un sans-abri ne peut pas acheter de porte !",
    vehicle_cannot_afford = "Tu n'as pas les moyens d'acheter ce véhicule !",
    door_bought = "Tu as acheté cette porte pour %s%s",
    vehicle_bought = "Tu as acheté ce véhicule pour %s%s",
    door_need_to_own = "Cette porte doit t'appartenir pour %s",
    door_rem_owners_unownable = "Impossible de retirer des propriétaires sur une porte non achetable !",
    door_add_owners_unownable = "Impossible d'ajouter des propriétaires sur une porte non achetable !",
    rp_addowner_already_owns_door = "%s possède déjà cette porte (ou y est déjà autorisé) !",
    add_owner = "Ajouter un propriétaire",
    remove_owner = "Retirer un propriétaire",
    coown_x = "Copropriété : %s",
    allow_ownership = "Autoriser la propriété",
    disallow_ownership = "Interdire la propriété",
    edit_door_group = "Modifier le groupe de la porte",
    door_groups = "Groupes de portes",
    door_group_doesnt_exist = "Ce groupe de portes n'existe pas !",
    door_group_set = "Groupe de la porte enregistré.",
    sold_x_doors_for_y = "Tu as vendu %d portes pour %s%d !", -- rétrocompatibilité
    sold_x_doors = "Tu as vendu %d portes pour %s !",
    no_doors_owned = "Tu ne possèdes aucune porte !",

    -- Entités
    drugs = "drogue",
    Drugs = "Drogue",
    drug_lab = "Laboratoire de drogue",
    gun_lab = "Atelier d'armes",
    any_lab = "un laboratoire",
    gun = "arme",
    microwave = "Micro-ondes",
    food = "nourriture",
    Food = "Nourriture",
    money_printer = "Imprimante à billets",
    tip_jar = "Pot à pourboires",

    sign_this_letter = "Signer cette lettre",
    signed_yours = "Cordialement,",

    money_printer_exploded = "Ton imprimante à billets a explosé !",
    money_printer_overheating = "Ton imprimante à billets surchauffe !",

    contents = "Contenu : ",
    amount = "Quantité : ",

    picking_lock = "Crochetage en cours",

    cannot_pocket_x = "Tu ne peux pas mettre ça dans ta poche !",
    cannot_pocket_gravgunned = "Impossible de le mettre dans ta poche : quelqu'un le tient au pistolet anti-gravité.",
    object_too_heavy = "Cet objet est trop lourd.",
    pocket_full = "Ta poche est pleine !",
    pocket_no_items = "Ta poche est vide.",
    drop_item = "Lâcher l'objet",

    bonus_destroying_entity = "la destruction de cet objet illégal.",

    switched_burst = "Mode rafale.",
    switched_fully_auto = "Mode automatique.",
    switched_semi_auto = "Mode semi-automatique.",

    keypad_checker_shoot_keypad = "Vise un digicode pour voir ce qu'il commande.",
    keypad_checker_shoot_entity = "Vise un objet pour voir quels digicodes y sont reliés",
    keypad_checker_click_to_clear = "Clic droit pour effacer.",
    keypad_checker_entering_right_pass = "Bon code saisi",
    keypad_checker_entering_wrong_pass = "Mauvais code saisi",
    keypad_checker_after_right_pass = "après la saisie du bon code",
    keypad_checker_after_wrong_pass = "après la saisie d'un mauvais code",
    keypad_checker_right_pass_entered = "Bon code saisi",
    keypad_checker_wrong_pass_entered = "Mauvais code saisi",
    keypad_checker_controls_x_entities = "Ce digicode commande %d objets",
    keypad_checker_controlled_by_x_keypads = "Cet objet est commandé par %d digicodes",
    keypad_on = "MARCHE",
    keypad_off = "ARRÊT",
    seconds = "secondes",

    persons_weapons = "Armes de %s :",
    returned_persons_weapons = "Armes confisquées rendues à %s.",
    no_weapons_confiscated = "Aucune arme confisquée à %s !",
    no_illegal_weapons = "%s n'avait aucune arme.",
    confiscated_these_weapons = "Armes confisquées :",
    checking_weapons = "Confiscation des armes",

    shipment_antispam_wait = "Patiente avant de faire apparaître une autre cargaison.",
    createshipment = "Créer une cargaison",
    splitshipment = "Diviser cette cargaison",
    shipment_cannot_split = "Impossible de diviser cette cargaison.",

    -- Parole
    hear_noone = "Personne ne t'entend %s !",
    hear_everyone = "Tout le monde t'entend !",
    hear_certain_persons = "Joueurs qui t'entendent %s : ",

    whisper = "chuchoter",
    yell = "crier",
    broadcast = "[Annonce !]",
    radio = "radio",
    request = "(DEMANDE !)",
    group = "(groupe)",
    demote = "(RÉTROGRADATION)",
    ooc = "HRP",
    radio_x = "Radio %d",

    talk = "parler",
    speak = "parler",

    speak_in_ooc = "parler en HRP",
    perform_your_action = "faire ton action",
    talk_to_your_group = "parler à ton groupe",

    channel_set_to_x = "Canal réglé sur %s !",
    channel = "canal",

    -- Notifications
    disabled = "%s est désactivé ! %s",
    gm_spawnvehicle = "faire apparaître des véhicules",
    gm_spawnsent = "faire apparaître des entités scriptées (SENT)",
    gm_spawnnpc = "faire apparaître des PNJ",
    see_settings = "Voir les réglages de DarkRP.",
    limit = "Tu as atteint la limite : %s !",
    have_to_wait = "Tu dois attendre encore %d secondes avant d'utiliser %s !",
    must_be_looking_at = "Tu dois viser : %s !",
    incorrect_job = "Tu n'as pas le bon métier pour %s",
    unavailable = "%s indisponible",
    unable = "Impossible de %s. %s",
    cant_afford = "Tu n'as pas les moyens : %s",
    created_x = "%s a créé : %s",
    cleaned_up = "Tes %s ont été nettoyés.",
    you_bought_x = "Tu as acheté %s pour %s%d.", -- rétrocompatibilité
    you_bought = "Tu as acheté %s pour %s.",
    you_got_yourself = "Tu as obtenu : %s.",
    you_received_x = "Tu as reçu %s pour %s.",

    created_first_jailpos = "Première position de prison créée !",
    added_jailpos = "Position de prison ajoutée !",
    reset_add_jailpos = "Toutes les positions de prison ont été supprimées, une nouvelle a été ajoutée ici.",
    created_spawnpos = "Position d'apparition ajoutée pour %s.",
    updated_spawnpos = "Toutes les positions d'apparition de %s ont été supprimées, une nouvelle a été ajoutée ici.",
    remove_spawnpos = "Toutes les positions d'apparition de %s ont été supprimées.",
    do_not_own_ent = "Cet objet ne t'appartient pas !",
    cannot_drop_weapon = "Impossible de lâcher cette arme !",
    job_switch = "Échange de métiers réussi !",
    job_switch_question = "Échanger de métier avec %s ?",
    job_switch_requested = "Échange de métier demandé.",
    switch_jobs = "échanger de métier",

    cooks_only = "Réservé aux cuisiniers.",

    -- Divers
    unknown = "Inconnu",
    arguments = "arguments",
    no_one = "personne",
    door = "porte",
    vehicle = "véhicule",
    door_or_vehicle = "porte/véhicule",
    driver = "Conducteur : %s",
    name = "Nom : %s",
    locked = "Verrouillé.",
    unlocked = "Déverrouillé.",
    player_doesnt_exist = "Ce joueur n'existe pas.",
    job_doesnt_exist = "Ce métier n'existe pas !",
    must_be_alive_to_do_x = "Tu dois être en vie pour %s.",
    banned_or_demoted = "Banni/rétrogradé",
    wait_with_that = "Attends un peu avant de refaire ça.",
    could_not_find = "Introuvable : %s",
    f3tovote = "F3 pour voter",
    listen_up = "Écoutez bien :", -- rp_tell / rp_tellall
    nlr = "Règle de la nouvelle vie : pas de vengeance (arrestation ou meurtre).",
    reset_settings = "Tu as réinitialisé tous les réglages !",
    must_be_x = "Tu dois être %s pour %s.",
    agenda = "ordre du jour",
    agenda_updated = "L'ordre du jour a été mis à jour",
    job_set = "%s a changé son métier en « %s »",
    demote_vote = "rétrograder",
    demoted = "%s a été rétrogradé",
    demoted_not = "%s n'a pas été rétrogradé",
    demote_vote_started = "%s a lancé un vote pour rétrograder %s",
    demote_vote_text = "Rétrogradation demandée :\n%s", -- %s = motif
    cant_demote_self = "Tu ne peux pas te rétrograder toi-même.",
    i_want_to_demote_you = "Je veux te rétrograder. Motif : %s",
    tried_to_avoid_demotion = "Tu as tenté d'échapper à la rétrogradation : c'est raté, tu as été rétrogradé.",
    lockdown_started = "Le maire a déclaré le confinement : rentrez chez vous !",
    lockdown_ended = "Le confinement est terminé",
    gunlicense_requested = "%s demande un permis de port d'arme à %s",
    gunlicense_granted = "%s a accordé un permis de port d'arme à %s",
    gunlicense_denied = "%s a refusé un permis de port d'arme à %s",
    gunlicense_question_text = "Accorder un permis de port d'arme à %s ?",
    gunlicense_remove_vote_text = "%s a lancé un vote pour retirer le permis de port d'arme de %s",
    gunlicense_remove_vote_text2 = "Retrait du permis de port d'arme :\n%s", -- %s = motif
    gunlicense_removed = "Le permis de %s a été retiré !",
    gunlicense_not_removed = "Le permis de %s n'a pas été retiré !",
    vote_specify_reason = "Tu dois donner un motif !",
    vote_started = "Le vote a été lancé",
    vote_alone = "Tu as gagné le vote : tu es seul sur le serveur.",
    you_cannot_vote = "Tu ne peux pas voter !",
    x_cancelled_vote = "%s a annulé le dernier vote.",
    cant_cancel_vote = "Aucun vote à annuler !",
    jail_punishment = "Sanction pour déconnexion ! En prison pour %d secondes.",
    admin_only = "Réservé aux administrateurs !", -- /addjailpos
    chief_or = "Chef ou ", -- /addjailpos
    frozen = "Figé.",
    recipient = "destinataire",
    forbidden_name = "Nom interdit.",
    illegal_characters = "Caractères interdits.",
    too_long = "Trop long.",
    too_short = "Trop court.",

    dead_in_jail = "Tu restes mort jusqu'à la fin de ta peine !",
    died_in_jail = "%s est mort en prison !",

    credits_for = "CRÉDITS DE %s\n",
    credits_see_console = "Crédits de DarkRP affichés dans la console.",

    rp_getvehicles = "Véhicules disponibles pour les véhicules personnalisés :",

    data_not_loaded_one = "Tes données ne sont pas encore chargées. Patiente un instant.",
    data_not_loaded_two = "Si ça dure, reconnecte-toi ou contacte un administrateur.",

    cant_spawn_weapons = "Tu ne peux pas faire apparaître d'armes.",
    drive_disabled = "Pilotage désactivé pour le moment.",
    property_disabled = "Propriétés désactivées pour le moment.",

    not_allowed_to_purchase = "Tu n'as pas le droit d'acheter cet article.",

    rp_teamban_hint = "rp_teamban [nom/ID du joueur] [nom/ID du métier]. Interdit un métier à un joueur.",
    rp_teamunban_hint = "rp_teamunban [nom/ID du joueur] [nom/ID du métier]. Lève l'interdiction d'un métier.",
    x_teambanned_y_for_z = "%s a interdit à %s le métier %s pendant %s minutes.",
    x_teamunbanned_y = "%s a de nouveau autorisé %s à être %s.",

    -- rétrocompatibilité
    you_set_x_salary_to_y = "Tu as réglé le salaire de %s à %s%d.",
    x_set_your_salary_to_y = "%s a réglé ton salaire à %s%d.",
    you_set_x_money_to_y = "Tu as réglé l'argent de %s à %s%d.",
    x_set_your_money_to_y = "%s a réglé ton argent à %s%d.",

    you_set_x_salary = "Tu as réglé le salaire de %s à %s.",
    x_set_your_salary = "%s a réglé ton salaire à %s.",
    you_set_x_money = "Tu as réglé l'argent de %s à %s.",
    x_set_your_money = "%s a réglé ton argent à %s.",
    you_set_x_name = "Tu as renommé %s en %s",
    x_set_your_name = "%s t'a renommé en %s",

    someone_stole_steam_name = "Quelqu'un utilise déjà ton nom Steam comme nom RP : un « 1 » a été ajouté après ton nom.",
    already_taken = "Déjà pris.",

    job_doesnt_require_vote_currently = "Ce métier ne demande pas de vote pour le moment !",

    x_made_you_a_y = "%s t'a fait devenir %s !",

    cmd_cant_be_run_server_console = "Cette commande ne peut pas être lancée depuis la console du serveur.",

    -- Loterie
    lottery_started = "Une loterie est lancée ! Participer pour %s%d ?", -- rétrocompatibilité
    lottery_has_started = "Une loterie est lancée ! Participer pour %s ?",
    lottery_entered = "Tu participes à la loterie pour %s",
    lottery_not_entered = "%s ne participe pas à la loterie",
    lottery_noone_entered = "Personne n'a participé à la loterie",
    lottery_won = "%s a gagné la loterie ! Gain : %s",
    lottery = "loterie",
    lottery_please_specify_an_entry_cost = "Indique un prix d'entrée (%s-%s)",
    too_few_players_for_lottery = "Pas assez de joueurs pour une loterie : il en faut au moins %d",
    lottery_ongoing = "Impossible : une loterie est déjà en cours",

    -- Animations
    custom_animation = "Animation !",
    bow = "Saluer",
    sexy_dance = "Danse sexy",
    follow_me = "Suivez-moi !",
    laugh = "Rire",
    lion_pose = "Pose du lion",
    nonverbal_no = "Non de la tête",
    thumbs_up = "Pouce levé",
    wave = "Faire signe",
    dance = "Danser",

    -- Faim
    starving = "Tu meurs de faim !",

    -- AFK
    afk_mode = "Mode AFK",
    unable_afk_spam_prevention = "Patiente avant de repasser AFK.",
    salary_frozen = "Ton salaire est suspendu.",
    salary_restored = "Bon retour, ton salaire reprend.",
    no_auto_demote = "Tu ne seras pas rétrogradé automatiquement.",
    youre_afk_demoted = "Tu as été rétrogradé pour être resté AFK trop longtemps. La prochaine fois, utilise /afk.",
    hes_afk_demoted = "%s a été rétrogradé pour être resté AFK trop longtemps.",
    afk_cmd_to_exit = "Tape /afk pour quitter le mode AFK.",
    player_now_afk = "%s est maintenant AFK.",
    player_no_longer_afk = "%s n'est plus AFK.",

    -- Contrats (tueur à gages)
    hit = "contrat",
    hitman = "Tueur à gages",
    current_hit = "Contrat : %s",
    cannot_request_hit = "Impossible de demander un contrat ! %s",
    hitmenu_request = "Demander",
    player_not_hitman = "Ce joueur n'est pas tueur à gages !",
    distance_too_big = "Trop loin.",
    hitman_no_suicide = "Le tueur à gages ne se tuera pas lui-même.",
    hitman_no_self_order = "Un tueur à gages ne peut pas commander un contrat sur lui-même.",
    hitman_already_has_hit = "Le tueur à gages a déjà un contrat en cours.",
    price_too_low = "Prix trop bas !",
    hit_target_recently_killed_by_hit = "La cible a été tuée récemment par un contrat,",
    customer_recently_bought_hit = "Le client a demandé un contrat récemment.",
    accept_hit_question = "Accepter le contrat de %s\nsur %s pour %s%d ?", -- rétrocompatibilité
    accept_hit_request = "Accepter le contrat de %s\nsur %s pour %s ?",
    hit_requested = "Contrat demandé !",
    hit_aborted = "Contrat annulé ! %s",
    hit_accepted = "Contrat accepté !",
    hit_declined = "Le tueur à gages a refusé le contrat !",
    hitman_left_server = "Le tueur à gages a quitté le serveur !",
    customer_left_server = "Le client a quitté le serveur !",
    target_left_server = "La cible a quitté le serveur !",
    hit_price_set_to_x = "Prix du contrat : %s%d.", -- rétrocompatibilité
    hit_price_set = "Prix du contrat : %s.",
    hit_complete = "Contrat de %s rempli !",
    hitman_died = "Le tueur à gages est mort !",
    target_died = "La cible est morte !",
    hitman_arrested = "Le tueur à gages a été arrêté !",
    hitman_changed_team = "Le tueur à gages a changé de métier !",
    x_had_hit_ordered_by_y = "%s avait un contrat en cours commandé par %s",
    place_a_hit = "commander un contrat !",
    hit_cancel = "annulation du contrat !",
    hit_cancelled = "Le contrat a été annulé !",
    no_active_hit = "Tu n'as aucun contrat en cours !",

    -- Restrictions de vote
    hobos_no_rights = "Les sans-abri n'ont pas le droit de vote !",
    gangsters_cant_vote_for_government = "Les gangsters ne peuvent pas voter pour les affaires du gouvernement !",
    government_cant_vote_for_gangsters = "Les représentants de l'État ne peuvent pas voter pour les affaires des gangsters !",

    -- Interface, portes et véhicules
    vote = "Vote",
    time = "Temps : %d",
    yes = "Oui",
    no = "Non",
    ok = "OK",
    cancel = "Annuler",
    add = "Ajouter",
    remove = "Retirer",
    none = "Aucun",

    x_options = "Options : %s",
    sell_x = "Vendre : %s",
    set_x_title = "Nommer : %s",
    set_x_title_long = "Donner un nom à cet élément (%s) que tu vises.",
    jobs = "Métiers",
    buy_x = "Acheter : %s",

    -- Menu F4
    ammo = "munitions",
    weapon_ = "arme",
    no_extra_weapons = "Ce métier n'a pas d'arme supplémentaire.",
    become_job = "Prendre le métier",
    create_vote_for_job = "Lancer un vote",
    shipment = "cargaison",
    Shipments = "Cargaisons",
    shipments = "cargaisons",
    F4guns = "Armes",
    F4entities = "Divers",
    F4ammo = "Munitions",
    F4vehicles = "Véhicules",

    -- Onglet 1
    give_money = "Donner de l'argent au joueur visé",
    drop_money = "Lâcher de l'argent",
    change_name = "Changer ton nom RP",
    go_to_sleep = "Dormir / se réveiller",
    drop_weapon = "Lâcher l'arme en main",
    buy_health = "Acheter de la santé (%s)",
    request_gunlicense = "Demander un permis de port d'arme",
    demote_player_menu = "Rétrograder un joueur",

    searchwarrantbutton = "Déclarer un joueur recherché",
    unwarrantbutton = "Retirer l'avis de recherche d'un joueur",
    noone_available = "Personne de disponible",
    request_warrant = "Demander un mandat de perquisition contre un joueur",
    make_wanted = "Déclarer quelqu'un recherché",
    make_unwanted = "Retirer un avis de recherche",
    set_jailpos = "Définir la position de prison",
    add_jailpos = "Ajouter une position de prison",

    set_custom_job = "Définir un métier personnalisé (Entrée pour valider)",

    set_agenda = "Définir l'ordre du jour (Entrée pour valider)",

    initiate_lockdown = "Déclarer le confinement",
    stop_lockdown = "Lever le confinement",
    start_lottery = "Lancer une loterie",
    give_license_lookingat = "Donner un permis de port d'arme au joueur visé",

    laws_of_the_land = "LOIS EN VIGUEUR",
    law_added = "Loi ajoutée.",
    law_removed = "Loi retirée.",
    law_reset = "Lois réinitialisées.",
    law_too_short = "Loi trop courte.",
    laws_full = "Il n'y a plus de place pour les lois.",
    default_law_change_denied = "Tu ne peux pas modifier les lois par défaut.",

    -- Deuxième onglet
    job_name = "Nom : ",
    job_description = "Description : ",
    job_weapons = "Armes : ",

    -- Onglet des entités
    buy_a = "Acheter %s : %s",

    -- Armes sans permis
    license_tab = [[Armes sans permis

    Coche les armes que l'on peut obtenir SANS permis de port d'arme !
    ]],
    license_tab_other_weapons = "Autres armes :",
}

-- Français pour tout le monde : « fr » (Garry's Mod en français) et à la place de l'anglais (« en », par défaut)
DarkRP.addLanguage("fr", fr)
DarkRP.addLanguage("en", table.Copy(fr))

