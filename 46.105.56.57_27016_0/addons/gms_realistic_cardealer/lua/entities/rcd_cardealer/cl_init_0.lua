-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/entities/rcd_cardealer/cl_init.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)

    Étiquette 3D2D au-dessus du PNJ : style Sunset (cadre navy, titre doré, sous-titre),
    identique aux autres PNJ du serveur (marketplace, famille, zone GF...).
*/

include("shared.lua")

surface.CreateFont("RCD_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("RCD_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

-- SUNSET PERF 28/10/2026 : capture client du 28/10 : Draw 0,117 ms et 46 Ko/s par image. La position du
-- PNJ etait lue 2 fois et le decalage Vector(0, 0, 80) recree a chaque image : une seule lecture, et
-- l'addition se fait sur ce Vector neuf (meme calcul, meme position).
local titleOffset = Vector(0, 0, 80)
-- SUNSET PERF 22/12/2026 : nom en majuscules et taille de l'etiquette gardes sur le PNJ tant que ses textes ne
-- changent pas ; un seul Angle reutilise (Start3D2D le lit tout de suite).
local angEtiquette = Angle(0, 0, 90)

function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local pos = self:GetPos()
    if ply:EyePos():DistToSqr(pos) > (700 * 700) then return end

    local t = self:GetTable()
    local brut = t.RCDNWVariables and t.RCDNWVariables["rcd_npc_name"]
    local sub = RCD.GTNPCSubtitle or ""
    if not t.rcdEtNom or t.rcdEtBrut ~= brut or t.rcdEtSous ~= sub then
        t.rcdEtBrut, t.rcdEtSous = brut, sub
        t.rcdEtNom = string.upper(isstring(brut) and brut ~= "" and brut or "CONCESSIONNAIRE")

        surface.SetFont("RCD_NPC_Title")
        local tw = surface.GetTextSize(t.rcdEtNom)
        surface.SetFont("RCD_NPC_Sub")
        local sw = surface.GetTextSize(sub)
        t.rcdEtLarge = math.max(450, tw + 90, sw + 70)
    end

    local name = t.rcdEtNom
    local w, h = t.rcdEtLarge, (sub ~= "" and 124 or 84)

    if SunsetPNJObjets then pos.z = pos.z + SunsetPNJObjets.Hauteur(self, 80) else pos:Add(titleOffset) end
    angEtiquette.y = ply:EyeAngles().y - 90
    cam.Start3D2D(pos, angEtiquette, 0.1)
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText(name, "RCD_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if sub ~= "" then
            draw.SimpleText(sub, "RCD_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

