-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_html.lua
--[[ LimuleLib v2 — panel : navigateur stylisé (LimuleHTML, hérite EditablePanel).
     DHTML avec bordure d'accent. OpenURL / SetHTML. ]]

local PANEL = {}

function PANEL:Init()
    self.HTMLContainer = vgui.Create("DPanel", self)
    self.HTMLContainer:Dock(FILL)
    self.HTMLContainer:DockMargin(2, 2, 2, 2)
    self.HTMLContainer.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0))
    end

    self.HTML = vgui.Create("DHTML", self.HTMLContainer)
    self.HTML:Dock(FILL)
end

function PANEL:OpenURL(url)
    self.HTML:OpenURL(url)
end

function PANEL:SetHTML(html)
    self.HTML:SetHTML(html)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(4, 0, 0, w, h, LimuleLib.UI.Colors.Background)
    surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
end

vgui.Register("LimuleHTML", PANEL, "EditablePanel")

