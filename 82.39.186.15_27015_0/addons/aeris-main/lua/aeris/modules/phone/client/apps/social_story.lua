-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/social_story.lua
local Phone = Aeris.Phone
local Social = Phone.Social
local CFG = Phone.Config.Social
local PHOTO = Phone.Config.Photo
local ACTION, CONTENT = Social.ACTION, Social.CONTENT
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local PHOTO_TOP = 118
local PHOTO_HEIGHT = Screen.W * PHOTO.Height / PHOTO.Width
local BLACK = Color(10, 11, 16)
local TRACK = Color(255, 255, 255, 60)
local SEND_TIMEOUT = 20
local TAB_POST, TAB_FRIENDS = 1, 3
local BUTTON_Y = Screen.H - Screen.Bottom - 66

local function StepStory(tPage, iStep)
	tPage.elapsed = 0
	tPage.index = tPage.index + iStep
	if tPage.groups[tPage.group].stories[tPage.index] then return end

	tPage.group = tPage.group + iStep
	local tGroup = tPage.groups[tPage.group]
	if not tGroup then
		if iStep > 0 then return Screen:Close() end

		tPage.group = 1
	end

	tPage.index = iStep < 0 and tGroup and #tGroup.stories or 1
end

local function GetFirstUnseen(tGroup)
	for i, tStory in ipairs(tGroup.stories) do
		if not Social:HasSeen(tStory) then return i end
	end

	return 1
end

local function DrawProgress(tPage, iCount)
	local flWidth = (Screen.W - 24 - (iCount - 1) * 4) / iCount
	for i = 1, iCount do
		local x = 12 + (i - 1) * (flWidth + 4)
		local flDone = i < tPage.index and 1 or i == tPage.index and tPage.elapsed / CFG.StorySeconds or 0
		D.Box(2, x, 44, flWidth, 4, TRACK)
		if flDone > 0 then D.Box(2, x, 44, flWidth * math.min(flDone, 1), 4, C.white) end
	end
end

