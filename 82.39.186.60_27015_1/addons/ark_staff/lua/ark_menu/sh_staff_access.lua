-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/sh_staff_access.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_STAFF = ARK_STAFF or {}
ARK_STAFF.Access = ARK_STAFF.Access or {}

ARK_STAFF.Access.GradeOrder = ARK_STAFF.Access.GradeOrder or {
    "superadmin",
    "admin",
    "animateur",
}

ARK_STAFF.Access.GradeLabels = ARK_STAFF.Access.GradeLabels or {
    ["superadmin"] = "Superadmin",
    ["admin"]      = "Admin",
    ["animateur"]  = "Animateur",
}

ARK_STAFF.Access.DefaultLabels = {
    ["superadmin"] = "Superadmin",
    ["admin"]      = "Admin",
    ["animateur"]  = "Animateur",
}

ARK_STAFF.Access.PermCategories = {
    { id = "menu_access",    label = "Accès Catégories Menu" },
    { id = "edit_perms",     label = "Édition Personnages" },
    { id = "action_perms",   label = "Actions Staff Générales" },
    { id = "ticket_perms",   label = "Tickets" },
    { id = "anim_perms",     label = "Animations" },
    { id = "broadcast_perms",label = "Annonces / Diffusion" },
    { id = "inv_perms",      label = "Inventaire / Reset Personnages" },
    { id = "chest_perms",    label = "Coffres" },
    { id = "shop_perms",     label = "Boutiques / Masques / Accessoires" },
    { id = "lagmon_perms",   label = "Analyse Réseau" },
    { id = "staff_mgmt_perms", label = "Gestion Staff" },
    { id = "command_perms",  label = "Commandes Console" },
}

local F   = { ["superadmin"] = true }
local FR  = { ["superadmin"] = true, ["admin"] = true }
local FRA = FR
local FRAM = FR
local ALL = {
    ["superadmin"] = true, ["admin"] = true, ["animateur"] = true,
}

local function G(tbl)
    local out = {}
    for k, v in pairs(tbl) do out[k] = v end
    return out
end

