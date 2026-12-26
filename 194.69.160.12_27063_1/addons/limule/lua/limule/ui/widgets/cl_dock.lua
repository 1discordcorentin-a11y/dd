-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_dock.lua
--[[ Barre du bas d'un menu plein écran (LimuleUIDock) : Retour à gauche, onglets au centre (l'actif souligné de
     l'accent, le trait glisse d'un onglet à l'autre), rappel des touches à droite. Pas de fond ni de séparateur :
     le menu pose son propre fondu sombre en bas de l'écran. Faite pour le menu F4 (maquette du 08/11, barre 2).
       local dock = vgui.Create("LimuleUIDock", frame)     -- collée en bas, toute la largeur
       dock:AddTab("sides", "Camps", "flag")
       dock:AddTab("staff", "Staff", "shield-star", { badge = "STAFF" })
       dock:SetActive("sides")
       dock:SetBack(function() ... end)                   -- nil : pas de bouton Retour
       dock:SetKeys({ "esc", "F4" })                       -- « Échap ou F4 pour fermer » ; {} : rien à droite
       dock:SetClose(function() frame:Remove() end)       -- le rappel des touches devient cliquable (ferme)
       dock:SetTabsVisible(false)                          -- onglets masqués en glissant (écran d'un régiment)
       dock.OnTab = function(self, id) end                 -- clic sur un onglet (pas sur l'onglet déjà actif) ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

local DOCK = {}

function DOCK:Init()
    self.tabs, self.byId, self.keys = {}, {}, {}
    self.tabsShown = true
    self:Dock(BOTTOM)
    self:SetTall(S(120))
    self:SetMouseInputEnabled(true)

    local back = vgui.Create("DButton", self)
    back:SetText("")
    back:SetVisible(false)
    back.Paint = function(b, w, h)
        local C = UI.Colors
        local hov = UI.Anim(b, "h", b:IsHovered() and 1 or 0, 18)
        local col = UI.LerpColor(UI.PC(b, "fg"), hov, C.Text2, C.Text)
        UI.DrawIcon("arrow-left", S(10) + S(17) / 2, h / 2, 17, col)
        UI.TextMid(UI.T("dock.back"), UI.Font(14, 600), S(10) + S(17) + S(8), h / 2, col)
        return true
    end
    back.DoClick = function()
        UI.Sound("page")
        if self.onBack then self.onBack() end
    end
    self.back = back

    -- Rappel des touches, à droite : cliquable si SetClose a donné de quoi fermer.
    local keys = vgui.Create("DButton", self)
    keys:SetText("")
    keys:SetVisible(false)
    keys.Paint = function(b, w, h)
        local hov = UI.Anim(b, "h", (b:IsHovered() and self.onClose) and 1 or 0, 18)
        self:PaintKeys(S(8), h / 2, UI.Mix(UI.Colors.Text3, UI.Colors.Text, hov), hov)
        return true
    end
    keys.DoClick = function()
        if not self.onClose then return end
        UI.Sound("click")
        self.onClose()
    end
    self.keysBtn = keys
end

-- Fermer en cliquant sur « Échap ou F4 pour fermer » ; nil : le rappel n'est plus cliquable.
function DOCK:SetClose(fn)
    self.onClose = fn
    self.keysBtn:SetCursor(fn and "hand" or "arrow")
    return self
end

function DOCK:SetBack(fn)
    self.onBack = fn
    self.back:SetVisible(fn ~= nil)
    self:InvalidateLayout()
    return self
end

-- Touches rappelées à droite. "esc" est traduit (Échap, Esc...), le reste est écrit tel quel.
function DOCK:SetKeys(list) self.keys = list or {} self:InvalidateLayout() return self end

local function tabWidth(t)
    local w = S(18) + S(18) + S(9) + UI.TextW(t.label, UI.Font(15, 600)) + S(18)
    if t.badge then w = w + S(8) + UI.TextW(t.badge, UI.Font(9, 800)) + S(10) end
    return w
end

function DOCK:AddTab(id, label, icon, opts)
    opts = opts or {}
    local t = { id = id, label = tostring(label or id), icon = icon, badge = opts.badge }
    local b = vgui.Create("DButton", self)
    b:SetText("")
    b.tab = t
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local on = self.active == id
        local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
        local col = UI.LerpColor(UI.PC(s, "fg"), on and 1 or hov, C.Text2, C.Text)
        local x = S(18)
        if t.icon then
            UI.DrawIcon(t.icon, x + S(18) / 2, h / 2, 18, col, on and "fill" or nil)
            x = x + S(18) + S(9)
        end
        local font = UI.Font(15, 600)
        UI.TextMid(t.label, font, x, h / 2, col)
        if t.badge then
            local bf = UI.Font(9, 800)
            local bx = x + UI.TextW(t.label, font) + S(8)
            local bw, bh = UI.TextW(t.badge, bf) + S(10), S(16)
            UI.Box(bx, (h - bh) / 2, bw, bh, C.Surface3, nil, S(4))
            UI.TextMid(t.badge, bf, bx + bw / 2, h / 2, C.Text2, TEXT_ALIGN_CENTER)
        end
        return true
    end
    b.DoClick = function()
        if self.active == id then return end
        UI.Sound("tab")
        self:SetActive(id)
        if self.OnTab then self:OnTab(id) end
    end
    t.button = b
    self.tabs[#self.tabs + 1] = t
    self.byId[id] = t
    self:InvalidateLayout()
    return b
end

function DOCK:ClearTabs()
    for _, t in ipairs(self.tabs) do if IsValid(t.button) then t.button:Remove() end end
    self.tabs, self.byId = {}, {}
    self:InvalidateLayout()
    return self
end

-- animate = false : le trait saute directement sous l'onglet (ouverture du menu).
function DOCK:SetActive(id, animate)
    self.active = id
    if animate == false then self.snap = true end
    return self
end
function DOCK:GetActive() return self.active end

function DOCK:SetTabsVisible(b)
    self.tabsShown = b and true or false
    for _, t in ipairs(self.tabs) do t.button:SetMouseInputEnabled(self.tabsShown) end
    return self
end

-- Touche : petite boîte Surface3, texte du thème, ombre d'un pixel en bas.
local function drawKey(text, x, cy, hov)
    local C = UI.Colors
    local font = UI.Font(11, 700)
    local w = math.max(S(22), UI.TextW(text, font) + S(12))
    local h = S(22)
    local y = math.Round(cy - h / 2)
    local face = UI.Mix(C.Surface3, C.Hover or C.Surface3, hov or 0)
    UI.Box(x, y + 1, w, h, UI.Mix(C.Surface3, C.Bg or C.Surface1, 0.6), nil, S(5))
    UI.Box(x, y, w, h, face, nil, S(5))
    UI.TextMid(text, font, x + w / 2, y + h / 2, C.Text, TEXT_ALIGN_CENTER)
    return w
end

local function keysWidth(keys)
    local key, txt = UI.Font(11, 700), UI.Font(12, 600)
    local gap, w = S(6), 0
    for i, k in ipairs(keys) do
        local label = k == "esc" and UI.T("dock.esc") or k
        w = w + math.max(S(22), UI.TextW(label, key) + S(12))
        if i < #keys then w = w + gap + UI.TextW(UI.T("dock.or"), txt) + gap end
    end
    return w + gap + UI.TextW(UI.T("dock.to_close"), txt)
end

function DOCK:PerformLayout(w, h)
    local tabH = S(44)
    local bottom = h - S(14)
    self.back:SetSize(S(10) + S(17) + S(8) + UI.TextW(UI.T("dock.back"), UI.Font(14, 600)) + S(14), tabH)
    self.back:SetPos(S(32), bottom - tabH)
    local total = 0
    for i, t in ipairs(self.tabs) do
        t.w = tabWidth(t)
        total = total + t.w + (i > 1 and S(8) or 0)
    end
    local x = math.Round((w - total) / 2)
    for _, t in ipairs(self.tabs) do
        t.button:SetSize(t.w, tabH)
        t.x, t.y = x, bottom - tabH
        x = x + t.w + S(8)
    end
    local keys = self.keysBtn
    keys:SetVisible(#self.keys > 0)
    if #self.keys > 0 then
        local kw, kh = keysWidth(self.keys) + S(16), S(36)
        keys:SetSize(kw, kh)
        keys:SetPos(w - S(32) - kw + S(8), math.Round(h - S(26) - S(11) - kh / 2))
    end
end

function DOCK:Paint(w, h)
    local C = UI.Colors
    local shown = UI.Anim(self, "tabs", self.tabsShown and 1 or 0, 16)
    for _, t in ipairs(self.tabs) do
        if t.x then
            t.button:SetPos(t.x, t.y + math.Round(S(12) * (1 - shown)))
            t.button:SetAlpha(255 * shown)
            t.button:SetVisible(shown > 0.01)
        end
    end

    -- Trait sous l'onglet actif : il glisse (position et largeur) quand l'onglet change.
    local on = self.byId[self.active]
    if on and on.x and shown > 0.01 then
        if self.snap then
            UI.AnimSet(self, "ux", on.x)
            UI.AnimSet(self, "uw", on.w)
            self.snap = nil
        end
        local ux = UI.Anim(self, "ux", on.x, 16)
        local uw = UI.Anim(self, "uw", on.w, 16)
        local uy = on.y + S(44) - S(3) + math.Round(S(12) * (1 - shown))
        UI.Box(math.Round(ux), uy, math.Round(uw), S(3), UI.Alpha(C.Accent, 255 * shown), nil, S(2))
    end
end

-- « Échap ou F4 pour fermer » à partir de x, centré sur cy ; textCol = couleur des mots (Text3, Text au survol),
-- hov = survol 0 à 1 (touches un peu plus claires).
function DOCK:PaintKeys(x, cy, textCol, hov)
    local txt = UI.Font(12, 600)
    local gap = S(6)
    for i, k in ipairs(self.keys) do
        x = x + drawKey(k == "esc" and UI.T("dock.esc") or k, x, cy, hov)
        if i < #self.keys then
            x = x + gap
            UI.TextMid(UI.T("dock.or"), txt, x, cy, textCol)
            x = x + UI.TextW(UI.T("dock.or"), txt) + gap
        end
    end
    UI.TextMid(UI.T("dock.to_close"), txt, x + gap, cy, textCol)
end

vgui.Register("LimuleUIDock", DOCK, "Panel")

