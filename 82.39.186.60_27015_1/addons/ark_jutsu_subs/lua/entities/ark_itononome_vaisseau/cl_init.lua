-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_itononome_vaisseau/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

function ENT:Draw()
    self:DrawModel()
end

-- HP bar above the Vaisseau (visible to everyone nearby)
local function DrawVaisseauHUD(ent, hp, maxHp)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos = ent:GetPos() + Vector(0, 0, 90)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)

    cam.Start3D2D(pos, ang, 0.18)
        local w, h = 180, 14
        draw.RoundedBox(3, -w/2, -h/2, w, h, Color(20, 20, 25, 200))
        local ratio = math.Clamp(hp / math.max(maxHp, 1), 0, 1)
        local r = math.floor(200 * (1 - ratio) + 60 * ratio)
        local g = math.floor(60  * (1 - ratio) + 200 * ratio)
        draw.RoundedBox(3, -w/2 + 1, -h/2 + 1, (w - 2) * ratio, h - 2, Color(r, g, 60, 230))

        local label = "Vaisseau"
        if ent:GetIsBaroudMode() then label = "Baroud d'Honneur" end
        draw.SimpleText(label .. "  " .. math.ceil(hp) .. " / " .. maxHp,
            "DermaDefaultBold", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- FindByClass throttle a 4Hz : le hook tournait chaque frame pour une
-- entite qui n'existe presque jamais.
local _vaisseaux, _vaisseauScan = {}, 0

hook.Add("PostDrawTranslucentRenderables", "ARK_Itononome_VaisseauHUD", function(bDrawingDepth, bDrawingSkybox)
    if bDrawingSkybox then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if CurTime() >= _vaisseauScan then
        _vaisseauScan = CurTime() + 0.25
        _vaisseaux = ents.FindByClass("ark_itononome_vaisseau")
    end
    if #_vaisseaux == 0 then return end
    for _, ent in ipairs(_vaisseaux) do
        if not IsValid(ent) then continue end
        local hp    = ent:GetNWInt("Ark_VaisseauHP", 0)
        local maxHp = ent:GetNWInt("Ark_VaisseauMaxHP", 1)
        if hp > 0 and ent:GetPos():DistToSqr(lp:EyePos()) < 800 * 800 then
            DrawVaisseauHUD(ent, hp, maxHp)
        end
    end
end)