ARK_STAFF.Access.Definitions = {

    { id = "cat_tickets",             label = "Tickets",                category = "menu_access", defaults = G(ALL) },
    { id = "cat_sanctions",           label = "Sanctions",              category = "menu_access", defaults = G(ALL) },
    { id = "cat_annonces",            label = "Annonces",               category = "menu_access", defaults = G(F) },
    { id = "cat_animation",           label = "Animation",              category = "menu_access", defaults = G(ALL) },
    { id = "cat_vetement_viewer",     label = "Vêtement Viewer (onglet retiré)",        category = "menu_access", defaults = G(ALL) },
    { id = "cat_vetement_boutique",   label = "Vêtement Boutique (onglet retiré)",      category = "menu_access", defaults = G(ALL) },
    { id = "cat_equipement_viewer",   label = "Équipement Viewer",      category = "menu_access", defaults = G(ALL) },
    { id = "cat_gestion_personnages", label = "Gestion Personnages",    category = "menu_access", defaults = G(ALL) },
    { id = "cat_gestion_joueurs",     label = "Gestion Joueurs",        category = "menu_access", defaults = G(ALL) },
    { id = "cat_gestion_factions",    label = "Gestion Factions",       category = "menu_access", defaults = G(FR) },
    { id = "cat_gestion_coffres",     label = "Gestion Coffres",        category = "menu_access", defaults = G(FR) },
    { id = "cat_masques",             label = "Masques (onglet retiré)",                category = "menu_access", defaults = G(F) },
    { id = "cat_accessoires",         label = "Accessoires (onglet retiré)",            category = "menu_access", defaults = G(F) },
    { id = "cat_parchemins",          label = "Parchemins",             category = "menu_access", defaults = G(FRA) },
    { id = "cat_inventory_checker",   label = "Inventory Checker",      category = "menu_access", defaults = G(ALL) },
    { id = "cat_entity_spawner",      label = "Entity Spawner",         category = "menu_access", defaults = G(ALL) },
    { id = "cat_item_spawner",        label = "Item Spawner (désactivé le 16/09/2026)",           category = "menu_access", defaults = G(F) },
    { id = "cat_hdv_staff",           label = "HDV Staff",              category = "menu_access", defaults = G(F) },
    { id = "cat_commandes",           label = "Commandes",              category = "menu_access", defaults = G(ALL) },
    { id = "cat_analyse_reseau",      label = "Analyse Réseau",         category = "menu_access", defaults = G(FRA) },
    { id = "cat_logs",                label = "Logs",                   category = "menu_access", defaults = G(F) },
    { id = "cat_logs_rp",             label = "Logs RP",                category = "menu_access", defaults = G(F) },
    { id = "cat_gestion_staff",       label = "Gestion Staff",          category = "menu_access", defaults = G(F) },
    { id = "cat_gestion_acces",       label = "Gestion Accès",          category = "menu_access", defaults = G(F) },

    { id = "can_modify_all",    label = "Modifier tout (bypass éditions)", category = "edit_perms", defaults = G(FRA) },
    { id = "edit_firstname",    label = "Modifier le prénom",              category = "edit_perms", defaults = G(ALL) },
    { id = "edit_faction",      label = "Modifier la faction",             category = "edit_perms", defaults = G(ALL) },
    { id = "edit_sex",          label = "Modifier le sexe",                category = "edit_perms", defaults = G(ALL) },
    { id = "edit_grade",        label = "Modifier le grade",               category = "edit_perms", defaults = G(F) },
    { id = "edit_scale",        label = "Modifier la taille",              category = "edit_perms", defaults = G(ALL) },
    { id = "edit_clan",         label = "Modifier le clan",                category = "edit_perms", defaults = G(FRA) },
    { id = "edit_subjutsu",     label = "Modifier les sub-jutsu",          category = "edit_perms", defaults = G(FRA) },
    { id = "edit_skill_points", label = "Modifier les points de compétence", category = "edit_perms", defaults = G(FRA) },

    { id = "entity_spawner",      label = "Spawner des entités",                  category = "action_perms", defaults = G(ALL) },
    { id = "warn_players",        label = "Avertir des joueurs",                  category = "action_perms", defaults = G(ALL) },
    { id = "remove_warns",        label = "Supprimer des avertissements",         category = "action_perms", defaults = G(FR) },
    { id = "view_warn_history",   label = "Voir l'historique des warns",          category = "action_perms", defaults = G(ALL) },
    { id = "temp_ban",            label = "Ban temporaire",                       category = "action_perms", defaults = G(ALL) },
    { id = "unban_players",       label = "Débannir des joueurs",                 category = "action_perms", defaults = G(FR) },
    { id = "view_active_bans",    label = "Voir la liste des bans actifs",        category = "action_perms", defaults = G(FRAM) },
    { id = "transfer_character",  label = "Transférer un personnage",             category = "action_perms", defaults = G(F) },
    { id = "transfer_kg",         label = "Transférer un Kekkei Genkai",          category = "action_perms", defaults = G(F) },
    { id = "give_item",           label = "Donner un item (désactivé le 16/09/2026)",                       category = "action_perms", defaults = G(ALL) },
    { id = "kill_character",      label = "Tuer / Réanimer un personnage",        category = "action_perms", defaults = G(ALL) },
    { id = "assign_class",        label = "Assigner une classe",                  category = "action_perms", defaults = G(FR) },
    { id = "player_teleport",     label = "Téléporter un joueur (goto/bring)",    category = "action_perms", defaults = G(ALL) },
    { id = "reset_keybinds",      label = "Réinitialiser les keybinds d'un joueur", category = "action_perms", defaults = G(FRA) },
    { id = "update_player_flag",  label = "Modifier les flags joueur",            category = "action_perms", defaults = G(FR) },
    -- /reperes : poser les lieux des missions (zones du chat, maisons, livraisons…)
    { id = "missions_reperes",    label = "Poser les repères de mission (/reperes)", category = "action_perms", defaults = G(ALL) },

    { id = "ticket_claim",    label = "Réclamer un ticket",                 category = "ticket_perms", defaults = G(ALL) },
    { id = "ticket_close",    label = "Fermer un ticket",                   category = "ticket_perms", defaults = G(ALL) },
    { id = "ticket_teleport", label = "Téléportation depuis un ticket",     category = "ticket_perms", defaults = G(ALL) },
    { id = "ticket_priority", label = "Modifier la priorité d'un ticket",   category = "ticket_perms", defaults = G(FRAM) },
    { id = "ticket_assign",   label = "Transférer un ticket à un autre staff", category = "ticket_perms", defaults = G(FRAM) },

    { id = "anim_create", label = "Créer une animation",           category = "anim_perms",
        defaults = { ["superadmin"] = true, ["gerant_serveur"] = true, ["animateur"] = true } },
    { id = "anim_claim",  label = "Prendre en charge une animation", category = "anim_perms",
        defaults = { ["superadmin"] = true, ["gerant_serveur"] = true, ["animateur"] = true } },
    { id = "anim_finish", label = "Terminer une animation / soumettre rapport", category = "anim_perms",
        defaults = { ["superadmin"] = true, ["gerant_serveur"] = true, ["animateur"] = true } },
    { id = "anim_delete", label = "Supprimer une animation",       category = "anim_perms", defaults = G(FR) },

    { id = "manage_animations", label = "[DEPRECIE] Gérer les animations (alias)", category = "anim_perms",
        defaults = { ["superadmin"] = true, ["gerant_serveur"] = true, ["animateur"] = true } },

    { id = "broadcast_global",    label = "Diffuser une annonce globale",       category = "broadcast_perms", defaults = G(F) },
    { id = "broadcast_staff",     label = "Diffuser une annonce staff",         category = "broadcast_perms", defaults = G(FR) },
    { id = "broadcast_countdown", label = "Diffuser un compteur (countdown)",   category = "broadcast_perms", defaults = G(F) },

    { id = "inv_view_online",  label = "Voir l'inventaire d'un joueur online",   category = "inv_perms", defaults = G(ALL) },
    { id = "inv_view_offline", label = "Voir l'inventaire d'un perso offline",   category = "inv_perms", defaults = G(FRA) },
    { id = "inv_modify",       label = "Modifier l'inventaire (ajout/retrait/qty)", category = "inv_perms", defaults = G(FR) },
    { id = "inv_wipe",         label = "Vider complètement un inventaire",       category = "inv_perms", defaults = G(F) },
    { id = "reset_jutsu",      label = "Reset les jutsu d'un personnage",        category = "inv_perms", defaults = G(FR) },
    { id = "reset_kg",         label = "Reset le Kekkei Genkai",                 category = "inv_perms", defaults = G(FR) },
    { id = "reset_classe",     label = "Reset la classe / spécialité",           category = "inv_perms", defaults = G(FR) },
    { id = "reset_nature",     label = "Reset les natures de chakra",            category = "inv_perms", defaults = G(FR) },
    { id = "reset_force",      label = "Reset force (complet)",                  category = "inv_perms", defaults = G(F) },

    { id = "reset_actions",    label = "[DEPRECIE] Actions de reset (alias)",    category = "inv_perms", defaults = G(FR) },

    { id = "chest_relocate",    label = "Déplacer un coffre",                category = "chest_perms", defaults = G(FR) },
    { id = "chest_teleport",    label = "Se téléporter à un coffre",         category = "chest_perms", defaults = G(FRA) },
    { id = "chest_delete",      label = "Supprimer un coffre",               category = "chest_perms", defaults = G(F) },
    { id = "chest_view_content",label = "Voir le contenu d'un coffre",       category = "chest_perms", defaults = G(FR) },
    { id = "chest_transfer",    label = "Transférer des items entre coffres", category = "chest_perms", defaults = G(F) },

    { id = "shop_configure",      label = "Configurer une boutique (vêtements)", category = "shop_perms", defaults = G(F) },
    { id = "mask_configure",      label = "Configurer un masque",                category = "shop_perms", defaults = G(F) },
    { id = "accessory_configure", label = "Configurer un accessoire",            category = "shop_perms", defaults = G(F) },

    { id = "lagmon_view", label = "Voir le lag monitor",        category = "lagmon_perms", defaults = G(FRA) },
    { id = "lagmon_kick", label = "Kick depuis le lag monitor", category = "lagmon_perms", defaults = G(FR) },
    { id = "lagmon_ban",  label = "Ban depuis le lag monitor",  category = "lagmon_perms", defaults = G(F) },

    { id = "staff_rank_change", label = "Changer le grade d'un membre staff", category = "staff_mgmt_perms", defaults = G(F) },
    { id = "staff_view_list",   label = "Voir la liste du staff",             category = "staff_mgmt_perms", defaults = G(F) },

    { id = "cmd_refresh",          label = "Commande: Refresh All",           category = "command_perms", defaults = G(ALL) },
    { id = "cmd_cleanup",          label = "Commande: Cleanup",               category = "command_perms", defaults = G(FRA) },
    { id = "cmd_stopsound",        label = "Commande: Stop Sounds",           category = "command_perms", defaults = G(ALL) },
    { id = "cmd_emergency_repair", label = "Commande: Réparation Urgence",    category = "command_perms", defaults = G(FRA) },
}

