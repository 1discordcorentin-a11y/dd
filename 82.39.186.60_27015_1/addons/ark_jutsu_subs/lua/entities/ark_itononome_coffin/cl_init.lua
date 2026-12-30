-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_itononome_coffin/cl_init.lua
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

local function DrawCoffinHUD(self, hp, maxHp)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos = self:GetPos() + Vector(0, 0, 90)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)

    cam.Start3D2D(pos, ang, 0.18)
        local w, h = 160, 14
        draw.RoundedBox(3, -w/2, -h/2, w, h, Color(20, 20, 25, 200))
        local ratio = math.Clamp(hp / maxHp, 0, 1)
        draw.RoundedBox(3, -w/2 + 1, -h/2 + 1, (w - 2) * ratio, h - 2, Color(200, 60, 60, 230))
        draw.SimpleText(math.ceil(hp) .. " / " .. maxHp, "DermaDefaultBold", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- FindByClass throttle a 4Hz : le hook tournait chaque frame pour une
-- entite qui n'existe presque jamais.
local _coffins, _coffinScan = {}, 0

hook.Add("PostDrawTranslucentRenderables", "ARK_ItononomeCoffin_HUD", function(bDrawingDepth, bDrawingSkybox)
    if bDrawingSkybox then return end
    if CurTime() >= _coffinScan then
        _coffinScan = CurTime() + 0.25
        _coffins = ents.FindByClass("ark_itononome_coffin")
    end
    if #_coffins == 0 then return end
    for _, ent in ipairs(_coffins) do
        if IsValid(ent) then
            local hp = ent:GetNWInt("Ark_CoffinHP", 0)
            local maxHp = ent:GetNWInt("Ark_CoffinMaxHP", 1)
            if hp > 0 and ent:GetPos():DistToSqr(LocalPlayer():EyePos()) < 600 * 600 then
                DrawCoffinHUD(ent, hp, maxHp)
            end
        end
    end
end)

