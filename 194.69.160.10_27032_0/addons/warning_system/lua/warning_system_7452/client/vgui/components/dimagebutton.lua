-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/client/vgui/components/dimagebutton.lua
local PANEL = {}

AccessorFunc(PANEL, "cBackground", "BackgroundColor")

function PANEL:Init()
	self:SetText("")
	self._iconKind = nil

	-- Keep a dummy child so existing DockMargin(img) calls don't error
	self.img = vgui.Create("DPanel", self)
	self.img:Dock(FILL)
	self.img:DockMargin(8, 8, 8, 8)
	self.img.Paint = function() end
	self.img.SetMaterial = function() end
	self.img.SetImageColor = function() end
	self.img.SetVisible = function(_, v)
		self.img._vis = v
	end
end

function PANEL:SetImage(sImage)
	local kind = WarningSystem7452em.ResolveIconKind and WarningSystem7452em.ResolveIconKind(sImage) or "cross"
	self._iconKind = kind
end

function PANEL:SetIconKind(kind)
	self._iconKind = kind or "cross"
end

function PANEL:Paint(iW, iH)
	local bg = self.cBackground or WarningSystem7452em.CFG.theme.Main
	draw.RoundedBox(6, 0, 0, iW, iH, bg)

	local UI = _G.LDUI
	local col = WarningSystem7452em.CFG.theme.Texts
	local kind = self._iconKind or "cross"
	if kind == "arrow" then
		draw.SimpleText("→", "LD.Headline", iW * 0.5, iH * 0.5, col, 1, 1)
	elseif UI and UI.PaintMenuIcon then
		UI.PaintMenuIcon(kind, iW * 0.5, iH * 0.5, col)
	else
		draw.SimpleText(kind == "cross" and "✕" or "→", "DermaDefault", iW * 0.5, iH * 0.5, col, 1, 1)
	end
	return true
end

vgui.Register("WarningSystem7452em:DImageButton", PANEL, "WarningSystem7452em:DButton")

