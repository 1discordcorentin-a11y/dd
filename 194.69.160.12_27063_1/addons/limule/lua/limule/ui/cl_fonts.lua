-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_fonts.lua
--[[ Polices livrées : Manrope (texte), JetBrains Mono (mono), Phosphor (icônes).
       UI.Font(16, 600)                  -> texte 16 px à 1080p, SemiBold
       UI.Font(13, 400, { mono = true }) -> mono
       UI.IconFont(20, "fill")           -> icônes, style regular / bold / fill
     Les polices sont créées à la demande et mises en cache ; le nom contient la taille réelle,
     donc un changement d'échelle donne de nouveaux noms (GMod ne sait pas recréer une police). ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

-- Nom de famille Windows (nameID 1) de chaque graisse livrée, relevé dans les .ttf.
UI.Families = UI.Families or {
    text = { [400] = "Manrope", [500] = "Manrope Medium", [600] = "Manrope SemiBold", [700] = "Manrope" },
    mono = { [400] = "JetBrains Mono", [500] = "JetBrains Mono Medium" },
    icon = { regular = "Phosphor", bold = "Phosphor-Bold", fill = "Phosphor-Fill" },
}

local WEIGHTS = { text = { 400, 500, 600, 700 }, mono = { 400, 500 } }

--[[ GMod (GDI) prend la taille d'une police comme la hauteur de sa ligne (usWinAscent + usWinDescent),
     un navigateur comme la taille de la lettre (em). Pour qu'un « 16 » ait la même taille qu'en CSS,
     on multiplie par ce rapport, lu dans les .ttf livrés : Manrope (2132 + 600) / 2000, JetBrains Mono
     (1165 + 400) / 1000. Phosphor vaut 1 (960 + 64 = 1024). Mesuré le 23/09 : sans ça, le texte sortait
     à 0,68 fois sa taille de la maquette. ]]--
local EM = { text = 1.366, mono = 1.565 }

-- Taille en pixels écran de la police créée pour UI.Font(size, _, opts).
function UI.FontPx(size, mono)
    return UI.S(size * EM[mono and "mono" or "text"])
end

-- Graisse livrée la plus proche.
local function snap(kind, weight)
    local best, bestGap
    for _, w in ipairs(WEIGHTS[kind]) do
        local gap = math.abs(w - weight)
        if not bestGap or gap < bestGap then best, bestGap = w, gap end
    end
    return best
end

-- cache[kind][italique 1/2][weight][size] = nom : aucune chaîne créée pour un appel déjà vu.
local cache, iconCache = {}, {}

function UI._ResetFonts()
    cache, iconCache = {}, {}
end

local function sub(t, k)
    local v = t[k]
    if not v then v = {} t[k] = v end
    return v
end

function UI.Font(size, weight, opts)
    weight = weight or 400
    local kind = opts and opts.mono and "mono" or "text"
    local italic = opts and opts.italic and 2 or 1

    local bySize = sub(sub(sub(cache, kind), italic), weight)
    local name = bySize[size]
    if name then return name end

    local w = snap(kind, weight)
    local px = UI.FontPx(size, kind == "mono")
    name = string.format("Limule.%s%s.%d.%d@%d", kind, italic == 2 and "I" or "", size, w, px)
    surface.CreateFont(name, {
        font = UI.Families[kind][w],
        size = px,
        weight = w,
        italic = italic == 2,
        extended = true,
        antialias = true,
    })
    bySize[size] = name
    return name
end

function UI.IconFont(size, style)
    style = style or "regular"
    local byStyle = sub(iconCache, style)
    local name = byStyle[size]
    if name then return name end

    local family = UI.Families.icon[style]
    if not family then
        Limule.Log("limule").warn("UI.IconFont: unknown style %s", tostring(style))
        return UI.IconFont(size, "regular")
    end

    local px = UI.S(size)
    name = string.format("Limule.icon.%s.%d@%d", style, size, px)
    surface.CreateFont(name, { font = family, size = px, weight = 400, extended = true, antialias = true })
    byStyle[size] = name
    return name
end

--[[ Vérifie quelles familles GMod a vraiment trouvées : une famille absente est remplacée
     par la police de secours et mesure exactement comme une famille inexistante.
     Renvoie { [famille] = true/false }. ]]--
function UI.CheckFonts()
    surface.CreateFont("Limule.Probe.Missing", { font = "Limule Missing Font Probe", size = 32, extended = true })

    local function width(font, text)
        surface.SetFont(font)
        return (surface.GetTextSize(text))
    end

    local sample = "Hamburgefonstiv 0123"
    local glyph = UI.Icon and UI.Icon("house") or "?"
    local result = {}

    local families = {}
    for kind, byWeight in pairs(UI.Families) do
        for _, family in pairs(byWeight) do families[family] = kind end
    end

    for family, kind in pairs(families) do
        local probe = "Limule.Probe." .. family
        local weight = 400
        if kind ~= "icon" then
            for w, f in pairs(UI.Families[kind]) do
                if f == family then weight = w break end
            end
        end
        surface.CreateFont(probe, { font = family, size = 32, weight = weight, extended = true })
        local text = kind == "icon" and glyph or sample
        result[family] = width(probe, text) ~= width("Limule.Probe.Missing", text)
    end
    return result
end

