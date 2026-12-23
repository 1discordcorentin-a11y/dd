-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/vgui/cl_submit.lua
--[[-------------------------------------------

    Suggestions - give your players a voice!

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

	UI: LockDown LDUI (.cursor/DESIGN.md)

--]]-------------------------------------------
local SC = Suggestions.Client
local SL = Suggestions.Languages
local UI = _G.LDUI

local PC_COUNT_OK = Color(236, 234, 230)
local PC_COUNT_BAD = Color(194, 59, 59)

function Suggestions.Client.OpenSubmit(root, bEdit, intID, tblValues)
	if not UI then return end

	UI.CreateFonts()

	local S = UI.S
	local C = UI.C
	local tblAttachments = {}
	if tblValues and tblValues[3] then
		tblAttachments = table.Copy(tblValues[3])
	end

	local reopen = true
	local hubEmbedded = IsValid(root) and (root._hubEmbedded or (LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen()))

	local fr = UI.Frame({
		title = bEdit and SL:GetPhrase("Edit Suggestion") or SL:GetPhrase("New Suggestion"),
		overline = "SITE // SUGGESTIONS",
		wFrac = 0.32,
		hFrac = 0.58,
		minW = 420,
		minH = 480,
		maxW = 560,
		maxH = 720,
		footerH = 48,
		draggable = true,
		onClose = function()
			if hubEmbedded then
				-- Keep hub suggestions panel alive
				return
			end
			if IsValid(root) then
				root:Remove()
			end
			SC.ClearActiveMenu()
		end,
		onRemove = function()
			if not reopen then return end
			if hubEmbedded then
				-- Stay on hub suggestions route
				return
			end
			timer.Simple(0, function()
				SC:OpenPanel()
			end)
		end,
	})

	local host = fr._content
	host:DockPadding(S(12), S(8), S(12), S(8))

	local function makeField(parent, label, tall, multiline, maxL, minL, default, dockFill)
		local wrap = vgui.Create("DPanel", parent)
		if dockFill then
			wrap:Dock(FILL)
		else
			wrap:Dock(TOP)
			wrap:SetTall(S(tall))
		end
		wrap:DockMargin(0, 0, 0, S(10))
		wrap.Paint = function(this, intW, intH)
			draw.SimpleText(label, "LD.Caption", 0, 0, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local n = #this.Entry.Entry:GetValue()
			local col = (n <= maxL and n >= minL) and PC_COUNT_OK or PC_COUNT_BAD
			draw.SimpleText(n .. "/" .. maxL, "LD.Caption", intW, 0, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		local input = UI.Input(wrap, label)
		input:Dock(FILL)
		input:DockMargin(0, S(20), 0, 0)
		input.Entry:SetMultiline(multiline or false)
		if multiline then
			input.Entry:SetContentAlignment(7)
		end
		if default then
			input.Entry:SetValue(default)
		end

		wrap.Entry = input
		return input.Entry
	end

	local titleEntry = makeField(
		host,
		SL:GetPhrase("Title"),
		72,
		false,
		Suggestions.Config.MaxTitleLetters,
		Suggestions.Config.MinTitleLetters,
		tblValues and tblValues[1],
		false
	)

	local attachRow = vgui.Create("DPanel", host)
	attachRow:Dock(BOTTOM)
	attachRow:SetTall(S(36))
	attachRow:DockMargin(0, S(4), 0, 0)
	attachRow.Paint = function() end

	local attachInput
	local attachOpen = false

	local function refreshAttachLabel(btn)
		btn._label = SL:GetPhrase("Add Attachment") .. " (" .. #tblAttachments .. "/" .. Suggestions.Config.MaxAttachments .. ")"
	end

	local resetBtn = UI.GhostButton(attachRow, "↺", function()
		tblAttachments = {}
		if IsValid(attachRow.AddBtn) then
			refreshAttachLabel(attachRow.AddBtn)
		end
	end)
	resetBtn:Dock(RIGHT)
	resetBtn:SetWide(S(36))

	local addBtn = UI.Button(attachRow, SL:GetPhrase("Add Attachment") .. " (0/" .. Suggestions.Config.MaxAttachments .. ")", "secondary", function(btn)
		if attachOpen then return end
		attachOpen = true
		btn:SetVisible(false)
		resetBtn:SetVisible(false)

		local editor = vgui.Create("DPanel", attachRow)
		editor:Dock(FILL)
		editor.Paint = function(_, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.void)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
		end

		local function closeEditor()
			if IsValid(editor) then editor:Remove() end
			attachOpen = false
			btn:SetVisible(true)
			resetBtn:SetVisible(true)
			refreshAttachLabel(btn)
		end

		local close = UI.GhostButton(editor, "✕", closeEditor)
		close:Dock(RIGHT)
		close:SetWide(S(32))

		local accept = UI.GhostButton(editor, "✔", function()
			local url = attachInput.Entry:GetValue()
			if #tblAttachments >= Suggestions.Config.MaxAttachments then
				Suggestions:Notify(nil, string.format(SL:GetPhrase("Cant Add Attachment"), Suggestions.Config.MaxAttachments))
				return
			end
			if not (string.StartWith(url, "https://") or string.StartWith(url, "http://")) then
				Suggestions:Notify(nil, SL:GetPhrase("Valid URL"))
				return
			end
			tblAttachments[#tblAttachments + 1] = url
			closeEditor()
		end)
		accept:Dock(RIGHT)
		accept:SetWide(S(32))

		attachInput = UI.Input(editor, "https://...")
		attachInput:Dock(FILL)
		attachInput:DockMargin(S(4), S(4), S(4), S(4))
	end)
	addBtn:Dock(FILL)
	attachRow.AddBtn = addBtn
	refreshAttachLabel(addBtn)

	local descEntry = makeField(
		host,
		SL:GetPhrase("Description"),
		180,
		true,
		Suggestions.Config.MaxDescriptionLetters,
		Suggestions.Config.MinDescriptionLetters,
		tblValues and tblValues[2],
		true
	)

	local footer = fr._footer
	local send = UI.Button(footer, bEdit and SL:GetPhrase("Edit") or SL:GetPhrase("Submit"), "primary", function()
		local strTitle = titleEntry:GetValue()
		local strDesc = descEntry:GetValue()

		if #strTitle > Suggestions.Config.MaxTitleLetters or #strDesc > Suggestions.Config.MaxDescriptionLetters then
			Suggestions:Notify(nil, SL:GetPhrase("Too Long"))
			return
		end

		if #strTitle < Suggestions.Config.MinTitleLetters or #strDesc < Suggestions.Config.MinDescriptionLetters then
			Suggestions:Notify(nil, SL:GetPhrase("Too Short"))
			return
		end

		net.Start(bEdit and "Suggestions.Edit" or "Suggestions.Add")
			if bEdit then
				net.WriteUInt(intID, 12)
			end
			net.WriteString(strTitle)
			net.WriteString(strDesc)
			net.WriteString(util.TableToJSON(tblAttachments))
		net.SendToServer()

		fr:Close()
	end)
	send:Dock(RIGHT)
	send:SetWide(S(140))
	send:DockMargin(S(8), S(6), S(12), S(6))

	local cancel = UI.Button(footer, "ANNULER", "secondary", function()
		fr:Close()
	end)
	cancel:Dock(RIGHT)
	cancel:SetWide(S(110))
	cancel:DockMargin(0, S(6), 0, S(6))

	fr._reopen = function(enabled)
		reopen = enabled and true or false
	end

	return fr
end

