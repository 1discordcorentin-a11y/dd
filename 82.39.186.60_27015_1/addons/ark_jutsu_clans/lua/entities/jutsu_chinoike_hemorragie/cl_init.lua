-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_chinoike_hemorragie/cl_init.lua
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
    self.nextReplay = CurTime() + 0
end

function ENT:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    if CurTime() >= (self.nextReplay or 0) then

        ParticleEffectAttach(
            "arkaia_16_shield",
            PATTACH_ABSORIGIN_FOLLOW,
            owner,
            0
        )

        self.nextReplay = CurTime() + 3
    end
end

function ENT:OnRemove()
    local owner = self:GetOwner()
    if IsValid(owner) then
        owner:StopParticles()
    end
end

function ENT:Draw()

end

