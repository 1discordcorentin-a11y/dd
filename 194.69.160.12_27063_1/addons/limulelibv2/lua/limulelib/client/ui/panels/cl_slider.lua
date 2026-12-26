-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_slider.lua
--[[ LimuleLib v2 — panel : curseur d'options (LimuleSlider, hérite DPanel).
     SetMinMax / SetValue / SetDecimals / SetLabel / SetHint ; callback OnValueChanged. ]]

local PANEL = {}

function PANEL:Init()
    self:SetText("")
    self:SetTall(LimuleLib.UI.ScaleH(50))

    self.Min = 0
    self.Max = 100
    self.Value = 0
    self.Decimals = 0
    self.Dragging = false
    self.Label = "Slider"

    -- Champ de saisie : on peut taper la valeur (en plus du glissement).
    self.Entry = vgui.Create("LimuleTextEntry", self)
    self.Entry:SetNumeric(true)
    self.Entry:SetUpdateOnType(false)
    self.Entry.OnValueChange = function(_, txt)
        local v = tonumber(txt)
        if v then
            self:SetValue(math.Round(v, self.Decimals))
            self:OnValueChanged(self.Value)
        end
    end
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.Entry) then
        local ew, eh = LimuleLib.UI.ScaleW(80), LimuleLib.UI.ScaleH(22)
        self.Entry:SetSize(ew, eh)
        self.Entry:SetPos(w - ew, 0)
    end
end

function PANEL:SetMinMax(min, max)
    self.Min = min
    self.Max = max
end

function PANEL:SetValue(val)
    self.Value = math.Clamp(tonumber(val) or self.Min, self.Min, self.Max)
    -- reflète dans le champ, sauf si l'utilisateur est en train d'y taper.
    if IsValid(self.Entry) and not self.Entry:HasFocus() then
        self.Entry:SetText(tostring(self.Value))
    end
end

function PANEL:GetValue()
    return self.Value
end

function PANEL:SetDecimals(d)
    self.Decimals = d
end

function PANEL:SetLabel(txt)
    self.Label = txt
end

-- fn(valeur) -> texte gris affiche a gauche du champ de saisie, ex. un equivalent en metres
function PANEL:SetHint(fn)
    self.HintFunc = fn
end

-- À surcharger pour récupérer la valeur.
function PANEL:OnValueChanged(val)
end

function PANEL:OnMousePressed(code)
    if code == MOUSE_LEFT then
        self.Dragging = true
        self:MouseCapture(true)
        self:UpdateFromX(self:CursorPos())
    end
end

function PANEL:OnMouseReleased(code)
    self.Dragging = false
    self:MouseCapture(false)
end

function PANEL:UpdateFromX(x)
    local trackStart = LimuleLib.UI.ScaleW(10)
    local trackW = (self:GetWide() - LimuleLib.UI.ScaleW(10)) - trackStart

    local pct = math.Clamp((x - trackStart) / trackW, 0, 1)
    local newVal = self.Min + (pct * (self.Max - self.Min))
    newVal = math.Round(newVal, self.Decimals)

    if newVal ~= self.Value then
        self:SetValue(newVal)
        self:OnValueChanged(self.Value)
    end
end

function PANEL:Think()
    if self.Dragging then
        if not input.IsMouseDown(MOUSE_LEFT) then
            self:OnMouseReleased(MOUSE_LEFT)
            return
        end
        self:UpdateFromX(self:CursorPos())
    end
end

function PANEL:Paint(w, h)
    draw.SimpleText(self.Label, "LimuleLib_Font_Subtitle_Small", 0, 0, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    if self.HintFunc then
        local hint = self.HintFunc(self.Value)

        if hint and hint ~= "" then
            draw.SimpleText(hint, "LimuleLib_Font_Subtitle_Small", w - LimuleLib.UI.ScaleW(88), 0, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    local trackY = h * 0.7
    local trackStart = LimuleLib.UI.ScaleW(10)
    local trackW = (w - LimuleLib.UI.ScaleW(10)) - trackStart
    local trackH = LimuleLib.UI.ScaleH(4)

    draw.RoundedBox(trackH / 2, trackStart, trackY - trackH / 2, trackW, trackH, Color(30, 30, 30, 200))

    local pct = (self.Value - self.Min) / (self.Max - self.Min)
    if pct > 0 then
        draw.RoundedBox(trackH / 2, trackStart, trackY - trackH / 2, trackW * pct, trackH, LimuleLib.UI.Colors.Accent)
    end

    local gripSize = LimuleLib.UI.ScaleH(16)
    local gripX = trackStart + (trackW * pct)
    local gripCol = (self.Dragging or self:IsHovered()) and Color(255, 255, 255) or LimuleLib.UI.Colors.Accent

    draw.RoundedBox(gripSize / 2, gripX - gripSize / 2, trackY - gripSize / 2, gripSize, gripSize, gripCol)
end

vgui.Register("LimuleSlider", PANEL, "DPanel")

