-- oink.industries
-- lua source: addons/ld_fps_booster/lua/autorun/client/cl_ld_fps_booster.lua
LDFPSBooster = LDFPSBooster or { original = {} }
local state = LDFPSBooster
local prefix = "ld_fps_booster."

local options = {
    {
        id = "multicore", label = "Rendu multicœur", default = true,
        commands = { gmod_mcore_test = 1, mat_queue_mode = -1, r_queued_ropes = 1 }
    },
    {
        id = "depth", label = "Optimisation de la profondeur", default = true,
        commands = { r_fastzreject = -1 }
    },
    {
        id = "sky", label = "Masquer le décor du ciel 3D",
        commands = { r_3dsky = 0 }
    },
    {
        id = "sprays", label = "Réduire la durée des sprays",
        commands = { r_spray_lifetime = 0 }
    },
    {
        id = "debris", label = "Réduire les débris et fragments",
        commands = { cl_phys_props_enable = 0, cl_phys_props_max = 0, violence_agibs = 0, violence_hgibs = 0 }
    },
    {
        id = "counter", label = "Afficher le compteur de FPS",
        commands = { cl_showfps = 1 }
    }
}

-- Renvoie une ConVar locale modifiable pendant une partie, ou nil.
-- name: string
local function writableConVar(name)
    local cv = GetConVar(name)
    if not cv then return end

    local flags = bit.bor(FCVAR_REPLICATED, FCVAR_CHEAT, FCVAR_NOT_CONNECTED, FCVAR_SPONLY)
    if bit.band(cv:GetFlags(), flags) ~= 0 then return end
    return cv
end

-- Applique ou restaure les commandes d'un groupe. option: table, enabled: boolean.
local function applyOption(option, enabled)
    for name, target in pairs(option.commands) do
        local cv = writableConVar(name)
        local original = state.original[name]
        if cv and enabled then
            if cv:GetFloat() ~= target then
                state.original[name] = original or cv:GetString()
                RunConsoleCommand(name, tostring(target))
            end
        elseif original ~= nil then
            -- Respecte une modification manuelle effectuée depuis l'application.
            if cv and cv:GetFloat() == target then
                RunConsoleCommand(name, original)
            end
            state.original[name] = nil
        end
    end
end

-- Lit une préférence locale. id: string, default: boolean ou nil. Retour: boolean.
local function isEnabled(id, default)
    return cookie.GetNumber(prefix .. id, default and 1 or 0) == 1
end

-- Synchronise les groupes avec l'interrupteur principal et les préférences locales.
local function applyPreferences()
    local enabled = isEnabled("enabled", true)
    for _, option in ipairs(options) do
        applyOption(option, enabled and isEnabled(option.id, option.default))
    end
end

-- Construit les réglages dans un panneau LDUI. parent: Panel. Retour: Panel ou nil.
function LDFPSBooster.BuildPanel(parent)
    local LDUI = _G.LDUI
    if not LDUI or not LDUI.Toggle then return end
    local root = vgui.Create("DPanel", parent)
    root:Dock(FILL)
    root:SetPaintBackground(false)

    local master = LDUI.Toggle(root, "Activer le booster", isEnabled("enabled", true), function(enabled)
        cookie.Set(prefix .. "enabled", enabled and "1" or "0")
        applyPreferences()
    end)
    master:Dock(TOP)
    master:SetTall(LDUI.S(44))
    master:DockMargin(0, 0, 0, LDUI.S(8))

    local scroll = vgui.Create("DScrollPanel", root)
    scroll:Dock(FILL)
    LDUI.StyleScroll(scroll)

    for _, option in ipairs(options) do
        local available = false
        for name in pairs(option.commands) do
            if writableConVar(name) then
                available = true
                break
            end
        end
        if available then
            local row = LDUI.Toggle(scroll:GetCanvas(), option.label, isEnabled(option.id, option.default), function(enabled)
                cookie.Set(prefix .. option.id, enabled and "1" or "0")
                applyOption(option, enabled and isEnabled("enabled", true))
            end)
            row:Dock(TOP)
            row:SetTall(LDUI.S(42))
            row:DockMargin(0, 0, LDUI.S(8), LDUI.S(4))
        end
    end
    return root
end

-- Affiche les réglages dans une fenêtre autonome.
local function openMenu()
    local LDUI = _G.LDUI
    if not LDUI or not LDUI.Frame then
        MsgN("[LD FPS Booster] LDUI is unavailable.")
        return
    end
    if IsValid(state.menu) then state.menu:Remove() end

    local menu = LDUI.Frame({
        title = "Optimisation des FPS",
        overline = "PERFORMANCES",
        bevel = true,
        menuIdle = false,
        wFrac = 0.42,
        hFrac = 0.54,
        minW = 460,
        maxW = 800,
        minH = 420,
        maxH = 560
    })
    state.menu = menu
    LDFPSBooster.BuildPanel(menu._content)
end

concommand.Add("ld_fps_booster", openMenu)
hook.Add("InitPostEntity", "LDFPSBooster.Apply", applyPreferences)
hook.Add("ShutDown", "LDFPSBooster.Restore", function()
    for _, option in ipairs(options) do
        applyOption(option, false)
    end
end)
hook.Add("OnScreenSizeChanged", "LDFPSBooster.Resize", function()
    if IsValid(state.menu) and not state.menu._closing then openMenu() end
end)

-- Recharge aussi les préférences après un rafraîchissement Lua en cours de partie.
if IsValid(LocalPlayer()) then applyPreferences() end

