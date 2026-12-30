-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardtooltip.lua
---@class ReScoreboardTooltip : PANEL, CLibLego
---@field icon DImage
---@field label DLabel
---
---@field placeOn? { panel: Panel, side: "top"|"left"|"right"|"bottom" }
---@field drawIconOutline boolean
---
---@field private _iconRaw? string
local PANEL = {}

PANEL.drawIconOutline = false

PANEL.IsRow = false
PANEL.AutoStretch = true
PANEL.Spacing = 4
PANEL.PutSpacingAtEnd = true

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

---@param text string
---@return self
function PANEL:SetText(text)
	self.label:SetText(text)

	self:RequestResize()

	return self
end

---@param icon string
---@return self
function PANEL:SetIcon(icon)
	if self._iconRaw == icon then
		return self
	end

	self._iconRaw = icon

	self.icon:Show()
	self.icon:SetMaterial(Material(icon, "smooth mips"))

	return self
end

function PANEL:SetDrawIconOutline(state)
	self.drawIconOutline = state

	return self
end

---@param panel Panel
---@param side "top"|"left"|"right"|"bottom"
---@return self
function PANEL:PlaceOn(panel, side)
	self.placeOn = { panel = panel, side = side }

	return self
end

---@protected
function PANEL:Paint(w, h)
	RNDX.Rect(0, 0, w, h):Rad(4):Color(255, 255, 255):Draw()

	local oState = DisableClipping(true)
	RNDX.Rect(0, 0, w, h):Rad(4):Shadow(4):Color(0, 0, 0, 100):Draw()
	DisableClipping(oState)
end

---@protected
function PANEL:PerformLayout(w, h)
	self.label:SetFont(surface.QuickFont("Roboto", math.max(12, ScreenScaleH(8))))

	CLibLego.PerformLayout(self, w, h)
end

---@private
function PANEL:Init()
	local tooltip = self

	--self:Hide()

	self:AddElements({
		{
			"DImage",
			Key = "icon",
			Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 }, InheritLength = { CrossAxisProportion = 1 } },
		},
		{ "DLabel", Key = "label", Rules = { InheritLength = { SizeToContents = true } } },
	})

	self.icon:Hide()

	self.label:SetTextColor(color_black)

	do
		local oPaint = self.icon.Paint

		---@diagnostic disable-next-line: inject-field
		function self.icon:Paint(w, h)
			if tooltip.drawIconOutline then
				for x = -1, 1, 2 do
					for y = -1, 1, 2 do
						RNDX.Rect(x, y, w, h):Material(self:GetMaterial()):Color(0, 0, 0, 100):Draw()
					end
				end
			end

			oPaint(self, w, h)
		end
	end
end

vgui.Register("ReScoreboardTooltip", PANEL, "CLibLego")

