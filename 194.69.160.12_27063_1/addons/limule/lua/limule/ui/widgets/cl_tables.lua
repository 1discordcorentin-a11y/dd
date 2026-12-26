-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_tables.lua
--[[ Éditeurs de tables pour la config :
       LimuleUIListEditor : type list (une ligne par entrée, une colonne par sous-champ)
       LimuleUIWordList   : type strlist (des mots en pastilles)
       LimuleKVEditor   : map (clé -> mots), pickmap (clé -> nombre), levelmap (clé -> { classe -> niveau })
     GetValue / SetValue, et self:OnChange(valeur) à chaque modification. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- Options d'un champ choice pour LimuleUISelect : { { value, label } }, libellés tirés de f.labels ou de f.options().
-- current : la valeur actuelle, ajoutée à la fin pour un rang que la liste ne connaît pas (champ rank).
function UI.ChoiceOptions(f, current)
    local opts = f.choices
    if f.options then
        local ok, res = pcall(f.options)
        if ok and istable(res) then opts = res end
    end
    local list, seen = {}, {}
    for _, o in ipairs(opts or {}) do
        if istable(o) then list[#list + 1] = { value = o.value, label = Limule.Text(o.label) or tostring(o.value) }
        else list[#list + 1] = { value = o, label = Limule.Text(f.labels and f.labels[o]) or tostring(o) } end
        seen[list[#list].value] = true
    end
    if f.rank and isstring(current) and current ~= "" and not seen[current] then
        list[#list + 1] = { value = current, label = current }
    end
    return list
end

local function trashButton(parent, onClick)
    local b = vgui.Create("LimuleUIIconButton", parent)
    b:SetIcon("trash", 14)
    b:SetColors(UI.Colors.Text3, UI.Colors.Bad)
    b.noClickSound = true
    b.DoClick = function(...) UI.Sound("remove") return onClick(...) end
    return b
end

local function addButton(parent, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetTall(S(30))
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        local col = UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.AccentText)
        local font = UI.Font(12, 600)
        local label = UI.T("config.add_row")
        local tw = UI.TextW(label, font)
        UI.DrawIcon("plus", (w - tw) / 2 - S(10), h / 2, 13, col, "bold")
        draw.SimpleText(label, font, (w - tw) / 2 + S(2), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    -- onClick renvoie false quand il refuse (liste pleine).
    b.DoClick = function(...)
        if onClick(...) == false then UI.Sound("refused") else UI.Sound("add") end
    end
    return b
end

local function boxPaint(self, w, h)
    UI.Box(0, 0, w, h, UI.Colors.Surface2, UI.Colors.Line)
end

-- === Liste (type list) ========================================================
--[[ Même style que l'éditeur clés/valeurs : fond sans bord, en-têtes de colonnes qui apparaissent avec la première
     ligne, champs sans bord au repos (LimuleUIKVKey, LimuleUIKVNumber), lignes qui glissent en arrivant et se replient
     en partant, + qui tourne à chaque ajout et tremble quand la liste est pleine, compteur « n / max ».
     Champs du tableau (f.entry) : int (− / +), float, string (suggestions avec suggest = ... comme map),
     bool (interrupteur), choice (liste déroulante). ]]--

local LIST = {}

function LIST:Init()
    self:SetSize(S(340), S(64))
    self.limuleFill = true
    self.fields, self.value, self.rows = {}, {}, {}
    self.animUntil = 0
    self.add = addButton(self, function() return self:AddRow() end)
    self.add.Paint = function(s, w, h)
        local C = UI.Colors
        local full = self.maxItems and #self.value >= self.maxItems
        local hov = UI.Anim(s, "h", (s:IsHovered() and not full) and 1 or 0, 18)
        local col = full and C.Text3 or UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.AccentText)
        local font = UI.Font(12, 600)
        local dx = 0
        if UI.Playing(s, "no") then
            local t = UI.Progress(s, "no", UI.Ease.linear)
            dx = math.sin(t * math.pi * 4) * (1 - t) * S(4)
        end
        local ix = S(16) + dx
        UI.DrawIconRotated(s, "plus", ix, h / 2, 13, col, "bold", 90 * UI.Progress(s, "spin"))
        local label = full and UI.T("config.list_full", { n = self.maxItems }) or UI.T("config.add_row")
        draw.SimpleText(label, font, ix + S(12), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
end

function LIST:SetFields(fields) self.fields = fields or {} return self end
function LIST:SetValue(v)
    for _, r in ipairs(self.rows) do r:Remove() end
    self.rows = {}
    self.value = table.Copy(istable(v) and v or {})
    for _, entry in ipairs(self.value) do self.rows[#self.rows + 1] = self:MakeRow(entry) end
    self:InvalidateLayout(true)
    return self
end
function LIST:GetValue() return table.Copy(self.value) end
function LIST:Changed() if self.OnChange then self:OnChange(self:GetValue()) end end
function LIST:Animate(t) self.animUntil = math.max(self.animUntil, RealTime() + (t or 0.45)) end

-- Largeur d'une colonne selon le type du sous-champ (0 = se partage le reste).
local function colWidth(f)
    if f.type == "int" then return S(96) end
    if f.type == "float" then return S(76) end
    if f.type == "bool" then return S(52) end
    if f.type == "choice" then return S(130) end
    return 0
end

-- Largeur qu'il faut au tableau pour que chaque colonne soit lisible (texte : 110 px au moins).
function UI.ListMinWidth(fields)
    local w = S(10) * 2 + S(24)
    for _, f in ipairs(fields or {}) do
        local cw = colWidth(f)
        w = w + (cw > 0 and cw or S(110)) + S(8)
    end
    return w
end

function LIST:AddRow()
    if self.maxItems and #self.value >= self.maxItems then
        UI.Play(self.add, "no", 0.35)
        return false
    end
    local entry = {}
    for _, f in ipairs(self.fields) do entry[f.key] = Limule.Config._sanitizeValue(f, nil) end
    self.value[#self.value + 1] = entry
    local row = self:MakeRow(entry)
    self.rows[#self.rows + 1] = row
    UI.Play(row, "in", 0.24)
    UI.Play(self.add, "spin", 0.3)
    self:Animate()
    self:InvalidateLayout(true)
    UI.Bubble(self)
    self:Changed()
    -- Le premier champ texte prend le focus : on tape tout de suite.
    timer.Simple(0, function()
        if not IsValid(row) then return end
        for _, c in ipairs(row.cells) do
            if c.Focus then c:Focus() return end
        end
    end)
end

function LIST:RemoveRow(row)
    if row.dying then return end
    for i, e in ipairs(self.value) do
        if e == row.entry then table.remove(self.value, i) break end
    end
    row.dying = true
    for _, c in ipairs(row.cells) do if c.CloseSuggest then c:CloseSuggest() end end
    row:SetMouseInputEnabled(false)
    UI.Play(row, "out", 0.2)
    self:Animate()
    self:Changed()
end

-- Une cellule pour le sous-champ f de entry.
function LIST:MakeCell(row, entry, f)
    local function set(v)
        entry[f.key] = Limule.Config._sanitizeValue(f, v)
        self:Changed()
    end
    local cell
    if f.type == "bool" then
        cell = vgui.Create("LimuleUIToggle", row)
        cell:SetValue(entry[f.key] == true, true)
        cell.OnChange = function(_, v) set(v) end
    elseif f.type == "choice" then
        cell = vgui.Create("LimuleUISelect", row)
        cell:SetOptions(UI.ChoiceOptions(f, entry[f.key]))
        cell:SetValue(entry[f.key])
        cell.OnSelect = function(_, v) set(v) end
    elseif f.type == "int" then
        cell = vgui.Create("LimuleUIKVNumber", row)
        cell:SetMinMax(f.min, f.max)
        cell:SetValue(tonumber(entry[f.key]) or 0)
        cell.OnChange = function(_, v) set(v) end
    else
        cell = vgui.Create("LimuleUIKVKey", row)
        cell:SetText(tostring(entry[f.key] == nil and "" or entry[f.key]))
        cell:SetPlaceholder(Limule.Text(f.placeholder or f.name) or f.key)
        if f.type == "float" then
            cell:SetMono(true)
            -- Un nombre n'est gardé que s'il se lit ; sinon le champ passe au rouge.
            cell.OnChange = function(c, v)
                local n = tonumber(v)
                c:SetError(n == nil and string.Trim(v) ~= "")
                if n then set(n) end
            end
        else
            if f.suggest then cell:SetSuggest(f.suggest) end
            cell.OnChange = function(_, v) set(v) end
        end
    end
    cell.field = f
    return cell
end

function LIST:MakeRow(entry)
    local row = vgui.Create("Panel", self)
    row.entry = entry
    row.cells = {}
    for _, f in ipairs(self.fields) do row.cells[#row.cells + 1] = self:MakeCell(row, entry, f) end
    row.trash = trashButton(row, function() self:RemoveRow(row) end)
    row.trash:SetSize(S(24), S(24))
    row.Paint = function(s, w, h)
        -- Survol de la ligne : fond très légèrement éclairci.
        local over = s:IsHovered() or s:IsChildHovered()
        local hov = UI.Anim(s, "h", over and 1 or 0, 16)
        if hov > 0.01 then UI.Box(S(4), 0, w - S(8), h, UI.Alpha(UI.Colors.Surface1, 120 * hov), nil, S(6)) end
    end
    return row
end

function LIST:PerformLayout(w)
    local pad, gap, trashW = S(10), S(8), S(24)
    local fixed, flex = 0, 0
    for _, f in ipairs(self.fields) do
        local cw = colWidth(f)
        if cw > 0 then fixed = fixed + cw else flex = flex + 1 end
    end
    local avail = w - pad * 2 - trashW - gap * #self.fields - fixed
    local flexW = flex > 0 and math.floor(avail / flex) or 0
    self.colX = {}
    local x = pad
    for i, f in ipairs(self.fields) do
        local cw = colWidth(f)
        if cw == 0 then cw = flexW end
        self.colX[i] = { x = x, w = cw }
        x = x + cw + gap
    end

    local y = S(4)
    local headT = UI.Anim(self, "head", #self.value > 0 and 1 or 0, 16)
    self.headH = math.Round(S(24) * headT)
    y = y + self.headH
    local emptyT = UI.Anim(self, "empty", #self.value == 0 and 1 or 0, 16)
    self.emptyY = y
    y = y + math.Round(S(30) * emptyT)

    for i = #self.rows, 1, -1 do
        local r = self.rows[i]
        if r.dying and not UI.Playing(r, "out") then
            r:Remove()
            table.remove(self.rows, i)
        end
    end
    local fh, rowH = S(28), S(34)
    for _, row in ipairs(self.rows) do
        row:SetWide(w)
        for i, cell in ipairs(row.cells) do
            local col = self.colX[i]
            local t = cell.field.type
            local ch = t == "bool" and S(22) or fh
            cell:SetSize(t == "bool" and S(40) or col.w, ch)
            cell:SetPos(col.x, math.Round((rowH - ch) / 2))
        end
        row.trash:SetPos(w - pad - trashW, math.Round((rowH - trashW) / 2))
        local f = 1
        if row.dying then f = 1 - UI.Progress(row, "out")
        elseif UI.Playing(row, "in") then f = UI.Progress(row, "in") end
        local slide = math.Round((1 - f) * (row.dying and S(10) or -S(10)))
        row:SetPos(slide, y)
        row:SetTall(math.Round(rowH * f))
        row:SetAlpha(255 * f)
        y = y + math.Round(rowH * f)
    end

    self.add:SetPos(0, y)
    self.add:SetWide(w)
    self.add:SetTall(S(30))
    local total = y + self.add:GetTall() + S(6)
    if self:GetTall() ~= total then
        self:SetTall(total)
        UI.Bubble(self)
    end
end

function LIST:Think()
    local busy = RealTime() < self.animUntil
    if not busy then
        for _, r in ipairs(self.rows) do
            if r.dying or UI.Playing(r, "in") then busy = true break end
        end
    end
    if busy then self:InvalidateLayout() end
end

function LIST:Paint(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface2)
    if (self.headH or 0) > 0 and self.colX then
        local a = 255 * math.min(self.headH / S(24), 1)
        local font = UI.Font(10, 700)
        local cy = S(4) + self.headH / 2 + S(2)
        for i, f in ipairs(self.fields) do
            local col = self.colX[i]
            if col then
                UI.DrawFit(self, Limule.String.Upper(Limule.Text(f.name) or f.key), font, col.x + S(2), cy, col.w, UI.Alpha(C.Text3, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        if self.maxItems then
            draw.SimpleText(#self.value .. " / " .. self.maxItems, UI.Font(10, 700, { mono = true }), w - S(10), cy, UI.Alpha(C.Text3, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    local e = UI.Anim(self, "empty", #self.value == 0 and 1 or 0, 16)
    if e > 0.01 then
        UI.TextMidFit(self, UI.T("config.list_empty"), UI.Font(12, 500), S(12), (self.emptyY or 0) + S(15), w - S(24), UI.Alpha(C.Text3, 255 * e))
    end
end

vgui.Register("LimuleUIListEditor", LIST, "Panel")

-- === Liste trop large : résumé dans la ligne, tableau dans une fenêtre ==========
--[[ Les 3 premières entrées en une ligne chacune (« Membre du serveur Discord · Commande console · say hi »),
     puis un bouton qui ouvre le tableau complet dans UI.OpenDialog. Les changements arrivent en direct. ]]--

local LISTBTN = {}

function LISTBTN:Init()
    self:SetSize(S(340), S(64))
    self.limuleFill = true
    self.fields, self.value, self.lines, self.more = {}, {}, {}, 0
    self.edit = vgui.Create("LimuleUIButton", self)
    self.edit:SetSmall(true)
    self.edit.DoClick = function() self:Open() end
    self.Paint = boxPaint
end

function LISTBTN:SetFields(fields) self.fields = fields or {} return self end
function LISTBTN:SetDialog(title, desc) self.title, self.desc = title, desc return self end
function LISTBTN:SetValue(v) self.value = table.Copy(istable(v) and v or {}) self:Refresh() return self end
function LISTBTN:GetValue() return table.Copy(self.value) end
function LISTBTN:SetError(b) self.error = b return self end

-- Une entrée en texte : ses valeurs remplies, libellé pour un choix, séparées par « · ».
local function entryText(fields, entry)
    local parts = {}
    for _, f in ipairs(fields) do
        local v = entry[f.key]
        if f.type == "choice" then
            for _, o in ipairs(UI.ChoiceOptions(f)) do
                if o.value == v then v = o.label break end
            end
        elseif f.type == "bool" then
            v = v == true and (Limule.Text(f.name) or f.key) or nil
        end
        if v ~= nil and v ~= "" and v ~= 0 then parts[#parts + 1] = tostring(v) end
    end
    return table.concat(parts, " · ")
end

function LISTBTN:Refresh()
    self.lines = {}
    for i = 1, math.min(#self.value, 3) do self.lines[i] = entryText(self.fields, self.value[i]) end
    self.more = math.max(#self.value - 3, 0)
    if #self.value == 0 then
        self.edit:SetIcon("plus")
        self.edit:SetLabel(UI.T("config.add_row"))
    else
        self.edit:SetIcon("arrows-out-simple")
        self.edit:SetLabel(UI.T("config.list_edit"))
    end
    self:InvalidateLayout(true)
end

function LISTBTN:PerformLayout()
    local pad, rowH = S(10), S(24)
    local n = math.max(#self.lines, 1) + (self.more > 0 and 1 or 0)
    local h = pad + n * rowH + S(8) + self.edit:GetTall() + pad
    self.edit:SetPos(pad, h - pad - self.edit:GetTall())
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end
end

function LISTBTN:PaintOver(w)
    local C = UI.Colors
    local pad, rowH = S(10), S(24)
    local font = UI.Font(13, 500)
    if self.error then
        surface.SetDrawColor(C.Bad.r, C.Bad.g, C.Bad.b, 255)
        surface.DrawOutlinedRect(0, 0, w, self:GetTall(), 1)
    end
    if #self.lines == 0 then
        UI.TextMid(UI.T("config.list_empty"), font, pad, pad + rowH / 2, C.Text3)
        return
    end
    for i, l in ipairs(self.lines) do
        local cy = pad + (i - 1) * rowH + rowH / 2
        UI.Dot(pad + S(3), cy, S(4), C.Text3)
        UI.TextMidFit(self, l, font, pad + S(14), cy, w - pad * 2 - S(14), C.Text)
    end
    if self.more > 0 then
        UI.TextMid(UI.Plural("config.list_more", self.more), UI.Font(12, 500), pad + S(14), pad + #self.lines * rowH + rowH / 2, C.Text3)
    end
end

function LISTBTN:Open()
    UI.OpenDialog({
        title = self.title, desc = self.desc,
        width = math.max(820, math.ceil(UI.ListMinWidth(self.fields) / UI.S(1)) + 40),
        build = function(body)
            local ed = vgui.Create("LimuleUIListEditor", body)
            ed.maxItems = self.maxItems
            ed:Dock(TOP)
            ed:SetFields(self.fields)
            ed:SetValue(self.value)
            ed.OnChange = function(_, v)
                if not IsValid(self) then return end  -- page reconstruite pendant que la fenêtre est ouverte
                self.value = v
                self:Refresh()
                if self.OnChange then self:OnChange(self:GetValue()) end
            end
        end,
    })
end

vgui.Register("LimuleUIListButton", LISTBTN, "Panel")

-- === Clé -> valeur (map, pickmap, levelmap) ==================================
--[[ kind : "num" (clé -> nombre), "list" (clé -> mots), "level" (clé -> { classe -> niveau }).
     Un tableau sans cadres autour des champs, avec en-têtes ; nombres avec − / + ; levelmap en cartes repliables.
     Les lignes entrent et sortent en glissant (hauteur + fondu), une clé en double tremble et le dit sous la ligne.
     opts : min, max (num), levelMin, levelMax (level), suggest / levelSuggest (voir UI.KVSuggestions),
            keyName, valueName (en-têtes), maxItems. ]]--

local KEY_UP_, KEY_DOWN_, KEY_TAB_, KEY_RIGHT_ = KEY_UP or -101, KEY_DOWN or -102, KEY_TAB or -103, KEY_RIGHT or -104

local function shiftDown() return input.IsShiftDown and input.IsShiftDown() or false end

-- Parent commun des fenêtres flottantes : la racine du menu si on y est, sinon le monde.
local function overlayRoot(pnl)
    local p = pnl
    while IsValid(p) do
        if p.limuleRoot then return p end
        p = p:GetParent()
    end
end

--[[ Où poser une liste flottante pour qu'elle reçoive la souris : la racine du menu, sinon le panneau le plus haut
     au-dessus du champ (une fenêtre MakePopup, comme UI.OpenDialog). Posée dans le monde, elle serait dessinée
     mais les clics iraient à la fenêtre modale. ]]--
local function popupRoot(pnl)
    local root = overlayRoot(pnl)
    if root then return root end
    local world = vgui.GetWorldPanel()
    local p = pnl
    while IsValid(p) and IsValid(p:GetParent()) and p:GetParent() ~= world do p = p:GetParent() end
    return IsValid(p) and p ~= pnl and p or nil
end

-- --- Suggestions -----------------------------------------------------------------
--[[ Une source : "groups" (rangs de l'admin mod), "jobs" (métiers DarkRP : la commande, le nom en gris),
     "weapons", "entities", une liste { "a", "b" } ou { { value = "a", label = "A" } }, une fonction qui en renvoie une,
     ou une liste de sources { "groups", "jobs" }. false : aucune suggestion.
     Renvoie { { title = "Rangs", items = { { value, label } } }, ... }. ]]--
local HL2_WEAPONS = { "weapon_crowbar", "weapon_stunstick", "weapon_physcannon", "weapon_pistol", "weapon_357", "weapon_smg1",
    "weapon_ar2", "weapon_shotgun", "weapon_crossbow", "weapon_frag", "weapon_rpg", "weapon_slam", "weapon_bugbait" }

local SOURCES = {
    groups = function()
        local items = {}
        for _, g in ipairs(Limule.Perm and Limule.Perm.Groups and Limule.Perm.Groups() or {}) do items[#items + 1] = { value = g } end
        return UI.T("config.kv_sugg_groups"), items
    end,
    jobs = function()
        local items = {}
        if istable(RPExtraTeams) then
            for _, job in ipairs(RPExtraTeams) do
                if istable(job) and isstring(job.command) then items[#items + 1] = { value = job.command, label = job.name } end
            end
        end
        return UI.T("config.kv_sugg_jobs"), items
    end,
    weapons = function()
        local seen, items = {}, {}
        for _, c in ipairs(HL2_WEAPONS) do seen[c] = true items[#items + 1] = { value = c } end
        if weapons and weapons.GetList then
            for _, w in ipairs(weapons.GetList() or {}) do
                local c = w.ClassName
                if isstring(c) and not seen[c] then
                    seen[c] = true
                    local name = isstring(w.PrintName) and language and language.GetPhrase and language.GetPhrase(w.PrintName) or w.PrintName
                    items[#items + 1] = { value = c, label = name ~= c and name or nil }
                end
            end
        end
        table.sort(items, function(a, b) return a.value < b.value end)
        return UI.T("config.kv_sugg_weapons"), items
    end,
    entities = function()
        local items = {}
        if scripted_ents and scripted_ents.GetList then
            for c in pairs(scripted_ents.GetList() or {}) do if isstring(c) then items[#items + 1] = { value = c } end end
        end
        table.sort(items, function(a, b) return a.value < b.value end)
        return UI.T("config.kv_sugg_entities"), items
    end,
}

local function normItems(list)
    local out = {}
    for _, o in ipairs(istable(list) and list or {}) do
        if istable(o) and o.value ~= nil then out[#out + 1] = { value = tostring(o.value), label = o.label and Limule.Text(o.label) or nil }
        elseif isstring(o) or isnumber(o) then out[#out + 1] = { value = tostring(o) } end
    end
    return out
end

function UI.KVSuggestions(spec)
    if spec == false or spec == nil then return {} end
    if isfunction(spec) then
        local ok, res = pcall(spec)
        return ok and UI.KVSuggestions(istable(res) and res or false) or {}
    end
    if isstring(spec) then
        local src = SOURCES[spec]
        if not src then return {} end
        local ok, title, items = pcall(src)
        if ok and #items > 0 then return { { title = title, items = items } } end
        return {}
    end
    if istable(spec) then
        -- Liste de sources connues, ou liste de valeurs.
        local allSources = #spec > 0
        for _, s in ipairs(spec) do if not (isstring(s) and SOURCES[s]) and not isfunction(s) then allSources = false break end end
        if allSources then
            local out = {}
            for _, s in ipairs(spec) do for _, g in ipairs(UI.KVSuggestions(s)) do out[#out + 1] = g end end
            return out
        end
        local items = normItems(spec)
        if #items > 0 then return { { title = UI.T("config.kv_sugg_values"), items = items } } end
    end
    return {}
end

-- Fenêtre de suggestions sous un champ de clé. Ne prend jamais le focus : on continue de taper.
local SUGG = {}

function SUGG:Init()
    self.rows, self.sel = {}, 0
    UI.Play(self, "open", 0.14)
end

function SUGG:Setup(owner, groups, used, query)
    self.owner = owner
    for _, r in ipairs(self.rows) do r:Remove() end
    self.rows, self.sel, self.completion = {}, 0, nil
    query = string.lower(query or "")
    local n, rowH, headH = 0, S(26), S(22)
    local y = S(4)
    for _, g in ipairs(groups) do
        local shown = 0
        -- Ce qui commence par la saisie d'abord, puis ce qui la contient.
        local starts, inside = {}, {}
        for _, it in ipairs(g.items) do
            local v = string.lower(it.value)
            if it.value ~= owner:GetText() then
                if query == "" or string.sub(v, 1, #query) == query then starts[#starts + 1] = it
                elseif string.find(v .. " " .. string.lower(it.label or ""), query, 1, true) then inside[#inside + 1] = it end
            end
        end
        for _, it in ipairs(inside) do starts[#starts + 1] = it end
        for _, it in ipairs(starts) do
            if n >= 40 then break end
            do
                if shown == 0 then
                    local h = vgui.Create("Panel", self)
                    h:SetPos(S(4), y)
                    h:SetSize(10, headH)
                    h.title = Limule.String.Upper(g.title or "")
                    h.Paint = function(s, w, hh) draw.SimpleText(s.title, UI.Font(10, 700), S(6), hh / 2 + S(1), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
                    h.isHead = true
                    self.rows[#self.rows + 1] = h
                    y = y + headH
                end
                shown, n = shown + 1, n + 1
                local b = vgui.Create("DButton", self)
                b:SetText("")
                b:SetPos(S(4), y)
                b:SetSize(10, rowH)
                b.item = it
                b.used = used[it.value] == true
                b.idx = n
                -- Autocomplétion : la première suggestion libre qui commence par la saisie, présélectionnée.
                if not self.completion and query ~= "" and not b.used and string.sub(string.lower(it.value), 1, #query) == query then
                    self.completion, self.sel = it.value, n
                end
                UI.Play(b, "in", 0.16, math.min(n, 10) * 0.012)
                b.Paint = function(s, w, hh)
                    local C = UI.Colors
                    local t = UI.Progress(s, "in")
                    -- Survol (ou flèches du clavier) : fond éclairci, texte qui glisse un peu et passe au vert.
                    local on = UI.Anim(s, "h", (s:IsHovered() or self.sel == s.idx) and 1 or 0, 20)
                    if on > 0.005 then UI.Box(0, 0, w, hh, UI.Alpha(C.Line2, 255 * on), nil, S(5)) end
                    local dx = math.Round((1 - t) * S(6) + on * S(4))
                    local col = s.used and C.Text3 or UI.LerpColor(UI.PC(s, "c"), on, C.Text, C.AccentText)
                    local right = s.used and UI.T("config.kv_used") or s.item.label
                    local rw = right and (UI.TextW(right, UI.Font(11, 500)) + S(10)) or 0
                    s:SetAlpha(255 * t)
                    UI.DrawFit(s, s.item.value, UI.Font(12, 500), S(8) + dx, hh / 2, w - S(16) - rw, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    if right then draw.SimpleText(right, UI.Font(11, 500), w - S(8), hh / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
                    return true
                end
                -- Choix à l'appui (pas au relâchement) : le champ perd le focus au même moment, la liste ne doit pas
                -- disparaître entre les deux.
                b.OnMousePressed = function(_, code) if code == MOUSE_LEFT then self:Pick(it) end end
                b.DoClick = function() self:Pick(it) end
                self.rows[#self.rows + 1] = b
                y = y + rowH
            end
        end
    end
    self.count = n
    self.fullH = y + S(4)
    return n
end

function SUGG:Items()
    local out = {}
    for _, r in ipairs(self.rows) do if not r.isHead then out[#out + 1] = r end end
    return out
end

function SUGG:Move(dir)
    if (self.count or 0) == 0 then return end
    self.sel = (self.sel + dir - 1) % self.count + 1
end

function SUGG:Pick(it)
    if not IsValid(self.owner) then return end
    UI.Sound("pick")
    if self.picked then return end
    self.picked = true
    self:Close()
    self.owner:Accept(it.value)
end

function SUGG:PickSelected()
    for _, r in ipairs(self:Items()) do
        if r.idx == self.sel then self:Pick(r.item) return true end
    end
    return false
end

-- La souris est sur la liste (ou une de ses lignes).
function SUGG:Hovered()
    local h = vgui.GetHoveredPanel and vgui.GetHoveredPanel()
    while IsValid(h) do
        if h == self then return true end
        h = h:GetParent()
    end
    return false
end

function SUGG:Close()
    if self.closing then return end
    self.closing = true
    UI.Play(self, "close", 0.1)
    timer.Simple(0.1, function() if IsValid(self) then self:Remove() end end)
end

function SUGG:PerformLayout(w)
    for _, r in ipairs(self.rows) do r:SetWide(w - S(8)) end
end

function SUGG:Paint(w, h)
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    self:SetAlpha(255 * t)
    -- Déroulé depuis le haut, avec une ombre douce.
    local hh = math.Round(h * (0.7 + 0.3 * t))
    DisableClipping(true)
    for i = 1, 3 do
        local g = S(i * 2)
        UI.RoundRect(-g, -g + S(4), w + g * 2, hh + g * 2, UI.R() + g, UI.Alpha(color_black, 30 - i * 8))
    end
    DisableClipping(false)
    UI.Box(0, 0, w, hh, UI.Colors.Surface3)
end

vgui.Register("LimuleUIKVSuggest", SUGG, "Panel")

-- --- Champ de clé ---------------------------------------------------------------
--[[ Boîte qui porte un DTextEntry décalé de 8 px (le texte ne colle plus au bord). Pas de bord au repos :
     il apparaît au survol, vert au focus, rouge en erreur. ]]--
local KEYF = {}

function KEYF:Init()
    self:SetTall(S(28))
    self.fill = "Surface1"
    local e = vgui.Create("DTextEntry", self)
    self.entry = e
    e:SetDrawLanguageID(false)
    e:SetUpdateOnType(true)
    e:SetFont(UI.Font(13, 500))
    e.Paint = function(ent)
        local C = UI.Colors
        if ent:GetValue() == "" and self.placeholder and not ent:HasFocus() then
            ent:SetText(self.placeholder)
            ent:DrawTextEntryText(C.Text3, C.Accent, C.Text3)
            ent:SetText("")
        else
            ent:DrawTextEntryText(C.Text, UI.Alpha(C.Accent, 90), C.Text)
        end
    end
    local paint = e.Paint
    e.Paint = function(ent, w, h)
        paint(ent, w, h)
        self:PaintGhost(ent)
    end
    e.OnValueChange = function(_, v)
        if self.OnChange then self:OnChange(v) end
        self:Suggest()
    end
    -- Comportement normal de DTextEntry gardé (clavier rendu au jeu à la sortie du champ).
    e.OnGetFocus = function(ent)
        hook.Call("OnTextEntryGetFocus", nil, ent)
        self:Suggest()
    end
    e.OnLoseFocus = function(ent)
        ent:UpdateConvarValue()
        hook.Call("OnTextEntryLoseFocus", nil, ent)
        timer.Simple(0.12, function()
            if not IsValid(self) then return end
            -- Clic en cours sur une suggestion : elle se fermera d'elle-même une fois choisie.
            if self.entry:HasFocus() then
                -- Le focus est revenu entre-temps : on garde la liste.
            elseif IsValid(self.sugg) and self.sugg:Hovered() and input.IsMouseDown(MOUSE_LEFT) then
                timer.Simple(0.3, function() if IsValid(self) and not self.entry:HasFocus() then self:CloseSuggest() end end)
            else
                self:CloseSuggest()
            end
            if self.OnBlur and not self.entry:HasFocus() then self:OnBlur() end
        end)
    end
    local base = e.OnKeyCodeTyped
    e.OnKeyCodeTyped = function(ent, code)
        local s = self.sugg
        if IsValid(s) and not s.closing then
            if code == KEY_DOWN_ then s:Move(1) return true end
            if code == KEY_UP_ then s:Move(-1) return true end
            if (code == KEY_ENTER or code == KEY_TAB_) and s:PickSelected() then return true end
        end
        -- Tab ou flèche droite (curseur en fin de texte) : prend la fin grisée.
        local ghost = self:Ghost()
        if ghost and (code == KEY_TAB_ or (code == KEY_RIGHT_ and ent:GetCaretPos() >= #ent:GetValue())) then
            self:Accept(ghost)
            return true
        end
        if base then return base(ent, code) end
    end
end

function KEYF:SetMono(b) self.entry:SetFont(b and UI.Font(12, 500, { mono = true }) or UI.Font(13, 500)) return self end
function KEYF:SetPlaceholder(t) self.placeholder = t return self end
function KEYF:SetFill(name) self.fill = name return self end
function KEYF:SetText(t) self.entry:SetText(t or "") return self end
function KEYF:GetText() return self.entry:GetValue() end
function KEYF:Focus() self.entry:RequestFocus() end
function KEYF:HasFocus() return self.entry:HasFocus() end
function KEYF:SetError(b) self.error = b return self end
-- spec : voir UI.KVSuggestions ; used() -> { valeur = true } des clés déjà prises.
function KEYF:SetSuggest(spec, used) self.suggestSpec, self.used = spec, used return self end

function KEYF:Suggest()
    if not self.suggestSpec or not self.entry:HasFocus() then return self:CloseSuggest() end
    self.groups = self.groups or UI.KVSuggestions(self.suggestSpec)
    if #self.groups == 0 then return end
    local root = popupRoot(self)
    if not IsValid(self.sugg) or self.sugg.closing then
        self.sugg = vgui.Create("LimuleUIKVSuggest", root or vgui.GetWorldPanel())
        if not root and self.sugg.SetDrawOnTop then self.sugg:SetDrawOnTop(true) end
        -- Pas de MoveToFront : il peut retirer le focus du champ (et la liste se refermerait aussitôt).
        -- Créée en dernier, elle est déjà au-dessus de ses voisins.
    end
    local s = self.sugg
    local used = self.used and self.used() or {}
    if s:Setup(self, self.groups, used, string.Trim(self.entry:GetValue())) == 0 then return self:CloseSuggest() end
    local w = math.max(self:GetWide(), S(200))
    local h = math.min(s.fullH, S(240))
    local sx, sy = self:LocalToScreen(0, self:GetTall() + S(4))
    local ox, oy = 0, 0
    if root then ox, oy = root:LocalToScreen(0, 0) end
    local limitH = root and root:GetTall() or ScrH()
    local x, y = sx - ox, sy - oy
    if y + h > limitH - S(8) then y = y - h - self:GetTall() - S(8) end
    s:SetPos(x, math.max(y, 0))
    s:SetSize(w, h)
    s:InvalidateLayout(true)
end

-- Valeur complète proposée par l'autocomplétion (elle commence par la saisie), ou nil.
function KEYF:Ghost()
    local s = self.sugg
    if not IsValid(s) or s.closing or not s.completion then return nil end
    local typed = self.entry:GetValue()
    if typed == "" or #s.completion <= #typed then return nil end
    if string.lower(string.sub(s.completion, 1, #typed)) ~= string.lower(typed) then return nil end
    return s.completion
end

-- Prend une valeur (suggestion cliquée ou complétée) : texte, curseur à la fin, changement signalé.
function KEYF:Accept(v)
    local e = self.entry
    e:SetText(v)
    if e.SetCaretPos then e:SetCaretPos(#v) end
    UI.Play(self, "accept", 0.3)
    if self.OnChange then self:OnChange(v) end
    self:CloseSuggest()
end

-- La fin grisée, juste après le texte tapé (fondu à chaque nouvelle proposition), et « Tab » à droite.
function KEYF:PaintGhost(ent)
    local ghost = ent:HasFocus() and self:Ghost()
    if not ghost then self.lastGhost = nil return end
    if ghost ~= self.lastGhost then self.lastGhost = ghost UI.Play(self, "ghost", 0.14) end
    local typed = ent:GetValue()
    if ent.GetCaretPos and ent:GetCaretPos() < #typed then return end
    local font = ent:GetFont()
    surface.SetFont(font)
    local tw = surface.GetTextSize(typed)
    local rest = string.sub(ghost, #typed + 1)
    local t = UI.Progress(self, "ghost")
    local C = UI.Colors
    draw.SimpleText(rest, font, 3 + tw + (1 - t) * S(4), ent:GetTall() / 2, UI.Alpha(C.Text3, 220 * t), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local hint = "Tab"
    local hf = UI.Font(10, 700)
    local hw = UI.TextW(hint, hf) + S(8)
    local hx = ent:GetWide() - hw
    if hx > 3 + tw + UI.TextW(rest, font) + S(6) then
        UI.Box(hx, (ent:GetTall() - S(16)) / 2, hw, S(16), UI.Alpha(C.Surface3, 255 * t), nil, S(4))
        draw.SimpleText(hint, hf, hx + hw / 2, ent:GetTall() / 2, UI.Alpha(C.Text3, 255 * t), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function KEYF:CloseSuggest()
    if IsValid(self.sugg) then self.sugg:Close() end
    self.sugg = nil
end

function KEYF:OnRemove() if IsValid(self.sugg) then self.sugg:Remove() end end

function KEYF:PerformLayout(w, h)
    self.entry:SetPos(S(8), 0)
    self.entry:SetSize(math.max(w - S(14), 0), h)
end

function KEYF:Paint(w, h)
    local C = UI.Colors
    local fill = C[self.fill] or C.Surface1
    local hov = UI.Anim(self, "h", (self:IsHovered() or self.entry:IsHovered()) and 1 or 0, 18)
    local foc = UI.Anim(self, "f", self.entry:HasFocus() and 1 or 0, 18)
    local err = UI.Anim(self, "e", self.error and 1 or 0, 14)
    local border = UI.LerpColor(UI.PC(self, "b"), hov, fill, C.Line2)
    if foc > 0 then border = UI.LerpColor(UI.PC(self, "b2"), foc, border, C.Accent) end
    if err > 0 then border = UI.LerpColor(UI.PC(self, "b3"), err, border, C.Bad) end
    -- Valeur prise d'une suggestion : le fond pulse un instant en vert.
    if UI.Playing(self, "accept") then
        fill = UI.LerpColor(UI.PC(self, "acc"), 0.2 * (1 - UI.Progress(self, "accept")), fill, C.Accent)
    end
    UI.Box(0, 0, w, h, fill, border, S(6))
end

vgui.Register("LimuleUIKVKey", KEYF, "Panel")

-- --- Nombre avec − / + -------------------------------------------------------------
--[[ Le chiffre roule vers le haut ou le bas quand il change ; maintenir − ou + répète en accélérant,
     Maj+clic va de 10 en 10, la molette marche quand le champ a le focus. Arrivé à une borne : le chiffre bute
     (petite secousse) ; une saisie hors bornes est ramenée à la borne et clignote en orange. ]]--
local STEP = {}

function STEP:Init()
    self:SetSize(S(104), S(28))
    self.fill = "Surface1"
    self.value, self.min, self.max = 0, nil, nil
    local e = vgui.Create("DTextEntry", self)
    self.entry = e
    e:SetDrawLanguageID(false)
    e:SetUpdateOnType(true)
    e:SetNumeric(true)
    e:SetFont(UI.Font(12, 500, { mono = true }))
    e.Paint = function(ent)
        if not ent:HasFocus() then return end  -- au repos, c'est STEP qui dessine le chiffre (et l'anime)
        ent:DrawTextEntryText(UI.Colors.Text, UI.Alpha(UI.Colors.Accent, 90), UI.Colors.Text)
    end
    e.OnValueChange = function(_, v)
        local n = tonumber(v)
        if n and n == self:Clamp(n) and n ~= self.value then
            self.value = n
            if self.OnChange then self:OnChange(n) end
        end
    end
    e.OnLoseFocus = function(ent)
        ent:UpdateConvarValue()
        hook.Call("OnTextEntryLoseFocus", nil, ent)
        self:Commit()
    end
    e.OnEnter = function() self:Commit() end
    e.OnMouseWheeled = function(_, d) return self:OnMouseWheeled(d) end
    self.minus = self:MakeButton("minus", -1)
    self.plus = self:MakeButton("plus", 1)
end

function STEP:MakeButton(icon, dir)
    local b = vgui.Create("DButton", self)
    b:SetText("")
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local can = self:CanMove(dir)
        local hov = UI.Anim(s, "h", (s:IsHovered() and can) and 1 or 0, 20)
        local down = UI.Anim(s, "d", s.holding and 1 or 0, 30)
        if hov > 0 then UI.Box(S(2), S(2), w - S(4), h - S(4), UI.Alpha(C.Surface3, 255 * hov), nil, S(5)) end
        local col = can and UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.AccentText) or UI.Alpha(C.Text3, 90)
        UI.DrawIcon(icon, w / 2, h / 2, math.Round(12 - down * 2), col, "bold")
        return true
    end
    b.DoClick = function() end
    b.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s.holding = true
        s.nextAt = RealTime() + 0.38
        s.delay = 0.38
        if s.MouseCapture then s:MouseCapture(true) end
        self:Nudge(dir * (shiftDown() and 10 or 1))
    end
    b.OnMouseReleased = function(s)
        s.holding = false
        if s.MouseCapture then s:MouseCapture(false) end
    end
    b.Think = function(s)
        if not s.holding then return end
        if not input.IsMouseDown(MOUSE_LEFT) then s.holding = false return end
        if RealTime() >= s.nextAt then
            s.delay = math.max(s.delay * 0.72, 0.04)
            s.nextAt = RealTime() + s.delay
            self:Nudge(dir * (shiftDown() and 10 or 1), true)
        end
    end
    b.OnMouseWheeled = function(_, d) return self:OnMouseWheeled(d) end
    return b
end

function STEP:SetMinMax(min, max) self.min, self.max = min, max return self end
function STEP:SetFill(name) self.fill = name return self end
function STEP:Clamp(v)
    v = math.Round(tonumber(v) or 0)
    if self.min then v = math.max(v, self.min) end
    if self.max then v = math.min(v, self.max) end
    return v
end
function STEP:CanMove(dir)
    if dir < 0 then return self.min == nil or self.value > self.min end
    return self.max == nil or self.value < self.max
end
function STEP:SetValue(v)
    self.value = self:Clamp(v)
    self.entry:SetText(tostring(self.value))
    return self
end
function STEP:GetValue() return self.value end

function STEP:Roll(old, dir)
    self.prev, self.rollDir = tostring(old), dir
    UI.Play(self, "roll", 0.16)
end

function STEP:Nudge(delta, repeating)
    local old = self.value
    local v = self:Clamp(old + delta)
    if v == old then
        if not repeating then UI.Sound("refused") UI.Play(self, "bump", 0.28) end
        self.bumpDir = delta > 0 and 1 or -1
        return
    end
    UI.Sound(delta > 0 and "step_up" or "step_down")
    self.value = v
    self.entry:SetText(tostring(v))
    self:Roll(old, delta > 0 and 1 or -1)
    if self.OnChange then self:OnChange(v) end
end

function STEP:Commit()
    local typed = tonumber(self.entry:GetValue())
    local v = self:Clamp(typed or self.value)
    if typed and v ~= math.Round(typed) then
        UI.Play(self, "warn", 0.9)  -- ramené à la borne : le chiffre passe à l'orange puis revient
        UI.Sound("refused")
    end
    local old = self.value
    self.value = v
    self.entry:SetText(tostring(v))
    if v ~= old then
        self:Roll(old, v > old and 1 or -1)
        if self.OnChange then self:OnChange(v) end
    end
end

function STEP:OnMouseWheeled(d)
    if not self.entry:HasFocus() then return false end
    self:Nudge(d > 0 and 1 or -1)
    return true
end

function STEP:PerformLayout(w, h)
    local bw = S(26)
    self.minus:SetPos(0, 0)
    self.minus:SetSize(bw, h)
    self.plus:SetPos(w - bw, 0)
    self.plus:SetSize(bw, h)
    self.entry:SetPos(bw + S(2), 0)
    self.entry:SetSize(math.max(w - bw * 2 - S(4), 0), h)
end

function STEP:Paint(w, h)
    local C = UI.Colors
    local fill = C[self.fill] or C.Surface1
    local over = self:IsHovered() or self.entry:IsHovered() or self.minus:IsHovered() or self.plus:IsHovered()
    local hov = UI.Anim(self, "h", over and 1 or 0, 18)
    local foc = UI.Anim(self, "f", self.entry:HasFocus() and 1 or 0, 18)
    local border = UI.LerpColor(UI.PC(self, "b"), hov, fill, C.Line2)
    if foc > 0 then border = UI.LerpColor(UI.PC(self, "b2"), foc, border, C.Accent) end
    UI.Box(0, 0, w, h, fill, border, S(6))
    if self.entry:HasFocus() then return end
    -- Chiffre dessiné ici : roulement, butée et clignotement.
    local font = UI.Font(12, 500, { mono = true })
    local cx, cy = w / 2, h / 2
    local col = C.Text
    if UI.Playing(self, "warn") then
        local t = UI.Progress(self, "warn", UI.Ease.linear)
        col = UI.LerpColor(UI.PC(self, "warn"), math.min(t * 1.6, 1), C.Warn, C.Text)
    end
    if UI.Playing(self, "bump") then
        local t = UI.Progress(self, "bump", UI.Ease.linear)
        cx = cx + math.sin(t * math.pi * 3) * (1 - t) * S(3) * (self.bumpDir or 1)
    end
    if UI.Playing(self, "roll") and self.prev then
        local t = UI.Progress(self, "roll")
        local d = S(12) * (self.rollDir or 1)
        draw.SimpleText(self.prev, font, cx, cy + d * t, UI.Alpha(col, 255 * (1 - t)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(tostring(self.value), font, cx, cy - d * (1 - t), UI.Alpha(col, 255 * t), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(tostring(self.value), font, cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LimuleUIKVNumber", STEP, "Panel")

-- --- Éditeur ------------------------------------------------------------------------

local KV = {}

function KV:Init()
    self:SetSize(S(340), S(64))
    self.limuleFill = true
    self.kind = "num"
    self.opts = {}
    self.pairs = {}   -- { { k, v }, ... } pour garder l'ordre pendant l'édition
    self.rows = {}    -- un panneau par ligne, dans l'ordre affiché ; une ligne qui part y reste (dying) le temps de se replier
    self.openKeys = {}
    self.animUntil = 0
    self.add = addButton(self, function() return self:AddPair() end)
    self.add.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        local col = UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.AccentText)
        local font = UI.Font(12, 600)
        local dx = 0
        if UI.Playing(s, "no") then
            local t = UI.Progress(s, "no", UI.Ease.linear)
            dx = math.sin(t * math.pi * 4) * (1 - t) * S(4)
        end
        local ix = self:Pad() + S(6) + dx
        local ang = 90 * UI.Progress(s, "spin")  -- le + tourne d'un quart à chaque ajout
        UI.DrawIconRotated(s, "plus", ix, h / 2, 13, col, "bold", ang)
        draw.SimpleText(s.label or UI.T("config.add_row"), font, ix + S(12), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
end

function KV:Pad() return self.opts.nested and S(6) or S(10) end

function KV:SetKind(kind, opts)
    self.kind, self.opts = kind, opts or {}
    self.add.label = kind == "level" and UI.T("config.kv_add_key") or (self.opts.nested and UI.T("config.kv_add_class") or nil)
    return self
end

function KV:EmptyValue()
    if self.kind == "num" then return self:Clamp(0) end
    return {}
end

function KV:Clamp(v)
    v = math.Round(tonumber(v) or 0)
    if self.opts.min then v = math.max(v, self.opts.min) end
    if self.opts.max then v = math.min(v, self.opts.max) end
    return v
end

function KV:Animate(t) self.animUntil = math.max(self.animUntil, RealTime() + (t or 0.45)) end

function KV:SetValue(tbl)
    for _, r in ipairs(self.rows) do r:Remove() end
    self.rows, self.pairs = {}, {}
    for _, k in ipairs(Limule.Table.SortedKeys(istable(tbl) and tbl or {})) do
        local v = tbl[k]
        self.pairs[#self.pairs + 1] = { k = tostring(k), v = istable(v) and table.Copy(v) or v }
    end
    for i, p in ipairs(self.pairs) do self.rows[i] = self:MakeRow(p) end
    self:Validate(true)
    self:InvalidateLayout(true)
    return self
end

-- Première clé gagne : une clé en double plus bas est signalée et pas gardée.
function KV:GetValue()
    local out = {}
    for _, p in ipairs(self.pairs) do
        local k = string.Trim(p.k)
        if k ~= "" and out[k] == nil then out[k] = istable(p.v) and table.Copy(p.v) or p.v end
    end
    return out
end

function KV:Changed()
    self:Validate()
    if self.OnChange then self:OnChange(self:GetValue()) end
end

-- Message d'erreur pour la config (Enregistrer refusé), nil si tout va bien.
function KV:LocalError()
    for _, r in ipairs(self.rows) do
        if not r.dying and r.err and r.err.kind == "dup" then return UI.T("config.kv_fix_dup") end
        if IsValid(r.val) and r.val.LocalError and r.val:LocalError() then return UI.T("config.kv_fix_dup") end
    end
end

function KV:UsedKeys()
    local used = {}
    for _, p in ipairs(self.pairs) do used[string.Trim(p.k)] = true end
    return used
end

-- Doublons et clés vides : message sous la ligne ; une nouvelle erreur de doublon fait trembler la clé.
function KV:Validate(silent)
    local seen = {}
    for _, row in ipairs(self.rows) do
      if not row.dying then
        local k = string.Trim(row.pair.k)
        local err
        if k == "" then
            if row.touched then err = { kind = "empty", text = UI.T("config.kv_empty_key") } end
        elseif seen[k] then
            err = { kind = "dup", text = UI.T("config.kv_dup", { key = k }) }
        else
            seen[k] = true
        end
        local before = row.err and row.err.text
        if (err and err.text) ~= before then
            if err and err.kind == "dup" and not silent then
                UI.Play(row, "shake", 0.32)
                UI.Sound("refused")
            end
            row.err = err
            if err then row.errShown = err end
            if IsValid(row.key) then row.key:SetError(err ~= nil and err.kind == "dup") end
            self:Animate()
        end
      end
    end
end

function KV:AddPair()
    if self.opts.maxItems and #self.pairs >= self.opts.maxItems then
        UI.Play(self.add, "no", 0.35)
        return false
    end
    local p = { k = "", v = self:EmptyValue() }
    self.pairs[#self.pairs + 1] = p
    if self.kind == "level" then self.openKeys[p] = true end
    local row = self:MakeRow(p)
    self.rows[#self.rows + 1] = row
    UI.Play(row, "in", 0.24)
    UI.Play(self.add, "spin", 0.3)
    self:Animate()
    self:InvalidateLayout(true)
    UI.Bubble(self)
    timer.Simple(0, function() if IsValid(row) and IsValid(row.key) then row.key:Focus() end end)
end

function KV:RemoveRow(row)
    if row.dying then return end
    for i, p in ipairs(self.pairs) do
        if p == row.pair then table.remove(self.pairs, i) break end
    end
    row.dying = true
    if IsValid(row.key) then row.key:CloseSuggest() end
    row:SetMouseInputEnabled(false)
    UI.Play(row, "out", 0.2)
    self:Animate()
    self:Changed()
end

-- Résumé d'une carte de levelmap : « 3 classes · niv. max 8 ».
local function levelSummary(v)
    local n, top = 0, nil
    for _, lvl in pairs(istable(v) and v or {}) do
        n = n + 1
        if isnumber(lvl) and (not top or lvl > top) then top = lvl end
    end
    if n == 0 then return UI.T("config.kv_none") end
    return UI.Plural("config.kv_classes", n) .. " · " .. UI.T("config.kv_max", { n = top or 0 })
end

function KV:MakeRow(p)
    local row = vgui.Create("Panel", self)
    row.pair = p
    local nested = self.opts.nested
    row.key = vgui.Create("LimuleUIKVKey", row)
    row.key:SetText(p.k)
    row.key:SetMono(nested or false)
    row.key:SetPlaceholder(Limule.Text(self.opts.keyName) or UI.T("config.key"))
    if nested then row.key:SetFill("Surface2") end
    local spec = self.opts.suggest
    if spec == nil then spec = nested and "weapons" or { "groups", "jobs" } end
    row.key:SetSuggest(spec, function() return self:UsedKeys() end)
    row.key.OnChange = function(_, v)
        p.k = v
        self:Changed()
    end
    row.key.OnBlur = function()
        if not row.dying then row.touched = true self:Validate() end
    end

    if self.kind == "num" then
        row.val = vgui.Create("LimuleUIKVNumber", row)
        row.val:SetMinMax(self.opts.min, self.opts.max)
        row.val:SetValue(p.v)
        if nested then row.val:SetFill("Surface2") end
        row.val.OnChange = function(_, v) p.v = v self:Changed() end
    elseif self.kind == "list" then
        row.val = vgui.Create("LimuleUIChips", row)
        row.val:SetFlat(true, 4)
        row.val:SetValue(istable(p.v) and p.v or {})
        row.val.OnChange = function(_, list) p.v = list self:Changed() end
    else
        -- Carte : en-tête (flèche, clé, résumé, corbeille) puis un éditeur classe -> niveau dépliable.
        row.isCard = true
        row.caret = vgui.Create("DButton", row)
        row.caret:SetText("")
        row.caret.Paint = function(s, w, h)
            local C = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            local open = UI.Anim(row, "open", self.openKeys[p] and 1 or 0, 16)
            UI.DrawIconRotated(s, "caret-right", w / 2, h / 2, 12, UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.Text), "bold", 90 * open)
            return true
        end
        row.caret.DoClick = function() self:ToggleCard(row) end
        row.summary = levelSummary(p.v)
        row.val = vgui.Create("LimuleUIKVEditor", row)
        row.val:SetKind("num", { min = self.opts.levelMin, max = self.opts.levelMax, nested = true,
            suggest = self.opts.levelSuggest, keyName = self.opts.levelName or UI.T("config.kv_class") })
        row.val:SetValue(istable(p.v) and p.v or {})
        row.val.OnChange = function(_, t)
            p.v = t
            row.summary = levelSummary(t)
            self:Changed()
        end
        row.OnMousePressed = function(_, code) if code == MOUSE_LEFT then self:ToggleCard(row) end end
    end
    row.trash = trashButton(row, function() self:RemoveRow(row) end)
    row.trash:SetSize(S(24), S(24))
    row.Paint = function(s, w, h)
        local C = UI.Colors
        if s.isCard then UI.Box(0, 0, w, h, C.Surface1, nil, S(7)) end
        -- Résumé de la carte, qui s'efface quand elle s'ouvre.
        if s.isCard and s.summary then
            local open = UI.Anim(s, "open", self.openKeys[p] and 1 or 0, 16)
            local sx = w - S(8) - S(24) - S(6)
            draw.SimpleText(s.summary, UI.Font(11, 500), sx, S(19), UI.Alpha(C.Text3, 255 * (1 - open * 0.55)), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        -- Message sous la ligne : glisse et apparaît.
        local m = UI.Anim(s, "msg", s.err and 1 or 0, 16)
        if m > 0.01 and s.errShown then
            local col = s.errShown.kind == "dup" and C.Bad or C.Warn
            local y = (s.msgY or 0) + (1 - m) * -S(4)
            local x = s.isCard and S(36) or self:Pad() + S(2)
            UI.DrawIcon("warning-circle", x + S(6), y + S(7), 12, UI.Alpha(col, 255 * m))
            draw.SimpleText(s.errShown.text, UI.Font(11, 600), x + S(16), y + S(7), UI.Alpha(col, 255 * m), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    return row
end

function KV:ToggleCard(row)
    local p = row.pair
    self.openKeys[p] = not self.openKeys[p] or nil
    UI.Sound(self.openKeys[p] and "expand" or "collapse")
    self:Animate(0.5)
end

-- Place le contenu d'une ligne pour la largeur w ; renvoie sa hauteur dépliée.
function KV:LayoutRow(row, w)
    local pad, gap, trashW = self:Pad(), S(8), S(24)
    local fh = S(28)
    if row.isCard then
        local headH = S(38)
        row.caret:SetPos(S(4), S(8))
        row.caret:SetSize(S(22), S(22))
        local sumW = UI.TextW(row.summary or "", UI.Font(11, 500)) + S(10)
        row.key:SetPos(S(30), S(5))
        row.key:SetSize(math.max(w - S(30) - sumW - trashW - S(14), S(60)), fh)
        row.trash:SetPos(w - S(8) - trashW, S(7))
        local msgH = row.errShown and S(16) * UI.Anim(row, "msg", row.err and 1 or 0, 16) or 0
        row.msgY = headH - S(2)
        local y = headH + msgH
        row.val:SetPos(S(30), y)
        row.val:SetWide(w - S(30) - S(6))
        row.val:InvalidateLayout(true)
        local open = UI.Anim(row, "open", self.openKeys[row.pair] and 1 or 0, 16)
        row.val:SetAlpha(255 * open)
        row.val:SetVisible(open > 0.01)
        return y + (row.val:GetTall() + S(4)) * open
    end
    local valW
    if self.kind == "num" then
        valW = S(self.opts.nested and 96 or 104)
    else
        valW = math.floor((w - pad * 2 - trashW - gap * 2) * 0.6)
    end
    local keyW = w - pad * 2 - trashW - gap * 2 - valW
    local shake = 0
    if UI.Playing(row, "shake") then
        local t = UI.Progress(row, "shake", UI.Ease.linear)
        shake = math.Round(math.sin(t * math.pi * 5) * (1 - t) * S(4))
    end
    row.key:SetPos(pad + shake, S(3))
    row.key:SetSize(keyW, fh)
    row.val:SetPos(pad + keyW + gap, S(3))
    row.val:SetWide(valW)
    if self.kind == "num" then row.val:SetTall(fh) else row.val:InvalidateLayout(true) end
    row.trash:SetPos(w - pad - trashW, S(3) + math.Round((fh - S(24)) / 2))
    local h = math.max(S(34), row.val:GetTall() + S(6))
    row.msgY = h - S(3)
    local m = row.errShown and UI.Anim(row, "msg", row.err and 1 or 0, 16) or 0
    return h + S(16) * m
end

function KV:PerformLayout(w)
    local pad = self:Pad()
    local nested = self.opts.nested
    local y = nested and 0 or S(4)
    local headT = UI.Anim(self, "head", (#self.pairs > 0 and self.kind ~= "level" and not nested) and 1 or 0, 16)
    self.headH = math.Round(S(24) * headT)
    y = y + self.headH
    local emptyT = UI.Anim(self, "empty", #self.pairs == 0 and 1 or 0, 16)
    self.emptyY = y
    y = y + math.Round(S(30) * emptyT)

    -- Les lignes repliées jusqu'au bout disparaissent.
    for i = #self.rows, 1, -1 do
        local r = self.rows[i]
        if r.dying and not UI.Playing(r, "out") then
            r:Remove()
            table.remove(self.rows, i)
        end
    end
    local cardGap = self.kind == "level" and S(6) or 0
    for _, row in ipairs(self.rows) do
        row:SetWide(row.isCard and (w - pad * 2) or w)
        local fh = self:LayoutRow(row, row:GetWide())
        local f = 1
        if row.dying then f = 1 - UI.Progress(row, "out")
        elseif UI.Playing(row, "in") then f = UI.Progress(row, "in") end
        local h = math.Round((fh + cardGap) * f)
        local slide = math.Round((1 - f) * (row.dying and S(10) or -S(10)))
        row:SetPos(row.isCard and (pad + slide) or slide, y)
        row:SetTall(math.max(h - cardGap, 0))
        row:SetAlpha(255 * f)
        y = y + h
    end

    self.add:SetPos(0, y)
    self.add:SetWide(w)
    self.add:SetTall(S(nested and 28 or 30))
    local total = y + self.add:GetTall() + (nested and 0 or S(6))
    if self:GetTall() ~= total then
        self:SetTall(total)
        UI.Bubble(self)
    end
end

function KV:Think()
    local busy = RealTime() < self.animUntil
    if not busy then
        for _, r in ipairs(self.rows) do
            if r.dying or UI.Playing(r, "in") or UI.Playing(r, "shake") then busy = true break end
        end
    end
    if busy then self:InvalidateLayout() end
end

function KV:Paint(w, h)
    local C = UI.Colors
    if not self.opts.nested then UI.Box(0, 0, w, h, C.Surface2) end
    local pad = self:Pad()
    if (self.headH or 0) > 0 and self.kind ~= "level" then
        local a = 255 * math.min(self.headH / S(24), 1)
        local font = UI.Font(10, 700)
        local vx = pad
        for _, r in ipairs(self.rows) do
            if IsValid(r.val) then vx = r.val:GetPos() break end
        end
        local cy = S(4) + self.headH / 2 + S(2)
        local keyName = Limule.Text(self.opts.keyName) or UI.T("config.key")
        local valName = Limule.Text(self.opts.valueName) or UI.T(self.kind == "list" and "config.kv_words" or "config.value")
        draw.SimpleText(Limule.String.Upper(keyName), font, pad + S(2), cy, UI.Alpha(C.Text3, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(Limule.String.Upper(valName), font, vx + S(2), cy, UI.Alpha(C.Text3, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local e = UI.Anim(self, "empty", #self.pairs == 0 and 1 or 0, 16)
    if e > 0.01 then
        local text = UI.T(self.opts.nested and "config.kv_empty_nested" or ("config.kv_empty_" .. self.kind))
        UI.TextMidFit(self, text, UI.Font(12, 500), pad + S(2), (self.emptyY or 0) + S(15), w - pad * 2, UI.Alpha(C.Text3, 255 * e))
    end
end

vgui.Register("LimuleUIKVEditor", KV, "Panel")

-- === Liste de mots (type strlist) =============================================
--[[ Même style que l'éditeur clés/valeurs : fond sans bord, mots en pastilles qui arrivent et repartent en douceur,
     champ d'ajout sans bord au repos (LimuleUIKVKey : suggestions et autocomplétion avec suggest = ... comme map),
     + qui tourne à chaque ajout. Un mot déjà là est refusé : sa pastille clignote et le champ tremble.
     Au-delà de FOLD mots : les premiers puis « +N », qui déplie ; « Réduire » replie.
     Champs : itemMax (longueur d'un mot), maxItems, suggest. ]]--

local WORDS = {}
local FOLD = 12

function WORDS:Init()
    self:SetSize(S(340), S(64))
    self.limuleFill = true
    self.items, self.chips = {}, {}
    self.animUntil = 0
    local key = vgui.Create("LimuleUIKVKey", self)
    self.key = key
    key:SetPlaceholder(UI.T("config.words_add"))
    key:SetSuggest(nil, function()
        local used = {}
        for _, v in ipairs(self.items) do used[v] = true end
        return used
    end)
    key.OnChange = function(_, v) self.typed = v end
    key.entry.OnEnter = function() self:AddTyped() end
    -- Retour arrière dans un champ vide : retire le dernier mot.
    key.entry.OnKeyCode = function(ent, code)
        if code == KEY_BACKSPACE and ent:GetValue() == "" and #self.items > 0 then self:RemoveAt(#self.items) end
    end
    self.add = vgui.Create("DButton", self)
    self.add:SetText("")
    self.add.Paint = function(s, w, h)
        local C = UI.Colors
        local full = self.maxItems and #self.items >= self.maxItems
        local hov = UI.Anim(s, "h", (s:IsHovered() and not full) and 1 or 0, 20)
        if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * hov), nil, S(6)) end
        local dx = 0
        if UI.Playing(s, "no") then
            local t = UI.Progress(s, "no", UI.Ease.linear)
            dx = math.sin(t * math.pi * 4) * (1 - t) * S(3)
        end
        local col = full and C.Text3 or UI.LerpColor(UI.PC(s, "c"), hov, C.Text2, C.AccentText)
        UI.DrawIconRotated(s, "plus", w / 2 + dx, h / 2, 13, col, "bold", 90 * UI.Progress(s, "spin"))
        return true
    end
    self.add.DoClick = function() self:AddTyped(true) end
end

function WORDS:SetSuggest(spec) self.key:SetSuggest(spec, self.key.used) return self end
function WORDS:SetValue(list)
    self.items = {}
    for _, v in ipairs(istable(list) and list or {}) do self.items[#self.items + 1] = tostring(v) end
    self.unfolded = nil
    self:Rebuild()
    return self
end
function WORDS:GetValue()
    local out = {}
    for i, v in ipairs(self.items) do out[i] = v end
    return out
end
function WORDS:Changed() if self.OnChange then self:OnChange(self:GetValue()) end end
function WORDS:Animate(t) self.animUntil = math.max(self.animUntil, RealTime() + (t or 0.45)) end
function WORDS:Folded() return not self.unfolded and #self.items > FOLD end

function WORDS:Refuse()
    UI.Sound("refused")
    UI.Play(self.key, "shake", 0.32)
    self:Animate(0.4)
end

-- Ajoute le mot tapé (Entrée ou +) ; vide, le + ne fait rien d'autre que donner le focus.
function WORDS:AddTyped(fromButton)
    local v = Limule.String.Sanitize(string.Trim(self.key:GetText()), { max = self.itemMax or 255 })
    if v == "" then
        if fromButton then self.key:Focus() end
        return
    end
    if self.maxItems and #self.items >= self.maxItems then
        UI.Play(self.add, "no", 0.35)
        return self:Refuse()
    end
    for i, w in ipairs(self.items) do
        if string.lower(w) == string.lower(v) then
            self.dup = { text = UI.T("config.words_dup", { word = w }), at = RealTime() }
            -- La pastille du mot déjà là clignote (dépliée si elle était cachée).
            if self:Folded() and i >= FOLD then self.unfolded = true self:Rebuild() end
            if IsValid(self.chips[i]) then UI.Play(self.chips[i], "flash", 0.7) end
            return self:Refuse()
        end
    end
    self.dup = nil
    self.items[#self.items + 1] = v
    UI.Sound("add")
    UI.Play(self.add, "spin", 0.3)
    self.key:SetText("")
    self.key:CloseSuggest()
    self:Rebuild(#self.items)
    self:Changed()
    timer.Simple(0, function() if IsValid(self) then self.key:Focus() end end)
end

function WORDS:RemoveAt(i)
    local c = self.chips[i]
    table.remove(self.items, i)
    UI.Sound("remove")
    self.dup = nil
    if IsValid(c) then
        -- La pastille se replie sur place pendant que les autres se resserrent.
        table.remove(self.chips, i)
        c.dying = true
        c:SetMouseInputEnabled(false)
        UI.Play(c, "out", 0.18)
        self.ghosts = self.ghosts or {}
        self.ghosts[#self.ghosts + 1] = c
    end
    self:Rebuild(nil, nil, true)
    self:Changed()
end

-- fresh : le mot qui vient d'arriver ; stagger : dépliage en cascade à partir de ce mot ; keep : ne pas recréer les
-- pastilles (après un retrait, pour que les autres glissent au lieu de réapparaître).
function WORDS:Rebuild(fresh, stagger, keep)
    if not keep then
        for _, c in ipairs(self.chips) do c:Remove() end
        self.chips = {}
    end
    if IsValid(self.more) then self.more:Remove() end
    local font = UI.Font(12, 500)
    local folded = self:Folded()
    local old = {}
    for i, c in ipairs(self.chips) do old[i] = c end
    self.chips = {}
    for i, text in ipairs(self.items) do
        local hidden = folded and i >= FOLD
        local c = old[i]
        if hidden then
            if IsValid(c) then c:Remove() end
        else
            if not IsValid(c) then
                c = vgui.Create("Panel", self)
                c:SetSize(UI.TextW(text, font) + S(32), S(24))
                if i == fresh then UI.Play(c, "in", 0.2) end
                if stagger and i >= stagger then UI.Play(c, "in", 0.18, (i - stagger) * 0.025) end
                c.Paint = function(s, w, h)
                    local C = UI.Colors
                    local t = s.dying and (1 - UI.Progress(s, "out")) or UI.Progress(s, "in")
                    s:SetAlpha(255 * t)
                    local over = s:IsHovered() or s:IsChildHovered()
                    local hov = UI.Anim(s, "h", over and 1 or 0, 18)
                    local bg = UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface3, C.Line)
                    if UI.Playing(s, "flash") then
                        local k = math.abs(math.sin(UI.Progress(s, "flash", UI.Ease.linear) * math.pi * 3))
                        bg = UI.LerpColor(UI.PC(s, "fl"), k * 0.6, bg, C.Warn)
                    end
                    UI.Box(0, 0, w, h, bg, nil, S(12))
                    UI.TextMid(s.text, font, S(10), h / 2, C.Text)
                end
                local del = vgui.Create("LimuleUIIconButton", c)
                del:SetIcon("x", 12)
                del:SetSize(S(18), S(18))
                del.noBg = true
                del.noClickSound = true
                del:SetColors(UI.Colors.Text3, UI.Colors.Bad)
                c.del = del -- pas c.x : x et y d'un panneau sont sa position dans GMod
            end
            c.text = text
            c.del:SetPos(c:GetWide() - S(21), S(3))
            c.del.DoClick = function()
                for k, cc in ipairs(self.chips) do if cc == c then return self:RemoveAt(k) end end
            end
            self.chips[i] = c
        end
    end
    if folded then
        local n = #self.items - FOLD + 1
        local m = vgui.Create("DButton", self)
        self.more = m
        m:SetText("")
        m.label = "+" .. n
        m:SetSize(UI.TextW(m.label, UI.Font(12, 700)) + S(18), S(24))
        m:SetTooltip(table.concat(self.items, ", ", FOLD))
        UI.Play(m, "in", 0.18)
        m.Paint = function(s, w, h)
            local C = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            s:SetAlpha(255 * UI.Progress(s, "in"))
            UI.Box(0, 0, w, h, UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface3, C.Line), nil, S(12))
            draw.SimpleText(s.label, UI.Font(12, 700), w / 2, h / 2, C.AccentText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        m.DoClick = function()
            UI.Sound("expand")
            self.unfolded = true
            self:Rebuild(nil, FOLD)
        end
    elseif self.unfolded and #self.items > FOLD then
        local m = vgui.Create("DButton", self)
        self.more = m
        m:SetText("")
        m.label = UI.T("config.words_fold")
        m:SetSize(UI.TextW(m.label, UI.Font(11, 600)) + S(16), S(24))
        m.Paint = function(s, w, h)
            local C = UI.Colors
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            draw.SimpleText(s.label, UI.Font(11, 600), w / 2, h / 2, UI.LerpColor(UI.PC(s, "c"), hov, C.Text3, C.AccentText), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        m.DoClick = function()
            UI.Sound("collapse")
            self.unfolded = nil
            self:Rebuild()
        end
    end
    self:Animate()
    self:InvalidateLayout(true)
end

function WORDS:PerformLayout(w)
    local pad, gap, lineH = S(10), S(6), S(24)
    local y = S(8)
    -- Mots : rangés en lignes ; chaque pastille glisse vers sa place.
    local x = pad
    local list = {}
    for _, c in ipairs(self.chips) do list[#list + 1] = c end
    if IsValid(self.more) then list[#list + 1] = self.more end
    local any = #list > 0
    for _, c in ipairs(list) do
        if x + c:GetWide() > w - pad and x > pad then x, y = pad, y + lineH + gap end
        c:SetPos(math.Round(UI.Anim(c, "px", x, 18)), math.Round(UI.Anim(c, "py", y, 18)))
        x = x + c:GetWide() + gap
    end
    -- Pastilles qui partent : se rétrécissent sur place.
    for i = #(self.ghosts or {}), 1, -1 do
        local g = self.ghosts[i]
        if not IsValid(g) or not UI.Playing(g, "out") then
            if IsValid(g) then g:Remove() end
            table.remove(self.ghosts, i)
        end
    end
    local emptyT = UI.Anim(self, "empty", #self.items == 0 and 1 or 0, 16)
    self.emptyT = emptyT
    if any then y = y + lineH + S(8) else y = S(8) + math.Round(S(26) * emptyT) end

    -- Message (mot en double) sous les mots.
    local m = UI.Anim(self, "msg", self.dup and 1 or 0, 16)
    self.msgY = y
    y = y + math.Round(S(18) * m)

    -- Champ d'ajout + bouton.
    local shake = 0
    if UI.Playing(self.key, "shake") then
        local t = UI.Progress(self.key, "shake", UI.Ease.linear)
        shake = math.Round(math.sin(t * math.pi * 5) * (1 - t) * S(4))
    end
    local addW = S(28)
    -- Compteur « n / max » entre le champ et le +.
    self.countText = self.maxItems and (#self.items .. " / " .. self.maxItems) or nil
    local countW = self.countText and (UI.TextW(self.countText, UI.Font(10, 700, { mono = true })) + S(10)) or 0
    self.countX, self.countY = w - pad - addW - S(6), y + S(14)
    self.key:SetPos(pad + shake, y)
    self.key:SetSize(w - pad * 2 - addW - S(6) - countW, S(28))
    self.add:SetPos(w - pad - addW, y)
    self.add:SetSize(addW, S(28))
    local total = y + S(28) + S(10)
    local h = math.Round(UI.Anim(self, "hh", total, 16))
    if math.abs(h - total) < 1 then h = total end
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end
end

function WORDS:Think()
    local busy = RealTime() < self.animUntil or (self.ghosts and #self.ghosts > 0)
    -- Le message de doublon s'efface après 3 s.
    if self.dup and RealTime() - self.dup.at > 3 then self.dup = nil busy = true end
    if busy then self:InvalidateLayout() end
end

function WORDS:Paint(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface2)
    local e = self.emptyT or 0
    if e > 0.01 then
        UI.TextMidFit(self, UI.T("config.words_empty"), UI.Font(12, 500), S(12), S(8) + S(13), w - S(70), UI.Alpha(C.Text3, 255 * e))
    end
    if self.countText then
        local full = #self.items >= self.maxItems
        draw.SimpleText(self.countText, UI.Font(10, 700, { mono = true }), self.countX, self.countY, full and C.Warn or C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local m = UI.Anim(self, "msg", self.dup and 1 or 0, 16)
    if m > 0.01 and (self.dup or self.lastDup) then
        self.lastDup = self.dup and self.dup.text or self.lastDup
        local y = (self.msgY or 0) + (1 - m) * -S(4)
        local col = UI.Alpha(C.Warn, 255 * m)
        UI.DrawIcon("warning-circle", S(16), y + S(7), 12, col)
        draw.SimpleText(self.lastDup, UI.Font(11, 600), S(26), y + S(7), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LimuleUIWordList", WORDS, "Panel")

