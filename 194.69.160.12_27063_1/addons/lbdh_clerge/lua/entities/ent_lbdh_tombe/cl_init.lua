-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_tombe/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------------------------
    Inscription gravée sur la face avant (+X) du modèle, dans le plan relevé
    pour chaque modèle (sh_core.lua, L.StylesTombe). Lettres dorées, noires ou
    blanches (L.LettresTombe) avec leur ombre portée, éclairées comme la pierre.
    Mise en page recalculée seulement quand le texte change.
-----------------------------------------------------------------------------]]

local ECHELLE = 0.04 -- unités par pixel : 1 unité = 25 px

local function polices()
    if LBDH_Clerge and LBDH_Clerge.UI then return LBDH_Clerge.UI.Polices end
end

local function mettreEnPage(self, v)
    local P = polices()
    if not P then return nil end

    local cle = table.concat({ self:GetDefunt(), self:GetDates(), self:GetEpitaphe(),
        tostring(self:GetCroix()), v.m }, "\1")
    if self.LBDH_PageCle == cle then return self.LBDH_Page end

    local largeur = v.l / ECHELLE
    local page = { lignes = {}, h = 0 }

    local function ajouter(texte, police, marge)
        surface.SetFont(police)
        for _, ligne in ipairs(LBDH_Clerge.UI.Couper(texte, police, largeur * 0.92)) do
            local _, th = surface.GetTextSize(ligne)
            page.lignes[#page.lignes + 1] = { t = ligne, f = police, y = page.h, h = th }
            page.h = page.h + th
        end
        page.h = page.h + (marge or 0)
    end

    if self:GetCroix() then page.croix = page.h page.h = page.h + 70 end
    ajouter(LBDH_Clerge.Majuscules(self:GetDefunt()), P.GraveNom, 10)
    if self:GetDates() ~= "" then ajouter(self:GetDates(), P.GraveTexte, 14) end
    if self:GetEpitaphe() ~= "" then ajouter(self:GetEpitaphe(), P.GraveEpitaphe, 0) end

    -- Rétrécit l'ensemble s'il déborde de la zone gravable.
    page.zoom = math.min(1, (v.h / ECHELLE) / math.max(page.h, 1))

    self.LBDH_PageCle, self.LBDH_Page = cle, page
    return page
end

-- Le 3D2D n'est pas éclairé par le moteur : sans correction, des lettres
-- dorées brilleraient la nuit. On les assombrit selon la lumière reçue par la
-- face gravée (mesurée tous les quarts de seconde, pas à chaque image).
local function lumiere(self, pos)
    local t = RealTime()
    if (self.LBDH_LumT or 0) > t then return self.LBDH_Lum end
    self.LBDH_LumT = t + 0.25

    local l = render.ComputeLighting(pos + self:GetForward() * 2, self:GetForward())
    local luma = l.x * 0.3 + l.y * 0.59 + l.z * 0.11
    self.LBDH_Lum = math.Clamp(luma * 1.4 + 0.12, 0.22, 1)
    return self.LBDH_Lum
end

local plein, ombre = Color(0, 0, 0), Color(0, 0, 0)

local function croix(cx, y)
    surface.SetDrawColor(ombre) surface.DrawRect(cx - 3, y + 2, 10, 60) surface.DrawRect(cx - 18, y + 18, 40, 10)
    surface.SetDrawColor(plein) surface.DrawRect(cx - 5, y, 10, 60) surface.DrawRect(cx - 20, y + 16, 40, 10)
end

function ENT:Draw()
    self:DrawModel()

    if not self:GetGravee() then return end

    local L = LBDH_Clerge
    local ply = LocalPlayer()
    if not L or not IsValid(ply) then return end

    local v = L.VarianteParModele(self:GetModel())
    if not v then return end

    local distMax = L.Config.Tombe.Distance
    local oeil = EyePos()
    local pos = self:LocalToWorld(Vector(v.x + 0.12, 0, v.z))
    local d2 = oeil:DistToSqr(pos)
    if d2 > distMax * distMax then return end

    -- Seulement devant la face gravée.
    if (oeil - pos):Dot(self:GetForward()) <= 0 then return end

    local page = mettreEnPage(self, v)
    if not page then return end

    local alpha = math.Clamp((distMax - math.sqrt(d2)) / 120, 0, 1)
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    -- (GetLettres absent sur une tombe posée avant un déploiement à chaud)
    local lettres = L.LettresDe(self.GetLettres and self:GetLettres() or 1)
    local k = lumiere(self, pos)
    plein.r, plein.g, plein.b = lettres.c.r * k, lettres.c.g * k, lettres.c.b * k
    plein.a = 255 * alpha
    ombre.r, ombre.g, ombre.b = lettres.o.r, lettres.o.g, lettres.o.b
    ombre.a = lettres.o.a * alpha

    cam.Start3D2D(pos, ang, ECHELLE * page.zoom)
        local y0 = -page.h / 2
        if page.croix then croix(0, y0 + page.croix) end

        -- Ombre portée d'abord (le creux de la lettre), puis la lettre.
        for _, l in ipairs(page.lignes) do
            draw.SimpleText(l.t, l.f, 2, y0 + l.y + 2, ombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        for _, l in ipairs(page.lignes) do
            draw.SimpleText(l.t, l.f, 0, y0 + l.y, plein, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    cam.End3D2D()
end

