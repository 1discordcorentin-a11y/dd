-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_social.lua
local Phone = Aeris.Phone
local Social = Phone.Social
local Screen = Phone.Screen
local CFG = Phone.Config.Social
local ACTION, CONTENT, NOTICE, PEOPLE = Social.ACTION, Social.CONTENT, Social.NOTICE, Social.PEOPLE

local SEND_DELAY = 0.15
local REPLY_TIMEOUT = 6
local MAX_SERIAL = 2 ^ Social.SERIAL_BITS - 1
local SEEN_COOKIE = "aeris_social_seen_"

local ROWS = {
	[ACTION.FEED] = CFG.PageSize,
	[ACTION.POSTS] = CFG.PageSize,
	[ACTION.POST] = CFG.PageSize,
	[ACTION.COMMENTS] = CFG.RowsPerPage,
	[ACTION.PEOPLE] = CFG.RowsPerPage,
}

local tPending = {}
local iSerial = 0
local flNextSend = 0

function Social:Reset()
	self.me = nil
	self.iUnread = 0
	self.tLists, self.tPosts, self.tProfiles = {}, {}, {}
	tPending = {}
end

if not Social.tLists then Social:Reset() end

function Social:Ask(iAction, tAsk, fnReply)
	iSerial = iSerial % MAX_SERIAL + 1
	local iSent = iSerial
	tPending[iSent] = fnReply
	flNextSend = math.max(flNextSend + SEND_DELAY, RealTime())
	timer.Simple(flNextSend - RealTime(), function()
		net.Start("Aeris:Phone:Social")
		net.WriteUInt(iAction, self.ACTION_BITS)
		net.WriteUInt(iSent, self.SERIAL_BITS)
		net.WriteUInt(tAsk.id or 0, 32)
		net.WriteUInt(tAsk.before or 0, 32)
		net.WriteUInt(tAsk.kind or 0, self.KIND_BITS)
		net.WriteString(tAsk.text or "")
		net.WriteString(tAsk.photo or "")
		net.SendToServer()
	end)
	timer.Simple(flNextSend - RealTime() + REPLY_TIMEOUT, function()
		tPending[iSent] = nil
	end)
end

function Social:Connect()
	if self.me or (self.flNextHello or 0) > RealTime() then return end

	self.flNextHello = RealTime() + REPLY_TIMEOUT / 2
	self:Ask(ACTION.HELLO, {}, function(tData)
		self.me = tData
		self.iUnread = tData.unread
	end)
end

local function Register(tPost)
	local tKnown = Social.tPosts[tPost.id]
	if not tKnown then
		Social.tPosts[tPost.id] = tPost
		return tPost
	end

	return table.Merge(tKnown, tPost)
end

