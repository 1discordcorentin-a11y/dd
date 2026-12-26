-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_stand/cl_init.lua
include("shared.lua")

-- Dessin du stand : le panneau, son étiquette 3D (camp du stand, [E] ou nom de l'élève), et le PAS DE TIR tracé au
-- sol (cercle de 3 m à droite du panneau, avec un trait vers le couloir) pour que l'élève sache où se tenir.
-- Staff (perm lbdh_entr.placer) avec le pistolet physique ou l'outil : l'axe du couloir est tracé jusqu'à la
-- dernière silhouette et l'étiquette dit ce que le stand a trouvé.
local DIST_LABEL = 420
local DIST_SOL = 1400
local SEGMENTS = 40
local OUTILS = { weapon_physgun = true, gmod_tool = true }

local voirStaff, prochainTest = false, 0

local function staffOutil()
    local t = CurTime()
    if t < prochainTest then return voirStaff end
    prochainTest = t + 1
    voirStaff = false
    local E = LBDH_ENTR
    local lp = LocalPlayer()
    if not (E and E.A and IsValid(lp)) then return false end
    if not E.A.Perm.Has(lp, "placer") then return false end
    local wep = lp:GetActiveWeapon()
    voirStaff = IsValid(wep) and OUTILS[wep:GetClass()] == true
    return voirStaff
end

function ENT:Initialize()
    -- le pas de tir est à 2 m du panneau : le stand doit se dessiner même quand on ne regarde que le cercle
    self:SetRenderBounds(Vector(-340, -340, -60), Vector(340, 340, 160))
end

function ENT:Draw()
    self:DrawModel()
end

local function anneau(centre, rayon, largeur, col)
    render.StartBeam(SEGMENTS + 1)
    for i = 0, SEGMENTS do
        local a = i / SEGMENTS * math.pi * 2
        render.AddBeam(centre + Vector(math.cos(a) * rayon, math.sin(a) * rayon, 0), largeur, i / SEGMENTS, col)
    end
    render.EndBeam()
end

local function dessinerSol(self, R, UI, lp, staff)
    local pas, cap = R.PasDeTir(self)
    local d = lp:EyePos():Distance(pas)
    if d > DIST_SOL and not staff then return end
    local C = UI.Colors
    local a = staff and 1 or math.Clamp((DIST_SOL - d) / 400, 0, 1)
    -- l'élève en exercice hors du cercle : le cercle passe à l'orange
    local dedans = lp:GetPos():DistToSqr(pas) <= R.Config.RayonPoste ^ 2
    local enExercice = R.Cl and R.Cl.phase and R.Cl.phase ~= 0
    local base = (enExercice and not dedans) and C.Warn or C.Accent
    local col = Color(base.r, base.g, base.b, 210 * a)
    local centre = pas + Vector(0, 0, 2)
    render.SetColorMaterial()
    anneau(centre, R.Config.RayonPoste, 3, col)
    render.DrawBeam(centre + cap * (R.Config.RayonPoste - 30), centre + cap * (R.Config.RayonPoste + 70), 3, 0, 1, col)
    if staff then
        local loin = self:GetNW2Int("Loin", 0) * R.UPM
        if loin > 0 then
            local ci = C.Info
            local h = Vector(0, 0, 24)
            render.DrawBeam(centre + h, centre + h + cap * loin, 4, 0, 1, Color(ci.r, ci.g, ci.b, 200))
        end
    end
end

local function dessinerLabel(self, E, R, K, UI, lp, staff)
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 14)
    local d = lp:EyePos():Distance(pos)
    if d > DIST_LABEL and not staff then return end
    local a = staff and 1 or math.Clamp((DIST_LABEL - d) / 120, 0, 1)
    local C = UI.Colors
    local yards = R.EnYards(self)
    local occ = self:GetNW2String("Occupant", "")
    local n = self:GetNW2Int("NCibles", 0)
    local titre = Limule.L(yards and "lbdh_entr.reco.poste.label_us" or "lbdh_entr.reco.poste.label_de")
    local ligne, colLigne
    if occ ~= "" then
        ligne, colLigne = Limule.L("lbdh_entr.reco.poste.occupe_3d", { nom = occ }), C.Warn
    elseif n == 0 and self:GetNW2Int("NSecteur", 0) == 0 then
        ligne, colLigne = Limule.L("lbdh_entr.reco.poste.bouche_3d"), C.Warn
    else
        ligne, colLigne = Limule.L("lbdh_entr.reco.poste.appuyer"), C.Accent
    end
    local detail
    if staff then
        if n > 0 then
            detail = Limule.Plural("lbdh_entr.reco.terrain.stand", n, {
                a = R.Afficher(self:GetNW2Int("Proche", 0), yards), b = R.Afficher(self:GetNW2Int("Loin", 0), yards),
                u = Limule.L(yards and "lbdh_entr.reco.unite.yd" or "lbdh_entr.reco.unite.m") })
        else
            detail = Limule.L("lbdh_entr.reco.terrain.stand_0")
        end
    end
    local fT, fL, fD = K.Font(30, 700), K.Font(22, 600), K.Font(19, 500)
    surface.SetFont(fT)
    local tw = surface.GetTextSize(titre)
    surface.SetFont(fL)
    local lw = surface.GetTextSize(ligne)
    local dw = 0
    if detail then
        surface.SetFont(fD)
        dw = surface.GetTextSize(detail)
    end
    local th, lh, dh = draw.GetFontHeight(fT), draw.GetFontHeight(fL), detail and (draw.GetFontHeight(fD) + 6) or 0
    local w = math.max(tw, lw, dw) + 64
    local h = 20 + th + 6 + lh + dh + 20
    local ang = Angle(0, (lp:EyePos() - pos):Angle().y + 90, 90)
    cam.Start3D2D(pos, ang, staff and math.Clamp(d / 3500, 0.08, 0.5) or 0.08)
        surface.SetAlphaMultiplier(a)
        K.Cadre(-w / 2, -h, w, h, 16, C.Bg, C.Line)
        UI.RoundRect(-w / 2 + 16, -h + 18, 6, h - 36, 3, C.Accent)
        draw.SimpleText(titre, fT, -w / 2 + 38, -h + 20, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(ligne, fL, -w / 2 + 38, -h + 20 + th + 6, colLigne, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if detail then
            draw.SimpleText(detail, fD, -w / 2 + 38, -h + 20 + th + 6 + lh + 6, C.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        surface.SetAlphaMultiplier(1)
    cam.End3D2D()
end

function ENT:DrawTranslucent()
    local E = LBDH_ENTR
    local R, K = E and E.Reco, E and E.UI
    local UI = Limule and Limule.UI
    if not (R and R.PasDeTir and K and K.Font and UI and UI.RoundRect) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local staff = staffOutil()
    dessinerSol(self, R, UI, lp, staff)
    dessinerLabel(self, E, R, K, UI, lp, staff)
end

