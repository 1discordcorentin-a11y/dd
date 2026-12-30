-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_proprietes_protegees.lua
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

-- MENU CONTEXTUEL : LES « PROPRIÉTÉS » DE SANDBOX RÉSERVÉES AU STAFF (26/09/2026)
--
-- La garde ARK_LimitContextMenu a été retirée (ark_staff/lua/sh_staff.lua) pour que tout le
-- monde accède aux actions d'Arkaïa du menu C. Mais le clic droit sur une entité, dans ce même
-- menu, propose aussi les propriétés de sandbox : Supprimer, Enflammer, Collisions, Gravité,
-- Piloter, Modifier les variables… Le gamemode (mangarp, un DarkRP sans FPP) hérite de la règle
-- de sandbox, qui les autorise à TOUT LE MONDE sur N'IMPORTE QUELLE entité : des joueurs
-- supprimaient les portes de la map.
--
-- Seul le staff peut poser des props (ark_core/builder/sv_builder.lua) : un joueur n'a aucune
-- entité à lui sur laquelle ces propriétés auraient un sens. Règle : staff inchangé, tous les
-- autres refusés. Les propriétés d'Arkaïa qui ont leur propre filtre (écran média, textscreens,
-- portails) ne consultent pas CanProperty et ne sont pas touchées.
--
-- Fichier partagé : côté client les options disparaissent du menu, côté serveur le serveur
-- refuse (properties.Receive rappelle Filter, qui rappelle CanProperty) — c'est lui qui compte.

local function EstStaff(ply)
    if not IsValid(ply) then return false end
    if ply:IsSuperAdmin() then return true end
    if ARK_STAFF and ARK_STAFF.Ranks and ARK_STAFF.Ranks[ply:GetUserGroup()] then return true end
    if SERVER and ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
    return false
end

hook.Add("CanProperty", "ARK_ProprietesReserveesAuStaff", function(ply, propriete, ent)
    if not EstStaff(ply) then return false end
    -- Le staff garde la main. On trace seulement la suppression d'un élément de la map, qui ne
    -- revient qu'au prochain redémarrage.
    if SERVER and propriete == "remover" and IsValid(ent) and ent:CreatedByMap() then
        local texte = string.format("%s (%s) supprime une entité de la map par le menu C : %s #%d",
            ply:Nick(), ply:SteamID(), ent:GetClass(), ent:MapCreationID())
        print("[ARK MENU C] " .. texte)
        if QL and QL.Log then
            QL.Log("menu_c_suppression_map", texte, {player_steamid = ply:SteamID64()}, {classe = ent:GetClass()})
        end
    end
end)

