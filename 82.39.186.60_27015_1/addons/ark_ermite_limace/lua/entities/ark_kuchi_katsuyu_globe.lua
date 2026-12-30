-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/entities/ark_kuchi_katsuyu_globe.lua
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
ENT.PrintName = "Globe d'acide (Katsuyu)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

if CLIENT then

    local OMBRE, ECH = "arkaia_kuchi_katsuyu_acide_ombre", 45.48 / 49.85
    local CP1 = Vector(ECH, 0, 0)
    function ENT:Draw() end
    function ENT:Think()
        local pos = self:GetPos()
        local tr = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then
            if not (self.Ombre and self.Ombre:IsValid()) then
                self.Ombre = CreateParticleSystemNoEntity(OMBRE, tr.HitPos + Vector(0, 0, 1), angle_zero)
                if self.Ombre and self.Ombre:IsValid() then self.Ombre:SetControlPoint(1, CP1) end
            end
            if self.Ombre and self.Ombre:IsValid() then self.Ombre:SetControlPoint(0, tr.HitPos + Vector(0, 0, 1)) end
        end
        self:SetNextClientThink(CurTime())
        return true
    end
    function ENT:OnRemove()
        if self.Ombre and self.Ombre:IsValid() then self.Ombre:StopEmissionAndDestroyImmediately() end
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
    self.Dir = (o.dir or self:GetForward()):GetNormalized()
    self.Vz = 0
    self.Ne = CurTime()
    self.Dernier = CurTime()
    self.Precedente = self:GetPos()
    self.Phase = "vol"
    self:NextThink(CurTime())
end

function ENT:Finir()
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    local c = o.ctx
    if c and self.ArkFx then c:FxStop(self.ArkFx, true) end
    SafeRemoveEntityDelayed(self, 0.1)
end

local function Perso(e)
    return IsValid(e) and ((e:IsPlayer() and e:Alive()) or e:IsNPC() or e:IsNextBot())
end

function ENT:Think()
    if self.Fini then return end
    local o = self.Opts or {}
    local cfg = o.cfg or {}
    local c = o.ctx
    local t = CurTime()
    local dt = math.Clamp(t - self.Dernier, 0, 0.1)
    self.Dernier = t
    local img = (t - self.Ne) * 30
    local vit
    if self.Phase == "retombee" then
        vit = cfg.retombee or 409
    else
        local vs = cfg.vitesses or { 614, 587, 546 }
        vit = (img < 3 and vs[1] or (img < 6 and vs[2] or vs[3])) * (cfg.vitesse_mult_globes or 1)

        if img >= 6 and IsValid(o.cible) and (cfg.induction_vol or 0) > 0 then
            local voulu = (o.cible:WorldSpaceCenter() - self:GetPos()):GetNormalized()
            if math.deg(math.acos(math.Clamp(self.Dir:Dot(voulu), -1, 1))) <= (cfg.cone_vol or 90) then
                local k = 1 - (1 - cfg.induction_vol) ^ (dt * 30)
                self.Dir = (self.Dir + (voulu - self.Dir) * k):GetNormalized()

                self.Vz = self.Vz * (1 - k)
            end
        end
        if img < 6 then
            local but = IsValid(o.cible) and o.cible:WorldSpaceCenter() or o.point
            if but then
                local voulu = (but - self:GetPos()):GetNormalized()
                local cone = img < 3 and (cfg.cone_guidage or 75) or 180
                if math.deg(math.acos(math.Clamp(self.Dir:Dot(voulu), -1, 1))) <= cone then
                    local k = 1 - (1 - (cfg.induction or 0.1)) ^ (dt * 30)
                    self.Dir = (self.Dir + (voulu - self.Dir) * k):GetNormalized()
                end
            end
        end
    end
    self.Vz = self.Vz - (cfg.gravite or 409) * dt
    local v = self.Dir * vit + Vector(0, 0, self.Vz)
    local pos = self:GetPos() + v * dt
    self:SetPos(pos)
    self:SetAngles(v:Angle())
    local lanceur = c and c.ply
    local rayon = cfg.rayon or 36
    local retombee = self.Phase == "retombee"

    local trm = util.TraceLine({ start = self.Precedente, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
    if trm.Hit then
        if trm.HitNormal.z >= 0.6 and c and c.def.Sol then
            pcall(c.def.Sol, c, self, trm.HitPos, trm.HitNormal)
        end
        self:Finir()
        return
    end
    if not retombee then
        -- bornes et filtre construits une fois par globe (P-L04) : plus de Vector ni de fonction par tick
        if not self.TraceVol then
            self.TraceVol = {
                mins = Vector(-rayon, -rayon, -rayon), maxs = Vector(rayon, rayon, rayon), mask = MASK_SHOT_HULL,
                filter = function(e)
                    if e == self or e == lanceur or e == o.katsuyu then return false end
                    if e:GetClass() == "ark_kuchi_katsuyu_globe" or e:GetClass() == "ark_kuchi_katsuyu" then return false end
                    return Perso(e)
                end,
            }
        end
        local q = self.TraceVol
        q.start, q.endpos = self.Precedente, pos
        local tr = util.TraceHull(q)
        if tr.Hit and Perso(tr.Entity) then
            if c and c.def.Touche then pcall(c.def.Touche, c, self, tr.Entity, tr.Entity:WorldSpaceCenter()) end
            self.Phase = "retombee"
            self.Vz = math.min(self.Vz, 0)

            if self.Dir.z > 0 then self.Dir = Vector(self.Dir.x, self.Dir.y, 0):GetNormalized() end
        end
    end
    self.Precedente = pos
    if t - self.Ne > (cfg.globe_vie or 1) then self:Finir() return end
    self:NextThink(t)
    return true
end

