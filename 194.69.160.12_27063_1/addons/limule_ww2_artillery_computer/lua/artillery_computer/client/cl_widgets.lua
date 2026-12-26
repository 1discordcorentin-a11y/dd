-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_widgets.lua
--[[ Calculateur d'Artillerie — instruments de pointage.

     Refaits le 10/11 avec LimuleLib v3 : le champ de saisie est un LimuleUIEntry (cadre, survol, focus par la
     lib), la bande, les graduations et les textes sont dessinés par UI.RoundRect, UI.Text et UI.Dot, couleurs
     lues dans UI.Colors au dessin, tailles en UI.S, police UI.Font(13). Les intitulés ne sont plus en capitales
     espacées. Les arcs et l'aiguille gardent les traits adoucis de la carte (K.Arc, K.Line) : la lib n'a pas
     d'arc. Même forme et mêmes gestes qu'avant :

       · ArtilleryTraverseBar   — barre de traverse graduée en degrés : butées du secteur aux extrémités, axe
         du châssis marqué, aiguille d'azimut
       · ArtilleryElevationDial — jauge d'élévation en demi-cercle, plage utile 45–89°, aiguille glissable

     Mêmes accès qu'un curseur : SetMinMax / SetValue / GetValue / SetDecimals / SetLabel / OnValueChanged ;
     glissement à la souris, molette, saisie au clavier (Entrée ou sortie du champ valide). Ces panneaux ne sont
     créés que par la console, qui ne s'ouvre qu'avec la lib v3. ]]

ArtilleryComputer = ArtilleryComputer or {}
ArtilleryComputer.UI = ArtilleryComputer.UI or {}
local K = ArtilleryComputer.UI

-- Hauteur du bandeau (intitulé + champ), commune aux deux instruments.
function K.InstrumentHeader()
    return K.Px(26) + K.Px(4)
end

function K.TraverseBarHeight()
    return K.InstrumentHeader() + K.Px(34)
end

function K.DialHeight()
    return K.InstrumentHeader() + K.Px(84)
end

-- Socle commun ---------------------------------------------------------------

local BASE = {}

function BASE:Init()
    self.Min, self.Max = 0, 100
    self.Value, self.Decimals = 0, 0
    self.Label = ""
    self.Dragging = false
    self:SetCursor("hand")

    -- Champ de saisie : on peut taper la valeur (virgule ou point).
    local champ = vgui.Create("LimuleUIEntry", self)
    champ:SetNumeric(true)
    champ.noEnterSound = true
    local function Valider(s)
        local v = tonumber((tostring(s:GetValue() or ""):gsub(",", ".")))
        if v then self:Commit(v) end
        self:ShowValue(true) -- la valeur retenue (bornée, arrondie) remplace ce qui a été tapé
    end
    champ.OnEnter = Valider
    champ.OnBlur = Valider
    self.Entry = champ
end

function BASE:SetMinMax(min, max) self.Min, self.Max = min, max end
function BASE:GetValue() return self.Value end
function BASE:SetDecimals(d) self.Decimals = d end
function BASE:SetLabel(txt) self.Label = txt end
function BASE:OnValueChanged(_) end

-- Écrit la valeur dans le champ, sauf pendant que le joueur y tape (force : même là).
function BASE:ShowValue(force)
    local champ = self.Entry
    if not IsValid(champ) or (champ:HasFocus() and not force) then return end
    champ:SetValue(self.Decimals > 0
        and string.format("%." .. self.Decimals .. "f", self.Value)
        or tostring(math.Round(self.Value)))
end

function BASE:SetValue(val)
    self.Value = math.Clamp(tonumber(val) or self.Min, self.Min, self.Max)
    self:ShowValue(false)
end

-- Valeur venant de la souris ou du clavier : bornée, arrondie, propagée.
function BASE:Commit(v)
    v = math.Round(math.Clamp(v, self.Min, self.Max), self.Decimals)
    if v ~= self.Value then
        self:SetValue(v)
        self:OnValueChanged(self.Value)
    end
