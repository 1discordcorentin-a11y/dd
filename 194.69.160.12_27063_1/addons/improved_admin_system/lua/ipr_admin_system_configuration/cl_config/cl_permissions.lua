-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_configuration/cl_config/cl_permissions.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

// [Commande Chat]
Improved_Admin_System.CommandWarn = "!warn" // Indiquer votre commande chat pour ouvrir votre menu Warns !
Improved_Admin_System.CommandLogs = "!logs" // Indiquer votre commande chat pour ouvrir votre menu Logs !

// Mouse Release F3
Improved_Admin_System.ForcedF3 = false // Forcer l'activation du curseur de la souris si votre gamemode ne possède pas cette fonctionnalité !
Improved_Admin_System.KeyForcedF3 = KEY_F3 // Touche pour activer le curseur de la souris !

Improved_Admin_System.HideDefaultContext = false 
Improved_Admin_System.WhiteListDefaultContext = {
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["super_admin"] = true,
}

// [Context Menu de Improved Admin System]
Improved_Admin_System.ContextMenu = true // Activer le Context Menu.
Improved_Admin_System.ContextMenuBlackList = { // Empêcher l'ouverture du context menu quand vous avez un métier spécifique.
    ["Mouette"] = true,
    ["Vendeur"] = true,
}
Improved_Admin_System.ContextMenuWeaponsBlackList = { // Empêcher l'ouverture du context menu quand vous tenez une arme en main.
    ["weapon_simrepair"] = true,
}
Improved_Admin_System.ContextMenuCount = { // Nombre de joueurs en ligne dans vos jobs.
    {
        Name = "Police en ligne: ",
        Group = {
            ["Agent de Police"] = true,
            ["Commissaire"] = true,
            ["SWAT"] = true,
            ["US Marshal"] = true,
            ["SWAT Tireur d'elite"] = true,
            ["Policier Corrompu"] = true,
            ["Police Scientifique"] = true,
        }
    },
    {
        Name = "Médecin en ligne: ",
        Group = {
            ["Medecin"] = true,
            ["Pompier"] = true,
        }
    }
}

// [Context menu de Improved Admin System à gauche]
Improved_Admin_System.ContextMenuLeftHide = true // Cacher le context menu de gauche.
Improved_Admin_System.ContextMenuTitleLeft = "Improved Admin System - Context Menu" // Titre du context menu de gauche.
Improved_Admin_System.ContextMenuLeftPos = "gauche" // Position du context menu de gauche (gauche,droite).

// [Context menu de Improved Admin System à droite] 
Improved_Admin_System.ContextRightHide = true // Cacher le context menu de droite.
Improved_Admin_System.ContextRightPos = "droite" // Position du context menu de droite (gauche,droite).
Improved_Admin_System.ContextMenuThirdPerson = "simple_thirdperson_enable_toggle" // Commande pour changer de vue (ThirdPerson).

// [Context Menu Action 2D]
Improved_Admin_System.Action = true // Activer le Context Menu Action 2D.
Improved_Admin_System.ActionRestrict = true // Context Menu Action 2D visible seulement en mode admin.

Improved_Admin_System.ActionGrp = { // Indiquer les groupes qui peuvent accéder au Context Menu Action.
    ["animateur_junior"] = true,
    ["animateur"] = true,
    ["animateur_senior"] = true,
    ["responsable_animation"] = true,
    ["helpeur"] = true,
    ["moderateur"] = true,
    ["administrateur"] = true,
    ["super_admin"]    = true,
    ["admin"] = true,
    ["superadmin"] = true,
    ["developpeur"] = true,
}

// [HUD]
Improved_Admin_System.HudDisplay = true // Activer l'affichage des informations en mode Admin.
Improved_Admin_System.HudState = true // Activer l'affichage des états (cloak, godmod, noclip, streamer mode) sur votre HUD en mode Admin.

Improved_Admin_System.HudAdminBypass = { // Indiquer les groupes qui ne seront pas visibles pour les autres admins.
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["super_admin"] = true,
}

Improved_Admin_System.HudAdminVehicle = true // Les informations des véhicules appartenant aux groupes "Improved_Admin_System.HudAdminBypass" seront cachées.
Improved_Admin_System.HudAdminPlayer = true // Les informations des joueurs appartenant aux groupes "Improved_Admin_System.HudAdminBypass" seront cachées.

Improved_Admin_System.HudHeight = "bas" // Position du HUD (vertical) - "haut", "milieu", "bas".
Improved_Admin_System.HudWide = "droite" // Position du HUD (horizontal) - "gauche", "milieu", "droite".

// [Ticket]
Improved_Admin_System.TicketPendingFrame = true // Afficher une notification cliquable lorsqu'un ticket est reçu, les tickets ne seront plus visibles, ils doivent être affichés via la notification !
Improved_Admin_System.TicketSameTime = true // true : Les administrateurs ne peuvent pas reprendre un ticket déjà prise en charge. / false : Les administrateurs peuvent reprendre un ticket déjà prise en charge.
Improved_Admin_System.TicketDelay = 1500 // Temps avant la fermeture automatique d'un ticket en seconde (min : 150).
Improved_Admin_System.TicketMaxFrame = 3 // Indiquer le nombre maximum de tickets qui seront visibles sur votre écran.

Improved_Admin_System.TicketHideAdminOwner = false // Cacher le nom des administrateurs qui ont pris en charge le ticket aux autres administrateurs.
Improved_Admin_System.TicketHideNameAdminOwner = "Un administrateur"  // Le texte qui va être remplacé, si vous avez caché le nom lors de la prise en charge.

Improved_Admin_System.TicketHeight  = "haut" // Position des tickets (vertical) - "haut", "milieu".
Improved_Admin_System.TicketWide  = "droite" // Position des tickets (horizontal) - "gauche", "droite".

Improved_Admin_System.TicketSound = "ui/hint.wav"  // Son lorsqu'un ticket est reçu -- https://maurits.tv/data/garrysmod/wiki/wiki.garrysmod.com/index8f77.html
Improved_Admin_System.TicketStaff = "Le support est actuellement hors ligne, veuillez nous contacter via notre Discord !" // Le texte a affiché s'il n'y a aucun administrateur en ligne.

// [Notification Popup]
Improved_Admin_System.ReplaceNotify = false // Remplacer les notifications par défaut de Garry's Mod.
Improved_Admin_System.NotificationSound = "buttons/button24.wav" // Son de la notification Popup (https://maurits.tv/data/garrysmod/wiki/wiki.garrysmod.com/index8f77.html)

// [Chat Admin]
Improved_Admin_System.ChatHistory = 100 // Longueur maximum de l'historique du chat !
