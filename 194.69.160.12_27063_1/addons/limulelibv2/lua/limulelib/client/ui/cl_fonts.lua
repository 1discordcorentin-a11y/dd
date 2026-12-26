-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_fonts.lua
--[[ LimuleLib v2 — UI : polices.
     Famille de base changeable (LimuleLib.UI.FontFamily) + génération dynamique
     mise en cache. Les icônes gardent Font Awesome. antialias = lissage ;
     extended = accents en majuscule. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

-- Famille de police de base (tout le texte de la lib). Changeable via SetFontFamily.
LimuleLib.UI.FontFamily = LimuleLib.UI.FontFamily or "Montserrat"

-- Choix proposés (doivent être installées/montées côté client ; sinon fallback GMod).
LimuleLib.UI.FontChoices = LimuleLib.UI.FontChoices or {
    "Montserrat", "Roboto", "Bahnschrift", "Segoe UI", "Tahoma", "Trebuchet MS",
}

local baseFonts = {
    { name = "LimuleLib_Font_Title",           size = 42, weight = 800 },
    { name = "LimuleLib_Font_Title_Small",     size = 28, weight = 700 },
    { name = "LimuleLib_Font_Subtitle",        size = 28, weight = 500 },
    { name = "LimuleLib_Font_Subtitle_Small",  size = 20, weight = 500 },
    { name = "LimuleLib_Font_Subtitle_16",     size = 16, weight = 500 },
    { name = "LimuleLib_Font_Subtitle_14",     size = 14, weight = 500 },
    { name = "LimuleLib_Font_Body",            size = 24, weight = 400 },
    { name = "LimuleLib_Font_Tiny",            size = 16, weight = 500 },
    { name = "LimuleLib_Font_Subtitle_Italic", size = 20, weight = 500, italic = true },
    { name = "LimuleLib_Font_Icons", font = "Font Awesome 6 Free Solid", size = 28, weight = 900 },
    { name = "LimuleLib_Font_Icons_Small", font = "Font Awesome 6 Free Solid", size = 14, weight = 900 },
}

-- (Re)crée les polices nommées avec la famille courante (les icônes gardent la leur).
local function rebuildBase()
    for _, f in ipairs(baseFonts) do
        surface.CreateFont(f.name, {
            font = f.font or LimuleLib.UI.FontFamily,
            size = LimuleLib.UI.ScaleH(f.size),
            weight = f.weight or 500,
            antialias = true,
            italic = f.italic,
            extended = true,
        })
    end
end
rebuildBase()

-- Génère (et met en cache) une police à la volée dans la famille courante.
LimuleLib.UI.FontCache = LimuleLib.UI.FontCache or {}

function LimuleLib.UI.GetFont(size, weight)
    size = math.Round(size)
    weight = weight or 500

    local name = "LimuleLib_Dyn_" .. size .. "_" .. weight
    if not LimuleLib.UI.FontCache[name] then
        surface.CreateFont(name, {
            font = LimuleLib.UI.FontFamily,
            size = size,
            weight = weight,
            antialias = true,
            extended = true,
        })
        LimuleLib.UI.FontCache[name] = { size = size, weight = weight }
    end
    return name
end

-- Change la famille de police de base et reconstruit tout (nommées + dynamiques, à
-- chaud, mêmes noms → l'UI se met à jour). Émet le hook "LimuleLib.FontFamilyChanged".
function LimuleLib.UI.SetFontFamily(name)
    if not name or name == "" then return end
    LimuleLib.UI.FontFamily = name
    rebuildBase()
    for fname, info in pairs(LimuleLib.UI.FontCache) do
        if istable(info) then
            surface.CreateFont(fname, {
                font = name, size = info.size, weight = info.weight,
                antialias = true, extended = true,
            })
        end
    end
    hook.Run("LimuleLib.FontFamilyChanged", name)
end

-- Réduit la taille du texte jusqu'à tenir dans la zone donnée. Retourne (police, taille).
function LimuleLib.UI.FitText(text, maxWidth, maxHeight, maxFontSize)
    maxFontSize = maxFontSize or 40
    local minFontSize = 10
    local size = maxFontSize

    surface.SetFont(LimuleLib.UI.GetFont(size, 500))
    local w, h = surface.GetTextSize(text)

    while (w > maxWidth or h > maxHeight) and size > minFontSize do
        size = size - 2
        surface.SetFont(LimuleLib.UI.GetFont(size, 500))
        w, h = surface.GetTextSize(text)
    end

    return LimuleLib.UI.GetFont(size, 500), size
end

-- Le réglage client "Police de l'interface" est enregistré dans
-- client/cl_interface_settings.lua (avec le toggle des notifs).

