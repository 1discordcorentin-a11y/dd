-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_dialog.lua
--[[ Fenêtre par-dessus le menu (voile sombre, boîte centrée), pour un contenu trop large pour sa place.
       UI.OpenDialog({ title = "Récompenses", desc = "…", width = 860, build = function(body, dlg) end, onClose = fn })
     body défile ; la boîte suit la hauteur du contenu, dans la limite de l'écran.
     Échap, la croix, un clic sur le voile ou « Terminé » la ferment (dlg:Close()). Une seule à la fois : en ouvrir
     une autre remplace celle-ci. onClose est appelé une fois dans tous les cas (fermée, remplacée, menu fermé). ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

local DLG = {}

function DLG:Setup(opts)
    self.opts = opts
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.16)

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBox(w, h) end

    self.close = vgui.Create("LimuleUIIconButton", box)
    self.close:SetIcon("x", 16)
    self.close.DoClick = function() self:Close() end

    self.done = vgui.Create("LimuleUIButton", box)
    self.done:SetVariant("primary")
    self.done:SetLabel(UI.T("dialog.done"))
    self.done.DoClick = function() self:Close() end

    self.body = vgui.Create("LimuleUIScroll", box)
    if opts.build then Limule.Try("dialog " .. tostring(opts.title), opts.build, self.body, self) end
end

-- Clic sur le voile (hors de la boîte) : on ferme.
function DLG:OnMousePressed() self:Close() end

-- onClose une seule fois, que la fenêtre soit fermée, remplacée par une autre ou supprimée avec le menu.
local function notifyClose(self)
    if self.notified then return end
    self.notified = true
    if self.opts and self.opts.onClose then Limule.Try("dialog onClose", self.opts.onClose) end
end

function DLG:Close()
    if self.closing then return end
    self.closing = true
    UI.Sound("close")
    UI.Play(self, "close", 0.12)
    timer.Simple(0.12, function() if IsValid(self) then self:Remove() end end)
    notifyClose(self)
end

function DLG:OnRemove()
    if UI.Dialog == self then UI.Dialog = nil end
    notifyClose(self)
end

-- Ferme la fenêtre ouverte avant d'en ouvrir une autre (son onClose part ; s'il en rouvre une, elle part aussi).
function UI._ReplaceDialog()
    for _ = 1, 3 do
        if not IsValid(UI.Dialog) then return end
        local old = UI.Dialog
        UI.Dialog = nil
        -- En jeu, Remove ne supprime qu'à la frame suivante (OnRemove part alors) : onClose / onCancel tout de suite,
        -- avant que la nouvelle fenêtre ne s'ouvre.
        notifyClose(old)
        old:Remove()
    end
end

function DLG:Think()
    if not self.opts then return end
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then self.lastT = t self:SetAlpha(255 * t) end
    -- Le contenu a changé de hauteur (ligne ajoutée) : la boîte suit.
    local ch = self.body:GetCanvas():GetTall()
    if ch ~= self.lastContentH then
        self.lastContentH = ch
        self:InvalidateLayout()
    end
end

function DLG:PerformLayout(w, h)
    if not self.opts then return end  -- mise en page avant Setup
    local pad = S(20)
    local bw = math.min(S(self.opts.width or 820), w - S(64))
    local titleFont, descFont = UI.Font(16, 700), UI.Font(12, 500)
    self.descLines = self.opts.desc and UI.Wrap(self.opts.desc, descFont, bw - pad * 2 - S(40)) or {}
    local headH = pad + UI.LineH(titleFont)
    if #self.descLines > 0 then headH = headH + S(4) + #self.descLines * (UI.LineH(descFont) + S(2)) end
    headH = headH + S(16)
    local footH = self.done:GetTall() + pad * 2
    local bh = math.min(headH + self.body:GetCanvas():GetTall() + footH, h - S(64))
    self.headH, self.footH = headH, footH

    self.box:SetSize(bw, bh)
    self.box:SetPos(math.Round((w - bw) / 2), math.Round((h - bh) / 2))
    self.body:SetPos(pad, headH)
    self.body:SetSize(bw - pad * 2, bh - headH - footH)
    self.close:SetPos(bw - pad - self.close:GetWide() + S(6), pad - S(4))
    self.done:SetPos(bw - pad - self.done:GetWide(), bh - pad - self.done:GetTall())
end

function DLG:Paint(w, h)
    local v = UI.Colors.Veil -- voile : le menu derrière s'efface, la fenêtre ressort
    surface.SetDrawColor(v.r, v.g, v.b, v.a)
    surface.DrawRect(0, 0, w, h)
end

function DLG:PaintBox(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface1, C.Line2)
    local pad = S(20)
    local titleFont, descFont = UI.Font(16, 700), UI.Font(12, 500)
    draw.SimpleText(self.opts.title or "", titleFont, pad, pad, C.Text)
    local y = pad + UI.LineH(titleFont) + S(4)
    for _, l in ipairs(self.descLines or {}) do
        draw.SimpleText(l, descFont, pad, y, C.Text3)
        y = y + UI.LineH(descFont) + S(2)
    end
    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
    surface.DrawRect(0, h - (self.footH or 0), w, 1)
