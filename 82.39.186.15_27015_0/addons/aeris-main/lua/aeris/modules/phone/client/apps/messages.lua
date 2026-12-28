-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/messages.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local KIND = Phone.KIND
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local ROW = 78
local LIST_BOTTOM = Screen.H - Screen.Bottom
local COMPOSER = 66
local BUBBLE_WIDTH = 236
local BUBBLE_FONT = 16
local LINE = 21
local PHOTO_WIDTH, PHOTO_HEIGHT = 180, 240
local GAP_SECONDS = 600
local MINE = Color(255, 118, 84)

function D.Preview(tMessage)
	local sText = tMessage.body
	if tMessage.kind == KIND.PHOTO then sText = "Photo" end
	if tMessage.kind == KIND.CALL then sText = tMessage.body == "missed" and "Appel manqué" or "Appel" end
	if tMessage.from == Phone.State.number and tMessage.kind ~= KIND.CALL then sText = "Vous : " .. sText end

	return sText
end

local function DrawRow(tThread, y)
	local tLast = tThread.last
	local sName = Phone:GetName(tThread.number)
	local bUnread = tThread.unread > 0
	local bClicked, bHovered = Screen:Button("thread" .. tThread.number, 0, y, Screen.W, ROW)
	if bHovered then D.Box(0, 0, y, Screen.W, ROW, C.press) end

	D.Avatar(sName, tThread.number, 44, y + ROW / 2, 54)
	D.Text(D.Fit(sName, 18, "Bold", 220), 18, "Bold", 84, y + 17, C.text)
	D.Text(D.Fit(D.Preview(tLast), 15, "Medium", 250), 15, "Medium", 84, y + 42, bUnread and C.text or C.muted)
	D.Text(D.ShortDate(tLast.at), 13, "Medium", 382, y + 20, C.muted, TEXT_ALIGN_RIGHT)
	D.Box(0, 84, y + ROW - 1, Screen.W - 84, 1, C.line)
	if bUnread then
		D.Circle(370, y + 52, 24, C.accent)
		D.Text(tThread.unread, 13, "Bold", 370, y + 52, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if bClicked then Screen:Open("thread", {number = tThread.number}) end
end

Phone:RegisterApp("messages", {
	Draw = function()
		D.Background()
		local tThreads = Phone:GetThreads().list
		if #tThreads == 0 then D.Empty("messages", "Aucun message") end

		local iTop = D.HeaderBottom
		local iHeight = LIST_BOTTOM - iTop
		local flOffset = Screen:Scroll("messages", 0, iTop, Screen.W, iHeight, #tThreads * ROW)
		D.PushClip(0, iTop, Screen.W, iHeight)
		for i, tThread in ipairs(tThreads) do
			local y = iTop + (i - 1) * ROW - flOffset
			if y > iTop - ROW and y < LIST_BOTTOM then DrawRow(tThread, y) end
		end
		D.PopClip()

		if D.Header("Messages", "plus") then Screen:Open("contacts", {pick = true}) end
	end,
})

local function GetHeight(tMessage, tPrevious)
	local bGap = not tPrevious or tMessage.at - tPrevious.at > GAP_SECONDS
	local iHeight = bGap and 34 or 0
	if tMessage.kind == KIND.CALL then return iHeight + 38, bGap end
	if tMessage.kind == KIND.PHOTO then return iHeight + PHOTO_HEIGHT + 10, bGap end

	return iHeight + #D.Wrap(tMessage.body, BUBBLE_FONT, "Medium", BUBBLE_WIDTH) * LINE + 26, bGap
end

local function DrawPhoto(tMessage, x, y)
	local mPhoto = Phone.Photos:GetReceived(tMessage.photo)
	D.Box(18, x, y, PHOTO_WIDTH, PHOTO_HEIGHT, C.line)
	if not mPhoto then
		D.Icon("photos", x + PHOTO_WIDTH / 2, y + PHOTO_HEIGHT / 2, 54, C.hint)
		return
	end

	D.Material(18, x, y, PHOTO_WIDTH, PHOTO_HEIGHT, mPhoto)
	if Screen:Button("photo" .. tMessage.id, x, y, PHOTO_WIDTH, PHOTO_HEIGHT) then
		Screen:Open("photo", {received = tMessage.photo})
	end
end

local function DrawCall(tMessage, bMine, y)
	local bMissed = tMessage.body == "missed"
	local sText = bMissed and (bMine and "Appel sans réponse" or "Appel manqué")
		or "Appel · " .. D.Duration(tonumber(tMessage.body))
	local flWidth = D.TextWidth(sText, 14, "SemiBold")
	D.Icon(bMine and "out" or "in", 200 - flWidth / 2 - 14, y + 16, 15, bMissed and C.red or C.green)
	D.Text(sText, 14, "SemiBold", 200, y + 16, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawText(tMessage, bMine, y)
	local tLines = D.Wrap(tMessage.body, BUBBLE_FONT, "Medium", BUBBLE_WIDTH)
	local flWidth = 0
	for _, sLine in ipairs(tLines) do
		flWidth = math.max(flWidth, D.TextWidth(sLine, BUBBLE_FONT, "Medium"))
	end

	flWidth = math.max(flWidth + 28, 44)
	local x = bMine and Screen.W - 14 - flWidth or 14
	D.Box(18, x, y, flWidth, #tLines * LINE + 18, bMine and MINE or C.card, bMine and Argon.RNDX.NO_BR or Argon.RNDX.NO_BL)
	for i, sLine in ipairs(tLines) do
		D.Text(sLine, BUBBLE_FONT, "Medium", x + 14, y + 8 + (i - 1) * LINE, bMine and C.white or C.text)
	end
end

local function DrawMessage(tMessage, bGap, y)
	local bMine = tMessage.from == Phone.State.number
	if bGap then
		local sDay = os.date("%Y%j", tMessage.at) == os.date("%Y%j") and "Aujourd'hui" or D.LongDate(tMessage.at)
		D.Text(sDay .. ", " .. os.date("%H:%M", tMessage.at), 13, "Medium", 200, y + 10, C.muted, TEXT_ALIGN_CENTER)
		y = y + 34
	end

	if tMessage.kind == KIND.CALL then
		DrawCall(tMessage, bMine, y)
	elseif tMessage.kind == KIND.PHOTO then
		DrawPhoto(tMessage, bMine and Screen.W - 14 - PHOTO_WIDTH or 14, y)
	else
		DrawText(tMessage, bMine, y)
	end
end

local function DrawConversation(sNumber, iTop, iHeight)
	local tThread = Phone:GetThreads().byNumber[sNumber]
	if not tThread then
		D.Empty("messages", "Écrivez le premier message")
		return
	end

	local tMessages = tThread.messages
	local tHeights, tGaps, flTotal = {}, {}, 20
	for i, tMessage in ipairs(tMessages) do
		tHeights[i], tGaps[i] = GetHeight(tMessage, tMessages[i - 1])
		flTotal = flTotal + tHeights[i]
	end

	local tLast = tMessages[#tMessages]
	local bSeen = tLast.read and tLast.from == Phone.State.number and tLast.kind ~= KIND.CALL
	if bSeen then flTotal = flTotal + 18 end

	local flOffset = Screen:Scroll("thread" .. sNumber, 0, iTop, Screen.W, iHeight, flTotal, true)
	local y = iTop + 12 - flOffset + math.max(iHeight - flTotal, 0)
	D.PushClip(0, iTop, Screen.W, iHeight)
	for i, tMessage in ipairs(tMessages) do
		if y + tHeights[i] > iTop and y < iTop + iHeight then DrawMessage(tMessage, tGaps[i], y) end
		y = y + tHeights[i]
	end

	if bSeen then D.Text("Lu", 13, "SemiBold", Screen.W - 18, y - 3, C.muted, TEXT_ALIGN_RIGHT) end
	D.PopClip()
end

local function DrawComposer(sNumber)
	local y = LIST_BOTTOM - COMPOSER
	D.Box(0, 0, y, Screen.W, COMPOSER + Screen.Bottom, C.card)
	D.Box(0, 0, y, Screen.W, 1, C.line)
	if D.IconButton("attach", "photos", 34, y + 34, 46, nil, C.muted) then
		Screen:Open("photos", {sendTo = sNumber})
	end

	local sText, bSubmitted = D.Field("message", 62, y + 11, 274, 46, {
		placeholder = "Message",
		max = CFG.MaxMessageLength,
	})
	local bEmpty = string.Trim(sText) == ""
	local bClicked = D.IconButton("send", "send", 366, y + 34, 46, bEmpty and C.line or C.accent)
	if bEmpty or not bClicked and not bSubmitted then return end

	Phone:SendMessage(sNumber, sText)
	D.ClearField("message")
end

Phone:RegisterApp("thread", {
	Draw = function(tPage)
		D.Background()
		local iTop = D.HeaderBottom
		DrawConversation(tPage.number, iTop, LIST_BOTTOM - COMPOSER - iTop)
		if Phone.Photos:IsSending() then
			D.Box(15, 125, LIST_BOTTOM - COMPOSER - 40, 150, 30, C.veil)
			D.Text("Envoi de la photo…", 14, "SemiBold", 200, LIST_BOTTOM - COMPOSER - 25, C.white, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end

		DrawComposer(tPage.number)
		if D.Header(Phone:GetName(tPage.number), "phone") then Phone:StartCall(tPage.number) end
		if Screen:Button("thread-name", 56, Screen.Top, 270, 56) then
			Screen:Open("contact", {number = tPage.number})
		end

		if not Screen.bPassive then Phone:MarkRead(tPage.number) end
	end,
})

