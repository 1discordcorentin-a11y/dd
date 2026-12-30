-- oink.industries
-- lua source: addons/ark_avent/lua/entities/ark_avent_sapin/cl_init.lua
include("shared.lua")

-- Étiquette flottante devant le sapin (dans le monde), visible de près seulement.
-- Polices à taille FIXE : en 3D2D, une police à la taille de l'écran (ARK_UI) devient minuscule.
surface.CreateFont("ArkAvent_3D",  { font = "Chinese Rocks Rg", size = 96, weight = 500, antialias = true, extended = true })
surface.CreateFont("ArkAvent_3Dp", { font = "Poppins", size = 48, weight = 600, antialias = true, extended = true })

local DISTANCE = 520 * 520
local blanc, ombre, or_ = Color(255, 248, 235), Color(0, 0, 0, 170), Color(246, 196, 83)
local ang = Angle(0, 0, 90)

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pos = self:GetPos()
    local d2 = lp:GetPos():DistToSqr(pos)
    if d2 > DISTANCE then return end
    local a = math.Clamp((DISTANCE - d2) / (DISTANCE * 0.25), 0, 1) * 255   -- s'efface en s'éloignant
    blanc.a, ombre.a, or_.a = a, a * 0.66, a
    ang.y = lp:EyeAngles().y - 90
    -- tout le texte AU-DESSUS de la cime (Slayn, 01/12 : « le texte rentre dans le sapin ») : origine = haut du
    -- modèle + marge, les deux lignes alignées par le bas au-dessus de cette origine
    local haut = pos + Vector(0, 0, self:OBBMaxs().z + 10)
    cam.Start3D2D(haut, ang, 0.14)
        draw.SimpleText("E pour ouvrir", "ArkAvent_3Dp", 0, 0, or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("Calendrier de l'Avent", "ArkAvent_3D", 3, -52, ombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("Calendrier de l'Avent", "ArkAvent_3D", 0, -55, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    cam.End3D2D()
end

