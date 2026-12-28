-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/social.lua
local Phone = Aeris.Phone
local Social = Phone.Social
local CFG = Phone.Config.Social
local ACTION, CONTENT, PEOPLE = Social.ACTION, Social.CONTENT, Social.PEOPLE
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LIST_BOTTOM = Screen.H - Screen.Bottom
local TABS_HEIGHT = 58
local LIST_TOP = D.HeaderBottom
local STRIP_HEIGHT = 112
local STRIP_SLOTS = 4
local SEARCH_DELAY = 0.4
local COMPOSER = 66
local COMMENT_SCROLL = 200

local function DrawStoryFace(tGroup, x, y, sLabel, cRing)
	D.Face(tGroup, x, y + 40, 56, cRing)
	D.Text(D.Fit(sLabel, 12, "SemiBold", 76), 12, "SemiBold", x, y + 80, C.text, TEXT_ALIGN_CENTER)

	return Screen:Button("story" .. tGroup.id, x - 38, y + 4, 76, 96)
end

local function DrawOwnStory(tMine, y)
	local tMe = Social.me
	local bClicked = DrawStoryFace(tMe, 44, y, tMine and "Ma story" or "Ajouter", tMine and C.hint)
	if not tMine then
		D.Circle(66, y + 60, 24, C.card)
		D.Circle(66, y + 60, 20, C.sky)
		D.Icon("plus", 66, y + 60, 11)
	end

	if not bClicked then return end
	if tMine then return Screen:Open("social_story", {groups = {tMine}}) end

	Screen:Open("social_compose", {tab = 2})
end

