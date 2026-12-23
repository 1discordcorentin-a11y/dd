-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_history.lua
-- LD Chat · message history store + row factory
LD_Chat = LD_Chat or {}

local UI = _G.LDUI
local S = function(v) return UI.S(v) end
local C = UI.C

LD_Chat.History = LD_Chat.History or {}
LD_Chat.ByChannel = LD_Chat.ByChannel or { general = {}, dept = {}, admin = {} }
LD_Chat.MessageIndex = LD_Chat.MessageIndex or {}
LD_Chat.SelectedRow = LD_Chat.SelectedRow or nil

local ADMIN_COLOR = Color(180, 130, 220)
local ACTION_COLOR = Color(191, 157, 221)
local MODE_LABELS = {
	all = "[ALL]",
	hrp = "[HRP]",
	whisper = "[Chuchoter]",
	yell = "[Crier]",
}

-- @param msg table Message stored in the history
-- @return string|nil Label and Color|nil accent for the channel or speech mode
local function messageLabel(msg)
	local roomId = LD_Chat.ParseRoomId and LD_Chat.ParseRoomId(msg.channel)
	if roomId then
		local label = LD_Chat.GetRoomTagLabel and LD_Chat.GetRoomTagLabel(roomId) or ("[Groupe #" .. roomId .. "]")
		local accent = LD_Chat.GetRoomAccent and LD_Chat.GetRoomAccent(roomId) or C.gold
		return label, accent
	elseif msg.channel == "dept" then
		local category = msg.deptCategory
		return "[" .. (category and category ~= "" and category or "Dept") .. "]", (C.dept and C.dept.secu) or C.info or C.gold
	elseif msg.channel == "admin" then
		return "[Admin]", ADMIN_COLOR
	end

	local mode = string.lower(tostring(msg.mode or ""))
	local accent = mode == "all" and C.gold or (C.info or C.gold)
	return MODE_LABELS[mode], accent
end

