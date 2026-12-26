-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_theme.lua
--[[ Thème Menthe (choisi le 23/09) : graphite froid, accent vert menthe, rayons de 4 px.
     Règles de la maquette : pas de trait de couleur sur le bord des boîtes, pas de cartes dans une boîte
     bordée, la couleur seulement pour les états à regarder.

     Deux écarts entre GMod et la maquette (mesurés le 23/09 sur une capture en jeu) :
       - les gris sombres sortent ~8 niveaux plus noirs : gm() les remonte d'autant ;
       - une couleur transparente est mélangée en espace linéaire (un rouge à 5 % sur fond sombre se voit
         comme ~25 %) : pour une teinte, UI.Mix calcule la couleur finale et on la dessine opaque. ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

-- Couleur de la maquette -> couleur à donner à GMod pour obtenir la même à l'écran (tons sombres).
local function gm(r, g, b)
    local function f(v) return math.min(255, math.Round(v * 247 / 255 + 8)) end
    return Color(f(r), f(g), f(b))
end
UI.GM = gm

--[[ Inverse de gm, dans out : pour ce qui ne passe pas par surface (maillages de Limule.Paint), qui échappe
     à l'assombrissement des tons sombres. On lui donne donc la couleur de la maquette. Vérifié à l'œil en jeu
     avec limtest_paint_cl (surface et paint côte à côte). ]]--
local function ungm(v) return math.Clamp(math.Round((v - 8) * 255 / 247), 0, 255) end
function UI.UnGM(out, c)
    out.r, out.g, out.b, out.a = ungm(c.r), ungm(c.g), ungm(c.b), c.a or 255
    return out
end

--[[ Palettes. AccentText : le vert pour du texte ou une icône (sur fond clair, le menthe ne se lit pas).
     OnInfo / OnWarn / OnBad : texte sur un bouton de cette couleur. Veil : voile sous les fenêtres. ]]--
UI.Themes = {
    dark = {
        Bg       = gm(15, 17, 19),        -- #0F1113 dans la maquette
        Surface1 = gm(22, 25, 28),        -- #16191C
        Surface2 = gm(29, 33, 37),        -- #1D2125
        Surface3 = gm(38, 43, 48),        -- #262B30
        Line     = gm(47, 53, 59),        -- #2F353B
        Line2    = gm(58, 66, 74),        -- #3A424A, bord au survol
        Hover    = gm(47, 53, 59),        -- #2F353B, bouton gris survolé
        Text     = Color(232, 236, 239),  -- #E8ECEF
        Text2    = Color(155, 164, 172),  -- #9BA4AC
        Text3    = Color(123, 132, 140),  -- #7B848C
        Accent   = Color(61, 220, 151),   -- #3DDC97
        AccentHover = Color(86, 227, 165),
        AccentText = Color(61, 220, 151),
        OnAccent = Color(11, 31, 22),     -- #0B1F16
        Ok       = Color(61, 220, 151),   -- le vert de la lib : un seul vert partout (24/09, avant #4CC38A)
        Warn     = Color(230, 180, 80),   -- #E6B450
        Bad      = Color(239, 95, 103),   -- #EF5F67
        Info     = Color(91, 157, 240),   -- #5B9DF0
        OnInfo   = Color(10, 22, 38),
        OnWarn   = Color(42, 31, 5),
        OnBad    = Color(43, 10, 12),
        Veil     = Color(0, 0, 0, 195),
    },
    -- Clair, expérimental (L3 « Menthe pâle » de maquettes/limule_clair1.html, contrastes de 4,5:1 vérifiés).
    light = {
        Bg       = gm(232, 241, 237),     -- #E8F1ED
        Surface1 = gm(255, 255, 255),     -- #FFFFFF
        Surface2 = gm(241, 247, 244),     -- #F1F7F4
        Surface3 = gm(226, 238, 232),     -- #E2EEE8
        Line     = gm(210, 226, 218),     -- #D2E2DA
        Line2    = gm(186, 209, 198),     -- #BAD1C6
        Hover    = gm(214, 230, 222),
        Text     = Color(15, 31, 25),     -- #0F1F19
        Text2    = Color(68, 96, 90),     -- #44605A
        Text3    = Color(86, 110, 102),   -- #566E66
        Accent   = Color(61, 220, 151),   -- les fonds (boutons, interrupteurs) gardent le menthe
        AccentHover = Color(49, 204, 136),
        AccentText = Color(11, 122, 76),  -- #0B7A4C
        OnAccent = Color(11, 31, 22),
        Ok       = Color(11, 122, 76),
        Warn     = Color(147, 96, 15),    -- #93600F
        Bad      = Color(194, 54, 63),    -- #C2363F
        Info     = Color(37, 99, 196),    -- #2563C4
        OnInfo   = Color(255, 255, 255),
        OnWarn   = Color(255, 255, 255),
        OnBad    = Color(255, 255, 255),
        Veil     = Color(10, 30, 22, 105),
    },
}

-- Vitrine : verte (LimuleLib, tout va bien), bleue (boutique, addon), jaune (points à regarder).
-- bg -> grad : dégradé de gauche à droite ; tint : filigrane et étiquette ; btn / onBtn : bouton d'action.
-- Avec une couleur d'accent du serveur (UI.SetAccent), la vitrine verte est tirée de l'accent (accentHero, plus bas).
local function heroes(C, light)
    if light then
        return {
            green = { bg = gm(227, 244, 236), grad = gm(210, 238, 225), border = gm(185, 224, 205), tag = Color(63, 122, 97),
                      text = Color(44, 90, 71), dot = C.AccentText, tint = C.AccentText, btn = C.Accent, onBtn = C.OnAccent },
            blue = { bg = gm(230, 239, 251), grad = gm(213, 228, 248), border = gm(187, 210, 241), tag = Color(58, 95, 148),
                     text = Color(43, 74, 117), dot = C.Info, tint = C.Info, btn = C.Info, onBtn = C.OnInfo },
            warn = { bg = gm(251, 241, 222), grad = gm(246, 229, 194), border = gm(235, 211, 161), tag = Color(127, 91, 30),
                     text = Color(106, 77, 23), dot = C.Warn, tint = C.Warn, btn = C.Warn, onBtn = C.OnWarn },
        }
    end
    return {
        green = { bg = gm(19, 38, 30), grad = gm(24, 53, 41), border = gm(31, 61, 49), tag = Color(143, 184, 166),
                  text = Color(181, 205, 194), dot = Color(207, 231, 220), tint = C.Accent, btn = C.Accent, onBtn = C.OnAccent },
        blue = { bg = gm(18, 29, 43), grad = gm(22, 39, 61), border = gm(31, 51, 80), tag = Color(142, 166, 200),
                 text = Color(179, 195, 218), dot = Color(207, 222, 240), tint = C.Info, btn = C.Info, onBtn = C.OnInfo },
        warn = { bg = gm(38, 33, 15), grad = gm(51, 43, 18), border = gm(61, 52, 25), tag = Color(201, 176, 122),
                 text = Color(216, 201, 164), dot = Color(239, 226, 194), tint = C.Warn, btn = C.Warn, onBtn = C.OnWarn },
    }
end

--[[ Thème du joueur (préférence ui.theme : dark ou light). UI.Colors reste la même table, remplie sur place : un
     panneau qui la lit à chaque image suit ; le menu, lui, se rouvre (hook Limule.UI.ThemeChanged). ]]--
UI.Colors = UI.Colors or {}

-- Fonctions expérimentales (Préférences > Développeur) : le thème clair n'existe que si elles sont allumées.
local Prefs = Limule.Prefs
Prefs.Migrate("experimental", "limule_experimental", "bool")
Prefs.Migrate("ui.theme", "limule_ui_theme", "string")
function UI.Experimental() return Prefs.Get("experimental", false) == true end

-- Vitrine verte refaite à partir d'une autre couleur d'accent (mêmes proportions que la maquette, à peu près).
local function accentHero(C, light)
    local a = light and C.AccentText or C.Accent
    if light then
        return { bg = UI.Mix(C.Surface1, C.Accent, 0.12), grad = UI.Mix(C.Surface1, C.Accent, 0.20),
                 border = UI.Mix(C.Surface1, C.Accent, 0.30), tag = UI.Mix(C.Text2, a, 0.45), text = UI.Mix(C.Text, a, 0.35),
                 dot = a, tint = a, btn = C.Accent, onBtn = C.OnAccent }
    end
    return { bg = UI.Mix(C.Bg, a, 0.10), grad = UI.Mix(C.Bg, a, 0.18), border = UI.Mix(C.Bg, a, 0.22),
             tag = UI.Mix(C.Text2, a, 0.25), text = UI.Mix(C.Text, a, 0.18), dot = UI.Mix(C.Text, a, 0.10),
             tint = a, btn = C.Accent, onBtn = C.OnAccent }
end

-- Clair ou foncé ? (luminance relative, sRGB)
local function luminance(c)
    local function ch(v)
        v = v / 255
        return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b)
end

-- "#RRGGBB" ou "RRGGBB" -> Color, sinon nil.
function UI.ParseHex(s)
    if IsColor and IsColor(s) then return Color(s.r, s.g, s.b) end
    if istable(s) and s.r and s.g and s.b then return Color(s.r, s.g, s.b) end
    if not isstring(s) then return nil end
    local r, g, b = string.match(s, "^#?(%x%x)(%x%x)(%x%x)$")
    if not r then return nil end
    return Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

-- Couleurs dérivées d'un accent : survol, texte (lisible sur le fond du thème), texte posé dessus.
local function applyAccent(C, a, light)
    local white, black = Color(255, 255, 255), Color(0, 0, 0)
    C.Accent = a
    C.AccentHover = light and UI.Mix(a, black, 0.08) or UI.Mix(a, white, 0.14)
    -- Texte : contraste ~4,5:1 avec le fond du thème (accent assombri sur fond clair, éclairci sur fond sombre).
    local text = a
    if light then
        for i = 1, 10 do
            if luminance(text) <= 0.18 then break end
            text = UI.Mix(a, black, i * 0.08)
        end
    else
        for i = 1, 10 do
            if luminance(text) >= 0.22 then break end
            text = UI.Mix(a, white, i * 0.08)
        end
    end
    C.AccentText = text
    C.OnAccent = luminance(a) > 0.18 and UI.Mix(a, black, 0.85) or white
end

function UI.ApplyTheme(name)
    if name == "light" and not UI.Experimental() then name = "dark" end
    UI.Theme = UI.Themes[name] and name or "dark"
    for k, v in pairs(UI.Themes[UI.Theme]) do UI.Colors[k] = v end
    local light = UI.Theme == "light"
    if UI.AccentOverride then applyAccent(UI.Colors, UI.AccentOverride, light) end
    UI.Hero = heroes(UI.Colors, light)
    if UI.AccentOverride then UI.Hero.green = accentHero(UI.Colors, light) end
end

local function wantedTheme() return tostring(Prefs.Get("ui.theme", "dark")) end

--[[ Couleur d'accent du menu : UI.SetAccent("#7C5CFF"), UI.SetAccent(Color(124, 92, 255)) ; nil ou "" = le menthe.
     Réglée par le serveur dans la config LimuleLib (AccentColor), envoyée à tous les joueurs ; un addon peut aussi
     l'appeler. Les couleurs d'état (Ok, Warn, Bad, Info) ne changent pas. Renvoie true si la couleur est valable. ]]--
function UI.SetAccent(col)
    local c = UI.ParseHex(col)
    if col ~= nil and col ~= "" and not c then return false end
    local before = UI.AccentOverride
    if c and before and c.r == before.r and c.g == before.g and c.b == before.b then return true end
    if not c and not before then return true end
    UI.AccentOverride = c
    UI.ApplyTheme(wantedTheme())
    Limule.Hooks.Run("Limule.UI.ThemeChanged", UI.Theme)
    return true
end


-- Thème demandé ou fonctions expérimentales changés : on réapplique, et le menu se rouvre si ça change quelque chose.
local function reapply()
    local before = UI.Theme
    UI.ApplyTheme(wantedTheme())
    if UI.Theme ~= before then Limule.Hooks.Run("Limule.UI.ThemeChanged", UI.Theme) end
end
Prefs.OnChange("ui.theme", "Limule.UI.Theme", reapply)
Prefs.OnChange("experimental", "Limule.UI.Theme", reapply)

UI.Radius = 8
UI.Space = { xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32 }
UI.Motion = { fast = 0.12, base = 0.2, slow = 0.32 }

-- Même couleur avec une autre opacité, sans allouer à chaque frame.
-- Pour les fondus (apparition, survol gris sur gris) ; pour une teinte colorée, UI.Mix.
local alphaCache = setmetatable({}, { __mode = "k" })

function UI.Alpha(col, a)
    a = math.Clamp(math.Round(a), 0, 255)
    local byCol = alphaCache[col]
    if not byCol then
        byCol = {}
        alphaCache[col] = byCol
    end
    local c = byCol[a]
    if not c then
        c = Color(col.r, col.g, col.b, a)
        byCol[a] = c
    end
    return c
end

--[[ Teinte opaque : base mélangée avec col à t (0 à 1), comme dans la maquette.
     UI.Mix(C.Surface1, C.Bad, 0.05) = fond d'une carte en échec. Mis en cache par pas de 1 %. ]]--
local mixCache = setmetatable({}, { __mode = "k" })

function UI.Mix(base, col, t)
    local step = math.Clamp(math.Round(t * 100), 0, 100)
    local byBase = mixCache[base]
    if not byBase then byBase = setmetatable({}, { __mode = "k" }) mixCache[base] = byBase end
    local byCol = byBase[col]
    if not byCol then byCol = {} byBase[col] = byCol end
    local c = byCol[step]
    if not c then
        local k = step / 100
        c = Color(math.Round(base.r + (col.r - base.r) * k), math.Round(base.g + (col.g - base.g) * k),
            math.Round(base.b + (col.b - base.b) * k))
        byCol[step] = c
    end
    return c
end

-- Thème appliqué une fois tout le fichier chargé (UI.Mix sert aux couleurs d'un accent du serveur).
UI.AccentOverride = UI.ParseHex(Limule.LibConfig and Limule.LibConfig.AccentColor)
UI.ApplyTheme(wantedTheme())