local function DrawStrip(tPage, y)
	D.Box(0, 0, y, Screen.W, STRIP_HEIGHT - 10, C.card)
	local tGroups, tMine = Social:GetStories()
	DrawOwnStory(tMine, y)

	local iPages = math.max(math.ceil(#tGroups / STRIP_SLOTS), 1)
	local iPage = math.min(tPage.strip or 0, iPages - 1)
	for iSlot = 1, STRIP_SLOTS do
		local iGroup = iPage * STRIP_SLOTS + iSlot
		local tGroup = tGroups[iGroup]
		if not tGroup then break end

		local cRing = Social:HasUnseen(tGroup) and C.sky or C.line
		if DrawStoryFace(tGroup, 44 + iSlot * 74, y, tGroup.name, cRing) then
			Screen:Open("social_story", {groups = tGroups, group = iGroup})
		end
	end

	if iPages > 1 and D.IconButton("strip-next", "next", 384, y + 40, 28, C.background, C.muted) then
		tPage.strip = (iPage + 1) % iPages
	end
end

local function DrawFeed(tPage, iBottom)
	D.List("feed", Social:GetFeed(false), {
		top = LIST_TOP,
		bottom = iBottom,
		head = STRIP_HEIGHT,
		empty = "Abonnez-vous à des dresseurs !",
		Head = function(y) DrawStrip(tPage, y) end,
		Height = D.PostHeight,
		Draw = D.Post,
	})
end

local function GetSearch(tPage)
	local sText = D.Field("search", 14, LIST_TOP + 10, 372, 46, {
		placeholder = "Chercher un dresseur",
		max = CFG.MaxSearchLength,
		color = C.card,
	})
	if sText ~= tPage.typed then
		tPage.typed, tPage.typedAt = sText, RealTime()
	end

	if tPage.typedAt + SEARCH_DELAY < RealTime() then tPage.query = string.Trim(sText) end

	return tPage.query or ""
end

local function DrawDiscover(tPage, iBottom)
	local sQuery = GetSearch(tPage)
	if sQuery == "" then
		return D.List("discover", Social:GetFeed(true), {
			top = LIST_TOP + 66,
			bottom = iBottom,
			empty = "Aucune publication pour l'instant",
			Height = D.PostHeight,
			Draw = D.Post,
		})
	end

	local sKey = "search-" .. sQuery
	D.List(sKey, Social:GetList(sKey, ACTION.PEOPLE, {kind = PEOPLE.SEARCH, text = sQuery}), {
		top = LIST_TOP + 66,
		bottom = iBottom,
		empty = "Aucun dresseur trouvé",
		Height = function() return D.PERSON_HEIGHT end,
		Draw = D.Person,
	})
end

local function GetNoticeHeight(tNotice)
	return tNotice.asks and 116 or 70
end

local function DrawNotice(tNotice, y)
	local iHeight = GetNoticeHeight(tNotice)
	if not tNotice.read then D.Box(0, 0, y, Screen.W, iHeight, C.card) end

	local bClicked, bHovered = Screen:Button("notice" .. tNotice.id, 0, y, Screen.W, 70)
	if bHovered then D.Box(0, 0, y, Screen.W, 70, C.press) end

	D.Face(tNotice, 42, y + 35, 48)
	D.Text(D.Fit(tNotice.name, 17, "Bold", 220), 17, "Bold", 78, y + 14, C.text)
	D.Text(D.Ago(tNotice.at), 13, "Medium", 386, y + 17, C.muted, TEXT_ALIGN_RIGHT)
	D.Text(D.Fit(Social:DescribeNotice(tNotice), 15, "Medium", 305), 15, "Medium", 78, y + 38, C.muted)
	D.Box(0, 78, y + iHeight - 1, Screen.W - 78, 1, C.line)
	if tNotice.asks then
		local tPerson = {id = tNotice.author, asks = true}
		local bAccept = D.TextButton("yes" .. tNotice.id, "Accepter", 78, y + 68, 148, 38, C.friend, C.white)
		local bRefuse = D.TextButton("no" .. tNotice.id, "Refuser", 236, y + 68, 148, 38, C.line, C.text)
		if bAccept or bRefuse then
			tNotice.asks = nil
			return Social:Befriend(tPerson, bAccept)
		end
	end

	if bClicked then Social:OpenNotice(tNotice) end
end

local function DrawNotices(_, iBottom)
	D.List("notices", Social:GetNotices(), {
		top = LIST_TOP,
		bottom = iBottom,
		empty = "Aucune notification",
		Height = GetNoticeHeight,
		Draw = DrawNotice,
	})
end

local TABS = {
	{icon = "home", Draw = DrawFeed},
	{icon = "search", Draw = DrawDiscover},
	{icon = "plus"},
	{icon = "bell", Draw = DrawNotices},
	{icon = "contacts", Draw = function(_, iBottom) Social:DrawProfile(Social.me.id, LIST_TOP, iBottom) end},
}

local function DrawTabs(tPage)
	local y = LIST_BOTTOM - TABS_HEIGHT
	D.Box(0, 0, y, Screen.W, TABS_HEIGHT + Screen.Bottom, C.card)
	D.Box(0, 0, y, Screen.W, 1, C.line)
	for i, tTab in ipairs(TABS) do
		local x = 40 + (i - 1) * 80
		local bPlus = tTab.icon == "plus"
		if D.IconButton("social-tab" .. i, tTab.icon, x, y + 30, bPlus and 46 or 48, bPlus and C.sky or nil,
			bPlus and C.white or tPage.tab == i and C.sky or C.hint) then
			if bPlus then return Screen:Open("social_compose") end

			Screen:Blur()
			tPage.tab = i
		end

		if tTab.icon == "bell" and Social.iUnread > 0 then
			D.Circle(x + 13, y + 18, 20, C.red)
			D.Text(Social.iUnread > 9 and "9+" or Social.iUnread, 12, "Bold", x + 13, y + 18, C.white, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end
	end
end

local function RefreshAll()
	Social:Refresh("feed", "discover", "stories", "notices", "posts" .. Social.me.id)
	Social.tProfiles = {}
end

local function DrawTitle()
	D.Box(0, 0, 0, Screen.W, D.HeaderBottom, C.card)
	D.Box(0, 0, D.HeaderBottom - 1, Screen.W, 1, C.line)
	if D.IconButton("back", "back", 28, Screen.Top + 28, 40, nil, C.text) then Screen:Back() end

	D.Mascot(68, Screen.Top + 26, 38)
	D.Text(CFG.Name, 24, "Bold", 92, Screen.Top + 28, C.sky, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if D.IconButton("social-refresh", "flip", 370, Screen.Top + 28, 40, nil, C.sky) and Social.me then RefreshAll() end
end

Phone:RegisterApp("social", {
	Draw = function(tPage)
		D.Background()
		tPage.tab = tPage.tab or 1
		if Social.me then
			TABS[tPage.tab].Draw(tPage, LIST_BOTTOM - TABS_HEIGHT)
			DrawTabs(tPage)
		else
			Social:Connect()
			D.Loading(360)
		end

		DrawTitle()
	end,
})

local function GetCommentLines(tComment)
	return D.Wrap(tComment.body, 15, "Medium", 268)
end

local function GetCommentHeight(tComment)
	return 46 + #GetCommentLines(tComment) * 19
end

local function DrawComment(tPost, tComment, y)
	if Screen:Button("comment" .. tComment.id, 14, y, 300, 34) then Social:OpenProfile(tComment.author) end

	D.Face(tComment, 38, y + 24, 38)
	D.Text(D.Fit(tComment.name, 15, "Bold", 200), 15, "Bold", 68, y + 7, C.text)
	D.Text(D.Ago(tComment.at), 12, "Medium", 344, y + 9, C.muted, TEXT_ALIGN_RIGHT)
	for i, sLine in ipairs(GetCommentLines(tComment)) do
		D.Text(sLine, 15, "Medium", 68, y + 28 + (i - 1) * 19, C.text)
	end

	D.ModerationIcon(CONTENT.COMMENT, tComment, 370, y + 22, function()
		tPost.comments = math.max(tPost.comments - 1, 0)
	end)
end

local function DrawCommentField(tPost, tComments)
	local y = LIST_BOTTOM - COMPOSER
	D.Box(0, 0, y, Screen.W, COMPOSER + Screen.Bottom, C.card)
	D.Box(0, 0, y, Screen.W, 1, C.line)
	local sText, bSubmitted = D.Field("comment", 14, y + 11, 322, 46, {
		placeholder = "Ajouter un commentaire",
		max = CFG.MaxCommentLength,
	})
	local bEmpty = string.Trim(sText) == ""
	local bClicked = D.IconButton("comment-send", "send", 366, y + 34, 46, bEmpty and C.line or C.sky)
	if bEmpty or not bClicked and not bSubmitted then return end

	Social:Ask(ACTION.COMMENT, {id = tPost.id, text = sText}, function(tComment)
		table.insert(tComments.items, 1, tComment)
		tPost.comments = tPost.comments + 1
		Screen.tScrolls["social-comments" .. tPost.id].target = D.PostHeight(tPost, true) - COMMENT_SCROLL
	end)
	D.ClearField("comment")
end

Phone:RegisterApp("social_post", {
	Draw = function(tPage)
		D.Background()
		local iPost = tPage.id
		local tLoad = Social:GetList("post" .. iPost, ACTION.POST, {id = iPost})
		local tPost = tLoad.items[1] or not tLoad.loaded and Social.tPosts[iPost]
		if tPost and tPost.removed then
			if not Screen.bPassive then Screen:Close() end
		elseif tPost then
			local tComments = Social:GetList("comments" .. iPost, ACTION.COMMENTS, {id = iPost})
			D.List("comments" .. iPost, tComments, {
				top = LIST_TOP,
				bottom = LIST_BOTTOM - COMPOSER,
				head = D.PostHeight(tPost, true) + 12,
				empty = "Soyez le premier à commenter",
				Head = function(y) D.Post(tPost, y + 12, true) end,
				Height = GetCommentHeight,
				Draw = function(tComment, y) DrawComment(tPost, tComment, y) end,
			})
			DrawCommentField(tPost, tComments)
		elseif tLoad.loaded then
			D.Empty("photos", "Publication introuvable")
		else
			D.Loading(360)
		end

		D.Header("Publication")
	end,
})

