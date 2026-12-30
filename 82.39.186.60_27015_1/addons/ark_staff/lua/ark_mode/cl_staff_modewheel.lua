-- oink.industries
-- lua source: addons/ark_staff/lua/ark_mode/cl_staff_modewheel.lua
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

if not CLIENT then return end

-- ============================================================================
-- ROUE DE MODES STAFF — client : input molette + HUD + confirmation.
--   Scroll (molette)  : ouvre + navigue.
--   Clic gauche       : confirme le mode selectionne.
--   Clic droit / timeout : annule.
-- Remplace le weapon selector GMod par defaut (cache par ailleurs).
-- ============================================================================

local IDLE_TIMEOUT = 2.5

local wheel = {
    open = false,
    index = 1,
    anim = 0,
    lastActivity = 0,
}

local function IsStaffLocal()
    return ARK_STAFF_MODEWHEEL and ARK_STAFF_MODEWHEEL.IsStaff(LocalPlayer())
end

-- Liste affichee : outils staff + outils Keisatsu si le joueur est aussi
-- policier en service.
local function Modes()
    return ARK_STAFF_MODEWHEEL.GetModesFor(LocalPlayer())
end

-- La roue s'ouvre pour un staff OU pour un policier en service (cas du
-- staff-policier : c'est cette roue-la qui porte tout).
local function CanOpen()
    if IsStaffLocal() then return true end
    return (ARK_POLICE_WHEEL and ARK_POLICE_WHEEL.CanUse(LocalPlayer())) and true or false
end

-- Exporte pour que les hooks qui mangent les binds "attack" (melee, stun)
-- laissent passer la chaine tant que la roue est ouverte : sinon l'ordre
-- d'iteration des hooks decide qui gagne le clic de confirmation.
function ARK_STAFF_MODEWHEEL.IsOpen()
    return wheel.open
end

local function CurrentModeIndex()
    local lp = LocalPlayer()
    local list = Modes()
    -- L'outil police prime s'il est sorti, sinon le mode staff.
    local id = lp:GetNWString("Ark_PoliceTool", "mains")
    if id == "mains" then id = lp:GetNWString("Ark_StaffMode", "mains") end
    for i, m in ipairs(list) do
        if m.id == id then return i end
    end
    return #list  -- "mains" par defaut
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
    local n = #Modes()
    wheel.index = ((wheel.index - 1 + dir) % n) + 1
    wheel.lastActivity = CurTime()
end

local function Confirm()
    local mode = Modes()[wheel.index]
    if mode then
        net.Start("ARK_StaffModeWheel_Set")
            net.WriteString(mode.id)
        net.SendToServer()
        LocalPlayer():EmitSound("ui/buttonclickrelease.wav", 55, 130)
    end
    CloseWheel()
end

-- ── Input ───────────────────────────────────────────────────────────────────
hook.Add("PlayerBindPress", "ARK_StaffModeWheel_Input", function(ply, bind, pressed)
    if not pressed then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if not CanOpen() then return end
    if gui.IsGameUIVisible() then return end
    if IsValid(ARK_MENU and ARK_MENU.Current) then return end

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

-- Fermeture auto apres inactivite.
hook.Add("Think", "ARK_StaffModeWheel_Timeout", function()
    if not wheel.open then return end
    if CurTime() - wheel.lastActivity > IDLE_TIMEOUT then
        CloseWheel()
    end
end)

-- ── HUD : liste verticale ancree a DROITE, item selectionne centre + prominent,
--    les autres estompes par la distance, fondu d'entree/sortie ──
surface.CreateFont("Ark.StaffWheel.Sel",  { font = "Roboto", size = 30, weight = 600, antialias = true })
surface.CreateFont("Ark.StaffWheel.Item", { font = "Roboto", size = 22, weight = 500, antialias = true })

local COL_SEL_TXT = Color(255, 255, 255)
local COL_DIM_TXT = Color(205, 214, 226)
local COL_ACCENT  = Color(64, 142, 224)

hook.Add("HUDPaint", "ARK_StaffModeWheel_Draw", function()
    wheel.anim = Lerp(FrameTime() * 10, wheel.anim, wheel.open and 1 or 0)
    if wheel.anim < 0.01 then return end

    local a = wheel.anim
    local modes = Modes()
    local sc = ScrH() / 1080

    local rightX = ScrW() - 48 * sc + (1 - a) * 40 * sc  -- glisse depuis la droite
    local cy = ScrH() * 0.5
    local spacing = 54 * sc

    for i, m in ipairs(modes) do
        local off = i - wheel.index
        local selected = (off == 0)
        local y = cy + off * spacing
        local opacity = selected and 1 or math.max(0.28, 1 - math.abs(off) * 0.42)

        local font = selected and "Ark.StaffWheel.Sel" or "Ark.StaffWheel.Item"
        local col = selected and COL_SEL_TXT or COL_DIM_TXT

        draw.SimpleText(m.label, font, rightX, y,
            Color(col.r, col.g, col.b, 255 * opacity * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        -- Barre accent contre le bord droit pour l'item selectionne.
        if selected then
            surface.SetDrawColor(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 255 * a)
            surface.DrawRect(ScrW() - 30 * sc, y - 17 * sc, 4 * sc, 34 * sc)
        end
    end
end)