end

vgui.Register("LimuleUIDialog", DLG, "EditablePanel")

function UI.OpenDialog(opts)
    UI._ReplaceDialog()
    local root = IsValid(UI.Menu) and not UI.Menu.closing and UI.Menu or nil
    local dlg = vgui.Create("LimuleUIDialog", root)
    if root then
        dlg:SetSize(root:GetSize())
    else
        dlg:SetSize(ScrW(), ScrH())
        dlg:MakePopup()
    end
    UI.Dialog = dlg
    UI.Sound("open")
    dlg:Setup(opts or {})
    return dlg
end

--[[ Fenêtre de confirmation toute faite : info, attention, danger (P5 + C3 de maquettes/limule_popup2.html).
       UI.Confirm({
           kind = "warn",                              -- "info" (défaut), "warn" ou "danger"
           title = "…", text = "…",                    -- textes ou clés i18n
           note = "…", noteIcon = "arrows-clockwise",  -- ligne grise sous le texte (facultative)
           confirm = "Activer", cancel = "Annuler",    -- libellés (défaut : Confirmer / Annuler)
           guard = true,                               -- case « J'ai compris » à cocher d'abord (défaut : danger seulement)
           anchor = pnl,                               -- info / attention : bulle sous ce panneau au lieu d'une fenêtre
           onConfirm = fn, onCancel = fn,
       })
     Annuler, la croix, Échap ou un clic sur le voile : onCancel. ]]--

local KINDS = {
    info = { color = "Info", on = "OnInfo", icon = "info" },
    warn = { color = "Warn", on = "OnWarn", icon = "warning" },
    danger = { color = "Bad", on = "OnBad", icon = "warning-octagon" },
}
local WHITE = Color(255, 255, 255)

local CONF = {}

function CONF:Setup(opts)
    self.opts = opts
    self.kind = KINDS[opts.kind] or KINDS.info
    self.guarded = opts.guard == nil and opts.kind == "danger" or opts.guard == true
    self.checked = false
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.16)

    local C = UI.Colors
    local k = C[self.kind.color]
    -- Fermée autrement que par le bouton de confirmation : c'est une annulation.
    opts.onClose = function()
        if not self.confirmed and opts.onCancel then Limule.Try("confirm onCancel", opts.onCancel) end
    end

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBox(w, h) end

    self.close = vgui.Create("LimuleUIIconButton", box)
    self.close:SetIcon("x", 16)
    self.close.DoClick = function() self:Close() end

    self.cancel = vgui.Create("LimuleUIButton", box)
    self.cancel:SetVariant("ghost")
    self.cancel:SetLabel(Limule.Text(opts.cancel) or UI.T("dialog.cancel"))
    self.cancel.DoClick = function() self:Close() end

    self.ok = vgui.Create("LimuleUIButton", box)
    self.ok:SetLabel(Limule.Text(opts.confirm) or UI.T("dialog.confirm"))
    self.ok:SetColors(k, UI.Mix(k, WHITE, 0.14), UI.Colors[self.kind.on])
    self.ok.DoClick = function()
        if self.input then return self:Submit() end
        self.confirmed = true
        if opts.onConfirm then Limule.Try("confirm onConfirm", opts.onConfirm) end
        self:Close()
    end

    if opts._prompt then self:SetupInput(opts) end

    -- Case « J'ai compris » (C3 : bloc teinté de la couleur du type).
    if self.guarded then
        local g = vgui.Create("DButton", box)
        g:SetText("")
        g.DoClick = function()
            self.checked = not self.checked
            self:Refresh()
            UI.Sound(self.checked and "toggle_on" or "toggle_off")
        end
        g.Paint = function(p, w, h) self:PaintGuard(p, w, h) end
        self.guard = g
    end
    self:Refresh()
end

-- === Demande de saisie (UI.Prompt) ===========================================

-- Bouton de confirmation : case cochée (si elle existe) et saisie valable.
function CONF:Refresh()
    local ok = not self.guarded or self.checked
    if self.input and ok then ok = self:Check(self:InputText()) == nil end
    self.ok:SetEnabled(ok)
end

-- Texte tapé (pour un nombre, celui du champ, avant que LimuleUINumber le borne).
function CONF:InputText()
    local e = self.input
    return e.entry and e.entry.GetValue and e.number and e.entry:GetValue() or e:GetValue()
end

local function fmtNumber(v, decimals)
    if decimals and decimals > 0 then return string.format("%." .. decimals .. "f", v) end
    return tostring(math.Round(v))
end

-- Valeurs récentes gardées sur le poste du joueur (remember = "monaddon.freq"), 6 au plus.
local function recentKey(id) return "limule_prompt_" .. string.gsub(id, "[^%w_%.]", "_") end
function UI.PromptRecent(id)
    if not isstring(id) then return {} end
    local raw = cookie.GetString(recentKey(id), "")
    local list = raw ~= "" and util.JSONToTable(raw) or nil
    return istable(list) and list or {}
