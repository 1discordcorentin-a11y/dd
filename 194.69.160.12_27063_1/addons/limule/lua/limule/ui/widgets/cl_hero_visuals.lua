-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_hero_visuals.lua
--[[ Vitrine de l'accueil : les visuels (décision 19, V5 + E1 de maquettes/limule_hero4.html).
     La lib dessine toujours le même cadre (LimuleUIHero, ui/menu/cl_page_home.lua : fond de la couleur de
     l'annonce, texte à gauche, flèches, points, croix). Un visuel ne dessine que sa carte, à droite : penchée de 5°,
     plus grande que le bandeau et coupée par ses bords ; un second visuel en retrait (penché de -4°, à 72 %, à
     moitié transparent) ; derrière, un halo de la couleur de l'annonce.

     Limule.UI.RegisterHeroVisual(id, def) :
       def.draw(w, h, v, ctx)  dessine la carte de (0, 0) à (w, h), en px d'écran ; la lib la place, la penche et la
                               coupe. ctx = { alpha = 0 à 1 (à donner à Limule.Paint, qui ignore l'opacité du panneau ;
                               surface et draw l'ont déjà), fade = la même sans l'opacité du panneau,
                               pal = couleurs de l'annonce (bg, grad, tint, text, tag, dot), tint, item, front,
                               clip = fonction à rappeler après un dessin par Limule.Paint (il coupe la découpe) }
       def.size(v, item)       -> largeur, hauteur de la carte en px 1080p (sinon def.w, def.h, ou 300 x 190)
       def.ready(v)            -> false tant qu'il ne peut pas se dessiner (image pas encore là) : repli en attendant
       def.back(v, item)       -> visuel en retrait par défaut ({ type = ... }), quand l'annonce n'en donne pas (v.back)
       def.right, def.top      place de la carte : bord droit à `right` px du bord du bandeau, haut à `top` (60, 30)
       def.angle               inclinaison en degrés, sens horaire (5)
       def.shell = false       pas d'ombre ni de liseré autour de la carte (la lib les dessine sinon)
     v = la table visual de l'annonce : { type = id, ... } de news.json, ou faite par la lib (état, boutique...).
     Type inconnu, addon absent ou visuel pas prêt : repli sur « icon » (bloc de couleur avec l'icône, V4).

     Un addon déclare le sien dans un fichier client, par exemple Discord Suite :
       Limule.UI.RegisterHeroVisual("limdiscord.presence", { w = 300, h = 205, draw = function(w, h, v, ctx) ... end })
     et une annonce de news.json s'en sert avec "visual": { "type": "limdiscord.presence" }. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
local log = Limule.Log("limule")

UI.HeroVisuals = UI.HeroVisuals or {}
local visuals = UI.HeroVisuals

function UI.RegisterHeroVisual(id, def)
    if not isstring(id) or id == "" then error("RegisterHeroVisual: id must be a string", 2) end
    if not istable(def) or not isfunction(def.draw) then error("RegisterHeroVisual: def.draw must be a function", 2) end
    def.id = id
    def.failed = nil
    visuals[id] = def
    return def
end

--[[ Couleur d'un visuel : niveau (« ok », « warn », « bad », « info », « muted », « accent »), couleur du thème
     (« text », « text3 »), de l'annonce (« tint », « on » : texte sur sa couleur, « soft » : texte de la phrase,
     « deep » et « glow » : plus foncée, plus claire),
     « #RRGGBB » ou « #RRGGBBAA » ; sinon la couleur de l'annonce. ]]--
local LEVELS = { ok = "Ok", warn = "Warn", bad = "Bad", info = "Info", muted = "Text2", accent = "Accent", text = "Text", text3 = "Text3" }
local PAL = { tint = "tint", on = "onBtn", soft = "text" }
-- Couleur de l'annonce assombrie (« deep ») ou éclaircie (« glow »), comme les deux coins du bloc de couleur.
local SHADE = { deep = { 0, 0.25 }, glow = { 255, 0.12 } }
local shadeTo = { [0] = Color(0, 0, 0), [255] = Color(255, 255, 255) }
local hexCache = {}
function UI.HeroColor(s, ctx)
    if IsColor and IsColor(s) then return s end
    if istable(s) and s.r then return s end
    if isstring(s) then
        if LEVELS[s] then return UI.Colors[LEVELS[s]] end
        if PAL[s] and ctx and ctx.pal then return ctx.pal[PAL[s]] end
        if SHADE[s] then
            local tint = ctx and ctx.tint or UI.Colors.Accent
            return UI.Mix(tint, shadeTo[SHADE[s][1]], SHADE[s][2])
        end
        local c = hexCache[s]
        if c then return c end
        local r, g, b, a = string.match(s, "^#(%x%x)(%x%x)(%x%x)(%x?%x?)$")
        if r and (a == "" or #a == 2) then
            c = Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), a ~= "" and tonumber(a, 16) or 255)
            hexCache[s] = c
            return c
        end
    end
    return ctx and ctx.tint or UI.Colors.Accent
end

-- Texte d'un visuel : chaîne, clé de langue, { clé, vars } ou table par langue (comme le reste de news.json).
local function T(v)
    if v == nil then return nil end
    return Limule.Text(v) or ""
end

-- === Images du dépôt limule-versions ============================================
--[[ Seulement des fichiers de ce dépôt (pas d'URL libre : pas de suivi des serveurs ni de contenu non maîtrisé),
     chemin relatif : "images/discord.png". Téléchargées une fois dans data/limule/cache/news/ ; pour changer une
     image, on lui donne un autre nom. Tant qu'elle n'est pas là (ou si elle échoue), le visuel prend le repli. ]]--
local IMG_DIR = "limule/cache/news/"
local IMG_MAX = 2 * 1024 * 1024
local images = {}

local function validSrc(src)
    if not isstring(src) or #src > 96 or src == "" then return false end
    if string.find(src, "..", 1, true) or string.find(src, "//", 1, true) or string.sub(src, 1, 1) == "/" then return false end
    if not string.match(src, "^[%w_%-%./]+$") then return false end
    local ext = string.match(string.lower(src), "%.(%a+)$")
    return ext == "png" or ext == "jpg" or ext == "jpeg"
end
UI.HeroImageValid = validSrc

local function imageBase()
    return string.match(Limule.NewsURL or "", "^(.*/)[^/]*$")
end

local function loadMat(path)
    local m = Material("data/" .. path, "smooth mips")
    if not m or m:IsError() then return nil end
    return m
end

local function isImage(body)
    return string.sub(body, 1, 4) == "\137PNG" or string.sub(body, 1, 2) == "\255\216"
end

-- Matériau de l'image, ou nil tant qu'elle n'est pas prête (le premier appel lance le téléchargement).
function UI.HeroImage(src)
    if not validSrc(src) then return nil end
    local e = images[src]
    if e then return e.mat end
    e = {}
    images[src] = e
    local path = IMG_DIR .. string.gsub(string.lower(src), "/", "_")
    if file.Exists(path, "DATA") then
        e.mat = loadMat(path)
        return e.mat
    end
    local base = imageBase()
    if not base or not (http and http.Fetch) then e.failed = true return nil end
    http.Fetch(base .. src, function(body, _, _, code)
        if code ~= 200 or not isstring(body) or #body > IMG_MAX or not isImage(body) then
            e.failed = true
            log.debug("news image %s refused (code %s, %d bytes)", src, tostring(code), isstring(body) and #body or 0)
            return
        end
        file.CreateDir("limule/cache/news")
        file.Write(path, body)
        e.mat = loadMat(path)
        e.failed = e.mat == nil
    end, function(err)
        e.failed = true
        log.debug("news image %s not downloaded: %s", src, tostring(err))
    end)
    return nil
end

-- === Choix du visuel ==============================================================

-- Repli (V4) : bloc de couleur avec l'icône de l'annonce, celle de son addon, ou celle du genre d'annonce.
local function fallbackOf(v, it)
    return { type = "icon", icon = istable(v) and isstring(v.icon) and v.icon or (it and it.icon)
        or (it and it.kind == "addon" and "package" or "diamond") }
end

-- Visuel à dessiner pour v : def, v (ou le repli si le type est inconnu, cassé ou pas prêt).
function UI.HeroVisual(v, it)
    local def = istable(v) and isstring(v.type) and visuals[v.type]
    if def and not def.failed then
        local ok, ready = true, true
        if def.ready then ok, ready = pcall(def.ready, v) end
        if ok and ready ~= false then return def, v end
    end
    local fb = fallbackOf(v, it)
    return visuals.icon, fb
end

-- Visuel en retrait : celui de l'annonce (v.back), sinon celui que propose le visuel de devant.
function UI.HeroBackVisual(def, v, it)
    local b = istable(v) and v.back
    if b == false then return nil end
    if not istable(b) and def.back then
        local ok, res = pcall(def.back, v, it)
        b = ok and res or nil
    end
    if not istable(b) then return nil end
    local bdef = istable(b) and isstring(b.type) and visuals[b.type]
    if not bdef or bdef.failed then return nil end
    if bdef.ready then
        local ok, ready = pcall(bdef.ready, b)
        if not ok or ready == false then return nil end
    end
    return bdef, b
end

local function sizeOf(def, v, it)
    local w, h
    if def.size then
        local ok, a, b = pcall(def.size, v, it)
        if ok then w, h = a, b end
    end
    w, h = tonumber(w) or def.w or 300, tonumber(h) or def.h or 190
    return math.Clamp(w, 40, 480), math.Clamp(h, 40, 300)
end
UI.HeroVisualSize = sizeOf

-- === Dessin d'une carte, penchée ==================================================

-- Découpe aux bords du bandeau (1 px de bord compris), en coordonnées d'écran : une matrice tourne aussi la
-- découpe de vgui, d'où une découpe du GPU. Limule.Paint la coupe à la fin de chaque dessin : ctx.clip la remet.
local clipRect = { 0, 0, 0, 0 }
local function clip()
    render.SetScissorRect(clipRect[1], clipRect[2], clipRect[3], clipRect[4], true)
end
UI.HeroClip = clip

function UI.HeroClipBegin(pnl, w, h)
    local sx, sy = pnl:LocalToScreen(0, 0)
    clipRect[1], clipRect[2], clipRect[3], clipRect[4] = sx + 1, sy + 1, sx + w - 1, sy + h - 1
    clip()
end

function UI.HeroClipEnd()
    render.SetScissorRect(0, 0, 0, 0, false)
end

-- Ombre douce (0 22px 50px noir à 55 % dans la maquette) : couches arrondies de plus en plus larges.
local SHADOW = { { 6, 4, 20 }, { 12, 10, 16 }, { 20, 16, 12 }, { 30, 22, 8 } } -- { étalement, décalage, opacité }
local shadowCol = Color(0, 0, 0, 0)
local function paintShell(w, h, r)
    for _, s in ipairs(SHADOW) do
        shadowCol.a = s[3]
        local e = S(s[1])
        UI.RoundRect(-e, -e + S(s[2]), w + e * 2, h + e * 2, r + e, shadowCol)
    end
end

-- Liseré E1 (1 px de la couleur de l'annonce à 40 %), par-dessus la carte : il la décolle du halo.
local function paintOutline(w, h, ctx)
    local col = UI.Alpha(ctx.tint, 102)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawOutlinedRect(-1, -1, w + 2, h + 2, 1)
end

--[[ Dessine la carte du visuel def (spec v) à x, y (px du panneau, carte pas encore penchée), w x h.
     ang : degrés (sens horaire) ; scale : taille ; pivot : "center" ou "topright" ; ctx comme plus haut.
     Matrice en coordonnées d'écran (comme UI.DrawIconRotated) : pivot tiré de LocalToScreen. ]]--
function UI.DrawHeroCard(pnl, def, v, x, y, w, h, ang, scale, pivot, ctx)
    if ctx.alpha <= 0.01 then return end
    local px, py
    if pivot == "topright" then px, py = x + w, y else px, py = x + w / 2, y + h / 2 end
    local sx, sy = pnl:LocalToScreen(px, py)
    local m = Matrix()
    m:Translate(Vector(sx, sy, 0))
    m:Rotate(Angle(0, ang, 0))
    if scale ~= 1 then m:Scale(Vector(scale, scale, 1)) end
    -- La carte se dessine à (0, 0) : on la ramène à sa place (x, y) dans le panneau avant de tourner.
    m:Translate(Vector(-sx + x, -sy + y, 0))

    local m0 = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(m0 * ctx.fade)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    cam.PushModelMatrix(m, true)
    local r = S(def.radius or 6)
    if def.shell ~= false and ctx.front then paintShell(w, h, r) end
    local ok, err = pcall(def.draw, w, h, v, ctx)
    clip()
    if ok and def.shell ~= false and ctx.front then paintOutline(w, h, ctx) end
    cam.PopModelMatrix()
    render.PopFilterMin()
    render.PopFilterMag()
    surface.SetAlphaMultiplier(m0)
    if not ok then
        def.failed = true
        log.warn("hero visual %s failed, showing the fallback: %s", tostring(def.id), tostring(err))
    end
end

--[[ Halo (E1) : lumière de la couleur de l'annonce derrière la carte (maquette : 560 x 420, 60 px au-delà du bord
     droit et 120 au-dessus du haut). C'est la lueur de la lib (UI.PaintGlow), coupée au bord de la bannière. ]]--
local haloOpts = { clip = clip }
function UI.PaintHeroHalo(pnl, w, h, tint, alpha)
    UI.PaintGlow(w + S(60) - S(280), S(-120) + S(210), S(280), S(210), tint, alpha, haloOpts)
end

-- === Visuels de la lib ============================================================

-- Carte de base des visuels de la lib : fond du menu, bord, coins de 6 px.
local function card(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface1, C.Line, S(6))
end

--[[ icon : bloc de couleur avec l'icône (V4 de maquettes/limule_hero3.html), aussi le repli de tous les autres.
     { type = "icon", icon = "discord-logo" | "limule" (le pingouin), text = "2.0" (gros texte à la place de l'icône),
       color = niveau ou "#RRGGBB" (couleur de l'annonce par défaut) } ]]--
local blockCols = { Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0) }
local blockFailed = false
UI.RegisterHeroVisual("icon", {
    w = 150, h = 150, right = 84, top = 22, radius = 8,
    draw = function(w, h, v, ctx)
        local tint = UI.HeroColor(v.color, ctx)
        local light, dark = UI.Mix(tint, color_white, 0.12), UI.Mix(tint, color_black, 0.25)
        local r = S(8)
        local P = Limule.Paint
        local painted = false
        if P and not blockFailed then
            -- Dégradé en diagonale : clair en haut à gauche, foncé en bas à droite.
            UI.UnGM(blockCols[1], light)
            UI.UnGM(blockCols[2], tint)
            UI.UnGM(blockCols[3], dark)
            UI.UnGM(blockCols[4], tint)
            for i = 1, 4 do blockCols[i].a = math.Round(255 * ctx.alpha) end
            P.startVGUI()
            local ok, err = pcall(P.roundedBoxes.roundedBox, r, 0, 0, w, h, blockCols)
            P.endVGUI()
            ctx.clip()
            painted = ok
            if not ok then
                blockFailed = true
                log.warn("paint block failed, plain hero block: %s", tostring(err))
            end
        end
        if not painted then UI.RoundRect(0, 0, w, h, r, tint) end
        -- Texte sur le bloc : la couleur « sur » de l'annonce (foncée sur le vert, blanche sur le bleu...).
        local on = ctx.pal and ctx.pal.onBtn or UI.Colors.OnAccent
        if v.color then on = UI.Colors.Text end
        if isstring(v.text) or istable(v.text) then
            local text = T(v.text)
            local font = UI.Font(#text <= 3 and 64 or 44, 800, { mono = true })
            draw.SimpleText(text, font, w / 2, h / 2, on, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif v.icon == "limule" then
            UI.DrawLogo(w / 2, h / 2, math.Round(w * 0.62))
        else
            UI.DrawIcon(isstring(v.icon) and v.icon or "diamond", w / 2, h / 2, 76, on, "fill")
        end
    end,
})

-- image : une image du dépôt limule-versions. { type = "image", src = "images/x.png", w = 300, h = 190 }
UI.RegisterHeroVisual("image", {
    size = function(v) return tonumber(v.w) or 300, tonumber(v.h) or 190 end,
    ready = function(v) return UI.HeroImage(v.src) ~= nil end,
    draw = function(w, h, v)
        local mat = UI.HeroImage(v.src)
        if not mat then return end
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(0, 0, w, h)
    end,
})

--[[ tiles : jusqu'à 3 tuiles d'addons (V6), pour la boutique.
     { type = "tiles", items = { { name, desc, icon, color = niveau ou "#RRGGBB" } } } ]]--
local TILE_W, TILE_H, TILE_GAP = 132, 128, 12
local TILE_COLORS = { "#EF5F67", "#E6B450", "#8B7CF6" }
UI.RegisterHeroVisual("tiles", {
    right = 40, top = 38, angle = 3, shell = false,
    size = function(v)
        local n = math.Clamp(istable(v.items) and #v.items or 0, 1, 3)
        return n * TILE_W + (n - 1) * TILE_GAP, TILE_H
    end,
    draw = function(_, h, v, ctx)
        local C = UI.Colors
        local tw, gap = S(TILE_W), S(TILE_GAP)
        local nameFont, descFont = UI.Font(13, 700), UI.Font(11, 500)
        for i = 1, math.min(istable(v.items) and #v.items or 0, 3) do
            local t = v.items[i]
            local x = (i - 1) * (tw + gap)
            -- Ombre légère sous chaque tuile (0 10px 28px noir à 35 %).
            for k = 1, 3 do
                local e = S(k * 4)
                UI.RoundRect(x - e, -e + S(6), tw + e * 2, h + e * 2, S(6) + e, UI.Alpha(color_black, 14))
            end
            UI.Box(x, 0, tw, h, C.Surface1, C.Line, S(6))
            local col = UI.HeroColor(t.color or TILE_COLORS[i], ctx)
            local pad, sq = S(12), S(36)
            UI.Box(x + pad, pad, sq, sq, UI.Mix(C.Surface1, col, 0.2), nil, S(5))
            UI.DrawIcon(isstring(t.icon) and t.icon or "package", x + pad + sq / 2, pad + sq / 2, 20, col, "fill")
            local ty = pad + sq + S(10)
            draw.SimpleText(UI.Ellipsis(T(t.name) or "", nameFont, tw - pad * 2), nameFont, x + pad, ty, C.Text)
            ty = ty + UI.LineH(nameFont) + S(3)
            local lines = UI.Wrap(T(t.desc) or "", descFont, tw - pad * 2)
            for li = 1, math.min(#lines, 2) do
                local l = lines[li]
                if li == 2 and #lines > 2 then l = UI.Ellipsis(l .. " …", descFont, tw - pad * 2) end
                draw.SimpleText(l, descFont, x + pad, ty + (li - 1) * S(15), C.Text3)
            end
        end
    end,
})

--[[ ring : anneau (V7), pour l'état du serveur. { type = "ring", center = "3/6", caption = "addons OK",
     parts = { { value = 3, color = "ok", label = "chargés" }, ... }, notes = { { value = 7, label = "erreurs Lua" } } }
     Les parts font l'anneau et la légende ; les notes (gris) ne vont que dans la légende. ]]--
local RING = 116
UI.RegisterHeroVisual("ring", {
    top = 34, right = 64,
    size = function(v)
        local nameFont = UI.Font(13, 500)
        local lw = 0
        local function measure(list)
            for _, p in ipairs(istable(list) and list or {}) do
                lw = math.max(lw, UI.TextW(tostring(p.value or "") .. "  " .. (T(p.label) or ""), nameFont) / UI.S(1))
            end
        end
        measure(v.parts)
        measure(v.notes)
        return 20 + RING + 24 + 16 + lw + 22, RING + 40
    end,
    back = function() return { type = "menu" } end,
    draw = function(w, h, v, ctx)
        local C = UI.Colors
        card(w, h)
        local cx, cy, r = S(20) + S(RING) / 2, h / 2, S(RING) / 2
        local th = S(12)
        -- Piste grise, puis les parts.
        UI.Ring(cx, cy, r, th, { { UI.Mix(C.Surface1, color_white, 0.07), 1 } }, ctx.alpha)
        ctx.clip()
        local segs = {}
        for _, p in ipairs(istable(v.parts) and v.parts or {}) do
            local n = tonumber(p.value) or 0
            if n > 0 then segs[#segs + 1] = { UI.HeroColor(p.color, ctx), n } end
        end
        if #segs > 0 then UI.Ring(cx, cy, r, th, segs, ctx.alpha) ctx.clip() end
        local big, small = UI.Font(26, 800, { mono = true }), UI.Font(11, 500)
        local bh, sh = UI.LineH(big), UI.LineH(small)
        local top = cy - (bh + S(2) + sh) / 2
        draw.SimpleText(T(v.center) or "", big, cx, top, C.Text, TEXT_ALIGN_CENTER)
        draw.SimpleText(T(v.caption) or "", small, cx, top + bh + S(2), ctx.pal and ctx.pal.tag or C.Text3, TEXT_ALIGN_CENTER)
        -- Légende : point de couleur, nombre en gras, libellé.
        local rows = {}
        for _, p in ipairs(istable(v.parts) and v.parts or {}) do rows[#rows + 1] = { p, UI.HeroColor(p.color, ctx) } end
        for _, p in ipairs(istable(v.notes) and v.notes or {}) do rows[#rows + 1] = { p, C.Text2 } end
        local font, bold = UI.Font(13, 500), UI.Font(13, 700)
        local lh, gap = UI.LineH(font), S(9)
        local y = cy - (#rows * lh + (#rows - 1) * gap) / 2
        local x = S(20) + S(RING) + S(24)
        for _, row in ipairs(rows) do
            local p = row[1]
            UI.Dot(x + S(4), y + lh / 2, S(8), row[2])
            ctx.clip()
            local n = tostring(p.value or "")
            draw.SimpleText(n, bold, x + S(16), y, C.Text)
            draw.SimpleText(T(p.label) or "", font, x + S(16) + UI.TextW(n, bold) + S(4), y, ctx.pal and ctx.pal.text or C.Text2)
            y = y + lh + gap
        end
    end,
})

--[[ points : les nouveautés d'une annonce, cochées, sur une carte. { type = "points", items = { "texte", ... } }
     Fait par la lib pour une annonce qui a des points et pas de visuel. ]]--
UI.RegisterHeroVisual("points", {
    top = 40, right = 64,
    size = function(v)
        local font = UI.Font(13, 600)
        local tw = 0
        local n = 0
        for i, p in ipairs(istable(v.items) and v.items or {}) do
            if i > 5 then break end
            n = i
            tw = math.max(tw, UI.TextW(T(p) or "", font) / UI.S(1))
        end
        return math.Clamp(tw + 18 + 26 + 18, 200, 340), 18 * 2 + math.max(n, 1) * 20 + math.max(n - 1, 0) * 10
    end,
    draw = function(w, h, v, ctx)
        local C = UI.Colors
        card(w, h)
        local font = UI.Font(13, 600)
        local x, y = S(18), S(18)
        for i, p in ipairs(istable(v.items) and v.items or {}) do
            if i > 5 then break end
            UI.Box(x, y + S(2), S(16), S(16), UI.Mix(C.Surface1, ctx.tint, 0.2), nil, S(4))
            UI.DrawIcon("check", x + S(8), y + S(10), 11, ctx.tint, "bold")
            draw.SimpleText(UI.Ellipsis(T(p) or "", font, w - S(18 + 26 + 18)), font, x + S(26), y + S(10), C.Text,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            y = y + S(30)
        end
    end,
})

--[[ menu : le menu de LimuleLib en petit (rail, bandeau, grille de cartes), pour montrer où se passe une annonce.
     { type = "menu", page = numéro de la carte à éclairer (1 par défaut, 0 aucune) } ]]--
UI.RegisterHeroVisual("menu", {
    w = 440, h = 250, shell = false,
    draw = function(w, h, v, ctx)
        local C = UI.Colors
        UI.Box(0, 0, w, h, C.Bg, C.Line, S(6))
        local rail = S(30)
        UI.Box(1, 1, rail, h - 2, C.Surface1, nil, S(5))
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(rail + 1, 1, 1, h - 2)
        UI.Box(S(6), S(8), S(18), S(18), C.Accent, nil, S(3))
        for i, icon in ipairs({ "house", "heartbeat", "clock-counter-clockwise", "arrow-circle-up" }) do
            UI.DrawIcon(icon, rail / 2 + 1, S(8) + S(18) + S(9) + (i - 1) * S(20) + S(6), 11, C.Text3)
        end
        local x0, mw = rail + S(12), w - rail - S(24)
        draw.SimpleText("LimuleLib", UI.Font(10, 700), x0, S(10), C.Text)
        local hy = S(30)
        local hero = UI.Hero and UI.Hero.blue
        UI.Box(x0, hy, mw, S(42), hero and hero.bg or C.Surface2, hero and hero.border or C.Line, S(3))
        local gy, gap = hy + S(42) + S(8), S(6)
        local cw = math.floor((mw - gap * 2) / 3)
        local lit = tonumber(v.page) or 1
        for i = 1, 6 do
            local cx = x0 + ((i - 1) % 3) * (cw + gap)
            local cy = gy + math.floor((i - 1) / 3) * (S(50) + gap)
            local on = i == lit
            UI.Box(cx, cy, cw, S(50), C.Surface1, on and UI.Mix(C.Line, ctx.tint, 0.5) or C.Line, S(3))
            UI.Box(cx + S(6), cy + S(6), S(12), S(12), on and UI.Mix(C.Surface1, ctx.tint, 0.3) or C.Surface3, nil, S(2))
            UI.Box(cx + S(22), cy + S(8), S(34), S(4), C.Line2, nil, S(2))
        end
    end,
})

--[[ layers : la bannière composée dans l'éditeur d'annonces (outils/annonces/editeur.html). Pas de carte : des
     calques posés où on veut dans le bandeau, le premier dessous. Coordonnées en px 1080p d'un bandeau de 1046 x 180
     (celui de la maquette) ; un calque à droite garde sa distance au bord droit si le bandeau est plus large.
     { type = "layers", halo = false (sans le halo), hideText = true (sans l'étiquette, le titre ni la phrase de
       gauche ; le bouton reste, en bas à gauche), items = { calque, ... } } (24 calques au plus, comme toute table)
     calque : { k = "text" | "image" | "icon" | "box", x, y, w, h, a = "l" (placé depuis le bord gauche, sinon le
                droit), r = degrés (sens horaire, autour du centre), o = opacité de 0 à 1, sh = true (ombre) }
       text  : t (chaîne ou table par langue), s = taille (16), wt = graisse (400 à 700), c = couleur, m = mono,
               al = "l" | "c" | "r", va = "t" | "m" | "b" (haut, milieu, bas de h) ; coupé en lignes à la
               largeur w (et aux retours à la ligne)
       image : src, un fichier du dépôt limule-versions (comme le visuel image)
       icon  : i = nom Phosphor ou « limule » (le pingouin), st = "regular" | "bold" | "fill", c ; taille min(w, h)
       box   : c = fond, c2 = second fond (dégradé en diagonale), bc = bord, rad = rayon (6)
     Couleurs : voir UI.HeroColor (« tint » par défaut ; « text » pour un texte). ]]--
local LAYER_W = 1046
local layerCols = { Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0) }
local ALIGN = { l = TEXT_ALIGN_LEFT, c = TEXT_ALIGN_CENTER, r = TEXT_ALIGN_RIGHT }

local LAYERS = {
    text = function(w, h, L, ctx)
        local font = UI.Font(math.Clamp(tonumber(L.s) or 16, 8, 120), tonumber(L.wt) or 700, { mono = L.m == true })
        local col = UI.HeroColor(L.c or "text", ctx)
        local al = ALIGN[L.al] or TEXT_ALIGN_LEFT
        local x = al == TEXT_ALIGN_CENTER and w / 2 or (al == TEXT_ALIGN_RIGHT and w or 0)
        local lh = UI.LineH(font)
        local lines = UI.Wrap(T(L.t) or "", font, w)
        local y = L.va == "m" and math.Round((h - #lines * lh) / 2) or (L.va == "b" and h - #lines * lh or 0)
        for i, line in ipairs(lines) do
            draw.SimpleText(line, font, x, y + (i - 1) * lh, col, al)
        end
    end,
    image = function(w, h, L)
        local mat = UI.HeroImage(L.src)
        if not mat then return end
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(0, 0, w, h)
    end,
    icon = function(w, h, L, ctx)
        local size = math.min(w, h)
        if L.i == "limule" then return UI.DrawLogo(w / 2, h / 2, size) end
        UI.DrawIcon(isstring(L.i) and L.i or "diamond", w / 2, h / 2, math.Round(size / UI.S(1)),
            UI.HeroColor(L.c, ctx), isstring(L.st) and L.st or "fill")
    end,
    box = function(w, h, L, ctx)
        local r = S(tonumber(L.rad) or 6)
        local fill = UI.HeroColor(L.c, ctx)
        local border = L.bc and UI.HeroColor(L.bc, ctx) or nil
        local P = Limule.Paint
        if L.c2 and P and not blockFailed then
            -- Dégradé en diagonale, comme le bloc de couleur : c en haut à gauche, c2 en bas à droite (bord dessous).
            if border then UI.Box(0, 0, w, h, border, nil, r) end
            local inset = border and 1 or 0
            local c2 = UI.HeroColor(L.c2, ctx)
            local mid = UI.Mix(fill, c2, 0.5)
            UI.UnGM(layerCols[1], fill)
            UI.UnGM(layerCols[2], mid)
            UI.UnGM(layerCols[3], c2)
            UI.UnGM(layerCols[4], mid)
            layerCols[1].a, layerCols[3].a = math.Round(fill.a * ctx.alpha), math.Round(c2.a * ctx.alpha)
            layerCols[2].a = math.Round((fill.a + c2.a) / 2 * ctx.alpha)
            layerCols[4].a = layerCols[2].a
            P.startVGUI()
            local ok = pcall(P.roundedBoxes.roundedBox, math.max(r - inset, 0), inset, inset, w - inset * 2, h - inset * 2, layerCols)
            P.endVGUI()
            ctx.clip()
            if ok then return end
        end
        UI.Box(0, 0, w, h, fill, border, r)
    end,
}

-- Une fausse carte par genre de calque, pour UI.DrawHeroCard (qui place, penche et coupe) ; l'ombre si sh.
local layerDefs = {}
for k, fn in pairs(LAYERS) do
    layerDefs[k] = { id = "layers." .. k, shell = false, draw = function(w, h, L, ctx)
        if L.sh then paintShell(w, h, S(k == "box" and tonumber(L.rad) or 0)) end
        fn(w, h, L, ctx)
    end }
end

local layerCtx = {}
UI.RegisterHeroVisual("layers", {
    banner = function(pnl, w, h, v, ctx, k)
        local slide = math.Round(S(30) * k)
        for k2, x in pairs(ctx) do layerCtx[k2] = x end
        layerCtx.front = false
        for i, L in ipairs(istable(v.items) and v.items or {}) do
            if i > 24 then break end
            local def = istable(L) and layerDefs[L.k]
            if def and not def.failed then
                local lw, lh = math.Clamp(tonumber(L.w) or 100, 1, 2000), math.Clamp(tonumber(L.h) or 40, 1, 600)
                local lx, ly = tonumber(L.x) or 0, tonumber(L.y) or 0
                local x = L.a == "l" and S(lx) or w - S(LAYER_W - lx)
                layerCtx.fade = ctx.fade * math.Clamp(tonumber(L.o) or 1, 0, 1)
                layerCtx.alpha = ctx.alpha * math.Clamp(tonumber(L.o) or 1, 0, 1)
                UI.DrawHeroCard(pnl, def, L, x + slide, S(ly), S(lw), S(lh), tonumber(L.r) or 0, 1, "center", layerCtx)
            end
        end
    end,
    draw = function() end,
})

