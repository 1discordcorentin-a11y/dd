-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_katon_tourbillon/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- Tourbillon de feu (client) : une colonne de flammes qui tourne et monte en s'evasant (tornade de feu), une
-- spirale embrasee posee sur le relief, des braises qui s'enroulent, de la fumee au sommet, une lumiere au centre.
-- Les flammes de la colonne sont dessinees a la main (positions calculees sur l'helice a chaque image) : la rotation
-- reste fluide sans des milliers de particules.
include("shared.lua")

local R = ARK_KATON_RYU
local TEX = "slayn/arkaia/arkaia_katon_ryu/"
local function Additif(nom, tex)
    return CreateMaterial("ArkRyu_" .. nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$additive"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
end
local FLAMMES = { Additif("Flamme1", TEX .. "fx_flamme1"), Additif("Flamme2", TEX .. "fx_flamme2"),
    Additif("Flamme3", TEX .. "fx_flamme3"), Additif("Flamme4", TEX .. "fx_flamme4") }
local SPIRALE = Additif("Spirale", TEX .. "fx_spirale")
local LUEUR = Additif("Lueur", TEX .. "fx_lueur")
local FUMEE = CreateMaterial("ArkRyu_Fumee1", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_fumee1",
    ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
local ETINCELLE = Material("effects/spark")

local rand, sin, cos, Clamp = math.Rand, math.sin, math.cos, math.Clamp
local NB = 110          -- flammes de la colonne

function ENT:Initialize()
    self.Flammes = {}
    for i = 1, NB do
        self.Flammes[i] = { a = rand(0, 6.2832), h = rand(0, 1), v = rand(0.28, 0.5), m = math.random(4),
            t = rand(0.8, 1.25), r = rand(0.85, 1.12) }
    end
    self.Acc = {}
end

local function Debit(self, nom, parSec, dt)
    local a = (self.Acc[nom] or 0) + parSec * dt
    local n = math.floor(a)
    self.Acc[nom] = a - n
    return n
end

--- Intensite globale : monte en 0,4 s, tient, s'eteint sur la derniere seconde.
function ENT:Force(now)
    local age = now - self:GetNe()
    return Clamp(age / 0.4, 0, 1) * Clamp((self:GetDuree() - age) / 1.0, 0, 1)
end

function ENT:Think()
    local now = CurTime()
    local c = self:GetPos()
    local rayon = math.max(self:GetRayon(), 60)
    local k = self:Force(now)
    if k <= 0 then return end
    if not self.Em then self.Em = ParticleEmitter(c, false) end
    if not self.Grille and R and R.Sol then self.Grille = R.Sol.Grille(c, rayon * 1.3) end
    local dt = FrameTime()
    -- braises qui s'enroulent et montent
    for _ = 1, Debit(self, "braise", 70 * k, dt) do
        local a = rand(0, 6.2832)
        local r = rayon * rand(0.2, 0.9)
        local p = c + Vector(cos(a) * r, sin(a) * r, rand(5, 60))
        local pt = self.Em:Add(ETINCELLE, p)
        if pt then
            pt:SetVelocity(Vector(-sin(a), cos(a), 0) * rand(220, 380) + Vector(-cos(a), -sin(a), 0) * 80 + Vector(0, 0, rand(180, 380)))
            pt:SetDieTime(rand(0.7, 1.4))
            pt:SetStartAlpha(255) pt:SetEndAlpha(0)
            pt:SetStartSize(rand(2.5, 4)) pt:SetEndSize(0.5)
            pt:SetStartLength(rand(14, 30)) pt:SetEndLength(3)
            pt:SetColor(255, rand(150, 210), 80)
            pt:SetGravity(Vector(0, 0, 60))
            pt:SetAirResistance(40)
        end
    end
    -- fumee au sommet
    for _ = 1, Debit(self, "fumee", 9 * k, dt) do
        local a = rand(0, 6.2832)
        local pt = self.Em:Add(FUMEE, c + Vector(cos(a) * rayon * 0.6, sin(a) * rayon * 0.6, rand(200, 280)))
        if pt then
            pt:SetVelocity(Vector(-sin(a), cos(a), 0) * 90 + Vector(0, 0, rand(70, 140)))
            pt:SetDieTime(rand(1.8, 2.6))
            pt:SetStartAlpha(100) pt:SetEndAlpha(0)
            pt:SetStartSize(rand(80, 120)) pt:SetEndSize(rand(260, 360))
            pt:SetRoll(rand(0, 6.28)) pt:SetRollDelta(rand(-0.5, 0.5))
            pt:SetColor(40, 34, 30)
            pt:SetGravity(Vector(0, 0, 30))
        end
    end
    local dl = DynamicLight(self:EntIndex() * 8 + 5)
    if dl then
        dl.pos = c + Vector(0, 0, 90)
        dl.r, dl.g, dl.b = 255, 130, 45
        dl.brightness = 4.5 * k * (0.85 + 0.15 * sin(now * 27))
        dl.size = rayon * 3.6
        dl.decay = 2000
        dl.dietime = now + 0.12
    end
    self:SetRenderBoundsWS(c - Vector(rayon * 1.6, rayon * 1.6, 30), c + Vector(rayon * 1.6, rayon * 1.6, 420))
end

local vP, vN = Vector(), Vector()
function ENT:DrawTranslucent()
    local now = CurTime()
    local k = self:Force(now)
    if k <= 0 then return end
    local c = self:GetPos()
    local rayon = math.max(self:GetRayon(), 60)
    local age = now - self:GetNe()
    -- la spirale au sol (deux couches qui tournent a des vitesses differentes)
    if self.Grille then
        render.SetMaterial(SPIRALE)
        R.Sol.Dessiner(self.Grille, -age * 2.6, 0.95, 255, 210, 170, 255 * k, 3)
        R.Sol.Dessiner(self.Grille, -age * 4.1 + 1.3, 0.6, 255, 180, 120, 200 * k, 5)
    end
    -- la colonne : flammes sur une helice qui tourne, montent et s'evasent
    local oeil = EyePos()
    local H = 300
    for i = 1, NB do
        local f = self.Flammes[i]
        local h = (f.h + age * f.v) % 1
        local a = f.a + age * (4.2 - 1.8 * h)
        local r = rayon * (0.22 + 0.62 * h ^ 0.8) * f.r
        vP.x, vP.y, vP.z = c.x + cos(a) * r, c.y + sin(a) * r, c.z + 18 + h * H
        vN:Set(oeil) vN:Sub(vP) vN.z = 0 vN:Normalize()
        local t = (55 + 95 * h) * f.t
        local al = 255 * k * Clamp(h / 0.08, 0, 1) * Clamp((1 - h) / 0.35, 0, 1)
        render.SetMaterial(FLAMMES[f.m])
        render.DrawQuadEasy(vP, vN, t * 0.8, t * 1.3, Color(255, 205 - 60 * h, 150 - 90 * h, al), 180)
    end
    -- coeur brulant
    render.SetMaterial(LUEUR)
    local fl = 0.9 + 0.1 * sin(now * 19)
    render.DrawSprite(c + Vector(0, 0, 50), rayon * 1.8 * fl, rayon * 1.4 * fl, Color(255, 160, 60, 50 * k))
end

function ENT:OnRemove()
    if self.Em then self.Em:Finish() end
end

