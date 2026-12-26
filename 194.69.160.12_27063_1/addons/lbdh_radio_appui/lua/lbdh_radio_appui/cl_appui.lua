-- oink.industries
-- lua source: addons/lbdh_radio_appui/lua/lbdh_radio_appui/cl_appui.lua
LBDH_RadioAppui = LBDH_RadioAppui or {}

local C = LBDH_RadioAppui.Config

LBDH_RadioAppui.ClientCibles = LBDH_RadioAppui.ClientCibles or {}
LBDH_RadioAppui.FumiProchain = LBDH_RadioAppui.FumiProchain or 0

-- Tahoma partout (choix validé sur le calculateur d'artillerie : une seule famille).
surface.CreateFont("LBDH_Radio_Hint",  { font = "Tahoma", size = 19, weight = 700, extended = true })
surface.CreateFont("LBDH_Radio_Small", { font = "Tahoma", size = 15, weight = 700, extended = true })

local OR      = Color(210, 160, 50)
local TEXTE   = Color(230, 230, 230)
local GRIS    = Color(160, 160, 160)
local ROUGE   = Color(220, 80, 70)
local OMBRE   = Color(0, 0, 0, 230)

--[[---------------------------------------------------------------------------
    Réception
-----------------------------------------------------------------------------]]

net.Receive("LBDH_RadioAppui_Cibles", function()
    local liste = {}
    for _ = 1, net.ReadUInt(4) do
        liste[#liste + 1] = {
            id  = net.ReadUInt(16),
            pos = net.ReadVector(),
            nom = net.ReadString(),
            sid = net.ReadString(),
            fin = CurTime() + net.ReadUInt(10),
        }
    end
    LBDH_RadioAppui.ClientCibles = liste
end)

net.Receive("LBDH_RadioAppui_Fumi", function()
    LBDH_RadioAppui.FumiProchain = net.ReadFloat()
end)

-- Cibles encore valables, la plus récente en dernier.
function LBDH_RadioAppui.Cibles()
    local out = {}
    for _, c in ipairs(LBDH_RadioAppui.ClientCibles or {}) do
        if c.fin > CurTime() then out[#out + 1] = c end
    end
    return out
end

-- La plus récente (celle qui est entourée en or sur la carte du calculateur).
function LBDH_RadioAppui.DerniereCible()
    local liste = LBDH_RadioAppui.Cibles()
    return liste[#liste]
end

local function Metres(a, b) return math.Round(a:Distance(b) * 0.01905) end

local function Chrono(s)
    s = math.max(math.ceil(s), 0)
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- LBDH entr : pendant son exercice de tir réglé (lbdh_entrainements, module artillerie), l'élève ne voit ni la
-- distance des jumelles, ni les repères et cercles exacts des cibles radio (ils donneraient la réponse). Rien ne
-- change pour les autres joueurs. Lu à chaque image : marche quel que soit l'ordre de chargement des addons.
local function MasqueEntr()
    return LBDH_ENTR ~= nil and LBDH_ENTR.ArtiMasquer ~= nil and LBDH_ENTR.ArtiMasquer() == true
end

--[[---------------------------------------------------------------------------
    Aide dans les jumelles
-----------------------------------------------------------------------------]]

function LBDH_RadioAppui.DrawOverlay(swep)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local w, h = ScrW(), ScrH()
    local cx, cy = w * 0.5, h * 0.5

    -- Réticule de désignation : quatre équerres, comme les jumelles de la reco.
    local col = Color(255, 225, 130, 200)
    surface.SetDrawColor(col)
    local gap, len, thick = 14, 9, 2
    surface.DrawRect(cx - gap - len, cy - thick * 0.5, len, thick)
    surface.DrawRect(cx + gap,       cy - thick * 0.5, len, thick)
    surface.DrawRect(cx - thick * 0.5, cy - gap - len, thick, len)
    surface.DrawRect(cx - thick * 0.5, cy + gap,       thick, len)

    if not LBDH_RadioAppui.EstRadio(ply) then
        draw.SimpleTextOutlined("Appui réservé au radio d'escouade", "LBDH_Radio_Hint",
            cx, cy + 90, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE)
        return
    end

    -- Distance du point visé.
    local tr = ply:GetEyeTrace()
    if tr.Hit and not tr.HitSky and not MasqueEntr() then   -- LBDH entr : distance masquée pendant l'exercice
        draw.SimpleTextOutlined(Metres(ply:GetShootPos(), tr.HitPos) .. " m", "LBDH_Radio_Small",
            cx, cy + 38, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE)
    end

    draw.SimpleTextOutlined("[R]  Désigner la cible à l'artillerie", "LBDH_Radio_Hint",
        cx, cy + 90, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE)

    local reste = (LBDH_RadioAppui.FumiProchain or 0) - CurTime()
    if reste > 0 then
        draw.SimpleTextOutlined("[E]  Fumigène dans " .. Chrono(reste), "LBDH_Radio_Hint",
            cx, cy + 118, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE)
        return
    end

    draw.SimpleTextOutlined("[E maintenu]  Demander un fumigène", "LBDH_Radio_Hint",
        cx, cy + 118, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, OMBRE)

    -- Jauge de maintien, sous la ligne (même calcul que le SWEP).
    if ply:KeyDown(IN_USE) then
        swep.LBDH_HudMaintien = swep.LBDH_HudMaintien or CurTime()
        local p = math.Clamp((CurTime() - swep.LBDH_HudMaintien) / C.FumiMaintien, 0, 1)
        local bw, bh = 220, 4
        draw.RoundedBox(2, cx - bw / 2, cy + 134, bw, bh, Color(40, 40, 45, 200))
        draw.RoundedBox(2, cx - bw / 2, cy + 134, bw * p, bh, OR)
    else
        swep.LBDH_HudMaintien = nil
    end
end

--[[---------------------------------------------------------------------------
    Repères en jeu : chez les artilleurs et chez le radio qui a désigné
-----------------------------------------------------------------------------]]

local function VoitLesCibles(ply)
    if LBDH_RadioAppui.EstArtilleur(ply) or LBDH_RadioAppui.EstRadio(ply) then return true end
    return false
end

hook.Add("HUDPaint", "LBDH_RadioAppui_Reperes", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not VoitLesCibles(ply) then return end
    if MasqueEntr() then return end   -- LBDH entr : pas de repère exact pendant l'exercice

    local cibles = LBDH_RadioAppui.Cibles()
    if #cibles == 0 then return end

    local monSid = ply:SteamID64()
    local eye = EyePos()
    for _, c in ipairs(cibles) do
        -- Le radio ne voit que la sienne ; l'artilleur les voit toutes.
        if LBDH_RadioAppui.EstArtilleur(ply) or c.sid == monSid then
            local sp = (c.pos + Vector(0, 0, 40)):ToScreen()
            if sp.visible then
                local x, y = sp.x, sp.y
                local clign = (c.fin - CurTime() < 10) and (math.floor(CurTime() * 3) % 2 == 0)
                if not clign then
                    local r = 9
                    surface.SetDrawColor(OMBRE)
                    draw.NoTexture()
                    surface.DrawPoly({ {x = x, y = y - r - 2}, {x = x + r + 2, y = y}, {x = x, y = y + r + 2}, {x = x - r - 2, y = y} })
                    surface.SetDrawColor(OR)
                    surface.DrawPoly({ {x = x, y = y - r}, {x = x + r, y = y}, {x = x, y = y + r}, {x = x - r, y = y} })
                end
                draw.SimpleTextOutlined("CIBLE RADIO · " .. c.nom, "LBDH_Radio_Small", x, y - 16, OR,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, OMBRE)
                draw.SimpleTextOutlined(Metres(eye, c.pos) .. " m", "LBDH_Radio_Small", x, y + 14, TEXTE,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, OMBRE)
            end
        end
    end
end)

--[[---------------------------------------------------------------------------
    Calculateur d'artillerie : points entourés sur la carte tactique
    (hook ArtilleryComputer.PaintMap, appelé par cl_map_panel.lua). Aucun report
    automatique dans le calculateur : le servant pointe lui-même sur le cercle.
-----------------------------------------------------------------------------]]

local HALO = Color(0, 0, 0, 150)

hook.Add("ArtilleryComputer.PaintMap", "LBDH_RadioAppui_Carte", function(map, w, h)
    if MasqueEntr() then return end   -- LBDH entr : pas de cercle au point exact pendant l'exercice
    local cibles = LBDH_RadioAppui.Cibles()
    if #cibles == 0 then return end

    local UI = ArtilleryComputer and ArtilleryComputer.UI
    local Px = UI and UI.Px or function(v) return v end
    local derniere = cibles[#cibles]
    for _, c in ipairs(cibles) do
        local x, y = map:WorldToScreen(c.pos)
        if x and y then
            local recente = c == derniere
            local col = recente and OR or GRIS
            local r = Px(recente and 15 or 11)
            if UI and UI.Circle then
                UI.Circle(x, y, r, r, HALO, 4)
                UI.Circle(x, y, r, r, col, 2)
                UI.Disc(x, y, Px(2.5), Px(2.5), col)
                -- la plus récente appelle l'œil : un second cercle s'élargit et s'efface
                if recente then
                    local p = (CurTime() % 1.6) / 1.6
                    UI.Circle(x, y, r + Px(15) * p, r + Px(15) * p, ColorAlpha(OR, 200 * (1 - p)), 2)
                end
            else
                surface.DrawCircle(x, y, r, col.r, col.g, col.b, 255)
            end
            draw.SimpleTextOutlined(c.nom, "LBDH_Radio_Small", x + r + Px(6), y, col,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, OMBRE)
        end
    end
end)

