-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/entities/ark_ermite_projectile.lua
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
ENT.PrintName = "Projectile Ermite"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

if CLIENT then
    function ENT:Draw() end
    return
end

ARK_ERMITE = ARK_ERMITE or {}
function ARK_ERMITE.Projectile(o)
    local e = ents.Create("ark_ermite_projectile")
    if not IsValid(e) then return nil end
    e:SetPos(o.pos)
    e:SetAngles(o.dir:Angle())
    e:SetOwner(o.lanceur)
    e.Opts = o
    e:Spawn()
    e:Activate()
    return e
end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    local o = self.Opts or {}
    self:SetMoveType(MOVETYPE_NONE)
    self.Vz = 0
    self.Dernier = CurTime()
    self.Depart = self:GetPos()
    self.Ne = CurTime()
    self.Fin = CurTime() + (o.duree or 5)
    self.Precedente = self:GetPos()
    self.Dir = (o.dir or self:GetForward()):GetNormalized()
    self.Tenu = o.tenu
    if o.son_boucle then
        self.Son = CreateSound(self, o.son_boucle)
        if self.Son then
            self.Son:SetSoundLevel(80)
            self.Son:Play()
            hook.Run("ArkErm_Son", self, o.son_boucle, "boucle")
        end
    end
    self:NextThink(CurTime())
end

function ENT:OnRemove()
    if self.Son then self.Son:Stop() self.Son = nil end
end

function ENT:Exploser(pos, normale, cible)
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    if self.Son then
        self.Son:FadeOut(o.fondu_son or 0.5)
        self.Son = nil
        hook.Run("ArkErm_Son", self, "projectile", "arret", o.fondu_son or 0.5)
    end
    if o.SurImpact then
        local ok, err = pcall(o.SurImpact, self, pos, normale, cible)
        if not ok then ErrorNoHalt("[ArkErm] projectile : " .. tostring(err) .. "\n") end
    end

    SafeRemoveEntityDelayed(self, 0.1)
end

function ENT:Lacher(dir, guidage)
    local o = self.Opts or {}
    self.Tenu = nil
    self.Dir = (dir or self.Dir):GetNormalized()
    self:SetAngles(self.Dir:Angle())
    o.guidage = guidage or o.guidage
    self.Ne, self.Dernier = CurTime(), CurTime()
    self.Fin = CurTime() + (o.duree or 5)
    self.Depart = self:GetPos()
    self.Precedente = self:GetPos()
end

function ENT:Think()
    if self.Fini then return end
    local o = self.Opts or {}
    if self.Tenu then
        local t = self.Tenu
        if not IsValid(t.ent) then self:Remove() return end
        self:SetPos(LocalToWorld(t.pos, angle_zero, t.ent:GetPos(), Angle(0, t.ent:EyeAngles().y, 0)))
        self.Dernier = CurTime()
        self:NextThink(CurTime())
        return true
    end
    local dt = math.Clamp(CurTime() - self.Dernier, 0, 0.1)
    self.Dernier = CurTime()
    local v = self.Dir * (o.vitesse or 1000)

    if o.gravite then self.Vz = self.Vz - (isnumber(o.gravite) and o.gravite or 600) * dt v.z = v.z + self.Vz end
    self:SetPos(self:GetPos() + v * dt)
    local pos = self:GetPos()
    local lanceur = o.lanceur

    local tr = util.TraceHull({
        start = self.Precedente, endpos = pos,
        mins = Vector(-1, -1, -1) * (o.rayon or 12), maxs = Vector(1, 1, 1) * (o.rayon or 12),
        filter = function(e)
            if e == self or e == lanceur then return false end
            if e:IsPlayer() then return e:Alive() end
            return e:IsWorld() or e:IsNPC() or e:IsNextBot() or IsValid(e:GetPhysicsObject())
        end,
        mask = MASK_SHOT_HULL,
    })
    if tr.Hit then
        self:Exploser(tr.HitPos, tr.HitNormal, IsValid(tr.Entity) and not tr.Entity:IsWorld() and tr.Entity or nil)
        return
    end
    self.Precedente = pos

    if o.proximite then
        for _, e in ipairs(ents.FindInSphere(pos, o.proximite)) do
            -- pas a travers un mur ni un plancher fin, et la detonation part du projectile : posee au
            -- centre de la cible, la zone de la technique voyait la cible de l'autre cote de la paroi
            if e ~= lanceur and ((e:IsPlayer() and e:Alive()) or e:IsNPC() or e:IsNextBot())
                and not util.TraceLine({ start = pos, endpos = e:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY }).Hit then
                self:Exploser(pos, -self.Dir, e)
                return
            end
        end
    end

    local g = o.guidage
    if g and IsValid(g.cible) then
        local age = CurTime() - self.Ne
        if age >= (g.debut or 0) and age <= (g.fin or 99) then
            local voulu = (g.cible:WorldSpaceCenter() - pos):GetNormalized()
            local maxRad = math.rad((g.rot or 180) * math.max(dt, 0.015))
            local cosA = math.Clamp(self.Dir:Dot(voulu), -1, 1)
            local ang = math.acos(cosA)
            if ang > 0.0001 then
                local t = math.min(1, maxRad / ang)
                self.Dir = (self.Dir * (1 - t) + voulu * t):GetNormalized()
                self:SetAngles(self.Dir:Angle())
            end
        end
    end

    if CurTime() > self.Fin or (o.portee and pos:Distance(self.Depart) > o.portee) then
        self:Exploser(pos, -self:GetForward(), nil)
        return
    end
    self:NextThink(CurTime())
    return true
end

