-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_spider_web/cl_init.lua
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
    self.Emitter = ParticleEmitter(self:GetPos())

end

function ENT:Think()
    if not self.Emitter then return end

    local pos = self:GetPos()
    if math.random(1, 10) > 7 then
        local p = self.Emitter:Add("slayn/arkaia/arkaia_sprites/glow04_2", pos + Vector(math.random(-100, 100), math.random(-100, 100), 0))
        if p then
            p:SetDieTime(2)
            p:SetStartAlpha(150)
            p:SetEndAlpha(0)
            p:SetStartSize(10)
            p:SetEndSize(40)
            p:SetRoll(math.random(0, 360))
            p:SetColor(255, 255, 255)
        end
    end
end

function ENT:OnRemove()
    if self.Emitter then
        self.Emitter:Finish()
    end
end

function ENT:Draw()

end

