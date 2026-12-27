-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/sh_theme.lua
-- Graphic charter (v1). Single source of truth for every UI: the Lua HUD code AND the HTML menus.
-- HTML UIs receive these values as CSS variables (see !lib/cl_ui.lua), so change a color here only.
JailBreak.Theme = {
    colors = {
        ["bg-900"]    = "#0E1216",
        ["bg-800"]    = "#161C22",
        ["bg-700"]    = "#222A32",
        ["hud-scrim"] = "rgba(14,18,22,0.72)",
        ["line"]      = "#2E3842",
        ["ink"]       = "#E8EDF2",
        ["ink-muted"] = "#8F9CA9",
        ["prisoner"]  = "#F28C28",
        ["guard"]     = "#4C94FF",
        ["escaped"]   = "#E5383B", -- red: very visible for guards (user choice 2026-12-13)
        ["success"]   = "#7CD652", -- positive feedback (money, heal, action done), not a team
        ["armor"]     = "#5AB4FF", -- Kevlar: blue (user choice 2026-12-14)
        ["alert"]     = "#FF5A5F",
        ["warning"]   = "#F5C542",
        ["on-role"]   = "#0E1216",
        ["squad-1"]   = "#36C5D6", -- squad colors (dot, marker): one per place in the squad
        ["squad-2"]   = "#B07CFF",
        ["squad-3"]   = "#FF6FAE",
    },
    -- Below this value health turns to the alert color.
    lowHealth = 25,
    -- Below this fraction of the magazine the ammo counter turns to the warning color.
    lowAmmo = 0.25,
}

-- Theme key of a team ("prisoner", "guard", "escaped").
function JailBreak:TeamThemeKey(teamid)
    if teamid == TEAM_GUARD then return "guard" end
    if teamid == TEAM_ESCAPED then return "escaped" end
    return "prisoner"
end

-- Theme color as a Lua Color, for what is drawn in Lua (3D2D). Accepts "#RRGGBB" and "rgba(r,g,b,a)".
local colorCache = {}
function JailBreak:ThemeColor(key, alpha)
    local cacheKey = key .. "|" .. tostring(alpha)
    if colorCache[cacheKey] then return colorCache[cacheKey] end
    local v = self.Theme.colors[key] or "#FFFFFF"
    local c
    local r, g, b = v:match("^#(%x%x)(%x%x)(%x%x)$")
    if r then
        c = Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), alpha or 255)
    else
        local rr, gg, bb, aa = v:match("rgba%((%d+),(%d+),(%d+),([%d%.]+)%)")
        c = Color(tonumber(rr) or 255, tonumber(gg) or 255, tonumber(bb) or 255, alpha or math.floor((tonumber(aa) or 1) * 255))
    end
    colorCache[cacheKey] = c
    return c
end

