-- oink.industries
-- lua source: addons/ark_core/lua/effects/chakra_trail.lua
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

EFFECT.LifeTime = 1.5

function EFFECT:Init(data)
    self.Entity = data:GetEntity()
    if not IsValid(self.Entity) then return end

    self.StartTime = CurTime()
    self.Emitter = ParticleEmitter(self.Entity:GetPos())
    self.LastPos = self.Entity:GetPos()
end

function EFFECT:Think()
    if not IsValid(self.Entity) then return false end

    local elapsed = CurTime() - self.StartTime
    if elapsed > self.LifeTime then
        if self.Emitter then self.Emitter:Finish() end
        return false
    end

    local pos = self.Entity:GetPos() + Vector(0,0,40)
    local vel = (pos - self.LastPos) * 10
    self.LastPos = pos

    if not self.Emitter then return false end

    local p = self.Emitter:Add("sprites/heatwave", pos)
    if p then
        p:SetVelocity(-vel)
        p:SetDieTime(0.5)
        p:SetStartAlpha(150)
        p:SetEndAlpha(0)
        p:SetStartSize(15)
        p:SetEndSize(0)
        p:SetColor(0, 150, 255)
        p:SetAirResistance(100)
        p:SetGravity(Vector(0, 0, 0))
    end

    return true
end

function EFFECT:Render()

end

