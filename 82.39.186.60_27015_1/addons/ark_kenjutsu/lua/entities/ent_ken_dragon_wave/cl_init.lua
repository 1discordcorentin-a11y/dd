-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ent_ken_dragon_wave/cl_init.lua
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
    self:SetRenderBounds(Vector(-200, -200, -150), Vector(200, 200, 150))
    if self.SetModelScale then self:SetModelScale(0.7, 0) end
    local seq = self:LookupSequence("guydragonsloop")
    if seq and seq >= 0 then
        self:SetSequence(seq)
        self:ResetSequenceInfo()
    end
end

function ENT:Think()
    self:FrameAdvance()
    self:NextThink(CurTime())
    return true
end

