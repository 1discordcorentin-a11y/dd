-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_mines_champ/cl_init.lua
include("shared.lua")

-- Corde de balisage autour de la parcelle (posée sur le sol, à 14 u), petits piquets aux angles, et une étiquette
-- au-dessus du panneau quand on est près. Calcul des points au sol une fois par changement (taille, position).
-- Les mines ne sont jamais dessinées ici : celles qui restent enterrées n'existent pas chez le client.
-- Corde de chanvre brune, à la manière d'un fil sur piquets (sources : le ruban BLANC marquait en 1944 la voie
-- nettoyée, côté sûr ; il ne doit donc pas entourer un champ miné). Balisage de la parcelle : règle d'exercice.
local corde = Material("cable/rope")
local COL_CORDE, COL_PIQUET = Color(170, 145, 105), Color(120, 96, 64)
local U = 52.49
local RECUL = 1.0 * U

function ENT:Initialize()
    self.lbdhPts = nil
    self.lbdhCle = nil
end

-- Recalcule le tour de la parcelle si la taille, la position ou l'angle ont changé.
function ENT:LBDH_Contour()
    local pos, yaw = self:GetPos(), self:GetAngles().y
    local L, P = self:GetLargeur() * U, self:GetProfondeur() * U
    local cle = string.format("%.0f %.0f %.0f %.0f %.0f %.0f", L, P, pos.x, pos.y, pos.z, yaw)
    if cle == self.lbdhCle and self.lbdhPts then return self.lbdhPts end
    self.lbdhCle = cle
    local ang = Angle(0, yaw + 180, 0)
    local f, r = ang:Forward(), ang:Right()
    local O = pos + f * RECUL
    local coins = { { 0, -L / 2 }, { P, -L / 2 }, { P, L / 2 }, { 0, L / 2 } }
    local pts, piquets = {}, {}
    local pas = 2 * U
    for i = 1, 4 do
        local a, b = coins[i], coins[i % 4 + 1]
        local d = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        local n = math.max(1, math.ceil(d / pas))
        for k = 0, n - 1 do
            local t = k / n
            local x, y = a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t
            local p = O + f * x + r * y
            local tr = util.TraceLine({ start = p + Vector(0, 0, 120), endpos = p - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
            local sol = tr.Hit and tr.HitPos or p
            pts[#pts + 1] = sol + Vector(0, 0, 14)
            if k == 0 then piquets[#piquets + 1] = sol end
        end
    end
    pts[#pts + 1] = pts[1]
    self.lbdhPts, self.lbdhPiquets = pts, piquets
    -- bornes de rendu : toute la parcelle (sinon la corde disparaît quand le panneau sort de l'écran)
    local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
    for _, p in ipairs(pts) do
        mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z - 20)
        mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z + 100)
    end
    self:SetRenderBoundsWS(mn, mx)
    return pts
end

function ENT:Think()
    self:LBDH_Contour()
    self:SetNextClientThink(CurTime() + 1)
    return true
end

function ENT:Draw()
    self:DrawModel()
end

local function etiquette(self)
    local E = LBDH_ENTR
    local K = E and E.UI
    local M = E and E.Mines
    local UI = Limule and Limule.UI
    if not K or not K.Cadre or not M or not M.Police3D or not UI or not UI.RoundRect then return end
    local lp = LocalPlayer()
    local d = lp:GetPos():Distance(self:GetPos())
    if d > 320 then return end
    local a = math.Clamp((320 - d) / 80, 0, 1)
    local C = UI.Colors
    local maxs = self:OBBMaxs()
    local pos = self:GetPos() + Vector(0, 0, maxs.z + 14)
    local ang = Angle(0, EyeAngles().y - 90, 90)
    local eleve = self:GetEleve()
    local titre = Limule.L("lbdh_entr.mines.panneau")
    local sous = IsValid(eleve) and Limule.L("lbdh_entr.mines.panneau_occupe", { nom = eleve:Nick() })
        or Limule.L("lbdh_entr.mines.panneau_e")
    cam.Start3D2D(pos, ang, 0.06)
        surface.SetAlphaMultiplier(a)
        -- polices FIXES (unités 3D2D, pas d'échelle d'écran) ; hauteur de boîte tirée des hauteurs de ligne
        local f1, f2 = M.Police3D(46, 700), M.Police3D(34, 500)
        local h1, h2 = draw.GetFontHeight(f1), draw.GetFontHeight(f2)
        local w = math.max(UI.TextW(titre, f1), UI.TextW(sous, f2)) + 64
        local h = 16 + h1 + 4 + h2 + 16
        K.Cadre(-w / 2, -h, w, h, 18, C.Bg, C.Line)
        draw.SimpleText(titre, f1, 0, -h + 16, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sous, f2, 0, -h + 16 + h1 + 4, IsValid(eleve) and C.Warn or C.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetAlphaMultiplier(1)
    cam.End3D2D()
end

function ENT:DrawTranslucent()
    local pts = self:LBDH_Contour()
    if pts and #pts > 1 then
        render.SetMaterial(corde)
        render.StartBeam(#pts)
        local v = 0
        for i, p in ipairs(pts) do
            if i > 1 then v = v + pts[i - 1]:Distance(p) / 24 end
            render.AddBeam(p, 1.1, v, COL_CORDE)
        end
        render.EndBeam()
        for _, p in ipairs(self.lbdhPiquets or {}) do
            render.DrawBeam(p, p + Vector(0, 0, 18), 2.2, 0, 1, COL_PIQUET)
        end
    end
    etiquette(self)
end

