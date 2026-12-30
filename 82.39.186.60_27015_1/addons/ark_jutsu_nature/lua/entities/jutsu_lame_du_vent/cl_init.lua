-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_lame_du_vent/cl_init.lua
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
    self:SetModel(self.Model)
    ParticleEffectAttach("arkaia_futon_lamelle", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    ParticleEffectAttach("arkaia_futon_lamelle_bis", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Draw()
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 80)
    self:SetRenderAngles(ang)
    self:DrawModel()
end

