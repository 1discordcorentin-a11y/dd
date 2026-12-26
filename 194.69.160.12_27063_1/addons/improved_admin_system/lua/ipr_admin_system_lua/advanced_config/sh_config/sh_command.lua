-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/advanced_config/sh_config/sh_command.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/
// [Commande Chat/Console]
// Redémarrage du serveur nécessaire, si vous changez une commande !

local ipr_Commands = {}
function Improved_Admin_System.CommandsName(name)
    return ipr_Commands[name]
end

ipr_Commands["Mode_Cmd"] = "!admin" // Activer le Mode Admin.
ipr_Commands["Ticket_Cmd"] = "!ticket"  // Panel pour générer un ticket, inclure votre commande ici (ne pas inclure ///, celui-ci est déjà inclu automatiquement via la variable "Improved_Admin_System.OverrideFAdmin" dans le fichier de configuration general).
ipr_Commands["ModeAdmin_Chx"] = "!cadmin" // Panel de configuration Admin pour gérer les différents états (cloak, noclip, godmod).
ipr_Commands["Cmd_General"] = "!admin_general" // Panneau général qui regroupe toutes les commandes ci-dessous.
ipr_Commands["Remb_Cmd"] = "!admin_refund" // Panel de remboursement.
ipr_Commands["Stats_Cmd"] = "!admin_stats" // Panel des statistiques de vos tickets (logs).
ipr_Commands["ZoneAdmin_Cmd"] = "!admin_zone" // Panel pour ajouter/supprimer des Zones Admin.
ipr_Commands["Service_Cmd"] = "!admin_service" // Panel pour vos administrateurs en service/hors service.
ipr_Commands["Chat_Cmd"] = "!admin_chat" // Panel chat administrateur.
ipr_Commands["StreamMod_Cmd"] = "!admin_stream" // Activer la visibilité des tickets.
ipr_Commands["Mode_AddCmd_NoClip"] = "!admin_noclip" // Activer/Désactiver le noclip.
ipr_Commands["Mode_AddCmd_Cloak"] = "!admin_cloak" // Activer/Désactiver le cloak.
ipr_Commands["Mode_AddCmd_GodMod"] = "!admin_godmod" // Activer/Désactiver le godmod.
