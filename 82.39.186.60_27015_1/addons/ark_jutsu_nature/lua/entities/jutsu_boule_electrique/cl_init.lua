-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_boule_electrique/cl_init.lua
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

local PFX_TRAIL = "arkaia_raiton_electrical_main"

local PFX_HIT = {
    "arkaia_raiton_cage_impact_c3_3",
    "arkaia_raiton_cage_impact_c2_2",
    "arkaia_raiton_cage_impact_c2_3",
    "arkaia_raiton_cage_impact_c2_4",
}

local SND_BOULE_SPAWN = "ark_sound/raiton/raiton_boule_elec_test.wav"
local SND_BOULE_HIT = "slayn/arkaia/arkaia_raiton/raiton10.wav"

hook.Add("InitPostEntity", "JutsuBouleElectrique_CLPrecache", function()
    if util and util.PrecacheSound then
        util.PrecacheSound(SND_BOULE_SPAWN)
        util.PrecacheSound(SND_BOULE_HIT)
    end
    if not game.PrecacheParticleSystem then return end
    game.PrecacheParticleSystem(PFX_TRAIL)
    for _, n in ipairs(PFX_HIT) do
        game.PrecacheParticleSystem(n)
    end
end)

-- Le visuel n'est pas l'entite : c'est ce porteur clientside, que l'entite
-- deplace elle-meme. S'il survit a son entite, le joueur voit une boule tourner
-- autour de lui pour toujours. On les recense pour pouvoir les balayer.
local HOSTS = {}
-- La trainee a des emetteurs SANS FIN : retirer son porteur ne suffit pas a
-- l'eteindre (« la boule reste autour de nous, meme apres un kill », 22/10).
-- On garde sa poignee et on l'eteint nous-memes, partout ou le porteur part.
local TRAINEES = {}
local SWEEP_TIMER = "ArkBouleElec_CL_HostSweep"

local function Eteindre(host)
    local fx = TRAINEES[host]
    TRAINEES[host] = nil
    if fx and fx:IsValid() then fx:StopEmission(false, true) end
end

-- Le visuel a sa propre fin : l'echeance de la boule, envoyee par le serveur.
local MARGE_FIN = 1.5
local function Expiree(ent)
    local fin = ent:GetNW2Float("ark_boule_fin", 0)
    return fin > 0 and CurTime() > fin + MARGE_FIN
end

local function EnsureHostSweep()
    if timer.Exists(SWEEP_TIMER) then return end
    timer.Create(SWEEP_TIMER, 2, 0, function()
        local alive = 0
        for host, ent in pairs(HOSTS) do
            if not IsValid(host) then
                Eteindre(host)
                HOSTS[host] = nil
            elseif not IsValid(ent) or Expiree(ent) then
                Eteindre(host)
                host:Remove()
                HOSTS[host] = nil
            else
                alive = alive + 1
            end
        end
        if alive == 0 and next(HOSTS) == nil then
            timer.Remove(SWEEP_TIMER)
        end
    end)
end

function ENT:NettoyerVisuel()
    local h = self._pfxSmoothHost
    if h then
        HOSTS[h] = nil
        Eteindre(h)
    end
    if IsValid(h) then h:Remove() end
    self._pfxSmoothHost = nil
    local fx = self._pfxTrainee
    if fx and fx:IsValid() then fx:StopEmission(false, true) end
    self._pfxTrainee = nil
end

function ENT:Initialize()
    -- reinitialisee chez ce client (mise a jour complete) : l'ancien visuel part d'abord
    self:NettoyerVisuel()
    local mdl = ClientsideModel("models/hunter/plates/plate1x1.mdl", RENDERGROUP_OTHER)
    if IsValid(mdl) then
        mdl:Spawn()
        mdl:SetNoDraw(true)
        mdl:DrawShadow(false)
        self._pfxSmoothHost = mdl
        HOSTS[mdl] = self
        EnsureHostSweep()
        TRAINEES[mdl] = CreateParticleSystem(mdl, PFX_TRAIL, PATTACH_ABSORIGIN_FOLLOW, 0)
    else
        self._pfxTrainee = CreateParticleSystem(self, PFX_TRAIL, PATTACH_ABSORIGIN_FOLLOW, 0)
    end

    self:SetNextClientThink(CurTime())
end

function ENT:Think()
    if Expiree(self) then
        self:NettoyerVisuel()
        self:SetNextClientThink(CurTime() + 0.5)
        return true
    end
    local host = self._pfxSmoothHost
    if IsValid(host) then

        if self:GetNW2Bool("ark_boule_projectile", false) then
            host:SetPos(self:GetPos())
        else
            local owner = self:GetOwner()
            if IsValid(owner) and owner:Alive() then
                host:SetPos(self:ComputeOrbitPos(owner, CurTime()))
            else
                host:SetPos(self:GetPos())
            end
        end
    end

    self:SetNextClientThink(CurTime())
    return true
end

function ENT:OnRemove()
    self:NettoyerVisuel()
end

function ENT:Draw()
end

