-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/entities/ark_kuchi_kabuto_grand_serpent.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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
ENT.PrintName = "Grand serpent (Kabuto ermite)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = false
ENT.MODELE = "models/slayn/arkaia/arkaia_kuchi/kabuto_grand_serpent/grand_serpent.mdl"
ENT.IMAGES = { morsure_g = 41, morsure_d = 42 }

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "SolZ")
    self:NetworkVar("String", 0, "Seq")
end

function ENT:Image()
    return (CurTime() - self:GetDebut()) * 30
end

function ENT:Tete(img)
    local T = ARK_KUCHI_KGS_TETE and ARK_KUCHI_KGS_TETE[self:GetSeq()]
    if not T then return nil end
    local n = #T
    local f = math.Clamp(img, 0, n - 1)
    local i0 = math.floor(f)
    local i1 = math.min(i0 + 1, n - 1)
    local a = f - i0
    local p0, p1 = T[i0 + 1], T[i1 + 1]
    local l = Vector(p0[1] + (p1[1] - p0[1]) * a, p0[2] + (p1[2] - p0[2]) * a, p0[3] + (p1[3] - p0[3]) * a)
    return self:LocalToWorld(l), l
end

if CLIENT then
    local V = Vector()
    local LUM = Vector()

    function ENT:Initialize()
        self.Os = {}
        self:SetRenderBounds(Vector(-1300, -1300, -1300), Vector(1300, 1300, 600))
    end

    function ENT:Echelles(img)
        local T = ARK_KUCHI_KGS_ECH and ARK_KUCHI_KGS_ECH[self:GetSeq()]
        if not T then return end
        local n = T.images
        local f = math.Clamp(img, 0, n - 1)
        local i0 = math.floor(f)
        local i1 = math.min(i0 + 1, n - 1)
        local a = f - i0
        for nom, ks in pairs(T.os) do
            local b = self.Os[nom]
            if b == nil then b = self:LookupBone(nom) or -1 self.Os[nom] = b end
            if b >= 0 then
                local k0 = ks[math.min(i0 + 1, #ks)]
                local k1 = ks[math.min(i1 + 1, #ks)]
                V:SetUnpacked(k0[1] + (k1[1] - k0[1]) * a, k0[2] + (k1[2] - k0[2]) * a, k0[3] + (k1[3] - k0[3]) * a)
                self:ManipulateBoneScale(b, V)
            end
        end
    end

    function ENT:Draw()
        if self:GetDebut() <= 0 then return end
        local img = self:Image()
        local seq = self:GetSeq()
        local n = self.IMAGES[seq] or 42

        if img > n - 10 then return end
        if self.ArkSeqNom ~= seq then self.ArkSeqNom, self.ArkSeqId = seq, self:LookupSequence(seq) end
        local id = self.ArkSeqId
        if id and id >= 0 then
            if self:GetSequence() ~= id then self:ResetSequence(id) end
            self:SetCycle(math.Clamp(img / (n - 1), 0, 1))
        end
        self:Echelles(img)
        self:InvalidateBoneCache()

        LUM:Set(self:GetPos())
        LUM.z = LUM.z + 48
        render.SetLightingOrigin(LUM)
        self:DrawModel()
    end
    return
end

local VEC_PIED = Vector(0, 0, 30)
local TOLERANCE_Z = 36   -- la hauteur d'un corps : le cou mord du pied a la tete

function ARK_KUCHI.GrandSerpent(pos, yaw, o)
    local e = ents.Create("ark_kuchi_kabuto_grand_serpent")
    if not IsValid(e) then return end
    e:SetPos(pos)
    e:SetAngles(Angle(0, yaw, 0))
    e.Opts = o
    e:SetSeq(o.seq)
    e:SetSolZ(pos.z)
    e:Spawn()
    e:Activate()
    return e
end

function ENT:Initialize()

    self:SetModel(self.MODELE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:DrawShadow(false)
    local o = self.Opts or {}
    local id = self:LookupSequence(o.seq or "")
    if id and id >= 0 then self:ResetSequence(id) self:SetCycle(0) self:SetPlaybackRate(0) end
    self:SetDebut(CurTime())
    self.Mordus = {}
    local n = self.IMAGES[o.seq] or 42
    SafeRemoveEntityDelayed(self, (n - 1) / 30 + 0.1)
    self:NextThink(CurTime())
end

function ENT:Think()
    local o = self.Opts or {}
    local t = CurTime()
    -- le lanceur mort ou parti : ses serpents disparaissent avec lui
    local c0 = o.ctx
    if c0 and (not IsValid(c0.ply) or not c0.ply:Alive()) then self:Remove() return end
    -- MORSURE SUR TOUT LE COU (02/11/2026) : chaque cible a portee du segment qui va du pied du
    -- serpent jusqu'a `allonge` au-dela de sa tete est mordue, une fois par serpent. Avant : une
    -- boule autour de la tete et une seule cible par serpent (« trop pres ca touche pas »).
    if o.rayon then
        local c = o.ctx
        local img = self:Image()
        local p, l = self:Tete(img)

        if p and l.z > -10 and c and IsValid(c.ply) then
            self.Mordus = self.Mordus or {}
            local base = self:GetPos() + VEC_PIED
            local axe = p - base
            local long = axe:Length()
            if long > 1 then
                axe:Mul(1 / long)
                local bout = long + (o.allonge or 0)
                for _, e in ipairs(c:Cibles(base + axe * (bout * 0.5), bout * 0.5 + o.rayon, o.filtre)) do
                    if not self.Mordus[e] then
                        local v = e:WorldSpaceCenter() - base
                        local k = math.Clamp(v:Dot(axe), 0, bout)
                        local d = v - axe * k
                        local dz = math.max(0, math.abs(d.z) - TOLERANCE_Z)
                        if d.x * d.x + d.y * d.y + dz * dz <= o.rayon * o.rayon then
                            self.Mordus[e] = true
                            if o.SurMorsure then o.SurMorsure(self, e, base + axe * k) end
                        end
                    end
                end
            end
        end
    end
    self:NextThink(t)
    return true
end

