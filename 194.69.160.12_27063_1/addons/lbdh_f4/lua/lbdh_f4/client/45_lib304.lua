-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/45_lib304.lua
--[[ Morceaux de LimuleLib 3.0.4 dont le menu a besoin, pour un serveur qui tourne encore en 3.0.3.

     Le menu a été écrit pour la 3.0.4. Le serveur LBDH a la 3.0.3 : elle apporte la scène 3D (LimuleUIScene, le
     personnage de la fiche) mais pas la barre du bas, les lignes de poste, les étiquettes du kit, les cartes
     d'entité, l'appui long des boutons ni le flou. Ce fichier les fournit, dans le style de la lib et avec ses
     seules primitives (UI.Box, UI.Anim, UI.Font…).

     Chaque morceau n'est posé QUE s'il manque : le jour où la 3.0.4 est installée, ses propres composants prennent
     la main et ce fichier ne fait plus rien (il peut alors être supprimé). lbdh_f4_diag liste ce qu'il a fourni.

     Différences assumées avec la 3.0.4 : les lignes de poste montrent l'insigne du grade, pas un portrait 3D du
     modèle (UI.FreezePortraits ne fait donc rien) ; l'aperçu d'une entité est un DModelPanel. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end
local cos, sin, rad = math.cos, math.sin, math.rad

F4.Compat = {}
local function provide(name) F4.Compat[#F4.Compat + 1] = name end
local function missing(class) return vgui.GetControlTable(class) == nil end

-- === Flou ===========================================================================================================

-- Flou de ce qui est déjà à l'écran sous le panneau (trois passes de pp/blurscreen), force 0 à ~8.
if not UI.DrawBlur then
    provide("UI.DrawBlur")
    local blurMat = Material("pp/blurscreen")

    function UI.DrawBlur(pnl, amount)
        amount = tonumber(amount) or 4
        if amount <= 0 or not IsValid(pnl) then return end
        local x, y = pnl:LocalToScreen(0, 0)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(blurMat)
        for i = 1, 3 do
            blurMat:SetFloat("$blur", (i / 3) * amount)
            blurMat:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
        end
        draw.NoTexture()
    end
end

-- === Liseré arrondi =================================================================================================

-- Contour d'épaisseur t d'un rectangle à coins de rayon r (rien n'est rempli).
if not UI.RoundOutline then
    provide("UI.RoundOutline")
    local quad = { {}, {}, {}, {} }

    -- Quart d'anneau de a0 à a0 + 90 degrés (sens horaire à l'écran, comme surface.DrawPoly le veut).
    local function corner(cx, cy, r, ri, a0)
        local steps = math.max(4, math.ceil(r / 2))
        for i = 0, steps - 1 do
            local t0, t1 = rad(a0 + 90 * i / steps), rad(a0 + 90 * (i + 1) / steps)
            quad[1].x, quad[1].y = cx + cos(t0) * r, cy + sin(t0) * r
            quad[2].x, quad[2].y = cx + cos(t1) * r, cy + sin(t1) * r
            quad[3].x, quad[3].y = cx + cos(t1) * ri, cy + sin(t1) * ri
            quad[4].x, quad[4].y = cx + cos(t0) * ri, cy + sin(t0) * ri
            surface.DrawPoly(quad)
        end
    end

    function UI.RoundOutline(x, y, w, h, r, t, col)
        x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
        t = math.max(math.Round(t or 1), 1)
        if w <= t * 2 or h <= t * 2 then return end
        r = math.Clamp(math.floor(r or 0), 0, math.floor(math.min(w, h) / 2))
        draw.NoTexture()
        surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
        surface.DrawRect(x + r, y, w - r * 2, t)
        surface.DrawRect(x + r, y + h - t, w - r * 2, t)
        surface.DrawRect(x, y + math.max(r, t), t, h - math.max(r, t) * 2)
        surface.DrawRect(x + w - t, y + math.max(r, t), t, h - math.max(r, t) * 2)
        if r > 0 then
            local ri = math.max(r - t, 0)
            corner(x + r, y + r, r, ri, 180)
            corner(x + w - r, y + r, r, ri, 270)
            corner(x + w - r, y + h - r, r, ri, 0)
            corner(x + r, y + h - r, r, ri, 90)
        end
    end
end

-- === Ligne choisie ==================================================================================================

--[[ UI.SelectRow(canvas, row, { style = "outline" | "fill", animate = bool }) : marque row comme la ligne choisie de
     la liste (canvas = le panneau qui défile). Le liseré est dessiné par-dessus le canvas et glisse d'une ligne à
     l'autre ; il est coupé par les blocs repliés qui contiennent la ligne. ]]--
if not UI.SelectRow then
    provide("UI.SelectRow")

    -- Rectangle visible de row dans le repère de canvas, et son opacité ; nil si row n'est pas dans canvas.
    local function visibleRect(canvas, row)
        local sx, sy = row:LocalToScreen(0, 0)
        local x0, y0, x1, y1 = sx, sy, sx + row:GetWide(), sy + row:GetTall()
        local alpha = row:GetAlpha() / 255
        local p, depth = row:GetParent(), 0
        while IsValid(p) and p ~= canvas and depth < 10 do
            local px, py = p:LocalToScreen(0, 0)
            x0, y0 = math.max(x0, px), math.max(y0, py)
            x1, y1 = math.min(x1, px + p:GetWide()), math.min(y1, py + p:GetTall())
            alpha = alpha * p:GetAlpha() / 255
            p = p:GetParent()
            depth = depth + 1
        end
        if p ~= canvas then return nil end
        local cx, cy = canvas:LocalToScreen(0, 0)
        return x0 - cx, y0 - cy, x1 - x0, y1 - y0, alpha
    end

    local function paintSelection(canvas)
        local sel = canvas._limuleSel
        if not sel or not IsValid(sel.row) or not sel.row:IsVisible() then return end
        local x, y, w, h, alpha = visibleRect(canvas, sel.row)
        if not x then return end
        -- Sans glissement (première ligne, liste refaite) : le liseré est posé là où la mise en page finit.
        if sel.jumpUntil and RealTime() < sel.jumpUntil then
            UI.AnimSet(canvas, "selX", x) UI.AnimSet(canvas, "selY", y)
            UI.AnimSet(canvas, "selW", w) UI.AnimSet(canvas, "selH", h)
        end
        x, y = UI.Anim(canvas, "selX", x, 18), UI.Anim(canvas, "selY", y, 18)
        w, h = UI.Anim(canvas, "selW", w, 18), UI.Anim(canvas, "selH", h, 18)
        if w < S(8) or h < S(8) or alpha <= 0.02 then return end
        local C = UI.Colors
        if sel.style == "outline" then
            UI.RoundOutline(x, y, w, h, UI.R(), S(2), UI.Alpha(C.Accent, 255 * alpha))
        else
            UI.Box(x, y, w, h, UI.Alpha(C.Accent, 36 * alpha))
        end
    end

    function UI.SelectRow(canvas, row, opts)
        if not IsValid(canvas) then return end
        opts = opts or {}
        local sel = canvas._limuleSel
        if not sel then
            sel = {}
            canvas._limuleSel = sel
            local over = canvas.PaintOver
            canvas.PaintOver = function(pnl, w, h)
                if isfunction(over) then over(pnl, w, h) end
                paintSelection(pnl)
            end
        end
        local hadRow = IsValid(sel.row)
        if hadRow and sel.row ~= row then sel.row.limuleSelected = nil end
        sel.row = row
        sel.style = opts.style or (IsValid(row) and row.selectStyle) or sel.style or "fill"
        if IsValid(row) then row.limuleSelected = true end
        if opts.animate == false or not hadRow then sel.jumpUntil = RealTime() + 0.2 else sel.jumpUntil = nil end
    end
end

-- Dans la 3.0.4, fige en photo les portraits 3D des lignes. Ici les lignes n'ont pas de portrait 3D.
if not UI.FreezePortraits then
    provide("UI.FreezePortraits")
    function UI.FreezePortraits(pnl) return pnl end
end

-- === Appui long sur un bouton =======================================================================================

--[[ btn:SetHold(secondes) : le clic ne part qu'après avoir gardé le bouton enfoncé ce temps-là (0 = clic normal).
     btn:GetHoldProgress() : nil hors appui, sinon 0 à 1. btn:HoldTick() : à appeler dans un Think redéfini (le Think
     d'origine l'appelle déjà). Le fond se remplit pendant l'appui. ]]--
local BTN = vgui.GetControlTable("LimuleUIButton")
if BTN and not BTN.SetHold then
    provide("LimuleUIButton:SetHold")
    local basePress, basePaint, baseThink = BTN.OnMousePressed, BTN.Paint, BTN.Think

    function BTN:SetHold(seconds)
        self.holdTime = math.max(tonumber(seconds) or 0, 0)
        return self
    end

    function BTN:GetHoldProgress()
        if not self.holdT0 then return nil end
        if (self.holdTime or 0) <= 0 then return 1 end
        return math.Clamp((RealTime() - self.holdT0) / self.holdTime, 0, 1)
    end

    function BTN:HoldTick()
        if not self.holdT0 then return end
        if not self:IsEnabled() or not input.IsMouseDown(MOUSE_LEFT) or not self:IsHovered() then
            self.holdT0 = nil
            return
        end
        if self:GetHoldProgress() >= 1 then
            self.holdT0 = nil
            if isfunction(self.DoClickInternal) then self:DoClickInternal() end
            if isfunction(self.DoClick) then self:DoClick() end
        end
    end

    function BTN:OnMousePressed(code)
        if (self.holdTime or 0) > 0 and code == MOUSE_LEFT and self:IsEnabled() then
            self.holdT0 = RealTime()
            return
        end
        return basePress(self, code)
    end

    function BTN:Think()
        self:HoldTick()
        if baseThink then return baseThink(self) end
    end

    function BTN:Paint(w, h)
        basePaint(self, w, h)
        local p = self:GetHoldProgress()
        if p and p > 0 then
            local fg = (self.colors and self.colors[3]) or UI.Colors.OnAccent
            UI.RoundRect(0, 0, math.max(math.Round(w * p), 2), h, UI.R(), UI.Alpha(fg, 60))
        end
        return true
    end
end

-- === Barre du bas ===================================================================================================

--[[ LimuleUIDock : barre posée en bas de son parent. « Retour » à gauche (SetBack), les onglets au centre (AddTab,
     l'actif souligné de l'accent), « Échap ou F4 pour fermer » à droite (SetKeys, SetClose).
       dock:AddTab(id, libellé, icône, { badge = "STAFF" }) ; dock.OnTab = function(self, id) end
       dock:SetActive(id, animer) ; dock:SetTabsVisible(bool) ; dock:SetBack(fn ou nil) ; dock:ClearTabs() ]]--
if missing("LimuleUIDock") then
    provide("LimuleUIDock")
    local DOCK = {}
    local DOCK_H, ITEM_H, EDGE = 96, 44, 48
    local KEY_NAMES = { esc = "Échap", escape = "Échap", enter = "Entrée", space = "Espace", tab = "Tab" }

    local function labelFont() return UI.Font(14, 600) end

    function DOCK:Init()
        self.tabs, self.byId, self.keys = {}, {}, {}
        self.tabsVisible = true
        self:SetZPos(100)

        local back = vgui.Create("DButton", self)
        back:SetText("")
        back:SetVisible(false)
        back.Paint = function(b, w, h)
            local C = UI.Colors
            local hov = UI.Anim(b, "h", b:IsHovered() and 1 or 0, 18)
            UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 150 + 105 * hov))
            local col = UI.LerpColor(UI.PC(b, "fg"), hov, C.Text2, C.Text)
            UI.DrawIcon("arrow-left", S(16) + S(8), h / 2, 16, col, "bold")
            UI.TextMid("Retour", labelFont(), S(16) + S(16) + S(8), h / 2, col)
            return true
        end
        back.DoClick = function()
            UI.Sound("click")
            if isfunction(self.onBack) then self.onBack() end
        end
        self.back = back

        local close = vgui.Create("DButton", self)
        close:SetText("")
        close.Paint = function(b, w, h)
            local C = UI.Colors
            local hov = UI.Anim(b, "h", b:IsHovered() and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(b, "fg"), hov, C.Text3, C.Text)
            local keyFont, font = UI.Font(12, 700), UI.Font(13, 500)
            local x = 0
            for i, key in ipairs(self.keyLabels or {}) do
                if i > 1 then
                    UI.TextMid("ou", font, x, h / 2, col)
                    x = x + UI.TextW("ou", font) + S(8)
                end
                local kw = UI.TextW(key, keyFont) + S(16)
                UI.Box(x, math.Round(h / 2 - S(12)), kw, S(24), C.Surface3, C.Line2, S(6))
                UI.TextMid(key, keyFont, x + kw / 2, h / 2, C.Text, TEXT_ALIGN_CENTER)
                x = x + kw + S(8)
            end
            UI.TextMid("pour fermer", font, x, h / 2, col)
            return true
        end
        close.DoClick = function()
            if isfunction(self.onClose) then self.onClose() end
        end
        self.close = close
    end

    function DOCK:SetKeys(list)
        self.keys = istable(list) and list or {}
        self.keyLabels = {}
        for _, key in ipairs(self.keys) do
            key = tostring(key)
            self.keyLabels[#self.keyLabels + 1] = KEY_NAMES[string.lower(key)] or string.upper(key)
        end
        self:InvalidateLayout()
        return self
    end

    function DOCK:SetClose(fn) self.onClose = fn return self end

    function DOCK:SetBack(fn)
        self.onBack = fn
        self.back:SetVisible(isfunction(fn))
        return self
    end

    function DOCK:ClearTabs()
        for _, tab in ipairs(self.tabs) do if IsValid(tab) then tab:Remove() end end
        self.tabs, self.byId = {}, {}
        self:InvalidateLayout()
        return self
    end

    function DOCK:AddTab(id, label, icon, opts)
        opts = opts or {}
        label = tostring(label or id)
        local dock = self
        local tab = vgui.Create("DButton", self)
        tab:SetText("")
        tab.id, tab.label, tab.icon, tab.badge = id, label, icon, opts.badge
        tab.Paint = function(b, w, h)
            local C = UI.Colors
            local on = dock.active == id
            local hov = UI.Anim(b, "h", (b:IsHovered() and not on) and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(b, "fg"), on and 1 or hov * 0.7, C.Text2, C.Text)
            local x = S(16)
            if b.icon then
                UI.DrawIcon(b.icon, x + S(9), h / 2, 18, col, on and "fill" or "regular")
                x = x + S(18) + S(8)
            end
            UI.TextMid(b.label, labelFont(), x, h / 2, col)
            if b.badge then
                UI.DrawPill(tostring(b.badge), x + UI.TextW(b.label, labelFont()) + S(8), h / 2, C.AccentText, false, C.Bg)
            end
            return true
        end
        tab.DoClick = function()
            if dock.active == id then return end
            UI.Sound("tab")
            if isfunction(dock.OnTab) then dock:OnTab(id) end
        end
        self.tabs[#self.tabs + 1] = tab
        self.byId[id] = tab
        self:InvalidateLayout()
        return tab
    end

    function DOCK:SetActive(id, animate)
        self.active = id
        if not animate then self.jumpLine = true end
        return self
    end

    function DOCK:GetActive() return self.active end

    function DOCK:SetTabsVisible(visible)
        self.tabsVisible = visible ~= false
        return self
    end

    function DOCK:PerformLayout(w, h)
        local font = labelFont()
        local cy = math.Round(h * 0.52)
        local ih = S(ITEM_H)
        local top = math.Round(cy - ih / 2)

        self.back:SetSize(S(16) + S(16) + S(8) + UI.TextW("Retour", font) + S(18), ih)
        self.back:SetPos(S(EDGE), top)

        local keyFont, small = UI.Font(12, 700), UI.Font(13, 500)
        local cw = UI.TextW("pour fermer", small)
        for i, key in ipairs(self.keyLabels or {}) do
            cw = cw + UI.TextW(key, keyFont) + S(16) + S(8)
            if i > 1 then cw = cw + UI.TextW("ou", small) + S(8) end
        end
        self.close:SetSize(cw, ih)
        self.close:SetPos(w - S(EDGE) - cw, top)

        local total = 0
        for _, tab in ipairs(self.tabs) do
            local tw = S(16) * 2 + UI.TextW(tab.label, font)
            if tab.icon then tw = tw + S(18) + S(8) end
            if tab.badge then tw = tw + S(8) + UI.TextW(tostring(tab.badge), UI.Font(11, 700)) + S(14) end
            tab:SetSize(tw, ih)
            total = total + tw
        end
        total = total + math.max(#self.tabs - 1, 0) * S(4)
        local x = math.Round((w - total) / 2)
        for _, tab in ipairs(self.tabs) do
            tab:SetPos(x, top)
            x = x + tab:GetWide() + S(4)
        end
    end

    function DOCK:Think()
        -- Collée en bas du parent, sur toute sa largeur.
        local parent = self:GetParent()
        if IsValid(parent) then
            local pw, ph = parent:GetSize()
            local h = S(DOCK_H)
            local x, y = self:GetPos()
            if self:GetWide() ~= pw or self:GetTall() ~= h or x ~= 0 or y ~= ph - h then
                self:SetPos(0, ph - h)
                self:SetSize(pw, h)
            end
        end

        local a = UI.Anim(self, "tabs", self.tabsVisible and 1 or 0, 14)
        if a ~= self._tabsA then
            self._tabsA = a
            for _, tab in ipairs(self.tabs) do
                if IsValid(tab) then
                    tab:SetAlpha(255 * a)
                    tab:SetMouseInputEnabled(a > 0.5)
                end
            end
        end
    end

    -- Trait de l'accent sous l'onglet actif ; il glisse d'un onglet à l'autre.
    function DOCK:Paint(w, h)
        local tab = self.active and self.byId[self.active]
        local a = self._tabsA or 1
        if not IsValid(tab) or a <= 0.02 then return end
        local tx, ty = tab:GetPos()
        local tw, th = tab:GetSize()
        if self.jumpLine then
            self.jumpLine = nil
            UI.AnimSet(self, "lineX", tx)
            UI.AnimSet(self, "lineW", tw)
        end
        local x, lw = UI.Anim(self, "lineX", tx, 16), UI.Anim(self, "lineW", tw, 16)
        local inset = S(16)
        UI.RoundRect(math.Round(x) + inset, ty + th - S(3), math.max(math.Round(lw) - inset * 2, S(4)), S(3), S(2),
            UI.Alpha(UI.Colors.Accent, 255 * a))
    end

    vgui.Register("LimuleUIDock", DOCK, "Panel")
end

-- === Ligne de liste =================================================================================================

--[[ LimuleUIListRow : une ligne cliquable. Image ou icône à gauche, libellé (et une ligne dessous), à droite une
     pastille, un cadenas, une valeur ou une flèche. Tous les Set… renvoient la ligne.
       row:SetLabel(t) :SetSub(t) :SetValue(t) :SetPill(texte, "accent" | "bad" | "warn") :SetLocked(raison)
       row:SetCaret(ouvert) :SetProgress(0-1, info-bulle) :SetIcon(nom) :SetImage(matériau, proportions)
       row:SetPortraitModel(modèle, _, insigne, proportions) / :SetPortrait(false, insigne, proportions)
     Ici : l'insigne tient lieu de portrait. ]]--
if missing("LimuleUIListRow") then
    provide("LimuleUIListRow")
    local ROW = {}
    local ROW_H, PAD, ICON = 52, 10, 36
    local PILL_COLORS = { accent = "AccentText", bad = "Bad", warn = "Warn", info = "Info", ok = "Ok" }

    function ROW:Init()
        self:SetText("")
        self.label = ""
        self:SetTall(S(ROW_H))
        -- Une ligne se range d'elle-même en haut de son parent : l'en-tête d'un bloc dépliant (70_jobs.lua,
        -- JOBS:MakeFold) est créé sans Dock et doit pourtant prendre toute la largeur, au-dessus de ses postes.
        self:Dock(TOP)
    end

    function ROW:SetLabel(t) self.label = tostring(t or "") return self end
    function ROW:GetLabel() return self.label end
    function ROW:SetSub(t) self.sub = (t ~= nil and t ~= "") and tostring(t) or nil return self end
    function ROW:SetValue(t) self.value = (t ~= nil and t ~= "") and tostring(t) or nil return self end
    function ROW:SetPill(text, kind) self.pill, self.pillKind = (text ~= nil and text ~= "") and tostring(text) or nil, kind return self end
    function ROW:SetLocked(why) self.locked = (why ~= nil and why ~= false) and tostring(why) or nil return self end
    function ROW:SetCaret(open) self.caret = open return self end
    function ROW:SetProgress(f, tip) self.progress, self.progressTip = tonumber(f), tip return self end
    function ROW:SetBoxed(b) self.boxed = b == true return self end
    function ROW:SetSelectStyle(style) self.selectStyle = style return self end
    function ROW:SetIcon(name) self.icon = name return self end
    function ROW:SetImage(mat, ratio) self.image, self.imageRatio = mat, tonumber(ratio) or 1 return self end

    function ROW:SetPortraitModel(model, _, badge, ratio)
        self.model = model
        if badge then self:SetImage(badge, ratio) end
        return self
    end

    function ROW:SetPortrait(on, badge, ratio)
        if badge then self:SetImage(badge, ratio) end
        return self
    end

    -- Redéfinis par le menu (F4.Quiet) : pas de son au survol, et son propre son au clic.
    function ROW:OnCursorEntered() end
    function ROW:DoClickInternal() if not self.noClickSound then UI.Sound("click") end end

    function ROW:Paint(w, h)
        local C = UI.Colors
        local hov = UI.Anim(self, "h", (self:IsHovered() and self:IsEnabled()) and 1 or 0, 18)
        local sel = UI.Anim(self, "s", self.limuleSelected and 1 or 0, 14)
        local bg = math.max(hov * 0.8, sel * 0.6)
        if bg > 0.01 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * bg)) end

        -- À gauche : l'image (insigne) entière dans son carré, sinon l'icône sur une pastille.
        local pad, box = S(PAD), S(ICON)
        local bx, by = pad, math.Round((h - box) / 2)
        if self.image then
            local ratio = self.imageRatio or 1
            local iw, ih = box, box
            if ratio > 1 then ih = box / ratio elseif ratio > 0 then iw = box * ratio end
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(self.image)
            surface.DrawTexturedRect(math.Round(bx + (box - iw) / 2), math.Round(by + (box - ih) / 2), math.Round(iw), math.Round(ih))
            draw.NoTexture()
        else
            UI.Box(bx, by, box, box, C.Surface2)
            UI.DrawIcon(self.icon or "user", bx + box / 2, by + box / 2, 18, sel > 0.5 and C.AccentText or C.Text2)
        end

        -- À droite, depuis le bord : flèche, pastille, cadenas ou valeur.
        local right = w - S(12)
        if self.caret ~= nil then
            UI.DrawIcon(self.caret and "caret-down" or "caret-right", right - S(8), h / 2, 14, C.Text3, "bold")
            right = right - S(16) - S(8)
        end
        if self.pill then
            local col = C[PILL_COLORS[self.pillKind] or ""] or C.Text2
            right = right - UI.DrawPill(self.pill, right, h / 2, col, true, C.Surface1) - S(8)
        elseif self.locked then
            UI.DrawIcon("lock-simple", right - S(8), h / 2, 16, C.Text3)
            UI.TipZone(self, right - S(20), 0, S(24), h, self.locked)
            right = right - S(16) - S(8)
        elseif self.value then
            local font = UI.Font(13, 600)
            draw.SimpleText(self.value, font, right, UI.TextCY(font, h / 2), C.Text2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            right = right - UI.TextW(self.value, font) - S(8)
        end

        -- Libellé, et sa ligne du dessous.
        local tx = bx + box + S(12)
        local maxW = math.max(right - tx, S(20))
        local labelCol = self.locked and C.Text2 or C.Text
        if self.sub then
            UI.TextMidFit(self, self.label, UI.Font(14, 600), tx, h / 2 - S(9), maxW, labelCol)
            UI.TextMidFit(self, self.sub, UI.Font(12, 500), tx, h / 2 + S(10), maxW, C.Text3)
        elseif self.progress then
            UI.TextMidFit(self, self.label, UI.Font(14, 600), tx, h / 2 - S(6), maxW, labelCol)
            local py, pw = math.Round(h / 2 + S(11)), math.min(maxW, S(180))
            UI.RoundRect(tx, py, pw, S(4), S(2), C.Surface3)
            local f = math.Clamp(self.progress, 0, 1)
            if f > 0 then UI.RoundRect(tx, py, math.max(math.Round(pw * f), S(4)), S(4), S(2), C.Accent) end
            if self.progressTip then UI.TipZone(self, tx, py - S(6), pw, S(16), tostring(self.progressTip)) end
        else
            UI.TextMidFit(self, self.label, UI.Font(14, 600), tx, h / 2, maxW, labelCol)
        end
        return true
    end

    vgui.Register("LimuleUIListRow", ROW, "DButton")
end

-- === Étiquettes =====================================================================================================

--[[ LimuleUITags : étiquettes à la suite, qui passent à la ligne ; le panneau prend la hauteur qu'il lui faut.
       tags:SetTags({ { text = "Kar98k", locked = true, tip = "Niveau requis : 5" }, ... }) ; tags:SetLarge(true) ]]--
if missing("LimuleUITags") then
    provide("LimuleUITags")
    local TAGS = {}

    function TAGS:Init()
        self.tags, self.items, self.large = {}, {}, false
    end

    function TAGS:SetLarge(b) self.large = b == true self:InvalidateLayout() return self end
    function TAGS:SetTags(list) self.tags = istable(list) and list or {} self:InvalidateLayout() return self end

    function TAGS:Metrics()
        return UI.Font(self.large and 13 or 12, 600), S(self.large and 30 or 24), S(self.large and 12 or 9)
    end

    function TAGS:PerformLayout(w)
        if w < S(20) then return end
        local font, th, padX = self:Metrics()
        local gap = S(6)
        local x, y = 0, 0
        local items = {}
        for _, tag in ipairs(self.tags) do
            local isTable = istable(tag)
            local text = tostring(isTable and tag.text or tag)
            local locked = isTable and tag.locked == true
            local tw = math.min(UI.TextW(text, font) + padX * 2 + (locked and S(18) or 0), w)
            if x > 0 and x + tw > w then x, y = 0, y + th + gap end
            items[#items + 1] = { x = x, y = y, w = tw, text = text, locked = locked, tip = isTable and tag.tip or nil }
            x = x + tw + gap
        end
        self.items = items
        local h = #items > 0 and (y + th) or 0
        if self:GetTall() ~= h then
            self:SetTall(h)
            UI.Bubble(self)
        end
    end

    function TAGS:Paint()
        local C = UI.Colors
        local font, th, padX = self:Metrics()
        for _, it in ipairs(self.items) do
            UI.Box(it.x, it.y, it.w, th, C.Surface2, C.Line)
            local x = it.x + padX
            if it.locked then
                UI.DrawIcon("lock-simple", x + S(6), it.y + th / 2, 12, C.Text3)
                x = x + S(18)
            end
            local room = it.x + it.w - padX - x
            UI.TextMid(UI.Ellipsis(it.text, font, room), font, x, it.y + th / 2, it.locked and C.Text3 or C.Text)
            if it.tip then UI.TipZone(self, it.x, it.y, it.w, th, tostring(it.tip)) end
        end
    end

    vgui.Register("LimuleUITags", TAGS, "Panel")
end

-- === Carte d'article ================================================================================================

--[[ LimuleUIItemCard : aperçu (modèle ou icône), titre, sous-titre, prix, et à droite du prix le bouton d'achat
     (card.buy), un cadenas (SetLocked) ou ce qu'il manque (SetShort).
       card:SetTitle(t) :SetSubtitle(t) :SetModel(mdl) :SetIcon(nom) :SetPrice(t) :SetLocked(raison) :SetShort(t)
       card:SetActionOnHover(true) : le bouton n'apparaît qu'au survol ; card:GetIdealTall() ]]--
if missing("LimuleUIItemCard") then
    provide("LimuleUIItemCard")
    local CARD = {}
    local PREVIEW_H, CARD_H, PAD = 112, 246, 16 -- trois rangées de cartes tiennent sans défiler en 1080p

    function CARD:Init()
        self:SetText("")
        self.title, self.price = "", ""
        self:SetTall(S(CARD_H))

        local buy = vgui.Create("LimuleUIButton", self)
        buy:SetVariant("primary")
        buy:SetSmall(true)
        buy:SetLabel("Acheter")
        buy:SetIcon("shopping-cart")
        buy.noClickSound = true
        self.buy = buy
    end

    function CARD:GetIdealTall() return S(CARD_H) end
    function CARD:SetTitle(t) self.title = tostring(t or "") return self end
    function CARD:SetSubtitle(t) self.subtitle = (t ~= nil and t ~= "") and tostring(t) or nil return self end
    function CARD:SetPrice(t) self.price = tostring(t or "") return self end
    function CARD:SetLocked(why) self.locked = (why ~= nil and why ~= false) and tostring(why) or nil return self end
    function CARD:SetShort(t) self.short = (t ~= nil and t ~= "") and tostring(t) or nil return self end
    function CARD:SetActionOnHover(b) self.actionOnHover = b == true return self end
    function CARD:SetIcon(name) self.icon = name return self end

    -- Aperçu : le modèle cadré sur sa boîte englobante ; il tourne lentement quand la carte est survolée.
    function CARD:SetModel(mdl)
        local p = self.preview
        if not IsValid(p) then
            p = vgui.Create("DModelPanel", self)
            p:SetMouseInputEnabled(false)
            p.LayoutEntity = function(pnl, ent)
                if not IsValid(ent) then return end
                if self:IsHovered() or self:IsChildHovered() then pnl.turn = (pnl.turn or 30) + RealFrameTime() * 40 end
                ent:SetAngles(Angle(0, pnl.turn or 30, 0))
            end
            self.preview = p
        end
        p:SetModel(mdl)
        local ent = p:GetEntity()
        if IsValid(ent) then
            local mn, mx = ent:GetRenderBounds()
            local center = (mn + mx) * 0.5
            local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 8)
            p:SetFOV(36)
            p:SetLookAt(center)
            p:SetCamPos(center + Vector(size * 1.35, size * 0.55, size * 0.45))
        end
        self:InvalidateLayout()
        return self
    end

    function CARD:PerformLayout(w, h)
        if IsValid(self.preview) then
            self.preview:SetPos(1, 1)
            self.preview:SetSize(w - 2, S(PREVIEW_H))
        end
        self.buy:SetPos(w - S(PAD) - self.buy:GetWide(), h - S(PAD) - self.buy:GetTall())
    end

    function CARD:Think()
        local hot = self:IsHovered() or self:IsChildHovered()
        local show = not self.locked and not self.short and (hot or not self.actionOnHover)
        if self.buy:IsVisible() ~= show then self.buy:SetVisible(show) end
        -- Le rendu 3D ne suit pas le fondu de ses parents : on lui passe celui de la carte.
        if IsValid(self.preview) then
            local a = self:GetAlpha()
            if self.preview:GetAlpha() ~= a then self.preview:SetAlpha(a) end
        end
    end

    function CARD:Paint(w, h)
        local C = UI.Colors
        local hot = self:IsHovered() or self:IsChildHovered()
        local hov = UI.Anim(self, "h", hot and 1 or 0, 14)
        UI.Box(0, 0, w, h, C.Surface1, UI.LerpColor(UI.PC(self, "bd"), hov, C.Line, C.Line2))

        local ph = S(PREVIEW_H)
        UI.RoundRectEx(1, 1, w - 2, ph, math.max(UI.R() - 1, 0), C.Surface2, true, true, false, false)
        if not IsValid(self.preview) then UI.DrawIcon(self.icon or "package", w / 2, ph / 2, 44, C.Text3) end

        local pad = S(PAD)
        local maxW = w - pad * 2
        local dim = self.locked ~= nil
        local titleFont, subFont = UI.Font(16, 700), UI.Font(12, 500)
        local y = ph + S(14)
        UI.DrawFit(self, self.title, titleFont, pad, y, maxW, dim and C.Text2 or C.Text)
        y = y + UI.LineH(titleFont) + S(4)
        if self.subtitle then
            local lines = UI.Wrap(self.subtitle, subFont, maxW)
            local lh = UI.LineH(subFont) + S(2)
            for i = 1, math.min(#lines, 2) do
                local line = lines[i]
                if i == 2 and #lines > 2 then line = UI.Ellipsis(line .. " …", subFont, maxW) end
                draw.SimpleText(line, subFont, pad, y + (i - 1) * lh, C.Text3)
            end
            if #lines > 2 then UI.TipZone(self, pad, y, maxW, lh * 2, self.subtitle) end
        end

        -- Bas de carte : le prix à gauche ; à droite le bouton (panneau enfant), le cadenas ou ce qu'il manque.
        local cy = h - pad - math.Round(self.buy:GetTall() / 2)
        UI.TextMid(self.price, UI.Font(17, 800), pad, cy, dim and C.Text3 or C.AccentText)
        if self.locked then
            local font = UI.Font(12, 600)
            local tw = UI.TextW("Réservé", font)
            draw.SimpleText("Réservé", font, w - pad, UI.TextCY(font, cy), C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            UI.DrawIcon("lock-simple", w - pad - tw - S(6) - S(7), cy, 14, C.Text3)
            UI.TipZone(self, w - pad - tw - S(26), cy - S(12), tw + S(26), S(24), self.locked)
        elseif self.short then
            local font = UI.Font(12, 600)
            draw.SimpleText(self.short, font, w - pad, UI.TextCY(font, cy), C.Warn, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
        return true
    end

    vgui.Register("LimuleUIItemCard", CARD, "DButton")
end

if #F4.Compat > 0 then
    F4.Log("LimuleLib %s : %d composant(s) de la 3.0.4 fournis par le menu (%s).", tostring(Limule.Version), #F4.Compat,
        table.concat(F4.Compat, ", "))
end

