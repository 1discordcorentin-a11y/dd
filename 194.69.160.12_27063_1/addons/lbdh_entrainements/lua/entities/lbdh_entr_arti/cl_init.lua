-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti/cl_init.lua
include("shared.lua")

-- Écriteau flottant au-dessus de la table (3D2D, fondu à distance) : camp de la batterie, [E], et pour le staff
-- (perm lbdh_entr.placer, pistolet physique ou outil en main) ce que la batterie a monté et l'axe de tir au sol.
-- Polices fixes créées une fois (3D2D : la taille ne suit pas l'écran) ; Manrope 44 / 30 px. Couleurs lues au dessin.
surface.CreateFont("LBDH_ENTR_Arti3D_T", { font = "Manrope", size = 44, weight = 700, extended = true, antialias = true })
surface.CreateFont("LBDH_ENTR_Arti3D_S", { font = "Manrope Medium", size = 30, weight = 500, extended = true, antialias = true })

local DIST = 520
local FOND, BORD, OR_, TXT, TXT2 = Color(20, 20, 24, 235), Color(70, 70, 78), Color(210, 160, 50), Color(235, 235, 235), Color(170, 170, 175)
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
    self:SetRenderBounds(Vector(-300, -300, -40), Vector(300, 300, 160))
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local staff = staffOutil()
    local d = lp:EyePos():Distance(self:GetPos())
    if d > DIST and not staff then return end
    local a = staff and 1 or math.Clamp((DIST - d) / 120, 0, 1)
    local UI = Limule and Limule.UI
    local C = UI and UI.Colors
    local fond = C and C.Bg or FOND
    local bord = C and C.Line or BORD
    local acc = C and C.Accent or OR_
    local txt = C and C.Text or TXT
    local txt2 = C and C.Text2 or TXT2
    local AR = LBDH_ENTR and LBDH_ENTR.Arti
    local T = Limule and Limule.L
    local allemand = self.LBDH_ENTR_Camp == "german"

    local titre = T and T(allemand and "lbdh_entr.artillerie.poste.label_de" or "lbdh_entr.artillerie.poste.label_us") or "TIR D'ARTILLERIE"
    local sous = T and T("lbdh_entr.artillerie.poste.appuyer") or "[E]"
    if staff and T then
        local n = self:GetNW2Int("NPoints", 0)
        if n > 0 then
            sous = T("lbdh_entr.artillerie.poste.staff_3d", { piece = self:GetNW2String("Piece", ""), n = n,
                a = self:GetNW2Int("Proche", 0), b = self:GetNW2Int("Loin", 0) })
        else
            sous = T("lbdh_entr.artillerie.poste.bouche_3d")
        end
    end

    -- staff : l'axe de tir, de la batterie jusqu'à la cible la plus lointaine
    if staff and AR and AR.Cap then
        local loin = self:GetNW2Int("Loin", 0) / 0.01905
        if loin > 0 then
            local depart = self:GetPos() + Vector(0, 0, 30)
            render.SetColorMaterial()
            render.DrawBeam(depart, depart + AR.Cap(self) * loin, 4, 0, 1, Color(acc.r, acc.g, acc.b, 200))
        end
    end

    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 22)
    local ang = Angle(0, (lp:EyePos() - pos):Angle().y + 90, 90)
    cam.Start3D2D(pos, ang, staff and math.Clamp(d / 5000, 0.06, 0.4) or 0.06)
        surface.SetAlphaMultiplier(a)
        surface.SetFont("LBDH_ENTR_Arti3D_T")
        local tw = surface.GetTextSize(titre)
        surface.SetFont("LBDH_ENTR_Arti3D_S")
        local sw = surface.GetTextSize(sous)
        local w = math.max(tw, sw) + 120 + 48
        local h = 112
        local x, y = -w / 2, -h / 2
        if UI and UI.RoundRect then
            UI.RoundRect(x, y, w, h, 18, bord)
            UI.RoundRect(x + 2, y + 2, w - 4, h - 4, 16, fond)
            UI.Dot(x + 64, 0, 64, UI.Mix and UI.Mix(fond, acc, 0.18) or acc)
            if UI.DrawIcon then
                -- DrawIcon prend des tailles 1080p mises à l'échelle de l'écran : on compense pour rester fixe en 3D2D
                UI.DrawIcon("crosshair", x + 64, 0, 34 / math.max(UI.S(1), 0.01), acc, "bold")
            end
        else
            draw.RoundedBox(16, x, y, w, h, fond)
        end
        draw.SimpleText(titre, "LBDH_ENTR_Arti3D_T", x + 120, -14, txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "LBDH_ENTR_Arti3D_S", x + 120, 24, staff and acc or txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    cam.End3D2D()
end

