-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/jutsu_sakin_cloud/cl_init.lua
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

-- Le nuage est dessine par autorun/client/cl_sakin_8_nuage.lua ; sans lui, l'ancienne particule.
function ENT:Initialize()
    if SAKIN_NUAGE then SAKIN_NUAGE.Suivre(self) return end
    ParticleEffectAttach("arkaia_floor_sand_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Think()
    local owner = self:GetOwner()
    if IsValid(owner) then
        self:SetPos(owner:GetPos())
        -- cree avant que son porteur ne nous soit connu, ou sorti puis revenu dans notre vue
        if SAKIN_NUAGE then SAKIN_NUAGE.Suivre(self) end
    end
end

function ENT:OnRemove()
    self:StopParticles()
    if SAKIN_NUAGE then SAKIN_NUAGE.Finir(self) end
end

function ENT:Draw()
end

