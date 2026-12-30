-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/identity/sh_rp_display.lua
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

-- LE STAFF VOIT QUI SE CACHE (24/10/2026, demande de Slayn).
--
-- Un masque remplace le nom par « ???? » ; un inconnu (jamais presente) reste
-- sans nom. Le staff, lui, doit savoir qui parle ou qui est la, pour sa
-- gestion, meme hors mode staff : il voit le VRAI prenom suivi de
-- « (anonyme) », pour se rappeler qu'en RP il n'est pas cense le savoir.
-- Consommateurs : KL_DisplayName (plaques au-dessus des tetes, tableau des
-- scores), le chat (ark_core/commandc/sv_chat.lua), la voix (ark_voice).
ARK_ANONYME_SUFFIXE = " (anonyme)"
ARK_NOM_MASQUE = "????"

-- Staff au sens du serveur : superadmin ou rang staff (ARK_STAFF, connu des
-- deux cotes).
function ARK_EstStaffVue(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    if SERVER and ARK_STAFF_SV and ARK_STAFF_SV.IsStaff then return ARK_STAFF_SV.IsStaff(ply) and true or false end
    return ARK_STAFF ~= nil and ARK_STAFF.Ranks ~= nil and ARK_STAFF.Ranks[ply:GetUserGroup()] ~= nil
end

function ARK_EstMasque(target)
    return IsValid(target) and target:GetNWString("CharacterName", "") == ARK_NOM_MASQUE
end

-- Le prenom du personnage, masque ou non (le masque le garde de cote).
function ARK_VraiPrenom(target)
    if not IsValid(target) then return "???" end
    local nom = target:GetNWString("Ark_CharacterNameReal", "")
    if nom == "" or nom == ARK_NOM_MASQUE then nom = target:GetNWString("CharacterName", "") end
    if nom == "" or nom == ARK_NOM_MASQUE then nom = target:Nick() end
    return nom
end

function ARK_NomCachePourStaff(target)
    return ARK_VraiPrenom(target) .. ARK_ANONYME_SUFFIXE
end

function ARK_GetDisplayedRPName(viewer, target)
    if not IsValid(target) then return "???" end
    viewer = viewer or (CLIENT and LocalPlayer() or nil)
    if IsValid(viewer) and ARK_EstStaffVue(viewer) and ARK_EstMasque(target) then
        return ARK_NomCachePourStaff(target)
    end
    if IsValid(viewer) and viewer:IsPlayer() and viewer:GetNWBool("ARK_InStaffMode", false) then
        local real = target:GetNWString("Ark_CharacterNameReal", "")
        if real ~= "" then return real end
    end
    return target:GetNWString("CharacterName", target:Nick())
end

