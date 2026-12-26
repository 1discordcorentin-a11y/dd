-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/50_ui.lua
--[[ Petits outils de dessin et de mouvement communs aux écrans du menu (maquette v43, 11/11).
     Tailles en px 1080p, passées par UI.S. Les dégradés sont faits de bandes : ils marchent partout, sans texture. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- === Mouvement ======================================================================================================

-- Durée d'une animation selon le réglage « Transitions » : Complètes, Sobres (un peu plus de moitié), Aucune (0).
function F4.AnimTime(base)
    local mode = F4.Config.Transitions
    if mode == "Aucune" then return 0 end
    if mode == "Sobres" then return base * 0.55 end
    return base
end

-- Les glissements et les cascades ne jouent qu'en transitions complètes ; les fondus restent en « Sobres ».
function F4.FullMotion()
    return F4.Config.Transitions == "Complètes"
end

-- Avancement 0 -> 1 d'un mouvement lancé à t0 pour dur secondes, après delay. Sans durée : 1 tout de suite.
function F4.Step(t0, dur, delay, ease)
    if not t0 or not dur or dur <= 0 then return 1 end
    local t = math.Clamp((RealTime() - t0 - (delay or 0)) / dur, 0, 1)
    return (ease or UI.Ease.out)(t)
end

-- Courbe des grands mouvements de la maquette (cubic-bezier .7, 0, .2, 1) : lent, rapide, lent.
F4.EaseInOut = UI.Ease.inOut

-- === Texte ==========================================================================================================

-- Police du menu : la taille suit le réglage « Taille du texte ».
function F4.Font(size, weight)
    local scale = math.Clamp(tonumber(F4.Config.TextScale) or 1, 0.8, 1.6)
    return UI.Font(math.Round(size * scale), weight or 500)
end

-- Haut de la boîte de texte pour poser sa ligne de base sur baseY (Manrope : la base est à 78 % de la boîte). Sert
-- aux grands titres, que la maquette serre (line-height 0,92) bien plus que la boîte de GMod.
function F4.TopForBaseline(font, baseY)
    return math.Round(baseY - UI.LineH(font) * 0.78)
end

-- « 12400 » -> « 12 400 » (espace des milliers, comme la maquette).
function F4.Thousands(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (out:gsub("^ ", ""):gsub("^%- ", "-"))
end

function F4.Money(n) return F4.Thousands(n) .. " $" end

-- === Dégradés en bandes ==============================================================================================

local function alphaAt(stops, f)
    local prev = stops[1]
    if f <= prev[1] then return prev[2] end
    for i = 2, #stops do
        local s = stops[i]
        if f <= s[1] then
            local k = (f - prev[1]) / math.max(s[1] - prev[1], 0.0001)
            return prev[2] + (s[2] - prev[2]) * k
        end
        prev = s
    end
    return prev[2]
end

-- Voile vertical : stops = { { position 0-1, opacité 0-1 }, ... } du haut vers le bas, couleur col.
function F4.VShade(x, y, w, h, col, stops, alpha)
    if w <= 0 or h <= 0 then return end
    local band = math.max(S(6), 2)
    local n = math.ceil(h / band)
    local mul = alpha or 1
    for i = 0, n - 1 do
        local by = y + i * band
        local a = alphaAt(stops, (i + 0.5) / n) * 255 * mul
        if a >= 1 then
            surface.SetDrawColor(col.r, col.g, col.b, a)
            surface.DrawRect(x, by, w, math.min(band, y + h - by))
        end
    end
end

-- Voile horizontal, de gauche à droite.
function F4.HShade(x, y, w, h, col, stops, alpha)
    if w <= 0 or h <= 0 then return end
    local band = math.max(S(6), 2)
    local n = math.ceil(w / band)
    local mul = alpha or 1
    for i = 0, n - 1 do
        local bx = x + i * band
        local a = alphaAt(stops, (i + 0.5) / n) * 255 * mul
        if a >= 1 then
            surface.SetDrawColor(col.r, col.g, col.b, a)
            surface.DrawRect(bx, y, math.min(band, x + w - bx), h)
        end
    end
end

F4.SHADE = Color(8, 9, 10)

-- Fondu sombre du bas, sous le contenu et sous le dock (maquette : 240 px, 0,9 au bord).
local BOTTOM = { { 0, 0 }, { 0.6, 0.55 }, { 1, 0.9 } }
function F4.PaintBottomFade(w, h)
    local fh = S(240)
    F4.VShade(0, h - fh, w, fh, F4.SHADE, BOTTOM)
end

--[[ Bloc « verre » des écrans de postes (listes Grades, Spécialités, Escouade, Civil, et blocs de la fiche) : la teinte
     des surfaces de la lib, un peu éclaircie, à ~60 % au lieu du Surface1 plein, pour que la photo du régiment passe au
     travers ; un liseré fin à la place du bord plein (UI.Box pose son bord SOUS le fond : avec un fond transparent,
     le bloc entier se teintait de la couleur du bord). Demande du 29/11 : « bandeaux trop opaques et sombres ». ]]--
F4.GLASS_ALPHA = 0.6   -- opacité du fond (Surface1 plein = 1)
F4.GLASS_TINT = 0.06   -- part de blanc mêlée à Surface1 (plus clair que la surface de la lib)
F4.GLASS_LINE = 0.55   -- opacité du liseré
function F4.PaintGlass(x, y, w, h, r, alpha)
    local C = UI.Colors
    r = r or UI.R()
    local fill = UI.Mix(C.Surface1, color_white, F4.GLASS_TINT)
    UI.RoundRect(x, y, w, h, r, UI.Alpha(fill, 255 * (alpha or F4.GLASS_ALPHA)))
    if UI.RoundOutline then
        UI.RoundOutline(x, y, w, h, r, 1, UI.Alpha(UI.Mix(C.Line, color_white, 0.06), 255 * F4.GLASS_LINE))
    end
end

-- Paint de panneau prêt à poser : surf.Paint = F4.PaintGlassPanel.
function F4.PaintGlassPanel(_, w, h) F4.PaintGlass(0, 0, w, h) end

-- Côtés assombris (là où il y a du texte), le centre garde la scène.
local SIDE_L = { { 0, 0.3 }, { 1, 0 } }
local SIDE_R = { { 0, 0 }, { 1, 0.3 } }
function F4.PaintSideShades(w, h)
    local sw = math.min(S(560), w / 2)
    F4.HShade(0, 0, sw, h, Color(5, 7, 8), SIDE_L)
    F4.HShade(w - sw, 0, sw, h, Color(5, 7, 8), SIDE_R)
end

-- === Photos =========================================================================================================

-- Première image utilisable d'une liste de chemins (diaporama, fond, photo de régiment). Un argument vide (nil) est
-- sauté : ipairs s'arrêterait au premier.
function F4.FirstPhoto(...)
    for i = 1, select("#", ...) do
        local list = select(i, ...)
        if isstring(list) then list = { list } end
        if istable(list) then
            for _, path in ipairs(list) do
                if isstring(path) and path ~= "" and F4.Material(path) then return path end
            end
        end
    end
    return nil
end

--[[ Photo floutée gardée en mémoire. Le flou de la lib recopie tout l'écran trois fois par image ; or la photo de
     fond d'un écran ne bouge pas. Une fois l'écran posé (plein écran, opaque, à sa place), le résultat est copié une
     fois dans une texture, puis c'est elle qui est redessinée : plus aucune copie d'écran par image.
     Pendant une transition (fondu, glissement) le flou reste calculé en direct, comme avant. La copie est refaite si
     la photo, la taille de l'écran ou le réglage changent, et quand le jeu perd ou reprend la main (Alt+Tab peut
     vider les textures). lbdh_f4_blurcache 0 revient au flou en direct, en cas de souci d'affichage. ]]--
local blurCache = CreateClientConVar("lbdh_f4_blurcache", "1", true, false, "Menu F4 : garder la photo de fond floutée en mémoire (0 = flou recalculé à chaque image)")
local SETTLE_FRAMES = 2 -- images posées avant la copie : le flou a alors convergé
local shot, shotMats = nil, {}
local focusGen, lastFocus = 0, nil

local function focusGeneration()
    local has = system.HasFocus()
    if has ~= lastFocus then
        lastFocus = has
        focusGen = focusGen + 1
    end
    return focusGen
end

-- L'écran est-il posé : plein écran, à sa place, et opaque jusqu'en haut de ses parents ?
local function settled(pnl, w, h)
    if w ~= ScrW() or h ~= ScrH() then return false end
    local x, y = pnl:LocalToScreen(0, 0)
    if x ~= 0 or y ~= 0 then return false end
    local p = pnl
    for _ = 1, 8 do
        if not IsValid(p) then break end
        if p:GetAlpha() < 255 then return false end
        p = p:GetParent()
    end
    return true
end

local function captureShot(pnl, path, blur, w, h, gen)
    local name = "lbdh_f4_blur_" .. w .. "x" .. h
    local rt = GetRenderTarget(name, w, h)
    if not rt then return end
    render.CopyRenderTargetToTexture(rt)
    local mat = shotMats[name]
    if not mat then
        mat = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$nolod"] = 1 })
        shotMats[name] = mat
    end
    mat:SetTexture("$basetexture", rt)
    shot = { owner = pnl, path = path, blur = blur, w = w, h = h, gen = gen, mat = mat }
end

-- Pour les essais et le diagnostic : la copie en cours, et de quoi l'oublier.
function F4.BlurShot() return shot end
function F4.ForgetBlurShot() shot = nil end

-- Photo floutée qui couvre le panneau : elle est dessinée, puis le flou de la lib passe dessus (il reprend ce qui
-- est déjà à l'écran). darken = voile noir 0-1 par-dessus (la maquette : luminosité 0,55).
function F4.PaintBlurredPhoto(pnl, path, w, h, blur, darken)
    local live = F4.Config.Blur and (blur or 0) > 0
    local cached = live and path and blurCache:GetBool() and settled(pnl, w, h)
    local gen = cached and focusGeneration() or 0

    if cached and shot and shot.owner == pnl and shot.path == path and shot.blur == blur and shot.w == w and shot.h == h
        and shot.gen == gen then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(shot.mat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.NoTexture()
        surface.SetDrawColor(8, 9, 10, 255 * (darken or 0.45))
        surface.DrawRect(0, 0, w, h)
        return
    end

    local drawn = path and F4.DrawPhoto(path, 0, 0, w, h, 1.04, 255)
    if not drawn then
        pnl.blurSettled = 0
        if F4.Config.Blur then UI.DrawBlur(pnl, 4) end
        surface.SetDrawColor(8, 9, 10, F4.Config.Blur and 150 or 230)
        surface.DrawRect(0, 0, w, h)
        return
    end
    if live then UI.DrawBlur(pnl, blur) end
    -- Posé depuis assez d'images : la photo floutée qui vient d'être dessinée est copiée, avant le voile sombre.
    if cached then
        pnl.blurSettled = (pnl.blurSettled or 0) + 1
        if pnl.blurSettled >= SETTLE_FRAMES then captureShot(pnl, path, blur, w, h, gen) end
    else
        pnl.blurSettled = 0
    end
    surface.SetDrawColor(8, 9, 10, 255 * (darken or 0.45))
    surface.DrawRect(0, 0, w, h)
end

-- === Pastilles d'information (camps, régiments) ======================================================================

local PILL_BG = Color(15, 17, 19, 199)

--[[ Pastille « 32 en ligne » à x, y (coin haut gauche), 36 px de haut. opts = { dot = true (point plein vert),
     icon = "users", alpha = 0-1 }. Renvoie sa largeur. ]]--
function F4.DrawMetaPill(x, y, number, label, opts)
    opts = opts or {}
    local C = UI.Colors
    local a = opts.alpha or 1
    local numFont, labFont = F4.Font(14, 700), F4.Font(14, 600)
    local h = S(36)
    local lead = (opts.dot or opts.icon) and (S(opts.icon and 15 or 8) + S(8)) or 0
    local nw = UI.TextW(tostring(number), numFont)
    local w = S(14) + lead + nw + S(6) + UI.TextW(label, labFont) + S(14)
    UI.Box(x, y, w, h, UI.Alpha(PILL_BG, PILL_BG.a * a))
    local cx = x + S(14)
    if opts.dot then
        UI.Dot(cx + S(4), y + h / 2, S(8), UI.Alpha(C.Ok, 255 * a))
    elseif opts.icon then
        UI.DrawIcon(opts.icon, cx + S(15) / 2, y + h / 2, 15, UI.Alpha(C.Text2, 255 * a))
    end
    cx = cx + lead
    UI.TextMid(tostring(number), numFont, cx, y + h / 2, UI.Alpha(C.Text, 255 * a))
    UI.TextMid(label, labFont, cx + nw + S(6), y + h / 2, UI.Alpha(C.Text2, 255 * a))
    return w
end

-- Code court d'un régiment, quand son insigne manque : « 41st Infantry Regiment » -> 41, « IX Tactical Air
-- Command » -> IX, « Luftflotte 3 » -> L3, sinon les initiales.
local ROMAN = { I = true, II = true, III = true, IV = true, V = true, VI = true, VII = true, VIII = true, IX = true, X = true }
function F4.RegimentCode(name)
    name = tostring(name or "")
    local first = string.match(name, "^(%d+)")
    if first then return first end
    local word = string.match(name, "^(%u+)%s")
    if word and ROMAN[word] then return word end
    local last = string.match(name, "(%d+)%s*$")
    if last then return string.upper(string.sub(name, 1, 1)) .. last end
    local code = ""
    for w in string.gmatch(name, "%a+") do
        if #code < 2 and string.match(w, "^%u") then code = code .. string.sub(w, 1, 1) end
    end
    return code ~= "" and code or "?"
end

-- === Sons de la lib dans le menu =====================================================================================

-- Les lignes de la lib jouent un son au survol : pas dans le F4. Le clic prend le son du menu (réglage SoundSelect).
function F4.Quiet(pnl)
    pnl.OnCursorEntered = function() end
    pnl.DoClickInternal = function() F4.PlayClick() end
    return pnl
end