function LD_Chat.FormatMessagePlain(msg)
	if not msg then return "" end
	if msg.kind == "system" or msg.kind == "action" then
		local label = msg.channel ~= "general" and messageLabel(msg)
		return (label and (label .. " ") or "") .. tostring(msg.text or "")
	end
	local bits = {}
	local label = messageLabel(msg)
	if label then bits[#bits + 1] = label end
	if msg.authorName and msg.authorName ~= "" then
		bits[#bits + 1] = msg.authorName
	end
	local head = table.concat(bits, " ")
	local body = tostring(msg.text or "")
	if head ~= "" and body ~= "" then
		return head .. ": " .. body
	end
	return head ~= "" and head or body
end

function LD_Chat.SelectMessageRow(row)
	if IsValid(LD_Chat.SelectedRow) and LD_Chat.SelectedRow ~= row then
		LD_Chat.SelectedRow._selected = false
	end
	LD_Chat.SelectedRow = row
	if IsValid(row) then
		row._selected = true
	end
end

function LD_Chat.CopySelectedMessage()
	local row = LD_Chat.SelectedRow
	if not IsValid(row) or not row._msg then return false end
	SetClipboardText(LD_Chat.FormatMessagePlain(row._msg))
	if UI.Toast then UI.Toast("Message copie", "ok", 1.2) end
	return true
end

local function maxHist()
	local cfg = LD_Chat.ServerCfg or LD_Chat.Config
	return cfg.MaxHistory or 120
end

function LD_Chat.GetChannelList(channel)
	LD_Chat.ByChannel[channel] = LD_Chat.ByChannel[channel] or {}
	return LD_Chat.ByChannel[channel]
end

local function normalizeChannel(ch)
	ch = tostring(ch or "general")
	if ch == "global" then return "general" end
	if ch == "team" then return "dept" end
	return ch
end
LD_Chat.NormalizeChannel = normalizeChannel

function LD_Chat.RemoveMessage(id)
	if not id then return end
	LD_Chat.MessageIndex[id] = nil
	for ch, list in pairs(LD_Chat.ByChannel or {}) do
		for i = #list, 1, -1 do
			if list[i] and list[i].id == id then
				table.remove(list, i)
			end
		end
	end
end

function LD_Chat.PushMessage(msg)
	if not msg or not msg.id then return end
	msg.channel = normalizeChannel(msg.channel)
	if msg.channel == "dept" and msg.deptCategory ~= LD_Chat.GetDepartmentCategory(LocalPlayer()) then return end
	if LD_Chat.MessageIndex[msg.id] then return end

	-- Replace optimistic local echo with the authoritative server message
	local pending = LD_Chat._pendingEcho
	if pending and pending.id and pending.id ~= msg.id then
		local lp = LocalPlayer()
		local sameAuthor = (IsValid(msg.authorEnt) and msg.authorEnt == lp)
			or (msg.authorSteam ~= "" and IsValid(lp) and msg.authorSteam == lp:SteamID64())
		if sameAuthor and msg.text == pending.text and msg.channel == pending.channel then
			LD_Chat.RemoveMessage(pending.id)
			LD_Chat._pendingEcho = nil
		end
	end

	LD_Chat.MessageIndex[msg.id] = msg
	local list = LD_Chat.GetChannelList(msg.channel)
	list[#list + 1] = msg
	local general = LD_Chat.GetChannelList("general")
	if msg.channel ~= "general" then
		general[#general + 1] = msg
	end

	while #list > maxHist() do
		local old = table.remove(list, 1)
		if not table.HasValue(general, old) then LD_Chat.MessageIndex[old.id] = nil end
	end
	while #general > maxHist() do
		local old = table.remove(general, 1)
		if old.channel == "general" or not table.HasValue(LD_Chat.GetChannelList(old.channel), old) then
			LD_Chat.MessageIndex[old.id] = nil
		end
	end

	hook.Run("LD_Chat_Message", msg)
end

--- Supprime des deux historiques les messages des départements devenus inaccessibles.
-- @param category string|nil Département actuellement accessible
function LD_Chat.PurgeDepartmentHistory(category)
	local list = LD_Chat.GetChannelList("dept")
	for i = #list, 1, -1 do
		local msg = list[i]
		if msg.deptCategory ~= category then
			LD_Chat.RemoveMessage(msg.id)
		end
	end
end

function LD_Chat.FindMessage(id)
	return LD_Chat.MessageIndex[id]
end

local SCRATCH = Color(255, 255, 255, 255)

function LD_Chat.CreateMessageRow(parent, msg, opts)
	opts = opts or {}
	local fadeTime = (LD_Chat.ServerCfg and LD_Chat.ServerCfg.FadeTime) or LD_Chat.Config.FadeTime or 12
	local showTs = (LD_Chat.ServerCfg and LD_Chat.ServerCfg.ShowTimestamps) ~= false
	local enableReply = (LD_Chat.ServerCfg and LD_Chat.ServerCfg.EnableReply) ~= false
	local gifH = (LD_Chat.ServerCfg and LD_Chat.ServerCfg.GIFMaxHeight) or LD_Chat.Config.GIFMaxHeight or 96
	local fullLine = msg.kind == "system" or msg.kind == "action"
	local fullLineFont = msg.kind == "action" and "LD.Body" or "LD.Small"
	local mirrored = opts.channel == "general" and msg.channel ~= "general"
	local channelLabel, channelColor = messageLabel(msg)

	-- Always parent to the scroll canvas so Dock TOP order stays consistent
	local host = parent
	if IsValid(parent) and parent.GetCanvas then
		local canvas = parent:GetCanvas()
		if IsValid(canvas) then host = canvas end
	end

	local row = vgui.Create("DButton", host)
	row:SetText("")
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, S(2))
	row._msg = msg
	row._born = CurTime()
	row._hover = 0
	row._segments = nil
	row._segmentLayout = {}
	row._gifMat = nil
	row._noFade = opts.noFade and true or false
	row._selected = false

	if fullLine then
		local color = msg.kind == "action" and ACTION_COLOR or C.warn
		row._fullLineSegments = {}
		if mirrored and channelLabel then
			row._fullLineSegments[1] = { type = "text", text = channelLabel .. " ", col = channelColor }
		end
		row._fullLineSegments[#row._fullLineSegments + 1] = { type = "text", text = msg.text or "", col = color }
	elseif msg.kind == "gif" and LD_Chat.IsAllowedGifUrl(msg.text) then
		row._gifUrl = msg.text
	else
		local bodyColor = C.text
		if mirrored and channelColor then
			bodyColor = Color(Lerp(0.55, C.text.r, channelColor.r), Lerp(0.55, C.text.g, channelColor.g), Lerp(0.55, C.text.b, channelColor.b))
		end
		row._segments = LD_Chat.ParseRichText(msg.text, bodyColor)
	end

	-- Width of [mode] time tag title Name:  (body starts right after, same line)
	local function prefixWidth(openChat, modeLabel)
		local w = 0
		surface.SetFont("LD.Caption")
		if modeLabel then w = w + surface.GetTextSize(modeLabel) + S(6) end
		if showTs and openChat then
			w = w + surface.GetTextSize(os.date("%H:%M", msg.stamp or os.time())) + S(6)
		end
		local tag = LD_Chat.GetTag(msg.usergroup)
		if tag and tag.tag ~= "" then
			w = w + surface.GetTextSize(tag.tag) + S(6)
		end
		if msg.title and msg.title ~= "" then
			w = w + surface.GetTextSize(msg.title) + S(6)
		end
		surface.SetFont("LD.Subhead")
		w = w + surface.GetTextSize(msg.authorName or "?")
		surface.SetFont("LD.Body")
		w = w + surface.GetTextSize(": ")
		return w
	end

	row.PerformLayout = function(self, w)
		self._layoutWidth = w
		local pad = 4
		local openChat = self._noFade and true or false
		local preW = not fullLine and prefixWidth(openChat, messageLabel(msg)) or 0
		local contentW = w
		if not openChat then
			-- Use the same compact width for sizing and painting the HUD message.
			surface.SetFont(fullLine and fullLineFont or "LD.Body")
			local body = msg.text or ""
			if fullLine and mirrored and channelLabel then body = channelLabel .. " " .. body end
			local bodyW = surface.GetTextSize(body)
			if not fullLine then
				bodyW = math.min(bodyW, math.max(S(40), S(280) - preW))
			end
			contentW = math.min(w, S(320), math.max(S(72), preW + bodyW + pad * 2 + S(8)))
			self._hudBgW = contentW
		end
		local wrapW = math.max(8, contentW - pad * 2)
		self._wrapW = wrapW
		self._prefixW = preW
		self._contentPad = pad
		local h = math.max(pad, S(3))

		if msg.replyPreview and msg.replyPreview ~= "" then
			h = h + S(18)
		end

		if fullLine then
			local bodyH = math.max(S(14), LD_Chat.MeasureSegments(self._fullLineSegments, wrapW, fullLineFont))
			h = h + bodyH + pad + 2
		elseif msg.kind == "gif" then
			local metaH = S(18)
			local bodyY = pad + (msg.replyPreview and msg.replyPreview ~= "" and S(18) or 0)
			h = h + metaH + S(gifH) + pad
			if not IsValid(self._gifHtml) and self._gifUrl then
				local html = vgui.Create("DHTML", self)
				self._gifHtml = html
				html:SetMouseInputEnabled(false)
				html:SetKeyboardInputEnabled(false)
				html:SetHTML(string.format(
					[[<html><body style="margin:0;background:transparent;overflow:hidden;">
					<img src="%s" style="width:100%%;height:100%%;object-fit:contain;"/></body></html>]],
					string.gsub(self._gifUrl, '"', "%%22")
				))
			end
			if IsValid(self._gifHtml) then
				local gh = S(gifH)
				local gw = math.min(wrapW, S(180))
				self._gifHtml:SetPos(pad, bodyY + metaH)
				self._gifHtml:SetSize(gw, gh)
			end
		else
			local segs = self._segments or {}
			local bodyH = LD_Chat.MeasureSegments(segs, wrapW, "LD.Body", preW)
			bodyH = math.max(S(14), bodyH)
			h = h + S(1) + bodyH + pad + 2
		end

		self:SetTall(math.max(S(22), h))
	end

	row.Think = function(self)
		local tgt = self:IsHovered() and 1 or 0
		self._hover = Lerp(FrameTime() * 14, self._hover, tgt)
		if IsValid(self._gifHtml) then
			local pad = S(8)
			local y = S(4)
			if msg.replyPreview and msg.replyPreview ~= "" then y = y + S(18) end
			y = y + S(20)
			self._gifHtml:SetPos(pad, y)
			self._gifHtml:SetAlpha(255)
		end
	end

	row.Paint = function(self, w, h)
		local open = self._noFade
		-- Open shell history never fades; only the closed HUD strip does
		local alpha = 255
		if not open then
			local age = CurTime() - (self._born or CurTime())
			local fade = fadeTime
			if age > fade then
				alpha = math.floor(255 * math.max(0, 1 - (age - fade) / 2))
			end
			if alpha <= 0 then return true end
		end

		if self._layoutWidth ~= w then self:PerformLayout(w) end
		local pad, maxW = self._contentPad, self._wrapW
		local x, y = pad, S(3)
		local modeLabel, modeCol = messageLabel(msg)

		if open and self._selected then
			surface.SetDrawColor(194, 59, 59, 28)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(194, 59, 59, 160)
			surface.DrawRect(0, 0, S(2), h)
		elseif self._hover > 0.02 and open then
			surface.SetDrawColor(255, 248, 240, math.floor(5 * self._hover))
			surface.DrawRect(0, 0, w, h)
		elseif not open then
			surface.SetDrawColor(0, 0, 0, math.floor(48 * (alpha / 255)))
			surface.DrawRect(0, 0, self._hudBgW, h)
		end

		if fullLine then
			LD_Chat.DrawSegments(self._fullLineSegments, x, y, maxW, fullLineFont, alpha, nil, self._segmentLayout)
			return true
		end

		if msg.replyPreview and msg.replyPreview ~= "" then
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor(140 * (alpha / 255)))
			surface.DrawRect(x, y, S(2), S(12))
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.muted.r, C.muted.g, C.muted.b, alpha
			draw.SimpleText(UI.Truncate(msg.replyPreview, "LD.Caption", maxW - S(8)), "LD.Caption", x + S(8), y, SCRATCH, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + S(16)
		end

		-- Soft shadow when HUD-only (no shell) for readability on transparent bg
		local function ink(text, font, ix, iy, col)
			if not open then
				local sa = math.floor((col.a or 255) * 0.55)
				draw.SimpleText(text, font, ix + 1, iy + 1, Color(0, 0, 0, sa), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
			return draw.SimpleText(text, font, ix, iy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		-- [ALL] OWNER Raven: message…  (body continues on the same line)
		local px = x
		if modeLabel then
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = modeCol.r, modeCol.g, modeCol.b, math.floor(alpha * 0.95)
			px = px + ink(modeLabel, "LD.Caption", px, y + S(2), SCRATCH) + S(6)
		end
		if showTs and open then
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.dim.r, C.dim.g, C.dim.b, alpha
			px = px + ink(os.date("%H:%M", msg.stamp or os.time()), "LD.Caption", px, y + S(2), SCRATCH) + S(6)
		end
		local tag = LD_Chat.GetTag(msg.usergroup)
		if tag and tag.tag ~= "" then
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = tag.r or 194, tag.g or 59, tag.b or 59, alpha
			px = px + ink(tag.tag, "LD.Caption", px, y + S(2), SCRATCH) + S(6)
		end
		if msg.title and msg.title ~= "" then
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.gold.r, C.gold.g, C.gold.b, alpha
			px = px + ink(msg.title, "LD.Caption", px, y + S(2), SCRATCH) + S(6)
		end
		SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.text.r, C.text.g, C.text.b, alpha
		px = px + ink(msg.authorName or "?", "LD.Subhead", px, y, SCRATCH)
		SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.dim.r, C.dim.g, C.dim.b, alpha
		px = px + ink(": ", "LD.Body", px, y + S(1), SCRATCH)
		local prefixW = math.max(0, px - x)
		if self._prefixW ~= prefixW then self:InvalidateLayout() end
		self._prefixW = prefixW

		if msg.kind == "gif" then
			if not IsValid(self._gifHtml) then
				SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.muted.r, C.muted.g, C.muted.b, alpha
				ink("[GIF]", "LD.Small", px, y + S(1), SCRATCH)
			end
		else
			LD_Chat.DrawSegments(self._segments, x, y + S(1), maxW, "LD.Body", alpha, px, self._segmentLayout)
		end

		return true
	end

	row.DoClick = function(self)
		if not LD_Chat.IsOpen or not LD_Chat.IsOpen() then return end
		LD_Chat.SelectMessageRow(self)
		local mx, my = self:LocalCursorPos()
		if self._segments then
			local url = LD_Chat.HitTestUrl(
				self._segments,
				mx - (self._contentPad or S(8)),
				my - S(4),
				self._wrapW or (self:GetWide() - S(16)),
				"LD.Body",
				self._prefixW or 0
			)
			if url then
				gui.OpenURL(url)
				return
			end
		end
	end

	row.DoRightClick = function(self)
		if not LD_Chat.IsOpen or not LD_Chat.IsOpen() then return end
		LD_Chat.SelectMessageRow(self)
		local menu = DermaMenu()
		if enableReply then
			menu:AddOption("Repondre", function()
				if LD_Chat.SetReplyTarget then LD_Chat.SetReplyTarget(msg) end
			end):SetIcon("icon16/arrow_undo.png")
		end
		menu:AddOption("Copier", function()
			LD_Chat.CopySelectedMessage()
		end):SetIcon("icon16/page_copy.png")
		if msg.kind == "gif" then
			menu:AddOption("Ouvrir le GIF", function()
				gui.OpenURL(msg.text)
			end):SetIcon("icon16/picture.png")
		end
		menu:Open()
	end

	return row
end

function LD_Chat.GetScrollContentWidth(scroll)
	if not IsValid(scroll) then return 400 end
	local w = scroll:GetWide()
	local bar = scroll:GetVBar()
	if IsValid(bar) and bar.Enabled then
		w = w - bar:GetWide()
	end
	return math.max(8, w)
end

--- Conserve le bas de l'historique visible quand les lignes ou la zone de saisie changent de taille.
-- @param scroll Panel DScrollPanel de l'historique
function LD_Chat.KeepHistoryAtBottom(scroll)
	local performLayout = scroll.PerformLayoutInternal
	scroll.PerformLayoutInternal = function(self)
		local bar = self:GetVBar()
		local followBottom = not bar.Enabled or bar:GetScroll() >= bar.CanvasSize - 1
		performLayout(self)
		-- Le layout natif peut recalculer la hauteur du canvas après avoir dimensionné la barre.
		local canvasH = self:GetCanvas():GetTall()
		local viewH = self:GetTall()
		local sizeChanged = bar.BarSize ~= viewH or bar.CanvasSize ~= math.max(canvasH - viewH, 1)
		if sizeChanged then bar:SetUp(viewH, canvasH) end
		if followBottom then
			bar:SetScroll(bar.CanvasSize)
		elseif sizeChanged then
			bar:SetScroll(bar:GetScroll())
		end
	end
end

function LD_Chat.EnsureScrollBottomPad(scroll)
	if not IsValid(scroll) then return end
	if IsValid(scroll._ldBottomPad) then
		scroll._ldBottomPad:Remove()
		scroll._ldBottomPad = nil
	end
	local host = scroll
	if scroll.GetCanvas then
		local canvas = scroll:GetCanvas()
		if IsValid(canvas) then host = canvas end
	end
	local spacer = vgui.Create("DPanel", host)
	scroll._ldBottomPad = spacer
	spacer:Dock(TOP)
	spacer:SetTall(S(10))
	spacer.Paint = function() end
end

function LD_Chat.ScrollToBottom(scroll, instant)
	if not IsValid(scroll) then return end
	local canvas = scroll:GetCanvas()
	if IsValid(canvas) then canvas:InvalidateLayout(true) end
	scroll:InvalidateLayout(true)
	local bar = scroll:GetVBar()
	if IsValid(bar) then bar:SetScroll(bar.CanvasSize) end
end

function LD_Chat.RebuildHistoryPanel(scroll, channel, opts)
	opts = opts or {}
	if not IsValid(scroll) then return end
	scroll:Clear()
	scroll._ldBottomPad = nil
	channel = normalizeChannel(channel)
	local list = LD_Chat.GetChannelList(channel)
	local cw = LD_Chat.GetScrollContentWidth(scroll)
	local rowOpts = {
		noFade = opts.noFade and true or false,
		channel = channel,
	}
	for _, msg in ipairs(list) do
		local row = LD_Chat.CreateMessageRow(scroll, msg, rowOpts)
		if IsValid(row) then
			row:SetWide(cw)
			if row.PerformLayout then
				row:PerformLayout(cw, row:GetTall())
			end
		end
	end
	LD_Chat.EnsureScrollBottomPad(scroll)
	LD_Chat.ScrollToBottom(scroll, opts.instantScroll == true)
end

-- Append a single row without clearing (used for live updates)
function LD_Chat.AppendHistoryRow(scroll, msg, opts)
	opts = opts or {}
	if not IsValid(scroll) or not msg then return nil end
	if IsValid(scroll._ldBottomPad) then
		scroll._ldBottomPad:Remove()
		scroll._ldBottomPad = nil
	end
	local cw = LD_Chat.GetScrollContentWidth(scroll)
	local row = LD_Chat.CreateMessageRow(scroll, msg, opts)
	if IsValid(row) then
		row:SetWide(cw)
		if row.PerformLayout then
			row:PerformLayout(cw, row:GetTall())
		end
	end
	LD_Chat.EnsureScrollBottomPad(scroll)
	LD_Chat.ScrollToBottom(scroll, true)
	return row
end

