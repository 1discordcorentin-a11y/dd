-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_inputs.lua
--[[ Champs : texte, nombre, curseur, liste déroulante (avec recherche), étiquettes (liste de mots), secret.
     Chacun a GetValue / SetValue et appelle self:OnChange(valeur) quand l'utilisateur modifie. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- === Texte ====================================================================
-- Boîte dessinée par nous, DTextEntry transparent dedans (pour la marge intérieure).

local ENTRY = {}

function ENTRY:Init()
    self:SetTall(S(34))
    self.limuleFill = true
    local e = vgui.Create("DTextEntry", self)
    self.entry = e
    e:Dock(FILL)
    e:DockMargin(S(8), 0, S(8), 0)
    e:SetFont(UI.Font(13, 500))
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(ent, w, h) self:PaintText(ent, w, h) end
    e.OnValueChange = function(_, v) if self.OnChange then self:OnChange(v) end end
    e.OnEnter = function(_, v)
        if not self.OnEnter then return end
        if not self.noEnterSound then UI.Sound("enter") end
        self:OnEnter(v)
    end
    e.OnLoseFocus = function(ent)
        if self.OnBlur then self:OnBlur(ent:GetValue()) end
        -- Comportement normal de DTextEntry (valide la saisie).
        ent:UpdateConvarValue()
        hook.Call("OnTextEntryLoseFocus", nil, ent)
    end
end

-- Unité ou suffixe dessiné à droite dans le champ (« MHz »), sans faire partie de la valeur.
function ENTRY:SetUnit(t)
    self.unit = t ~= "" and t or nil
    self.entry:DockMargin(S(8), 0, self.unit and (UI.TextW(self.unit, UI.Font(12, 500, { mono = true })) + S(14)) or S(8), 0)
    return self
end
function ENTRY:SetMono(b) self.mono = b self.entry:SetFont(UI.Font(13, b and 400 or 500, b and { mono = true } or nil)) return self end
function ENTRY:SetPlaceholder(t) self.placeholder = t return self end
-- Police mono en mode masqué : un point a la largeur d'un caractère, les clics tombent au bon endroit.
function ENTRY:SetPassword(b) self.password = b if b then self:SetMono(true) end return self end
function ENTRY:SetError(b) self.error = b return self end
function ENTRY:SetNumeric(b) self.entry:SetNumeric(b) return self end
function ENTRY:SetMultiline(b, lines)
    self.entry:SetMultiline(b)
    self.entry:SetVerticalScrollbarEnabled(b)
    self.entry:DockMargin(S(8), S(6), S(8), S(6))
    self:SetTall(S(18 * (lines or 4) + 12))
    return self
end
function ENTRY:GetValue() return self.entry:GetValue() end
function ENTRY:SetValue(v) self.entry:SetText(tostring(v == nil and "" or v)) return self end
function ENTRY:HasFocus() return self.entry:HasFocus() end
function ENTRY:Focus() self.entry:RequestFocus() return self end

function ENTRY:PaintText(ent)
    local C = UI.Colors
    local hl = UI.Alpha(C.Accent, 90)
    local value = ent:GetValue()
    if value == "" and self.placeholder and not ent:HasFocus() then
        -- Comme le skin de GMod : on dessine le texte d'attente à la place du vrai texte, puis on le remet.
        ent:SetText(self.placeholder)
        ent:DrawTextEntryText(C.Text3, hl, C.Text3)
        ent:SetText("")
        return
    end
    if self.password then return self:PaintPassword(ent, value, hl) end
    ent:DrawTextEntryText(C.Text, hl, C.Text)
end

--[[ Champ masqué : le vrai texte n'est jamais dessiné (GMod montre en clair le texte sélectionné).
     Points, sélection et curseur sont dessinés ici, à la position des caractères (police mono). ]]--
local DOT = "•"

function ENTRY:PaintPassword(ent, value, hl)
    local C = UI.Colors
    local w, h = ent:GetWide(), ent:GetTall()
    surface.SetFont(ent:GetFont())
    local dotW, lineH = surface.GetTextSize(DOT)
    local n = Limule.String.Len(value)
    local caret = math.Clamp(ent:GetCaretPos(), 0, n)
    local x0 = 3 - math.max(0, caret * dotW - (w - 6))  -- un long secret défile pour garder le curseur visible

    local a, b = ent:GetSelectedTextRange()
    if a and b and a ~= b then
        a, b = math.min(a, b), math.max(a, b)
        surface.SetDrawColor(hl)
        surface.DrawRect(x0 + a * dotW, (h - lineH) / 2, (b - a) * dotW, lineH)
    end

    if n > 0 then
        draw.SimpleText(string.rep(DOT, n), ent:GetFont(), x0, h / 2, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    if ent:HasFocus() and math.floor(RealTime() * 2) % 2 == 0 then
        surface.SetDrawColor(C.Text)
        surface.DrawRect(x0 + caret * dotW, (h - lineH) / 2, 1, lineH)
    end
end

function ENTRY:Paint(w, h)
    local C = UI.Colors
    local focus = UI.Anim(self, "f", self.entry:HasFocus() and 1 or 0, 18)
    local hov = UI.Anim(self, "h", (self:IsHovered() or self.entry:IsHovered()) and 1 or 0, 18)
    local border = UI.LerpColor(UI.PC(self, "b"), hov, C.Line, C.Line2)
    if focus > 0 then border = UI.LerpColor(UI.PC(self, "b2"), focus, border, C.Accent) end
    if self.error then border = C.Bad end
    UI.Box(0, 0, w, h, C.Surface2, border)
    if self.unit then
        draw.SimpleText(self.unit, UI.Font(12, 500, { mono = true }), w - S(10), h / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LimuleUIEntry", ENTRY, "Panel")

-- === Nombre (champ + boutons − / +) ===========================================

local NUMBER = {}

function NUMBER:Init()
    self:SetSize(S(200), S(34))
    self.limuleFill = true
    self.min, self.max, self.step, self.decimals = nil, nil, 1, 0
    self.entry = vgui.Create("LimuleUIEntry", self)
    self.entry:SetMono(true)
    self.entry.OnChange = function(_, v)
        local n = tonumber(v)
        if n and self.OnChange then self.value = n self:OnChange(n) end
    end
    self.entry.OnBlur = function() self:SetValue(self.value) end
    self.entry.OnEnter = function() self:SetValue(self.value) end
    local function stepper(icon, dir)
        local b = vgui.Create("LimuleUIIconButton", self)
        b:SetIcon(icon, 14)
        b.DoClick = function() self:Nudge(dir) end
        b.noClickSound = true
        b.noBg = true
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            UI.Box(0, 0, w, h, UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface2, C.Surface3), C.Line)
            UI.DrawIcon(s.icon, w / 2, h / 2, 14, UI.LerpColor(UI.PC(s, "fg"), hov, C.Text2, C.Text))
            return true
        end
        return b
    end
    self.minus = stepper("minus", -1)
    self.plus = stepper("plus", 1)
    -- Le champ par-dessus les boutons collés à lui : son contour n'est pas coupé.
    self.entry:MoveToFront()
end

function NUMBER:SetMinMax(min, max) self.min, self.max = min, max return self end
function NUMBER:SetStep(step) self.step = step or 1 return self end
function NUMBER:SetDecimals(d) self.decimals = d or 0 return self end
function NUMBER:SetUnit(t) self.entry:SetUnit(t) return self end

-- Texte affiché : avec ses décimales (100.0 et pas 100 pour un pas de 0,5).
function NUMBER:Format(v)
    if (self.decimals or 0) > 0 then return string.format("%." .. self.decimals .. "f", v) end
    return tostring(v)
end

function NUMBER:Clamp(v)
    v = tonumber(v) or self.value or 0
    if self.min then v = math.max(v, self.min) end
    if self.max then v = math.min(v, self.max) end
    return math.Round(v, self.decimals)
end

function NUMBER:SetValue(v)
    self.value = self:Clamp(v)
    if not self.entry:HasFocus() then self.entry:SetValue(self:Format(self.value)) end
    return self
end
function NUMBER:GetValue() return self.value end

function NUMBER:Nudge(dir)
    UI.Sound(dir > 0 and "step_up" or "step_down")
    self:SetValue((self.value or 0) + dir * self.step)
    self.entry:SetValue(self:Format(self.value))
    if self.OnChange then self:OnChange(self.value) end
end

-- − à gauche du champ et + à droite (saisie d'une fréquence), au lieu des deux à droite.
function NUMBER:SetSplit(b) self.split = b self:InvalidateLayout() return self end

function NUMBER:PerformLayout(w, h)
    local bw = h
    self.plus:SetSize(bw, h)
    self.minus:SetSize(bw, h)
    if self.split then
        -- Un écart de chaque côté : le contour du champ (vert quand il a le focus) reste entier.
        local gap = S(6)
        self.minus:SetPos(0, 0)
        self.plus:SetPos(w - bw, 0)
        self.entry:SetPos(bw + gap, 0)
        self.entry:SetSize(w - (bw + gap) * 2, h)
        return
    end
    self.plus:SetPos(w - bw, 0)
    self.minus:SetPos(w - bw * 2 + 1, 0)
    self.entry:SetPos(0, 0)
    self.entry:SetSize(w - bw * 2 + 2, h)
end

function NUMBER:SetError(b) self.entry:SetError(b) return self end

vgui.Register("LimuleUINumber", NUMBER, "Panel")

-- === Curseur ==================================================================
-- sl:SetMinMax(0, 5) ; sl:SetDecimals(1) ; sl:SetFormat(function(v) return "×" .. v end)

local SLIDER = {}

function SLIDER:Init()
    self:SetSize(S(280), S(34))
    self.limuleFill = true
    self.min, self.max, self.decimals, self.value = 0, 1, 2, 0
    self:SetMouseInputEnabled(true)
    self:SetCursor("hand")
end

function SLIDER:SetMinMax(min, max) self.min, self.max = min, math.max(max, min + 1e-6) return self end
function SLIDER:SetDecimals(d) self.decimals = d return self end
function SLIDER:SetFormat(fn) self.format = fn return self end
function SLIDER:SetValue(v) self.value = math.Clamp(tonumber(v) or self.min, self.min, self.max) return self end
function SLIDER:GetValue() return self.value end

function SLIDER:LabelW() return S(52) end

-- Début et fin de la piste (la marge laisse la place au bouton rond).
function SLIDER:TrackBounds(w)
    local inset = S(8)
    return inset, w - self:LabelW() - S(12) - inset
end

function SLIDER:ValueAt(x)
    local x0, x1 = self:TrackBounds(self:GetWide())
    local t = math.Clamp((x - x0) / math.max(x1 - x0, 1), 0, 1)
    return math.Round(self.min + (self.max - self.min) * t, self.decimals)
end

function SLIDER:OnMousePressed(code)
    if code ~= MOUSE_LEFT then return end
    self.dragging = true
    self:MouseCapture(true)
    self:DragTo()
end

function SLIDER:OnMouseReleased(code)
    if code ~= MOUSE_LEFT or not self.dragging then return end
    self.dragging = false
    self:MouseCapture(false)
    if self.OnRelease then self:OnRelease(self.value) end
    local frac = (self.value - self.min) / (self.max - self.min)
    UI.Sound("slider", 0.75 + 0.7 * math.Clamp(frac, 0, 1))
end

function SLIDER:DragTo()
    local x = self:CursorPos()
    local v = self:ValueAt(x)
    if v ~= self.value then
        self.value = v
        if self.OnChange then self:OnChange(v) end
    end
end

function SLIDER:Think()
    if self.dragging then
        if not input.IsMouseDown(MOUSE_LEFT) then return self:OnMouseReleased(MOUSE_LEFT) end
        self:DragTo()
    end
end

function SLIDER:Paint(w, h)
    local C = UI.Colors
    local x0, x1 = self:TrackBounds(w)
    local t = (self.value - self.min) / (self.max - self.min)
    local shown = UI.Anim(self, "t", t, 22)
    local cy = math.Round(h / 2)
    local th = S(4)
    UI.RoundRect(x0, cy - th / 2, x1 - x0, th, 2, C.Surface3)
    local kx = x0 + (x1 - x0) * shown
    UI.RoundRect(x0, cy - th / 2, math.max(kx - x0, 0), th, 2, C.Accent)
    local hot = UI.Anim(self, "hot", (self.dragging or self:IsHovered()) and 1 or 0, 18)
    local r = S(7) + math.Round(S(2) * hot)
    -- Halo : transparent (il passe sur la piste), donc très léger (GMod renforce les teintes).
    if hot > 0 then UI.Dot(kx, cy, r * 2 + S(8), UI.Alpha(C.Accent, 14 * hot)) end
    UI.Dot(kx, cy, r * 2, C.Accent)
    local label = self.format and self.format(self.value) or tostring(self.value)
    draw.SimpleText(label, UI.Font(13, 400, { mono = true }), w, cy, C.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("LimuleUISlider", SLIDER, "Panel")

-- === Liste déroulante =========================================================
-- sel:SetOptions({ { value = "rank", label = "Le grade" }, "texte simple", ... }) ; sel:SetValue("rank")
-- Au-delà de 10 choix, un champ de recherche apparaît en tête de liste.

local SELECT = {}

local function normOptions(list)
    local out = {}
    for _, o in ipairs(list or {}) do
        if istable(o) then out[#out + 1] = { value = o.value, label = tostring(o.label or o.value) }
        else out[#out + 1] = { value = o, label = tostring(o) } end
    end
    return out
end

function SELECT:Init()
    self:SetText("")
    self:SetSize(S(220), S(34))
    self.limuleFill = true
    self.options = {}
end

function SELECT:SetOptions(list) self.options = normOptions(list) return self end
function SELECT:SetValue(v) self.value = v return self end
function SELECT:GetValue() return self.value end
function SELECT:SetPlaceholder(t) self.placeholder = t return self end

function SELECT:LabelOf(v)
    for _, o in ipairs(self.options) do if o.value == v then return o.label end end
    return v ~= nil and tostring(v) or nil
end

function SELECT:Paint(w, h)
    local C = UI.Colors
    local open = IsValid(self.drop)
    local hov = UI.Anim(self, "h", (self:IsHovered() or open) and 1 or 0, 18)
    local border = UI.LerpColor(UI.PC(self, "b"), hov, C.Line, open and C.Accent or C.Line2)
    UI.Box(0, 0, w, h, C.Surface2, self.error and C.Bad or border)
    local label = self:LabelOf(self.value)
    local font = UI.Font(13, 500)
    local col = C.Text
    if not label or label == "" then label, col = self.placeholder or UI.T("pick.choose"), C.Text3 end
    UI.TextMidFit(self, label, font, S(10), h / 2, w - S(40), col)
    -- Flèche qui se retourne à l'ouverture.
    local rot = UI.Anim(self, "rot", open and 1 or 0, 16)
    UI.DrawIcon(rot > 0.5 and "caret-up" or "caret-down", w - S(16), h / 2, 14, C.Text3)
    return true
end

-- Parent commun pour la liste : la racine du menu si on y est, sinon un popup.
local function overlayRoot(pnl)
    local p = pnl
    while IsValid(p) do
        if p.limuleRoot then return p end
        p = p:GetParent()
    end
end

function SELECT:DoClick()
    if IsValid(self.drop) then return self:CloseDrop() end
    if #self.options == 0 then return end
    UI.Sound("dropdown_open")
    self:OpenDrop()
end

-- picked : fermée par un choix (son « pick » déjà joué), sinon son de fermeture.
function SELECT:CloseDrop(picked)
    if not IsValid(self.drop) or self.drop.closing then return end
    if not picked then UI.Sound("dropdown_close") end
    self.drop:Close()
end

function SELECT:OpenDrop()
    local root = overlayRoot(self)
    local C = UI.Colors
    local rowH, pad = S(34), S(6)
    local searchable = #self.options > 10
    local visible = math.min(#self.options, 8)
    local listH = visible * rowH
    local fullH = listH + pad * 2 + (searchable and (S(36) + pad) or 0)
    local w = math.max(self:GetWide(), S(220))

    local catcher = vgui.Create("Panel", root)
    if root then catcher:SetSize(root:GetSize()) else catcher:SetSize(ScrW(), ScrH()) catcher:MakePopup() end
    catcher:SetMouseInputEnabled(true)
    catcher.OnMousePressed = function() self:CloseDrop() end

    local drop = vgui.Create("EditablePanel", catcher)
    self.drop = drop
    local sx, sy = self:LocalToScreen(0, self:GetTall() + S(4))
    local ox, oy = 0, 0
    if root then ox, oy = root:LocalToScreen(0, 0) end
    local x, y = sx - ox, sy - oy
    local limitH = root and root:GetTall() or ScrH()
    if y + fullH > limitH - S(8) then y = y - fullH - self:GetTall() - S(8) end
    drop:SetPos(math.Clamp(x, 0, (root and root:GetWide() or ScrW()) - w), math.max(y, 0))
    drop:SetSize(w, fullH)
    drop:DockPadding(pad, pad, pad, pad)
    UI.Play(drop, "open", 0.16)

    function drop:Close()
        if self.closing then return end
        self.closing = true
        UI.Play(self, "close", 0.12)
        timer.Simple(0.12, function() if IsValid(catcher) then catcher:Remove() end end)
    end
    catcher.OnRemove = function() if self.drop == drop then self.drop = nil end end

    function drop:Paint(pw, ph)
        local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
        -- Déroulé : la boîte grandit depuis le haut.
        local hh = math.Round(ph * (0.6 + 0.4 * t))
        self:SetAlpha(255 * t)
        UI.Box(0, 0, pw, hh, C.Surface2, C.Line2)
    end

    local search
    if searchable then
        search = vgui.Create("LimuleUIEntry", drop)
        search:Dock(TOP)
        search:DockMargin(0, 0, 0, pad)
        search:SetPlaceholder(UI.T("pick.search"))
        search.noEnterSound = true
        timer.Simple(0, function() if IsValid(search) then search:Focus() end end)
    end

    local scroll = vgui.Create("LimuleUIScroll", drop)
    scroll:Dock(FILL)

    local function rebuild(filter)
        scroll:Clear()
        filter = string.lower(filter or "")
        local n = 0
        for _, o in ipairs(self.options) do
            local hay = string.lower(o.label .. " " .. tostring(o.value))
            if filter == "" or string.find(hay, filter, 1, true) then
                n = n + 1
                local b = vgui.Create("DButton", scroll)
                b:SetText("")
                b:Dock(TOP)
                b:SetTall(rowH)
                b.Paint = function(s, bw, bh)
                    local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
                    if hov > 0 then UI.Box(0, 0, bw, bh, UI.Alpha(C.Surface3, 255 * hov)) end
                    local on = o.value == self.value
                    local font = UI.Font(13, on and 600 or 500)
                    UI.DrawFit(s, o.label, font, S(10), bh / 2, bw - S(40), on and C.AccentText or C.Text,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    if on then UI.DrawIcon("check", bw - S(16), bh / 2, 14, C.AccentText, "bold") end
                    return true
                end
                b.DoClick = function()
                    UI.Sound("pick")
                    self.value = o.value
                    self:CloseDrop(true)
                    if self.OnSelect then self:OnSelect(o.value) end
                end
            end
        end
        if n == 0 then UI.Empty(scroll, UI.T("pick.none")) end
    end
    rebuild("")
    if search then
        search.OnChange = function(_, v) rebuild(v) end
        search.OnEnter = function()
            local first = scroll:GetCanvas():GetChildren()[1]
            if IsValid(first) and first.DoClick then first:DoClick() end
        end
    end
end

function SELECT:OnRemove() self:CloseDrop(true) end

vgui.Register("LimuleUISelect", SELECT, "DButton")

-- === Étiquettes (liste de mots) ===============================================
-- Chaque mot dans une pastille avec sa croix ; on tape un mot puis Entrée pour l'ajouter.
-- SetFlat(true, fold) : version cellule de tableau (28 px, sans bord au repos) ; au-delà de fold mots, les premiers
-- puis « +N », et tout se déplie quand on clique dedans.

local CHIPS = {}

function CHIPS:Init()
    self:SetSize(S(340), S(34))
    self.limuleFill = true
    self.items = {}
    self.chips = {}
    local e = vgui.Create("DTextEntry", self)
    self.input = e
    e:SetFont(UI.Font(12, 500))
    e:SetDrawLanguageID(false)
    e.Paint = function(ent)
        local C = UI.Colors
        if ent:GetValue() == "" and not ent:HasFocus() then
            ent:SetText(UI.T(self.flat and "config.kv_add_word" or "config.add_hint"))
            ent:DrawTextEntryText(C.Text3, C.Accent, C.Text3)
            ent:SetText("")
            return
        end
        ent:DrawTextEntryText(C.Text, UI.Alpha(C.Accent, 90), C.Text)
    end
    e.OnEnter = function(ent)
        local v = string.Trim(ent:GetValue())
        if v ~= "" and self.maxItems and #self.items >= self.maxItems then
            UI.Sound("refused")
        elseif v ~= "" then
            self.items[#self.items + 1] = Limule.String.Sanitize(v, { max = self.itemMax or 255 })
            UI.Sound("add")
            ent:SetText("")
            self:Rebuild(#self.items)
            self:Changed()
        end
        timer.Simple(0, function() if IsValid(ent) then ent:RequestFocus() end end)
    end
    -- OnKeyCode (et pas OnKeyCodeTyped, qui gère Entrée) : retour arrière dans un champ vide retire le dernier mot.
    e.OnKeyCode = function(ent, code)
        if code == KEY_BACKSPACE and ent:GetValue() == "" and #self.items > 0 then
            UI.Sound("remove")
            table.remove(self.items)
            self:Rebuild()
            self:Changed()
        end
    end
end

function CHIPS:SetFlat(flat, fold)
    self.flat, self.fold = flat, fold
    self:Rebuild()
    return self
end

-- Replié : les fold - 1 premiers mots puis « +N » (le focus déplie).
function CHIPS:Folded()
    return self.fold ~= nil and not self.unfolded and #self.items > self.fold
end

function CHIPS:Think()
    -- Hauteur qui glisse vers sa cible (version plate) : on refait la mise en page tant qu'elle bouge.
    if self.flat and self.targetH and math.abs(self:GetTall() - self.targetH) >= 1 then self:InvalidateLayout() end
    if not self.fold then return end
    local f = self.input:HasFocus() or (IsValid(self.more) and self.more:IsHovered() and input.IsMouseDown(MOUSE_LEFT))
    if f == self.lastFocus then return end
    self.lastFocus = f
    if #self.items <= self.fold then return end
    self.foldToken = (self.foldToken or 0) + 1
    UI.Sound(f and "expand" or "collapse")
    if f then
        self.unfolded = true
        self:Rebuild(nil, self.fold)
        return
    end
    -- Repli : les mots cachés glissent dans la pastille « +N » (qui compte en montant) pendant que la case se resserre.
    local fly = {}
    for i, c in ipairs(self.chips) do
        if i >= self.fold then
            local x, y = c:GetPos()
            fly[#fly + 1] = { text = self.items[i], x = x, y = y, w = c:GetWide(), h = c:GetTall() }
        end
    end
    self.unfolded = false
    self:Rebuild()
    if not IsValid(self.more) then return end
    UI.Play(self.more, "count", 0.24)
    local tx, ty = self.more:GetPos()
    local font = UI.Font(12, 500)
    for k, f in ipairs(fly) do
        local g = vgui.Create("Panel", self)
        g:SetMouseInputEnabled(false)
        g:SetPos(f.x, f.y)
        g:SetSize(f.w, f.h)
        UI.Play(g, "fly", 0.22, (k - 1) * 0.02)
        g.Think = function(s)
            local t = UI.Progress(s, "fly", UI.Ease.inOut)
            local w = math.max(Lerp(t, f.w, self.more:GetWide()), 1)
            s:SetPos(math.Round(Lerp(t, f.x, tx)), math.Round(Lerp(t, f.y, ty)))
            s:SetWide(math.Round(w))
            s:SetAlpha(255 * (1 - t))
            if t >= 1 then s:Remove() end
        end
        g.Paint = function(s, w, h)
            UI.Box(0, 0, w, h, UI.Colors.Surface3)
            UI.TextMidFit(s, f.text, font, S(8), h / 2, w - S(12), UI.Colors.Text)
        end
    end
    -- La pastille passe au-dessus des mots qui arrivent.
    self.more:MoveToFront()
end

function CHIPS:SetValue(list)
    self.items = {}
    for _, v in ipairs(list or {}) do self.items[#self.items + 1] = tostring(v) end
    self:Rebuild()
    return self
end
function CHIPS:GetValue()
    local out = {}
    for i, v in ipairs(self.items) do out[i] = v end
    return out
end
function CHIPS:Changed() if self.OnChange then self:OnChange(self:GetValue()) end end

-- fresh : le mot qui vient d'arriver (il apparaît) ; stagger : à partir de ce mot, apparition en cascade (dépliage).
function CHIPS:Rebuild(fresh, stagger)
    for _, c in ipairs(self.chips) do c:Remove() end
    if IsValid(self.more) then self.more:Remove() end
    self.chips = {}
    local font = UI.Font(12, 500)
    local folded = self:Folded()
    for i, text in ipairs(self.items) do
        if folded and i >= self.fold then break end
        local c = vgui.Create("Panel", self)
        c:SetSize(UI.TextW(text, font) + S(30), S(22))
        if i == fresh then UI.Play(c, "in", 0.18) end
        if stagger and i >= stagger then UI.Play(c, "in", 0.18, (i - stagger) * 0.03) end
        c.Paint = function(s, w, h)
            local t = UI.Progress(s, "in")
            s:SetAlpha(255 * t)
            UI.Box(0, 0, w, h, UI.Colors.Surface3)
            UI.TextMid(text, font, S(8), h / 2, UI.Colors.Text)
        end
        local x = vgui.Create("LimuleUIIconButton", c)
        x:SetIcon("x", 12)
        x:SetSize(S(18), S(18))
        x:SetPos(c:GetWide() - S(20), S(2))
        x.noBg = true
        x.noClickSound = true
        x:SetColors(UI.Colors.Text3, UI.Colors.Bad)
        x.DoClick = function()
            UI.Sound("remove")
            table.remove(self.items, i)
            self:Rebuild()
            self:Changed()
        end
        self.chips[i] = c
    end
    if folded then
        local n = #self.items - self.fold + 1
        local m = vgui.Create("DButton", self)
        self.more = m
        m:SetText("")
        m.label = "+" .. n
        m:SetSize(UI.TextW(m.label, UI.Font(12, 700)) + S(16), S(22))
        m:SetTooltip(table.concat(self.items, ", ", self.fold))
        UI.Play(m, "in", 0.18)
        m.Paint = function(s, w, h)
            local C = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            s:SetAlpha(255 * UI.Progress(s, "in"))
            UI.Box(0, 0, w, h, UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface3, C.Line))
            local label = s.label
            if UI.Playing(s, "count") then label = "+" .. math.max(1, math.Round(n * UI.Progress(s, "count"))) end
            draw.SimpleText(label, UI.Font(12, 700), w / 2, h / 2, C.AccentText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        m.DoClick = function() self.input:RequestFocus() end
    end
    self:InvalidateLayout(true)
end

function CHIPS:PerformLayout(w)
    local pad, gap = S(6), S(6)
    local padY = pad
    if self.flat then pad, gap, padY = S(4), S(4), S(3) end
    local x, y, lineH = pad, padY, S(22)
    local list = {}
    for _, c in ipairs(self.chips) do list[#list + 1] = c end
    if IsValid(self.more) then list[#list + 1] = self.more end
    for _, c in ipairs(list) do
        if x + c:GetWide() > w - pad and x > pad then x, y = pad, y + lineH + gap end
        c:SetPos(x, y)
        x = x + c:GetWide() + gap
    end
    local minIn = self.flat and S(56) or S(90)
    local inputW = math.max(minIn, w - x - pad)
    if x + minIn > w - pad then x, y = pad, y + lineH + gap inputW = w - pad * 2 end
    self.input:SetPos(x, y)
    self.input:SetSize(inputW, lineH)
    local h = y + lineH + padY
    self.targetH = h
    -- Version plate : la hauteur suit en douceur (dépliage, repli, ligne de mots en plus).
    if self.flat then h = math.Round(UI.Anim(self, "hh", h, 16)) end
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end
end

function CHIPS:Paint(w, h)
    local C = UI.Colors
    local focus = UI.Anim(self, "f", self.input:HasFocus() and 1 or 0, 18)
    if self.flat then
        local hov = UI.Anim(self, "h", (self:IsHovered() or self.input:IsHovered()) and 1 or 0, 18)
        local border = UI.LerpColor(UI.PC(self, "b"), hov, C.Surface1, C.Line2)
        if focus > 0 then border = UI.LerpColor(UI.PC(self, "b2"), focus, border, C.Accent) end
        UI.Box(0, 0, w, h, C.Surface1, border, S(6))
        return
    end
    UI.Box(0, 0, w, h, C.Surface2, UI.LerpColor(UI.PC(self, "b"), focus, C.Line, C.Accent))
end

vgui.Register("LimuleUIChips", CHIPS, "Panel")

-- === Secret ===================================================================
-- Montre seulement « Défini » ou « Vide ». Remplacer ouvre un champ masqué ; la corbeille efface.
-- OnChange(valeur) : nouvelle valeur, "" pour effacer, nil pour annuler.

local SECRET = {}

function SECRET:Init()
    self:SetSize(S(340), S(34))
    self.limuleFill = true
    self.isSet = false
    self.editing = false
    self.box = vgui.Create("Panel", self)
    self.box.Paint = function(_, w, h) self:PaintBox(w, h) end

    self.action = vgui.Create("LimuleUIButton", self.box)
    self.action:SetSmall(true)
    self.action.DoClick = function()
        if self.editing or self.pending ~= nil then return self:Cancel() end
        self.editing = true
        self:Refresh()
        timer.Simple(0, function() if IsValid(self.entry) then self.entry:Focus() end end)
    end

    self.trash = vgui.Create("LimuleUIIconButton", self.box)
    self.trash:SetIcon("trash", 15)
    self.trash:SetTip(UI.T("config.clear"))
    self.trash:SetColors(UI.Colors.Text3, UI.Colors.Bad)
    self.trash.DoClick = function()
        self.pending = ""
        self.editing = false
        self:Refresh()
        if self.OnChange then self:OnChange("") end
    end

    self.entry = vgui.Create("LimuleUIEntry", self)
    self.entry:SetPassword(true)
    self.entry:SetPlaceholder(UI.T("config.new_value"))
    self.entry.OnChange = function(_, v)
        self.pending = v ~= "" and v or nil
        if self.OnChange then self:OnChange(self.pending) end
    end
    self:Refresh()
end

function SECRET:SetSet(b) self.isSet = b self.pending = nil self.editing = false self:Refresh() return self end

function SECRET:Cancel()
    self.editing = false
    self.pending = nil
    self.entry:SetValue("")
    self:Refresh()
    if self.OnChange then self:OnChange(nil) end
end

function SECRET:Refresh()
    local undo = self.editing or self.pending ~= nil
    self.action:SetLabel(undo and UI.T("config.cancel") or (self.isSet and UI.T("config.replace") or UI.T("config.define")))
    self.trash:SetVisible(self.isSet and not undo)
    self.entry:SetVisible(self.editing)
    self:InvalidateLayout(true)
end

-- Boutons dans la boîte : même marge de 4 px en haut, en bas et à droite, même hauteur, positions entières.
function SECRET:PerformLayout(w)
    local h = S(34)
    self.box:SetPos(0, 0)
    self.box:SetSize(w, h)
    local inset = S(4)
    local bh = h - inset * 2
    local right = w - inset
    if self.trash:IsVisible() then
        self.trash:SetSize(bh, bh)
        self.trash:SetPos(right - bh, inset)
        right = right - bh - S(2)
    end
    if self.action:GetTall() ~= bh then self.action:SetTall(bh) end
    self.action:SetPos(right - self.action:GetWide(), inset)
    local total = h
    if self.editing then
        self.entry:SetPos(0, h + S(6))
        self.entry:SetSize(w, S(34))
        total = h + S(6) + S(34)
    end
    if self:GetTall() ~= total then
        self:SetTall(total)
        UI.Bubble(self)
    end
end

function SECRET:PaintBox(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface2, C.Line)
    local set = self.isSet
    if self.pending == "" then set = false elseif self.pending then set = true end
    local col = set and C.Ok or C.Text3
    local text = set and UI.T("config.set") or UI.T("config.empty")
    -- Même centre que les boutons (milieu de la boîte, arrondi au pixel). Le corps du cadenas est dans le bas de
    -- l'icône (vers 58 % de sa hauteur) : centrée telle quelle, elle paraît plus basse que le texte, on la remonte.
    local cy = math.Round(h / 2)
    -- Réglé à l'œil en jeu (01/10) : cadenas remonté d'environ 1 px, texte descendu d'1 px.
    UI.DrawIcon("lock-simple", S(18), cy - math.Round(S(15) * 0.08), 15, col, set and "fill" or "regular")
    UI.TextMid(text, UI.Font(13, 600), S(32), cy + math.Round(S(1)), col)
end

vgui.Register("LimuleUISecret", SECRET, "Panel")