ARK_STAFF.Access.ById = {}
for _, def in ipairs(ARK_STAFF.Access.Definitions) do
    ARK_STAFF.Access.ById[def.id] = def
end

ARK_STAFF.Access.Overrides = ARK_STAFF.Access.Overrides or {}

local _STAFF_DEFAULT_GRANT_CATEGORIES = {
    ticket_perms = true,
    menu_access  = true,
}

function ARK_STAFF.Access.Check(grade, permId)
    if not grade or not permId then return false end
    grade = string.lower(grade)

    local ov = ARK_STAFF.Access.Overrides[permId]
    if ov ~= nil then
        if ov[grade] ~= nil then
            return ov[grade]
        end
    end

    local def = ARK_STAFF.Access.ById[permId]
    if def and def.defaults then
        if def.defaults[grade] then return true end

        if _STAFF_DEFAULT_GRANT_CATEGORIES[def.category] then
            if ARK_STAFF.Access.GradeOrder then
                for _, g in ipairs(ARK_STAFF.Access.GradeOrder) do
                    if g == grade then return true end
                end
            end
        end
        return false
    end

    return false
end

function ARK_STAFF.Access.PlayerHas(ply, permId)
    if not IsValid(ply) then return false end
    local grade = string.lower(ply:GetUserGroup() or "user")

    if SERVER and ARK_STAFF_SV and ARK_STAFF_SV.GetWhitelistGrade then
        local wl = ARK_STAFF_SV.GetWhitelistGrade(ply)
        if wl then grade = wl end
    end

    return ARK_STAFF.Access.Check(grade, permId)
