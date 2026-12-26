-- oink.industries
-- lua source: addons/closetter/lua/entities/ldt_closetter_closet/cl_init.lua
include("shared.lua")

-- LBDH : storage_cabinet_1, portes a x 1,27, centre a y 3,24, sol a z 32,89 : panneau 1,7 u devant, 67 u au-dessus du sol.
local DrawPos = Vector(3, 3.24, 100)

-- Panneau 3D2D au style v3, comme celui du ratelier (limkits_armory) : fond opaque arrondi, barre d'accent,
-- Manrope si LimuleLib v3 est la. Sinon : polices WorkSans3D2D de l'addon et couleurs de sh_config.
local ECHELLE = 0.05
local DIST_MAX = 5 * 100000
local FOND_REPLI = Color(20, 20, 25)
local RAYON, MARGE_X, MARGE_Y, ECART, BARRE = 24, 70, 34, 10, 6

local POLICE_TITRE, POLICE_ACTION
local function Polices()
    if POLICE_TITRE then return POLICE_TITRE, POLICE_ACTION end
    local fam = Limule and Limule.UI and Limule.UI.Families and Limule.UI.Families.text
    if fam then
        surface.CreateFont("LDT_Closetter_3D2D_Titre", { font = fam[700] or "Manrope", size = 84, weight = 700, antialias = true, extended = true })
        surface.CreateFont("LDT_Closetter_3D2D_Action", { font = fam[600] or "Manrope SemiBold", size = 52, weight = 600, antialias = true, extended = true })
        POLICE_TITRE, POLICE_ACTION = "LDT_Closetter_3D2D_Titre", "LDT_Closetter_3D2D_Action"
    else
        POLICE_TITRE, POLICE_ACTION = "WorkSans3D2D150-Bold", "WorkSans3D2D80"
    end
    return POLICE_TITRE, POLICE_ACTION
end

local function Couleurs()
    local C = Limule and Limule.UI and Limule.UI.Colors
    if C and C.Surface1 and C.Accent and C.Text then return C.Surface1, C.Accent, C.Text end
    return FOND_REPLI, LDT_Closetter.Config.Blue, LDT_Closetter.Config.White
end

-- « Appuie sur E pour ouvrir » : on remplace le E par la touche reellement liee a +use.
local function TexteAction()
    local txt = LDT_Closetter.GetLanguage("OpenClosetText") or ""
    local touche = LimuleLib and LimuleLib.UI and LimuleLib.UI.GetInputName and LimuleLib.UI.GetInputName("+use", "E")
        or string.upper(input.LookupBinding("+use") or "E")
    return (string.gsub(txt, "%f[%w]E%f[%W]", (string.gsub(touche, "%%", "%%%%")), 1))
end

function ENT:Initialize()
end

-- Passes de profondeur (lampe torche, SSAO) : le meuble oui, le panneau non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

-- Draw the closet with the 3D2D displays
function ENT:Draw(flags)
    if not LDT_Closetter.ply then return end
    if not IsValid( LDT_Closetter.ply ) then return end

    self:DrawModel(flags)
    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end

    local pos = self:LocalToWorld(DrawPos)
    if LDT_Closetter.ply:GetPos():DistToSqr(pos) > DIST_MAX then return end

    local ang = self:GetAngles()
    local secondAng = self:GetAngles()
    ang:RotateAroundAxis( secondAng:Up(), 90 )
    ang:RotateAroundAxis( secondAng:Right(), -90 )

    local titre, action = Polices()
    local fond, accent, texte = Couleurs()
    local ligneTitre = LDT_Closetter.GetLanguage("ClosetText") or ""
    local ligneAction = TexteAction()

    surface.SetFont(titre)
    local wt, ht = surface.GetTextSize(ligneTitre)
    surface.SetFont(action)
    local wa, ha = surface.GetTextSize(ligneAction)

    local w = math.max(wt, wa) + MARGE_X * 2
    local h = MARGE_Y + ht + ECART + ha + MARGE_Y + BARRE
    local x, y = -w / 2, -h / 2

    cam.Start3D2D( pos, ang, ECHELLE )
        draw.RoundedBox( RAYON, x, y, w, h, fond )
        draw.RoundedBox( 4, x + 40, y + h - BARRE - 8, w - 80, BARRE, accent )
        draw.SimpleText( ligneTitre, titre, 0, y + MARGE_Y, texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        draw.SimpleText( ligneAction, action, 0, y + MARGE_Y + ht + ECART, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    cam.End3D2D()
end
