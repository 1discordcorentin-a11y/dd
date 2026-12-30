-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_meiton_souffle/cl_init.lua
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
    local owner = self:GetOwnerPlayer()
    if IsValid(owner) then
        self.SouffleFX = CreateParticleSystem(owner, "arkaia_meiton_souffle_2", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 40))
    end
end

function ENT:OnRemove()
    if self.SouffleFX and IsValid(self.SouffleFX) then
        self.SouffleFX:StopEmission()
        self.SouffleFX = nil
    end
end

function ENT:Draw()

end

