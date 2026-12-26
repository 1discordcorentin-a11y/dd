-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/entities/rcd_cardealer/cl_init.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f95448f8bee99fcc23909488f9de56707db81a4ba34f2264b961e3f332bf19ca

--[[ LBDH (11/11) : pancarte au-dessus du PNJ refaite avec LimuleLib v3 : cadre arrondi de la lib (Surface1), filet
     or dessous, nom du parc en Manrope 700. La police de la lib est prise en double (48 = 2 x 24) et l'échelle
     réduite d'autant : c'est ce qui garde le nom net de près. Hauteur du texte fixée en unités du monde (5 u),
     quelle que soit la résolution du joueur ; même place qu'avant (centre à 50 u au-dessus du repère du PNJ).
     Sans la lib prête : pas de pancarte (le PNJ reste dessiné). ]]
local HAUT_TEXTE, CENTRE = 5, 50.6
function ENT:Draw()
    if not IsValid(RCD.LocalPlayer) then return end

    self:DrawModel()

    local pos = self:GetPos()
    if RCD.LocalPlayer:GetPos():DistToSqr(pos) >= 800000 then return end
    local L = Limule
    -- nom du parc : variable de la lib (lbdh_parc.nom_parc, 11/11), sinon l'ancienne variable du RCD
    local V = L and L.Vars
    local name = V and V.Defs and V.Defs["lbdh_parc.nom_parc"] and V.Get(self, "lbdh_parc.nom_parc", "") or ""
    if not isstring(name) or name == "" then name = RCD.GetNWVariables("rcd_npc_name", self) or "" end
    if name == "" then return end
    local UI = L and L.Booted and not L.BootError and L.UI
    if not (UI and UI.Font and UI.RoundRect and UI.LineH and UI.TextW and UI.TextCY and UI.Colors and UI.Colors.Surface1) then return end

    local C = UI.Colors
    local font = UI.Font(48, 700)
    local lh = UI.LineH(font)
    local k = HAUT_TEXTE / lh
    local w, h = UI.TextW(name, font) + lh * 1.2, math.Round(lh * 1.5)
    local cy = -CENTRE / k
    local filet = math.max(2, math.Round(h * 0.08))
    cam.Start3D2D(pos + RCD.Constants["vectorNPC"], Angle(0, RCD.LocalPlayer:EyeAngles().y - 90, 90), k)
        UI.RoundRect(-w / 2, cy - h / 2, w, h, math.Round(h * 0.22), C.Surface1)
        UI.RoundRect(-w / 2 + h * 0.3, cy + h / 2 - filet * 2, w - h * 0.6, filet, math.floor(filet / 2), C.Accent)
        draw.SimpleText(name, font, 0, UI.TextCY(font, cy - filet / 2), C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    cam.End3D2D()
end