local function DrawStoryHeader(tPage, tGroup, tStory)
	if D.IconButton("story-close", "close", 374, 84, 40) then return Screen:Close() end

	D.Face(tGroup, 36, 84, 42)
	D.Text(D.Fit(tGroup.name, 17, "Bold", 190), 17, "Bold", 66, 65, C.white)
	D.Text(D.Ago(tStory.at), 13, "Medium", 66, 87, C.hint)
	if tStory.friends then
		D.Box(12, 262, 72, 82, 25, C.friend)
		D.Text("Amis", 13, "Bold", 312, 84, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		D.Icon("friends", 281, 84, 16)
	end

	if Screen:Button("story-author", 10, 62, 230, 46) then Social:OpenProfile(tGroup.id) end
end

local function DrawStoryPhoto(tPage, tStory)
	local mPhoto = Phone.Photos:GetReceived(tStory.photo)
	if not mPhoto then return D.Loading(PHOTO_TOP + PHOTO_HEIGHT / 2) end

	D.Image(mPhoto, 0, PHOTO_TOP, Screen.W, PHOTO_HEIGHT)
	if Screen.bPassive then return end

	Social:MarkSeen(tStory)
	tPage.elapsed = tPage.elapsed + RealFrameTime()
	if tPage.elapsed >= CFG.StorySeconds then StepStory(tPage, 1) end
end

Phone:RegisterApp("social_story", {
	Brightness = 1,
	Dark = true,
	Draw = function(tPage)
		D.Background(BLACK)
		tPage.group = tPage.group or 1
		tPage.index = tPage.index or GetFirstUnseen(tPage.groups[tPage.group])
		tPage.elapsed = tPage.elapsed or 0

		local tGroup = tPage.groups[tPage.group]
		local tStory = tGroup and tGroup.stories[tPage.index]
		if not tStory then return end

		if Screen:Button("story-previous", 0, PHOTO_TOP, 130, PHOTO_HEIGHT) then return StepStory(tPage, -1) end
		if Screen:Button("story-following", 130, PHOTO_TOP, 270, PHOTO_HEIGHT) then return StepStory(tPage, 1) end

		DrawProgress(tPage, #tGroup.stories)
		DrawStoryPhoto(tPage, tStory)
		DrawStoryHeader(tPage, tGroup, tStory)

		local y = PHOTO_TOP + PHOTO_HEIGHT + 44
		if tStory.author == Social.me.id and D.IconButton("story-add", "plus", 200, y, 52, C.sky) then
			Screen:Replace("social_compose", {tab = 2})
		end

		D.ModerationIcon(CONTENT.STORY, tStory, 366, y, function()
			Social:Refresh("stories")
			Social.tProfiles[tStory.author] = nil
			if Screen:GetPage() == tPage then Screen:Close() end
		end, C.white)
	end,
})

local HINTS = {
	"Visible par tous les dresseurs",
	"Visible par tous pendant " .. CFG.StoryHours .. " h",
	"Réservée à vos amis pendant " .. CFG.StoryHours .. " h",
}

local function PickPhoto(tPage)
	Screen:Open("photos", {onPick = {
		app = "social_compose",
		done = function(sPhoto) tPage.photo = sPhoto end,
	}})
end

local function DrawComposePhoto(tPage, bPost)
	local w, h = bPost and 210 or 270, bPost and 280 or 360
	local x, y = (Screen.W - w) / 2, 178
	local mPhoto = tPage.photo and Phone.Photos:GetFull(tPage.photo)
	if not mPhoto then
		D.Card(20, x, y, w, h)
		D.Icon("photos", 200, y + h / 2 - 20, 62, C.hint)
		D.Text(bPost and "Ajouter une photo" or "Choisir une photo", 16, "SemiBold", 200, y + h / 2 + 28, C.sky,
			TEXT_ALIGN_CENTER)
		if Screen:Button("compose-photo", x, y, w, h) then PickPhoto(tPage) end
		return y + h
	end

	D.Material(20, x, y, w, h, mPhoto)
	if D.IconButton("compose-edit", "edit", x + 28, y + h - 28, 42, C.veil) then
		Phone:OpenEditor(tPage.photo, {onPick = {
			app = "social_compose",
			done = function(sPhoto) tPage.photo = sPhoto end,
		}})
	end

	if D.IconButton("compose-remove", "close", x + w - 28, y + 28, 42, C.veil) then tPage.photo = nil end

	return y + h
end

local function DrawComposeText(y)
	local sText = D.Field("body", 14, y + 16, 372, 50, {
		placeholder = "Quoi de neuf, dresseur ?",
		max = CFG.MaxPostLength,
		color = C.card,
	})
	D.Text((utf8.len(sText) or 0) .. " / " .. CFG.MaxPostLength, 13, "Medium", 382, y + 72, C.muted, TEXT_ALIGN_RIGHT)
	if D.TextWidth(sText, 17, "Medium") < 340 then return sText end

	for i, sLine in ipairs(D.Wrap(sText, 13, "Medium", 280)) do
		if i > 8 then break end

		D.Text(sLine, 13, "Medium", 18, y + 56 + i * 16, C.muted)
	end

	return sText
end

local function Publish(tPage, sText)
	local bPost = tPage.tab == TAB_POST
	tPage.sending = RealTime() + SEND_TIMEOUT
	Social:Publish(bPost and ACTION.PUBLISH or ACTION.STORY, sText, tPage.photo, tPage.tab == TAB_FRIENDS, function()
		Phone:Alert(bPost and "Publication en ligne !" or "Story en ligne !")
		if Screen:GetPage() == tPage then Screen:Close() end
	end)
end

Phone:RegisterApp("social_compose", {
	Draw = function(tPage)
		D.Background()
		if not Social.me then
			Social:Connect()
			D.Loading(360)
			return D.Header("Publier")
		end

		tPage.tab = tPage.tab or TAB_POST
		local bPost = tPage.tab == TAB_POST
		D.Tabs(tPage, {"Publication", "Story", "Story amis"}, D.HeaderBottom + 12)
		D.Text(HINTS[tPage.tab], 14, "Medium", 200, D.HeaderBottom + 64, C.muted, TEXT_ALIGN_CENTER)

		local iBottom = DrawComposePhoto(tPage, bPost)
		local sText = bPost and DrawComposeText(iBottom) or ""
		local bSending = (tPage.sending or 0) > RealTime()
		local bReady = not bSending and (tPage.photo ~= nil or bPost and string.Trim(sText) ~= "")
		local bClicked = D.TextButton("compose-send", bSending and "Envoi…" or "Publier", 14, BUTTON_Y, 372, 54,
			bReady and C.sky or C.line, bReady and C.white or C.muted, "send")
		D.Header("Publier")
		if bClicked and bReady then Publish(tPage, sText) end
	end,
})

