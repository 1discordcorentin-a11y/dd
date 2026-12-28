-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/social_profile.lua
local Phone = Aeris.Phone
local Social = Phone.Social
local CFG = Phone.Config.Social
local ACTION, CONTENT, PEOPLE = Social.ACTION, Social.CONTENT, Social.PEOPLE
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LIST_BOTTOM = Screen.H - Screen.Bottom
local BIO_LINE = 20
local CONTENT_NAMES = {
	[CONTENT.POST] = "Publication",
	[CONTENT.COMMENT] = "Commentaire",
	[CONTENT.STORY] = "Story",
	[CONTENT.PROFILE] = "Profil",
}

local function DrawCounter(tProfile, sLabel, iCount, x, y, iMode)
	D.Text(iCount, 19, "Bold", x, y, C.text, TEXT_ALIGN_CENTER)
	D.Text(sLabel, 12, "Medium", x, y + 24, C.muted, TEXT_ALIGN_CENTER)
	if not iMode or not Screen:Button("counter" .. iMode, x - 33, y - 6, 66, 50) then return end

	Social:Refresh("people" .. iMode .. "-" .. tProfile.id)
	Screen:Open("social_people", {id = tProfile.id, mode = iMode, title = sLabel .. " de " .. tProfile.name})
end

local function DrawFriendButton(tProfile, y)
	if tProfile.friend then
		local _, bAsked = D.Confirm("unfriend", false)
		local bClicked = D.TextButton("friend", bAsked and "Retirer ?" or "Amis", 156, y, 134, 42,
			bAsked and C.red or C.friend, C.white, not bAsked and "friends" or nil)
		if D.Confirm("unfriend", bClicked) then Social:Befriend(tProfile, false) end
		return
	end

	local sText = tProfile.asks and "Accepter" or tProfile.asked and "Demandé" or "Ajouter"
	if D.TextButton("friend", sText, 156, y, 134, 42, tProfile.asks and C.friend or C.line,
		tProfile.asks and C.white or C.text, "friends") then
		Social:Befriend(tProfile, not tProfile.asked)
	end
end

local function DrawButtons(tProfile, y)
	if tProfile.id == Social.me.id then
		local bStaff = Aeris:IsStaff(LocalPlayer())
		local iWidth = bStaff and 214 or 372
		if D.TextButton("profile-edit", "Modifier le profil", 14, y, iWidth, 42, C.line, C.text, "edit") then
			Screen:Open("social_edit", {fields = {bio = Social.me.bio}})
		end

		if bStaff and D.TextButton("profile-reports", "Staff", 238, y, 148, 42, C.sky, C.white, "flag") then
			Social:Refresh("reports")
			Screen:Open("social_reports")
		end
		return
	end

	if tProfile.blocked then
		if D.TextButton("unblock", "Débloquer", 14, y, 372, 42, C.line, C.text, "block") then Social:Block(tProfile) end
		return
	end

	local bFollow = tProfile.follow
	if D.TextButton("profile-follow", bFollow and "Suivi" or "Suivre", 14, y, 134, 42, bFollow and C.line or C.sky,
		bFollow and C.muted or C.white, bFollow and "check" or "plus") then
		Social:Follow(tProfile)
	end

	DrawFriendButton(tProfile, y)
	if D.ConfirmIcon("block" .. tProfile.id, "block", 322, y + 21) then Social:Block(tProfile) end
	if D.ConfirmIcon("report" .. tProfile.id, "flag", 366, y + 21) then Social:Report(CONTENT.PROFILE, tProfile.id) end
end

