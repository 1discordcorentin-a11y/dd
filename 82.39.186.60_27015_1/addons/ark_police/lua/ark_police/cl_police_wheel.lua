-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_wheel.lua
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

-- Roue d'outils Keisatsu — client : molette pour ouvrir/naviguer, clic gauche
-- pour confirmer, clic droit ou inactivité pour annuler. Même rendu que la
-- roue de modes staff (liste ancrée à droite), aux couleurs de la police.

if not CLIENT then return end

-- La validation ne peut PAS dépendre du clic gauche : plusieurs hooks
-- PlayerBindPress (melee, stun) interceptent déjà les binds "attack" et le
-- premier qui répond arrête la chaîne — dans un ordre non déterministe. On
-- valide donc au relâchement de la molette (court délai), le clic gauche ne
-- servant que d'accélérateur quand il nous parvient.
local CONFIRM_DELAY = 0.45
local IDLE_TIMEOUT = 2.5

local wheel = {
    open = false,
    index = 1,
    anim = 0,
    lastActivity = 0,
}

local function CanUseLocal()
    return ARK_POLICE_WHEEL and ARK_POLICE_WHEEL.CanUse(LocalPlayer())
end

-- Exporté pour que les hooks qui mangent les binds "attack" (melee, stun)
-- puissent laisser passer tant que la roue est ouverte.
function ARK_POLICE_WHEEL.IsOpen()
    return wheel.open
end

local function CurrentModeIndex()
    local id = LocalPlayer():GetNWString("Ark_PoliceTool", "mains")
    for i, m in ipairs(ARK_POLICE_WHEEL.Modes) do
        if m.id == id then return i end
    end
    return #ARK_POLICE_WHEEL.Modes   -- "mains" par défaut
end

local function OpenWheel()
    wheel.open = true
    wheel.index = CurrentModeIndex()
    wheel.lastActivity = CurTime()
end

local function CloseWheel()
    wheel.open = false
end

local function Navigate(dir)
    local n = #ARK_POLICE_WHEEL.Modes
    wheel.index = ((wheel.index - 1 + dir) % n) + 1
    wheel.lastActivity = CurTime()
end

local function Confirm()
    local mode = ARK_POLICE_WHEEL.Modes[wheel.index]
    -- Déjà sur ce mode : on ne renvoie rien, sinon le serveur ferait un
    -- strip + re-give qui fait clignoter l'arme en main pour rien.
    if mode and mode.id == LocalPlayer():GetNWString("Ark_PoliceTool", "mains") then
        CloseWheel()
        return
    end
    if mode then
        net.Start("ArkPolice_Wheel_Set")
            net.WriteString(mode.id)
        net.SendToServer()
        LocalPlayer():EmitSound("ui/buttonclickrelease.wav", 55, 130)
    end
    CloseWheel()
end

-- ── Input ───────────────────────────────────────────────────────────────────
-- Priorité au staff : un membre du staff garde SA roue (physgun/toolgun), on ne
-- lui vole pas la molette même s'il est aussi policier.
hook.Add("PlayerBindPress", "ArkPolice_Wheel_Input", function(ply, bind, pressed)
    if not pressed then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if not CanUseLocal() then return end
    -- Un staff a SA roue, qui embarque deja les outils Keisatsu (GetModesFor) :
    -- on ne lui en ouvre pas une seconde par-dessus.
    if ARK_STAFF_MODEWHEEL and ARK_STAFF_MODEWHEEL.IsStaff(ply) then return end
    if gui.IsGameUIVisible() then return end
    if IsValid(ARK_MENU and ARK_MENU.Current) then return end
    if ply:GetNWBool("Ark_Cuffed", false) then return end   -- menotté : rien en main

    if bind == "invprev" then
        if not wheel.open then OpenWheel() else Navigate(-1) end
        return true
    elseif bind == "invnext" then
        if not wheel.open then OpenWheel() else Navigate(1) end
        return true
    end

    if not wheel.open then return end

    if bind == "+attack" then
        Confirm()
        return true
    elseif bind == "+attack2" then
        CloseWheel()
        return true
    end
end)

hook.Add("Think", "ArkPolice_Wheel_Timeout", function()
    if not wheel.open then return end
    local idle = CurTime() - wheel.lastActivity
    -- Validation automatique peu après le dernier cran de molette : c'est le
    -- chemin FIABLE (le clic gauche peut être avalé par un autre hook).
    if idle > CONFIRM_DELAY then
        Confirm()
        return
    end
    if idle > IDLE_TIMEOUT then
        CloseWheel()
    end
end)

-- ── HUD ─────────────────────────────────────────────────────────────────────
surface.CreateFont("Ark.PoliceWheel.Sel",  { font = "Roboto", size = 30, weight = 600, antialias = true })
surface.CreateFont("Ark.PoliceWheel.Item", { font = "Roboto", size = 22, weight = 500, antialias = true })
surface.CreateFont("Ark.PoliceWheel.Tag",  { font = "Roboto", size = 16, weight = 500, antialias = true })

local COL_SEL_TXT = Color(255, 255, 255)
local COL_DIM_TXT = Color(205, 214, 226)
local COL_ACCENT  = Color(230, 168, 60)    -- or lanterne, identité Keisatsu
local COL_TAG     = Color(230, 168, 60, 190)

-- Scratchs mutees en place : une par site de draw, jamais d'alloc par frame
-- (et l'item est dessine N fois par frame). Cf. OPTIMISATION.md §2.
local SCR_TAG  = Color(COL_TAG.r, COL_TAG.g, COL_TAG.b, COL_TAG.a)
local SCR_ITEM = Color(255, 255, 255, 255)

hook.Add("HUDPaint", "ArkPolice_Wheel_Draw", function()
    -- Roue fermee et fondu termine : le hook ne coute plus rien.
    if not wheel.open and wheel.anim == 0 then return end

    wheel.anim = Lerp(FrameTime() * 10, wheel.anim, wheel.open and 1 or 0)
    if wheel.anim < 0.01 then
        -- Snap seulement a la fermeture, sinon l'early-out ne se declenche
        -- jamais. Roue ouverte : on laisse le fondu d'ouverture demarrer.
        if not wheel.open then wheel.anim = 0 end
        return
    end

    local a = wheel.anim
    local modes = ARK_POLICE_WHEEL.Modes
    local sc = ScrH() / 1080

    local rightX = ScrW() - 48 * sc + (1 - a) * 40 * sc   -- glisse depuis la droite
    local cy = ScrH() * 0.5
    local spacing = 54 * sc

    SCR_TAG.a = COL_TAG.a * a
    draw.SimpleText("KEISATSU", "Ark.PoliceWheel.Tag", rightX,
        cy - (#modes * 0.5 + 0.9) * spacing,
        SCR_TAG, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    for i, m in ipairs(modes) do
        local off = i - wheel.index
        local selected = (off == 0)
        local y = cy + off * spacing
        local opacity = selected and 1 or math.max(0.28, 1 - math.abs(off) * 0.42)

        local font = selected and "Ark.PoliceWheel.Sel" or "Ark.PoliceWheel.Item"
        local col = selected and COL_SEL_TXT or COL_DIM_TXT

        SCR_ITEM.r, SCR_ITEM.g, SCR_ITEM.b = col.r, col.g, col.b
        SCR_ITEM.a = 255 * opacity * a
        draw.SimpleText(m.label, font, rightX, y,
            SCR_ITEM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        if selected then
            surface.SetDrawColor(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 255 * a)
            surface.DrawRect(ScrW() - 30 * sc, y - 17 * sc, 4 * sc, 34 * sc)
        end
    end
end)

