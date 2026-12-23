-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/languages/fr.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local LANGUAGE = {
    open_atm = "Appuyez sur 'UTILISER' pour accéder a votre compté",
    logged_in_as = "Connecté en tant que",
    loading = "Chargement",
    select_account = "Choisissez un compte",
    wallet = "Portefeuille",
    personal_account = "Compte personnel",
    group_accounts = "Comptes de groupe",
    deposit = "Dépôt",
    withdraw = "Retrait",
    history = "Historique",
    transfer = "Transfert",
    members = "Membres",
    list_of_members = "Liste des membres",
    kick_member = "Virer le membre",
    add_member = "Ajouter le membre",
    what_do_you_want_to_do = "Que voulez-vous faire ?",
    enter_with_keypad = "Entrez le montant avec le clavier...",
    balance = "Solde",
    kick = "Virer",
    remove_money = "Retirer de l'argent",
    how_much_remove = "Combien voulez-vous retirer ?",
    add_money = "Ajouter de l'argent",
    how_much_add = "Combien voulez-vous ajouter ?",
    show_groups = "Voir les groupes",
    enter_the_name = "Entrez le nom de la personne...",
    save_atms = "Sauvegarder les ATMs",
    restore_all_balances = "Restaurer tous les soldes",
    how_much_restore = "A combien voulez-vous restaurer ?",
    import_data_batms = "Importer les données des Blue's ATM",
    players = "Joueurs",
    settings = "Paramètres",
    no_money = "Vous n'avez pas assez d'argent",
    no_money_account = "Vous n'avez pas assez d'argent sur ce compte",
    deposit_log = "Vous avez déposé %s sur votre compte personnel",
    deposit_log_group = "%s à déposé %s",
    money_deposit = "Argent déposé avec succès",
    withdraw_log = "Vous avez retiré %s sur votre compte personnel",
    withdraw_log_group = "%s à retiré %s",
    money_withdraw = "Argent retiré avec succès",
    transfer_log = "Vous avez transféré %s sur le compte de %s",
    treceipt_log = "Vous avez reçu %s de la part de %s",
    money_transferred = "Argent transféré avec succès",
    take_your_money = "Prenez votre argent s'il vous plait",
    action_success = "Action effectuée avec succès",
    member_added_log = "%s à ajouté %s au groupe",
    member_added = "Membre ajouté avec succès",
    member_kicked_log = "%s a retiré %s du groupe",
    member_kicked = "Membre retiré avec succès",
    afk = "Vous avez été déconnecté de l'ATM pour cause d'inactivité",
    back = "Retour",
    previous = "Précédent",
    next = "Suivant",
    error = "Action interrompue",
    success = "Action terminée",
    validate = "Valider",
    cancel = "Annuler",    
}

SlownLS.ATM:AddLanguage("fr",LANGUAGE)
