-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_frame.lua
--[[ LimuleLib v2 — panel : fenêtre principale (LimuleFrame, hérite DFrame).
     Fond flouté, titre auto-ajusté, croix de fermeture custom. ]]

local PANEL = {}

function PANEL:Init()
    self:SetAlpha(0)
    self:AlphaTo(255, 0.3, 0)

    self.lblCustomTitle = vgui.Create("DLabel", self)
    self.lblCustomTitle:SetFont("LimuleLib_Font_Title_Small")
    self.lblCustomTitle:SetTextColor(LimuleLib.UI.Colors.Accent)
    self.lblCustomTitle:SetPos(LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(5))
    self.lblCustomTitle:SetSize(self:GetWide() - LimuleLib.UI.ScaleW(60), LimuleLib.UI.ScaleH(40))
    self.lblCustomTitle:SetContentAlignment(4)

    self.btnCustomClose = vgui.Create("DButton", self)
    self.btnCustomClose:SetSize(LimuleLib.UI.ScaleW(30), LimuleLib.UI.ScaleH(30))
    self.btnCustomClose:SetText("")

    self.btnCustomClose.Paint = function(s, w, h)
        local targetColor = s:IsHovered() and LimuleLib.UI.Colors.Danger or Color(0, 0, 0, 0)
        s.curColor = s.curColor or Color(0, 0, 0, 0)
        s.curColor = LimuleLib.UI.LerpColor(s.curColor, targetColor, 10)

        draw.RoundedBox(4, 0, 0, w, h, s.curColor)
        draw.SimpleText("✕", "LimuleLib_Font_Subtitle", w / 2, h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.btnCustomClose.DoClick = function()
        self:Close()
    end

    self:SetSize(LimuleLib.UI.ScaleW(800), LimuleLib.UI.ScaleH(600))
    self:Center()
    self:SetTitle("")
    self:ShowCloseButton(false)
    self:SetDraggable(true)
    self:SetSizable(false)

    self:DockPadding(0, LimuleLib.UI.ScaleH(55), 0, 0)
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.btnCustomClose) then
        self.btnCustomClose:SetPos(w - LimuleLib.UI.ScaleW(40), LimuleLib.UI.ScaleH(10))
    end
    if IsValid(self.lblCustomTitle) then
        self.lblCustomTitle:SetSize(w - LimuleLib.UI.ScaleW(60), LimuleLib.UI.ScaleH(40))
    end
end

function PANEL:SetTitle(title)
    title = LimuleLib.UI.Upper(title or "")

    -- Largeur de la FENÊTRE, pas celle du libellé : SetTitle suit presque
    -- toujours SetSize, avant la mise en page, quand le libellé a encore la
    -- largeur posée à l'Init sur un panel neuf (64 - 45 = 19 px). FitText
    -- tombait alors à sa taille minimale : titres à 10 px partout.
    local w = math.max(self:GetWide() - LimuleLib.UI.ScaleW(60), 1)
    self.lblCustomTitle:SetSize(w, LimuleLib.UI.ScaleH(40))

    local font = LimuleLib.UI.FitText(title, w, self.lblCustomTitle:GetTall(), 24)
    self.lblCustomTitle:SetFont(font)
    self.lblCustomTitle:SetText(title)
    self.BaseClass.SetTitle(self, "")
end

function PANEL:Close()
    if self.IsClosing then return end
    self.IsClosing = true
    self:AlphaTo(0, 0.2, 0, function()
        if IsValid(self) then self:Remove() end
    end)
end

function PANEL:Paint(w, h)
    LimuleLib.UI.DrawBlur(self, 6)
    draw.RoundedBox(4, 0, 0, w, h, LimuleLib.UI.Colors.Background)

    surface.SetDrawColor(LimuleLib.UI.Colors.Panel)
    surface.DrawRect(0, LimuleLib.UI.ScaleH(50), w, LimuleLib.UI.ScaleH(2))
end

vgui.Register("LimuleFrame", PANEL, "DFrame")

