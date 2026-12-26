-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/lbdh_medic_npc/cl_panneau.lua
-- ============================================================
-- LBDH - PNJ Poste de secours : panneau 3D2D
-- Partagé par le PNJ US et le PNJ allemand.
-- ============================================================

LBDH_MEDIC = LBDH_MEDIC or {}

local cfg = LBDH_MEDIC.Config

-- Blanc cassé (croix de Genève) quand le poste est ouvert, rouge sourd quand
-- un médecin joueur est en service. Aucune des deux ne rentre en conflit avec
-- les autres PNJ (or = Workshop, olive = Spécialités, rouge vif = Règlement,
-- bleu = Discord, teal = Boutique).
LBDH_MEDIC.CouleurOuvert = Color(232, 232, 226)
LBDH_MEDIC.CouleurFerme  = Color(150, 72, 68)

surface.CreateFont("LBDH_Medic_Fallback_Title", {
    font = "Roboto", size = 46, weight = 800, antialias = true, extended = true
})
surface.CreateFont("LBDH_Medic_Fallback_Sub", {
    font = "Roboto", size = 30, weight = 600, antialias = true, extended = true
})

local function FallbackDraw(pos, ang, titre, action, couleur)
    local dist = LocalPlayer():GetPos():Distance(pos)
    if dist > 800 then return end

    local alpha = 1
    if dist > 600 then alpha = 1 - (dist - 600) / 200 end

    cam.Start3D2D(pos, ang, 0.1)
        surface.SetFont("LBDH_Medic_Fallback_Sub")
        local sw = surface.GetTextSize(string.upper(action))
        surface.SetFont("LBDH_Medic_Fallback_Title")
        local tw = surface.GetTextSize(string.upper(titre))

        local w, h = math.max(tw, sw) + 120, 150

        draw.RoundedBox(8, -w/2, -h/2, w, h, Color(20, 20, 25, 230 * alpha))
        surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 255 * alpha)
        for _, b in ipairs({{-w/2,-h/2,w,4},{-w/2,h/2-4,w,4},{-w/2,-h/2,4,h},{w/2-4,-h/2,4,h}}) do
            surface.DrawRect(b[1], b[2], b[3], b[4])
        end

        draw.SimpleText(string.upper(titre), "LBDH_Medic_Fallback_Title", 0, -22,
            Color(255,255,255,255*alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.upper(action), "LBDH_Medic_Fallback_Sub", 0, 36,
            Color(couleur.r,couleur.g,couleur.b,255*alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- Texte du bas : ce que le joueur peut faire, ou pourquoi il ne peut pas.
local function Action(ent)
    if ent.GetDispo and ent:GetDispo() then return cfg.ActionOK end

    local nb = (ent.GetMedecins and ent:GetMedecins()) or 0
    if nb > 1 then return nb .. " médecins en service" end

    return cfg.ActionKO
end

function LBDH_MEDIC.DessinerPanneau(ent)
    local dispo   = ent.GetDispo and ent:GetDispo()
    local couleur = dispo and LBDH_MEDIC.CouleurOuvert or LBDH_MEDIC.CouleurFerme
    local titre   = cfg.Titre
    local action  = Action(ent)

    local pos = ent:GetPos() + Vector(0, 0, 92)
    local ang = ent:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    if LimuleLib and LimuleLib.UI and LimuleLib.UI.Draw3D2D then
        -- Largeur dynamique : le sous-titre est plus long que le titre quand le
        -- poste est fermé, on mesure les deux pour ne rien laisser déborder.
        surface.SetFont("LimuleLib_Font_Title")
        local tw = surface.GetTextSize(LimuleLib.UI.Upper(titre))
        surface.SetFont("LimuleLib_Font_Subtitle")
        local sw = surface.GetTextSize(LimuleLib.UI.Upper(action))

        local w = math.max(math.max(tw, sw) + 100, 300)
        LimuleLib.UI.Draw3D2D(pos, ang, 0.1, w, 130, titre, action, couleur)
    else
        FallbackDraw(pos, ang, titre, action, couleur)
    end
end

