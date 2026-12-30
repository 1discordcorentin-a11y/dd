-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/streamer_mode/cl_streamer_mode.lua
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

-- ───────────────────────────────────────────────────────────────

-- Hébergé par arkaia-community.com
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local SETTINGS_FILE = "ark_streamer_mode.txt"
local NW_MODE       = "Ark_StreamerMode"
local NW_LEVEL      = "Ark_StreamerLevel"

-- ── Persistence locale (toggle restaure au prochain spawn)
local function ReadSaved()
    if not file.Exists(SETTINGS_FILE, "DATA") then return false end
    return (file.Read(SETTINGS_FILE, "DATA") or "") == "1"
end

local function WriteSaved(b)
    file.Write(SETTINGS_FILE, b and "1" or "0")
end

-- ── Etat cache : evite GetNWBool 100+ fois/s dans HUDPaint + filtres.
-- Mis a jour via timer leger (1Hz suffit, le mode change rarement) +
-- a chaque toggle local.
local _isStreamer = false

local function refreshCached()
    local lp = LocalPlayer()
    _isStreamer = IsValid(lp) and lp:GetNWBool(NW_MODE, false) or false
end

timer.Create("ARK_Streamer_StateCache", 1, 0, refreshCached)

-- ── Blacklist optimisee : index par 1er char pour eviter le scan
-- lineaire complet a chaque appel. Strings courtes (< 16) testees
-- par sous-string apres car peu nombreuses.
local RAW_PREFIXES = {
    "[XP]", "[Niveau]", "[Salaire]", "[Boutique]", "[Ticket]",
    "[Arkaïa]", "[ARK]", "[Staff]", "[Système]", "[NW]",
    "[Inventaire]", "[HDV]", "[Mission]", "[Daily]", "[Reward]",
    "[Quest]", "[Loot]", "[Recompense]", "[Maintenance]",
    "[Faction]", "[Clan]", "[Voyage]", "[Examen]", "[Skill]",
    "[Reroll]", "[VIP]", "[Premium]", "[Spawn]", "[Server]",
    "[Auction]", "[Tutorial]", "[Tuto]", "[Anim]", "[Animateur]",
    "[Discord]", "[Arkaia VIP]", "[Lien]", "[Vetements]",
    "Boutique :", "Boutique:", "Touche H", "Touche F",
}

