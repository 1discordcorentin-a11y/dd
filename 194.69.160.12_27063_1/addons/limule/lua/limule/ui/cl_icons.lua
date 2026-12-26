-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_icons.lua
--[[ Icônes Phosphor par leur nom (https://phosphoricons.com), ex. "house", "gear-six", "check-circle".
       UI.Icon("house")                                  -> glyphe UTF-8, à dessiner avec UI.IconFont
       UI.DrawIcon("house", x, y, 20, color, "fill")     -> centré sur x, y par défaut
     La table des codes est dans cl_icons_map.lua (générée). ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

local glyphs, warned = {}, {}

function UI.Icon(name)
    local g = glyphs[name]
    if g then return g end

    local code = UI.IconCodes and UI.IconCodes[name]
    if not code then
        if not warned[name] then
            warned[name] = true
            Limule.Log("limule").debug("unknown icon: %s", tostring(name))
        end
        return nil
    end

    g = utf8.char(code)
    glyphs[name] = g
    return g
end

-- Les glyphes Phosphor remplissent exactement leur boîte (win 960 / 64 sur 1024) : centrer la boîte centre l'icône.
function UI.DrawIcon(name, x, y, size, color, style, alignX, alignY)
    local g = UI.Icon(name) or UI.Icon("question")
    if not g then return end
    draw.SimpleText(g, UI.IconFont(size, style), x, y, color,
        alignX or TEXT_ALIGN_CENTER, alignY or TEXT_ALIGN_CENTER)
end

--[[ Manrope : baseline à 78 % de la boîte, milieu des capitales à 51,7 %, milieu des minuscules
     à 58,3 %. L'œil lit une ligne vers 55 %, soit 5 % sous le centre de la boîte : on y aligne l'icône. ]]--
local OPTICAL = 0.05

--[[ Icône + texte sur une ligne, centrés verticalement sur y, qui commence en x.
     opts = { size = 14, weight = 400, iconSize = size + 2, style = "regular", gap = 8, iconColor = color }
     Renvoie la largeur dessinée (écran). ]]--
function UI.DrawIconText(name, text, x, y, color, opts)
    opts = opts or {}
    local size = opts.size or 14
    local iconSize = opts.iconSize or size + 2
    local font = UI.Font(size, opts.weight or 400)

    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    local iw = UI.S(iconSize)
    local gap = UI.S(opts.gap or 8)

    UI.DrawIcon(name, x + iw / 2, y + math.Round(th * OPTICAL), iconSize, opts.iconColor or color, opts.style)
    draw.SimpleText(text, font, x + iw + gap, y, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return iw + gap + tw
end