end
local function remember(id, v)
    if not isstring(id) or v == "" then return end
    local list = { v }
    for _, old in ipairs(UI.PromptRecent(id)) do
        if old ~= v and #list < 6 then list[#list + 1] = old end
    end
    cookie.Set(recentKey(id), util.TableToJSON(list))
end

function CONF:SetupInput(opts)
    local box = self.box
    local n = opts.number
    local e
    if istable(n) then
        e = vgui.Create("LimuleUINumber", box)
        e.number = true
        e:SetSplit(true)
        e:SetMinMax(n.min, n.max)
        e:SetStep(n.step or 1)
        e:SetDecimals(n.decimals or 0)
        if n.unit then e:SetUnit(Limule.Text(n.unit)) end
        e:SetValue(tonumber(opts.value) or n.default or n.min or 0)
        e.OnChange = function() self:InputChanged() end
        e.entry.OnChange = function(_, v)
            local num = tonumber(v)
            if num then e.value = num end
            self:InputChanged()
        end
        e.entry.OnEnter = function() self:Submit() end
        e.entry.noEnterSound = true
    else
        e = vgui.Create("LimuleUIEntry", box)
        e:SetValue(opts.value or "")
        if opts.placeholder then e:SetPlaceholder(Limule.Text(opts.placeholder)) end
        if opts.mono then e:SetMono(true) end
        if opts.unit then e:SetUnit(Limule.Text(opts.unit)) end
        e.OnChange = function() self:InputChanged() end
        e.noEnterSound = true
        e.OnEnter = function() self:Submit() end
    end
    self.input = e

    -- Valeurs récentes (D) : données par l'addon (recent), puis gardées par la lib (remember).
    local list, seen = {}, {}
    local function add(v)
        v = tostring(v)
        if v ~= "" and not seen[v] and #list < 6 then seen[v] = true list[#list + 1] = v end
    end
    for _, v in ipairs(UI.PromptRecent(opts.remember)) do add(v) end
    for _, v in ipairs(istable(opts.recent) and opts.recent or {}) do
        if istable(v) then add(v.value) else add(v) end
    end
    if #list > 0 then
        self.chips = {}
        local labels = {}
        for _, v in ipairs(istable(opts.recent) and opts.recent or {}) do
            if istable(v) and v.value ~= nil then labels[tostring(v.value)] = Limule.Text(v.label) end
        end
        for _, v in ipairs(list) do
            local c = vgui.Create("DButton", box)
            c:SetText("")
            c.value = v
            c.label = labels[v] or v
            c.DoClick = function() self:Pick(v) end
            c.Paint = function(p, w, h) self:PaintChip(p, w, h) end
            self.chips[#self.chips + 1] = c
        end
    end
    timer.Simple(0, function()
        if not IsValid(e) then return end
        if e.number then e.entry:Focus() else e:Focus() end
    end)
end

-- Une valeur récente cliquée : elle remplit le champ (sans valider à la place du joueur).
function CONF:Pick(v)
    local e = self.input
    UI.Sound("click")
    if e.number then
        e:SetValue(tonumber(v) or e.value)
        e.entry:SetValue(fmtNumber(e.value, e.decimals))
    else
        e:SetValue(v)
    end
    self:InputChanged()
end

function CONF:InputChanged()
    -- L'erreur affichée part dès qu'on corrige ; la suivante attend la prochaine validation.
    if self.err then
        self.err = nil
        self.input:SetError(false)
        self:InvalidateLayout()
    end
    self:Refresh()
end

--[[ Message d'erreur de la saisie v, nil si elle est valable, false si elle est refusée sans message :
     vide (sauf allowEmpty), nombre hors bornes, longueur (max), puis validate(v). ]]--
function CONF:Check(v)
    local o = self.opts
    v = v or ""
    if string.Trim(v) == "" and not o.allowEmpty then return false end
    local n = o.number
    if istable(n) then
        local num = tonumber(v)
        if not num then return UI.T("dialog.not_number") end
        if (n.min and num < n.min) or (n.max and num > n.max) then
            local lo, hi = n.min and fmtNumber(n.min, n.decimals), n.max and fmtNumber(n.max, n.decimals)
            if lo and hi then return UI.T("dialog.range", { min = lo, max = hi }) end
            if lo then return UI.T("dialog.at_least", { min = lo }) end
            return UI.T("dialog.at_most", { max = hi })
        end
        v = num
    elseif o.max and Limule.String.Len(v) > o.max then
        return UI.T("dialog.too_long", { n = o.max })
    end
    if o.validate then
        local ok, res = pcall(o.validate, v)
        if not ok then
            Limule.Log("limule").warn("prompt validate failed: %s", tostring(res))
            return false
        end
        if res == false then return false end
        if isstring(res) or istable(res) then return Limule.Text(res) or false end
    end
    return nil
end

function CONF:Submit()
    if self.closing or not self.input then return end
    if self.guarded and not self.checked then return end
    local text = self:InputText()
    local err = self:Check(text)
    if err ~= nil then
        UI.Sound("refused")
        if err then
            self.err = err
            self.input:SetError(true)
            self:InvalidateLayout()
        end
        return
    end
    local v = self.input.number and tonumber(text) or text
    remember(self.opts.remember, tostring(v))
    self.confirmed = true
    if self.opts.onSubmit then Limule.Try("prompt onSubmit", self.opts.onSubmit, v) end
    self:Close()
end

-- Pastilles des valeurs récentes, à la ligne quand la place manque ; renvoie le bas de la dernière ligne.
function CONF:LayoutChips(x0, y0, w)
    local font = UI.Font(12, 600)
    local h, gap = S(26), S(6)
    local labelH = UI.LineH(UI.Font(11, 700)) + S(6)
    local x, y = x0, y0 + labelH
    for _, c in ipairs(self.chips) do
        local cw = UI.TextW(c.label, font) + S(20)
        if x > x0 and x + cw > x0 + w then x, y = x0, y + h + gap end
        c:SetPos(x, y)
        c:SetSize(cw, h)
        x = x + cw + gap
    end
    return y + h
end

function CONF:PaintChip(p, w, h)
    local C = UI.Colors
    local cur = tostring(self.input.number and self.input.value or self.input:GetValue())
    local on = UI.Anim(p, "on", cur == p.value and 1 or 0, 18)
    local hov = UI.Anim(p, "h", p:IsHovered() and 1 or 0, 18)
    local bg = UI.LerpColor(UI.PC(p, "bg"), hov, C.Surface2, C.Surface3)
    bg = UI.LerpColor(UI.PC(p, "bg2"), on, bg, UI.Mix(C.Surface1, C.Accent, 0.16))
    local bd = UI.LerpColor(UI.PC(p, "bd"), on, C.Line, UI.Mix(C.Line, C.Accent, 0.55))
    UI.Pill(0, 0, w, h, bd)
    UI.Pill(1, 1, w - 2, h - 2, bg)
    UI.TextMid(p.label, UI.Font(12, 600), S(10), h / 2, UI.LerpColor(UI.PC(p, "fg"), math.max(on, hov), C.Text2, C.Text))
    return true
end

function CONF:Think()
    if not self.opts then return end
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then self.lastT = t self:SetAlpha(255 * t) end
    -- Ouverte sous un panneau (UI.Prompt avec anchor) : elle le suit, et se ferme s'il disparaît.
    local a = self.anchor
    if a == nil or self.closing then return end
    if not IsValid(a) or not a:IsVisible() then return self:Close() end
    local sx, sy = a:LocalToScreen(0, 0)
    if sx ~= self.lastAX or sy ~= self.lastAY then
        self.lastAX, self.lastAY = sx, sy
        self:InvalidateLayout()
    end
end

--[[ Sous l'ancre (C de maquettes/limule_saisie1.html, avec la fenêtre de A) : bord droit à 16 px du sien, flèche
     pile sous l'ancre ; au-dessus s'il n'y a pas la place. Renvoie false sans ancre. ]]--
-- Haut et bas où poser une bulle ou une fenêtre ancrée : la fenêtre du menu quand elle est dedans, sinon l'écran.
local function anchorBounds(dlg, h)
    local m = UI.Menu
    if IsValid(m) and dlg:GetParent() == m and IsValid(m.win) then
        local sx, sy = m.win:LocalToScreen(0, 0)
        local _, top = dlg:ScreenToLocal(sx, sy)
        return top + S(8), top + m.win:GetTall() - S(8)
    end
    return S(8), h - S(8)
end

function CONF:PlaceUnderAnchor(w, h, bw, bh)
    local a = self.anchor
    if not IsValid(a) then return false end
    local arrow = S(7)
    local sx, sy = a:LocalToScreen(0, 0)
    local ax, ay = self:ScreenToLocal(sx, sy)
    local aw, ah = a:GetSize()
    local x = math.Clamp(ax + aw + S(16) - bw, S(8), math.max(S(8), w - bw - S(8)))
    local below = ay + ah + S(10) + arrow
    local top, bottom = anchorBounds(self, h)
    self.flip = below + bh > bottom and ay - S(10) - arrow - bh >= top
    local y = self.flip and (ay - S(10) - arrow - bh) or below
    self.box:SetPos(math.Round(x), math.Round(y))
    self.arrowX = math.Clamp(math.Round(ax + aw / 2), x + S(14), x + bw - S(14))
    self.arrowY = self.flip and (y + bh) or y
    return true
end

-- Pas de voile sous une fenêtre ancrée : la page reste visible.
function CONF:Paint(w, h)
    if self.anchor ~= nil then return end
    return DLG.Paint(self, w, h)
end

local arrowPoly = { {}, {}, {} }
local function arrowTri(ax, ay, bx, by, cx, cy, col)
    arrowPoly[1].x, arrowPoly[1].y, arrowPoly[2].x, arrowPoly[2].y, arrowPoly[3].x, arrowPoly[3].y = ax, ay, bx, by, cx, cy
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    draw.NoTexture()
    surface.DrawPoly(arrowPoly)
end

-- Flèche vers l'ancre : triangle du bord, puis celui du fond par-dessus (il mange le trait de la boîte).
function CONF:PaintOver()
    if not self.arrowX or self.anchor == nil then return end
    local C = UI.Colors
    local cx, y0, a = self.arrowX, self.arrowY, S(7)
    render.SetScissorRect(0, 0, 0, 0, false) -- la pointe dépasse de la boîte : aucune coupe laissée par sa lueur
    if self.flip then
        arrowTri(cx + a + 1, y0 - 1, cx, y0 + a, cx - a - 1, y0 - 1, C.Line2)
        arrowTri(cx + a - 1, y0 - 1, cx, y0 + a - 2, cx - a + 1, y0 - 1, C.Surface1)
    else
        arrowTri(cx - a - 1, y0 + 1, cx, y0 - a, cx + a + 1, y0 + 1, C.Line2)
        arrowTri(cx - a + 1, y0 + 1, cx, y0 - a + 2, cx + a - 1, y0 + 1, C.Surface1)
    end
end

-- Textes repliés et hauteurs, pour une largeur de boîte donnée.
function CONF:Measure(bw)
    local pad, colX = S(20), S(20 + 40 + 14)
    local colW = bw - colX - S(52)
    local o = self.opts
    self.fonts = self.fonts or { title = UI.Font(16, 700), text = UI.Font(13, 500), note = UI.Font(12, 500), guard = UI.Font(13, 600) }
    local f = self.fonts
    self.titleLines = UI.Wrap(Limule.Text(o.title) or "", f.title, colW)
    self.textLines = o.text and UI.Wrap(Limule.Text(o.text), f.text, colW) or {}
    self.noteLines = o.note and UI.Wrap(Limule.Text(o.note), f.note, colW - S(21)) or {}
    self.titleStep, self.textStep, self.noteStep = UI.LineH(f.title) + S(1), S(20), S(18)

    local y = pad + #self.titleLines * self.titleStep
    if #self.textLines > 0 then y = y + S(6) + #self.textLines * self.textStep end
    if #self.noteLines > 0 then y = y + S(12) + #self.noteLines * self.noteStep end
    -- Demande de saisie (UI.Prompt) : champ, ligne d'erreur, puis les valeurs récentes.
    if self.input then
        self.inputY = y + S(14)
        y = self.inputY + self.input:GetTall()
        self.errLines = self.err and UI.Wrap(self.err, f.note, colW - S(20)) or {}
        if #self.errLines > 0 then y = y + S(8) + #self.errLines * self.noteStep end
        if self.chips then
            self.chipsY = y + S(12)
            y = self:LayoutChips(colX, self.chipsY, colW)
        end
    end
    self.guardY = y + S(14)
    if self.guarded then y = self.guardY + S(36) end
    self.colX, self.colW = colX, colW
    return y + S(18) + self.ok:GetTall() + pad
end

function CONF:PerformLayout(w, h)
    if not self.opts then return end
    local pad = S(20)
    local bw = math.min(S(self.opts.width or 400), w - S(64))
    local bh = self:Measure(bw)
    self.box:SetSize(bw, bh)
    if not self:PlaceUnderAnchor(w, h, bw, bh) then
        self.box:SetPos(math.Round((w - bw) / 2), math.Round((h - bh) / 2))
    end
    self.close:SetPos(bw - S(14) - self.close:GetWide(), S(16) - S(4))
    self.ok:SetPos(bw - pad - self.ok:GetWide(), bh - pad - self.ok:GetTall())
    self.cancel:SetPos(bw - pad - self.ok:GetWide() - S(8) - self.cancel:GetWide(), bh - pad - self.cancel:GetTall())
    if self.guard then
        self.guard:SetPos(self.colX, self.guardY)
        self.guard:SetSize(self.colW, S(36))
    end
    if self.input then
        self.input:SetPos(self.colX, self.inputY)
        self.input:SetWide(self.colW)
    end
end

--[[ Lueur (P5) : ellipse en dégradé, de la couleur du type autour de la pastille jusqu'au fond. Par Limule.Paint,
     coupée aux bords de la boîte ; sans paint, pas de lueur. ]]--
function CONF:PaintGlow(w, h, k)
    -- Masque arrondi (bord de 1 px épargné) : une coupe rectangulaire laissait la lueur dans le coin haut gauche.
    UI.MaskBegin(1, 1, w - 2, h - 2, math.max(UI.R() - 1, 0))
    UI.PaintGlow(S(40), S(40), S(182), S(112), k, UI.PanelAlpha(self.box) * 0.5)
    UI.MaskEnd()
end

function CONF:PaintBox(w, h)
    local C = UI.Colors
    local k = C[self.kind.color]
    local f = self.fonts
    if not f then return end
    UI.Box(0, 0, w, h, C.Surface1, C.Line2)
    self:PaintGlow(w, h, k)

    -- Pastille : rond teinté, icône pleine.
    local cx = S(20 + 20)
    UI.Dot(cx, cx, S(40), UI.Mix(C.Surface1, k, 0.22))
    UI.DrawIcon(self.kind.icon, cx, cx, 21, k, "fill")

    local x, y = self.colX, S(20)
    for _, l in ipairs(self.titleLines) do
        draw.SimpleText(l, f.title, x, y, C.Text)
        y = y + self.titleStep
    end
    if #self.textLines > 0 then
        y = y + S(6)
        for _, l in ipairs(self.textLines) do
            draw.SimpleText(l, f.text, x, y, C.Text2)
            y = y + self.textStep
        end
    end
    if #self.noteLines > 0 then
        y = y + S(12)
        UI.DrawIcon(self.opts.noteIcon or "info", x + S(7), y + self.noteStep / 2, 14, C.Text3)
        for _, l in ipairs(self.noteLines) do
            draw.SimpleText(l, f.note, x + S(21), y + math.Round((self.noteStep - UI.LineH(f.note)) / 2), C.Text3)
            y = y + self.noteStep
        end
    end
    if self.input and self.errLines and #self.errLines > 0 then
        y = self.inputY + self.input:GetTall() + S(8)
        UI.DrawIcon("warning-circle", x + S(7), y + self.noteStep / 2, 14, C.Bad, "fill")
        for _, l in ipairs(self.errLines) do
            draw.SimpleText(l, f.note, x + S(20), y + math.Round((self.noteStep - UI.LineH(f.note)) / 2), C.Bad)
            y = y + self.noteStep
        end
    end
    if self.chips and self.chipsY then
        local lf = UI.Font(11, 700)
        local ly = self.chipsY + UI.LineH(lf) / 2
        UI.DrawIcon("clock-counter-clockwise", x + S(6), ly, 12, C.Text3)
        UI.TextMid(Limule.String.Upper(UI.T("dialog.recent")), lf, x + S(16), ly, C.Text3)
    end
end

-- Case « J'ai compris » : bloc teinté, plus franc au survol puis une fois cochée.
function CONF:PaintGuard(p, w, h)
    if not self.fonts then return true end -- avant la première mise en page
    local C = UI.Colors
    local k = C[self.kind.color]
    local hov = UI.Anim(p, "h", p:IsHovered() and 1 or 0, 18)
    local on = UI.Anim(p, "on", self.checked and 1 or 0, 18)
    local fill = UI.Mix(C.Surface1, k, 0.08 + 0.04 * hov + 0.02 * on)
    local border = UI.Mix(C.Line, k, 0.30 + 0.25 * on)
    UI.Box(0, 0, w, h, fill, border)

    local bs, bx = S(18), S(10)
    local by = math.Round((h - bs) / 2)
    if on > 0.5 then
        UI.Box(bx, by, bs, bs, k, nil, S(3))
        UI.DrawIcon("check", bx + bs / 2, by + bs / 2, 12, UI.Colors[self.kind.on], "bold")
    else
        UI.Box(bx, by, bs, bs, fill, hov > 0.5 and C.Text3 or C.Line2, S(3))
    end
    UI.TextMid(UI.T("dialog.guard"), self.fonts.guard, bx + bs + S(10), h / 2, self.checked and C.Text or C.Text2)
    return true
end

vgui.Register("LimuleUIConfirm", CONF, "LimuleUIDialog")

--[[ Bulle ancrée (B1 de maquettes/limule_popup4.html) : UI.Confirm avec anchor = un panneau (l'interrupteur qu'on
     vient de toucher), pour info et attention. Sous le panneau, bord droit à 16 px du sien, flèche pile dessous ;
     au-dessus s'il n'y a pas la place. Pas de voile : un clic ailleurs, Échap ou Annuler, c'est onCancel. ]]--

local poly = { {}, {}, {} }
local function tri(ax, ay, bx, by, cx, cy, col)
    poly[1].x, poly[1].y, poly[2].x, poly[2].y, poly[3].x, poly[3].y = ax, ay, bx, by, cx, cy
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    draw.NoTexture()
    surface.DrawPoly(poly)
end

local BUB = {}

function BUB:Setup(opts)
    self.opts = opts
    self.kind = KINDS[opts.kind] or KINDS.info
    self.anchor = opts.anchor
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.14)

    local k = UI.Colors[self.kind.color]
    opts.onClose = function()
        if not self.confirmed and opts.onCancel then Limule.Try("confirm onCancel", opts.onCancel) end
    end

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBubble(w, h) end

    self.cancel = vgui.Create("LimuleUIButton", box)
    self.cancel:SetVariant("ghost")
    self.cancel:SetSmall(true)
    self.cancel:SetLabel(Limule.Text(opts.cancel) or UI.T("dialog.cancel"))
    self.cancel.DoClick = function() self:Close() end

    self.ok = vgui.Create("LimuleUIButton", box)
    self.ok:SetSmall(true)
    self.ok:SetLabel(Limule.Text(opts.confirm) or UI.T("dialog.confirm"))
    self.ok:SetColors(k, UI.Mix(k, WHITE, 0.14), UI.Colors[self.kind.on])
    self.ok.DoClick = function()
        self.confirmed = true
        if opts.onConfirm then Limule.Try("confirm onConfirm", opts.onConfirm) end
        self:Close()
    end
end

-- Pas de voile : le menu reste visible derrière la bulle.
function BUB:Paint() end

-- Textes repliés et hauteur du contenu (sans la flèche).
function BUB:Measure()
    local o = self.opts
    local bw, pad = S(340), S(16)
    self.fonts = self.fonts or { title = UI.Font(14, 700), text = UI.Font(12, 500), note = UI.Font(12, 500) }
    local f = self.fonts
    self.iconW = S(17) + S(8)
    self.titleLines = UI.Wrap(Limule.Text(o.title) or "", f.title, bw - pad * 2 - self.iconW)
    self.textLines = o.text and UI.Wrap(Limule.Text(o.text), f.text, bw - pad * 2) or {}
    self.noteLines = o.note and UI.Wrap(Limule.Text(o.note), f.note, bw - pad * 2 - S(21)) or {}
    self.titleStep, self.textStep, self.noteStep = UI.LineH(f.title) + S(1), S(19), S(18)

    local y = pad + #self.titleLines * self.titleStep
    if #self.textLines > 0 then y = y + S(6) + #self.textLines * self.textStep end
    if #self.noteLines > 0 then y = y + S(10) + #self.noteLines * self.noteStep end
    return bw, y + S(14) + self.ok:GetTall() + pad
end

-- Place la bulle sous l'ancre (au-dessus si la place manque), flèche centrée sur elle.
function BUB:Place()
    local a = self.anchor
    if not IsValid(a) or not a:IsVisible() then return false end
    local w, h = self:GetSize()
    local arrow = S(7)
    local bw, ch = self.bw, self.ch
    local sx, sy = a:LocalToScreen(0, 0)
    local ax, ay = self:ScreenToLocal(sx, sy)
    local aw, ah = a:GetSize()
    local x = math.Clamp(ax + aw + S(16) - bw, S(8), w - bw - S(8))
    local below = ay + ah + S(14)
    local top, bottom = anchorBounds(self, h)
    -- Au-dessus seulement s'il manque la place en dessous et qu'il y en a au-dessus.
    self.flip = below + arrow + ch > bottom and ay - S(14) - arrow - ch >= top
    local y = self.flip and (ay - S(14) - arrow - ch) or below
    self.arrowX = math.Clamp(math.Round(ax + aw / 2 - x), S(14), bw - S(14))
    self.box:SetPos(math.Round(x), math.Round(y))
    self.box:SetSize(bw, ch + arrow)
    return true
end

function BUB:PerformLayout(w, h)
    if not self.opts then return end
    self.bw, self.ch = self:Measure()
    if not self:Place() then return end
    local pad, top = S(16), self.flip and 0 or S(7)
    local by = top + self.ch - pad - self.ok:GetTall()
    self.ok:SetPos(self.bw - pad - self.ok:GetWide(), by)
    self.cancel:SetPos(self.bw - pad - self.ok:GetWide() - S(8) - self.cancel:GetWide(), by)
end

function BUB:Think()
    if not self.opts then return end
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then self.lastT = t self:SetAlpha(255 * t) end
    if self.closing then return end
    -- L'ancre a bougé (défilement) ou disparu (page changée).
    local a = self.anchor
    if not IsValid(a) or not a:IsVisible() then return self:Close() end
    local sx, sy = a:LocalToScreen(0, 0)
    if sx ~= self.lastAX or sy ~= self.lastAY then
        self.lastAX, self.lastAY = sx, sy
        self:InvalidateLayout()
    end
end

function BUB:PaintBubble(w, h)
    local f = self.fonts
    if not f then return end
    local C = UI.Colors
    local k = C[self.kind.color]
    local arrow = S(7)
    local top = self.flip and 0 or arrow
    local bh = h - arrow
    local base = UI.Mix(C.Surface2, k, 0.04)
    local border = UI.Mix(C.Line2, k, 0.40)
    UI.Box(0, top, w, bh, base, border)

    -- Halo : la lueur de la lib, de la couleur du type, autour de l'icône du titre (coupée au bord de la bulle).
    UI.MaskBegin(1, top + 1, w - 2, bh - 2, math.max(UI.R() - 1, 0))
    UI.PaintGlow(S(30), top + S(28), S(170), S(104), k, UI.PanelAlpha(self.box) * 0.6)
    UI.MaskEnd()

    -- Flèche vers l'ancre : triangle du bord, puis triangle du fond par-dessus (il mange le trait du bord).
    local cx = self.arrowX or w / 2
    if self.flip then
        local y0 = top + bh - 1
        tri(cx + arrow + 1, y0, cx, y0 + arrow + 1, cx - arrow - 1, y0, border)
        tri(cx + arrow - 1, y0, cx, y0 + arrow - 1, cx - arrow + 1, y0, base)
    else
        tri(cx - arrow - 1, top + 1, cx, top - arrow, cx + arrow + 1, top + 1, border)
        tri(cx - arrow + 1, top + 1, cx, top - arrow + 2, cx + arrow - 1, top + 1, base)
    end

    -- Titre (icône du type devant), texte, ligne grise.
    local pad = S(16)
    local x, y = pad, top + pad
    UI.DrawIcon(self.kind.icon, x + S(17) / 2, y + self.titleStep / 2, 17, k, "fill")
    for _, l in ipairs(self.titleLines) do
        draw.SimpleText(l, f.title, x + self.iconW, y, C.Text)
        y = y + self.titleStep
    end
    if #self.textLines > 0 then
        y = y + S(6)
        for _, l in ipairs(self.textLines) do
            draw.SimpleText(l, f.text, x, y, C.Text2)
            y = y + self.textStep
        end
    end
    if #self.noteLines > 0 then
        y = y + S(10)
        UI.DrawIcon(self.opts.noteIcon or "info", x + S(7), y + self.noteStep / 2, 14, C.Text3)
        for _, l in ipairs(self.noteLines) do
            draw.SimpleText(l, f.note, x + S(21), y + math.Round((self.noteStep - UI.LineH(f.note)) / 2), C.Text3)
            y = y + self.noteStep
        end
    end
end

vgui.Register("LimuleUIConfirmBubble", BUB, "LimuleUIDialog")

function UI.Confirm(opts)
    opts = opts or {}
    UI._ReplaceDialog()
    if IsValid(opts.anchor) and opts.kind ~= "danger" and not opts.guard and not opts._prompt then
        local root = IsValid(UI.Menu) and not UI.Menu.closing and UI.Menu or nil
        local bub = vgui.Create("LimuleUIConfirmBubble", root)
        if root then
            bub:SetSize(root:GetSize())
        else
            bub:SetSize(ScrW(), ScrH())
            bub:MakePopup()
        end
        UI.Dialog = bub
        UI.Sound("open")
        bub:Setup(opts)
        return bub
    end
    local root = IsValid(UI.Menu) and not UI.Menu.closing and UI.Menu or nil
    local dlg = vgui.Create("LimuleUIConfirm", root)
    if root then
        dlg:SetSize(root:GetSize())
    else
        dlg:SetSize(ScrW(), ScrH())
        dlg:MakePopup()
    end
    UI.Dialog = dlg
    UI.Sound(opts.kind == "danger" and "warn" or "open")
    -- UI.Prompt avec anchor : la même fenêtre, posée sous le panneau qui l'a ouverte.
    if opts._prompt and IsValid(opts.anchor) then dlg.anchor = opts.anchor end
    dlg:Setup(opts)
    return dlg
end

--[[ Demande de saisie : la fenêtre d'UI.Confirm avec un champ (remplace CreateStringRequest de la v2).
       UI.Prompt({
           title = "Nom de l'escouade", text = "Visible par tous les membres.",   -- textes ou clés i18n
           value = "", placeholder = "Ex. Loups Gris", max = 24,               -- valeur de départ, longueur maximale
           validate = function(v) return v ~= "admin" or "Nom réservé." end,  -- true / nil, false ou un message
           recent = { "Loups Gris", { value = "911", label = "Urgences 911" } }, -- valeurs proposées en pastilles
           remember = "monaddon.squad",                                         -- garde les 6 dernières sur le poste
           anchor = btn,                                                        -- sous ce panneau, sans voile
           onSubmit = function(v) end, onCancel = fn,
       })
     Nombre (fréquence radio...) : number = { min = 1, max = 999, step = 0.5, decimals = 1, unit = "MHz", default = 100 } :
     boutons − / +, unité dans le champ, bornes vérifiées ; onSubmit reçoit un nombre.
     Aussi : allowEmpty, mono, unit (texte), confirm, cancel, kind, guard. Entrée valide ; Échap, la croix ou Annuler :
     onCancel. Le texte est rendu tel quel : au serveur de le revérifier s'il l'envoie. ]]--
function UI.Prompt(opts)
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o._prompt = true
    if o.guard == nil then o.guard = false end
    if o.confirm == nil then o.confirm = UI.T("dialog.submit") end
    return UI.Confirm(o)
end

-- Échap ferme la fenêtre avant le menu (le menu a son propre hook, qui regarde d'abord UI.Dialog).
hook.Add("OnPauseMenuShow", "Limule.UI.Dialog", function()
    if IsValid(UI.Dialog) and not IsValid(UI.Menu) then
        UI.Dialog:Close()
        return false
    end
end)

