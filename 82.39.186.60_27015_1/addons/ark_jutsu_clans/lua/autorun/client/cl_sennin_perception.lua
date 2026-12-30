-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_sennin_perception.lua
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

local detectedTargets = {}

net.Receive("SENJU_SENNIN_DETECT", function()
    detectedTargets = {}

    local count = net.ReadUInt(16)

    for i = 1, count do
        local ent   = net.ReadEntity()
        local alert = net.ReadUInt(3)

        if IsValid(ent) then
            table.insert(detectedTargets, {
                ent   = ent,
                alert = alert
            })
        end
    end
end)

local colGreen  = Color(0,255,0)
local colYellow = Color(255,255,0)
local colOrange = Color(255,150,0)
local colRed    = Color(255,0,0)
local colWhite  = Color(255,255,255)
local colBlack  = Color(0,0,0)

local function DrawArrow(x, y, angle)
    surface.SetDrawColor(colWhite)

    local size = 22
    local p = {
        { x = x + math.cos(angle) * size,
          y = y + math.sin(angle) * size },

        { x = x + math.cos(angle + math.rad(140)) * size * 0.7,
          y = y + math.sin(angle + math.rad(140)) * size * 0.7 },

        { x = x + math.cos(angle - math.rad(140)) * size * 0.7,
          y = y + math.sin(angle - math.rad(140)) * size * 0.7 }
    }

    draw.NoTexture()
    surface.DrawPoly(p)
end

surface.CreateFont("SenjuSennin_Distance", {
    font = "Poppins Medium",
    size = 18,
    weight = 400
})

hook.Add("HUDPaint", "SenjuSennin_Arrows", function()
    if #detectedTargets == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local cx, cy = ScrW() * 0.5, ScrH() * 0.5
    local radius = math.min(ScrW(), ScrH()) * 0.48

    for _, data in ipairs(detectedTargets) do
        local ent = data.ent
        if not IsValid(ent) then continue end

        local pos = ent:GetPos():ToScreen()
        local angle = math.atan2(pos.y - cy, pos.x - cx)

        local x = cx + math.cos(angle) * radius
        local y = cy + math.sin(angle) * radius

        DrawArrow(x, y, angle)

        local dist = math.floor(ply:GetPos():Distance(ent:GetPos()) / 16)
        local text = dist .. " m"

        local tx = x
        local ty = y + 24

        draw.SimpleText(text, "SenjuSennin_Distance", tx + 1, ty + 1, Color(0,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(text, "SenjuSennin_Distance", tx,     ty,     colWhite,       TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

