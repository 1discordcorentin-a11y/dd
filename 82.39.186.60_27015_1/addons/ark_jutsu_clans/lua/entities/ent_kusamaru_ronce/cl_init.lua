-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_kusamaru_ronce/cl_init.lua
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

include("shared.lua")
function ENT:Draw()
    local isActivated = self:GetIsActivated()
    local owner = self:GetOwner()
    local lp = LocalPlayer()

    if isActivated then

        self:SetRenderMode(RENDERMODE_NORMAL)
        self:SetColor(Color(255, 255, 255, 255))
        self:DrawModel()
    elseif IsValid(owner) and lp == owner then

        self:SetRenderMode(RENDERMODE_TRANSALPHA)
        self:SetColor(Color(200, 255, 200, 100))
        self:DrawModel()
    end
end

