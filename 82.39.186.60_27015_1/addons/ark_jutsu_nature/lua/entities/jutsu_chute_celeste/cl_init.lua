-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_chute_celeste/cl_init.lua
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

local DLIGHT_DIST_SQR = 2500 * 2500

function ENT:Think()
    self:SetNextClientThink(CurTime() + 0.1)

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

