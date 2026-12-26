-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_scale.lua
--[[ Échelle unique basée sur la hauteur d'écran, référence 1080p.
     Plancher à 0,8 (le petit texte reste lisible en 720p), puis réglage du joueur (préférence ui.scale, de 0,75 à 1,5). ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

local REF_H, FLOOR = 1080, 0.8
local Prefs = Limule.Prefs
Prefs.Migrate("ui.scale", "limule_ui_scale", "number")

local function compute()
    local user = math.Clamp(tonumber(Prefs.Get("ui.scale", 1)) or 1, 0.75, 1.5)
    return math.max(ScrH() / REF_H, FLOOR) * user
end

UI.Scale = compute()

-- Taille en pixels écran d'une valeur pensée pour 1080p. Jamais 0 pour une valeur non nulle.
function UI.S(px)
    if px == 0 then return 0 end
    local v = math.Round(px * UI.Scale)
    if v == 0 then return px > 0 and 1 or -1 end
    return v
end

local function refresh()
    local s = compute()
    if s == UI.Scale then return end
    UI.Scale = s
    -- Les polices d'abord : les panneaux qui se reconstruisent en ont besoin.
    if UI._ResetFonts then UI._ResetFonts() end
    Limule.Hooks.Run("Limule.UI.ScaleChanged", s)
end

-- La préférence change à chaque cran du curseur : on attend 0,15 s sans changement avant de tout reconstruire.
local SCALE_DELAY = 0.15
UI._SCALE_DELAY = SCALE_DELAY

hook.Add("OnScreenSizeChanged", "Limule.UI.Scale", refresh)
Prefs.OnChange("ui.scale", "Limule.UI.Scale", function()
    timer.Create("Limule.UI.Scale", SCALE_DELAY, 1, refresh)
end)