local function DrawHead(tProfile, tBio, y)
	local tGroup = tProfile.group
	D.Box(0, 0, y, Screen.W, 212 + #tBio * BIO_LINE, C.card)
	D.Face(tProfile, 62, y + 62, 84, tGroup and (Social:HasUnseen(tGroup) and C.sky or C.line))
	if tGroup and Screen:Button("profile-story", 16, y + 16, 92, 92) then
		Screen:Open("social_story", {groups = {tGroup}})
	end

	DrawCounter(tProfile, "Posts", tProfile.posts, 152, y + 42)
	DrawCounter(tProfile, "Abonnés", tProfile.followers, 218, y + 42, PEOPLE.FOLLOWERS)
	DrawCounter(tProfile, "Suivis", tProfile.following, 286, y + 42, PEOPLE.FOLLOWING)
	DrawCounter(tProfile, "Amis", tProfile.friends, 352, y + 42, PEOPLE.FRIENDS)
	D.Text(D.Fit(tProfile.name, 20, "Bold", 370), 20, "Bold", 18, y + 118, C.text)
	for i, sLine in ipairs(tBio) do
		D.Text(sLine, 15, "Medium", 18, y + 124 + i * BIO_LINE, C.muted)
	end

	DrawButtons(tProfile, y + 156 + #tBio * BIO_LINE)
end

function Social:DrawProfile(iProfile, iTop, iBottom)
	local tProfile = self:GetProfile(iProfile)
	if tProfile.missing then return D.Empty("contacts", "Ce profil n'est pas disponible") end
	if not tProfile.name then return D.Loading(360) end

	local tBio = tProfile.bio ~= "" and D.Wrap(tProfile.bio, 15, "Medium", 364) or {}
	local sKey = "posts" .. iProfile
	D.List(sKey, self:GetList(sKey, ACTION.POSTS, {id = iProfile}), {
		top = iTop,
		bottom = iBottom,
		head = 224 + #tBio * BIO_LINE,
		empty = tProfile.blocked and "Vous avez bloqué ce dresseur" or "Aucune publication",
		Head = function(y) DrawHead(tProfile, tBio, y) end,
		Height = D.PostHeight,
		Draw = D.Post,
	})
end

Phone:RegisterApp("social_profile", {
	Draw = function(tPage)
		D.Background()
		Social:DrawProfile(tPage.id, D.HeaderBottom, LIST_BOTTOM)
		D.Header("Profil")
	end,
})

Phone:RegisterApp("social_people", {
	Draw = function(tPage)
		D.Background()
		local bOwnFriends = tPage.mode == PEOPLE.FRIENDS and tPage.id == Social.me.id
		local iMode = bOwnFriends and tPage.tab == 2 and PEOPLE.REQUESTS or tPage.mode
		local sKey = "people" .. iMode .. "-" .. tPage.id
		D.List(sKey, Social:GetList(sKey, ACTION.PEOPLE, {id = tPage.id, kind = iMode}), {
			top = D.HeaderBottom,
			bottom = LIST_BOTTOM - (bOwnFriends and 62 or 0),
			empty = iMode == PEOPLE.REQUESTS and "Aucune demande en attente" or "Personne pour l'instant",
			Height = function() return D.PERSON_HEIGHT end,
			Draw = D.Person,
		})
		if bOwnFriends then D.Tabs(tPage, {"Amis", "Demandes"}, LIST_BOTTOM - 56) end

		D.Header(tPage.title)
	end,
})

Phone:RegisterApp("social_edit", {
	Draw = function(tPage)
		D.Background()
		local tMe = Social.me
		D.Face(tMe, 200, 190, 140)
		if Phone.Photos:IsSending() then
			D.Text("Envoi de la photo…", 14, "SemiBold", 200, 270, C.muted, TEXT_ALIGN_CENTER)
		end

		if D.TextButton("edit-photo", "Changer la photo", 90, 296, 220, 46, C.card, C.sky, "camera") then
			Screen:Open("photos", {onPick = {
				app = "social_edit",
				done = function(sPhoto) Social:EditPhoto(sPhoto) end,
			}})
		end

		D.Text("Bio", 15, "SemiBold", 36, 372, C.muted)
		local sBio, bSubmitted = D.Field("bio", 30, 396, 340, 50, {
			placeholder = "Présentez-vous",
			max = CFG.MaxBioLength,
			color = C.card,
		})
		D.Text((utf8.len(sBio) or 0) .. " / " .. CFG.MaxBioLength, 13, "Medium", 366, 452, C.muted, TEXT_ALIGN_RIGHT)
		if D.TextButton("edit-save", "Enregistrer", 30, 484, 340, 52, C.sky, C.white, "check") or bSubmitted then
			Social:EditBio(sBio)
			Screen:Close()
		end

		D.Header("Modifier le profil")
	end,
})

local function GetReportHeight(tReport)
	local iLines = tReport.body ~= "" and #D.Wrap(tReport.body, 15, "Medium", 250) or 0

	return math.max(76 + iLines * 19, tReport.photo ~= "" and 176 or 0) + 66
end

local function DrawReport(tReport, y)
	local iHeight = GetReportHeight(tReport)
	local iButtons = y + iHeight - 56
	D.Card(18, 14, y, 372, iHeight - 10)
	local sTitle = CONTENT_NAMES[tReport.kind] .. " de " .. tReport.name
	D.Text(D.Fit(sTitle, 16, "Bold", 340), 16, "Bold", 28, y + 14, C.text)
	D.Text(D.Fit("Signalé par " .. (tReport.reporter or "?"), 13, "Medium", 230) .. " · " .. D.Ago(tReport.at), 13,
		"Medium", 28, y + 38, C.muted)
	if tReport.body ~= "" then
		for i, sLine in ipairs(D.Wrap(tReport.body, 15, "Medium", 250)) do
			D.Text(sLine, 15, "Medium", 28, y + 44 + i * 19, C.text)
		end
	end

	local mPhoto = tReport.photo ~= "" and Phone.Photos:GetReceived(tReport.photo)
	if mPhoto then
		local flHeight = tReport.kind == CONTENT.PROFILE and 90 or 120
		D.Material(12, 286, y + 40, 90, flHeight, mPhoto)
	end

	local sId = tReport.kind .. "-" .. tReport.id
	local bDelete = D.ConfirmIcon("report-delete" .. sId, "trash", 48, iButtons + 20, C.red)
	D.Text("Supprimer", 14, "SemiBold", 72, iButtons + 20, C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if D.TextButton("dismiss" .. sId, "Rien à signaler", 176, iButtons, 196, 40, C.line, C.text, "check") then
		tReport.removed = true
		Social:Ask(ACTION.DISMISS, {id = tReport.id, kind = tReport.kind})
	end

	if not bDelete then return end

	Social:Delete(tReport.kind, tReport.id, function()
		tReport.removed = true
	end)
end

Phone:RegisterApp("social_reports", {
	Draw = function()
		D.Background()
		D.List("reports", Social:GetList("reports", ACTION.REPORTS), {
			top = D.HeaderBottom,
			bottom = LIST_BOTTOM,
			head = 12,
			empty = "Aucun signalement",
			Height = GetReportHeight,
			Draw = DrawReport,
		})
		D.Header("Signalements")
	end,
})