end

function BASE:WheelStep() return 1 end
function BASE:UpdateFromCursor(_, _) end

function BASE:OnMousePressed(code)
    if code ~= MOUSE_LEFT then return end
    self.Dragging = true
    self:MouseCapture(true)
    self:UpdateFromCursor(self:CursorPos())
end

function BASE:OnMouseReleased(_)
    if not self.Dragging then return end
    self.Dragging = false
    self:MouseCapture(false)
    -- même son que le curseur de la lib, plus aigu vers le maximum
    local V = K.V3()
    if V and self.Max > self.Min then
        V.Sound("slider", 0.75 + 0.7 * math.Clamp((self.Value - self.Min) / (self.Max - self.Min), 0, 1))
    end
end

function BASE:OnMouseWheeled(delta)
    self:Commit(self.Value + delta * self:WheelStep())
    return true
end

function BASE:Think()
    if not self.Dragging then return end
    if not input.IsMouseDown(MOUSE_LEFT) then
        self:OnMouseReleased(MOUSE_LEFT)
        return
    end
    self:UpdateFromCursor(self:CursorPos())
end

-- Champ en haut à droite du bandeau.
function BASE:PerformLayout(w, _)
    if IsValid(self.Entry) then
        local ew, eh = K.Px(72), K.Px(26)
        self.Entry:SetSize(ew, eh)
        self.Entry:SetPos(w - ew, 0)
    end
end

-- Intitulé, centré sur la hauteur du champ. Renvoie la lib, ses couleurs et la police des graduations.
function BASE:PaintHeader()
    local V = K.Sync()
    if not V then return nil end
    K.SoftLineMaterial(true) -- contexte 2D sans découpe : bon endroit pour la fabriquer
    local f = V.Font(13, 500)
    V.TextMid(self.Label, f, 0, K.Px(13), V.Colors.Text2)
    return V, V.Colors, f
end

local function inherit(panel)
    for k, v in pairs(BASE) do panel[k] = v end
    return panel
end

local function Trait(x, y, w, h, col, alpha)
    surface.SetDrawColor(col.r, col.g, col.b, alpha or col.a or 255)
    surface.DrawRect(x, y, w, h)
end

-- Barre de traverse ----------------------------------------------------------

local TB = inherit({})

function TB:Init()
    BASE.Init(self)
    self.Is360 = false
    self:SetTall(K.TraverseBarHeight())
end

-- Zone de la bande, sous le bandeau.
function TB:GetTrack(w, h)
    local y0 = K.InstrumentHeader()
    return 0, y0, w, h - y0
end

function TB:ValueToX(v, x0, tw)
    local span = self.Max - self.Min
    if span <= 0 then return x0 end
    -- marge intérieure : l'aiguille et son pointeur restent dans la bande aux deux butées
    local m = K.Px(7)
    return x0 + m + (v - self.Min) / span * (tw - m * 2)
end

function TB:UpdateFromCursor(x, _)
    local x0, _, tw = self:GetTrack(self:GetWide(), self:GetTall())
    local m = K.Px(7)
    if tw - m * 2 <= 0 then return end
    local pct = math.Clamp((x - x0 - m) / (tw - m * 2), 0, 1)
    self:Commit(self.Min + pct * (self.Max - self.Min))
end

