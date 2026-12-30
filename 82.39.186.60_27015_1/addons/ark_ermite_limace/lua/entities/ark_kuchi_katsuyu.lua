-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/entities/ark_kuchi_katsuyu.lua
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
ENT.PrintName = "Katsuyu (Kuchi)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true
ENT.MODELE = "models/slayn/arkaia/arkaia_kuchi/katsuyu_modele/katsuyu.mdl"
ENT.SEQ = "invocation"
ENT.IMAGES = 50

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")
end

function ENT:Image()
    return (CurTime() - self:GetDebut()) * 30
end

if CLIENT then
    local V = Vector()
    local UN = Vector(1, 1, 1)

    local cvEch = CreateClientConVar("ark_kuchi_katsuyu_echelles", "1", false, false)
    function ENT:Initialize()
        self.Os = {}
    end

    function ENT:Echelles(img)
        local T = ARK_KUCHI_KATSUYU_ECH and ARK_KUCHI_KATSUYU_ECH[self.SEQ]
        if not T then return end
        if not cvEch:GetBool() then
            for nom in pairs(T.os) do
                local b = self.Os[nom]
                if b == nil then b = self:LookupBone(nom) or -1 self.Os[nom] = b end
                if b >= 0 then self:ManipulateBoneScale(b, UN) end
            end
            return
        end
        local n = T.images
        local f = math.Clamp(img, 0, n - 1)
        local i0 = math.floor(f)
        local i1 = math.min(i0 + 1, n - 1)
        local a = f - i0
        for nom, ks in pairs(T.os) do
            local b = self.Os[nom]
            if b == nil then b = self:LookupBone(nom) or -1 self.Os[nom] = b end
            if b >= 0 then
                local k0, k1 = ks[i0 + 1], ks[i1 + 1]
                V:SetUnpacked(k0[1] + (k1[1] - k0[1]) * a, k0[2] + (k1[2] - k0[2]) * a, k0[3] + (k1[3] - k0[3]) * a)
                self:ManipulateBoneScale(b, V)
            end
        end
    end

    function ENT:Draw()
        if self:GetDebut() <= 0 then return end
        local img = self:Image()

        if img < (self.VISIBLE or 14) then return end
        local id = self:LookupSequence(self.SEQ)
        if id and id >= 0 then
            if self:GetSequence() ~= id then self:ResetSequence(id) end
            self:SetCycle(math.Clamp(img / (self.IMAGES - 1), 0, 1))
        end
        self:Echelles(img)
        self:InvalidateBoneCache()
        self:DrawModel()
    end

    function ENT:Think()
        if self:GetDebut() > 0 then
            local vis = self:Image() >= 14
            if self.Ombre ~= vis then self.Ombre = vis self:DrawShadow(vis) end
        end
        self:SetNextClientThink(CurTime())
        return true
    end
    return
end

function ENT:Initialize()
    self:SetModel(util.IsValidModel(self.MODELE) and self.MODELE or "models/hunter/plates/plate.mdl")
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    self:DrawShadow(false)
    local id = self:LookupSequence(self.SEQ)
    if id and id >= 0 then self:ResetSequence(id) self:SetCycle(0) self:SetPlaybackRate(1) end
    self:SetDebut(CurTime())
    self.Dernier = CurTime()
    self.Vivante = true
    self:NextThink(CurTime())
end

function ENT:Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 30), endpos = pos - Vector(0, 0, 80), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

function ENT:Think()
    local o = self.Opts or {}
    local cfg = o.cfg or {}
    local t = CurTime()
    local dt = math.Clamp(t - self.Dernier, 0, 0.1)
    self.Dernier = t
    local img = self:Image()

    if img >= (cfg.img_visible or 11) and not self.Solide then
        self.Solide = true
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-25, -22, 0), Vector(70, 22, 85))
    end
    local v = 0
    if img < 2 then v = cfg.arrow or 136
    elseif img < 30 then
        v = cfg.crawler or 13.6

        local but = IsValid(o.cible) and o.cible:GetPos() or o.point
        if but then
            local d = but - self:GetPos()
            d.z = 0
            if d:LengthSqr() > 100 then
                local y = self:GetAngles().y
                local voulu = d:Angle().y
                self:SetAngles(Angle(0, y + math.Clamp(math.AngleDifference(voulu, y), -720 * dt, 720 * dt), 0))
            end
        end
    end
    if v > 0 then
        local np = self:GetPos() + self:GetForward() * v * dt
        local mur = util.TraceLine({ start = self:GetPos() + Vector(0, 0, 10), endpos = np + Vector(0, 0, 10), mask = MASK_SOLID_BRUSHONLY })
        if not mur.Hit then self:SetPos(self:Sol(np)) end
    end
    self:NextThink(t)
    return true
end

function ENT:OnTakeDamage(di)
    local o = self.Opts or {}
    local c = o.ctx
    if not c or not IsValid(c.ply) then return end
    local att = di:GetAttacker()
    if att == c.ply or (IsValid(att) and att:GetOwner() == c.ply) then return end
    if c:Actif() and c.def.Tuee then c.def.Tuee(c) end
end

