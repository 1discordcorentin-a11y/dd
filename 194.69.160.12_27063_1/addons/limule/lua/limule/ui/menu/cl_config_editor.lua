-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_config_editor.lua
--[[ Éditeur de config d'un addon (onglet Configuration de sa page).
       local ed = vgui.Create("LimuleUIConfigEditor", parent) ; ed:Dock(FILL) ; ed:Load("limdiscord")
     Les changements s'accumulent (point vert devant le réglage), la barre du bas les enregistre ensemble.
     Vérification locale (pattern, validate) pour un retour immédiat ; le serveur revérifie tout.
     Conflit (quelqu'un a changé le même réglage entre-temps) : garder la sienne ou prendre l'autre. ]]--

local UI = Limule.UI
local C = Limule.Config
local S = function(v) return UI.S(v) end
local deepEqual = function(a, b) return Limule.Table.DeepEqual(a, b) end

local CTL_W = 340
-- Description sous le nom d'un réglage : 13 px (12 se lisait mal à 1080p, surtout sur les captures).
local DESC_SIZE = 13

-- Texte d'une valeur pour le message de conflit.
local function short(v, f)
    if f and f.type == "choice" then
        for _, c in ipairs(f.choices or {}) do
            if istable(c) and c.value == v then return tostring(c.label) end
        end
    end
    if istable(v) then return util.TableToJSON(v) or "?" end
    if isbool(v) then return v and UI.T("yes") or UI.T("no") end
    return Limule.String.Truncate(tostring(v), 60, "…")
end

-- Vérification locale : même règles que le serveur (pattern puis validate).
local function localError(f, value, prospective)
    if f.pattern and isstring(value) and value ~= "" and not string.match(value, f.pattern) then
        return Limule.L("limule.config.bad_format")
    end
    if f.validate then
        local ok, res = pcall(f.validate, value, prospective)
        if not ok then return nil end
        if Limule.IsError(res) then return res:Message() end
        if res ~= nil and res ~= true then return tostring(res) end
    end
end

-- === Ligne d'un réglage =======================================================

local ROW = {}

function ROW:Init()
    self.msgLines = {}
end

function ROW:Setup(editor, f)
    self.editor, self.f = editor, f
    self.label = Limule.Text(f.name) or f.key
    self.desc = Limule.Text(f.desc)
    self.search = (Limule.String.Fold(self.label .. " " .. f.key .. " " .. (self.desc or "")))

    self.reset = vgui.Create("LimuleUIIconButton", self)
    self.reset:SetIcon("arrow-counter-clockwise", 16)
    self.reset:SetTip(UI.T("config.reset"))
    self.reset.DoClick = function() editor:ResetField(f.key) end

    self.keep = vgui.Create("LimuleUIButton", self)
    self.keep:SetSmall(true)
    self.keep:SetLabel(UI.T("config.keep_mine"))
    self.keep.DoClick = function() editor:KeepMine(f.key) end
    self.take = vgui.Create("LimuleUIButton", self)
    self.take:SetSmall(true)
    self.take:SetVariant("ghost")
    self.take:SetLabel(UI.T("config.take_theirs"))
    self.take.DoClick = function() editor:TakeTheirs(f.key) end

    self:BuildControl()
    self:Refresh()
end

function ROW:BuildControl()
    if IsValid(self.ctl) then self.ctl:Remove() end
    local f, ed = self.f, self.editor
    local key = f.key
    local value = ed:Current(key)
    local function changed(v) ed:SetEdit(key, v) end
    local ctl
    local t = f.type

    if f.secret then
        ctl = vgui.Create("LimuleUISecret", self)
        ctl:SetSet(ed.secretSet[key] == true)
        ctl.OnChange = function(_, v) ed:SetSecret(key, v) end
    elseif t == "int" then
        ctl = vgui.Create("LimuleUINumber", self)
        ctl:SetMinMax(f.min, f.max)
        ctl:SetStep(f.step or 1)
        ctl:SetValue(value)
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "float" and f.min and f.max then
        ctl = vgui.Create("LimuleUISlider", self)
        ctl:SetMinMax(f.min, f.max)
        ctl:SetDecimals(f.decimals or 2)
        ctl:SetValue(value)
        if f.format then ctl:SetFormat(f.format) end
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "float" then
        ctl = vgui.Create("LimuleUINumber", self)
        ctl:SetMinMax(f.min, f.max)
        ctl:SetStep(f.step or 0.1)
        ctl:SetDecimals(f.decimals or 2)
        ctl:SetValue(value)
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "bool" then
        ctl = vgui.Create("LimuleUIToggle", self)
        ctl:SetValue(value == true, true)
        ctl.OnChange = function(tg, v)
            -- Réglage expérimental : une bulle attention avant de l'allumer, Annuler le laisse coupé.
            if not (v and f.experimental) then return changed(v) end
            UI.Confirm({
                kind = "warn", title = UI.T("config.experimental_title"), text = UI.T("config.experimental_text"),
                confirm = UI.T("config.experimental_go"), anchor = tg,
                onConfirm = function() changed(true) end,
                onCancel = function() if IsValid(tg) then tg:SetValue(false, true) end end,
            })
        end
    elseif t == "string" then
        ctl = vgui.Create("LimuleUIEntry", self)
        ctl:SetValue(value)
        if f.placeholder then ctl:SetPlaceholder(Limule.Text(f.placeholder)) end
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "text" then
        ctl = vgui.Create("LimuleUIEntry", self)
        ctl:SetMultiline(true, f.lines or 4)
        ctl:SetValue(value)
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "choice" then
        ctl = vgui.Create("LimuleUISelect", self)
        ctl:SetOptions(UI.ChoiceOptions(f, value))
        ctl:SetValue(value)
        ctl.OnSelect = function(_, v) changed(v) end
    elseif t == "list" then
        -- Trop de colonnes pour la place à droite : résumé + tableau dans une fenêtre (f.window force l'un ou l'autre).
        local window = f.window
        if window == nil then window = UI.ListMinWidth(f.entry) > S(CTL_W) end
        if window then
            ctl = vgui.Create("LimuleUIListButton", self)
            ctl:SetDialog(self.label, self.desc)
        else
            ctl = vgui.Create("LimuleUIListEditor", self)
        end
        ctl.maxItems = f.maxItems
        ctl:SetFields(f.entry)
        ctl:SetValue(value)
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "strlist" then
        ctl = vgui.Create("LimuleUIWordList", self)
        ctl.itemMax, ctl.maxItems = f.itemMax, f.maxItems
        if f.suggest then ctl:SetSuggest(f.suggest) end
        ctl:SetValue(value)
        ctl.OnChange = function(_, v) changed(v) end
    elseif t == "map" or t == "pickmap" or t == "levelmap" then
        ctl = vgui.Create("LimuleUIKVEditor", self)
        ctl:SetKind(t == "map" and "list" or (t == "pickmap" and "num" or "level"),
            { min = f.min, max = f.max, levelMin = f.levelMin, levelMax = f.levelMax, maxItems = f.maxItems,
              suggest = f.suggest, levelSuggest = f.levelSuggest, keyName = f.keyName, valueName = f.valueName, levelName = f.levelName })
        ctl:SetValue(value)
        -- Une clé en double bloque l'enregistrement (le tableau dit laquelle sous la ligne).
        ctl.OnChange = function(c, v)
            changed(v)
            local err = c:LocalError()
            if err and not ed.errors[key] then
                ed.errors[key] = err
                if IsValid(self) then self:Refresh() end
            end
        end
    else
        -- custom : un panneau fourni par l'addon (f.panel), sinon un texte.
        if isfunction(f.panel) then
            local ok, pnl = pcall(f.panel, self)
            if ok and IsValid(pnl) then ctl = pnl end
        end
        if not IsValid(ctl) then
            ctl = vgui.Create("LimuleUIText", self)
            ctl:SetText(UI.T("config.custom"))
            ctl:SetColor(UI.Colors.Text3)
        end
        ctl.limuleFill = true
    end
    self.ctl = ctl
    self:InvalidateLayout()
end

-- État affiché : erreur, conflit, remise à défaut.
function ROW:Refresh()
    local ed, key = self.editor, self.f.key
    local err = ed.errors[key]
    local theirs = ed.conflicts[key]
    if IsValid(self.ctl) and self.ctl.SetError then self.ctl:SetError(err ~= nil) end
    self.msg = nil
    if err then
        self.msg = { kind = "error", text = err }
    elseif theirs ~= nil then
        self.msg = { kind = "conflict", text = UI.T("config.conflict", { who = ed.conflictBy or UI.T("config.someone"), value = short(theirs.value, self.f) }) }
    end
    self.keep:SetVisible(self.msg and self.msg.kind == "conflict" or false)
    self.take:SetVisible(self.keep:IsVisible())
    self.reset:SetVisible(ed:CanReset(key))
    self:InvalidateLayout()
end

function ROW:PerformLayout(w)
    local pad = S(16)
    local resetW = S(28)
    local ctl = self.ctl
    local ctlW = math.min(S(CTL_W), math.floor(w * 0.5))
    if IsValid(ctl) and ctl.limuleFill and ctl:GetWide() ~= ctlW then ctl:SetWide(ctlW) end
    local cw = IsValid(ctl) and ctl:GetWide() or 0
    local ctlX = w - pad - resetW - S(10) - cw
    local textW = ctlX - pad - S(24)
    if textW < S(40) then return end

    local labelFont, descFont = UI.Font(14, 600), UI.Font(DESC_SIZE, 500)
    self.descLines = self.desc and UI.Wrap(self.desc, descFont, textW) or {}
    local textH = UI.LineH(labelFont) + (#self.descLines > 0 and (S(4) + #self.descLines * (UI.LineH(descFont) + S(2))) or 0)

    local ch = IsValid(ctl) and ctl:GetTall() or 0
    local msgH = 0
    if self.msg then
        local font = UI.Font(12, 500)
        local mw = cw - (self.msg.kind == "conflict" and S(24) or S(20))
        self.msgLines = UI.Wrap(self.msg.text, font, math.max(mw, S(40)))
        msgH = #self.msgLines * (UI.LineH(font) + S(2))
        if self.msg.kind == "conflict" then msgH = msgH + S(20) + S(8) + self.keep:GetTall() end
        msgH = msgH + S(8)
    end
    local h = math.max(textH, ch + msgH) + pad * 2
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end

    -- Contrôle plus petit que le texte (titre + description), sans message dessous : centré sur la ligne.
    -- Sinon (liste, message, conflit), en haut, au niveau du titre.
    local ctlY = pad
    if msgH == 0 and ch < textH then ctlY = pad + math.Round((textH - ch) / 2) end
    if IsValid(ctl) then ctl:SetPos(ctlX, ctlY) end
    self.ctlX, self.ctlY = ctlX, ctlY + ch + S(8)
    self.reset:SetPos(w - pad - resetW + S(2), ctlY + S(3))
    if self.msg and self.msg.kind == "conflict" then
        local by = self.ctlY + S(10) + (#self.msgLines * (UI.LineH(UI.Font(12, 500)) + S(2))) + S(8)
        self.keep:SetPos(ctlX + S(12), by)
        self.take:SetPos(ctlX + S(12) + self.keep:GetWide() + S(6), by)
    end
end

function ROW:Paint(w, h)
    local Cc = UI.Colors
    local ed, f = self.editor, self.f
    local dirty = UI.Anim(self, "dirty", ed:IsDirty(f.key) and 1 or 0, 12)
    if dirty > 0 then UI.Rect(1, 0, w - 2, h, UI.Mix(Cc.Surface1, Cc.Accent, 0.035 * dirty)) end

    local pad = S(16)
    local x, y = pad, pad
    local labelFont = UI.Font(14, 600)
    if dirty > 0 then
        UI.Dot(x + S(3), y + UI.LineH(labelFont) / 2, math.Round(S(6) * UI.Ease.back(dirty)), Cc.Accent)
        x = x + math.Round(S(14) * dirty)
    end
    UI.DrawMatch(self.label, labelFont, x, y, Cc.Text, self.query)
    x = x + UI.TextW(self.label, labelFont) + S(8)
    local midY = y + UI.LineH(labelFont) / 2
    if C._isClient(f) then x = x + UI.DrawPill(UI.T("config.tag_players"), x, midY, Cc.Info) + S(6) end
    if f.secret then x = x + UI.DrawPill(UI.T("config.tag_secret"), x, midY, Cc.Warn) + S(6) end
    if f.experimental then x = x + UI.DrawPill(UI.T("config.tag_experimental"), x, midY, Cc.Warn) + S(6) end
    UI.TextMid(f.key, UI.Font(11, 400, { mono = true }), x + S(2), midY, Cc.Text3)

    y = y + UI.LineH(labelFont) + S(4)
    local descFont = UI.Font(DESC_SIZE, 500)
    for _, l in ipairs(self.descLines or {}) do
        draw.SimpleText(l, descFont, pad, y, Cc.Text3)
        y = y + UI.LineH(descFont) + S(2)
    end

    if self.msg and self.ctlX then
        local font = UI.Font(12, 500)
        local mx, my = self.ctlX, self.ctlY
        if self.msg.kind == "error" then
            UI.DrawIcon("warning-circle", mx + S(7), my + UI.LineH(font) / 2, 14, Cc.Bad, "fill")
            for i, l in ipairs(self.msgLines) do
                draw.SimpleText(l, font, mx + S(20), my + (i - 1) * (UI.LineH(font) + S(2)), Cc.Bad)
            end
        else
            local cw = IsValid(self.ctl) and self.ctl:GetWide() or S(CTL_W)
            local bh = h - my - S(12)
            UI.Box(mx, my, cw, bh, UI.Mix(Cc.Surface1, Cc.Warn, 0.08), UI.Mix(Cc.Surface1, Cc.Warn, 0.3))
            for i, l in ipairs(self.msgLines) do
                draw.SimpleText(l, font, mx + S(12), my + S(10) + (i - 1) * (UI.LineH(font) + S(2)), Cc.Text2)
            end
        end
    end
end

vgui.Register("LimuleUIFieldRow", ROW, "Panel")

-- === Éditeur ==================================================================

local ED = {}

-- Éditeurs ouverts : le menu les consulte avant de fermer ou de changer de page (UI.UnsavedIn).
UI._Editors = UI._Editors or setmetatable({}, { __mode = "k" })

function ED:Init()
    UI._Editors[self] = true
    self.edits, self.secretEdits, self.errors, self.conflicts, self.force = {}, {}, {}, {}, {}
    self.base, self.hashes, self.secretSet, self.rows, self.cats = {}, {}, {}, {}, {}
    self.rev = 0

    -- Barre d'outils : recherche, tout replier, révision.
    local bar = vgui.Create("Panel", self)
    bar:Dock(TOP)
    bar:SetTall(S(52))
    bar:DockPadding(S(32), S(16), S(28), 0)
    self.searchBox = vgui.Create("LimuleUIEntry", bar)
    self.searchBox:Dock(LEFT)
    self.searchBox:SetWide(S(380))
    self.searchBox:SetPlaceholder(UI.T("config.search"))
    self.searchBox.entry:DockMargin(S(32), 0, S(8), 0)
    self.searchBox.PaintOver = function(_, _, h) UI.DrawIcon("magnifying-glass", S(16), h / 2, 16, UI.Colors.Text3) end
    self.searchBox.OnChange = function(_, v) self:Filter(v) end
    self.foldBtn = UI.LinkButton(bar, UI.T("config.fold"), function() self:FoldAll() end)
    self.foldBtn:Dock(LEFT)
    self.foldBtn:DockMargin(S(12), S(5), 0, S(5))
    bar.Paint = function(_, w, h)
        if self.rev > 0 then
            draw.SimpleText(UI.T("config.revision", { rev = self.rev }), UI.Font(12, 500), w - S(28), S(16) + S(18), UI.Colors.Text3,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- Bandeau « quelqu'un a enregistré » (replié par défaut).
    self.banner = vgui.Create("LimuleUICollapse", self)
    self.banner:Dock(TOP)
    self.banner:SetOpen(false, true)
    local bn = vgui.Create("Panel", self.banner.content)
    bn:Dock(TOP)
    bn:SetTall(S(46))
    bn:DockMargin(S(32), S(12), S(28), 0)
    local reload = vgui.Create("LimuleUIButton", bn)
    reload:SetSmall(true)
    reload:SetLabel(UI.T("config.reload"))
    reload:Dock(RIGHT)
    reload:DockMargin(0, S(9), S(9), S(9))
    reload.DoClick = function() self:Load(self.id, true) end
    bn.Paint = function(_, w, h)
        UI.Box(0, 0, w, h, UI.Mix(UI.Colors.Bg, UI.Colors.Info, 0.08), UI.Mix(UI.Colors.Bg, UI.Colors.Info, 0.27))
        UI.DrawIcon("info", S(20), h / 2, 16, UI.Colors.Info, "fill")
        draw.SimpleText(self.bannerText or "", UI.Font(13, 500), S(38), h / 2, UI.Colors.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- Barre d'enregistrement : glisse depuis le bas quand il y a des changements.
    local save = vgui.Create("Panel", self)
    self.saveBar = save
    save:Dock(BOTTOM)
    save:SetTall(0)
    save.Paint = function(_, w, h)
        local Cc = UI.Colors
        UI.Rect(0, 0, w, h, Cc.Surface1)
        UI.Rect(0, 0, w, 1, Cc.Line)
        local n = self:ChangeCount()
        local font = UI.Font(14, 700)
        local label = UI.Plural("config.changes", n)
        local lw = UI.TextW(label, font)
        local cy = S(32)
        draw.SimpleText(label, font, S(32), cy, Cc.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local hint = self:HasLocalErrors() and UI.T("config.fix_first") or self:ChangeNames()
        local bx = self.cancelBtn:GetPos()
        UI.DrawFit(save, hint, UI.Font(12, 500), S(32) + lw + S(10), cy, bx - S(32) - lw - S(40),
            self:HasLocalErrors() and Cc.Bad or Cc.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    self.saveBtn = vgui.Create("LimuleUIButton", save)
    self.saveBtn:SetVariant("primary")
    self.saveBtn:SetLabel(UI.T("config.save"))
    self.saveBtn:SetIcon("check")
    self.saveBtn.DoClick = function() self:Save() end
    self.cancelBtn = vgui.Create("LimuleUIButton", save)
    self.cancelBtn:SetVariant("ghost")
    self.cancelBtn:SetLabel(UI.T("config.cancel"))
    self.cancelBtn.noClickSound = true
    self.cancelBtn.DoClick = function()
        UI.Sound("discard")
        self:Discard()
    end
    save.PerformLayout = function(_, w)
        local y = S(32) - S(17)
        self.saveBtn:SetPos(w - S(24) - self.saveBtn:GetWide(), y)
        self.cancelBtn:SetPos(w - S(24) - self.saveBtn:GetWide() - S(8) - self.cancelBtn:GetWide(), y)
    end

    self.scroll = vgui.Create("LimuleUIScroll", self)
    self.scroll:Dock(FILL)
    self.scroll:DockMargin(0, 0, S(4), 0)
    self.canvas = vgui.Create("Panel", self.scroll)
    self.canvas:Dock(TOP)
    self.canvas:DockMargin(S(32), S(24), S(24), S(28))
    self.canvas.PerformLayout = function(c) c:SizeToChildren(false, true) end

    hook.Add("Limule.ConfigChanged", self, function(me, id, rev, by) me:OnRemoteChange(id, rev, by) end)
end

function ED:Think()
    local want = self:ChangeCount() > 0 and S(64) or 0
    local h = math.Round(UI.Anim(self, "bar", want, 14))
    if h ~= self.saveBar:GetTall() then self.saveBar:SetTall(h) end
    self.saveBtn:SetEnabled(not self.saving and not self:HasLocalErrors())
    if self.saving and RealTime() > self.saveDeadline then
        self.saving = false
        Limule.Notify.Show(UI.T("config.timeout"), Limule.NOTIFY.ERROR, 4)
    end
end

-- === Chargement ===============================================================

function ED:Load(id, quiet)
    self.id = id
    self.def = C.List[id]
    self.banner:SetOpen(false)
    for _, k in ipairs(self.canvas:GetChildren()) do k:Remove() end
    if not self.def then
        UI.Empty(self.canvas, UI.T("config.no_access"), "lock-simple")
        return
    end
    if not quiet then UI.Loading(self.canvas) end
    local token = {}
    self.loadToken = token
    C.Open(id, function(values, secrets, rev, hashes)
        if not IsValid(self) or self.loadToken ~= token then return end
        self.base, self.secretSet, self.rev, self.hashes = values, secrets or {}, rev or 0, hashes or {}
        self.edits, self.secretEdits, self.errors, self.conflicts, self.force = {}, {}, {}, {}, {}
        self:Build(not quiet)
        -- Page refaite (langue, échelle, thème, permission) : les changements non enregistrés reviennent.
        local keep = IsValid(UI.Menu) and UI.Menu.keepEdits and UI.Menu.keepEdits[id]
        if keep then
            UI.Menu.keepEdits[id] = nil
            self:Restore(keep)
        end
    end, function(reason, size)
        if not IsValid(self) or self.loadToken ~= token then return end
        self.loadToken = nil -- plus rien à attendre : pas de « délai dépassé » par-dessus
        for _, k in ipairs(self.canvas:GetChildren()) do k:Remove() end
        if reason == "too_big" then
            UI.Empty(self.canvas, UI.T("config.too_big", { kb = C._kb(size), max = C._kb(C.MAX_STREAM), id = id }), "warning")
        else
            UI.Empty(self.canvas, UI.T("config.no_access"), "lock-simple")
        end
    end, function(size)
        -- Grosse config par le stream : on lui laisse le temps d'arriver (environ 100 Ko/s au pire, 60 s au plus).
        if IsValid(self) and self.loadToken == token then
            self.loadDeadline = RealTime() + math.min(60, 5 + (size or 0) / 100000)
        end
    end)
    self.loadDeadline = RealTime() + 5
    local function check()
        if not IsValid(self) or self.loadToken ~= token or self.built then return end
        if RealTime() < self.loadDeadline then return timer.Simple(0.5, check) end
        for _, k in ipairs(self.canvas:GetChildren()) do k:Remove() end
        UI.Empty(self.canvas, UI.T("config.timeout"), "wifi-slash")
    end
    timer.Simple(5, check)
end

function ED:Build(fresh)
    self.built = true
    for _, k in ipairs(self.canvas:GetChildren()) do k:Remove() end
    self.rows, self.cats = {}, {}
    local order, byCat = {}, {}
    for _, f in ipairs(self.def.fields) do
        local cat = Limule.Text(f.category) or UI.T("config.general")
        if not byCat[cat] then byCat[cat] = {} order[#order + 1] = cat end
        byCat[cat][#byCat[cat] + 1] = f
    end

    for ci, cat in ipairs(order) do
        local sec = vgui.Create("Panel", self.canvas)
        sec:Dock(TOP)
        sec:DockMargin(0, 0, 0, S(24))
        sec.PerformLayout = function(s) s:SizeToChildren(false, true) end
        if fresh then UI.Play(sec, "in", 0.25, 0.05 * (ci - 1)) end
        sec.Think = function(s) s:SetAlpha(255 * UI.Progress(s, "in")) end

        local head = vgui.Create("DButton", sec)
        head:SetText("")
        head:Dock(TOP)
        head:SetTall(S(28))
        head:DockMargin(0, 0, 0, S(12))
        local fold = vgui.Create("LimuleUICollapse", sec)
        fold:Dock(TOP)
        head.Paint = function(s, w, h)
            local Cc = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            local open = UI.Anim(s, "o", fold.open and 1 or 0, 16)
            UI.DrawIcon(open > 0.5 and "caret-down" or "caret-right", S(7), h / 2, 14, UI.LerpColor(UI.PC(s, "c"), hov, Cc.Text3, Cc.Text), "bold")
            local font = UI.Font(16, 700)
            draw.SimpleText(cat, font, S(22), h / 2, Cc.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local visible = 0
            for _, r in ipairs(s.rows or {}) do if r:IsVisible() then visible = visible + 1 end end
            draw.SimpleText(tostring(visible), UI.Font(13, 600), S(32) + UI.TextW(cat, font), h / 2, Cc.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        head.DoClick = function() fold:SetOpen(not fold.open) end

        local surf = vgui.Create("LimuleUISurface", fold.content)
        surf:Dock(TOP)
        head.rows = {}
        for _, f in ipairs(byCat[cat]) do
            local row = vgui.Create("LimuleUIFieldRow", surf)
            row:Dock(TOP)
            row:Setup(self, f)
            self.rows[f.key] = row
            head.rows[#head.rows + 1] = row
        end
        self.cats[#self.cats + 1] = { sec = sec, fold = fold, head = head, rows = head.rows }
    end

    self.noMatch = UI.Empty(self.canvas, "", "magnifying-glass")
    self.noMatch:SetVisible(false)
    local q = self.searchBox:GetValue()
    if q ~= "" then self:Filter(q) end
end

-- === Valeurs ==================================================================

function ED:Current(key)
    local v = self.edits[key]
    if v ~= nil then return v end
    return self.base[key]
end

function ED:DefaultOf(key)
    local f = self.def.byKey[key]
    return C._sanitizeValue(f, nil)
end

function ED:IsDirty(key)
    return self.edits[key] ~= nil or self.secretEdits[key] ~= nil
end

function ED:CanReset(key)
    local f = self.def.byKey[key]
    if f.secret or f.type == "custom" then return false end
    return not deepEqual(self:Current(key), self:DefaultOf(key))
end

function ED:ChangeCount()
    return table.Count(self.edits) + table.Count(self.secretEdits)
end

-- Changements non enregistrés, pour les garder pendant que la page se refait.
function ED:Snapshot()
    if not self.id or self:ChangeCount() == 0 then return nil end
    return { edits = table.Copy(self.edits), secretEdits = table.Copy(self.secretEdits), force = table.Copy(self.force) }
end

function ED:Restore(keep)
    for key, v in pairs(keep.edits or {}) do
        if self.def.byKey[key] then self:SetEdit(key, v) end
    end
    for key, v in pairs(keep.secretEdits or {}) do
        if self.def.byKey[key] then self.secretEdits[key] = v end
    end
    for key in pairs(keep.force or {}) do
        if self.edits[key] ~= nil then self.force[key] = true end
    end
    for _, row in pairs(self.rows) do
        if IsValid(row) then row:BuildControl() row:Refresh() end
    end
end

function ED:ChangeNames()
    local names = {}
    for _, f in ipairs(self.def and self.def.fields or {}) do
        if self:IsDirty(f.key) then names[#names + 1] = Limule.Text(f.name) or f.key end
    end
    return table.concat(names, ", ")
end

function ED:HasLocalErrors()
    for k in pairs(self.errors) do
        if self:IsDirty(k) then return true end
    end
    return false
end

function ED:Prospective()
    local out = table.Copy(self.base)
    for k, v in pairs(self.edits) do out[k] = v end
    return out
end

function ED:SetEdit(key, raw)
    local f = self.def.byKey[key]
    local v = C._sanitizeValue(f, raw)
    if deepEqual(v, self.base[key]) then self.edits[key] = nil else self.edits[key] = v end
    self.errors[key] = self.edits[key] ~= nil and localError(f, v, self:Prospective()) or nil
    if self.conflicts[key] and self.edits[key] == nil then self.conflicts[key] = nil end
    local row = self.rows[key]
    if IsValid(row) then row:Refresh() end
end

function ED:SetSecret(key, v)
    self.secretEdits[key] = v
    local row = self.rows[key]
    if IsValid(row) then row:Refresh() end
end

function ED:ResetField(key)
    self:SetEdit(key, self:DefaultOf(key))
    local row = self.rows[key]
    if IsValid(row) then row:BuildControl() row:Refresh() end
end

function ED:KeepMine(key)
    self.force[key] = true
    self.conflicts[key] = nil
    local row = self.rows[key]
    if IsValid(row) then row:Refresh() end
end

function ED:TakeTheirs(key)
    local c = self.conflicts[key]
    if not c then return end
    self.base[key], self.hashes[key] = c.value, c.hash
    self.edits[key], self.conflicts[key], self.errors[key], self.force[key] = nil, nil, nil, nil
    local row = self.rows[key]
    if IsValid(row) then row:BuildControl() row:Refresh() end
end

function ED:Discard()
    self.edits, self.secretEdits, self.errors, self.conflicts, self.force = {}, {}, {}, {}, {}
    for _, row in pairs(self.rows) do
        if IsValid(row) then row:BuildControl() row:Refresh() end
    end
end

-- === Enregistrement ===========================================================

function ED:Save()
    if self.saving or self:ChangeCount() == 0 or self:HasLocalErrors() then return end
    local changes, base, force = {}, {}, {}
    for k, v in pairs(self.edits) do
        changes[k] = v
        base[k] = self.hashes[k] -- empreinte de la valeur vue à l'ouverture, pas la valeur : moitié moins à envoyer
    end
    for k, v in pairs(self.secretEdits) do changes[k] = v end
    for k in pairs(self.force) do if changes[k] ~= nil then force[#force + 1] = k end end

    self.saving = true
    self.saveDeadline = RealTime() + 6
    local n = self:ChangeCount()
    local how = C.Save(self.id, changes, base, force, function(ok, res)
        if not IsValid(self) then return end
        self.saving = false
        self.rev = res.rev or self.rev
        if ok then
            for k, v in pairs(self.edits) do self.base[k] = v end
            for k, h in pairs(res.hashes or {}) do self.hashes[k] = h end
            for k, v in pairs(self.secretEdits) do self.secretSet[k] = v ~= "" end
            self.edits, self.secretEdits, self.errors, self.conflicts, self.force = {}, {}, {}, {}, {}
            for key, row in pairs(self.rows) do
                if IsValid(row) then
                    if self.def.byKey[key].secret then row:BuildControl() end
                    row:Refresh()
                end
            end
            UI.Sound("success")
            Limule.Notify.Show(UI.Plural("config.saved", n, { name = Limule.Text(self.def.name) }), Limule.NOTIFY.SUCCESS, 4)
            return
        end
        local general
        UI.Sound((next(res.errors or {}) == nil and next(res.conflicts or {}) ~= nil) and "warn" or "error")
        for k, msg in pairs(res.errors or {}) do
            if self.rows[k] then self.errors[k] = msg else general = msg end
        end
        for k, c in pairs(res.conflicts or {}) do
            self.conflicts[k] = { value = c.theirs, hash = c.hash }
        end
        self.conflictBy = nil
        for _, row in pairs(self.rows) do if IsValid(row) then row:Refresh() end end
        if general then Limule.Notify.Show(UI.T("config.refused", { reason = general }), Limule.NOTIFY.ERROR, 5) end
    end)
    -- Gros enregistrement par le stream : la réponse peut prendre plusieurs secondes.
    if how == "stream" and self.saving then self.saveDeadline = RealTime() + 60 end
end

-- Un autre admin a enregistré : on recharge tout de suite si rien n'est en cours, sinon on prévient.
function ED:OnRemoteChange(id, rev, by)
    if id ~= self.id or (rev or 0) <= self.rev then return end
    self.conflictBy = by
    if self:ChangeCount() == 0 then
        self:Load(self.id, true)
        Limule.Notify.Show(UI.T("config.changed_by", { who = by or UI.T("config.someone") }), Limule.NOTIFY.INFO, 4)
    else
        self.bannerText = UI.T("config.changed_by", { who = by or UI.T("config.someone") })
        self.banner:SetOpen(true)
    end
end

-- === Recherche et repli =======================================================

function ED:Filter(q)
    q = Limule.String.Lower(string.Trim(q or ""))
    local flatQ = (Limule.String.Fold(q)) -- sans accents : « recompense » trouve « Récompense »
    local any = false
    for _, cat in ipairs(self.cats) do
        local visible = 0
        for _, row in ipairs(cat.rows) do
            local show = q == "" or string.find(row.search, flatQ, 1, true) ~= nil
            row:SetVisible(show)
            row.query = q ~= "" and q or nil
            if show then visible = visible + 1 end
        end
        -- La surface de la catégorie se recalcule : les lignes restantes remontent, la boîte rétrécit.
        if cat.rows[1] then cat.rows[1]:GetParent():InvalidateLayout() end
        cat.sec:SetVisible(visible > 0)
        if visible > 0 then any = true end
        if q ~= "" and visible > 0 then cat.fold:SetOpen(true) end
        cat.fold.content:InvalidateLayout()
    end
    if IsValid(self.noMatch) then
        self.noMatch:SetVisible(not any)
        local text = UI.T("config.no_match", { q = q })
        self.noMatch.Paint = function(_, w, h)
            UI.DrawIcon("magnifying-glass", w / 2, h / 2 - S(14), 28, UI.Colors.Text3)
            draw.SimpleText(text, UI.Font(13, 500), w / 2, h / 2 + S(18), UI.Colors.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    self.canvas:InvalidateLayout()
end

function ED:FoldAll()
    local anyOpen = false
    for _, cat in ipairs(self.cats) do if cat.fold.open then anyOpen = true end end
    for _, cat in ipairs(self.cats) do cat.fold:SetOpen(not anyOpen) end
    self.foldBtn:SetLabel(anyOpen and UI.T("config.unfold") or UI.T("config.fold"))
end

vgui.Register("LimuleUIConfigEditor", ED, "Panel")

-- Éditeurs dans ce panneau (ou un de ses enfants) avec des changements non enregistrés.
local function inside(pnl, root)
    while IsValid(pnl) do
        if pnl == root then return true end
        pnl = pnl:GetParent()
    end
    return false
end

function UI.UnsavedIn(root)
    local out = {}
    for ed in pairs(UI._Editors) do
        if IsValid(ed) and ed.def and ed:ChangeCount() > 0 and inside(ed, root) then out[#out + 1] = ed end
    end
    return out
end

-- Changements à garder pendant une reconstruction : { [config] = état } (nil s'il n'y en a pas).
function UI.KeepEdits(root)
    local keep
    for _, ed in ipairs(UI.UnsavedIn(root)) do
        keep = keep or {}
        keep[ed.id] = ed:Snapshot()
    end
    return keep
end

