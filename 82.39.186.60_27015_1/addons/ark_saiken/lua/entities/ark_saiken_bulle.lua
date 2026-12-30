-- oink.industries
-- lua source: addons/ark_saiken/lua/entities/ark_saiken_bulle.lua
-- ark_saiken_bulle (25/11/2026) : une grosse bulle de savon pleine d'acide (rang D « Bulles explosives », choisi par Toshi : « je prends tous les favoris »)
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Saiken : bulle"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Rayon")
    self:NetworkVar("Int", 0, "Graine")
    self:NetworkVar("Entity", 0, "Lanceur")
end
function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:DrawShadow(false)
end

if SERVER then
    local DUREE, VMAX = 4.6, 520
    function ENT:Think()
        local S = ARK_SAIKEN and ARK_SAIKEN.BULLES
        if not S then self:Remove() return end
        local t = CurTime() - self:GetT0()
        local dt = math.Clamp(CurTime() - (self.Der or CurTime()), 0.001, 0.05)
        self.Der = CurTime()
        local p = self:GetPos()
        self.Vel = self.Vel or Vector()
        local c = self.Cible
        if IsValid(c) and c:IsPlayer() and not c:Alive() then c = nil end
        if t > 0.75 then
            local but = IsValid(c) and c:WorldSpaceCenter() or (p + (self.Dir or Vector(1, 0, 0)) * 400)
            local d = but - p
            local l = d:Length()
            d:Normalize()
            local v = math.min(150 + 420 * math.max(t - 0.75, 0) ^ 1.2, VMAX)
            -- elles ondulent en suivant (comme dans Storm)
            local g = self:GetGraine()
            local cote = Vector(d.y, -d.x, 0)
            local o = cote * math.sin(t * 4.2 + g) * 150 + Vector(0, 0, 1) * math.cos(t * 3.4 + g * 2) * 95
            local veut = d * v + o * math.Clamp(l / 260, 0.1, 1)
            self.Vel = self.Vel + (veut - self.Vel) * math.min(dt * 5.2, 1)
        else
            self.Vel = self.Vel * (1 - math.min(dt * 2.4, 1)) + Vector(0, 0, 26) * dt
        end
        local n = p + self.Vel * dt
        local R = self:GetRayon()
        local tr = util.TraceHull({ start = p, endpos = n, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit and t > 0.4 then S.Eclater(self, tr.HitPos + tr.HitNormal * 8) return true end
        self:SetPos(n)
        if t > 0.5 then
            for _, b in ipairs(ents.FindInSphere(n, R + 14)) do
                if S.Valide(self:GetLanceur(), b) then S.Eclater(self, n) return true end   -- Arkaia : cibles du serveur
            end
        end
        if t > DUREE then S.Eclater(self, n) return true end
        self:NextThink(CurTime())
        return true
    end
    return
end

function ENT:Draw() end
function ENT:Think()
    self:SetRenderBounds(Vector(-90, -90, -90), Vector(90, 90, 90))
    local ft = FrameTime()
    local p = self:GetPos()
    self.Li = self.Li and (self.Li + (p - self.Li) * math.min(ft * 22, 1)) or p
    self.Vi = self.Vi or Vector()
    if self.Ap then self.Vi = self.Vi + (((self.Li - self.Ap) / math.max(ft, 0.001)) - self.Vi) * math.min(ft * 8, 1) end
    self.Ap = Vector(self.Li)
    self:SetNextClientThink(CurTime())
    return true
end
function ENT:DrawTranslucent()
    local S = ARK_SAIKEN and ARK_SAIKEN.BULLES
    if S and S.Dessiner then S.Dessiner(self, CurTime() - self:GetT0(), EyePos()) end
end

