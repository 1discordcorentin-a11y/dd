-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/entities/ark_ermite_d101nj1_vague.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vague d'huile (Ermite)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

if CLIENT then
    function ENT:Draw() end
    return
end

local U = 0.525
local HAUT = Vector(0, 0, 1)

local AVANT_X, AVANT_Z = 400 * U, 270 * U
local AVANT_DEMI = Vector(100 * U, 100 * U, 30 * U)
local AVANT_COTES = { 0, 150 * U, -150 * U }

local SOL_MINS, SOL_MAXS = Vector(-400 * U, -400 * U, -50 * U - 2), Vector(400 * U, 400 * U, 50 * U)
local SOL_Z = 50 * U
local MASQUE = bit.bor(MASK_SOLID, MASK_WATER)

local function Decor(e)
    return not (e:IsPlayer() or e:IsNPC() or e:IsNextBot())
end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    local o = self.Opts or {}
    self.Etat = 0
    self.Ne = CurTime()
    self.Dernier = CurTime()
    self.Zones = {}
    self.V = self:GetForward() * (o.vitesse_air or 945)
    self:NextThink(CurTime())
end

function ENT:Avant(depuis)
    local f = Angle(0, self:GetAngles().y, 0)
    local fwd, droite = f:Forward(), f:Right()
    local centre = self:GetPos() + fwd * AVANT_X + HAUT * AVANT_Z
    for _, d in ipairs(AVANT_COTES) do
        local fin = centre + droite * d
        local debut = depuis and (depuis + droite * d) or (fin - fwd * 2 * U)
        local tr = util.TraceHull({ start = debut, endpos = fin, mins = -AVANT_DEMI, maxs = AVANT_DEMI, mask = MASQUE, filter = Decor })
        if tr.Hit then return true end
    end
    return false
end

function ENT:SolBoite()
    local c = self:GetPos() + HAUT * SOL_Z
    local tr = util.TraceHull({ start = c + HAUT * 2 * U, endpos = c, mins = SOL_MINS, maxs = SOL_MAXS, mask = MASQUE, filter = Decor })
    return tr.Hit
end

function ENT:SolSous()
    local o = self.Opts
    local c = self:GetPos() + HAUT * o.boite_haut
    local tr = util.TraceLine({ start = c, endpos = c - HAUT * (o.boite_haut + o.zone_sonde), mask = MASQUE, filter = Decor })
    if tr.Hit then return tr.HitPos end
end

function ENT:SurEau()
    local p = self:GetPos()
    local tr = util.TraceLine({ start = p + HAUT * 30, endpos = p - HAUT * 60, mask = MASQUE, filter = Decor })
    return tr.Hit and bit.band(tr.Contents or 0, CONTENTS_WATER) ~= 0
end

function ENT:Sol()
    local o = self.Opts
    self.Etat = 1
    self.V = Angle(0, self:GetAngles().y, 0):Forward() * o.vitesse_sol
end

function ENT:Rappel(nom, ...)
    local f = self.Opts and self.Opts[nom]
    if not f then return end
    local ok, err = pcall(f, self, ...)
    if not ok then ErrorNoHalt("[ArkErm] vague d101nj1 : " .. tostring(err) .. "\n") end
end

function ENT:ZoneSiPossible(p)
    for _, z in ipairs(self.Zones) do
        if z:Distance(p) <= self.Opts.zone_ecart then return end
    end
    self.Zones[#self.Zones + 1] = p
    self:Rappel("SurZone", p)
end

function ENT:Exploser()
    if self.Etat >= 3 then return end
    self.Etat = 3
    self.V = Vector(0, 0, 0)
    self:Rappel("SurExplosion", self:GetPos(), Angle(0, self:GetAngles().y, 0))
    local p = self:SolSous()
    if p then
        self:SetPos(p)
        self.Zones[#self.Zones + 1] = p
        self:Rappel("SurZone", p)
    end
    self.Etat = 4
    self:Rappel("SurFin")
end

function ENT:Think()
    if self.Etat >= 3 then return end
    local o = self.Opts or {}
    local t = CurTime()
    local dt = math.Clamp(t - self.Dernier, 0, 0.1)
    self.Dernier = t

    if self.Etat > 0 and t - self.Ne >= o.vie then self:Exploser() return end

    if self.Etat == 0 then
        if t - self.Ne >= o.delai_mouvement then

            local l = o.lanceur
            if IsValid(l) and self:Avant(l:WorldSpaceCenter()) then self:Exploser() return end

            local fwd = Angle(0, self:GetAngles().y, 0):Forward()
            local depart = (IsValid(l) and l:WorldSpaceCenter() or self:GetPos()) + fwd * o.avance_naissance
            local tr = util.TraceLine({ start = depart, endpos = depart - HAUT * o.sonde_sol, mask = MASQUE, filter = Decor })
            if tr.Hit then
                self:SetPos(tr.HitPos)
                self:Sol()
            else
                self.Etat = 2
            end
        end
    elseif self.Etat == 1 then
        self:SetPos(self:GetPos() + self.V * dt)
        if self:Avant() then self:Exploser() return end
        local p = self:SolSous()
        if p then
            self:SetPos(p)
            self:ZoneSiPossible(p)
        end
        if not self:SolBoite() then self.Etat = 2 end
    elseif self.Etat == 2 then
        self.V.z = self.V.z - o.gravite * dt
        local vmax = o.vitesse_air
        if self.V:LengthSqr() > vmax * vmax then self.V = self.V:GetNormalized() * vmax end
        self:SetPos(self:GetPos() + self.V * dt)
        if self:Avant() then self:Exploser() return end
        if self:SolBoite() then
            self:Rappel("SurAtterrissage", self:GetPos(), self:SurEau())
            self:Sol()
        end
    end
    self:NextThink(CurTime())
    return true
end

