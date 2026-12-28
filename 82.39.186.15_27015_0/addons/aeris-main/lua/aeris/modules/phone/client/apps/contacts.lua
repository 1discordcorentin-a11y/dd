-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/contacts.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local KIND = Phone.KIND
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local ROW = 70
local LIST_BOTTOM = Screen.H - Screen.Bottom
local KEYS = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "<"}

local function Pick(tPage, sNumber)
	if tPage.photo then
		if not Phone.Photos:Send(tPage.photo, sNumber) then return end
		Screen:Replace("thread", {number = sNumber})
	elseif tPage.pick then
		Screen:Replace("thread", {number = sNumber})
	else
		Screen:Open("contact", {number = sNumber})
	end
end

local function DrawContactRow(tPage, tContact, y)
	local bCall = not tPage.pick and D.IconButton("call" .. tContact.number, "phone", 364, y + ROW / 2, 42, nil, C.green)
	local bWrite = not tPage.pick
		and D.IconButton("write" .. tContact.number, "messages", 316, y + ROW / 2, 42, nil, C.blue)
	local bClicked, bHovered = Screen:Button("contact" .. tContact.number, 0, y, tPage.pick and Screen.W or 290, ROW)
	if bHovered then D.Box(0, 0, y, Screen.W, ROW, C.press) end

	D.Avatar(tContact.name, tContact.number, 42, y + ROW / 2, 48)
	D.Text(D.Fit(tContact.name, 18, "Bold", 205), 18, "Bold", 78, y + 14, C.text)
	D.Text(Phone:FormatNumber(tContact.number), 14, "Medium", 78, y + 38, C.muted)
	D.Box(0, 78, y + ROW - 1, Screen.W - 78, 1, C.line)

	if bCall then return Phone:StartCall(tContact.number) end
	if bWrite then return Screen:Open("thread", {number = tContact.number}) end
	if bClicked then Pick(tPage, tContact.number) end
end