local PREFIX_BY_CHAR = {}
do
    for i = 1, #RAW_PREFIXES do
        local p = RAW_PREFIXES[i]
        local c = string.sub(p, 1, 1)
        local bucket = PREFIX_BY_CHAR[c]
        if not bucket then
            bucket = {}
            PREFIX_BY_CHAR[c] = bucket
        end
        bucket[#bucket + 1] = p
    end
end

local SUBSTRINGS_LOWER = {
    "discord.gg", "discord.com",
    "vous recevez", "vous gagnez", "vous avez gagne", "vous avez gagné",
    "+xp", "xp en jouant", "rejoindre le discord", "rejoignez le discord",
}

local function shouldBlock(text)
    if not text or text == "" then return false end

    local bucket = PREFIX_BY_CHAR[string.sub(text, 1, 1)]
    if bucket then
        for i = 1, #bucket do
            local p = bucket[i]
            if string.sub(text, 1, #p) == p then return true end
        end
    end

    -- Substrings necessitent lower-case : on n'y va que si pas de match prefix
    local lower
    for i = 1, #SUBSTRINGS_LOWER do
        local s = SUBSTRINGS_LOWER[i]
        if not lower then lower = string.lower(text) end
        if string.find(lower, s, 1, true) then return true end
    end
    return false
end

-- ── Override chat.AddText (hot path) : court-circuite si pas streamer,
-- iteration varargs sans alloc table.
local _orig_chat_AddText = _orig_chat_AddText or chat.AddText

local function newChatAddText(...)
    if _isStreamer then
        local n = select("#", ...)
        for i = 1, n do
            local v = select(i, ...)
            if isstring(v) and shouldBlock(v) then return end
        end
    end
    return _orig_chat_AddText(...)
end
chat.AddText = newChatAddText

-- IMPORTANT : PAS de re-installation via PostGamemodeLoaded.
-- Re-capturer chat.AddText une fois qu'un autre addon (ex: ark_staff/cl_chat_filter)
-- l'a deja wrappe creait une RECURSION INFINIE :
--   streamerWrap -> _orig(=filterWrap) -> _original(=streamerWrap) -> filterWrap -> ...
-- => stack overflow / crash GMod, declenche au 1er chat.AddText (ex: le message
-- "Mode stream ACTIVE" auto-envoye a la connexion d'un streamer).
-- Le chainage naturel (filterWrap -> streamerWrap -> original) suffit largement :
-- notre filtre tourne quand meme, juste en second. On ne touche plus a chat.AddText.

-- ── Override PrintMessage(HUD_PRINTTALK)
local _orig_PrintMessage = _orig_PrintMessage or PrintMessage
PrintMessage = function(typ, msg)
    if _isStreamer and typ == HUD_PRINTTALK and shouldBlock(msg or "") then return end
    return _orig_PrintMessage(typ, msg)
end

-- ── Override notification.AddLegacy
if notification and notification.AddLegacy then
    local _orig_notif = _orig_notif or notification.AddLegacy
    notification.AddLegacy = function(text, ...)
        if _isStreamer and isstring(text) and shouldBlock(text) then return end
        return _orig_notif(text, ...)
    end
end

-- ── Console clean — net_graph est une commande BLOQUEE par GMod (le watchdog
-- spammait "Command is blocked!" toutes les 5s) : on masque l'element HUD moteur
-- "NetGraph" via HUDShouldDraw tant que le mode streamer est actif. Instantane,
-- se restaure tout seul au toggle off, aucune commande console.
hook.Add("HUDShouldDraw", "ARK_Streamer_NetGraph", function(name)
    if name == "NetGraph" and _isStreamer then
        return false
    end
end)

local CLEAN_CVARS = { "cl_showfps", "cl_showpos" }

local function ForceCleanConsole()
    -- pcall : le lockdown client peut bloquer certaines commandes -> on ne veut
    -- ni erreur ni spam console si une commande est protegee.
    for i = 1, #CLEAN_CVARS do pcall(RunConsoleCommand, CLEAN_CVARS[i], "0") end
end

local function StartWatchdog()
    -- net_graph est couvert par le HUDShouldDraw ci-dessus : plus de watchdog.
end

-- ── Toggle (sync serveur + local + cache)
local _lastLocalToggle = 0
function ARK_STREAMER_Toggle(state)
    -- Anti double-click : 250ms
    local now = SysTime()
    if now - _lastLocalToggle < 0.25 then return end
    _lastLocalToggle = now

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if (lp:GetNWInt(NW_LEVEL, 0) or 0) < 1 then
        chat.AddText(Color(245, 73, 39), "[Streamer] ", color_white,
            "Vous n'avez pas le rang streamer. Demandez au staff.")
        return
    end

    state = state and true or false
    net.Start("ARK_Streamer_Toggle"); net.WriteBool(state); net.SendToServer()
    WriteSaved(state)

    if state then
        _isStreamer = true
        ForceCleanConsole()
        StartWatchdog()
        chat.AddText(Color(245, 73, 39), "[Streamer] ", color_white, "Mode stream ACTIVE.")
    else
        _isStreamer = false
        chat.AddText(Color(95, 185, 125), "[Streamer] ", color_white, "Mode stream DESACTIVE.")
    end
end

-- Permet au serveur de demander un toggle (ex : commande /stream)
net.Receive("ARK_Streamer_ClientToggle", function()
    ARK_STREAMER_Toggle(not _isStreamer)
end)

concommand.Add("ark_streamermode", function(_, _, _, raw)
    raw = string.lower(string.Trim(raw or ""))
    if raw == "1" or raw == "on" or raw == "true" then
        ARK_STREAMER_Toggle(true)
    elseif raw == "0" or raw == "off" or raw == "false" then
        ARK_STREAMER_Toggle(false)
    else
        ARK_STREAMER_Toggle(not _isStreamer)
    end
end)

-- VOLONTAIREMENT PAS d'auto-activation a la connexion.
-- Le mode streamer demarre TOUJOURS OFF ; le joueur l'active manuellement
-- depuis le menu Echap (ou /stream). On ne veut pas qu'il s'enclenche tout
-- seul au char select (c'est ce comportement qui declenchait le message
-- auto + le crash). Simple : OFF par defaut, ON sur action explicite.

-- ── Q menu (Utilities > Arkaia > Mode Streamer)
local LEVEL_LABEL = {
    [0] = "Aucun",
    [1] = "Streamer",
    [2] = "Streamer +",
    [3] = "Streamer Partenaire",
}

hook.Add("PopulateToolMenu", "ARK_Streamer_QMenu", function()
    spawnmenu.AddToolMenuOption("Utilities", "Arkaïa", "ark_streamer_mode",
        "Mode Streamer", "", "", function(panel)
            panel:ClearControls()

            local lp = LocalPlayer()
            local level = IsValid(lp) and (lp:GetNWInt(NW_LEVEL, 0) or 0) or 0

            panel:Help("Statut : " .. (LEVEL_LABEL[level] or "Inconnu"))

            if level < 1 then
                panel:Help("Vous n'avez pas le rang streamer.")
                panel:Help("Demandez au staff (/setstreamer).")
                return
            end

            panel:Help("Le mode streamer cache :")
            panel:Help("  • Messages HRP (//)")
            panel:Help("  • XP, salaire, boutique, Discord")
            panel:Help("  • Notifs staff & tickets")
            panel:Help("  • net_graph / fps / pos")
            panel:Help("Seuls /me, /na, /it restent visibles.")

            local cb = panel:CheckBox("Activer le mode streamer", "")
            cb:SetValue(_isStreamer)
            cb.OnChange = function(_, v) ARK_STREAMER_Toggle(v) end
        end)
end)

-- ── HUD : indicateur discret quand actif. Text size mis en cache,
-- recalcule uniquement si la resolution change.
local _hudCache = { w = 0, h = 0, x = 0, y = 0, scrW = 0 }

local function RecomputeHud()
    surface.SetFont("DermaDefaultBold")
    local tw, th = surface.GetTextSize("● STREAM")
    local pad = 8
    _hudCache.w = tw + pad * 2
    _hudCache.h = th + pad
    _hudCache.x = ScrW() - _hudCache.w - 10
    _hudCache.y = 10
    _hudCache.scrW = ScrW()
end
RecomputeHud()

hook.Add("OnScreenSizeChanged", "ARK_Streamer_HUDRescale", RecomputeHud)

hook.Add("HUDPaint", "ARK_Streamer_HUD", function()
    if not _isStreamer then return end
    if _hudCache.scrW ~= ScrW() then RecomputeHud() end

    surface.SetDrawColor(0, 0, 0, 160)
    surface.DrawRect(_hudCache.x, _hudCache.y, _hudCache.w, _hudCache.h)
    surface.SetFont("DermaDefaultBold")
    surface.SetTextColor(245, 73, 39)
    surface.SetTextPos(_hudCache.x + 8, _hudCache.y + 4)
    surface.DrawText("● STREAM")
end)

