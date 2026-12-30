-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_chinoike_blood_ball/cl_init.lua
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
    self.AttachedTrail = false
    self:DrawShadow(false)
end

function ENT:Draw()
    self:DrawModel()

    if not self.AttachedTrail then
        self.AttachedTrail = true
        ParticleEffectAttach("arkaia_nnk_blood_chidori_trail", PATTACH_ABSORIGIN_FOLLOW, self, 0)
        ParticleEffectAttach("arkaia_0_blood_fog",           PATTACH_ABSORIGIN_FOLLOW, self, 0)
    end
end

function ENT:OnRemove()
    if IsValid(self) then
        self:StopParticles()
    end
end

