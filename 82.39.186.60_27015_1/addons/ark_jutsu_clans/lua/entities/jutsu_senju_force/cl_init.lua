-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_senju_force/cl_init.lua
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
end

function ENT:Think()
    if not self._PfxReady then
        self._PfxReady = true
        self._Pfx = CreateParticleSystem(self, "arkaia_0_senju_renfo", PATTACH_ABSORIGIN_FOLLOW, 0)
    elseif not IsValid(self._Pfx) then
        self._Pfx = CreateParticleSystem(self, "arkaia_0_senju_renfo", PATTACH_ABSORIGIN_FOLLOW, 0)
    end
end

function ENT:OnRemove()
    if IsValid(self._Pfx) then
        self._Pfx:StopEmissionAndDestroyImmediately()
    end
end

function ENT:Draw()
end

