-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_cyclone/cl_init.lua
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

    ParticleEffectAttach("arkaia_18_wind_tornado", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    self.StartDuration = self.Duration or 6
end

function ENT:Draw()

end

function ENT:Think()
    local state = self:GetNWInt("JutsuState", 1)
    if state == 1 then
        self:SetPos(self:GetOrbitPosition())
    end
end

