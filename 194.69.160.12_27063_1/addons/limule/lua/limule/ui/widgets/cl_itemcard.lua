-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_itemcard.lua
--[[ Carte d'objet (LimuleUIItemCard) : visuel en haut (modèle 3D cadré tout seul, image ou icône), nom, ligne
     d'explication, prix et bouton d'achat en bas. Hors de portée, elle reste visible : cadenas sur le visuel et
     raison à la place du bouton. Faite pour les entités du menu F4, utile à toute boutique.
       local card = vgui.Create("LimuleUIItemCard", grid)
       card:SetTitle("Caisse de munitions"):SetSubtitle("Sous-officiers et plus")
       card:SetModel("models/items/ammocrate_smg1.mdl")     -- ou :SetIcon("package"), :SetImage(mat)
       card:SetPrice("120 $")
       card:SetLocked("Réservé aux officiers")               -- cadenas + raison, pas de bouton
       card:SetShort("Il te manque 40 $")                    -- pas les moyens : la phrase, pas de bouton
       card.DoBuy = function(self) end                       -- clic sur Acheter
       card:SetActionOnHover(true)                           -- le bouton n'apparaît qu'au survol de la carte
     La carte prend la taille que lui donne son parent ; sa hauteur conseillée : card:GetIdealTall(). ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

local CARD = {}

local VIS_H = 132

function CARD:Init()
    self:SetText("")
    self.title, self.sub = "", nil
    self.actionLabel, self.actionIcon = nil, "coins"

    local buy = vgui.Create("DButton", self)
    buy:SetText("")
    buy.Paint = function(b, w, h)
        local C = UI.Colors
        local hov = UI.Anim(b, "h", b:IsHovered() and 1 or 0, 18)
        -- Au survol de la carte seulement (SetActionOnHover) : fondu de 0,15 s, comme la maquette.
        local shown = UI.Anim(b, "show", (not self.actionOnHover or self:IsHovered() or self:IsChildHovered()) and 1 or 0, 14)
        if b.shownA ~= shown then b.shownA = shown b:SetAlpha(255 * shown) end
        if shown < 0.01 then return true end
        UI.Box(0, 0, w, h, UI.Mix(C.Accent, C.Text, 0.12 * hov))
        local label = self.actionLabel or UI.T("item.buy")
        local font = UI.Font(13, 700)
        local iw = self.actionIcon and (S(15) + S(6)) or 0
        local x = (w - iw - UI.TextW(label, font)) / 2
        if self.actionIcon then UI.DrawIcon(self.actionIcon, x + S(15) / 2, h / 2, 15, C.OnAccent, "bold") end
        UI.TextMid(label, font, x + iw, h / 2, C.OnAccent)
        return true
    end
    buy.DoClick = function()
        UI.Sound("enter")
        if self.DoBuy then self:DoBuy() end
    end
    self.buy = buy
end

function CARD:SetTitle(text) self.title = tostring(text or "") return self end
function CARD:SetSubtitle(text) self.sub = text and tostring(text) or nil return self end
function CARD:SetPrice(text) self.price = text and tostring(text) or nil return self end
function CARD:SetIcon(name) self.icon, self.image = name, nil self:SetModel(nil) return self end
function CARD:SetImage(mat)
    self.image = isstring(mat) and Material(mat, "smooth mips") or mat
    self.icon = nil
    self:SetModel(nil)
    return self
end
-- Libellé et icône du bouton (Acheter et une pièce par défaut).
function CARD:SetAction(label, icon) self.actionLabel, self.actionIcon = label, icon return self end
function CARD:SetLocked(reason)
    self.locked = reason ~= nil and reason ~= false and tostring(reason) or nil
    self:InvalidateLayout()
    return self
end
function CARD:SetShort(text)
    self.short = text ~= nil and text ~= false and tostring(text) or nil
    self:InvalidateLayout()
    return self
end
function CARD:IsLocked() return self.locked ~= nil end
function CARD:SetActionOnHover(b) self.actionOnHover = b and true or nil return self end

-- Modèle 3D : caméra fixe calculée sur ses bornes (3/4 avant, en plongée), refaite quand la carte change de taille.
function CARD:SetModel(path)
    if not path then
        if IsValid(self.mdl) then self.mdl:Remove() end
        self.mdl = nil
        return self
    end
    if not IsValid(self.mdl) then
        local m = vgui.Create("DModelPanel", self)
        m:SetMouseInputEnabled(false)
        m.LayoutEntity = function() end
        m:SetAmbientLight(Color(70, 70, 74))
        m:SetDirectionalLight(BOX_TOP, Color(255, 248, 230))
        m:SetDirectionalLight(BOX_FRONT, Color(200, 190, 175))
        m:SetDirectionalLight(BOX_BACK, Color(110, 125, 150))
        -- Le modèle suit l'opacité du menu (DModelPanel ne prend que la sienne) et grise quand c'est verrouillé.
        m.PreDrawModel = function()
            render.SetBlend(surface.GetAlphaMultiplier() * (self.locked and 0.45 or 1))
        end
        m.PostDrawModel = function() render.SetBlend(1) end
        self.mdl = m
    end
    self.icon, self.image = nil, nil
    self.mdl:SetModel(path)
    self.framed = nil
    self:InvalidateLayout()
    return self
end

local function frame(m)
    local ent = m:GetEntity()
    if not IsValid(ent) then return end
    local pw, ph = m:GetSize()
    if pw <= 0 or ph <= 0 then return end
    local mn, mx = ent:GetModelBounds()
    local centre = (mn + mx) / 2
    local radius = math.max((mx - mn):Length() / 2, 1)
    local fov = 30
    -- Champ vertical : l'image est plus large que haute, un objet haut sortirait sinon du cadre.
    local half = math.tan(math.rad(fov / 2)) / math.max(pw / ph, 1)
    local dist = radius / math.max(half, 0.05) * 1.05
    local ang = Angle(24, 215, 0)
    m:SetFOV(fov)
    m:SetLookAt(centre)
    m:SetCamPos(centre - ang:Forward() * dist)
    m:SetLookAng(ang)
end

function CARD:GetIdealTall()
    local h = S(VIS_H) + S(14) + UI.LineH(UI.Font(16, 700))
    if self.sub then h = h + S(4) + UI.LineH(UI.Font(13, 600)) * 2 end
    return h + S(12) + S(36) + S(16)
end

function CARD:PerformLayout(w, h)
    local vh = S(VIS_H)
    if IsValid(self.mdl) then
        self.mdl:SetPos(1, 1)
        self.mdl:SetSize(w - 2, vh - 1)
        local key = w .. "x" .. vh
        if self.framed ~= key then
            frame(self.mdl)
            self.framed = key
        end
    end
    local canBuy = not self.locked and not self.short
    self.buy:SetVisible(canBuy)
    if canBuy then
        local label = self.actionLabel or UI.T("item.buy")
        local bw = UI.TextW(label, UI.Font(13, 700)) + (self.actionIcon and (S(15) + S(6)) or 0) + S(28)
        self.buy:SetSize(bw, S(36))
        self.buy:SetPos(w - S(16) - bw, h - S(16) - S(36))
    end
end

function CARD:Paint(w, h)
    local C = UI.Colors
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 14)
    local r = UI.R()
    UI.Box(0, 0, w, h, C.Surface1, UI.LerpColor(UI.PC(self, "bd"), hov, C.Line, C.Line2 or C.Line))

    -- Visuel : fond Surface2, haut arrondi seulement.
    local vh = S(VIS_H)
    UI.RoundRectEx(1, 1, w - 2, vh - 1, math.max(r - 1, 0), C.Surface2, true, true, false, false)
    local dim = self.locked and C.Text3 or C.Text2
    if self.image then
        local box = S(72)
        surface.SetDrawColor(255, 255, 255, self.locked and 110 or 255)
        surface.SetMaterial(self.image)
        surface.DrawTexturedRect(math.Round(w / 2 - box / 2), math.Round(vh / 2 - box / 2), box, box)
        draw.NoTexture()
    elseif self.icon then
        UI.DrawIcon(self.icon, w / 2, vh / 2, 54, dim)
    end
    if self.locked then
        local bs = S(30)
        UI.Box(w - S(10) - bs, S(10), bs, bs, UI.Alpha(C.Bg, 220))
        UI.DrawIcon("lock-simple", w - S(10) - bs / 2, S(10) + bs / 2, 15, C.Text2)
    end

    -- Nom et ligne d'explication.
    local x, y = S(16), vh + S(14)
    local tf = UI.Font(16, 700)
    UI.DrawFit(self, self.title, tf, x, y, w - x * 2, self.locked and C.Text2 or C.Text)
    y = y + UI.LineH(tf) + S(4)
    if self.sub then
        local sf = UI.Font(13, 600)
        local lines = UI.Wrap(self.sub, sf, w - x * 2)
        for i = 1, math.min(#lines, 2) do
            local line = lines[i]
            if i == 2 and #lines > 2 then line = UI.Ellipsis(line .. " …", sf, w - x * 2) end
            draw.SimpleText(line, sf, x, y, C.Text3)
            y = y + UI.LineH(sf)
        end
    end

    -- Bas : prix à gauche ; à droite le bouton (enfant), ou la raison.
    local cy = h - S(16) - S(18)
    -- Pas les moyens : le prix et ce qui manque en rouge ; verrouillée : gris.
    if self.price then
        UI.TextMid(self.price, UI.Font(18, 800), x, cy, self.locked and C.Text3 or (self.short and C.Bad or C.Text))
    end
    local why = self.locked or self.short
    if why then
        local f = UI.Font(12, 600)
        local px = self.price and (x + UI.TextW(self.price, UI.Font(18, 800)) + S(12)) or x
        local maxW = w - S(16) - px
        local iw = self.locked and (S(14) + S(6)) or 0
        local tw = math.min(UI.TextW(why, f), maxW - iw)
        local rx = w - S(16) - tw
        if self.locked then UI.DrawIcon("lock-simple", rx - iw + S(7), cy, 14, C.Text3) end
        UI.DrawFit(self, why, f, rx, cy, tw, self.locked and C.Text3 or C.Bad, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return true
end

vgui.Register("LimuleUIItemCard", CARD, "DButton")