Phone:RegisterApp("contacts", {
	Draw = function(tPage)
		D.Background()
		local tContacts = Phone:GetContacts()
		local iTop = D.HeaderBottom + 66
		if #tContacts == 0 then D.Empty("contacts", "Aucun contact") end

		local iHeight = LIST_BOTTOM - iTop
		local flOffset = Screen:Scroll("contacts", 0, iTop, Screen.W, iHeight, #tContacts * ROW)
		D.PushClip(0, iTop, Screen.W, iHeight)
		for i, tContact in ipairs(tContacts) do
			local y = iTop + (i - 1) * ROW - flOffset
			if y > iTop - ROW and y < LIST_BOTTOM then DrawContactRow(tPage, tContact, y) end
		end
		D.PopClip()

		if D.TextButton("nearby", "Échanger avec un dresseur proche", 14, D.HeaderBottom + 10, 372, 46, C.card, C.accent,
			"share") then
			Screen:Open("nearby")
		end

		if D.Header(tPage.photo and "Envoyer à…" or tPage.pick and "Nouveau message" or "Contacts", "plus") then
			Screen:Open("contact_edit")
		end
	end,
})

local function ActionButton(sId, sIcon, sLabel, x, y, cColor)
	local bClicked = D.IconButton(sId, sIcon, x, y, 60, cColor)
	D.Text(sLabel, 14, "SemiBold", x, y + 38, C.text, TEXT_ALIGN_CENTER)

	return bClicked
end

Phone:RegisterApp("contact", {
	Draw = function(tPage)
		D.Background()
		local sNumber = tPage.number
		local sName = Phone:GetName(sNumber)
		local bKnown = Phone:IsContact(sNumber)

		D.Avatar(sName, sNumber, 200, 200, 128)
		D.Text(D.Fit(sName, 28, "Bold", 350), 28, "Bold", 200, 280, C.text, TEXT_ALIGN_CENTER)
		D.Text("N° " .. Phone:FormatNumber(sNumber), 17, "Medium", 200, 318, C.muted, TEXT_ALIGN_CENTER)

		if ActionButton("contact-write", "messages", "Message", 120, 400, C.blue) then
			Screen:Replace("thread", {number = sNumber})
		end

		if ActionButton("contact-call", "phone", "Appeler", 200, 400, C.green) then Phone:StartCall(sNumber) end
		if ActionButton("contact-edit", bKnown and "edit" or "plus", bKnown and "Modifier" or "Ajouter", 280, 400,
			C.accent) then
			Screen:Open("contact_edit", {number = sNumber, fields = {name = bKnown and sName or ""}})
		end

		if bKnown then
			local bConfirm = (tPage.confirm or 0) > CurTime()
			local sText = bConfirm and "Appuyer encore pour supprimer" or "Supprimer le contact"
			if D.TextButton("contact-delete", sText, 50, 500, 300, 48, bConfirm and C.red or C.card,
				bConfirm and C.white or C.red, "trash") then
				if bConfirm then
					Phone:SaveContact(sNumber, "")
					Screen:Close()
				end

				tPage.confirm = CurTime() + 3
			end
		end

		D.Header("Contact")
	end,
})

Phone:RegisterApp("contact_edit", {
	Draw = function(tPage)
		D.Background()
		D.Icon("contacts", 200, 180, 90, C.hint)
		D.Text("Nom", 15, "SemiBold", 36, 256, C.muted)
		local sName, bNameDone = D.Field("name", 30, 280, 340, 50, {
			placeholder = "Nom du dresseur",
			max = CFG.MaxNameLength,
			color = C.card,
		})

		D.Text("Numéro", 15, "SemiBold", 36, 350, C.muted)
		local sNumber, bNumberDone = tPage.number, false
		if sNumber then
			D.Text(Phone:FormatNumber(sNumber), 20, "Bold", 36, 378, C.text)
		else
			sNumber, bNumberDone = D.Field("number", 30, 374, 340, 50, {
				placeholder = string.rep("0", CFG.NumberDigits),
				max = CFG.NumberDigits + 2,
				color = C.card,
			})
			sNumber = string.gsub(sNumber, "%s", "")
		end

		local bValid = string.Trim(sName) ~= "" and string.match(sNumber, "^%d+$") and #sNumber == CFG.NumberDigits
		local bClicked = D.TextButton("contact-save", "Enregistrer", 30, 460, 340, 52, bValid and C.accent or C.line,
			bValid and C.white or C.muted, "check")
		D.Header(tPage.number and "Modifier le contact" or "Nouveau contact")
		if not bValid or not bClicked and not bNameDone and not bNumberDone then return end

		Phone:SaveContact(sNumber, sName)
		Screen:Close()
	end,
})

local function GetNearby()
	local ply = LocalPlayer()
	local flLimit = CFG.ShareDistance * CFG.ShareDistance
	local tNearby = {}
	for _, pOther in player.Iterator() do
		if pOther == ply or pOther:GetCharacterType() ~= "trainer" or not pOther:Alive() then continue end
		if pOther:GetPos():DistToSqr(ply:GetPos()) <= flLimit then tNearby[#tNearby + 1] = pOther end
	end

	return tNearby
end

Phone:RegisterApp("nearby", {
	Draw = function(tPage)
		D.Background()
		local tNearby = GetNearby()
		if #tNearby == 0 then D.Empty("share", "Aucun dresseur à proximité") end

		for i, pOther in ipairs(tNearby) do
			local y = D.HeaderBottom + 12 + (i - 1) * 78
			if y > LIST_BOTTOM - 70 then break end

			local bSent = tPage[pOther] and tPage[pOther] > CurTime()
			D.Card(18, 14, y, 372, 66)
			D.Icon("contacts", 46, y + 33, 34, C.accent)
			D.Text(D.Fit(pOther:Nick(), 17, "Bold", 170), 17, "Bold", 76, y + 33, C.text, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
			if D.TextButton("nearby" .. pOther:EntIndex(), bSent and "Proposé" or "Échanger", 258, y + 13, 116, 40,
				bSent and C.line or C.accent, bSent and C.muted or C.white) and not bSent then
				tPage[pOther] = CurTime() + CFG.ShareTimeout
				net.Start("Aeris:Phone:Share")
				net.WriteEntity(pOther)
				net.SendToServer()
			end
		end

		D.Header("À proximité")
	end,
})

local function GetRecents()
	local tRecents = {}
	for i = #Phone.State.messages, 1, -1 do
		local tMessage = Phone.State.messages[i]
		if tMessage.kind == KIND.CALL then tRecents[#tRecents + 1] = tMessage end
	end

	return tRecents
end

local function DrawRecents()
	local tRecents = GetRecents()
	if #tRecents == 0 then D.Empty("clock", "Aucun appel récent") end

	local iTop, iBottom = D.HeaderBottom, LIST_BOTTOM - 62
	local flOffset = Screen:Scroll("recents", 0, iTop, Screen.W, iBottom - iTop, #tRecents * ROW)
	D.PushClip(0, iTop, Screen.W, iBottom - iTop)
	for i, tCall in ipairs(tRecents) do
		local y = iTop + (i - 1) * ROW - flOffset
		if y > iTop - ROW and y < iBottom then
			local bMine, bMissed = tCall.from == Phone.State.number, tCall.body == "missed"
			local sNumber = Phone:GetPeer(tCall)
			local sName = Phone:GetName(sNumber)
			local bCall = D.IconButton("recall" .. tCall.id, "phone", 364, y + ROW / 2, 42, nil, C.green)
			local bClicked, bHovered = Screen:Button("recent" .. tCall.id, 0, y, 335, ROW)
			if bHovered then D.Box(0, 0, y, Screen.W, ROW, C.press) end

			D.Avatar(sName, sNumber, 42, y + ROW / 2, 48)
			D.Text(D.Fit(sName, 18, "Bold", 180), 18, "Bold", 78, y + 14, bMissed and not bMine and C.red or C.text)
			D.Icon(bMine and "out" or "in", 86, y + 46, 14, bMissed and C.red or C.green)
			D.Text(bMissed and (bMine and "Sans réponse" or "Manqué") or D.Duration(tonumber(tCall.body)), 14, "Medium", 99,
				y + 38, C.muted)
			D.Text(D.ShortDate(tCall.at), 13, "Medium", 334, y + 27, C.muted, TEXT_ALIGN_RIGHT)
			D.Box(0, 78, y + ROW - 1, Screen.W - 78, 1, C.line)
			if bCall then Phone:StartCall(sNumber) end
			if bClicked then Screen:Open("contact", {number = sNumber}) end
		end
	end
	D.PopClip()

	if Screen.bPassive then return end

	for _, tCall in ipairs(tRecents) do
		if tCall.to == Phone.State.number and not tCall.read then return Phone:MarkRead(tCall.from) end
	end
end

local function PressKey(tPage, sKey)
	if sKey == "<" then
		tPage.dial = string.sub(tPage.dial, 1, -2)
	elseif #tPage.dial < CFG.NumberDigits then
		tPage.dial = tPage.dial .. sKey
	end
end

local function DrawKeypad(tPage)
	tPage.dial = tPage.dial or ""
	local bFull = #tPage.dial == CFG.NumberDigits
	D.Text(tPage.dial == "" and "Composez un numéro" or Phone:FormatNumber(tPage.dial), tPage.dial == "" and 20 or 40,
		tPage.dial == "" and "Medium" or "Bold", 200, 160, tPage.dial == "" and C.hint or C.text, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
	if bFull and Phone:IsContact(tPage.dial) then
		D.Text(Phone:GetName(tPage.dial), 17, "SemiBold", 200, 194, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	for i, sKey in ipairs(KEYS) do
		local x, y = 95 + (i - 1) % 3 * 105, 268 + math.floor((i - 1) / 3) * 92
		if sKey == "<" then
			if D.IconButton("key<", "backspace", x, y, 78, nil, C.muted) then PressKey(tPage, sKey) end
		elseif sKey ~= "" then
			local bClicked, bHovered, bHeld = Screen:Button("key" .. sKey, x - 39, y - 39, 78, 78)
			D.Circle(x, y, 78, C.card)
			if bHovered then D.Circle(x, y, 78, bHeld and C.shadow or C.press) end

			D.Text(sKey, 32, "SemiBold", x, y, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if bClicked then PressKey(tPage, sKey) end
		end
	end

	if D.IconButton("dial", "phone", 200, 658, 76, bFull and C.green or C.line) and bFull then
		Phone:StartCall(tPage.dial)
	end
end

function D.Tabs(tPage, tTabs, y)
	local flWidth = (Screen.W - 28) / #tTabs
	D.Box(18, 14, y, Screen.W - 28, 48, C.line)
	tPage.tab = tPage.tab or 1

	local flSlide = Screen:Anim("tabs" .. tPage.app, tPage.tab, 16)
	D.Box(15, 17 + (flSlide - 1) * flWidth, y + 3, flWidth - 6, 42, C.card)
	for i, sLabel in ipairs(tTabs) do
		if Screen:Button("tab" .. i, 14 + (i - 1) * flWidth, y, flWidth, 48) then tPage.tab = i end

		D.Text(sLabel, 16, "Bold", 14 + (i - 0.5) * flWidth, y + 24, tPage.tab == i and C.accent or C.muted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

Phone:RegisterApp("phone", {
	Draw = function(tPage)
		D.Background()
		if (tPage.tab or 1) == 1 then
			DrawRecents()
		else
			DrawKeypad(tPage)
		end

		D.Tabs(tPage, {"Récents", "Clavier"}, LIST_BOTTOM - 56)
		if D.Header("Téléphone", "contacts") then Screen:Open("contacts") end
	end,
})

