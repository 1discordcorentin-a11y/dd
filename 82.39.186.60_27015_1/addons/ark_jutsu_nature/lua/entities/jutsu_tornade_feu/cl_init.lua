-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_tornade_feu/cl_init.lua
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

-- Volontairement vide : le cube serveur ne doit pas se voir, mais l'entite doit
-- rester dans le leaf system pour etre interpolee (pas de SetNoDraw).
function ENT:Draw()
end

local DLIGHT_DIST_SQR = 2500 * 2500

function ENT:Think()
    -- Throttle : le DynamicLight vit 0.1s, inutile de le rafraichir plus
    -- souvent qu'a 0.1s (sinon relight par frame = tres couteux client).
    self:SetNextClientThink(CurTime() + 0.1)

    -- Cull distance : un dlight ne relight visiblement que ce qui est
    -- proche. Au-dela de 2500u on skip la creation entierement.
    local eye = EyePos()
    if eye:DistToSqr(self:GetPos()) <= DLIGHT_DIST_SQR then
        local d = DynamicLight(self:EntIndex())
        if d then
            d.pos = self:GetPos()
            d.r = 255
            d.g = 140
            d.b = 40
            d.brightness = 2
            d.Decay = 800
            d.Size = 180
            d.DieTime = CurTime() + 0.15
        end
    end

    return true
end

