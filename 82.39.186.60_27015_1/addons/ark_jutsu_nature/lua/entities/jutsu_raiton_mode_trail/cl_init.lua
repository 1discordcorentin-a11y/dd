-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_raiton_mode_trail/cl_init.lua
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

local PFX_TRAIL = "arkaia_14_lightning_sphere_trail_add"
local PFX_TRAIL_BIS = "arkaia_electricite_cercle_2"

hook.Add("InitPostEntity", "JutsuRaitonTrail_CLPrecache", function()
    if not game.PrecacheParticleSystem then return end
    game.PrecacheParticleSystem(PFX_TRAIL)
    game.PrecacheParticleSystem(PFX_TRAIL_BIS)
end)

function ENT:Initialize()
    self:SetRenderBounds(Vector(-64, -64, -8), Vector(64, 64, 32))

    self.TrailPfx = CreateParticleSystem(self, PFX_TRAIL, PATTACH_ABSORIGIN_FOLLOW, 0)
    if self.TrailPfx then
        self.TrailPfx:StartEmission()
    else
        self.TrailPfxBis = CreateParticleSystem(self, PFX_TRAIL_BIS, PATTACH_ABSORIGIN_FOLLOW, 0)
        if self.TrailPfxBis then
            self.TrailPfxBis:StartEmission()
        end
    end
end

function ENT:OnRemove()
    if IsValid(self.TrailPfx) then
        self.TrailPfx:StopEmission()
    end
    self.TrailPfx = nil
    if IsValid(self.TrailPfxBis) then
        self.TrailPfxBis:StopEmission()
    end
    self.TrailPfxBis = nil
end

function ENT:Draw()
end

if not scripted_ents.Get("jutsu_raiton_mode_trail") then
    scripted_ents.Register(ENT, "jutsu_raiton_mode_trail")
end

