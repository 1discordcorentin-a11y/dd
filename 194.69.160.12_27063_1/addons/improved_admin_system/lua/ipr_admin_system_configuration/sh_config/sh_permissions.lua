-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_configuration/sh_config/sh_permissions.lua
-- Hierarchie lbdh_staff_ranks (noms ASCII, minuscules).
Improved_Admin_System.GeneralPermission = {
    -- Branche animation (21/10) : !admin et menu Admin Action. Sous le helpeur : un
    -- animateur ne peut rien faire a un membre du staff (action refusee si niveau plus bas).
    ["animateur_junior"] = {Level = 5},
    ["animateur"] = {Level = 8},
    ["animateur_senior"] = {Level = 11},
    ["responsable_animation"] = {Level = 15},
    ["helpeur"] = {Level = 20},
    ["moderateur"] = {Level = 50},
    ["administrateur"] = {Level = 80},
    ["admin"] = {Level = 80},
    ["superadmin"] = {Level = 99},
    ["developpeur"] = {Level = 99},
    ["super_admin"] = {Level = 99},
}
Improved_Admin_System.OnlyJob = false // Attention, passez cette variable en "true" seulement si vous souhaitez spécifier des métiers au lieu des groupes dans "Improved_Admin_System.GeneralPermission" !
Improved_Admin_System.JobGrp = { // Indiquer les métiers si vous avez défini "Improved_Admin_System.OnlyJob" en true !
    ["Marchand Noir"] = {Level = 100},
}

// [Zone Admin]
Improved_Admin_System.ZoneAdminSize = 100 // Indiquer la taille de vos zones administrateurs (150 par défaut).

// [Ticket]
Improved_Admin_System.Ticket = true // Activer le système de ticket.
Improved_Admin_System.TicketRestrict = true // Les tickets peuvent être pris en charge que si vous êtes en mode administrateur.
Improved_Admin_System.TicketCharMax = 100 // Indiquer ici le nombre de caractères limite maximum que le joueur peut inclure dans le ticket.
Improved_Admin_System.TicketVisible = false // Les tickets restent visibles avec le même menu même hors service (mode admin non activé). Passer à "true" pour ne les afficher qu'en service.

// [Statistiques]
Improved_Admin_System.StatsDelete = { // Qui peut supprimer toutes les données des statistiques, ou reset les tickets ?
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["super_admin"] = true,
}

// [Avis Support Vote/Commentaire]
Improved_Admin_System.Rating = true // Activer le système d'avis support (note/commentaire)
Improved_Admin_System.RatingMaxChar = 45 // Indiquer ici le nombre de caractères limite maximum que le joueur peut inclure dans un commentaire (veuillez rester raisonnable).
Improved_Admin_System.RatingDelete = { // Qui peut supprimer un commentaire crée par un joueur ?
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["super_admin"] = true,
}
// [Ticket Texte Notification]
// Name_Notification = Nom de votre notification.
// Message_Notification = Message à envoyer au joueur.
Improved_Admin_System.ManageNotification = {
    {
        Name_Notification = "Notification [Patientez quelques minutes.]",
        Message_Notification = "Votre ticket admin va être traité dans moins de quelques minutes."
    },
    {
        Name_Notification = "Notification [Ticket traité dans moins d'une minute.]",
        Message_Notification = "Votre ticket va être traité dans moins d'une minute."
    },
}

// [Panel création de ticket]
// Créer vos propres boutons sur le panneau de création du ticket.
// Improved_Admin_System:AddTicketBut(12, "Custom", "https://monsite.com", false, false) -- Exemple d'un button.
// Typo à respecter : (1 --> Ordre de positionnement, "Custom" --> Nom du button, "https://monsite.com" --> Lien vers votre site web, false --> Si true, alors une fenêtre avec des indications en plus s'affichera pour le joueur, false --> Si true alors une demande d'évaluation sera envoyé aux joueurs à la fin du ticket, aucune demande ne peut être envoyée si les boutons ouvre déjà un site web)
-- LBDH accueil : mêmes liens que les PNJ Discord / Workshop (lbdh_workshop_npc), le rappel du chat et le guide (!guide) ; l'ancienne invitation Discord et l'ancienne collection n'étaient plus les bonnes.
Improved_Admin_System:AddTicketBut(1, "Url Forum", "https://discord.com/invite/cdVQXRgfG2", false, false)
Improved_Admin_System:AddTicketBut(2, "Workshop", "https://steamcommunity.com/sharedfiles/filedetails/?id=3744631576", false, false)
Improved_Admin_System:AddTicketBut(3, "Boutique", "", false, false)
Improved_Admin_System:AddTicketBut(4, "No RP", "", true, true)
Improved_Admin_System:AddTicketBut(5, "Freekill", "", true, true)
Improved_Admin_System:AddTicketBut(6, "Insulte", "", true, true)
Improved_Admin_System:AddTicketBut(7, "Bloquer", "", false, false)
Improved_Admin_System:AddTicketBut(8, "Erreur Rose", "", true, false)
Improved_Admin_System:AddTicketBut(9, "Script Erreur", "", true, false)
Improved_Admin_System:AddTicketBut(10, "Questions", "", true, false)
Improved_Admin_System:AddTicketBut(11, "No Pain", "", true, true)