function TB:Paint(w, h)
    local V, C, f = self:PaintHeader()
    if not V then return end
    local Px = K.Px

    local x0, y0, tw, th = self:GetTrack(w, h)
    if tw <= 0 or th <= 0 then return end
    local y1 = y0 + th
    local span = self.Max - self.Min
    if span <= 0 then return end

    -- Bande : les butées du secteur sont ses deux extrémités.
    V.RoundRect(x0, y0, tw, th, Px(6), C.Line)
    V.RoundRect(x0 + 1, y0 + 1, tw - 2, th - 2, Px(6) - 1, C.Bg)

    local nx = math.floor(self:ValueToX(self.Value, x0, tw) + 0.5)

    -- Graduations : majeures étiquetées (les butées comprises), mineures en simples traits. L'étiquette qui
    -- passerait sous l'aiguille est omise : le champ affiche déjà la valeur.
    local major = self.Is360 and 45 or K.NiceCeil(span / 6)
    local minor = self.Is360 and 15 or major / 4
    local tickBase = y1 - Px(3)
    local first = math.ceil(self.Min / minor - 1e-6) * minor
    for v = first, self.Max + 1e-6, minor do
        local x = math.floor(self:ValueToX(v, x0, tw) + 0.5)
        local isMajor = math.abs(v / major - math.Round(v / major)) < 1e-6
        local len = isMajor and Px(8) or Px(4)
        Trait(x, tickBase - len, 1, len, C.Text2, isMajor and 200 or 90)
        -- le 0 d'une pièce à secteur est marqué par l'axe du châssis (trait vert) : pas de chiffre dessous
        local surAxe = not self.Is360 and math.abs(v) < 1e-6 and self.Min < 0 and self.Max > 0
        -- tour complet : un chiffre tous les 90° (tous les 45°, « 315 » et « 360 » se touchaient)
        local chiffre = isMajor and (not self.Is360 or math.Round(v) % 90 == 0)
        if chiffre and not surAxe and math.abs(x - nx) > Px(16) then
            local text = self.Is360 and tostring(math.Round(v)) or ((v > 0 and "+" or "") .. math.Round(v))
            local align = TEXT_ALIGN_CENTER
            if math.abs(v - self.Min) < 1e-6 then align = TEXT_ALIGN_LEFT
            elseif math.abs(v - self.Max) < 1e-6 then align = TEXT_ALIGN_RIGHT end
            V.Text(text, f, x, y0 + Px(2), C.Text3, align)
        end
    end

    -- Axe du châssis (0° relatif) : le repère du servant.
    if not self.Is360 and self.Min < 0 and self.Max > 0 then
        local ax = math.floor(self:ValueToX(0, x0, tw) + 0.5)
        Trait(ax - 1, y0 + 2, 2, th - 4, C.Ok, 160)
    end

    -- Aiguille d'azimut, pointeur en bas.
    local col = (self.Dragging or self:IsHovered()) and C.Text or C.Accent
    Trait(nx - 1, y0 + 2, 3, th - 4, col, 255)
    K.DrawPolyCW({
        { x = nx, y = y1 - Px(9) }, { x = nx + Px(6), y = y1 - 1 }, { x = nx - Px(6), y = y1 - 1 },
    }, col)
end

vgui.Register("ArtilleryTraverseBar", TB, "Panel")

-- Jauge d'élévation ----------------------------------------------------------

local ED = inherit({})

function ED:Init()
    BASE.Init(self)
    self.Decimals = 1
    self.Hint = nil -- portée correspondante, renseignée par la console
    self:SetTall(K.DialHeight())
end

function ED:WheelStep() return 0.5 end

-- Jauge semi-circulaire (clinomètre) : la plage utile balaie tout le demi-cercle, minimum à gauche, maximum
-- à droite. Pivot et rayon. La marge latérale laisse la place aux étiquettes des extrémités (« 45° », « 89° »),
-- celle du haut à l'étiquette du sommet.
function ED:GetDial(w, h)
    local side = K.Px(36)
    local r = h - K.InstrumentHeader() - K.Px(34)
    r = math.max(math.min(r, math.floor(w / 2) - side), 8)
    return r + side, h - K.Px(6), r
end

-- Angle écran (0 = droite, 90 = haut, 180 = gauche) d'une élévation.
function ED:AngleFor(e)
    local span = self.Max - self.Min
    if span <= 0 then return 90 end
    return 180 - (e - self.Min) / span * 180
end

