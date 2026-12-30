-- oink.industries
-- lua source: addons/ark_staff/lua/sh_staff.lua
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

ARK_STAFF.Ranks = ARK_STAFF.Ranks or {
    ["superadmin"]     = "superadmin",
    ["gerant_serveur"] = "gerant_serveur",
    ["admin"]          = "admin",
    ["moderateur"]     = "moderateur",
    ["animateur"]      = "animateur",
    ["support"]        = "support",
}

function ARK_STAFF.HasPermission(ply, permission)
    if not IsValid(ply) then return false end
    local group = string.lower(ply:GetUserGroup() or "user")

    if ARK_STAFF.Access and ARK_STAFF.Access.Check and ARK_STAFF.Access.ById then
        local def = ARK_STAFF.Access.ById[permission]
        if def then
            return ARK_STAFF.Access.Check(group, permission)
        end

        if permission:find("^edit_") and permission ~= "edit_grade" then
            if ARK_STAFF.Access.Check(group, "can_modify_all") then
                return true
            end
        end
    end

    return false
end

function ARK_STAFF.CanRunCommand(ply, cmdName)
    if not IsValid(ply) then return false end
    if ARK_STAFF.Access and ARK_STAFF.Access.Check and ARK_STAFF.Access.ById then
        local group = string.lower(ply:GetUserGroup() or "user")
        local permId = "cmd_" .. cmdName
        if ARK_STAFF.Access.ById[permId] then
            return ARK_STAFF.Access.Check(group, permId)
        end
    end
    return false
end

-- [SECURITY FIX] La liste de SteamID vit desormais UNIQUEMENT cote serveur
-- (ARK_STAFF_SV.SteamIDWhitelist dans sv_staff_permissions.lua) et n'est plus
-- dans ce fichier shared expedie aux clients. Le client lit son propre grade
-- whitelist via une NWString posee par le serveur -> aucune liste de SteamID
-- n'atteint les clients.
function ARK_STAFF.GetWhitelistGrade(ply)
    if not IsValid(ply) then return nil end
    if SERVER then
        if ARK_STAFF_SV and ARK_STAFF_SV.GetWhitelistGrade then
            return ARK_STAFF_SV.GetWhitelistGrade(ply)
        end
        return nil
    end
    local g = ply:GetNWString("ark_wl_grade", "")
    return g ~= "" and g or nil
end

function ARK_STAFF.IsStaffOrWhitelisted(ply)
    if not IsValid(ply) then return false end
    local group = string.lower(ply:GetUserGroup() or "user")
    if ARK_STAFF.Ranks and ARK_STAFF.Ranks[group] then return true end
    return ARK_STAFF.GetWhitelistGrade(ply) ~= nil
end

-- MENU CONTEXTUEL OUVERT A TOUS.
--
-- Un garde bloquait ici l'ouverture (touche C) pour tout joueur ni staff ni
-- whitelist : ils n'avaient donc JAMAIS de menu contextuel, alors qu'il porte
-- aussi des actions destinees a tout le monde (se presenter, copier un pseudo,
-- ouvrir un profil Steam).
--
-- Ne rien exposer pour autant : les actions du menu sont filtrees UNE PAR UNE
-- par leur permission au moment de la construction
-- (ark_core/context_menu/cl_context.lua, `hasPerm`). Un joueur normal ouvre donc
-- le menu et n'y voit que ce a quoi il a droit. Fermer la porte d'entree etait
-- redondant avec ce filtre, et privait tout le monde du reste.
--
-- Ne pas remettre de garde global ici : la bonne granularite est la permission
-- par action, pas l'ouverture du menu.
if CLIENT then
    hook.Remove("OnContextMenuOpen", "ARK_LimitContextMenu")
end

