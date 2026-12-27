-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_settings.lua
--[[
    lovelyHud – Layout + theme settings

    Which settings the HUD uses:
      1. while the editor is open: the editor's working copy
      2. the player's own settings (data/lovelyhud/settings.json), if players edit their own HUD
         in this gamemode (sh_config.lua "Editing")
      3. the server default an admin saved
      4. the built-in default below
]]

local FILE = "lovelyhud/settings.json"

-- Parts of the screen besides the HUD rows that can hide while you sit in a vehicle (the rows can too).
-- The editor shows "Hide " + the label, translated as a whole (lang/de.lua).
LovelyHud.VehicleParts = {
    { id = "killfeed", label = "Kill feed" },
    { id = "notify", label = "Pop-ups" },
    { id = "voice", label = "Who's talking" },
    { id = "chat", label = "Chat messages" },
    { id = "banners", label = "Agenda and banners", darkrp = true },
    { id = "announce", label = "Area names" },
}

local function IsVehiclePart(id)
    for _, part in ipairs(LovelyHud.VehicleParts) do
        if part.id == id then return true end
    end
    return false
end

-- Boxes are anchored to a side of the screen (ax/ay: 0 = left/top, 0.5 = center, 1 = right/bottom)
-- and offset from it in pixels at 1080p (ox/oy). w is the box width, modules are its rows.
function LovelyHud.BuiltinDefault()
    return {
        theme = LovelyHud.Config.DefaultTheme,
        minimal = false, -- smaller, tidier boxes
        notifications = true, -- pop-ups from GMod, DarkRP and the admin mod
        notifyPosition = "bottom", -- "top" or "bottom", at the right edge
        vehicleMove = true, -- in a vehicle the bottom left boxes move up, out of the way of speedometers
        vehicleHidden = {}, -- rows and parts (LovelyHud.VehicleParts) hidden while in a vehicle
        announceLocation = true, -- an area's name fades in when you walk into it (cl_locations.lua)
        customThemes = {},
        panels = {
            { ax = 0, ay = 1, ox = 24, oy = -24, w = 320, modules = { "name", "job", "location", "money", "health", "armor" } },
            { ax = 1, ay = 1, ox = -24, oy = -24, w = 220, modules = { "ammo" } },
        },
    }
end

------------------------------------------------------------------------
-- Cleaning up loaded data, so a broken file can't break the HUD
------------------------------------------------------------------------

local function SnapAnchor(v)
    v = tonumber(v) or 0
    return v < 0.25 and 0 or v > 0.75 and 1 or 0.5
end

local function ReadColor(c, fallback)
    local function channel(v, default)
        v = tonumber(v)
        return v and math.Clamp(math.Round(v), 0, 255) or default
    end

    c = istable(c) and c or fallback
    return Color(channel(c.r, fallback.r), channel(c.g, fallback.g), channel(c.b, fallback.b), channel(c.a, fallback.a))
end

function LovelyHud.SanitizeSettings(data)
    if not istable(data) then return LovelyHud.BuiltinDefault() end

    local out = {
        theme = isstring(data.theme) and data.theme or LovelyHud.Config.DefaultTheme,
        minimal = data.minimal == true,
        notifications = data.notifications ~= false, -- on unless someone turned them off
        notifyPosition = data.notifyPosition == "top" and "top" or "bottom",
        vehicleMove = data.vehicleMove ~= false,
        announceLocation = data.announceLocation ~= false,
        vehicleHidden = {},
        customThemes = {},
        panels = {},
    }

    for _, id in ipairs(istable(data.vehicleHidden) and data.vehicleHidden or {}) do
        if isstring(id) and (LovelyHud.Modules[id] or IsVehiclePart(id)) and not table.HasValue(out.vehicleHidden, id) then
            table.insert(out.vehicleHidden, id)
        end
    end

    local base = LovelyHud.Themes.Lovely
    for name, theme in pairs(istable(data.customThemes) and data.customThemes or {}) do
        if istable(theme) then
            local colors = istable(theme.Colors) and theme.Colors or {}
            local clean = {
                Style = LovelyHud.Styles[theme.Style] and theme.Style or "soft",
                Radius = math.Clamp(tonumber(theme.Radius) or base.Radius, 0, 24),
                Colors = {},
            }

            for key, fallback in pairs(base.Colors) do
                clean.Colors[key] = ReadColor(colors[key], fallback)
            end

            out.customThemes[tostring(name)] = clean
        end
    end

    local used = {}
    for _, panel in ipairs(istable(data.panels) and data.panels or {}) do
        if istable(panel) and istable(panel.modules) then
            local clean = {
                ax = SnapAnchor(panel.ax), ay = SnapAnchor(panel.ay),
                ox = tonumber(panel.ox) or 0, oy = tonumber(panel.oy) or 0,
                w = math.Clamp(tonumber(panel.w) or 300, 140, 700),
                modules = {},
            }

            for _, id in ipairs(panel.modules) do
                if LovelyHud.Modules[id] and not used[id] then
                    used[id] = true
                    table.insert(clean.modules, id)
                end
            end

            if #clean.modules > 0 then table.insert(out.panels, clean) end
        end
    end

    return out
