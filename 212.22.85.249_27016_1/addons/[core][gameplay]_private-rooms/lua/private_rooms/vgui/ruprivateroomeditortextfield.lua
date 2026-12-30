-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/vgui/ruprivateroomeditortextfield.lua
---@class RuPrivateRoomEditorTextField : PANEL, CLibLego
---@field label DLabel
---@field field DTextEntry
---@field edit DImageButton
---@field reset DImageButton
---@field apply DImageButton
---
---@field protected numeric nil|"integer"|"number"
---@field protected prevValue string
---@field protected readOnly boolean
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

PANEL.IsRow = false
PANEL.Spacing = 2
PANEL.MinCrossAxisSpace = 16

PANEL.numeric = nil
PANEL.prevValue = ""
PANEL.readOnly = false

---@param value string|integer|number
---@diagnostic disable-next-line: unused
function PANEL:OnApply(value)
	-- for override
end

---@param readOnly boolean
function PANEL:SetReadOnly(readOnly)
	self.readOnly = readOnly

	self.edit:SetVisible(not readOnly)

	self:Reset()
end

---@param type nil|"integer"|"number"
function PANEL:SetNumeric(type)
	self.numeric = type

	if not type then
		self.field:SetNumeric(false)

		return
	end

	self.field:SetNumeric(true)

	if not self.field:CheckNumeric(self.field:GetValue()) then
		self:SetValue("")
	end
end

---@param label string
function PANEL:SetLabel(label)
	self.label:SetText(label)

	self:InvalidateLayout()
end

---@param dark boolean
function PANEL:SetDark(dark)
	self.label:SetDark(dark)
	self.field:SetTextColor(dark and color_black or color_white)
end

---@param value string
function PANEL:SetValue(value)
	if cvars.Bool("developer") then
		print(self, "SetValue", value, "| prev value is", self.prevValue)
	end

	self.field:SetValue(value)

	self.prevValue = value

	if not self.readOnly then
		self.edit:Show()
	end

	self.reset:Hide()
	self.apply:Hide()

	self:SetEditable(false)

	self:RequestResize()
end

function PANEL:Commit()
	local value

	if self.numeric == "integer" then
		value = self.field:GetInt()
	elseif self.numeric == "number" then
		value = self.field:GetFloat()
	else
		value = self.field:GetValue()
	end

	self:OnApply(value)
	self:SetValue(self.field:GetValue())
end

function PANEL:Reset()
	self:SetValue(self.prevValue)
end

---@param editable boolean
function PANEL:SetEditable(editable)
	self.field:SetCursor(editable and "hand" or "beam")
	self.field:SetEditable(editable)

	if self.field:HasFocus() and not editable then
		self.field:KillFocus()
	end
end

---@protected
function PANEL:PerformLayout(w, h)
	for _, panel in ipairs({ self.field, self.label }) do
		panel:SetFont(surface.QuickFont("Roboto", math.max(12, ScreenScaleH(6))))
	end

	CLibLego.PerformLayout(self, w, h)
end

---@private
function PANEL:Init()
	local field = self

	self:AddElements({
		{ "DLabel", Key = "label", Rules = { InheritLength = { SizeToContents = true }, Pos = { Y = 0.5 } } },
		-- TODO: make min length!!!!
		{ "DTextEntry", Key = "field", Rules = { Pos = { Y = 0.5 } } },
		{ "DImageButton", 16, Key = "edit", Rules = { Pos = { Y = 0.5, H = 16 } } },
		{ "DImageButton", 16, Key = "reset", Rules = { Pos = { Y = 0.5, H = 16 } } },
		{ "DImageButton", 16, Key = "apply", Rules = { Pos = { Y = 0.5, H = 16 } } },
	})

	self.reset:Hide()
	self.apply:Hide()

	self.field:SetPlaceholderText("...")
	self.field:SetPaintBackground(false)
	self.field:SetEditable(false)

	self.edit:SetImage("icon16/pencil.png")
	self.edit:SetTooltip("Редактировать")

	self.reset:SetImage("icon16/arrow_refresh_small.png")
	self.reset:SetTooltip("Сбросить изменения")

	self.apply:SetImage("icon16/accept.png")
	self.apply:SetTooltip("Применить")

	---@diagnostic disable-next-line: undefined-field
	function self.field.OnChange()
		self:RequestResize()
	end

	---@diagnostic disable-next-line: undefined-field
	function self.field.OnEnter()
		self:Commit()
	end

	if false then
		-- HACK: fix recursion
		local IGNORE_NEXT_CALL = false

		---@diagnostic disable-next-line: undefined-field, unused
		function self.field:OnFocusChanged(gained)
			if IGNORE_NEXT_CALL then
				return
			end

			if not gained then
				-- HACK: make this shit change text
				timer.Simple(0, function()
					timer.Simple(0, function()
						IGNORE_NEXT_CALL = true
						field:Reset()
						IGNORE_NEXT_CALL = false
					end)
				end)
			end
		end
	end

	---@diagnostic disable-next-line: undefined-field
	function self.edit.DoClick()
		self:SetEditable(true)
		self.field:RequestFocus()

		self.edit:Hide()
		self.reset:Show()
		self.apply:Show()
	end

	---@diagnostic disable-next-line: undefined-field
	function self.reset.DoClick()
		self:Reset()
	end

	---@diagnostic disable-next-line: undefined-field
	function self.apply.DoClick()
		self:Commit()
	end

	self:SetDark(false)
end

vgui.Register("RuPrivateRoomEditorTextField", PANEL, "CLibLego")

