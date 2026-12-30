-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_rempart_spike/cl_init.lua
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

local FX_SPIKE = "arkaia_4_dash_ice_slash"
local FX_HIT   = "arkaia_hyoton_hit_2"

-- Culls de distance : au-dela, on n'attache/spawn rien du tout (cf. OPTIMISATION.md §5).
local FX_SPIKE_DIST_SQR = 2000 * 2000
local FX_HIT_DIST_SQR   = 2000 * 2000

-- Coalescing des impacts : plusieurs piques peuvent toucher la meme cible dans la meme
-- fenetre, inutile d'empiler N fois le meme systeme au meme endroit.
local HIT_COALESCE_TIME     = 0.12
local HIT_COALESCE_DIST_SQR = 160 * 160
local lastHitTime = 0
local lastHitPos  = Vector(0, 0, 0)

function ENT:Initialize()
    -- La DTVar n'est pas garantie disponible dans Initialize cote client : on defere
    -- d'une frame avant de decider si cette pique porte l'effet.
    timer.Simple(0, function()
        if not IsValid(self) then return end
        if not self:GetFxCarrier() then return end

        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if lp:EyePos():DistToSqr(self:GetPos()) > FX_SPIKE_DIST_SQR then return end

        -- L'effet a une emission infinie : il DOIT rester attache a l'entite (qui meurt),
        -- jamais un ParticleEffect detache (fuite eternelle).
        ParticleEffectAttach(FX_SPIKE, PATTACH_ABSORIGIN_FOLLOW, self, 0)
        self.ArkFxAttached = true
    end)
end

function ENT:Draw() self:DrawModel() end

function ENT:OnRemove()
    if self.ArkFxAttached then self:StopParticles() end
end

net.Receive("Hyoton_SpikeHitFX", function()
    local pos = net.ReadVector()

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:EyePos():DistToSqr(pos) > FX_HIT_DIST_SQR then return end

    local now = CurTime()
    if now - lastHitTime < HIT_COALESCE_TIME and pos:DistToSqr(lastHitPos) < HIT_COALESCE_DIST_SQR then return end
    lastHitTime = now
    lastHitPos  = pos

    ParticleEffect(FX_HIT, pos, angle_zero)
end)

