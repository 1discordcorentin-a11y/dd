-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_base.lua
--[[ Composants de base : bouton, bouton icône, interrupteur, zone qui défile, texte replié, choix segmenté,
     surface à lignes, grille, bloc repliable, en-tête de section, info-bulles.
     Tailles pensées en px 1080p (UI.S), couleurs du thème, animations par UI.Anim / UI.Play. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- Un panneau a changé de hauteur : ses parents refont leur mise en page (lignes, surfaces, zone qui défile).
function UI.Bubble(pnl)
    local p = IsValid(pnl) and pnl:GetParent()
    local depth = 0
    while IsValid(p) and depth < 12 do
        p:InvalidateLayout()
        if p.limuleRoot then break end
        p = p:GetParent()
        depth = depth + 1
    end
end

-- === Info-bulles ==============================================================
-- pnl.LimuleTip = "texte" (ou une fonction qui le renvoie) ; pnl.LimuleTipSide = "right" pour le rail.
-- Un texte coupé par UI.DrawFit / UI.TextMidFit montre aussi son texte complet (zones UI.TipZone).

local tip = { target = nil, since = 0, alpha = 0, text = "" }

-- Sous la souris : une zone de texte coupé (la plus précise), sinon un panneau avec LimuleTip. Renvoie panneau, zone.
local function tipOf(pnl)
    local mx, my = gui.MouseX(), gui.MouseY()
    local frame = FrameNumber()
    local depth = 0
    while IsValid(pnl) and depth < 4 do
        local zones = pnl._tipZones
        if zones and frame - (pnl._tipFrame or 0) <= 2 then
            local lx, ly = pnl:ScreenToLocal(mx, my)
            for _, z in ipairs(zones) do
                if lx >= z.x and lx < z.x + z.w and ly >= z.y and ly < z.y + z.h then return pnl, z end
            end
        end
        if pnl.LimuleTip then return pnl end
        pnl = pnl:GetParent()
        depth = depth + 1
    end
end

hook.Add("DrawOverlay", "Limule.UI.Tip", function()
    -- En jeu, curseur caché et aucune bulle en train de partir : rien à faire (le cas de presque toutes les images).
    if tip.alpha < 0.01 and not vgui.CursorVisible() then return end
    local hovered = vgui.GetHoveredPanel()
    local target, zone
    if hovered then target, zone = tipOf(hovered) end
    -- Les zones sont refaites à chaque image : on les reconnaît à leur texte.
    local key = zone and zone.text or nil
    local now = RealTime()
    if target ~= tip.target or key ~= tip.key then
        -- D'une bulle affichée à une autre (icônes du rail) : la nouvelle vient tout de suite, sans délai.
        local warm = IsValid(target) and tip.alpha > 0.5
        tip.target, tip.key, tip.since = target, key, warm and (now - 1) or now
    end

    local want = (IsValid(target) and now - tip.since > 0.35) and 1 or 0
    tip.alpha = tip.alpha + (want - tip.alpha) * math.min(RealFrameTime() * 16, 1)
    if tip.alpha < 0.01 then return end
    -- Texte et place ne suivent la cible que quand sa bulle est affichée : une bulle qui s'efface garde les siens.
    if want == 1 then
        if zone then
            tip.text = zone.text
            tip.x, tip.y = target:LocalToScreen(zone.x, zone.y)
            tip.w, tip.h = zone.w, zone.h
            tip.side = nil
        else
            local t = target.LimuleTip
            if isfunction(t) then t = t(target) end
            tip.text = tostring(t or "")
            tip.x, tip.y = target:LocalToScreen(0, 0)
            tip.w, tip.h = target:GetSize()
            tip.side = target.LimuleTipSide
        end
    end
    if tip.text == "" or not tip.x then return end

    local C = UI.Colors
    local font = UI.Font(12, 600)
    -- Un texte long (erreur, description) passe sur plusieurs lignes.
    local lines = UI.Wrap(tip.text, font, S(420))
    local lh = UI.LineH(font)
    local tw = 0
    for _, l in ipairs(lines) do tw = math.max(tw, UI.TextW(l, font)) end
    local pw, ph = tw + S(18), #lines * lh + S(10)
    local x, y
    local slide = math.Round((1 - tip.alpha) * S(6))
    if tip.side == "right" then
        x, y = tip.x + tip.w + S(8) + slide, tip.y + (tip.h - ph) / 2
    else
        x, y = tip.x + (tip.w - pw) / 2, tip.y + tip.h + S(6) + slide
    end
    x = math.Clamp(x, S(4), ScrW() - pw - S(4))
    y = math.Clamp(y, S(4), ScrH() - ph - S(4))
    local a = tip.alpha
    UI.Box(x, y, pw, ph, UI.Alpha(C.Surface3, 255 * a), UI.Alpha(C.Line2, 255 * a))
    local col = UI.Alpha(C.Text, 255 * a)
    if #lines == 1 then
        UI.TextMid(lines[1], font, x + pw / 2, y + ph / 2, col, TEXT_ALIGN_CENTER)
    else
        for i, l in ipairs(lines) do draw.SimpleText(l, font, x + S(9), y + S(5) + (i - 1) * lh, col) end
    end
end)

-- === Bouton ===================================================================
-- btn:SetLabel("Enregistrer") ; btn:SetIcon("check") ; btn:SetVariant("primary" | "secondary" | "ghost") ; btn:SetSmall(true)
-- btn:SetBusy(true, "Vérification…") : l'icône tourne et le libellé change tant que ça attend (B4 de limule_spin1.html).

local BUTTON = {}

function BUTTON:Init()
    self:SetText("")
    self.label = ""
    self.variant = "secondary"
    self.small = false
    self:SetTall(S(34))
end

function BUTTON:LabelFont()
    return UI.Font(self.small and 12 or 13, 600)
end

function BUTTON:SizeToFit()
    local pad = S(self.small and 10 or 14)
    -- Largeur du plus long des deux libellés : le bouton ne change pas de taille en passant en attente.
    local font = self:LabelFont()
    local w = math.max(UI.TextW(self.label, font), self.busyLabel and UI.TextW(self.busyLabel, font) or 0) + pad * 2
    if self.icon then w = w + S(16) + (self.label ~= "" and S(8) or 0) end
    self:SetWide(w)
    return self
end

function BUTTON:SetLabel(text) self.label = tostring(text or "") return self:SizeToFit() end
function BUTTON:GetLabel() return self.label end
function BUTTON:SetIcon(name, after) self.icon, self.iconAfter = name, after return self:SizeToFit() end
function BUTTON:SetVariant(v) self.variant = v return self end
function BUTTON:SetBusy(busy, label)
    self.busy = busy and true or nil
    if label then self.busyLabel = label end
    return self:SizeToFit()
end
function BUTTON:IsBusy() return self.busy == true end
--[[ Appui long : DoClick ne part qu'après `seconds` de maintien du clic gauche, le fond se remplit de gauche
     à droite ; relâcher avant annule, et le libellé montre `hint` un instant (« Maintiens le clic » par défaut).
     0 ou nil : clic normal. ]]--
function BUTTON:SetHold(seconds, hint)
    seconds = tonumber(seconds)
    self.hold = (seconds and seconds > 0) and seconds or nil
    self.holdHint = hint
    self.holdT0 = nil
    return self
end
-- Avancée du maintien en cours, de 0 à 1 ; nil s'il n'y en a pas.
function BUTTON:GetHoldProgress()
    if not (self.hold and self.holdT0) then return nil end
    return math.Clamp((RealTime() - self.holdT0) / self.hold, 0, 1)
end
local function holdStop(self, early)
    self.holdT0 = nil
    self:MouseCapture(false)
    if early then self.holdHintT = RealTime() end
end
-- Suivi du maintien (appelé par Think ; un Think remplacé doit l'appeler aussi).
function BUTTON:HoldTick()
    if not self.holdT0 then return end
    if not self:IsEnabled() then holdStop(self, false) return end
    if not input.IsMouseDown(MOUSE_LEFT) then holdStop(self, true) return end
    if RealTime() - self.holdT0 >= self.hold then
        holdStop(self, false)
        self:DoClickInternal()
        self:DoClick()
    end
end
-- Couleurs propres (ex. bouton de la vitrine aux couleurs de l'élément) : fond, fond au survol, texte.
function BUTTON:SetColors(base, hover, fg) self.colors = { base, hover, fg, fg } return self end
function BUTTON:SetSmall(b)
    self.small = b
    self:SetTall(S(b and 28 or 34))
    return self:SizeToFit()
end

local VARIANTS = {
    primary = function(C) return C.Accent, C.AccentHover, C.OnAccent, C.OnAccent end,
    secondary = function(C) return C.Surface3, C.Hover, C.Text, C.Text end,
    ghost = function(C) return UI.Alpha(C.Surface2, 0), C.Surface2, C.Text2, C.Text end,
}

function BUTTON:Think()
    self:HoldTick()
    local a = UI.Anim(self, "en", self:IsEnabled() and 1 or 0.45, 12)
    if a ~= self._lastA then self._lastA = a self:SetAlpha(255 * a) end
end

function BUTTON:Paint(w, h)
    local C = UI.Colors
    local base, hover, fg, fgHover
    if self.colors then base, hover, fg, fgHover = unpack(self.colors) else base, hover, fg, fgHover = VARIANTS[self.variant](C) end
    local hov = UI.Anim(self, "h", (self:IsHovered() and self:IsEnabled()) and 1 or 0, 18)
    local down = UI.Anim(self, "d", self:IsDown() and 1 or 0, 30)
    local bg = UI.LerpColor(UI.PC(self, "bg"), hov * (1 - down * 0.5), base, hover)
    UI.Box(0, 0, w, h, bg)

    local col = UI.LerpColor(UI.PC(self, "fg"), hov, fg, fgHover)
    local hold = self:GetHoldProgress()
    if hold and hold > 0 then
        -- Le maintien remplit le bouton d'une teinte de son texte, dans ses coins arrondis.
        UI.MaskBegin(0, 0, w, h, UI.R())
        surface.SetDrawColor(col.r, col.g, col.b, 46)
        surface.DrawRect(0, 0, math.Round(w * hold), h)
        UI.MaskEnd()
    end
    if self.busy then col = UI.Colors.Text3 end
    local font = self:LabelFont()
    local label = self.busy and self.busyLabel or self.label
    if self.hold and self.holdHintT and RealTime() - self.holdHintT < 1.4 and not self.holdT0 then
        label = self.holdHint or UI.T("button.hold")
    end
    local tw = label ~= "" and UI.TextW(label, font) or 0
    local iw = self.icon and S(16) or 0
    local gap = (self.icon and self.label ~= "") and S(8) or 0
    local x = math.Round((w - tw - iw - gap) / 2)
    local cy = h / 2 + (down > 0.5 and 1 or 0)
    if self.icon and not self.iconAfter then
        local style = self.variant == "primary" and "bold" or "regular"
        if self.busy then
            UI.DrawIconRotated(self, self.icon, x + iw / 2, cy, 16, col, style, (RealTime() * 360) % 360)
        else
            UI.DrawIcon(self.icon, x + iw / 2, cy, 16, col, style)
        end
        x = x + iw + gap
    end
    if tw > 0 then UI.TextMid(label, font, x, cy, col) end
    if self.icon and self.iconAfter then
        UI.DrawIcon(self.icon, x + tw + gap + iw / 2, cy, 16, col)
    end
    return true
end

-- Grisé : pas de clic, mais un « non » (Enregistrer tant qu'une valeur est fausse, par exemple).
function BUTTON:OnMousePressed(code)
    if not self:IsEnabled() then
        if code == MOUSE_LEFT then UI.Sound("refused") end
        return
    end
    if self.hold and code == MOUSE_LEFT then
        self.holdT0, self.holdHintT = RealTime(), nil
        self:MouseCapture(true)
        return
    end
    local base = vgui.GetControlTable and vgui.GetControlTable("DButton")
    if base and base.OnMousePressed then return base.OnMousePressed(self, code) end
end

-- Appelé par DButton juste avant DoClick.
function BUTTON:DoClickInternal()
    if not self.noClickSound then UI.Sound("click") end
end

vgui.Register("LimuleUIButton", BUTTON, "DButton")

--[[ Bouton qui demande quelque chose au serveur : au clic, ask(), puis attente (icône qui tourne, label)
     jusqu'au prochain instantané du tableau de bord, ou timeout secondes au plus. ]]--
function UI.BusyUntilData(btn, label, timeout, ask)
    btn:SetBusy(false, label)
    btn.noClickSound = true
    btn.DoClick = function(s)
        if s:IsBusy() then return end
        s.askedAt, s.busyEnd = Limule.Dash.ReceivedAt or 0, RealTime() + timeout
        s:SetBusy(true)
        s.waitSound = UI.Sound("refresh")
        ask()
    end
    local think = btn.Think
    btn.Think = function(s)
        if s:IsBusy() then
            local answered = (Limule.Dash.ReceivedAt or 0) ~= s.askedAt
            if answered or RealTime() > s.busyEnd then
                s:SetBusy(false)
                if s.waitSound then s.waitSound:Stop() s.waitSound = nil end
                if answered then UI.Sound("success") end
            end
        end
        return think(s)
    end
    -- La page se reconstruit à l'arrivée des données : le son d'attente ne doit pas survivre au bouton.
    btn.OnRemove = function(s)
        if s.waitSound and s:IsBusy() then
            s.waitSound:Stop()
            UI.Sound("success")
        end
    end
end

-- === Bouton icône =============================================================

local ICONBTN = {}

function ICONBTN:Init()
    self:SetText("")
    self:SetSize(S(28), S(28))
    self.iconSize = 16
end

function ICONBTN:DoClickInternal() if not self.noClickSound then UI.Sound("click") end end
function ICONBTN:SetIcon(name, size, style) self.icon, self.iconSize, self.style = name, size or 16, style return self end
function ICONBTN:SetTip(text) self.LimuleTip = text return self end
function ICONBTN:SetColors(rest, hot) self.rest, self.hot = rest, hot return self end
-- Fond au survol sur une surface colorée : de base (le fond dessous) à hot, opaque.
function ICONBTN:SetHoverBg(base, hot) self.hoverBase, self.hoverHot = base, hot return self end

function ICONBTN:Paint(w, h)
    local C = UI.Colors
    local hov = UI.Anim(self, "h", (self:IsHovered() and self:IsEnabled()) and 1 or 0, 18)
    if hov > 0 and not self.noBg then
        if self.hoverBase then
            UI.Box(0, 0, w, h, UI.LerpColor(UI.PC(self, "hbg"), hov, self.hoverBase, self.hoverHot))
        else
            UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * hov))
        end
    end
    local col = UI.LerpColor(UI.PC(self, "fg"), hov, self.rest or C.Text3, self.hot or C.Text)
    UI.DrawIcon(self.icon or "question", w / 2, h / 2 + (self:IsDown() and 1 or 0), self.iconSize, col, self.style)
    return true
end

vgui.Register("LimuleUIIconButton", ICONBTN, "DButton")

-- === Interrupteur =============================================================
-- tg:SetValue(true) ; tg.OnChange = function(self, v) end

local TOGGLE = {}

function TOGGLE:Init()
    self:SetText("")
    self:SetSize(S(40), S(22))
    self.value = false
end

function TOGGLE:SetValue(v, silent)
    v = v == true
    if v == self.value then return end
    self.value = v
    if not silent and self.OnChange then self:OnChange(v) end
end
function TOGGLE:GetValue() return self.value end
function TOGGLE:DoClick()
    self:SetValue(not self.value)
    UI.Sound(self.value and "toggle_on" or "toggle_off")
end

function TOGGLE:Paint(w, h)
    local C = UI.Colors
    local t = UI.Anim(self, "v", self.value and 1 or 0, 16)
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    local track = UI.LerpColor(UI.PC(self, "track"), t, hov > 0 and UI.LerpColor(UI.PC(self, "off"), hov, C.Surface3, C.Hover) or C.Surface3,
        hov > 0 and UI.LerpColor(UI.PC(self, "on"), hov, C.Accent, C.AccentHover) or C.Accent)
    UI.Pill(0, 0, w, h, track)
    local pad = S(3)
    local k = h - pad * 2
    local grow = self:IsDown() and S(3) or 0
    local x = pad + (w - pad * 2 - k - grow) * t
    UI.Pill(x, pad, k + grow, k, UI.LerpColor(UI.PC(self, "knob"), t, C.Text2, C.OnAccent))
    return true
end

vgui.Register("LimuleUIToggle", TOGGLE, "DButton")

-- === Zone qui défile (défilement doux, barre fine) ============================

local SCROLL = {}

function SCROLL:Init()
    local bar = self:GetVBar()
    bar:SetHideButtons(true)
    bar:SetWide(S(8))
    bar.Paint = function() end
    bar.btnGrip.Paint = function(grip, w, h)
        local C = UI.Colors
        local hot = UI.Anim(grip, "h", (grip:IsHovered() or grip.Depressed) and 1 or 0, 14)
        local bw = S(4) + math.Round(S(2) * hot)
        UI.RoundRect(math.Round((w - bw) / 2), 0, bw, h, math.floor(bw / 2),
            UI.LerpColor(UI.PC(grip, "c"), hot, C.Surface3, C.Line2))
    end
    -- Molette : on anime vers la cible au lieu de sauter.
    function bar:AddScroll(delta)
        local now = RealTime()
        if now > (self.limuleUntil or 0) then self.limuleTarget = nil end
        local old = self:GetScroll()
        local target = math.Clamp((self.limuleTarget or old) + delta * UI.S(28), 0, self.CanvasSize or 0)
        self.limuleTarget = target
        self.limuleUntil = now + 0.3
        self:AnimateTo(target, 0.22, 0, 0.3)
        return target ~= old
    end
end

function SCROLL:Paint() end

vgui.Register("LimuleUIScroll", SCROLL, "DScrollPanel")

-- === Texte replié =============================================================
-- Paragraphe sur plusieurs lignes, qui prend la hauteur de son texte.

local TEXT = {}

function TEXT:Init()
    self.text, self.size, self.weight = "", 13, 500
    self.color = nil
    self:SetMouseInputEnabled(false)
end

function TEXT:SetText(t) self.text = tostring(t or "") self:InvalidateLayout() return self end
function TEXT:SetFontSpec(size, weight, mono) self.size, self.weight, self.mono = size, weight, mono self:InvalidateLayout() return self end
function TEXT:SetColor(c) self.color = c return self end
function TEXT:SetMaxLines(n) self.maxLines = n return self end
function TEXT:Font() return UI.Font(self.size, self.weight, self.mono and { mono = true } or nil) end

function TEXT:PerformLayout(w)
    if w < S(20) then return end
    local font = self:Font()
    local lines = UI.Wrap(self.text, font, w)
    self.lines = lines
    self.lineH = UI.LineH(font) + S(3)
    local n = self.maxLines and math.min(#lines, self.maxLines) or #lines
    local h = math.max(n, 1) * self.lineH - S(3)
    if self:GetTall() ~= h then self:SetTall(h) end
end

function TEXT:Paint(w)
    if not self.lines then return end
    local font = self:Font()
    local col = self.color or UI.Colors.Text2
    local n = self.maxLines and math.min(#self.lines, self.maxLines) or #self.lines
    for i = 1, n do
        local line = self.lines[i]
        if i == n and n < #self.lines then line = UI.Ellipsis(line .. " …", font, w) end
        draw.SimpleText(line, font, 0, (i - 1) * self.lineH, col)
    end
    -- Texte coupé : bulle au survol. Déclarée sur le parent, ce panneau ne recevant pas la souris.
    if n < #self.lines then
        local px, py = self:GetPos()
        UI.TipZone(self:GetParent(), px, py, w, self:GetTall(), self.text)
    end
end

vgui.Register("LimuleUIText", TEXT, "Panel")

-- === Choix segmenté ===========================================================
-- seg:SetOptions({ { value = "", label = "Auto" }, ... }) ; seg:SetValue("") ; seg.OnSelect = function(self, v) end

local SEG = {}

function SEG:Init()
    self.options, self.buttons = {}, {}
    self:SetTall(S(34))
end

function SEG:SetOptions(list)
    for _, b in ipairs(self.buttons) do b:Remove() end
    self.options, self.buttons = list, {}
    local font = UI.Font(12, 600)
    local total = S(4)
    for i, opt in ipairs(list) do
        local b = vgui.Create("DButton", self)
        b:SetText("")
        b.opt = opt
        b:SetWide(UI.TextW(opt.label, font) + S(24))
        b:SetTall(S(28))
        b.Paint = function(s, w, h)
            local on = self.value == opt.value
            local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(s, "fg"), on and 1 or hov * 0.6, UI.Colors.Text2, UI.Colors.Text)
            UI.TextMid(opt.label, font, w / 2, h / 2, col, TEXT_ALIGN_CENTER)
            return true
        end
        b.DoClick = function()
            if self.value == opt.value then return end
            UI.Sound("tab")
            self.value = opt.value
            if self.OnSelect then self:OnSelect(opt.value) end
        end
        self.buttons[i] = b
        total = total + b:GetWide()
    end
    self:SetWide(total)
    self:InvalidateLayout()
    return self
end

function SEG:SetValue(v) self.value = v return self end
function SEG:GetValue() return self.value end

function SEG:PerformLayout(w, h)
    local x = S(2)
    for _, b in ipairs(self.buttons) do
        b:SetPos(x, S(2))
        b:SetTall(h - S(4))
        x = x + b:GetWide()
    end
end

function SEG:Paint(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface2, C.Line)
    for _, b in ipairs(self.buttons) do
        if b.opt.value == self.value then
            local bx, bw = b:GetPos(), b:GetWide()
            local x = UI.Anim(self, "x", bx, 18)
            local ww = UI.Anim(self, "w", bw, 18)
            UI.Box(math.Round(x), S(2), math.Round(ww), h - S(4), C.Surface3, nil, math.max(UI.R() - 1, 0))
        end
    end
end

vgui.Register("LimuleUISeg", SEG, "Panel")

-- === Surface à lignes =========================================================
-- Boîte bordée ; ses enfants s'empilent (Dock TOP) et sont séparés par un trait.

local SURFACE = {}

function SURFACE:Init()
    self:DockPadding(0, 0, 0, 0)
end

--[[ Hauteur des enfants visibles (une recherche en masque). Les empilés (Dock TOP) s'additionnent : leur position
     peut dater d'avant qu'un voisin soit masqué. Les autres (posés à la main) comptent par leur bas. ]]--
function UI.VisibleHeight(pnl)
    local _, pt, _, pb = pnl:GetDockPadding()
    local stack, other = pt, 0
    for _, k in ipairs(pnl:GetChildren()) do
        if k:IsVisible() then
            local _, t, _, b = k:GetDockMargin()
            if k:GetDock() == TOP then
                stack = stack + t + k:GetTall() + b
            else
                local _, y = k:GetPos()
                other = math.max(other, y + k:GetTall() + b)
            end
        end
    end
    return math.max(stack, other) + pb
end

function SURFACE:PerformLayout()
    local h = UI.VisibleHeight(self)
    if self:GetTall() ~= h then self:SetTall(h) end
end

function SURFACE:Paint(w, h)
    UI.Box(0, 0, w, h, UI.Colors.Surface1, UI.Colors.Line)
end

function SURFACE:PaintOver(w)
    local kids = self:GetChildren()
    local last
    for _, k in ipairs(kids) do if k:IsVisible() then last = k end end
    surface.SetDrawColor(UI.Colors.Line.r, UI.Colors.Line.g, UI.Colors.Line.b, 255)
    for _, k in ipairs(kids) do
        if k:IsVisible() and k ~= last and not k.noSeparator then
            local _, y = k:GetPos()
            surface.DrawRect(1, y + k:GetTall(), w - 2, 1)
        end
    end
end

vgui.Register("LimuleUISurface", SURFACE, "Panel")

--[[ Ligne réglage : titre (+ description) à gauche, contrôle à droite.
     UI.Row(parent, "Langue", "« Auto » suit la langue du jeu", control, { ctlWidth = 280 })
     opts.experimental = true : petite fiole après le titre, et l'info-bulle « Option expérimentale ». ]]--
function UI.Row(parent, title, desc, control, opts)
    opts = opts or {}
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row.title, row.desc = title, desc
    row.limuleRow = true -- trouvée par UI.FilterSections (row.query : partie à surligner)
    if IsValid(control) then control:SetParent(row) end
    row.control = control

    local titleFont, descFont = UI.Font(14, 600), UI.Font(12, 500)
    local markW = opts.experimental and S(22) or 0
    function row:PerformLayout(w)
        local pad = S(16)
        local ctlW = opts.ctlWidth and S(opts.ctlWidth) or (IsValid(control) and control:GetWide() or 0)
        local textW = math.max(w - pad * 2 - ctlW - S(16), S(60))
        self.titleLines = UI.Wrap(self.title or "", titleFont, textW - markW)
        self.descLines = self.desc and UI.Wrap(self.desc, descFont, textW) or {}
        local th = #self.titleLines * UI.LineH(titleFont) + (#self.descLines > 0 and (S(3) + #self.descLines * (UI.LineH(descFont) + S(2))) or 0)
        local ch = IsValid(control) and control:GetTall() or 0
        local h = math.max(th, ch) + S(14) * 2
        if self:GetTall() ~= h then self:SetTall(h) end
        if IsValid(control) then
            if opts.ctlWidth and control.limuleFill then control:SetWide(ctlW) end
            control:SetPos(w - pad - control:GetWide(), math.Round((h - ch) / 2))
        end
        self.textTop = math.Round((h - th) / 2)
    end
    function row:Paint()
        local C = UI.Colors
        local y = self.textTop or S(14)
        local lh = UI.LineH(titleFont)
        local lines = self.titleLines or {}
        for i, l in ipairs(lines) do
            UI.DrawMatch(l, titleFont, S(16), y, C.Text, self.query)
            if i == #lines and opts.experimental then
                local mx = S(16) + UI.TextW(l, titleFont) + S(6)
                UI.DrawIcon("flask", mx + S(8), y + lh / 2, 14, C.Warn, "fill")
                UI.TipZone(self, mx, y, S(16), lh, UI.T("prefs.experimental_tip"))
            end
            y = y + lh
        end
        y = y + S(3)
        local dh = UI.LineH(descFont) + S(2)
        for _, l in ipairs(self.descLines or {}) do
            UI.DrawMatch(l, descFont, S(16), y, C.Text3, self.query)
            y = y + dh
        end
    end
    return row
end

-- === Grille ===================================================================
-- Enfants rangés en N colonnes de même largeur ; la hauteur d'une rangée = le plus haut de ses enfants.

local GRID = {}

function GRID:Init()
    self.cols, self.gap = 3, S(16)
end

function GRID:SetColumns(n) self.cols = n self:InvalidateLayout() return self end

function GRID:PerformLayout(w)
    local kids = {}
    for _, k in ipairs(self:GetChildren()) do if k:IsVisible() then kids[#kids + 1] = k end end
    local cw = math.floor((w - self.gap * (self.cols - 1)) / self.cols)
    local y, rowH = 0, 0
    for i, k in ipairs(kids) do
        local col = (i - 1) % self.cols
        if col == 0 and i > 1 then y = y + rowH + self.gap rowH = 0 end
        k:SetPos(col * (cw + self.gap), y)
        if k:GetWide() ~= cw then k:SetWide(cw) end
        rowH = math.max(rowH, k:GetTall())
    end
    -- Même hauteur pour toute la rangée.
    for i, k in ipairs(kids) do
        local first = i - (i - 1) % self.cols
        local maxH = 0
        for j = first, math.min(first + self.cols - 1, #kids) do maxH = math.max(maxH, kids[j]:GetTall()) end
        if k.limuleStretch ~= false and k:GetTall() ~= maxH then k:SetTall(maxH) end
    end
    local h = #kids > 0 and (y + rowH) or 0
    if self:GetTall() ~= h then self:SetTall(h) end
end

vgui.Register("LimuleUIGrid", GRID, "Panel")

-- === Bloc repliable ===========================================================
-- Sa hauteur glisse entre 0 et celle de son contenu (self.content, rangé par Dock TOP).

local COLLAPSE = {}

function COLLAPSE:Init()
    self.open = true
    self.content = vgui.Create("Panel", self)
    -- Marges des enfants comprises (SizeToChildren oublie celle du bas).
    self.content.PerformLayout = function(c)
        local h = UI.VisibleHeight(c)
        if c:GetTall() ~= h then c:SetTall(h) end
    end
end

function COLLAPSE:SetOpen(b, instant)
    self.open = b
    if instant then UI.AnimSet(self, "h", b and self.content:GetTall() or 0) end
    return self
end

function COLLAPSE:PerformLayout(w)
    self.content:SetWide(w)
end

function COLLAPSE:Think()
    local target = self.open and self.content:GetTall() or 0
    local h = math.Round(UI.Anim(self, "h", target, 16))
    if h ~= self:GetTall() then
        self:SetTall(h)
        UI.Bubble(self)
    end
    self.content:SetAlpha(255 * (target > 0 and math.min(h / math.max(target, 1), 1) or 0))
end

vgui.Register("LimuleUICollapse", COLLAPSE, "Panel")

-- === En-tête de section =======================================================
-- local h = UI.SectionHeader(parent, "Tes addons", 6) ; h:AddRight(bouton)

function UI.SectionHeader(parent, title, count)
    local hdr = vgui.Create("Panel", parent)
    hdr:Dock(TOP)
    hdr:SetTall(S(28))
    hdr:DockMargin(0, 0, 0, S(12))
    hdr.title, hdr.count = title, count
    function hdr:Paint(w, h)
        local font = UI.Font(16, 700)
        local tw = UI.TextW(self.title, font)
        draw.SimpleText(self.title, font, 0, h / 2, UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if self.count then
            draw.SimpleText(tostring(self.count), UI.Font(13, 600), tw + S(10), h / 2, UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    function hdr:AddRight(pnl)
        pnl:SetParent(self)
        pnl:Dock(RIGHT)
        local m = math.max(math.floor((self:GetTall() - pnl:GetTall()) / 2), 0)
        pnl:DockMargin(S(8), m, 0, m)
        return pnl
    end
    return hdr
end

-- Lien discret à droite d'un en-tête (« Tout voir », « Afficher »).
function UI.LinkButton(parent, label, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.label = label
    local font = UI.Font(12, 600)
    b:SetSize(UI.TextW(label, font) + S(8), S(24))
    function b:SetLabel(t) self.label = t self:SetWide(UI.TextW(t, font) + S(8)) end
    function b:Paint(w, h)
        local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
        draw.SimpleText(self.label, font, w, h / 2, UI.LerpColor(UI.PC(self, "c"), hov, UI.Colors.Text3, UI.Colors.Text),
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        return true
    end
    b.DoClick = onClick
    return b
end

-- Message vide / d'attente, centré.
-- Écran d'attente : le pingouin qui rebondit (S4) et « Chargement… ».
function UI.Loading(parent, text)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(140))
    function p:Paint(w, h)
        local size = S(48)
        UI.DrawLoader(w / 2, h / 2 - S(14), size)
        draw.SimpleText(text or UI.T("loading"), UI.Font(13, 500), w / 2, h / 2 + size / 2 + S(4), UI.Colors.Text3,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    return p
end

function UI.Empty(parent, text, icon)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(icon and 110 or 70))
    function p:Paint(w, h)
        local C = UI.Colors
        if icon then UI.DrawIcon(icon, w / 2, h / 2 - S(14), 28, C.Text3) end
        draw.SimpleText(text, UI.Font(13, 500), w / 2, icon and (h / 2 + S(18)) or h / 2, C.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return p
end

-- Petite pastille « état » : point coloré + mot.
function UI.DrawState(text, x, y, level, alignRight)
    local C = UI.Colors
    local col = (level == "bad" and C.Bad) or (level == "warn" and C.Warn) or (level == "info" and C.Info) or C.Text2
    local dotCol = (level == "bad" and C.Bad) or (level == "warn" and C.Warn) or (level == "info" and C.Info) or C.Ok
    local font = UI.Font(12, 600)
    local tw = UI.TextW(text, font)
    local d = S(7)
    local total = d + S(6) + tw
    local x0 = alignRight and (x - total) or x
    UI.Dot(x0 + d / 2, y, d, dotCol)
    draw.SimpleText(text, font, x0 + d + S(6), y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return total
end

-- Pill (fond teinté + texte), renvoie sa largeur. base = couleur du fond dessous (Surface1 par défaut).
function UI.DrawPill(text, x, y, col, alignRight, base)
    local font = UI.Font(11, 700)
    local tw, th = UI.TextSize(text, font)
    local w, h = tw + S(14), S(20)
    local x0 = alignRight and (x - w) or x
    local top = math.Round(y - h / 2)
    UI.Box(x0, top, w, h, UI.Mix(base or UI.Colors.Surface1, col, 0.14))
    UI.TextMid(text, font, x0 + w / 2, top + h / 2, col, TEXT_ALIGN_CENTER)
    return w, th
end

