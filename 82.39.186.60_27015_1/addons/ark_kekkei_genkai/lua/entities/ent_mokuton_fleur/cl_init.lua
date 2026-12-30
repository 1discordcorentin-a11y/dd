-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_mokuton_fleur/cl_init.lua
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

-- Rendu FURTIF par escouade : avant armement, visible par tous (léger
-- translucide, pour voir où il est posé). Après armement, visible seulement
-- par le poseur et son escouade (translucide), invisible pour tous les
-- autres. Escouade lue via _G.SquadMembers (rempli côté client par le HUD).
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- LocalPlayer voit-il ce piège ? (poseur ou même escouade que le poseur)
function ENT:Ark_IsViewerAllied()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end

    local owner = self:GetNWEntity("Ark_TrapOwner")
    if IsValid(owner) and owner == lp then return true end

    local ownerSID = self:GetNWString("Ark_TrapOwnerSID", "")
    if ownerSID == "" then return false end
    if ownerSID == lp:SteamID64() then return true end

    -- le poseur est-il dans MON escouade ?
    if _G.SquadMembers then
        for _, d in ipairs(_G.SquadMembers) do
            if d.steamid == ownerSID then return true end
        end
    end
    return false
end

function ENT:Draw()
    -- Façon Teemo : tant que pas armé (vol + rebonds + ~1s au sol), visible par
    -- TOUT le monde (on voit le champignon arriver et rebondir), puis furtif.
    if not self:GetNWBool("Ark_TrapArmed", false) then
        render.SetBlend(0.85)
            self:DrawModel()
        render.SetBlend(1)
        return
    end

    -- armé : furtif. Seuls le poseur + son escouade le voient (translucide).
    if not self:Ark_IsViewerAllied() then return end

    render.SetBlend(0.35)
        self:DrawModel()
    render.SetBlend(1)
end

