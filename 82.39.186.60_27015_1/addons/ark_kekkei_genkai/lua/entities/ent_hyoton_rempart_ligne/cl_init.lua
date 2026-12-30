-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_rempart_ligne/cl_init.lua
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

local MODEL    = "models/arkaia/slayn/467/spike_floor.mdl"
local FX_SPIKE = "arkaia_4_dash_ice_slash"
local FX_HIT   = "arkaia_hyoton_hit_2"

-- Culls de distance : au-dela, on n'attache/spawn rien du tout (cf. OPTIMISATION.md §5).
local FX_SPIKE_DIST_SQR = 2000 * 2000
local FX_HIT_DIST_SQR   = 2000 * 2000

-- Angle scratch pour poser le yaw d'une pique (une pose par apparition, pas par frame).
local SPIKE_ANG = Angle(0, 0, 0)

function ENT:Initialize()
    self.Models        = {}   -- [i] = ClientsideModel, ou false une fois la pique morte / ratee
    self.ArkFxAttached = false
end

-- La ligne ne se dessine pas : chaque pique est un ClientsideModel qui se rend seul (donc
-- cull par pique, exactement comme les anciennes entites).
function ENT:Draw() end

function ENT:RevealSpike(i)
    -- Un seul .mdl, deja en cache apres la premiere pique ; l'echelonnement de 0.07 s est
    -- conserve, il n'y a jamais 9 SetModel dans la meme frame.
    local m = ClientsideModel(MODEL)
    if not IsValid(m) then
        self.Models[i] = false
        return
    end

    m:SetPos(self[self.SpikePosGet[i]](self))
    SPIKE_ANG.y = self[self.SpikeYawGet[i]](self)
    m:SetAngles(SPIKE_ANG)
    m:DrawShadow(false)
    self.Models[i] = m

    if i ~= self:GetFxIndex() then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:EyePos():DistToSqr(self:GetPos()) > FX_SPIKE_DIST_SQR then return end

    -- L'effet a une emission infinie : il DOIT rester attache a une entite repliquee (qui
    -- meurt), jamais un ParticleEffect detache ni un ClientsideModel (fuite eternelle).
    -- L'entite ligne est posee par le serveur sur la position de cette pique.
    ParticleEffectAttach(FX_SPIKE, PATTACH_ABSORIGIN_FOLLOW, self, 0)
    self.ArkFxAttached = true
end

function ENT:KillSpike(i)
    local m = self.Models[i]
    if IsValid(m) then m:Remove() end
    self.Models[i] = false

    -- La pique porteuse meurt avant la fin de la ligne : on coupe l'effet au meme instant
    -- que l'ancienne entite par pique disparaissait.
    if i == self:GetFxIndex() and self.ArkFxAttached then
        self:StopParticles()
        self.ArkFxAttached = false
    end
end

function ENT:Think()
    local n     = self:GetSpikeCount()
    local start = self:GetStartTime()
    local now   = CurTime()

    -- DTVars pas encore recues (l'ancienne entite differait d'une frame pour la meme raison).
    if n <= 0 or start <= 0 then
        self:SetNextClientThink(now + 0.05)
        return true
    end

    local nextEvent = math.huge
    local alive     = false

    for i = 1, n do
        local t0   = start + (i - 1) * self.SpikeDelay
        local tEnd = t0 + self.SpikeLife
        local m    = self.Models[i]

        if now < t0 then
            alive = true
            if t0 < nextEvent then nextEvent = t0 end
        elseif now < tEnd then
            alive = true
            if m == nil then self:RevealSpike(i) end
            if tEnd < nextEvent then nextEvent = tEnd end
        elseif m then
            self:KillSpike(i)
        end
    end

    -- Le think ne se reveille qu'a la prochaine apparition ou mort de pique.
    self:SetNextClientThink(alive and nextEvent or (now + 10))
    return true
end

function ENT:OnRemove()
    if self.ArkFxAttached then self:StopParticles() end
    if not self.Models then return end
    for i, m in pairs(self.Models) do
        if IsValid(m) then m:Remove() end
        self.Models[i] = false
    end
end

-- Coalescing des impacts : plusieurs piques peuvent toucher la meme cible dans la meme
-- fenetre, inutile d'empiler N fois le meme systeme au meme endroit. Meme recepteur que
-- l'ancienne entite par pique (identique : le dernier charge gagne, sans difference).
local HIT_COALESCE_TIME     = 0.12
local HIT_COALESCE_DIST_SQR = 160 * 160
local lastHitTime = 0
local lastHitPos  = Vector(0, 0, 0)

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

