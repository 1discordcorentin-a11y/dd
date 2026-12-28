-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_social_widgets.lua
local Phone = Aeris.Phone
local Social = Phone.Social
local Screen = Phone.Screen
local CONTENT = Social.CONTENT
local D = Phone.Draw
local C = D.Colors

C.sky = Color(46, 134, 246)
C.heart = Color(248, 62, 96)
C.friend = Color(52, 190, 110)

local CARD_X, CARD_WIDTH = 14, 372
local HEAD, ACTIONS, GAP = 64, 46, 12
local BODY_SIZE, BODY_LINE = 16, 21
local PHOTO_RATIO = Phone.Config.Photo.Height / Phone.Config.Photo.Width
local PREVIEW_RATIO = 1.2
local LOAD_AHEAD = 300
local CONFIRM_TIME = 3
local MASCOT = "aeris/pokemons/roucool.png"

function D.Mascot(x, y, iSize)
	D.Image(Argon:Material(MASCOT), x - iSize / 2, y - iSize / 2, iSize, iSize * 0.93)
end

function D.Face(tPerson, x, y, iDiameter, cRing)
	if cRing then D.Ring(x, y, iDiameter + 9, cRing, 3) end

	local sAvatar = tPerson.avatar or ""
	local mAvatar = sAvatar ~= "" and Phone.Photos:GetReceived(sAvatar)
	if mAvatar then
		return D.Material(iDiameter / 2, x - iDiameter / 2, y - iDiameter / 2, iDiameter, iDiameter, mAvatar)
	end

	D.Circle(x, y, iDiameter, D.AvatarColors[(tPerson.author or tPerson.id) % #D.AvatarColors + 1])
	D.Text(string.upper(utf8.sub(tPerson.name, 1, 1)), math.Round(iDiameter * 0.46), "Bold", x, y, C.white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function D.Cover(mPhoto, x, y, w, h)
	local flMargin = math.max(1 - h / (w * PHOTO_RATIO), 0) / 2
	surface.SetDrawColor(C.white)
	surface.SetMaterial(mPhoto)
	surface.DrawTexturedRectUV(D.Px(x + D.ox), D.Px(y + D.oy), D.Px(w), D.Px(h), 0, flMargin, 1, 1 - flMargin)
end

function D.Ago(iTime)
	local iSeconds = os.time() - iTime
	if iSeconds < 60 then return "à l'instant" end
	if iSeconds < 3600 then return math.floor(iSeconds / 60) .. " min" end
	if iSeconds < 86400 then return math.floor(iSeconds / 3600) .. " h" end
	if iSeconds < 604800 then return math.floor(iSeconds / 86400) .. " j" end

	return D.ShortDate(iTime)
end

function D.Confirm(sId, bClicked)
	local tConfirm = Screen.tConfirm
	local bAsked = tConfirm ~= nil and tConfirm.id == sId and tConfirm.expires > RealTime()
	if not bClicked then return false, bAsked end

	Screen.tConfirm = not bAsked and {id = sId, expires = RealTime() + CONFIRM_TIME} or nil

	return bAsked, bAsked
end

function D.ConfirmIcon(sId, sIcon, x, y, cIcon)
	local _, bAsked = D.Confirm(sId, false)
	local bClicked = D.IconButton(sId, bAsked and "check" or sIcon, x, y, 38, bAsked and C.red or nil,
		bAsked and C.white or cIcon or C.hint)

	return (D.Confirm(sId, bClicked))
end

function D.ModerationIcon(iKind, tContent, x, y, fnRemoved, cIcon)
	local bMine = tContent.author == Social.me.id
	local bCanDelete = bMine or Aeris:IsStaff(LocalPlayer())
	local sId = "moderate" .. iKind .. "-" .. tContent.id
	if not D.ConfirmIcon(sId, bCanDelete and "trash" or "flag", x, y, cIcon) then return end
	if not bCanDelete then return Social:Report(iKind, tContent.id) end

	Social:Delete(iKind, tContent.id, function()
		tContent.removed = true
		if fnRemoved then fnRemoved() end
	end)
end

function D.Loading(y)
	D.Mascot(Screen.W / 2, y - math.abs(math.sin(RealTime() * 5)) * 14, 54)
	D.Text("Chargement…", 15, "Medium", Screen.W / 2, y + 36, C.muted, TEXT_ALIGN_CENTER)
end

local function DrawItems(tOptions, tItems, y)
	for _, tItem in ipairs(tItems) do
		if not tItem.removed then
			local flHeight = tOptions.Height(tItem)
			if y + flHeight > tOptions.top and y < tOptions.bottom then tOptions.Draw(tItem, y) end

			y = y + flHeight
		end
	end

	return y
end

function D.List(sKey, tList, tOptions)
	local iTop, iHeight = tOptions.top, tOptions.bottom - tOptions.top
	local flHead, flTotal = tOptions.head or 0, 0
	for _, tItem in ipairs(tList.items) do
		if not tItem.removed then flTotal = flTotal + tOptions.Height(tItem) end
	end

	local flOffset = Screen:Scroll("social-" .. sKey, 0, iTop, Screen.W, iHeight, flHead + flTotal + GAP)
	D.PushClip(0, iTop, Screen.W, iHeight)
	if tOptions.Head then tOptions.Head(iTop - flOffset) end

	local y = DrawItems(tOptions, tList.items, iTop + flHead - flOffset)
	if not tList.loaded then
		D.Loading(iTop + flHead + 90 - flOffset)
	elseif flTotal == 0 then
		D.Text(tOptions.empty, 16, "Medium", Screen.W / 2, iTop + flHead + 60 - flOffset, C.muted, TEXT_ALIGN_CENTER)
	elseif y < tOptions.bottom + LOAD_AHEAD and not Screen.bPassive then
		Social:LoadMore(tList)
	end
	D.PopClip()
end

local function GetPhotoHeight(tPost, bFull)
	if tPost.photo == "" then return 0 end

	return CARD_WIDTH * (bFull and PHOTO_RATIO or PREVIEW_RATIO)
end

local function GetBody(tPost)
	return tPost.body ~= "" and D.Wrap(tPost.body, BODY_SIZE, "Medium", CARD_WIDTH - 32) or {}
end

function D.PostHeight(tPost, bFull)
	local iLines = #GetBody(tPost)

	return HEAD + (iLines > 0 and iLines * BODY_LINE + 10 or 0) + GetPhotoHeight(tPost, bFull) + ACTIONS + GAP
end

local function DrawPhoto(tPost, y, bFull)
	local flHeight = GetPhotoHeight(tPost, bFull)
	if flHeight == 0 then return y end

	D.Box(0, CARD_X, y, CARD_WIDTH, flHeight, C.line)
	local mPhoto = Phone.Photos:GetReceived(tPost.photo)
	if mPhoto then
		D.Cover(mPhoto, CARD_X, y, CARD_WIDTH, flHeight)
	else
		D.Icon("photos", Screen.W / 2, y + flHeight / 2, 54, C.hint)
	end

	if Screen:Button("post-photo" .. tPost.id, CARD_X, y, CARD_WIDTH, flHeight) then
		if bFull then
			Screen:Open("photo", {received = tPost.photo})
		else
			Social:OpenPost(tPost.id)
		end
	end

	return y + flHeight
end

local function DrawPostActions(tPost, y, bFull)
	local sId = "like" .. tPost.id
	local flPop = Screen:Anim(sId, tPost.liked and 1 or 0, 10)
	local iSize = 24 + math.sin(flPop * math.pi) * 8
	if Screen:Button(sId, CARD_X + 6, y, 76, ACTIONS) then Social:Like(tPost) end

	local cLike = tPost.liked and C.heart or C.muted
	D.Icon(tPost.liked and "heart_full" or "heart", CARD_X + 28, y + ACTIONS / 2, iSize, cLike)
	D.Text(tPost.likes, 15, "Bold", CARD_X + 46, y + ACTIONS / 2, cLike, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local bComment = Screen:Button("comments" .. tPost.id, CARD_X + 86, y, 76, ACTIONS)
	if bComment and not bFull then Social:OpenPost(tPost.id) end

	D.Icon("messages", CARD_X + 108, y + ACTIONS / 2, 23, C.muted)
	D.Text(tPost.comments, 15, "Bold", CARD_X + 126, y + ACTIONS / 2, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function D.Post(tPost, y, bFull)
	D.Card(20, CARD_X, y, CARD_WIDTH, D.PostHeight(tPost, bFull) - GAP)
	D.ModerationIcon(CONTENT.POST, tPost, CARD_X + CARD_WIDTH - 26, y + 32)
	if Screen:Button("author" .. tPost.id, CARD_X, y, 310, HEAD) then Social:OpenProfile(tPost.author) end

	D.Face(tPost, CARD_X + 34, y + 32, 42)
	D.Text(D.Fit(tPost.name, 17, "Bold", 240), 17, "Bold", CARD_X + 64, y + 13, C.text)
	D.Text(D.Ago(tPost.at), 13, "Medium", CARD_X + 64, y + 35, C.muted)

	local iBody = y + HEAD
	local tLines = GetBody(tPost)
	for i, sLine in ipairs(tLines) do
		D.Text(sLine, BODY_SIZE, "Medium", CARD_X + 16, iBody + (i - 1) * BODY_LINE - 2, C.text)
	end

	if #tLines > 0 then iBody = iBody + #tLines * BODY_LINE + 10 end

	DrawPostActions(tPost, DrawPhoto(tPost, iBody, bFull), bFull)
end

D.PERSON_HEIGHT = 70

function D.Person(tPerson, y)
	local bMine = tPerson.id == Social.me.id
	local bClicked, bHovered = Screen:Button("person" .. tPerson.id, 0, y, bMine and Screen.W or 268, D.PERSON_HEIGHT)
	if bHovered then D.Box(0, 0, y, Screen.W, D.PERSON_HEIGHT, C.press) end

	D.Face(tPerson, 42, y + 35, 48)
	D.Text(D.Fit(tPerson.name, 17, "Bold", 185), 17, "Bold", 78, y + 14, C.text)
	local sNote = tPerson.blocked and "Bloqué" or tPerson.friend and "Ami" or tPerson.bio
	D.Text(D.Fit(sNote, 14, "Medium", 185), 14, "Medium", 78, y + 38, tPerson.friend and C.friend or C.muted)
	D.Box(0, 78, y + D.PERSON_HEIGHT - 1, Screen.W - 78, 1, C.line)
	if bClicked then return Social:OpenProfile(tPerson.id) end
	if bMine or tPerson.blocked then return end

	if tPerson.asks then
		if D.TextButton("accept" .. tPerson.id, "Accepter", 276, y + 16, 110, 38, C.friend, C.white) then
			Social:Befriend(tPerson, true)
		end
		return
	end

	local bFollow = tPerson.follow
	if D.TextButton("follow" .. tPerson.id, bFollow and "Suivi" or "Suivre", 276, y + 16, 110, 38,
		bFollow and C.line or C.sky, bFollow and C.muted or C.white) then
		Social:Follow(tPerson)
	end
end

