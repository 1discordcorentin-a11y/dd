-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/client/vgui/components/dcombobox.lua
local PANEL = {}

local function optionHeight()
	local UI = _G.LDUI
	if UI and UI.S then return math.max(36, UI.S(36)) end
	return math.max(36, math.floor(ScrH() * 0.036))
end

local function comboFont()
	if _G.LDUI then return "LD.Body" end
	return "WarningSystem7452em:20M"
end

function PANEL:Init()
	local theme = WarningSystem7452em.CFG and WarningSystem7452em.CFG.theme
	self:SetTextColor(theme and theme.Texts or color_white)
	self:SetSortItems(false)
	self:SetFont(comboFont())
	self:SetContentAlignment(4)
	self:SetTextInset(10, 0)
end

function PANEL:Paint(iW, iH)
	local theme = WarningSystem7452em.CFG.theme
	draw.RoundedBox(8, 0, 0, iW, iH, theme.Secondary)
	draw.RoundedBox(8, 1, 1, iW - 2, iH - 2, theme.Tertiary)

	local sText = self:GetText() or ""
	if sText ~= "" then
		draw.SimpleText(sText, self:GetFont(), 10, iH * 0.5, theme.Texts, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	draw.SimpleText("▾", self:GetFont(), iW - 12, iH * 0.5, theme.Texts2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	return true
end

--[[ DMenuOption hardcodes SetSize(w, 22) in PerformLayout — override so text is not clipped. ]]
function PANEL:StyleOpenMenu(menu)
	if not IsValid(menu) then return end

	local theme = WarningSystem7452em.CFG.theme
	local font = comboFont()
	local optH = optionHeight()
	local canvas = menu.GetCanvas and menu:GetCanvas() or menu

	for _, opt in ipairs(canvas:GetChildren()) do
		if not IsValid(opt) or not opt.SetFont then continue end

		opt:SetFont(font)
		opt:SetTextColor(theme.Texts)
		opt:SetContentAlignment(4)
		opt:SetTextInset(12, 0)

		opt.PerformLayout = function(pnl, w, h)
			local contentW = select(1, pnl:GetContentSize())
			local parentW = IsValid(pnl:GetParent()) and pnl:GetParent():GetWide() or w or 100
			w = math.max(parentW, (contentW or 0) + 30)
			pnl:SetSize(w, optH)
			DButton.PerformLayout(pnl, w, optH)
		end

		opt.Paint = function(pnl, w, h)
			surface.SetDrawColor(theme.Tertiary)
			surface.DrawRect(0, 0, w, h)

			if pnl:IsHovered() then
				surface.SetDrawColor(theme.Main)
				surface.DrawRect(0, 0, w, h)
			end

			surface.SetDrawColor(theme.Secondary)
			surface.DrawRect(0, h - 1, w, 1)

			draw.SimpleText(pnl:GetText() or "", font, 12, h * 0.5, theme.Texts, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return true
		end

		opt:InvalidateLayout(true)
	end

	menu.Paint = function(_, intW, intH)
		surface.SetDrawColor(theme.Tertiary)
		surface.DrawRect(0, 0, intW, intH)
		surface.SetDrawColor(theme.Secondary)
		surface.DrawOutlinedRect(0, 0, intW, intH, 1)
	end

	menu:InvalidateLayout(true)
end

function PANEL:OnMenuOpened(menu)
	self:StyleOpenMenu(menu)
end

function PANEL:DoClick()
	if self:IsMenuOpen() then
		return self:CloseMenu()
	end
	self:OpenMenu()
end

vgui.Register("WarningSystem7452em:DComboBox", PANEL, "DComboBox")

