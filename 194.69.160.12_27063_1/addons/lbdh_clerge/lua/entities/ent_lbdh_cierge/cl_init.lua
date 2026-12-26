-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_cierge/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------------------------
    Rendu : bougeoir en laiton + cierge d'ivoire, tous deux le même fût HL2
    écrasé par une matrice ; le cierge raccourcit à mesure qu'il se consume.
    Flamme = sprites flamelet1..5 alternés, halo additif, et une lumière
    dynamique pour les cierges les plus proches seulement (le moteur n'en
    affiche que 32 à la fois, toutes sources confondues).
-----------------------------------------------------------------------------]]

local blanc   = Material("models/debug/debugwhite")
local halo    = Material("sprites/light_glow02_add")
local flammes = {}
for i = 1, 5 do flammes[i] = Material("sprites/flamelet" .. i) end

local FUT_DIAMETRE, FUT_HAUTEUR = 29, 45

local matSocle = Matrix()
matSocle:Scale(Vector(5.2 / FUT_DIAMETRE, 5.2 / FUT_DIAMETRE, 1.2 / FUT_HAUTEUR))

local matCierge = Matrix()

local function hauteurCierge(self)
    -- Un cierge consumé garde un petit moignon (35 % de sa hauteur).
    return self.HauteurCierge * (0.35 + 0.65 * self:Reste())
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-4, -4, 0), Vector(4, 4, 20))
    self.Graine = math.Rand(0, 100)
end

function ENT:Draw()
    render.MaterialOverride(blanc)

    -- bougeoir
    render.SetColorModulation(0.52, 0.40, 0.18)
    self:EnableMatrix("RenderMultiply", matSocle)
    self:DrawModel()

    -- cierge
    local h = hauteurCierge(self)
    matCierge:Identity()
    matCierge:Translate(Vector(0, 0, self.HauteurSocle))
    matCierge:Scale(Vector(2.3 / FUT_DIAMETRE, 2.3 / FUT_DIAMETRE, h / FUT_HAUTEUR))
    render.SetColorModulation(0.96, 0.93, 0.84)
    self:EnableMatrix("RenderMultiply", matCierge)
    self:DrawModel()

    self:DisableMatrix("RenderMultiply")
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverride(nil)
end

local function pointeFlamme(self)
    return self:LocalToWorld(Vector(0, 0, self.HauteurSocle + hauteurCierge(self) + 0.9))
end

function ENT:DrawTranslucent()
    if not self:GetAllume() then return end

    local t = CurTime() + self.Graine
    local vacille = 1 + math.sin(t * 13) * 0.08 + math.sin(t * 29) * 0.05
    local pos = pointeFlamme(self)

    render.SetMaterial(halo)
    render.DrawSprite(pos, 11 * vacille, 11 * vacille, Color(255, 160, 60, 90))

    render.SetMaterial(flammes[math.floor(t * 12) % 5 + 1])
    render.DrawSprite(pos + Vector(0, 0, 0.6), 1.7, 3.6 * vacille, Color(255, 225, 170, 255))
end

--[[---------------------------------------------------------------------------
    LUMIÈRES : tous les quarts de seconde, les N cierges allumés les plus
    proches reçoivent le droit d'éclairer.
-----------------------------------------------------------------------------]]

local eclaires = {}
local prochainTri = 0

hook.Add("Think", "LBDH_Clerge_Cierges", function()
    local now = CurTime()
    if now >= prochainTri then
        prochainTri = now + 0.25
        eclaires = {}

        local L = LBDH_Clerge
        local ply = LocalPlayer()
        if not L or not IsValid(ply) then return end

        local cfg = L.Config.Cierge
        local oeil = ply:EyePos()
        local maxD2 = cfg.LumiereDistance * cfg.LumiereDistance
        local liste = {}

        for _, e in ipairs(ents.FindByClass("ent_lbdh_cierge")) do
            if e:GetAllume() and not e:IsDormant() then
                local d2 = e:GetPos():DistToSqr(oeil)
                if d2 <= maxD2 then liste[#liste + 1] = { e = e, d = d2 } end
            end
        end

        table.sort(liste, function(a, b) return a.d < b.d end)
        for i = 1, math.min(#liste, cfg.LumieresMax) do eclaires[#eclaires + 1] = liste[i].e end
    end

    for _, e in ipairs(eclaires) do
        if IsValid(e) and e:GetAllume() then
            local dl = DynamicLight(e:EntIndex())
            if dl then
                local t = now + (e.Graine or 0)
                dl.pos = pointeFlamme(e)
                dl.r, dl.g, dl.b = 255, 170, 80
                dl.brightness = 1.1
                dl.decay = 800
                dl.size = 120 + math.sin(t * 11) * 9 + math.sin(t * 23) * 5
                dl.dietime = now + 0.3
            end
        end
    end
end)

