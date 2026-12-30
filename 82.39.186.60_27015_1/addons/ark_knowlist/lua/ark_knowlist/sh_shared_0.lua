-- oink.industries
-- lua source: addons/ark_knowlist/lua/ark_knowlist/sh_shared.lua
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

KNOWLIST_TABLE = "ark_knowlist"

local KNOWLIST_CACHE_TIMEOUT = 120

if SERVER then

    util.AddNetworkString("ARK_KL_RequestKnow")

    util.AddNetworkString("ARK_KL_SendKnowList")

    util.AddNetworkString("ARK_KL_UpdateSingleKnow")

    util.AddNetworkString("ARK_KL_SendTargetData")
end

-- Le personnage `cid` est-il connu de `viewer` ? (le sien compte : il reconnait son propre visage)
function KL_VisageConnu(viewer, cid)
    if viewer:GetNWInt("CharacterId", 0) == cid then return true end
    local connus
    if CLIENT then connus = viewer.Ark_KnownCharacters
    else connus = viewer.Ark_Runtime and viewer.Ark_Runtime.KnownCharacters end
    return (connus and connus[cid]) and true or false
end

-- `modeStaffSeulement` : l'exception staff ne joue qu'EN MODE STAFF. Seule la
-- plaque au-dessus des tetes le demande (24/10/2026, Slayn) : des staffs
-- streament, et un nom revele en grand au-dessus d'un masque, sans qu'on
-- remarque la mention (anonyme), ferait des problemes a l'ecran.
function KL_DisplayName(viewer, target, modeStaffSeulement)
    if not IsValid(viewer) or not IsValid(target) then return "???" end

    local isKnown = false
    if ARK_KnowList_IsKnown then

        isKnown = ARK_KnowList_IsKnown(viewer, target)
    elseif CLIENT and ARK_KnowList_ClientIsKnown then

        isKnown = ARK_KnowList_ClientIsKnown(target)
    end

    -- Vol d'apparence : la plaque suit le VISAGE PORTE. Qui connait la personne copiee lit son nom ; connaitre le
    -- voleur ne suffit plus a lire le nom d'un autre sur lui. Escouade et liaisons gardent la vraie personne.
    if modeStaffSeulement and viewer ~= target and target:IsPlayer() then
        local porte = target:GetNWInt("Ark_VolApparence_Cid", 0)
        if porte > 0 then isKnown = KL_VisageConnu(viewer, porte) end
    end

    -- Le staff (mode staff ou non) voit tout le monde : un masque ou un inconnu
    -- s'affiche « Kenji (anonyme) » (ark_core/identity/sh_rp_display.lua).
    local staffVoit = viewer:IsPlayer() and ARK_EstStaffVue and ARK_EstStaffVue(viewer) and viewer ~= target
    if staffVoit and modeStaffSeulement then staffVoit = viewer:GetNWBool("ARK_InStaffMode", false) end
    if staffVoit then
        if isKnown and not ARK_EstMasque(target) then
            return target:GetNWString("CharacterName", target:Nick())
        end
        return ARK_NomCachePourStaff(target)
    end

    if isKnown then
        return target:GetNWString("CharacterName", target:Nick())
    end
    return "???"
end

