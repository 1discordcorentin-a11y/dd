-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_taiyogan_soleil/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- Soleil du Taiyogan (client) : une sphere de plasma qui bout, sa couronne de flammes qui tourne, un halo
-- dore, une lumiere ; en vol, une trainee ; a l'impact, l'eclat (flash, onde, flammes). Aucune allocation au dessin.
include("shared.lua")

local function Mat(n) local m = Material("slayn/arkaia/arkaia_soleil/arkaia_soleil_" .. n) return (m and not m:IsError()) and m or nil end
local M = {}
local function Charger()
    M.plasma, M.couronne, M.halo, M.eclat, M.anneau = Mat("plasma"), Mat("couronne"), Mat("halo"), Mat("eclat"), Mat("anneau")
    M.douce = CreateMaterial("ArkTaiyoSoleilDouce", "UnlitGeneric", { ["$basetexture"] = "particle/particle_glow_04",
        ["$translucent"] = "1", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    M.halo = M.halo or M.douce
end
Charger()

local cA = Color(255, 255, 255)
local function C(k, r, g, b) cA.r, cA.g, cA.b, cA.a = r * k, g * k, b * k, 255 return cA end
local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local vT, vN = Vector(), Vector()

function ENT:Initialize()
    self.Trace = {}
    for i = 1, 10 do self.Trace[i] = Vector() end
    self.iT, self.prochaineTrace = 0, 0
    self:SetRenderBounds(Vector(-80, -80, -80), Vector(80, 80, 80))
end

function ENT:Draw() end

function ENT:DrawTranslucent()
    local t = CurTime()
    local p = self:GetPos()
    local ex = self:GetExplose()
    local naissance = Lisse((t - self:GetNe()) / 0.45)
    if ex > 0 then
        -- l'eclat
        local k = math.Clamp((t - ex) / 0.7, 0, 1)
        local f = (1 - k) ^ 1.5
        render.SetMaterial(M.halo)
        render.DrawSprite(p, 120 + 320 * Lisse(k * 1.6), 120 + 320 * Lisse(k * 1.6), C(f, 255, 190, 90))
        render.DrawSprite(p, 90 * (1 - k), 90 * (1 - k), C(f, 255, 250, 235))
        if M.eclat then
            render.SetMaterial(M.eclat)
            local s = 140 + 220 * k
            render.DrawSprite(p, s, s, C(f, 255, 240, 200))
        end
        if M.anneau then
            vN:Set(EyePos()) vN:Sub(p) vN:Normalize()
            render.SetMaterial(M.anneau)
            local s = 40 + 300 * Lisse(k)
            render.DrawQuadEasy(p, vN, s, s, C(f, 255, 170, 70), t * 30)
        end
        return
    end
    local s = 9 * naissance          -- rayon visuel du soleil (u)
    local res = 1 + 0.06 * math.sin(t * 9 + self:EntIndex())
    -- la trainee en vol
    if self:GetLance() then
        if t > self.prochaineTrace then
            self.prochaineTrace = t + 0.02
            self.iT = self.iT % #self.Trace + 1
            self.Trace[self.iT]:Set(p)
        end
        render.SetMaterial(M.halo)
        for i = 1, #self.Trace do
            local q = self.Trace[i]
            if q.x ~= 0 or q.y ~= 0 then
                local age = (self.iT - i) % #self.Trace
                local k = 1 - age / #self.Trace
                render.DrawSprite(q, 22 * k, 22 * k, C(0.5 * k, 255, 150, 60))
            end
        end
    end
    -- halo
    render.SetMaterial(M.halo)
    render.DrawSprite(p, 70 * s / 7 * res, 70 * s / 7 * res, C(0.55, 255, 170, 70))
    -- la sphere : plasma qui bout (le materiau defile)
    if M.plasma and s > 0.1 then
        self:SetModelScale(s / 6, 0)   -- sphere025x025 : ~12 u de diametre a l'echelle 1
        render.MaterialOverride(M.plasma)
        render.SuppressEngineLighting(true)
        self:DrawModel()
        render.SuppressEngineLighting(false)
        render.MaterialOverride()
    end
    -- couronne de flammes, face a la camera, qui tourne
    if M.couronne then
        vN:Set(EyePos()) vN:Sub(p) vN:Normalize()
        render.SetMaterial(M.couronne)
        local c = s * 4.2 * res
        render.DrawQuadEasy(p, vN, c, c, C(0.9, 255, 190, 90), t * 40 + self:EntIndex() * 30)
        render.DrawQuadEasy(p, vN, c * 1.15, c * 1.15, C(0.45, 255, 140, 50), -t * 25)
    end
    if M.eclat then
        render.SetMaterial(M.eclat)
        render.DrawSprite(p, s * 3.2, s * 3.2, C(0.6, 255, 245, 210))
    end
end

function ENT:Think()
    local dl = DynamicLight(self:EntIndex())
    if dl then
        local ex = self:GetExplose()
        local k = ex > 0 and (1 - math.Clamp((CurTime() - ex) / 0.7, 0, 1)) * 3 or 0.9
        dl.pos = self:GetPos()
        dl.r, dl.g, dl.b = 255, 170, 70
        dl.brightness = k
        dl.size = ex > 0 and 420 or 150
        dl.decay = 1200
        dl.dietime = CurTime() + 0.1
    end
end

