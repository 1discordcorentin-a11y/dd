-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_picker.lua
-- LD Chat · emoji picker (categories, lazy Twemoji load)
LD_Chat = LD_Chat or {}

local UI = _G.LDUI
local S = function(v) return UI.S(v) end
local C = UI.C

local POP

local function closePicker()
	LD_Chat._emojiPickerOpen = false
	if IsValid(POP) then POP:Remove() end
	POP = nil
end

local function insertEmojiCode(entry)
	if not entry then return end
	local code = ":" .. tostring(entry.id or "emoji") .. ": "
	closePicker()
	timer.Simple(0, function()
		if LD_Chat.InsertText then
			LD_Chat.InsertText(code)
		end
	end)
end

function LD_Chat.OpenPicker(anchor, mode)
	closePicker()
	if not UI then return end

	if LD_Chat.ScanCustomEmojis then
		LD_Chat.ScanCustomEmojis()
	end

	mode = "emoji"
	LD_Chat._emojiPickerOpen = true

	local fr = vgui.Create("EditablePanel")
	POP = fr
	fr:SetSize(S(300), S(310))
	fr:MakePopup()
	fr:SetKeyboardInputEnabled(false)
	fr:SetMouseInputEnabled(true)

	if IsValid(anchor) then
		local ax, ay = anchor:LocalToScreen(0, 0)
		fr:SetPos(
			math.Clamp(ax, S(8), ScrW() - fr:GetWide() - S(8)),
			math.Clamp(ay - fr:GetTall() - S(8), S(8), ScrH() - fr:GetTall() - S(8))
		)
	else
		fr:Center()
	end

	fr.Paint = function(self, w, h)
		UI.PaintBlur(self, 1)
		draw.RoundedBox(S(8), 0, 0, w, h, C.surface)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, w, S(2))
	end

	local header = vgui.Create("DPanel", fr)
	header:Dock(TOP)
	header:SetTall(S(28))
	header:DockMargin(S(8), S(6), S(6), 0)
	header.Paint = function(_, w, h)
		draw.SimpleText("EMOJIS", "LD.Overline", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local closeWrap = vgui.Create("DPanel", header)
	closeWrap:Dock(RIGHT)
	closeWrap:SetWide(S(24))
	closeWrap.Paint = function() end
	closeWrap.PerformLayout = function(self, w, h)
		local side = S(20)
		if IsValid(self._btn) then
			self._btn:SetSize(side, side)
			self._btn:SetPos(math.floor((w - side) * 0.5), math.floor((h - side) * 0.5))
		end
	end

	local close = UI.CloseButton(closeWrap, closePicker)
	closeWrap._btn = close
	close:SetSize(S(20), S(20))

	-- Category tabs
	local cats = {}
	for _, cat in ipairs(LD_Chat.EmojiCategories or {}) do
		if cat.id == "custom" then
			if LD_Chat.CategoryHasEmojis and LD_Chat.CategoryHasEmojis("custom") then
				cats[#cats + 1] = cat
			end
		else
			cats[#cats + 1] = cat
		end
	end
	if #cats == 0 then
		cats[1] = { id = "faces", label = "Visages" }
	end

	local activeCat = cats[1].id
	local tabBar = vgui.Create("DPanel", fr)
	tabBar:Dock(TOP)
	tabBar:SetTall(S(26))
	tabBar:DockMargin(S(6), S(2), S(6), 0)
	tabBar.Paint = function() end

	local scroll = vgui.Create("DScrollPanel", fr)
	scroll:Dock(FILL)
	scroll:DockMargin(S(8), S(4), S(8), S(8))
	UI.StyleScroll(scroll)

	local grid = vgui.Create("DIconLayout", scroll)
	grid:Dock(TOP)
	grid:SetSpaceX(S(2))
	grid:SetSpaceY(S(2))

	local cell = S(26)
	local pad = S(3)
	local tabBtns = {}

	local function fillCategory(catId)
		activeCat = catId
		grid:Clear()

		local list = LD_Chat.GetEmojisByCategory and LD_Chat.GetEmojisByCategory(catId) or {}
		local prefetchIds = {}

		for _, e in ipairs(list) do
			prefetchIds[#prefetchIds + 1] = e.id
			local btn = vgui.Create("DButton", grid)
			btn:SetSize(cell, cell)
			btn:SetText("")
			btn._entry = e
			btn:SetTooltip(":" .. e.id .. ":")

			btn.Paint = function(self, w, h)
				if self:IsHovered() then
					draw.RoundedBox(S(3), 0, 0, w, h, C.redSoft)
				end
				if LD_Chat.DrawEmoji then
					LD_Chat.DrawEmoji(self._entry, pad, pad, w - pad * 2, 255)
				else
					draw.SimpleText(self._entry.glyph or self._entry.id, "LD.Caption", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return true
			end
			btn.DoClick = function(self)
				surface.PlaySound("ui/buttonclick.wav")
				insertEmojiCode(self._entry)
			end
		end

		if #list == 0 then
			local empty = vgui.Create("DPanel", grid)
			empty:SetSize(S(260), S(40))
			empty.Paint = function(_, w, h)
				draw.SimpleText("Aucun emoji", "LD.Caption", w * 0.5, h * 0.5, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		-- Lazy: only this category
		if LD_Chat.PrefetchWebEmojiList then
			LD_Chat.PrefetchWebEmojiList(prefetchIds)
		end

		for _, tb in ipairs(tabBtns) do
			tb._active = (tb._catId == catId)
		end

		grid:InvalidateLayout(true)
		scroll:InvalidateLayout(true)
	end

	for _, cat in ipairs(cats) do
		local tb = vgui.Create("DButton", tabBar)
		tb:Dock(LEFT)
		tb:DockMargin(0, 0, S(2), 0)
		tb:SetText("")
		tb._catId = cat.id
		tb._label = cat.label
		tb._active = false
		surface.SetFont("LD.Caption")
		tb:SetWide(math.max(S(44), surface.GetTextSize(cat.label) + S(12)))
		tb.Paint = function(self, w, h)
			local active = self._active
			if active then
				draw.RoundedBox(S(3), 0, 0, w, h, C.redSoft)
				surface.SetDrawColor(C.red)
				surface.DrawRect(S(4), h - S(2), w - S(8), S(2))
			elseif self:IsHovered() then
				draw.RoundedBox(S(3), 0, 0, w, h, C.inset)
			end
			draw.SimpleText(self._label, "LD.Caption", w * 0.5, h * 0.5, active and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end
		tb.DoClick = function()
			surface.PlaySound("ui/buttonclick.wav")
			fillCategory(cat.id)
		end
		tabBtns[#tabBtns + 1] = tb
	end

	fillCategory(activeCat)
end

function LD_Chat.ClosePicker()
	closePicker()
end