function ED:UpdateFromCursor(x, y)
    local cx, cy = self:GetDial(self:GetWide(), self:GetTall())
    local dx, dy = x - cx, cy - y
    if math.abs(dx) < 0.5 and math.abs(dy) < 0.5 then return end
    local theta = math.deg(math.atan2(dy, dx))
    if theta < 0 then theta = (dx < 0) and 180 or 0 end -- sous le pivot : l'extrémité la plus proche
    self:Commit(self.Min + (180 - theta) / 180 * (self.Max - self.Min))
end

function ED:Paint(w, h)
    local V, C, f = self:PaintHeader()
    if not V then return end
    local Px = K.Px
    local cx, cy, r = self:GetDial(w, h)
    if r < 8 then return end

    local needle = self:AngleFor(self.Value)

    -- Arc de la jauge, rempli d'accent du minimum jusqu'à l'aiguille.
    K.Arc(cx, cy, r, r, 0, 180, V.Alpha(C.Text2, 70), 3)
    if needle < 180 then K.Arc(cx, cy, r, r, needle, 180, C.Accent, 3) end
    Trait(cx - r, cy, r * 2, 1, C.Line2)

    -- Graduations : un trait tous les 5°, une étiquette tous les 10° et aux deux extrémités.
    local function tick(e, len, label)
        local rad = math.rad(self:AngleFor(e))
        local cosA, sinA = math.cos(rad), math.sin(rad)
        surface.SetDrawColor(C.Text2.r, C.Text2.g, C.Text2.b, label and 200 or 100)
        surface.DrawLine(cx + cosA * (r + 2), cy - sinA * (r + 2), cx + cosA * (r + len), cy - sinA * (r + len))
        if label then
            -- Centre de l'étiquette posé au-delà du trait, à la demi-largeur de son cadre dans cette
            -- direction : le trait ne touche jamais le texte.
            local text = math.Round(e) .. "°"
            local tw, th = V.TextSize(text, f)
            local d = r + len + Px(2) + math.abs(cosA) * tw / 2 + sinA * th * 0.36
            V.TextMid(text, f, cx + cosA * d, cy - sinA * d, C.Text3, TEXT_ALIGN_CENTER)
        end
    end
    for e = math.ceil(self.Min / 5) * 5, self.Max, 5 do
        local isLabel = (e % 10 == 5) and e ~= self.Min -- 45, 55, 65, 75, 85
        if math.abs(e - self.Min) > 2 and math.abs(e - self.Max) > 2 then tick(e, isLabel and Px(7) or Px(4), isLabel) end
    end
    tick(self.Min, Px(7), true)
    tick(self.Max, Px(7), true)

    -- Aiguille : tourillon vert, bouton d'accent au bout.
    local rad = math.rad(needle)
    local tipX, tipY = cx + math.cos(rad) * r * 0.86, cy - math.sin(rad) * r * 0.86
    local col = (self.Dragging or self:IsHovered()) and C.Text or C.Accent
    K.Line(cx, cy, tipX, tipY, 2, col)
    V.Dot(tipX, tipY, Px(9), col)
    V.Dot(cx, cy, Px(9), C.Ok)

    -- Rappel de la portée correspondante, à droite de la jauge.
    if self.Hint then
        V.TextMid(self.Hint, f, cx + r + Px(50), cy - r * 0.5, C.Text2)
    end
end

vgui.Register("ArtilleryElevationDial", ED, "Panel")

-- Constructeurs --------------------------------------------------------------

function K.CreateTraverseBar(parent, minValue, maxValue, label, is360)
    local bar = vgui.Create("ArtilleryTraverseBar", parent)
    bar.Is360 = is360 and true or false
    bar:SetMinMax(minValue, maxValue)
    bar:SetLabel(label or "Traverse (°)")
    bar:SetValue(minValue)
    return bar
end

function K.CreateElevationDial(parent, minValue, maxValue, label)
    local dial = vgui.Create("ArtilleryElevationDial", parent)
    dial:SetMinMax(minValue, maxValue)
    dial:SetLabel(label or "Élévation (°)")
    dial:SetValue(minValue)
    return dial
end