end

ARK_STAFF.Access.CategoryMap = {
    ["Tickets"]              = "cat_tickets",
    ["Sanctions"]            = "cat_sanctions",
    ["Annonces"]             = "cat_annonces",
    ["Animation"]            = "cat_animation",
    ["Vetement Viewer"]      = "cat_vetement_viewer",
    ["Vetement Boutique"]    = "cat_vetement_boutique",
    ["Equipement Viewer"]    = "cat_equipement_viewer",
    ["Gestion Personnages"]  = "cat_gestion_personnages",
    ["Gestion Joueurs"]      = "cat_gestion_joueurs",
    ["Gestion Factions"]     = "cat_gestion_factions",
    ["Masques"]              = "cat_masques",
    ["Accessoires"]          = "cat_accessoires",
    ["Parchemins"]           = "cat_parchemins",
    ["Entity Spawner"]       = "cat_entity_spawner",
    ["Item Spawner"]         = "cat_item_spawner",
    ["Commandes"]            = "cat_commandes",
    ["Analyse Reseau"]       = "cat_analyse_reseau",
    ["Logs"]                 = "cat_logs",
    ["Logs RP"]              = "cat_logs_rp",
    ["Gestion Staff"]        = "cat_gestion_staff",
    ["Gestion Acces"]        = "cat_gestion_acces",
    ["Gestion Coffres"]      = "cat_gestion_coffres",
    ["Inventory Checker"]    = "cat_inventory_checker",
    ["HDV Staff"]            = "cat_hdv_staff",
}

print("[ARK Staff Access] Shared config loaded (" .. #ARK_STAFF.Access.Definitions .. " permissions, " .. #ARK_STAFF.Access.PermCategories .. " categories)")