end

------------------------------------------------------------------------
-- Which settings are active
------------------------------------------------------------------------

local builtin = LovelyHud.BuiltinDefault()

function LovelyHud.GetSettings()
    if LovelyHud.Editing then return LovelyHud.Editing end
    if LovelyHud.Personal and LovelyHud.PlayersCanEdit() then return LovelyHud.Personal end
    return LovelyHud.ServerDefault or builtin
end

function LovelyHud.GetTheme(settings)
    return settings.customThemes[settings.theme]
        or LovelyHud.Themes[settings.theme]
        or LovelyHud.Themes[LovelyHud.Config.DefaultTheme]
        or LovelyHud.Themes.Lovely
end

-- Whether a row (e.g. "hunger") is part of the HUD in use
function LovelyHud.LayoutHas(id)
    for _, panel in ipairs(LovelyHud.GetSettings().panels) do
        for _, m in ipairs(panel.modules) do
            if m == id then return true end
        end
    end
    return false
end

------------------------------------------------------------------------
-- Theme codes: a theme as one line of text, to copy and share
------------------------------------------------------------------------

local CODE_PREFIX = "LH1:"
-- colors in a fixed order (new colors only ever go at the end, so old codes keep working)
local CODE_COLORS = {
    "Background", "Text", "TextDim", "Track", "Health", "HealthGhost", "Armor", "ArmorGhost",
    "Money", "License", "Accent", "LowAmmo", "Hunger",
}

function LovelyHud.ThemeCode(name, theme)
    local hex = {}
    for i, key in ipairs(CODE_COLORS) do
        local c = theme.Colors[key] or LovelyHud.Themes.Lovely.Colors[key]
        hex[i] = string.format("%02x%02x%02x%02x", c.r, c.g, c.b, c.a)
    end
    local json = util.TableToJSON({ n = name, s = theme.Style or "soft", r = theme.Radius, c = table.concat(hex) })
    return CODE_PREFIX .. (string.gsub(util.Base64Encode(json), "%s", ""))
end

-- Returns the name and the theme, or nothing when the code doesn't work
function LovelyHud.ReadThemeCode(code)
    code = string.gsub(code or "", "%s", "")
    if string.sub(code, 1, #CODE_PREFIX) ~= CODE_PREFIX then return end

    local json = util.Base64Decode(string.sub(code, #CODE_PREFIX + 1))
    local data = isstring(json) and util.JSONToTable(json)
    if not istable(data) or not isstring(data.c) then return end

    local colors = {}
    for i, key in ipairs(CODE_COLORS) do
        local hex = string.sub(data.c, i * 8 - 7, i * 8)
        if string.match(hex, "^%x%x%x%x%x%x%x%x$") then
            local function channel(at) return tonumber(string.sub(hex, at, at + 1), 16) end
            colors[key] = { r = channel(1), g = channel(3), b = channel(5), a = channel(7) }
        end
    end
    if not colors.Background or not colors.Text then return end

    -- cleaned like a saved theme
    local clean = LovelyHud.SanitizeSettings({ customThemes = { shared = { Style = data.s, Radius = data.r, Colors = colors } } })
    local name = isstring(data.n) and string.sub(string.Trim(data.n), 1, 40) or ""
    return name ~= "" and name or LovelyHud.L"Shared theme", clean.customThemes.shared
end

------------------------------------------------------------------------
-- The player's own settings
------------------------------------------------------------------------

function LovelyHud.LoadPersonal()
    local raw = file.Read(FILE, "DATA")
    LovelyHud.Personal = raw and LovelyHud.SanitizeSettings(util.JSONToTable(raw)) or nil
end

function LovelyHud.SavePersonal(settings)
    file.CreateDir("lovelyhud")
    file.Write(FILE, util.TableToJSON(settings, true))
    LovelyHud.Personal = table.Copy(settings)
end

function LovelyHud.ResetPersonal()
    if file.Exists(FILE, "DATA") then file.Delete(FILE) end
    LovelyHud.Personal = nil
end

LovelyHud.LoadPersonal()

------------------------------------------------------------------------
-- Server default
------------------------------------------------------------------------

net.Receive("lovelyhud_default", function()
    local raw = net.ReadString()
    LovelyHud.ServerDefault = raw ~= "" and LovelyHud.SanitizeSettings(util.JSONToTable(raw)) or nil
end)

hook.Add("InitPostEntity", "LovelyHud_RequestDefault", function()
    net.Start("lovelyhud_request")
    net.SendToServer()
end)

-- Admins only (the server checks again). Sends the layout plus the selected theme.
function LovelyHud.SendServerDefault(settings)
    local data = table.Copy(settings)
    local selected = data.customThemes[data.theme]
    data.customThemes = selected and { [data.theme] = selected } or {}

    net.Start("lovelyhud_setdefault")
    net.WriteString(util.TableToJSON(data))
    net.SendToServer()
end

function LovelyHud.ClearServerDefault()
    net.Start("lovelyhud_setdefault")
    net.WriteString("")
    net.SendToServer()
end

