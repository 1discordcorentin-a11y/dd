-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_drawer.lua
--[[ Tiroir : un panneau qui glisse depuis la droite, par-dessus la page (voile léger), pleine hauteur.
     Dans le menu, il s'ouvre dans la fenêtre et la page reste visible à gauche ; hors du menu, au bord de l'écran.
       UI.OpenDrawer({
           title = "Historique", desc = "…",               -- en-tête (textes ou clés) ; sans title, pas d'en-tête
           width = 440,                                     -- largeur (px à 1080p)
           build = function(body, drawer) end,              -- body défile
           actions = function(bar, drawer) end,             -- boutons ajoutés à gauche de la croix (bar:Add(bouton))
           paintBack = function(drawer, w, h) end,          -- fond du tiroir, sous le contenu (lueur, motif...)
           onClose = fn,
       })
     Échap, la croix ou un clic à côté le ferment (drawer:Close()). Prend la place d'UI.Dialog : un seul à la fois,
     et une fenêtre (UI.OpenDialog) le remplace. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

local DRAWER = {}

function DRAWER:Setup(opts)
    self.opts = opts
    self.title = Limule.Text(opts.title)
    self.desc = Limule.Text(opts.desc)
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.26)

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBox(w, h) end
    box.PerformLayout = function(_, w, h) self:LayoutBox(w, h) end

    -- Barre des boutons en haut à droite : actions de l'appelant, puis la croix.
    local bar = vgui.Create("Panel", box)
    self.bar = bar
    bar.items = {}
    function bar:Add(pnl)
        pnl:SetParent(self)
        self.items[#self.items + 1] = pnl
        self:InvalidateLayout()
        return pnl
    end
    bar.PerformLayout = function(b, _, h)
        local x = b:GetWide()
        for i = #b.items, 1, -1 do
            local p = b.items[i]
            if IsValid(p) and p:IsVisible() then
                x = x - p:GetWide()
                p:SetPos(x, math.Round((h - p:GetTall()) / 2))
                x = x - S(8)
            end
        end
    end

    self.body = vgui.Create("LimuleUIScroll", box)
    if opts.actions then Limule.Try("drawer actions " .. tostring(self.title), opts.actions, bar, self) end

    local close = vgui.Create("LimuleUIIconButton")
    close:SetIcon("x", 16)
    close:SetSize(S(32), S(32))
    close:SetTip(UI.T("close"))
    close.DoClick = function() self:Close() end
    bar:Add(close)
    self.closeBtn = close

    if opts.build then Limule.Try("drawer " .. tostring(self.title), opts.build, self.body, self) end
end

-- Clic sur le voile (à côté du tiroir) : on ferme.
function DRAWER:OnMousePressed() self:Close() end

function DRAWER:Close()
    if self.closing then return end
    self.closing = true
    UI.Sound("close")
    UI.Play(self, "close", 0.16)
    self:SetMouseInputEnabled(false)
    timer.Simple(0.16, function() if IsValid(self) then self:Remove() end end)
    if self.opts.onClose then Limule.Try("drawer onClose", self.opts.onClose) end
end

function DRAWER:OnRemove()
    if UI.Dialog == self then UI.Dialog = nil end
end

-- Avancement de l'ouverture (0 fermé, 1 ouvert), fermeture comprise.
function DRAWER:Open01()
    if self.closing then return 1 - UI.Progress(self, "close", UI.Ease.inOut) end
    return UI.Progress(self, "open")
end

function DRAWER:Think()
    if not self.opts then return end
    local t = self:Open01()
    if t ~= self.lastT then
        self.lastT = t
        self:InvalidateLayout(true)
    end
end

function DRAWER:PerformLayout(w, h)
    if not self.opts then return end -- mise en page avant Setup
    local bw = math.min(S(self.opts.width or 440), w - S(48))
    local t = self:Open01()
    self.box:SetSize(bw, h)
    self.box:SetPos(w - bw + math.Round((1 - t) * S(48)), 0)
    self.box:SetAlpha(255 * t)
end

function DRAWER:LayoutBox(w, h)
    local pad = S(20)
    local barH = S(32)
    self.bar:SetPos(pad, S(14))
    self.bar:SetSize(w - pad * 2 + S(6), barH)
    local top
    if self.title then
        local titleFont, descFont = UI.Font(16, 700), UI.Font(12, 500)
        self.descLines = self.desc and UI.Wrap(self.desc, descFont, w - pad * 2 - S(120)) or {}
        top = S(20) + UI.LineH(titleFont)
        if #self.descLines > 0 then top = top + S(4) + #self.descLines * (UI.LineH(descFont) + S(2)) end
        top = math.max(top, S(14) + barH) + S(16)
        self.headH = top
    else
        -- Sans en-tête, le contenu passe sous les boutons (le haut du contenu garde sa marge).
        top = S(14) + barH + S(4)
        self.headH = nil
    end
    self.body:SetPos(S(4), top)
    self.body:SetSize(w - S(8), h - top)
end

function DRAWER:Paint(w, h)
    local v = UI.Colors.Veil
    local a = v.a * 0.6 * self:Open01()
    surface.SetDrawColor(v.r, v.g, v.b, a)
    if self.inMenu then
        -- Dans la fenêtre du menu : le voile en suit les coins arrondis.
        UI.RoundRect(0, 0, w, h, UI.R(), UI.Alpha(v, a))
    else
        surface.DrawRect(0, 0, w, h)
    end
end

function DRAWER:PaintBox(w, h)
    local C = UI.Colors
    local r = self.inMenu and UI.R() or 0
    -- Fond, bord gauche d'un pixel, coins droits arrondis comme la fenêtre.
    UI.RoundRectEx(0, 0, w, h, r, C.Line, false, r > 0, false, r > 0)
    UI.RoundRectEx(1, self.inMenu and 1 or 0, w - (self.inMenu and 2 or 1), h - (self.inMenu and 2 or 0),
        math.max(r - 1, 0), C.Bg, false, r > 0, false, r > 0)
    if self.opts.paintBack then Limule.Try("drawer paintBack", self.opts.paintBack, self, w, h) end
    if self.title then
        local pad = S(20)
        local titleFont, descFont = UI.Font(16, 700), UI.Font(12, 500)
        draw.SimpleText(self.title, titleFont, pad, S(20), C.Text)
        local y = S(20) + UI.LineH(titleFont) + S(4)
        for _, l in ipairs(self.descLines or {}) do
            draw.SimpleText(l, descFont, pad, y, C.Text3)
            y = y + UI.LineH(descFont) + S(2)
        end
        UI.Rect(1, self.headH - 1, w - 2, 1, C.Line)
    end
end

vgui.Register("LimuleUIDrawer", DRAWER, "EditablePanel")

function UI.OpenDrawer(opts)
    if IsValid(UI.Dialog) then UI.Dialog:Remove() end
    local menu = IsValid(UI.Menu) and not UI.Menu.closing and UI.Menu or nil
    local dr
    if menu and IsValid(menu.win) then
        dr = vgui.Create("LimuleUIDrawer", menu.win)
        dr.inMenu = true
        dr:SetSize(menu.win:GetSize())
        dr:SetPos(0, 0)
    else
        dr = vgui.Create("LimuleUIDrawer")
        dr:SetSize(ScrW(), ScrH())
        dr:MakePopup()
    end
    UI.Dialog = dr
    UI.Sound("open")
    dr:Setup(opts or {})
    return dr
end

