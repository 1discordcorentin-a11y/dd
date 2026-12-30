-- oink.industries
-- lua source: addons/ark_minato/lua/entities/ark_minato_kunai.lua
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
ENT.PrintName = "Kunai Hiraishin"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Plante")
end

if CLIENT then
    function ENT:Draw()

        local K = ARK_MINATO and ARK_MINATO.KUNAI_HIRAI
        if K and K.Dessiner and self:GetModel() == K.modele then K.Dessiner(self) return end
        self:DrawModel()
    end
    return
end

function ARK_MINATO.Kunai(o)
    local e = ents.Create("ark_minato_kunai")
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
    self:SetModel((self.Opts and self.Opts.modele) or ARK_MINATO.KUNAI_MODELE)
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    local o = self.Opts or {}

    if o.echelle == nil then o.echelle = ARK_MINATO.ECHELLE_CORPS or 1 end
    if o.echelle and o.echelle ~= 1 then self:SetModelScale(o.echelle, 0) end

    if o.invisible then self:SetNoDraw(true) end
    self.Dir = (o.dir or self:GetForward()):GetNormalized()
    self.Depart = self:GetPos()
    self.Precedente = self:GetPos()
    self.Dernier = CurTime()
    self.Ne = CurTime()
    self.FinVie = CurTime() + (o.vie or 20)
    self:NextThink(CurTime())
end

function ENT:Retirer(d)
    SafeRemoveEntityDelayed(self, (d or 0) + ARK_MINATO.RetardClient())
end

function ENT:Planter(pos, normale, dir)
    if self:GetPlante() then return end
    dir = (dir or self.Dir):GetNormalized()
    self:SetPlante(true)
    self.Normale = normale
    self.PointImpact = pos
    self:SetAngles(dir:Angle())

    local K = ARK_MINATO.KUNAI_HIRAI
    if K and K.Recul and self:GetModel() == K.modele then self:SetPos(pos - dir * K.Recul(5))
    else self:SetPos(pos - dir * (13.9 * ((self.Opts and self.Opts.echelle) or 1) - 5)) end
    local o = self.Opts or {}
    if o.SurPlante then
        local ok, err = pcall(o.SurPlante, self, pos, normale)
        if not ok then ErrorNoHalt("[ArkMin] kunai : " .. tostring(err) .. "\n") end
    end
end

function ENT:Arreter(pos, normale, cible, fn)
    if self:GetPlante() then return end
    self:SetPlante(true)
    self:SetPos(pos - self.Dir * 6)
    self.PointImpact, self.Normale = pos, normale
    local ok, err = pcall(fn, self, pos, normale, cible)
    if not ok then ErrorNoHalt("[ArkMin] kunai : " .. tostring(err) .. "\n") end
end

function ENT:Tomber(depuis)
    local tr = util.TraceLine({ start = depuis, endpos = depuis - Vector(0, 0, 2000), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit or tr.StartSolid then self:Remove() return end
    local d = Vector(self.Dir.x, self.Dir.y, 0)
    if d:LengthSqr() < 0.01 then d = Vector(1, 0, 0) end
    d:Normalize()

    self:Planter(tr.HitPos, tr.HitNormal, (d * 0.35 - Vector(0, 0, 1)):GetNormalized())
end

function ENT:Think()
    if self:GetPlante() then
        if CurTime() > self.FinVie then self:Remove() return end
        self:NextThink(CurTime() + 0.25)
        return true
    end
    local o = self.Opts or {}

    local s = o.suivre
    if s then
        local chef = s.chef
        if not IsValid(chef) or (chef:GetPlante() and not s.garder) then self:Remove() return end
        local sx, syz = s.echelle(CurTime() - (self.Ne or CurTime()))
        local a = chef:GetAngles()
        local k = 0.525 * (ARK_MINATO.ECHELLE_CORPS or 1)
        self:SetPos(chef:GetPos() + a:Forward() * (s.x * sx * k) + a:Right() * (s.y * syz * k) + a:Up() * (s.z * syz * k))
        self:SetAngles(a)
        self:NextThink(CurTime())
        return true
    end
    local dt = math.Clamp(CurTime() - self.Dernier, 0, 0.1)
    self.Dernier = CurTime()

    local g = o.guidage
    if g and IsValid(g.cible) and CurTime() - (self.Ne or 0) <= (g.fin or 0.7) then

        local voulu = (g.cible:WorldSpaceCenter() + (g.decalage or vector_origin) - self:GetPos()):GetNormalized()
        local maxRad = math.rad((g.rot or 720) * math.max(dt, 0.015))
        local ang = math.acos(math.Clamp(self.Dir:Dot(voulu), -1, 1))
        if ang > 0.0001 then
            local k = math.min(1, maxRad / ang)
            self.Dir = (self.Dir * (1 - k) + voulu * k):GetNormalized()
            self:SetAngles(self.Dir:Angle())
        end
    end

    if o.gravite and o.gravite > 0 then
        local vel = self.Dir * (o.vitesse or 2100)
        vel.z = vel.z - o.gravite * dt
        o.vitesse = vel:Length()
        self.Dir = vel:GetNormalized()
        self:SetAngles(self.Dir:Angle())
    end
    local pos = self:GetPos() + self.Dir * (o.vitesse or 2100) * dt
    self:SetPos(pos)
    local lanceur = o.lanceur

    local tr = util.TraceLine({ start = self.Precedente, endpos = pos, mask = MASK_SOLID,
        filter = function(e)
            if e == self or e == lanceur then return false end
            if e:IsPlayer() or e:IsNPC() or e:IsNextBot() or e:GetClass() == "ark_minato_kunai" then return false end
            return true
        end })
    local trp = util.TraceHull({
        start = self.Precedente, endpos = pos,
        mins = Vector(-1, -1, -1) * (o.rayon_perso or 18), maxs = Vector(1, 1, 1) * (o.rayon_perso or 18),
        filter = function(e)
            if e == self or e == lanceur then return false end
            return (e:IsPlayer() and e:Alive()) or e:IsNPC() or e:IsNextBot()
        end,
        mask = MASK_SHOT_HULL, ignoreworld = true,
    })
    if trp.Hit and (not tr.Hit or trp.Fraction < tr.Fraction) then
        if o.SurCible then
            self:Arreter(trp.HitPos, -self.Dir, trp.Entity, o.SurCible)
        else
            self:Tomber(trp.HitPos)
        end
        return
    end
    if tr.Hit then
        if tr.HitSky then self:Remove() return end
        self:Planter(tr.HitPos, tr.HitNormal, self.Dir)
        return
    end
    self.Precedente = pos
    if pos:Distance(self.Depart) > (o.portee or 4000) then
        if o.SurFin then self:Arreter(pos, nil, nil, o.SurFin) else self:Tomber(pos) end
        return
    end
    self:NextThink(CurTime())
    return true
end

