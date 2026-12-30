-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/entities/ark_ermite_d101nj2_onde.lua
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
ENT.PrintName = "Onde du chant (Ermite)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Fin")
    self:NetworkVar("Bool", 1, "Coupe")
end

if CLIENT then
    function ENT:Draw() end

    function ENT:Repere()
        local a = self:GetAngles()
        return self:GetPos() + a:Forward() * ((ARK_ERMITE and ARK_ERMITE.D101NJ2_ONDE_AVANCE) or 0), a
    end

    function ENT:Eteindre()
        if self.Eteinte then return end
        self.Eteinte = true
        if self.Fx and self.Fx:IsValid() then self.Fx:StopEmission() end
    end

    function ENT:Couper()
        self.Eteinte = true
        if self.Fx and self.Fx:IsValid() then self.Fx:StopEmissionAndDestroyImmediately() end
        self.Fx = false
    end

    function ENT:Think()
        if self:GetCoupe() then self:Couper() return end
        if self:GetFin() then self:Eteindre() return end
        if self:IsDormant() then return end
        local E = ARK_ERMITE
        local FX = E and E.D101NJ2_FX
        if not FX then return end
        local pos, a = self:Repere()
        if self.Fx == nil then
            local p = CreateParticleSystemNoEntity(FX.chant_boucle, pos, a)
            if p and p:IsValid() then
                p:SetControlPoint(1, Vector(1, 0, 0))
                if E.SuiviCamera then E.SuiviCamera(p) end
                self.Fx = p
            else
                self.Fx = false
            end
        elseif self.Fx and self.Fx:IsValid() then
            self.Fx:SetControlPoint(0, pos)
            self.Fx:SetControlPointOrientation(0, a:Forward(), a:Right(), a:Up())
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        if self:GetFin() and not self:GetCoupe() then self:Eteindre() return end
        self.Eteinte = true
        if self.Fx and self.Fx:IsValid() then self.Fx:StopEmissionAndDestroyImmediately() end
    end
    return
end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    local o = self.Opts or {}
    self.Opts = o
    self.V = (o.dir or self:GetForward()):GetNormalized() * (o.vitesse or 525)
    self.Ne = CurTime()
    self.Dernier = CurTime()
    self.Touches = {}
    self:NextThink(CurTime())
end

function ENT:Terminer(raison, coupe)
    if self.Fini then return end
    self.Fini = true
    if coupe then self:SetCoupe(true) else self:SetFin(true) end
    local o = self.Opts
    if o.SurFin then
        local ok, err = pcall(o.SurFin, self, raison)
        if not ok then ErrorNoHalt("[ArkErm] onde d101nj2 : " .. tostring(err) .. "\n") end
    end

    SafeRemoveEntityDelayed(self, coupe and 0.6 or (o.fin or 1))
end

local function Vivant(e)
    if not IsValid(e) then return false end
    if e:IsPlayer() then return e:Alive() end
    return e:Health() > 0
end

function ENT:Think()
    if self.Fini then return end
    local o = self.Opts
    local t = CurTime()
    local dt = math.Clamp(t - self.Dernier, 0, 0.1)
    self.Dernier = t
    local pos = self:GetPos()

    local vit = o.vitesse or 525
    if Vivant(o.cible) and (o.guidage or 0) > 0 then
        local vers = o.cible:WorldSpaceCenter() - pos
        if vers:LengthSqr() > 1 then
            self.V = self.V + vers:GetNormalized() * o.guidage * dt
            self.V = self.V:GetNormalized() * vit
        end
    end
    local suivant = pos + self.V * dt
    local tr = util.TraceLine({ start = pos, endpos = suivant, filter = { self, o.lanceur }, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then
        self:SetPos(tr.HitPos)
        self:Terminer("decor")
        return
    end
    self:SetPos(suivant)
    self:SetAngles(self.V:Angle())

    if o.Cibles and o.SurTouche then
        local touche = false
        for _, e in ipairs(o.Cibles(suivant, o.rayon or 150)) do
            if not self.Touches[e] then
                self.Touches[e] = true
                local ok, res = pcall(o.SurTouche, self, e)
                if not ok then ErrorNoHalt("[ArkErm] onde d101nj2 : " .. tostring(res) .. "\n")
                elseif res then touche = true end
            end
        end
        if touche then self:Terminer("cible", true) return end
    end
    if t - self.Ne >= (o.vie or 5) then self:Terminer("vie") return end
    self:NextThink(t)
    return true
end

