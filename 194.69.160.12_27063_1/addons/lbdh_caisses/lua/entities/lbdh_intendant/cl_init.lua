-- oink.industries
-- lua source: addons/lbdh_caisses/lua/entities/lbdh_intendant/cl_init.lua
include("shared.lua")

local ACCENT = Color(210, 160, 50)
local TITRE = "Caisses"
local ACTION = "[E] Caisses"

surface.CreateFont("LBDH_Intendant_Titre", { font = "Montserrat", size = 46, weight = 800, antialias = true, extended = true })
surface.CreateFont("LBDH_Intendant_Sous", { font = "Montserrat", size = 30, weight = 600, antialias = true, extended = true })

-- Rendu de secours si LimuleLib n'est pas la (meme dessin que le PNJ de la boutique).
local function DessinSecours(pos, ang)
    local dist = LocalPlayer():GetPos():Distance(pos)
    if dist > 800 then return end
    local alpha = dist > 600 and (1 - (dist - 600) / 200) or 1

    cam.Start3D2D(pos, ang, 0.1)
        surface.SetFont("LBDH_Intendant_Titre")
        local tw = surface.GetTextSize(string.upper(TITRE))
        local w, h = tw + 120, 150
        draw.RoundedBox(8, -w / 2, -h / 2, w, h, Color(20, 20, 25, 230 * alpha))
        surface.SetDrawColor(ACCENT.r, ACCENT.g, ACCENT.b, 255 * alpha)
        surface.DrawRect(-w / 2, -h / 2, w, 4)
        surface.DrawRect(-w / 2, h / 2 - 4, w, 4)
        draw.SimpleText(string.upper(TITRE), "LBDH_Intendant_Titre", 0, -22, Color(255, 255, 255, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.upper(ACTION), "LBDH_Intendant_Sous", 0, 36, Color(ACCENT.r, ACCENT.g, ACCENT.b, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 92)
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    if LimuleLib and LimuleLib.UI and LimuleLib.UI.Draw3D2D then
        surface.SetFont("LimuleLib_Font_Title")
        local tw = surface.GetTextSize(LimuleLib.UI.Upper(TITRE))
        LimuleLib.UI.Draw3D2D(pos, ang, 0.1, math.max(tw + 100, 300), 130, TITRE, ACTION, ACCENT)
    else
        DessinSecours(pos, ang)
    end
end

