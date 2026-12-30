-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_barriere_de_vent/cl_init.lua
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

local HMZ_AMBIANTSOUND = "slayn/arkaia/arkaia_sfx/hmz_futon.wav"

function ENT:Initialize()
    self.FeetFXAttached = false
    util.PrecacheSound(HMZ_AMBIANTSOUND)
    self._WindSound = CreateSound(self, HMZ_AMBIANTSOUND)
    if self._WindSound then
        self._WindSound:SetSoundLevel(75)
        self._WindSound:Play()
    end
    ParticleEffectAttach("arkaia_futon_tornade_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Think()
    if not self.FeetFXAttached then
        local ply = self:GetOwner()
        if IsValid(ply) then
            ParticleEffectAttach("arkaia_futon_c_valse", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
            self.FeetFXAttached = true
        end
    end
end

-- Volontairement vide : le cube ne doit pas se voir, mais l'entite doit rester
-- dans le leaf system pour garder le joueur parent interpole.
function ENT:Draw()
end

function ENT:OnRemove()
    if self._WindSound then
        self._WindSound:Stop()
        self._WindSound = nil
    end
    self:StopParticles()
    local ply = self:GetOwner()
    if IsValid(ply) then
        ply:StopParticles()
    end
end

