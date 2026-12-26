-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_blesse_lit/cl_init.lua
include("shared.lua")

-- Couchage sous le blessé : brancard du camp (ENT.Couchage, voir lbdh_blesse_lit_all / _us), matelas HL2 à défaut.
local MATELAS = "models/props_c17/furnituremattress001a.mdl"
local HAUTEUR_BLESSE = 5

-- Pose allongée : soin de la réanimation, sinon pose « à terre », sinon HL2.
local POSES = { "lbdh_blesse_soin", "laststand_idle", "zombie_slump_idle_02" }
local poseParModele = {}

local function Pose(ent)
    local m = ent:GetModel() or ""
    local p = poseParModele[m]
    if p then return p.seq, p.duree end
    for _, nom in ipairs(POSES) do
        local seq = ent:LookupSequence(nom)
        if seq and seq >= 0 then
            local duree = math.max(0.1, ent:SequenceDuration(seq))
            poseParModele[m] = { seq = seq, duree = duree }
            return seq, duree
        end
    end
    return -1, 1
end

-- Étiquette 3D2D : Manrope à taille FIXE (en 3D2D l'échelle d'écran ne s'applique pas ; 44 et 30 px sont hors des
-- tailles Manrope à éviter). Polices créées une seule fois, au premier dessin (la lib peut arriver après nous).
local policesFaites = false
local function Polices()
    if policesFaites then return end
    policesFaites = true
    local fam = Limule and Limule.UI and Limule.UI.Families and Limule.UI.Families.text
    surface.CreateFont("LBDH_ENTR_Lit_T", { font = fam and fam[700] or "Manrope", size = 44, weight = 700, antialias = true, extended = true })
    surface.CreateFont("LBDH_ENTR_Lit_S", { font = fam and fam[600] or "Manrope SemiBold", size = 30, weight = 600, antialias = true, extended = true })
end

-- Repli si la lib manque (couleurs LBDH).
local REPLI = {
    Bg = Color(20, 20, 25), Line = Color(60, 58, 52), Text = Color(232, 226, 210), Text2 = Color(170, 165, 150),
    Accent = Color(210, 160, 50), Bad = Color(208, 106, 85), Ok = Color(141, 184, 120),
}
local function Couleurs()
    return (Limule and Limule.UI and Limule.UI.Colors and Limule.UI.Colors.Accent) and Limule.UI.Colors or REPLI
end

local function Texte(cle, vars)
    if Limule and Limule.L then return Limule.L("lbdh_entr.soins." .. cle, vars) end
    return cle
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-60, -60, 0), Vector(60, 60, 60))
end

function ENT:Matelas()
    if IsValid(self.cMatelas) then return self.cMatelas end
    local m = ClientsideModel(self.Couchage or MATELAS, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    self.cMatelas = m
    return m
end

function ENT:Draw()
    local m = self:Matelas()
    if IsValid(m) then
        m:SetPos(self:GetPos() + self:GetUp() * (self.Couchage and (self.CouchageZ or 0) or 2))
        m:SetAngles(self:GetAngles())
        m:DrawModel()
    end
    if not self:GetOccupe() then return end

    local seq, duree = Pose(self)
    if seq >= 0 then
        self:SetSequence(seq)
        self:SetCycle((CurTime() / duree) % 1)
    end
    self:SetRenderOrigin(self:GetPos() + self:GetUp() * (self.HauteurBlesse or HAUTEUR_BLESSE))
    self:SetupBones()
    self:DrawModel()
    self:SetRenderOrigin(nil)
end

local function EstMedecinLocal()
    local moi = LocalPlayer()
    if not IsValid(moi) then return false end
    if moi:IsSuperAdmin() then return true end
    local B = LBDH_ENTR and LBDH_ENTR.Soins
    return B and B.EstMedecin and B.EstMedecin(moi) or false
end

function ENT:DrawTranslucent()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local d = moi:GetPos():Distance(self:GetPos())
    if d > 450 then return end
    local a = d > 350 and (1 - (d - 350) / 100) or 1
    local C = Couleurs()

    local titre, ligne, col
    if self:GetOccupe() then
        titre = self:GetNomBlesse()
        local e = self:GetEtat()
        local med = self:GetMedecin()
        if e == 3 then ligne, col = Texte("ui.lit_mort"), C.Bad
        elseif e == 2 then ligne, col = Texte("ui.lit_evacue"), C.Ok
        elseif e == 1 and IsValid(med) then ligne, col = Texte("ui.lit_par", { nom = med:Nick() }), C.Text2
        else ligne, col = Texte(EstMedecinLocal() and "ui.lit_soigner" or "ui.lit_attend"), C.Accent end
    else
        if not EstMedecinLocal() then return end
        titre, ligne, col = Texte("ui.lit_titre"), Texte("ui.lit_demander"), C.Accent
    end

    Polices()
    local ang = (moi:EyePos() - self:GetPos()):Angle()
    ang = Angle(0, ang.y + 90, 90)
    cam.Start3D2D(self:GetPos() + Vector(0, 0, 48), ang, 0.08)
        surface.SetFont("LBDH_ENTR_Lit_T")
        local tw = surface.GetTextSize(titre)
        surface.SetFont("LBDH_ENTR_Lit_S")
        local sw = surface.GetTextSize(ligne)
        local w, h = math.max(tw, sw) + 80, 116
        local UI = Limule and Limule.UI
        local fond = Color(C.Bg.r, C.Bg.g, C.Bg.b, 225 * a)
        local bord = Color(C.Line.r, C.Line.g, C.Line.b, 255 * a)
        if UI and UI.RoundRect then
            UI.RoundRect(-w / 2, -h / 2, w, h, 18, bord)
            UI.RoundRect(-w / 2 + 2, -h / 2 + 2, w - 4, h - 4, 16, fond)
            UI.Pill(-w / 2 + 24, h / 2 - 12, w - 48, 4, Color(col.r, col.g, col.b, 200 * a))
        else
            draw.RoundedBox(16, -w / 2, -h / 2, w, h, fond)
        end
        draw.SimpleText(titre, "LBDH_ENTR_Lit_T", 0, -18, Color(C.Text.r, C.Text.g, C.Text.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(ligne, "LBDH_ENTR_Lit_S", 0, 24, Color(col.r, col.g, col.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function ENT:OnRemove()
    if IsValid(self.cMatelas) then self.cMatelas:Remove() end
end

