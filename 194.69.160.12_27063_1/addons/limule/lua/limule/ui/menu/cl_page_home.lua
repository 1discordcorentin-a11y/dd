-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_home.lua
--[[ Accueil : vitrine des nouveautés, cartes des addons (staff) ou accueil réduit (joueur).
     Les infos serveur sont dans l'en-tête ; tout tient dans la fenêtre sans défiler (6 addons). ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

-- === Vitrine ==================================================================
--[[ Maquette maquettes/limule_hero_c.html (validée le 24/09) : 180 px de haut.
     À gauche, un bloc centré verticalement : étiquette, titre, phrase (2 lignes max), bouton juste dessous.
     À droite, le contenu de l'élément, sans boîtes : it.right = { pills = { { text, icon, level = "bad" | "warn" | "info" } } }
     ou { rows = { { name, desc } } } ou { notes = { "texte", ... } }. Filigrane (it.glyph) et dégradé derrière.
     items = { { key, kind = "lib" | "addon" | "warn", glyph, tag, src, title, text, action, url | onClick, right, visual } }
     Modèle (décision 19, V5 + E1 de maquettes/limule_hero4.html) : une annonce qui donne it.visual (champ visual de
     news.json) remplace le filigrane et le contenu de droite par un visuel penché qui déborde du bandeau, un second en
     retrait et un halo (ui/widgets/cl_hero_visuals.lua). Sans visual, la bannière reste comme avant.
     Défile seule toutes les 8 s, s'arrête au survol. Le × cache l'annonce affichée jusqu'à la réouverture du menu
     (clé notée dans root.heroHidden) ; la dernière fermée, la vitrine se replie. ]]--

local HERO = {}
local HERO_H, PADX, LEFT_W, RIGHT_GAP = 180, 28, 520, 48
-- Modèle : pastille sous les flèches et les points (rgba(10, 12, 14, .55) dans la maquette), le visuel passe dessous.
local PAGER_BG = Color(10, 12, 14)

--[[ Fin du chargement (T2 de maquettes/limule_hero5.html) : le pingouin recule en roulant et sort par la gauche, le
     texte du chargement s'efface, le contenu arrive en fondu, puis les points popent un par un et celui affiché
     s'éclaire. Secondes depuis le début de l'intro. ]]--
local INTRO = { out = 0.45, textOut = 0.25, contentAt = 0.30, contentDur = 0.45, dotsAt = 0.60, dotGap = 0.09, dotDur = 0.38, lightAt = 1.05 }

-- Palette et couleur de l'étiquette selon le genre d'élément.
local KIND_PAL = { lib = "green", addon = "blue", warn = "warn" }
local function palOf(it) return UI.Hero[KIND_PAL[it and it.kind] or "green"] end
-- Annonce dont le visuel cache le texte de gauche (bannière composée dans l'éditeur) : il ne reste que le bouton.
local function bareOf(it) return istable(it.visual) and it.visual.hideText == true end

function HERO:Init()
    self:SetTall(S(HERO_H))
    self.items, self.index = {}, 1
    self.nextSwap = RealTime() + 8

    self.action = vgui.Create("LimuleUIButton", self)
    self.action.DoClick = function()
        local it = self.items[self.index]
        if not it then return end
        if it.onClick then it.onClick() elseif it.url then gui.OpenURL(it.url) end
    end

    local function nav(icon, dir)
        local b = vgui.Create("LimuleUIIconButton", self)
        b:SetIcon(icon, 16)
        b.noClickSound = true
        b.DoClick = function()
            UI.Sound("hero")
            self:Show(self.index + dir)
        end
        return b
    end
    self.prev = nav("caret-left", -1)
    self.next = nav("caret-right", 1)
    self.seen = vgui.Create("LimuleUIIconButton", self)
    self.seen:SetIcon("x", 16)
    self.seen:SetTip(function() return UI.T("home.hide") end)
    self.seen.noClickSound = true
    self.seen.DoClick = function()
        UI.Sound("hero_hide")
        self:HideCurrent()
    end
end

-- hidden : table du menu ouvert (root.heroHidden), où le × note les clés des annonces fermées.
-- memo : table qui survit aux reconstructions de la page (root) ; on y garde l'annonce affichée.
function HERO:SetItems(items, hidden, memo)
    self.hidden, self.memo = hidden, memo
    self.items = items
    -- La page est refaite à l'arrivée des données : le menu (memo) se souvient du chargement pour jouer l'intro.
    if memo then
        if items[1] and items[1].loading then
            memo.heroLoading = items[1]
        elseif memo.heroLoading then
            self.intro = { at = RealTime(), from = memo.heroLoading }
            memo.heroLoading = nil
        end
    end
    local start = 1
    for i, it in ipairs(items) do
        if memo and it.key ~= nil and it.key == memo.heroKey then start = i end
    end
    self:Show(start, true)
end

function HERO:HideCurrent()
    local it = self.items[self.index]
    if not it or self.closing then return end
    if self.hidden and it.key then self.hidden[it.key] = true end
    table.remove(self.items, self.index)
    if #self.items == 0 then
        -- Plus rien à montrer : fondu, puis la vitrine se replie et les cartes remontent.
        self.closing = true
        self:SetMouseInputEnabled(false)
        UI.Play(self, "close", 0.4)
        return
    end
    self:Show(self.index)
    self.prevPal = palOf(it)
end

function HERO:Show(i, instant)
    local n = #self.items
    self.prevPal = instant and nil or palOf(self.items[self.index])
    self.index = ((i - 1) % n) + 1
    if self.memo then self.memo.heroKey = self.items[self.index].key end
    self.nextSwap = RealTime() + 8
    if not instant then UI.Play(self, "swap", 0.3) end
    local it = self.items[self.index]
    local pal = palOf(it)
    self.action:SetVisible(it.action ~= nil)
    if it.action then
        self.action:SetLabel(it.action)
        self.action:SetIcon(it.url and "arrow-square-out" or "arrow-right", true)
        self.action:SetColors(pal.btn, UI.Mix(pal.btn, color_white, 0.15), pal.onBtn)
    end
    local multi = n > 1
    self.prev:SetVisible(multi)
    self.next:SetVisible(multi)
    self.seen:SetVisible(not it.loading)
    -- Icônes claires au repos, fond gris et icône blanche au survol (comme .hero .ico de la maquette).
    for _, b in ipairs({ self.prev, self.next, self.seen }) do b:SetColors(pal.dot, UI.Colors.Text) end
    self:InvalidateLayout(true)
end

function HERO:Think()
    if self.closing then
        local t = UI.Progress(self, "close", UI.Ease.linear)
        self:SetAlpha(255 * math.max(1 - t * 2.5, 0))
        local k = 1 - UI.Ease.inOut(math.Clamp((t - 0.3) / 0.7, 0, 1))
        self:SetTall(math.Round(S(HERO_H) * k))
        self:DockMargin(0, 0, 0, math.Round(S(28) * k))
        self:InvalidateParent()
        if t >= 1 then self:Remove() end
        return
    end
    -- Intro : le bouton d'action arrive avec le contenu, les flèches et le × avec les points ; puis tout redevient normal.
    if self.intro then
        local t = RealTime() - self.intro.at
        local content = math.Clamp((t - INTRO.contentAt) / INTRO.contentDur, 0, 1)
        local nav = math.Clamp((t - INTRO.dotsAt) / 0.3, 0, 1)
        self.action:SetAlpha(255 * content)
        for _, b in ipairs({ self.prev, self.next, self.seen }) do b:SetAlpha(255 * nav) end
        if t > INTRO.lightAt + 0.4 then
            self.intro = nil
            self.action:SetAlpha(255)
            for _, b in ipairs({ self.prev, self.next, self.seen }) do b:SetAlpha(255) end
            self.nextSwap = RealTime() + 8 -- les 8 s avant la diapositive suivante comptent après l'intro
        end
        return
    end
    if #self.items > 1 and RealTime() > self.nextSwap and not self:IsChildHovered() and not self:IsHovered() then
        self:Show(self.index + 1)
    end
end

-- Bloc de gauche : lignes de la phrase et hauteur totale, pour le centrer verticalement.
function HERO:LeftBlock(it, h)
    local textFont, titleFont = UI.Font(14, 500), UI.Font(24, 700)
    local lines = UI.Wrap(it.text or "", textFont, S(LEFT_W))
    if #lines > 2 then lines = { lines[1], UI.Ellipsis(lines[2] .. " …", textFont, S(LEFT_W)), cut = true } end
    local lh = S(14 * 1.4)
    local blockH = S(20) + S(10) + UI.LineH(titleFont) + S(6) + #lines * lh
    if it.action then blockH = blockH + S(16) + S(34) end
    return lines, lh, blockH, math.Round((h - blockH) / 2)
end

function HERO:PerformLayout(w, h)
    -- Coin haut droit, comme la maquette (de droite à gauche) : × à 15 px du bord, 4 px, flèche suivante,
    -- 8 px, points (6 px, 5 px d'écart), 8 px, flèche précédente. Le × est toujours là : rien ne bouge.
    local right = w - S(15) - self.seen:GetWide()
    self.seen:SetPos(right, S(15))
    right = right - S(4) - self.next:GetWide()
    self.next:SetPos(right, S(15))
    local n = #self.items
    local dotsW = n * S(6) + (n - 1) * S(5)
    self.dotsX = right - S(8) - dotsW
    self.prev:SetPos(self.dotsX - S(8) - self.prev:GetWide(), S(15))
    -- Pastille du modèle : sous ce qui est visible (flèches et points s'il y a plusieurs annonces, sinon la croix seule).
    local left = (n > 1 and self.prev:GetPos()) or self.seen:GetPos()
    local pad = S(3)
    self.pager = { left - pad, S(15) - pad, w - S(15) + pad - (left - pad), self.seen:GetTall() + pad * 2 }

    local it = self.items[self.index]
    if it and it.action then
        local _, _, blockH, top = self:LeftBlock(it, h)
        -- Bannière sans texte (visual.hideText) : le bouton seul, en bas à gauche.
        if bareOf(it) then top, blockH = h - S(PADX) - S(34), S(34) end
        self.action:SetPos(S(PADX), top + blockH - S(34))
    end
end

-- Contenu de droite, aligné sur le bord droit (x = right) et centré sur cy. Renvoie rien.

--[[ Pastilles (maquettes/limule_stats2.html) : une par ligne, alignées à droite, 30 px, bouts ronds. Tout est opaque.
     5c (PILL_SOLID) : couleur pleine et texte foncé, neutre = fond de droite + 16 % de pal.dot, texte clair.
     5b : fond de droite teinté à 22 % (10 % de pal.dot pour le neutre), texte éclairci. ]]--
local PILL_SOLID = false  -- teintées (5b) : dans la vitrine, seul le bouton d'action est en couleur pleine
local PILL_COL = { bad = "Bad", warn = "Warn", info = "Info" }
local PILL_ON = { bad = Color(43, 11, 13), warn = Color(42, 31, 5), info = Color(10, 22, 38) }

local function pillColors(level, pal)
    local col = PILL_COL[level] and UI.Colors[PILL_COL[level]]
    if PILL_SOLID then
        if not col then return UI.Mix(pal.grad, pal.dot, 0.16), UI.Colors.Text end
        return col, PILL_ON[level]
    end
    if not col then return UI.Mix(pal.grad, pal.dot, 0.10), pal.text end
    -- Texte éclairci en sombre ; en clair, la couleur foncée du thème se lit déjà.
    return UI.Mix(pal.grad, col, 0.22), UI.Theme == "light" and col or UI.Mix(col, color_white, 0.4)
end

local function paintPills(pnl, list, right, cy, pal, a, maxW)
    local font = UI.Font(13, 600)
    local h, gap, pad, icon = S(30), S(8), S(12), S(15)
    local total = #list * h + (#list - 1) * gap
    local y = math.Round(cy - total / 2)
    for _, p in ipairs(list) do
        local bg, fg = pillColors(p.level, pal)
        local text = UI.Ellipsis(p.text, font, maxW - pad * 2 - icon - S(8))
        local w = pad + icon + S(8) + UI.TextW(text, font) + pad
        local x = right - w
        if text ~= p.text then UI.TipZone(pnl, x, y, w, h, p.text) end
        UI.Pill(x, y, w, h, UI.Alpha(bg, a))
        -- Icône pleine pour ce qui demande de l'attention, simple coche pour le reste.
        UI.DrawIcon(p.icon, x + pad + icon / 2, y + h / 2, 15, UI.Alpha(fg, a), p.level and "fill" or nil)
        UI.TextMid(text, font, x + pad + icon + S(8), y + h / 2, UI.Alpha(fg, a))
        y = y + h + gap
    end
end

local function paintRows(pnl, rows, right, cy, pal, a, maxW)
    local nameFont, descFont = UI.Font(14, 700), UI.Font(13, 500)
    local nameCol = S(110)
    for _, r in ipairs(rows) do nameCol = math.max(nameCol, UI.TextW(r.name, nameFont)) end
    local descW = 0
    for _, r in ipairs(rows) do descW = math.max(descW, UI.TextW(r.desc or "", descFont)) end
    local blockW = math.min(math.max(nameCol + S(12) + descW, S(300)), maxW)
    local rowH = UI.LineH(nameFont)
    local total = #rows * rowH + (#rows - 1) * S(10)
    local x, y = right - blockW, math.Round(cy - total / 2)
    for _, r in ipairs(rows) do
        draw.SimpleText(r.name, nameFont, x, y, UI.Alpha(UI.Colors.Text, a))
        if r.desc then
            UI.DrawFit(pnl, r.desc, descFont, x + nameCol + S(12), y + math.Round((rowH - UI.LineH(descFont)) / 2),
                blockW - nameCol - S(12), UI.Alpha(pal.text, a))
        end
        y = y + rowH + S(10)
    end
end

local function paintNotes(pnl, notes, right, cy, pal, a, maxW)
    local font = UI.Font(13, 500)
    local textW = 0
    for _, n in ipairs(notes) do textW = math.max(textW, UI.TextW(n, font)) end
    local blockW = math.min(S(25) + textW, maxW)
    local rowH = UI.LineH(font)
    local total = #notes * rowH + (#notes - 1) * S(10)
    local x, y = right - blockW, math.Round(cy - total / 2)
    for _, n in ipairs(notes) do
        UI.DrawIcon("check", x + S(7), y + rowH / 2, 15, UI.Alpha(pal.dot, a))
        UI.DrawFit(pnl, n, font, x + S(25), y, blockW - S(25), UI.Alpha(pal.text, a))
        y = y + rowH + S(10)
    end
end

--[[ Fond de la vitrine : uni jusqu'à 35 % de la largeur, puis dégradé jusqu'au bord droit, dans le cadre.
     Par Limule.Paint quand la lib a chargé : maillage tramé (plus de marches) qui rend la couleur de la maquette
     au niveau près (UI.UnGM ; mesuré le 24/09). Tout le fond passe par lui : la partie unie dessinée par surface
     sortait 3 niveaux plus claire, d'où une cassure au début du dégradé. Sinon, bandes opaques (UI.HGradient). ]]--
local paintFailed = false
-- Écart du dégradé : la couleur claire de droite est poussée à 1,8 fois son écart avec le fond (demandé le 24/09).
local GRAD_BOOST = 1.8
function HERO:PaintGradient(gx, w, h, bg, base)
    local rr = math.max(UI.R() - 1, 0)
    local grad = UI.PC(self, "gb")
    grad.r = math.Clamp(math.Round(bg.r + (base.r - bg.r) * GRAD_BOOST), 0, 255)
    grad.g = math.Clamp(math.Round(bg.g + (base.g - bg.g) * GRAD_BOOST), 0, 255)
    grad.b = math.Clamp(math.Round(bg.b + (base.b - bg.b) * GRAD_BOOST), 0, 255)
    local P = Limule.Paint
    if not P or paintFailed then
        UI.HGradient(gx, 1, w - gx - 1, h - 2, bg, grad, rr)
        return
    end
    local cols = self.paintCols
    if not cols then cols = {} self.paintCols = cols end
    local c1, c2 = UI.UnGM(UI.PC(self, "p1"), bg), UI.UnGM(UI.PC(self, "p2"), grad)
    -- Un maillage ignore l'opacité des panneaux (fondu du menu, changement de page) : on la met dans les couleurs.
    local a = UI.PanelAlpha(self)
    if a <= 0 then return end
    c1.a, c2.a = math.Round(255 * a), math.Round(255 * a)
    cols[1], cols[2], cols[3], cols[4] = c1, c2, c2, c1
    P.startVGUI()
    local ok, err = pcall(P.rects.drawRect, 1, 1, gx - 1, h - 2, c1)
    if ok then ok, err = pcall(P.rects.drawRect, gx, 1, w - 1 - gx, h - 2, cols) end
    P.endVGUI()
    if not ok then
        paintFailed = true
        Limule.Log("limule").warn("paint gradient failed, back to bands: %s", tostring(err))
    end
end

-- Chargement : le pingouin rebondit, « Chargement… » à côté, le temps que les annonces arrivent.
function HERO:PaintLoading(it, w, h)
    local pal = palOf(it)
    UI.Box(0, 0, w, h, pal.bg, pal.border)
    UI.MaskBegin(1, 1, w - 2, h - 2, math.max(UI.R() - 1, 0))
    self:PaintGradient(math.Round(w * 0.35), w, h, pal.bg, pal.grad)
    UI.MaskEnd()
    local size = S(48)
    local x = S(PADX)
    local cy = math.Round(h / 2)
    UI.DrawLoader(x + size / 2, cy - S(4), size)
    local titleFont, textFont = UI.Font(20, 700), UI.Font(14, 500)
    local tx = x + size + S(20)
    local th = UI.LineH(titleFont) + S(4) + UI.LineH(textFont)
    draw.SimpleText(it.title or "", titleFont, tx, cy - th / 2, UI.Colors.Text)
    draw.SimpleText(it.text or "", textFont, tx, cy - th / 2 + UI.LineH(titleFont) + S(4), pal.text)
end

--[[ Modèle (V5 + E1), pour une annonce qui donne it.visual : halo de la couleur de l'annonce, carte en retrait (penchée de -4°, à 72 %, à moitié
     transparente, bord droit à 190 px et haut à 64 px), carte de devant penchée qui déborde du bandeau.
     À chaque changement d'annonce, la carte arrive en fondu en glissant depuis la droite et se redresse.
     fade : opacité du contenu (fin du chargement) ; sw : avancée du changement d'annonce. ]]--
function HERO:PaintVisuals(it, w, h, pal, from, sw, fade)
    local def, v = UI.HeroVisual(it.visual, it)
    if not def then return end
    local alpha = UI.PanelAlpha(self)
    UI.HeroClipBegin(self, w, h)
    if v.halo ~= false then UI.PaintHeroHalo(self, w, h, UI.LerpColor(UI.PC(self, "halo"), sw, from.tint, pal.tint), fade * alpha) end
    -- Une matrice tourne aussi la découpe de vgui : on la coupe, celle du GPU (aux bords du bandeau) la remplace.
    local was = DisableClipping(true)
    local ctx = self.visualCtx
    if not ctx then ctx = {} self.visualCtx = ctx end
    ctx.pal, ctx.tint, ctx.item, ctx.clip = pal, pal.tint, it, UI.HeroClip
    local k = 1 - sw
    -- Bannière composée (layers) : elle dessine tout le bandeau elle-même, sans carte.
    if def.banner then
        ctx.front, ctx.fade = true, fade * sw
        ctx.alpha = ctx.fade * alpha
        local ok, err = pcall(def.banner, self, w, h, v, ctx, k)
        if not ok then
            def.failed = true
            Limule.Log("limule").warn("hero visual %s failed, showing the fallback: %s", tostring(def.id), tostring(err))
        end
        DisableClipping(was)
        UI.HeroClipEnd()
        return
    end
    local bdef, bv = UI.HeroBackVisual(def, v, it)
    if bdef then
        local bw, bh = UI.HeroVisualSize(bdef, bv, it)
        bw, bh = S(bw), S(bh)
        ctx.front, ctx.fade = false, fade * sw * 0.5
        ctx.alpha = ctx.fade * alpha
        UI.DrawHeroCard(self, bdef, bv, w - S(190) - bw + math.Round(S(20) * k), S(64), bw, bh, -4, 0.72, "topright", ctx)
    end
    local fw, fh = UI.HeroVisualSize(def, v, it)
    fw, fh = S(fw), S(fh)
    ctx.front, ctx.fade = true, fade * sw
    ctx.alpha = ctx.fade * alpha
    UI.DrawHeroCard(self, def, v, w - S(def.right or 60) - fw + math.Round(S(30) * k), S(def.top or 30) + math.Round(S(10) * k),
        fw, fh, (def.angle or 5) + 4 * k, 1, "center", ctx)
    DisableClipping(was)
    UI.HeroClipEnd()
end

function HERO:Paint(w, h)
    local it = self.items[self.index]
    if not it then return end
    if it.loading then return self:PaintLoading(it, w, h) end
    local pal = palOf(it)
    local sw = UI.Progress(self, "swap")
    local from = self.prevPal or pal

    -- Fond : couleur de l'élément (glisse depuis celle du précédent), puis dégradé vers la droite.
    local bg = UI.LerpColor(UI.PC(self, "bg"), sw, from.bg, pal.bg)
    local grad = UI.LerpColor(UI.PC(self, "grad"), sw, from.grad, pal.grad)
    UI.Box(0, 0, w, h, bg, UI.LerpColor(UI.PC(self, "bd"), sw, from.border, pal.border))
    -- Dégradé, visuels et filigrane sont rectangulaires : un masque les garde dans les coins arrondis du bandeau.
    UI.MaskBegin(1, 1, w - 2, h - 2, math.max(UI.R() - 1, 0))
    local gx = math.Round(w * 0.35)
    self:PaintGradient(gx, w, h, bg, grad)

    -- Intro (fin du chargement) : tout le contenu arrive en fondu ; le pingouin et les points sont dessinés plus bas.
    local t = self.intro and (RealTime() - self.intro.at)
    local fade = t and math.Clamp((t - INTRO.contentAt) / INTRO.contentDur, 0, 1) or 1
    -- Modèle : le visuel passe sous le texte, à la place du filigrane et du contenu de droite.
    if it.visual then self:PaintVisuals(it, w, h, pal, from, sw, fade) end
    local m0 = surface.GetAlphaMultiplier()
    if t then surface.SetAlphaMultiplier(m0 * fade) end

    -- Filigrane : grand glyphe coupé par le bord, couleur calculée (opaque) sur le fond de droite.
    if it.glyph and not it.visual then
        local glyphCol = UI.LerpColor(UI.PC(self, "glyph"), sw, grad, UI.Mix(pal.grad, pal.tint, 0.07))
        draw.SimpleText(UI.Icon(it.glyph) or "", UI.IconFont(220, "fill"), w + S(10), -S(30), glyphCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end
    UI.MaskEnd()

    -- Bloc de gauche : fondu + léger glissement à chaque changement.
    local a = 255 * sw
    local ox = math.Round((1 - sw) * S(12))
    local x = S(PADX) + ox
    local lines, lh, _, top = self:LeftBlock(it, h)
    local titleFont, textFont = UI.Font(24, 700), UI.Font(14, 500)
    if not bareOf(it) then
        local pw = UI.DrawPill(it.tag or "", x, top + S(10), pal.tint, false, pal.bg)
        if it.src then UI.TextMid(it.src, UI.Font(12, 500), x + pw + S(8), top + S(10), UI.Alpha(pal.tag, a)) end
        local y = top + S(20) + S(10)
        UI.DrawFit(self, it.title or "", titleFont, x, y, S(LEFT_W), UI.Alpha(UI.Colors.Text, a))
        y = y + UI.LineH(titleFont) + S(6)
        local shift = math.Round((lh - UI.LineH(textFont)) / 2)
        for i, l in ipairs(lines) do
            draw.SimpleText(l, textFont, x, y + (i - 1) * lh + shift, UI.Alpha(pal.text, a))
        end
        if lines.cut then UI.TipZone(self, x, y, S(LEFT_W), #lines * lh, it.text) end
    end

    -- Contenu de droite : sous le pager, centré sur la zone [28, h].
    local r = not it.visual and it.right
    if r then
        local right = w - S(PADX) + ox
        local cy = math.Round((S(28) + h) / 2)
        local maxW = w - S(PADX) * 2 - S(LEFT_W) - S(RIGHT_GAP)
        if r.pills then paintPills(self, r.pills, right, cy, pal, a, maxW)
        elseif r.rows then paintRows(self, r.rows, right, cy, pal, a, maxW)
        elseif r.notes then paintNotes(self, r.notes, right, cy, pal, a, maxW) end
    end
    surface.SetAlphaMultiplier(m0)

    -- Modèle : pastille sombre sous les flèches, les points et la croix (elle arrive avec eux pendant l'intro).
    local onPager = it.visual and self.pager
    if onPager then
        local nav = t and math.Clamp((t - INTRO.dotsAt) / 0.3, 0, 1) or 1
        local light = UI.Theme == "light"
        local p = self.pager
        if nav > 0 then UI.Box(p[1], p[2], p[3], p[4], UI.Alpha(light and color_white or PAGER_BG, (light and 150 or 140) * nav), nil, S(6)) end
    end

    -- Points ronds : celui de l'élément affiché s'éclaire, les autres à 15 % de blanc.
    -- Pendant l'intro, ils popent un par un (grossissent jusqu'à 1,5 puis se posent), puis le bon s'éclaire.
    if #self.items > 1 and self.dotsX then
        local d, gap = S(6), S(5)
        local cyDots = S(15) + S(14)
        for i = 1, #self.items do
            local lit = i == self.index and (not t or t >= INTRO.lightAt)
            local on = UI.Anim(self, "dot" .. i, lit and 1 or 0, 14)
            local off = onPager and UI.Mix(UI.Mix(pal.grad, PAGER_BG, 0.55), color_white, 0.22) or UI.Mix(pal.grad, color_white, 0.15)
            local col = UI.LerpColor(UI.PC(self, "dot" .. i), on, off, pal.dot)
            local size = d
            if t then
                local p = math.Clamp((t - INTRO.dotsAt - (i - 1) * INTRO.dotGap) / INTRO.dotDur, 0, 1)
                size = p < 0.6 and d * 1.5 * UI.Ease.out(p / 0.6) or d * (1.5 - 0.5 * (p - 0.6) / 0.4)
            end
            if size > 0.5 then UI.Dot(self.dotsX + (i - 1) * (d + gap) + d / 2, cyDots, size, col) end
        end
    end

    if t then self:PaintIntroOut(t, w, h, pal) end
end

-- Ce qui part : le pingouin recule en roulant et sort par la gauche, le texte du chargement s'efface.
function HERO:PaintIntroOut(t, w, h, pal)
    local size = S(48)
    local x = S(PADX)
    local cy = math.Round(h / 2)
    if t < INTRO.out then
        local p = t / INTRO.out
        p = p * p -- part doucement, puis accélère
        UI.DrawLogo(x + size / 2 - S(110) * p, cy - S(4), size, size, -420 * p)
    end
    if t < INTRO.textOut then
        local from = self.intro.from
        local k = t / INTRO.textOut
        local col, textCol = UI.Alpha(UI.Colors.Text, 255 * (1 - k)), UI.Alpha(pal.text, 255 * (1 - k))
        local titleFont, textFont = UI.Font(20, 700), UI.Font(14, 500)
        local tx = x + size + S(20) - math.Round(S(6) * k)
        local th = UI.LineH(titleFont) + S(4) + UI.LineH(textFont)
        draw.SimpleText(from.title or "", titleFont, tx, cy - th / 2, col)
        draw.SimpleText(from.text or "", textFont, tx, cy - th / 2 + UI.LineH(titleFont) + S(4), textCol)
    end
end

vgui.Register("LimuleUIHero", HERO, "Panel")

-- === Carte d'addon ============================================================
--[[ Maquette maquettes/limule_cards5.html, modèle G5a (validé le 24/09) : carré gris avec l'icône de l'addon,
     nom, version (« 1.0.0 → 1.1.0 » s'il y a une mise à jour), état en haut à droite. Une alerte, un échec
     ou un addon trop ancien font de l'état un bouton qui mène au souci. En bas : « par Limule   13 réglages »,
     qui glisse au survol pour laisser place à « Clique pour … ». Grise au repos, la carte passe au survol
     au vert de la lib (carré, icône, nom, bord de 2 px, indice) : C7 de maquettes/limule_cards6.html
     et B1 de limule_cards7.html, en vert. En échec : sa couleur d'état. ]]--

local CARD = {}

--[[ Survol de chaque carte à la dernière image, par id d'addon. Quand un instantané arrive, la page est
     reconstruite : la carte neuve reprend ce survol, et pendant 0,3 s on regarde la souris nous-mêmes,
     GMod ne la voyant pas tout de suite sur un panneau qui vient d'être créé (sinon la carte s'éteint
     une image puis se rallume). ]]--
local hoverMemo = {}

-- Mesures relevées dans la maquette (px 1080p) : carte 169 de haut, marge 17 (bord compris), carré de 40.
local CARD_H, PAD, SQUARE = 169, 17, 40

function CARD:Init()
    self:SetText("")
    self:SetTall(S(CARD_H))
end

-- e = entrée d'addon de l'instantané ; info = { fields, checksOk, checksTotal, alerts, update } calculé par la page.
function CARD:Setup(e, info, index, fresh, player)
    self.e, self.info, self.player = e, info or {}, player
    self.parts = nil
    if fresh then UI.Play(self, "in", 0.32, 0.04 * (index - 1)) end
    local m = hoverMemo[e.id]
    if not fresh and m and RealTime() - m.at < 0.5 then
        UI.AnimSet(self, "h", m.h)
        self.graceUntil = RealTime() + 0.3
    end
    self:SetCursor((player and not e.canConfig) and "arrow" or "hand")
    if player and not e.canConfig then self:SetMouseInputEnabled(false) end
end

-- Couleur du survol : le vert de la lib, ou la couleur de l'état pour un addon en échec ou trop ancien.
function CARD:Tint()
    local C, state = UI.Colors, self.e.state
    return (state == "failed" and C.Bad) or (state == "incompatible" and C.Warn) or C.AccentText
end

-- Le souci à montrer en bouton : texte, couleur, destination (Santé, à l'endroit du point) ; rien si tout va bien.
function CARD:Issue()
    local e, C = self.e, UI.Colors
    if self.player then return end
    if e.state == "failed" then return UI.T("state.failed"), C.Bad, "health" end
    if e.state == "incompatible" then return UI.T("state.incompatible"), C.Warn, "health" end
    local n = self.info.alerts or 0
    if n > 0 then return UI.Plural("state.alerts", n), C.Warn, "health" end
end

-- Où mène un clic sur la carte (page, onglet) et la phrase de l'indice.
function CARD:Target()
    local e = self.e
    if e.state == "failed" then return "health", nil, "home.hint_error" end
    if e.state == "incompatible" then return "health", nil, "home.hint_old" end
    if self.player or Limule.Config.List[e.id] then return "addon", "config", "home.hint_config" end
    return "addon", nil, "home.hint_open"
end

function CARD:DoClick()
    local root = self:GetParentRoot()
    if not IsValid(root) then return end
    local page, sub
    if self.issueHot then
        page = "health"
    else
        page, sub = self:Target()
    end
    -- Santé s'ouvre à l'endroit où le souci de cet addon est écrit.
    if page == "health" then return root:Go("health", { focus = self.e.id }) end
    root:Go("addon", { id = self.e.id, sub = sub })
end

function CARD:GetParentRoot()
    local p = self
    while IsValid(p) and not p.limuleRoot do p = p:GetParent() end
    return p
end

--[[ Lueur sous la souris : un disque vert LimuleLib (couleur d'état pour une carte en échec) centré sur le
     curseur, qui s'efface vers ses bords, coupé à la forme de la carte (masque arrondi : un rectangle laissait
     la lueur déborder dans les coins). Il suit la souris en douceur.
     Par Limule.Paint (dégradé tramé) ; rien sans lui. ]]--
local GLOW_R, GLOW_K = 150, 0.4 -- rayon, et force (part de la lueur des bannières : un survol reste discret)
function CARD:PaintGlow(w, h, y0, hov)
    local a = UI.PanelAlpha(self) * hov
    if a <= 0.01 then return end
    local mx, my = self:CursorPos()
    local gx = UI.Anim(self, "gx", mx, 20)
    local gy = UI.Anim(self, "gy", my, 20)
    UI.MaskBegin(1, y0 + 1, w - 2, h - 2, math.max(UI.R() - 1, 0))
    UI.PaintGlow(gx, gy, S(GLOW_R), S(GLOW_R), self:Tint(), a * GLOW_K)
    UI.MaskEnd()
    self:Scissor() -- Limule.Paint retire le découpage en sortant
end

-- Zone visible de la page (la zone qui défile) en coordonnées écran, nil hors d'une page.
function CARD:ViewClip()
    local p = self:GetParent()
    while IsValid(p) and not p.GetVBar do p = p:GetParent() end
    if not IsValid(p) then return nil end
    local x, y = p:LocalToScreen(0, 0)
    return x, y, x + p:GetWide(), y + p:GetTall()
end

function CARD:Scissor()
    local c = self.clip
    if c then render.SetScissorRect(c[1], c[2], c[3], c[4], true) end
end

-- La carte se soulève au survol (et glisse à l'arrivée) : elle dessine hors de son cadre, sinon le haut est coupé.
-- Sans découpage, elle débordait aussi de la fenêtre en bas de page : on la coupe donc au cadre de la zone qui défile.
function CARD:Paint(w, h)
    local x0, y0, x1, y1 = self:ViewClip()
    if x0 and (x1 <= x0 or y1 <= y0) then return true end
    self.clip = x0 and { x0, y0, x1, y1 } or nil
    local was = DisableClipping(true)
    self:Scissor()
    self:PaintCard(w, h)
    if self.clip then render.SetScissorRect(0, 0, 0, 0, false) end
    DisableClipping(was)
    return true
end

-- État en haut à droite (top = haut du contenu). Renvoie la largeur prise.
function CARD:PaintState(w, top, nameH)
    local text, col = self:Issue()
    local pad = S(PAD)
    if not text then
        self.issueHot = false
        if self.player then return 0 end
        return UI.DrawState(UI.T("state.loaded"), w - pad, top + math.Round(nameH / 2) - S(2), "ok", true)
    end
    -- Bouton : point, texte, flèche ; il fonce et la flèche avance quand la souris est dessus.
    local font = UI.Font(12, 600)
    local bh, d, arrow = S(24), S(7), S(11)
    local bw = S(9) + d + S(6) + UI.TextW(text, font) + S(6) + arrow + S(9)
    local bx, by = w - pad - bw, top
    local mx, my = self:CursorPos()
    self.issueHot = self.hot and mx >= bx and mx < bx + bw and my >= by and my < by + bh
    local hot = UI.Anim(self, "ih", self.issueHot and 1 or 0, 18)
    UI.Pill(bx, by, bw, bh, UI.Mix(UI.Colors.Surface1, col, 0.13 + 0.12 * hot))
    local cy = by + bh / 2
    UI.Dot(bx + S(9) + d / 2, cy, d, col)
    UI.TextMid(text, font, bx + S(9) + d + S(6), cy, col)
    UI.DrawIcon("arrow-right", bx + bw - S(9) - arrow / 2 + math.Round(S(2) * hot), cy, 11, col, "bold")
    return bw
end

-- Version, suivie de « → 1.1.0 » en bleu s'il y a une mise à jour.
function CARD:PaintVersion(x, y)
    local C = UI.Colors
    local mono = UI.Font(12, 400, { mono = true })
    local version = self.e.version or ""
    draw.SimpleText(version, mono, x, y, C.Text3)
    local up = self.info.update
    if not up then return end
    local ax = x + UI.TextW(version, mono) + S(8)
    UI.DrawIcon("arrow-right", ax + S(11) / 2, y + UI.LineH(mono) / 2, 11, C.Info, "bold")
    draw.SimpleText(up, UI.Font(12, 500, { mono = true }), ax + S(11) + S(8), y, C.Info)
end

-- Morceaux de la ligne du bas, au repos : { text, style = nil | "b" | "m", gap }.
function CARD:FootParts()
    if self.parts then return self.parts end
    local e, info = self.e, self.info
    local parts = {}
    local function add(text, style, gap) parts[#parts + 1] = { text = text, style = style, gap = gap or 0 } end
    if e.state == "failed" then
        if e.errWhere then add(UI.T("home.err_in") .. " ") add(e.errWhere, "m") end
    elseif e.state == "incompatible" then
        if e.requires then add(UI.T("home.needs_lib") .. " ") add(tostring(e.requires), "b") end
    else
        if e.author then add(UI.T("home.by") .. " ") add(e.author, "b", S(12)) end
        if info.fields then
            -- « 13 réglages » avec le nombre en gras, quelle que soit la langue.
            local s, n = UI.Plural("home.fields", info.fields), tostring(info.fields)
            local i = string.find(s, n, 1, true)
            if i then
                if i > 1 then add(string.sub(s, 1, i - 1)) end
                add(n, "b")
                add(string.sub(s, i + #n))
            else
                add(s)
            end
        end
    end
    self.parts = parts
    return parts
end

-- Ligne du bas : au repos les infos, au survol elles montent en s'effaçant et l'indice arrive d'en dessous.
function CARD:PaintFoot(y0, h, hov)
    local C = UI.Colors
    local pad = S(PAD)
    local cy = y0 + h - pad - S(14)
    local fonts = { [false] = UI.Font(12, 500), b = UI.Font(12, 600), m = UI.Font(12, 400, { mono = true }) }
    if hov < 1 then
        local a = 255 * (1 - hov)
        local ry = cy - math.Round(S(4) * hov)
        local x = pad
        for _, p in ipairs(self:FootParts()) do
            local font = fonts[p.style or false]
            UI.TextMid(p.text, font, x, ry, UI.Alpha(p.style and C.Text2 or C.Text3, a))
            x = x + UI.TextW(p.text, font) + p.gap
        end
    end
    if hov > 0 then
        -- Sur le bouton d'état, l'indice dit où il mène ; ailleurs, où mène la carte.
        local key
        if self.issueHot then
            local _, _, go = self:Issue()
            key = go == "health" and (self.e.state == "loaded" and "home.hint_alert" or select(3, self:Target())) or select(3, self:Target())
        else
            key = select(3, self:Target())
        end
        local text, font = UI.T(key), fonts[false]
        local hy = cy + math.Round(S(4) * (1 - hov))
        local col = UI.Alpha(UI.Mix(C.Text2, self:Tint(), 0.25), 255 * hov)
        UI.TextMid(text, font, pad, hy, col)
        UI.DrawIcon("arrow-right", pad + UI.TextW(text, font) + S(6) + S(6), hy, 12, col, "bold")
    end
end

function CARD:PaintCard(w, h)
    local C = UI.Colors
    local e = self.e
    if not e then return true end
    local t = UI.Progress(self, "in")
    self:SetAlpha(255 * t)
    local lift = math.Round((1 - t) * S(10))
    local hot = self:IsHovered()
    if not hot and RealTime() < (self.graceUntil or 0) then
        local mx, my = self:CursorPos()
        hot = mx >= 0 and my >= 0 and mx < w and my < h
    end
    self.hot = hot
    local hov = UI.Anim(self, "h", hot and 1 or 0, 16)
    local m = hoverMemo[e.id]
    if not m then m = {} hoverMemo[e.id] = m end
    m.h, m.at = hov, RealTime()
    local y0 = lift - math.Round(S(1) * hov)

    local failed = e.state == "failed" or e.state == "incompatible"
    -- Survol volontairement discret : le fond s'éclaircit d'un demi-cran de gris sur toutes les cartes. Une carte en échec garde sa teinte
    -- et son bord rouges tels quels (avant, ils se renforçaient aussi : l'effet était bien plus fort qu'ailleurs).
    local bg, bd
    if failed then
        bg = UI.LerpColor(UI.PC(self, "bg"), hov * 0.5, UI.Mix(C.Surface1, C.Bad, 0.05), UI.Mix(C.Surface2, C.Bad, 0.05))
        bd = UI.Mix(C.Line, C.Bad, 0.22)
    else
        -- Le bord passe au vert de la lib au survol.
        bg = UI.LerpColor(UI.PC(self, "bg"), hov * 0.5, C.Surface1, C.Surface2)
        bd = UI.LerpColor(UI.PC(self, "bd"), hov, C.Line, UI.Mix(C.Line, self:Tint(), 0.35))
    end
    -- Bord de 1 px, 2 px au survol : le 2e pixel passe en fondu du fond à la couleur du bord (pas de saut).
    local r, one = UI.R(), S(1)
    UI.RoundRect(0, y0, w, h, r, bd)
    UI.RoundRect(one, y0 + one, w - one * 2, h - one * 2, math.max(r - one, 0), UI.LerpColor(UI.PC(self, "ring"), hov, bg, bd))
    UI.RoundRect(one * 2, y0 + one * 2, w - one * 4, h - one * 4, math.max(r - one * 2, 0), bg)
    self:PaintGlow(w, h, y0, hov)

    local pad = S(PAD)
    local top = y0 + pad
    -- Carré gris avec l'icône de l'addon (déclarée par le dev, sinon une pièce de puzzle), en couleur au survol.
    local sq = S(SQUARE)
    local tint = self:Tint()
    UI.Box(pad, top, sq, sq, UI.LerpColor(UI.PC(self, "sq"), hov, C.Surface2, UI.Mix(C.Surface2, tint, 0.14)))
    UI.DrawIcon(e.icon or "puzzle-piece", pad + sq / 2, top + sq / 2, 22, UI.LerpColor(UI.PC(self, "ic"), hov, C.Text2, UI.Mix(C.Text2, tint, 0.7)))

    local nameFont = UI.Font(16, 700)
    local nameH = UI.LineH(nameFont)
    local stateW = self:PaintState(w, top, nameH)
    local tx = pad + sq + S(12)
    UI.DrawFit(self, e.name, nameFont, tx, top, w - tx - pad - stateW - S(8),
        UI.LerpColor(UI.PC(self, "nm"), hov, C.Text, UI.Mix(C.Text, tint, 0.15)))
    local verY = top + nameH + S(3)
    self:PaintVersion(tx, verY)

    local desc = e.desc
    if e.state == "failed" then desc = UI.T("home.failed_desc")
    elseif e.state == "incompatible" then desc = UI.T("home.old_desc") end
    if desc then
        local font = UI.Font(13, 500)
        local descY = math.max(top + sq, verY + UI.LineH(UI.Font(12, 400, { mono = true }))) + S(12)
        local lines = UI.Wrap(desc, font, w - pad * 2)
        -- Interligne 1,5 comme la maquette ; le texte est centré dans sa ligne.
        local lh = S(13 * 1.5)
        local shift = math.Round((lh - UI.LineH(font)) / 2)
        for i = 1, math.min(#lines, 2) do
            local l = lines[i]
            if i == 2 and #lines > 2 then l = UI.Ellipsis(l .. " …", font, w - pad * 2) end
            draw.SimpleText(l, font, pad, descY + (i - 1) * lh + shift, C.Text2)
        end
        if #lines > 2 then UI.TipZone(self, pad, descY, w - pad * 2, 2 * lh, desc) end
    end

    if not self.player then self:PaintFoot(y0, h, hov) end
    return true
end

function CARD:OnCursorEntered() UI.Sound("hover") end

vgui.Register("LimuleUIAddonCard", CARD, "DButton")

-- Carte vide qui pulse, en attendant l'instantané.
local function skeletonCard(parent)
    local p = vgui.Create("Panel", parent)
    p:SetTall(S(CARD_H))
    p.Paint = function(_, w, h)
        local C = UI.Colors
        local pulse = 0.5 + 0.5 * math.sin(RealTime() * 3)
        UI.Box(0, 0, w, h, C.Surface1, C.Line)
        local bar = UI.Alpha(C.Surface3, 120 + 80 * pulse)
        UI.Box(S(16), S(18), math.Round(w * 0.45), S(14), bar)
        UI.Box(S(16), S(42), S(50), S(10), bar)
        UI.Box(S(16), S(70), w - S(32), S(10), bar)
        UI.Box(S(16), S(88), math.Round(w * 0.6), S(10), bar)
    end
    return p
end

-- Infos d'une carte : nombre de réglages (config partagée), vérifications, mise à jour.
function UI.AddonInfo(data, e)
    local info = {}
    local def = Limule.Config.List[e.id]
    if def then
        local n = 0
        for _, f in ipairs(def.fields) do if f.type ~= "custom" then n = n + 1 end end
        info.fields = n
    end
    local ok, total, alerts = 0, 0, 0
    for _, c in ipairs(data and data.health and data.health.checks or {}) do
        if c.addon == e.id then
            total = total + 1
            if c.level == "ok" or c.level == "info" then ok = ok + 1 end
            if c.level == "warn" or c.level == "bad" then alerts = alerts + 1 end
        end
    end
    info.checksOk, info.checksTotal, info.alerts = ok, total, alerts
    for _, u in ipairs(data and data.updates and data.updates.list or {}) do
        if u.id == e.id then info.update = u.version end
    end
    return info
end

-- === Page =====================================================================

local function newsItems(data)
    local out = {}
    local icons = {}
    for _, e in ipairs(data and data.addons or {}) do icons[e.id] = e.icon end
    for i, n in ipairs(data and data.news or {}) do
        out[#out + 1] = { key = "news:" .. (n.id or i), kind = KIND_PAL[n.kind] and n.kind or "lib", glyph = n.kind == "addon" and "package" or "diamond",
                          tag = n.tag, src = n.src, title = n.title, text = n.text, action = n.action, url = n.url,
                          right = istable(n.points) and { notes = n.points } or nil,
                          -- Modèle choisi par l'annonce (champ visual de news.json) ; sans lui, la bannière d'avant.
                          visual = istable(n.visual) and n.visual or nil, icon = n.addon and icons[n.addon] or nil }
    end
    return out
end

-- Vitrine : état du serveur (toujours en premier), jaune s'il y a des points à regarder.
local function stateItem(root, data)
    local issues = UI.IssueCount(data)
    local loaded, total = 0, 0
    for _, e in ipairs(data and data.addons or {}) do
        total = total + 1
        if e.state == "loaded" then loaded = loaded + 1 end
    end
    local health = data and data.health
    local errors = health and #health.errors or 0
    local updates = UI.UpdateCount(data)
    local failed = loaded < total
    local text = (failed and errors > 0 and "state_both") or (failed and "state_failed") or (errors > 0 and "state_errors")
        or (issues > 0 and "state_checks") or "state_ok"
    return {
        key = "state", kind = issues > 0 and "warn" or "lib", glyph = "heartbeat",
        tag = UI.T("home.state_tag"),
        src = health and UI.T("home.checked_at", { time = os.date("%H:%M", health.at or os.time()) }) or nil,
        title = issues > 0 and UI.Plural("home.issues", issues) or UI.T("home.all_good"),
        text = UI.T("home." .. text),
        action = UI.T("home.open_health"), onClick = function() root:Go("health") end,
        right = { pills = {
            failed and { level = "bad", icon = "x-circle", text = UI.Plural("home.pill_failed", total - loaded, { total = total }) }
                or { icon = "check", text = UI.Plural("home.pill_loaded", total) },
            errors > 0 and { level = "warn", icon = "warning", text = UI.Plural("home.pill_errors", errors) }
                or { icon = "check", text = UI.T("home.pill_no_errors") },
            updates > 0 and { level = "info", icon = "arrow-circle-up", text = UI.Plural("home.pill_updates", updates) }
                or { icon = "check", text = UI.T("home.pill_no_updates") },
        } },
    }
end

-- Vitrine : « Découvrir plus d'addons » (catalogue moins ce que le serveur a déjà ; 3 au plus à droite).
-- Catalogue et lien de la boutique : ceux de versions.json (envoyés par le serveur), sinon ceux de sh_version.
local function storeItem(data)
    local have = {}
    for _, e in ipairs(data and data.addons or {}) do have[e.id] = true end
    local missing = {}
    local storeUrl = data and data.storeUrl or Limule.StoreURL
    if isstring(storeUrl) then
        local lang = Limule.I18n and Limule.I18n.Current and Limule.I18n.Current() or "en"
        if lang ~= "fr" and lang ~= "ru" then lang = "en" end
        storeUrl = string.gsub(storeUrl, "{lang}", lang)
        if storeUrl == "" then storeUrl = nil end
    end
    for _, c in ipairs(data and data.catalog or Limule.Catalog or {}) do
        if not have[c.id] and not Limule.Addons[c.id] then missing[#missing + 1] = c end
    end
    local rows = {}
    for i = 1, math.min(#missing, 3) do rows[i] = { name = missing[i].name, desc = missing[i].desc } end
    return {
        key = "store", kind = "addon", glyph = "package",
        tag = UI.T("home.store_tag"),
        src = #missing > 0 and UI.Plural("home.store_missing", #missing) or nil,
        title = UI.T("home.store_title"),
        text = UI.T("home.store_text"),
        action = storeUrl and UI.T("home.store_btn") or nil,
        url = storeUrl,
        right = #rows > 0 and { rows = rows } or nil,
    }
end

local function metaLine(top, data)
    local lib = data and data.lib
    if not lib or not data.admin then return end
    local items = {
        { UI.T("home.meta_lib"), lib.version, true },
        { UI.T("home.meta_db"), lib.backend == "mysql" and "MySQL"
            or lib.backend == "sqlite" and ("SQLite " .. (lib.sqlite or "")) or UI.T("home.meta_db_off") },
        { UI.T("home.meta_admin"), lib.adminMod or UI.T("home.none") },
        -- Langue du menu (celle du joueur) ; celle du serveur, pour les logs, reste dans le rapport de Santé.
        { UI.T("home.meta_lang"), string.upper(Limule.I18n.Current()) },
    }
    -- Mode dev : seulement quand il est allumé, en orange (il ne doit pas rester actif sur un serveur de joueurs).
    if lib.dev then items[#items + 1] = { UI.T("home.meta_dev"), UI.T("yes"), false, "Warn" } end
    local meta = vgui.Create("Panel", top)
    meta:Dock(RIGHT)
    meta:DockMargin(0, 0, S(8), 0)
    local small, bold, mono = UI.Font(12, 500), UI.Font(12, 600), UI.Font(12, 500, { mono = true })
    local w = 0
    for i, it in ipairs(items) do
        w = w + UI.TextW(it[1], small) + S(4) + UI.TextW(it[2], it[3] and mono or bold) + (i > 1 and S(18) or 0)
    end
    meta:SetWide(w)
    meta.Paint = function(_, _, h)
        local x = 0
        for i, it in ipairs(items) do
            if i > 1 then x = x + S(18) end
            draw.SimpleText(it[1], small, x, h / 2, UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + UI.TextW(it[1], small) + S(4)
            local font = it[3] and mono or bold
            draw.SimpleText(it[2], font, x, h / 2, UI.Colors[it[4] or "Text2"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + UI.TextW(it[2], font)
        end
    end
end

UI.Pages.home = {
    order = 1, icon = "house", live = true, needsData = true,
    Build = function(page, root, _, keepScroll)
        local data = root.data
        local staff = root.staff
        local lib = data and data.lib or {}
        UI.PageTop(page, root, {
            title = UI.T("title"),
            sub = (lib.server or "") .. ((staff and lib.map) and (" · " .. lib.map) or ""),
            right = function(top) metaLine(top, data) end,
        })
        local body = UI.PageBody(page)
        local fresh = not page.refreshing

        -- Vitrine, sans les annonces fermées depuis l'ouverture du menu (rien à montrer : pas de vitrine).
        local items
        local waiting = not data or (staff and data.onlineReady == false)
        if waiting then
            items = { { key = "loading", kind = "lib", loading = true, title = UI.T("loading"), text = UI.T("home.loading_news") } }
            if data then
                timer.Create("Limule.Home.WaitNews", 2, 1, function()
                    if IsValid(page) and root.current == "home" then Limule.Dash.Request(true) end
                end)
            end
        elseif staff then
            items = { stateItem(root, data) }
            for _, n in ipairs(newsItems(data)) do items[#items + 1] = n end
            items[#items + 1] = storeItem(data)
        else
            items = { {
                key = "welcome", kind = "lib", glyph = "diamond", tag = UI.T("home.welcome_tag"),
                title = UI.T("home.welcome_title", { name = LocalPlayer():Nick() }),
                text = UI.T("home.welcome_text"),
                action = UI.T("home.my_prefs"), onClick = function() root:Go("prefs") end,
            } }
        end
        root.heroHidden = root.heroHidden or {}
        local shown = {}
        for _, it in ipairs(items) do
            if not root.heroHidden[it.key] then shown[#shown + 1] = it end
        end
        if #shown > 0 then
            local hero = vgui.Create("LimuleUIHero", body)
            hero:Dock(TOP)
            hero:DockMargin(0, 0, 0, S(28))
            hero:SetItems(shown, root.heroHidden, root)
        end

        -- Addons
        local sec, hdr = UI.Section(body, staff and UI.T("home.your_addons") or UI.T("home.server_addons"),
            data and #data.addons or nil, 0)
        if staff and data then
            local issues = UI.IssueCount(data)
            local chip = vgui.Create("DButton")
            chip:SetText("")
            local label = issues > 0 and UI.Plural("home.issues", issues) or UI.T("home.all_good")
            local font = UI.Font(12, 700)
            chip:SetSize(UI.TextW(label, font) + S(40), S(30))
            chip.Paint = function(s, w, h)
                local C = UI.Colors
                local col = issues > 0 and C.Warn or C.Ok
                local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
                UI.Box(0, 0, w, h, UI.Mix(C.Bg, col, 0.1 + 0.05 * hov))
                UI.DrawIcon(issues > 0 and "warning-circle" or "check-circle", S(16), h / 2, 15, col, "fill")
                UI.TextMid(label, font, S(30), h / 2, col)
                return true
            end
            chip.DoClick = function() root:Go("health") end
            hdr:AddRight(chip)
        end

        local grid = vgui.Create("LimuleUIGrid", sec)
        grid:Dock(TOP)
        if not data then
            for _ = 1, 6 do skeletonCard(grid) end
            return
        end
        if #data.addons == 0 then
            UI.Empty(sec, UI.T("home.no_addons"), "puzzle-piece")
            return
        end
        for i, e in ipairs(data.addons) do
            local card = vgui.Create("LimuleUIAddonCard", grid)
            if not staff then card:SetTall(S(118)) end
            card:Setup(e, staff and UI.AddonInfo(data, e) or nil, i, fresh, not staff)
        end
    end,
}