function Social:LoadMore(tList)
	if tList.done or tList.wait > RealTime() then return end

	local tItems = tList.items
	local tLast = tItems[#tItems]
	tList.wait = RealTime() + REPLY_TIMEOUT
	tList.ask.before = tList.action == ACTION.PEOPLE and #tItems or tLast and tLast.id or 0
	self:Ask(tList.action, tList.ask, function(tData)
		for _, tItem in ipairs(tData) do
			tItems[#tItems + 1] = tItem.likes and Register(tItem) or tItem
		end

		tList.wait = 0
		tList.loaded = true
		tList.done = #tData < (ROWS[tList.action] or math.huge)
		if tList.OnLoad then tList.OnLoad(tItems) end
	end)
end

function Social:GetList(sKey, iAction, tAsk, fnOnLoad)
	local tList = self.tLists[sKey]
	if not tList then
		tList = {items = {}, action = iAction, ask = tAsk or {}, wait = 0, OnLoad = fnOnLoad}
		self.tLists[sKey] = tList
	end

	if not tList.loaded then self:LoadMore(tList) end

	return tList
end

function Social:Refresh(...)
	for _, sKey in ipairs({...}) do
		self.tLists[sKey] = nil
		Screen:ResetScroll("social-" .. sKey)
	end
end

function Social:GetFeed(bAll)
	return self:GetList(bAll and "discover" or "feed", ACTION.FEED, {kind = bAll and 1 or 0})
end

function Social:GetNotices()
	return self:GetList("notices", ACTION.NOTICES, nil, function()
		self.iUnread = 0
	end)
end

function Social:HasSeen(tStory)
	return tStory.author == self.me.id or cookie.GetNumber(SEEN_COOKIE .. tStory.author, 0) >= tStory.id
end

function Social:MarkSeen(tStory)
	if not self:HasSeen(tStory) then cookie.Set(SEEN_COOKIE .. tStory.author, tStory.id) end
end

function Social:HasUnseen(tGroup)
	return not self:HasSeen(tGroup.stories[#tGroup.stories])
end

function Social:GroupStories(tStories)
	local tGroups, tByAuthor = {}, {}
	for _, tStory in ipairs(tStories) do
		local tGroup = tByAuthor[tStory.author]
		if not tGroup then
			tGroup = {id = tStory.author, name = tStory.name, avatar = tStory.avatar, stories = {}}
			tByAuthor[tStory.author] = tGroup
			tGroups[#tGroups + 1] = tGroup
		end

		table.insert(tGroup.stories, 1, tStory)
	end

	return tGroups, tByAuthor
end

function Social:GetStories()
	local tList = self:GetList("stories", ACTION.STORIES, nil, function(tItems)
		local tGroups, tByAuthor = self:GroupStories(tItems)
		local tSorted = {}
		for _, bUnseen in ipairs({true, false}) do
			for _, tGroup in ipairs(tGroups) do
				if tGroup.id ~= self.me.id and self:HasUnseen(tGroup) == bUnseen then tSorted[#tSorted + 1] = tGroup end
			end
		end

		self.tGroups, self.tMine = tSorted, tByAuthor[self.me.id]
	end)
	if not tList.loaded then return {} end

	return self.tGroups, self.tMine
end

function Social:GetProfile(iProfile)
	local tProfile = self.tProfiles[iProfile]
	if tProfile and (tProfile.name or tProfile.wait > RealTime()) then return tProfile end

	tProfile = {wait = RealTime() + REPLY_TIMEOUT}
	self.tProfiles[iProfile] = tProfile
	self:Ask(ACTION.PROFILE, {id = iProfile}, function(tData)
		tProfile.missing = tData.id == nil
		if tProfile.missing then
			tProfile.wait = math.huge
			return
		end

		table.Merge(tProfile, tData)
		tProfile.group = self:GroupStories(tData.stories)[1]
	end)

	return tProfile
end

function Social:OpenProfile(iProfile)
	self.tProfiles[iProfile] = nil
	self:Refresh("posts" .. iProfile)
	Screen:Open("social_profile", {id = iProfile})
end

function Social:OpenPost(iPost)
	self:Refresh("post" .. iPost, "comments" .. iPost)
	Screen:Open("social_post", {id = iPost})
end

function Social:Like(tPost)
	tPost.liked = not tPost.liked
	tPost.likes = math.max(tPost.likes + (tPost.liked and 1 or -1), 0)
	self:Ask(ACTION.LIKE, {id = tPost.id, kind = tPost.liked and 1 or 0})
end

function Social:Follow(tProfile)
	tProfile.follow = not tProfile.follow
	if tProfile.followers then tProfile.followers = tProfile.followers + (tProfile.follow and 1 or -1) end
	self:Ask(ACTION.FOLLOW, {id = tProfile.id, kind = tProfile.follow and 1 or 0})
	self:Refresh("feed", "stories")
end

function Social:Befriend(tProfile, bAccept)
	if not bAccept then
		tProfile.friend, tProfile.asked, tProfile.asks = nil, nil, nil
	elseif tProfile.asks then
		tProfile.friend, tProfile.asks = true, nil
	else
		tProfile.asked = true
	end

	self:Ask(ACTION.FRIEND, {id = tProfile.id, kind = bAccept and 1 or 0})
	self:Refresh("feed", "stories")
end

function Social:Block(tProfile)
	tProfile.blocked = not tProfile.blocked
	tProfile.follow, tProfile.friend, tProfile.asked, tProfile.asks = nil, nil, nil, nil
	self:Ask(ACTION.BLOCK, {id = tProfile.id, kind = tProfile.blocked and 1 or 0})
	self:Refresh("feed", "discover", "stories", "notices", "posts" .. tProfile.id)
end

function Social:Delete(iKind, iId, fnDone)
	self:Ask(ACTION.DELETE, {id = iId, kind = iKind}, fnDone)
end

function Social:DeletePost(tPost)
	self:Delete(CONTENT.POST, tPost.id, function()
		tPost.removed = true
	end)
end

function Social:Report(iKind, iId)
	self:Ask(ACTION.REPORT, {id = iId, kind = iKind}, function()
		Phone:Alert("Signalement envoyé au staff, merci.")
	end)
end

function Social:EditBio(sBio)
	self:Ask(ACTION.EDIT, {text = sBio}, function(tData)
		self.me.bio = tData.bio
		self.tProfiles[self.me.id] = nil
	end)
end

function Social:EditPhoto(sName)
	Phone.Editor:Crop(sName, function(sData)
		Phone.Photos:Upload(sData, function(sId)
			self:Ask(ACTION.EDIT, {photo = sId}, function(tData)
				self.me.avatar = tData.avatar
				self.tProfiles[self.me.id] = nil
				self:Refresh("feed", "discover", "posts" .. self.me.id)
			end)
		end)
	end)
end

function Social:Publish(iAction, sText, sPhoto, bFriends, fnDone)
	local function Send(sId)
		self:Ask(iAction, {text = sText, photo = sId, kind = bFriends and 1 or 0}, function()
			self:Refresh("feed", "discover", "stories", "posts" .. self.me.id)
			self.tProfiles[self.me.id] = nil
			fnDone()
		end)
	end

	if not sPhoto then return Send("") end
	if not Phone.Photos:Upload(Phone.Photos:Read(sPhoto), Send) then
		Phone:Alert("La photo n'a pas pu être envoyée.")
	end
end

local NOTICE_TEXTS = {
	[NOTICE.LIKE] = "aime votre publication",
	[NOTICE.COMMENT] = "a commenté : ",
	[NOTICE.FOLLOW] = "s'est abonné à vous",
	[NOTICE.REQUEST] = "vous demande en ami",
	[NOTICE.ACCEPT] = "est maintenant votre ami",
}

local ALERTS = {
	[NOTICE.COMMENT] = true,
	[NOTICE.REQUEST] = true,
	[NOTICE.ACCEPT] = true,
}

function Social:DescribeNotice(tNotice)
	return NOTICE_TEXTS[tNotice.kind] .. tNotice.body
end

function Social:OpenNotice(tNotice)
	if tNotice.post > 0 then return self:OpenPost(tNotice.post) end

	self:OpenProfile(tNotice.author)
end

local function ReceivePush(tData)
	if tData.unread then
		Social.me = tData
		Social.iUnread = tData.unread
		return
	end

	Social.iUnread = Social.iUnread + 1
	Social:Refresh("notices")
	Social.tProfiles[tData.author] = nil
	if tData.kind == NOTICE.ACCEPT then Social:Refresh("feed", "stories") end
	if Phone:IsUsing() then
		Phone:PlaySound(Phone.State.silent and "Vibrate" or "Message", 0.4)
		return Screen:ShowBanner({notice = tData})
	end

	if not ALERTS[tData.kind] then return end

	Phone:PlaySound(Phone.State.silent and "Vibrate" or "Message", 0.4)
	Phone:Alert(CFG.Name .. " : " .. tData.name .. " " .. Social:DescribeNotice(tData))
end

net.Receive("Aeris:Phone:Social", function()
	local iReply = net.ReadUInt(Social.SERIAL_BITS)
	local tData = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	if not Phone.State then return end
	if iReply == ACTION.PUSH then return ReceivePush(tData) end

	local fnReply = tPending[iReply]
	tPending[iReply] = nil
	if fnReply then fnReply(tData) end
end)

hook.Add("Aeris:Phone:Loaded", "aeris/phone/reset-social", function()
	Social:Reset()
end)

