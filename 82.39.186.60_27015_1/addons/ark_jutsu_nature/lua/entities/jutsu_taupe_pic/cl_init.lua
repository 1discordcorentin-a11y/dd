-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_taupe_pic/cl_init.lua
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

function ENT:Initialize()
    self:SetRenderMode(RENDERMODE_NORMAL)
    self:SetNoDraw(false)
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:Think()
    if self.State == "RISING" then
        ParticleEffect("arkaia_tm_ground_inf", self:GetPos() + Vector(0, 0, 30), Angle(0, 0, 0), self)
        ParticleEffect("arkaia_doton_b_1", self:GetPos() + Vector(0, 0, 10), Angle(0, 0, 0), self)
    end
    self:NextThink(CurTime() + 0.05)
    return true
end

