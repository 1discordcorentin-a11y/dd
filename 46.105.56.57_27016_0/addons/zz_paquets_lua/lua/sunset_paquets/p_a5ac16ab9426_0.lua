-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a5ac16ab9426.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_bkeypads/lua/","bkeypads/sh_stool.lua",[=[
-- Some strings and behaviour have been adapted under fair use from
-- https://github.com/willox/gmod-keypad/blob/master/lua/weapons/gmod_tool/stools/keypad_willox.lua
-- https://github.com/willox/gmod-keypad/blob/master/lua/weapons/gmod_tool/stools/keypad_willox_wire.lua
-- This is to simulate behaviour that players are already familiar with; all rights reserved.

local L = bKeypads.L

bKeypads.STOOL = {}
bKeypads.STOOL.RainbowBackgroundColor = 0xFFFFFF+1

--## Spawn menu closure blocking ##--

bKeypads.STOOL.BlockSpawnmenuClose = false
local function BlockSpawnmenuClose()
	if bKeypads.STOOL.BlockSpawnmenuClose then
		RunConsoleCommand("+menu")
	end
end
hook.Add("OnSpawnMenuClose", "bKeypads.BlockSpawnmenuClose", BlockSpawnmenuClose)

local function BlockSpawnmenuClose_BindPress(_, bind, pressed)
	if bKeypads.STOOL.BlockSpawnmenuClose and (bind == "+attack" or bind == "+attack2") and pressed then
		return true
	end
end
hook.Add("PlayerBindPress", "bKeypads.BlockSpawnmenuClose.BindPress", BlockSpawnmenuClose_BindPress)

--## Admin tools ##--

hook.Add("AddToolMenuCategories", "bKeypads.Spawnmenu.Admin", function()
	spawnmenu.AddToolCategory("Admin", "Billy's Keypads", "Billy's Keypads")
end)
hook.Add("PopulateToolMenu", "bKeypads.Spawnmenu.Admin", function()
	spawnmenu.AddToolMenuOption("Admin", "Billy's Keypads", "bKeypads.Persistence", "#bKeypads_Persistence", "gmod_tool bkeypads_persistence", "", bKeypads_Persistence_BuildCPanel)
	spawnmenu.AddToolMenuOption("Admin", "Billy's Keypads", "bKeypads.AdminTool", "#bKeypads_AdminTool", "gmod_tool bkeypads_admin_tool", "", bKeypads_AdminTool_BuildCPanel)
	spawnmenu.AddToolMenuOption("Admin", "Billy's Keypads", "bKeypads.KeypadBreaker", "#tool.bkeypads_breaker.name", "gmod_tool bkeypads_breaker", "", bKeypads_KeypadBreaker_BuildCPanel)
end)

--## CheckLimit convenience function ##--

bKeypads.STOOL.LIMIT_KEYPADS = 0
bKeypads.STOOL.LIMIT_FADING_DOORS = 1
function bKeypads.STOOL:CheckLimit(ply, limitType)
	local max, count

	if limitType == bKeypads.STOOL.LIMIT_KEYPADS then
		max = bKeypads.Config.MaxKeypads[ply:GetUserGroup()] or bKeypads.Config.MaxKeypads["default"] or 0
		count = ply:GetCount("_bkeypads")
	elseif limitType == bKeypads.STOOL.LIMIT_FADING_DOORS then
		max = bKeypads.Config.FadingDoors.Maximum[ply:GetUserGroup()] or bKeypads.Config.FadingDoors.Maximum["default"] or 0
		count = ply:GetCount("_bkeypads_fading_doors")
	end

	if max and count then
		return max == 0 or count < max
	end

	return false
end

--## Utility ##--

local stool_tr = { mask = bit.bor( CONTENTS_SOLID, CONTENTS_MOVEABLE, CONTENTS_MONSTER, CONTENTS_WINDOW, CONTENTS_DEBRIS, CONTENTS_GRATE, CONTENTS_AUX ) }
local stool_tr_cached
local stool_tr_cached_clock
function bKeypads:GetToolTrace(ply)
	local clock = SERVER and engine.TickCount() or FrameNumber()
	if stool_tr_cached and stool_tr_cached_clock ~= clock then
		stool_tr_cached = nil
	end
	if not stool_tr_cached then
		stool_tr_cached_clock = clock

		stool_tr.start = ply:EyePos()
		stool_tr.endpos = stool_tr.start + (ply:GetAimVector() * (4096 * 8))
		stool_tr.filter = ply

		stool_tr_cached = util.TraceLine(stool_tr)
	end
	return stool_tr_cached
end

--## Keypad STOOL itself ##--

bKeypads.STOOL.Settings = {}

local function print_err_stack(err)
	ErrorNoHalt(err .. "\n")
	debug.Trace()
end

function bKeypads.STOOL.LeftClick(self, tr)
	if not IsFirstTimePredicted() then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return false end

	if not tr.HitPos or (IsValid(tr.Entity) and tr.Entity:IsPlayer()) then return false end

	local isUpdating = IsValid(tr.Entity) and tr.Entity.bKeypad
	if not isUpdating and not bKeypads.STOOL:CheckLimit(ply, bKeypads.STOOL.LIMIT_KEYPADS) then return true end

	local KeypadOnlyFadingDoors = bKeypads.Config.KeypadOnlyFadingDoors and not bKeypads.Permissions:Check(ply, "keypads/bypass_keypad_only_fading_doors")
	if not isUpdating and KeypadOnlyFadingDoors and (tr.Entity == game.GetWorld() or not bKeypads.FadingDoors:CanFadingDoor(tr.Entity)) then
		return false
	end

	local authMode = self:GetClientNumber("auth_mode")

	if (
		(authMode ~= bKeypads.AUTH_MODE.KEYCARD or not bKeypads.Config.Scanning.ScanMethods.EnableKeycards) and
		(authMode ~= bKeypads.AUTH_MODE.FACEID or not bKeypads.Config.Scanning.ScanMethods.EnableFaceID) and
		(authMode ~= bKeypads.AUTH_MODE.PIN or not bKeypads.Config.Scanning.ScanMethods.EnablePIN)
	) then return false end

	if not bKeypads.Permissions:Check(ply, "access_methods/" .. (
		(authMode == bKeypads.AUTH_MODE.KEYCARD and "keycard") or
		(authMode == bKeypads.AUTH_MODE.FACEID and "faceid") or
		(authMode == bKeypads.AUTH_MODE.PIN and "pin")
	)) then return false end

	local keypad
	local mirrorKeypad
	if SERVER then

		local CreationData = isUpdating and tr.Entity:GetCreationData() or bKeypads.KeypadData:CreationData()
		CreationData.AuthMode = authMode

		CreationData.PIN = authMode == bKeypads.AUTH_MODE.PIN and self:GetClientInfo("pin") or nil

		CreationData.KeypadName = string.sub(self:GetClientInfo("name"), 1, 30)

		CreationData.NoCollide = tobool(self:GetClientNumber("nocollide")) or not bKeypads.Permissions:Check(ply, "keypads/collidable_keypads") or nil
		CreationData.Freeze = tobool(self:GetClientNumber("freeze")) or not bKeypads.Permissions:Check(ply, "keypads/unfrozen_keypads") or nil

		local must_weld = not bKeypads.Permissions:Check(ply, "keypads/unwelded_keypads")
		if KeypadOnlyFadingDoors or (tobool(self:GetClientNumber("weld")) or must_weld) then
			if not isUpdating and (IsValid(tr.Entity) or tr.HitWorld) then
				CreationData.WeldToEnt = tr.Entity
				CreationData.WeldToEntID = tr.Entity:MapCreationID() ~= -1 and tr.Entity:MapCreationID() or nil
				CreationData.WeldBone = tr.PhysicsBone or 0
				CreationData.WeldRemoveOnBreak = KeypadOnlyFadingDoors or nil
			elseif must_weld then
				return false
			end
		else
			CreationData.WeldToEnt = nil
			CreationData.WeldToEntID = nil
		end

		CreationData.Wiremod = tobool(self:GetClientNumber("wiremod")) and bKeypads.Permissions:Check(ply, "keypads/wiremod") or nil -- TODO https://www.gmodstore.com/messages/60657
		CreationData.Uncrackable = tobool(self:GetClientNumber("uncrackable")) and bKeypads.Permissions:Check(ply, "keypads/uncrackable_keypads") or nil

		if not bKeypads.Config.EnableKeyboardPress or not bKeypads.Permissions:Check(ply, "keypads/keyboard_button_simulation") then
			CreationData.GrantedKey = 0
			CreationData.DeniedKey = 0
		else
			CreationData.GrantedKey = self:GetClientNumber("granted_key") or 0
			CreationData.DeniedKey = self:GetClientNumber("denied_key") or 0
		end

		CreationData.GrantedTime = bKeypads.math.min(bKeypads.math.max(self:GetClientNumber("granted_hold_time"), 0, bKeypads.Config.Scanning.AccessGranted.MinimumTime), bKeypads.Config.Scanning.AccessGranted.MaximumTime ~= 0 and bKeypads.Config.Scanning.AccessGranted.MaximumTime or nil)
		CreationData.GrantedDelay = bKeypads.math.max(self:GetClientNumber("granted_initial_delay"), 0)
		CreationData.GrantedRepeats = bKeypads.math.min(bKeypads.math.max(math.Round(self:GetClientNumber("granted_repeats")), 0), bKeypads.Config.Scanning.AccessGranted.MaximumRepeats ~= 0 and bKeypads.Config.Scanning.AccessGranted.MaximumRepeats or nil)
		CreationData.GrantedRepeatDelay = bKeypads.math.max(self:GetClientNumber("granted_repeat_delay"), 0, bKeypads.Config.Scanning.AccessGranted.MinimumRepeatDelay)

		CreationData.DeniedTime = bKeypads.math.min(bKeypads.math.max(self:GetClientNumber("denied_hold_time"), 0, bKeypads.Config.Scanning.AccessDenied.MinimumTime), bKeypads.Config.Scanning.AccessDenied.MaximumTime ~= 0 and bKeypads.Config.Scanning.AccessDenied.MaximumTime or nil)
		CreationData.DeniedDelay = bKeypads.math.max(self:GetClientNumber("denied_initial_delay"), 0)
		CreationData.DeniedRepeats = bKeypads.math.min(bKeypads.math.max(math.Round(self:GetClientNumber("denied_repeats")), 0), bKeypads.Config.Scanning.AccessDenied.MaximumRepeats ~= 0 and bKeypads.Config.Scanning.AccessDenied.MaximumRepeats or nil)
		CreationData.DeniedRepeatDelay = bKeypads.math.max(self:GetClientNumber("denied_repeat_delay"), 0, bKeypads.Config.Scanning.AccessDenied.MinimumRepeatDelay)

		CreationData.ChargeUnauthorized = tobool(self:GetClientNumber("charge_unauthorized")) and bKeypads.Permissions:Check(ply, "keypads/payments") or nil

		CreationData.GrantedNotifications = tobool(self:GetClientNumber("granted_notification")) and bKeypads.Permissions:Check(ply, "notifications/access_granted") or nil
		CreationData.DeniedNotifications = tobool(self:GetClientNumber("denied_notification")) and bKeypads.Permissions:Check(ply, "notifications/access_denied") or nil

		CreationData.BackgroundColor = (tobool(self:GetClientNumber("rainbow_background_color")) and bKeypads.Permissions:Check(ply, "keypads/appearance/rainbows") and bKeypads.STOOL.RainbowBackgroundColor) or (authMode ~= bKeypads.AUTH_MODE.PIN and bKeypads.Permissions:Check(ply, "keypads/appearance/bg_color") and self:GetClientNumber("background_color")) or nil

		CreationData.Destructible = bKeypads.Config.KeypadDestruction.Enable
		if bKeypads.Config.KeypadDestruction.Enable then
			if bKeypads.Permissions:Check(ply, "destruction/indestructible") then
				CreationData.Destructible = not tobool(self:GetClientNumber("indestructible"))
				if CreationData.Destructible then
					CreationData.MaxHealth = math.max(self:GetClientNumber("max_health"), 1)
					CreationData.Shield = math.max(self:GetClientNumber("shield"), 0)
				end
			end
		else
			if bKeypads.Permissions:Check(ply, "destruction/destructible") then
				CreationData.Destructible = tobool(self:GetClientNumber("destructible"))
				if CreationData.Destructible then
					CreationData.MaxHealth = math.max(self:GetClientNumber("max_health"), 1)
					CreationData.Shield = math.max(self:GetClientNumber("shield"), 0)
				end
			end
		end

		CreationData.ImageURL = bKeypads.Config.Appearance.CustomImages.Enable and bKeypads.Permissions:Check(ply, "keypads/appearance/custom_img") and self:GetClientInfo("image_url") or ""
		if #CreationData.ImageURL == 0 or not bKeypads.KeypadImages:VerifyURL(CreationData.ImageURL) then
			CreationData.ImageURL = nil
		end

		if isUpdating then
			tr.Entity:Reset()
			tr.Entity:SetCreationData(CreationData)
			bKeypads:FetchAccessMatrix(ply, tr.Entity)
		else

			CreationData.Creator = ply

			local pos, angles = self:CalculateKeypadPos(tr)
			keypad = bKeypads:CreateKeypad(pos, angles, CreationData)

			ply:AddCount("_bkeypads", keypad)
			ply:AddCleanup("_bkeypads", keypad)

			if bKeypads.Config.KeypadMirroring and self:GetClientNumber("mirror") == 1 and bKeypads.Permissions:Check(ply, "mirror_keypads") then
				local mirrorPos, mirrorAng = self:CalculateMirroredKeypadPos(keypad, tr)
				if mirrorPos and mirrorAng then
					mirrorKeypad = bKeypads:CreateKeypad(mirrorPos, mirrorAng, CreationData)
				end
			end

			bKeypads:FetchAccessMatrix(ply, keypad, mirrorKeypad)

			if IsValid(mirrorKeypad) then
				timer.Simple(0, function()
					if IsValid(mirrorKeypad) and IsValid(keypad) then
						constraint.Weld(mirrorKeypad, keypad, 0, 0, 0, true, true)
					else
						if IsValid(mirrorKeypad) then
							mirrorKeypad:Remove()
						elseif IsValid(keypad) then
							keypad:Remove()
						end
					end
				end)

				bKeypads:FetchAccessMatrix(ply, mirrorKeypad)

				undo.Create("bKeypad")
					undo.AddEntity(keypad)
					undo.AddEntity(mirrorKeypad)
					undo.SetPlayer(ply)
				undo.Finish()

				ply:AddCleanup("_bkeypads", mirrorKeypad)

				bKeypads.KeypadLinking:Link(keypad, mirrorKeypad)
			else
				undo.Create("bKeypad")
					undo.AddEntity(keypad)
					undo.SetPlayer(ply)
				undo.Finish()
			end

		end

	end

	if not isUpdating and self:AutoFadingDoor() and bKeypads.Permissions:Check(ply, "fading_doors/create") then
		local tool = ply:GetTool("bkeypads_fading_door")
		if tool then
			if bKeypads.FadingDoors:CanFadingDoor(tr.Entity) and not bKeypads.FadingDoors:IsFadingDoor(tr.Entity) then
				bKeypads.FadingDoors.STOOL.LeftClick(tool, tr)
			end
			if SERVER and IsValid(keypad) and bKeypads.FadingDoors:IsFadingDoor(tr.Entity) and hook.Run("CanTool", ply, tr, "bkeypads_linker") then
				local links = bKeypads.FadingDoors:GetLinks(tr.Entity)
				if not links or not IsValid(links[keypad]) then
					bKeypads.FadingDoors:Link(keypad, tr.Entity, true, ply)
				end
				if IsValid(mirrorKeypad) and (not links or not IsValid(links[mirrorKeypad])) then
					bKeypads.FadingDoors:Link(mirrorKeypad, tr.Entity, true, ply)
				end
			end
		end
	end

	return true
end

if SERVER then
	util.AddNetworkString("bKeypads.KeypadAccessMatrix.Copy")
end
function bKeypads.STOOL.RightClick(self, tr)
	if not IsValid(self:GetOwner()) or not IsValid(tr.Entity) or not tr.Entity.bKeypad or tr.Entity:GetAuthMode() == bKeypads.AUTH_MODE.PIN then return false end

	if CLIENT then
		if IsFirstTimePredicted() then
			surface.PlaySound("garrysmod/balloon_pop_cute.wav")
			notification.AddProgress("KeypadAccessMatrixCopying", bKeypads.L("KeypadAccessMatrixCopying"))
			return true
		end
		return false
	else
		net.Start("bKeypads.KeypadAccessMatrix.Copy")
			bKeypads.KeypadData.Net:Serialize(tr.Entity.AccessMatrix)
			net.WriteUInt(tr.Entity:GetAuthMode(), 4)
		net.Send(self:GetOwner())
	end

	return true
end

if CLIENT then
	local matKeycard = Material("bkeypads/keycard")

	local function NumericOnly(self, c)
		if self:GetValue():sub(1,1) == "0" then
			return c == "0" or self:GetCaretPos() > 0
		end
		if c == "0" then
			return self:GetCaretPos() == 0 and #self:GetValue() > 0
		end
		return tonumber(c) == nil
	end

	local function NumericOnlyBounds(self)
		local n = tonumber(self:GetValue())
		if not n or (self.m_iMinimum ~= nil and n < self.m_iMinimum) or (self.m_iMaximum ~= nil and n > self.m_iMaximum) then
			self:SetText(tostring(self.m_iDefault))
		end
	end

	--## VGUI ##--

	local AccessOptions = {
		[bKeypads.ACCESS_GROUP.PLAYER] = function(AccessTable, AccessType, menu)
			if AccessType == bKeypads.ACCESS_TYPE.WHITELIST then
				local op = menu:AddOption(L("AddGroup"):format(L"GroupMe"), function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.PLAYER][LocalPlayer():SteamID()] = LocalPlayer():Nick()
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end)
				op:SetIcon("icon16/box.png")

				op.m_Image.AvatarImage = vgui.Create("AvatarImage", op.m_Image)
				op.m_Image.AvatarImage:SetSteamID(LocalPlayer():SteamID64(), 32)
				op.m_Image.AvatarImage:Dock(FILL)
			end

			menu:AddOption(L("AddGroup"):format(L"Player"), function()
				bKeypads.STOOL.BlockSpawnmenuClose = true
				bKeypads.PlayerSelector:Open(function(steamid64s)
					bKeypads.STOOL.BlockSpawnmenuClose = false
					for steamid64, nick in pairs(steamid64s) do
						local ply = bKeypads.player.GetBySteamID64(steamid64)
						AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.PLAYER][util.SteamIDFrom64(steamid64)] = IsValid(ply) and ply:Nick() or (isstring(nick) and nick) or false
						AccessTable:ResolveConflicts(AccessType)
					end
					AccessTable:Populate()
				end)
			end):SetIcon("icon16/user.png")
		end,

		[bKeypads.ACCESS_GROUP.KEYCARD_LEVEL] = function(AccessTable, AccessType, menu)
			local AddKeycardLevel, _ = menu:AddSubMenu(L("AddGroup"):format(L"GroupKeycardLevel"))
			_:SetIcon("icon16/vcard.png")

			for level, data in SortedPairs(bKeypads.Keycards.Levels) do
				bKeypads.DermaMenuOption_Color(AddKeycardLevel:AddOption("[" .. level .. "] " .. data.Name, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.KEYCARD_LEVEL][level] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end), data.Color or Color(255,0,0))
			end

			if AccessType == bKeypads.ACCESS_TYPE.WHITELIST then
				-- bKeypads.ACCESS_GROUP.SUPERIOR_KEYCARDS
				AddKeycardLevel:AddOption(L"AllSuperiorKeycards", function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.SUPERIOR_KEYCARDS] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end):SetIcon("icon16/sitemap_color.png")
			end
		end,

		[bKeypads.ACCESS_GROUP.STEAM_FRIENDS] = function(AccessTable, AccessType, menu)
			menu:AddOption(L"SteamFriends", function()
				AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.STEAM_FRIENDS] = true
				AccessTable:ResolveConflicts(AccessType)
				AccessTable:Populate()
				surface.PlaySound("garrysmod/ui_click.wav")
			end):SetIcon("icon16/emoticon_grin.png")
		end,

		[bKeypads.ACCESS_GROUP.USERGROUP] = function(AccessTable, AccessType, menu)
			local AddUsergroup, _ = menu:AddSubMenu(L("AddGroup"):format(L"Usergroup"))
			_:SetIcon("icon16/shield.png")

			local usergroups = {user = true, admin = true, superadmin = true}
			for _, ply in ipairs(player.GetAll()) do
				if OpenPermissions and OpenPermissions.GetUserGroups then
					for usergroup in pairs(OpenPermissions:GetUserGroups(ply)) do
						usergroups[usergroup] = true
					end
				else
					usergroups[ply:GetUserGroup()] = true
				end
			end

			for usergroup in SortedPairs(usergroups) do
				AddUsergroup:AddOption(usergroup, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.USERGROUP][usergroup] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end):SetIcon((usergroup == "admin" or usergroup == "superadmin") and "icon16/shield.png" or "icon16/group.png")
			end

			AddUsergroup:AddOption(L"CustomEllipsis", function()
				bKeypads.STOOL.BlockSpawnmenuClose = true
				Derma_StringRequest(L("AddGroup"):format(L"Usergroup"), L"EnterUsergroup", "", function(usergroup)
					if usergroup and #usergroup > 0 then
						AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.USERGROUP][usergroup] = true
						AccessTable:ResolveConflicts(AccessType)
						AccessTable:Populate()
						surface.PlaySound("garrysmod/ui_click.wav")
					end
					bKeypads.STOOL.BlockSpawnmenuClose = false
				end, function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
			end):SetIcon("icon16/pencil.png")
		end,

		[bKeypads.ACCESS_GROUP.TEAM] = function(AccessTable, AccessType, menu)
			local AddTeam, _ = menu:AddSubMenu(L("AddGroup"):format(L"Team"))
			_:SetIcon("icon16/flag_purple.png")

			for _, teamTbl in SortedPairsByMemberValue(team.GetAllTeams(), "Name") do
				bKeypads.DermaMenuOption_Color(AddTeam:AddOption(teamTbl.Name, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.TEAM][teamTbl.Name] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end), teamTbl.Color)
			end
		end,

		["DarkRP"] = function(AccessType, menu)
			local DarkRPSubMenu, _ = menu:AddSubMenu("DarkRP")
			_:SetMaterial(Material("vgui/titlebaricon"))
			return DarkRPSubMenu
		end,

		[bKeypads.ACCESS_GROUP.DARKRP_JOB] = function(AccessTable, AccessType, menu, DarkRPSubMenu)
			DarkRPSubMenu:AddOption(L("AddGroup"):format(L"Job"), function()
				bKeypads.STOOL.BlockSpawnmenuClose = true
				bKeypads.JobSelector:Open(function(commands)
					bKeypads.STOOL.BlockSpawnmenuClose = false
					if #commands > 0 and IsValid(AccessTable) then
						for _, command in ipairs(commands) do
							AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.DARKRP_JOB][command] = true
							AccessTable:ResolveConflicts(AccessType)
						end
						AccessTable:Populate()
					end
				end)
			end):SetIcon("icon16/user_gray.png")
		end,

		[bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY] = function(AccessTable, AccessType, menu, DarkRPSubMenu)
			local AddJobCategory, _ = DarkRPSubMenu:AddSubMenu(L("AddGroup"):format(L"GroupJobCategory"))
			_:SetIcon("icon16/user_gray.png")

			for _, category in SortedPairsByMemberValue(DarkRP.getCategories().jobs, "name") do
				bKeypads.DermaMenuOption_Color(AddJobCategory:AddOption(category.name, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY][category.name] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end), category.color)
			end
		end,

		[bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP] = function(AccessTable, AccessType, menu, DarkRPSubMenu)
			local AddDoorGroupCategory, _ = DarkRPSubMenu:AddSubMenu(L("AddGroup"):format(L"GroupDoorGroup"))
			_:SetIcon("icon16/door.png")

			for _, doorGroup in SortedPairsByMemberValue(RPExtraTeamDoors, "name") do
				local opt = AddDoorGroupCategory:AddOption(doorGroup.name, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP][doorGroup.name] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end)
				if doorGroup[1] then
					bKeypads.DermaMenuOption_Color(opt, team.GetColor(doorGroup[1]))
				else
					opt:SetIcon("icon16/door.png")
				end
			end
		end,

		[bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP] = function(AccessTable, AccessType, menu, DarkRPSubMenu)
			local AddAgendaGroupCategory, _ = DarkRPSubMenu:AddSubMenu(L("AddGroup"):format(L"GroupAgendaGroup"))
			_:SetIcon("icon16/sound.png")

			local added = {}
			for _, agenda in SortedPairsByMemberValue(DarkRP.getAgendas(), "Title") do
				if not added[agenda] then added[agenda] = true else continue end
				local opt = AddAgendaGroupCategory:AddOption(agenda.Title, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP][agenda.Title] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end)

				if isnumber(agenda.Manager) then
					bKeypads.DermaMenuOption_Color(opt, team.GetColor(agenda.Manager))
				else
					local job = agenda.Manager[1] or agenda.Listeners[1]
					if job then
						bKeypads.DermaMenuOption_Color(opt, team.GetColor(job))
					else
						opt:SetIcon("icon16/comments.png")
					end
				end
			end
		end,

		[bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP] = function(AccessTable, AccessType, menu, DarkRPSubMenu)
			local AddDemoteGroupCategory, _ = DarkRPSubMenu:AddSubMenu(L("AddGroup"):format(L"GroupDemoteGroup"))
			_:SetIcon("icon16/report_user.png")

			local added = {}
			for job, demoteGroup in SortedPairsByMemberValue(DarkRP.getDemoteGroups(), "name") do
				if not added[demoteGroup] then added[demoteGroup] = true else continue end
				if not demoteGroup.name then continue end

				bKeypads.DermaMenuOption_Color(AddDemoteGroupCategory:AddOption(demoteGroup.name, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP][demoteGroup.name] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end), team.GetColor(job))
			end
		end,

		["Helix"] = function(AccessType, menu)
			local HelixSubMenu, _ = menu:AddSubMenu("Helix")
			_:SetMaterial(Material("vgui/titlebaricon"))
			return HelixSubMenu
		end,

		[bKeypads.ACCESS_GROUP.HELIX_FLAG] = function(AccessTable, AccessType, menu, HelixSubMenu)
			local AddHelixFlagCategory, _ = HelixSubMenu:AddSubMenu(L("AddGroup"):format(L"Flag"))
			_:SetIcon("icon16/flag_green.png")

			for flag, data in SortedPairs(ix.flag.list) do
				local op = AddHelixFlagCategory:AddOption(flag, function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.HELIX_FLAG][flag] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end)
				op:SetIcon("icon16/flag_green.png")
				op.bKeypads_Tooltip = data.description
			end
		end,

		["Mac's Rank System"] = function(AccessType, menu)
			local MRSSubmenu, _ = menu:AddSubMenu("Mac's Rank System")
			_:SetMaterial(Material("icon16/award_star_gold_1.png"))
			return MRSSubmenu
		end,

		[bKeypads.ACCESS_GROUP.MRS_RANK] = function(AccessTable, AccessType, menu, MRSSubmenu)
			if AccessType == bKeypads.ACCESS_TYPE.WHITELIST then
				-- bKeypads.ACCESS_GROUP.MRS_SUPERIOR_RANKS
				MRSSubmenu:AddOption(L"AllSuperiorRanks", function()
					AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.MRS_SUPERIOR_RANKS] = true
					AccessTable:ResolveConflicts(AccessType)
					AccessTable:Populate()
					surface.PlaySound("garrysmod/ui_click.wav")
				end):SetIcon("icon16/sitemap_color.png")
			end

			for rankGroup, rankGroupData in SortedPairs(MRS.Ranks) do
				if table.IsEmpty(rankGroupData.ranks) then
					continue
				end

				local rankGroupCategory, _ = MRSSubmenu:AddSubMenu(rankGroup)
				_:SetIcon("icon16/award_star_gold_1.png")

				for rank, data in pairs(rankGroupData.ranks) do
					local op = rankGroupCategory:AddOption(data.name, function()
						AccessTable:GetAccessMatrix()[AccessType][bKeypads.ACCESS_GROUP.MRS_RANK][data.name .. "\n" .. rankGroup] = true
						AccessTable:ResolveConflicts(AccessType)
						AccessTable:Populate()
						surface.PlaySound("garrysmod/ui_click.wav")
					end)
					op:SetIcon("icon16/award_star_gold_1.png")
					op.bKeypads_Tooltip = data.description
				end
			end
		end,
	}

	local function RainbowLabelPaint(self)
		local txt, rainbow = bKeypads.L("RainbowBackground"), not bKeypads.Performance:Optimizing() and self.bkeypads_rainbow_background_color:GetBool()
		if rainbow then
			txt = txt:upper()
			if self:GetText() ~= " " then self:SetText(" ") end
		else
			if self:GetText() ~= txt then
				self:SetText(txt)
				self:InvalidateParent(true)
			end
			return
		end

		local dc = DisableClipping(true)

		surface.SetFont(self:GetFont() == "DermaDefault" and "DermaDefaultBold" or self:GetFont())

		local shakeX, shakeY = math.Rand(-1, 1), math.Rand(-1, 1)
		surface.SetTextColor(self:GetColor())
		surface.SetTextPos(shakeX * 2, shakeY * 2)
		surface.DrawText(txt)

		surface.SetTextPos(0, 0)
		local txt_len = #txt
		local timeStep = CurTime() % txt_len
		for i = 1, txt_len do
			surface.SetTextColor(bKeypads:Rainbow(((((i + timeStep) % (txt_len - 1)) + 1) / txt_len) * 360))
			surface.DrawText(txt[i])
		end

		DisableClipping(dc)
	end

	local function BtnContainer_PerformLayout(self, w)
		self.Button1:Dock(LEFT)
		self.Button1:SetWide((w / 2) - 5)
		self.Button2:Dock(RIGHT)
		self.Button2:SetWide((w / 2) - 5)
	end

	local function HelpCategory_OnToggle(self)
		if not self:GetExpanded() then
			cookie.Set("bkeypads_help_viewed", 1)
		end
	end

	local function MethodBtnContainer_PerformLayout(self, w, h)
		local methods = (self.PIN:IsVisible() and 1 or 0) + (self.Keycard:IsVisible() and 1 or 0) + (self.FaceID:IsVisible() and 1 or 0)

		local space = math.min((w - (10 * (methods - 1))) / 3, 75)

		self:SetTall(space)
		self.PIN:SetSize(space - 14, space - 14)
		self.FaceID:SetSize(space - 14, space - 14)
		self.Keycard:SetSize(space - 14, space - 14)

		local btn_w = (methods * space) + ((methods - 1) * 10)
		local x = (w - btn_w) / 2

		if self.PIN:IsVisible() then
			self.PIN:SetPos(x + 7, 0)
			self.PIN:CenterVertical()

			x = x + space + 10
		end

		if self.FaceID:IsVisible() then
			self.FaceID:SetPos(x + 7, 0)
			self.FaceID:CenterVertical()

			x = x + space + 10
		end

		if self.Keycard:IsVisible() then
			self.Keycard:SetPos(x + 7, 0)
			self.Keycard:CenterVertical()

			--x = x + space + 10
		end
	end

	local bkeypads_auth_mode, authMethodAnimStart, authMethodAnimXStart, authMethodAnimX
	local function MethodBtnAnim(self)
		local x,y
		local AuthMode = bkeypads_auth_mode:GetInt()
		if AuthMode == bKeypads.AUTH_MODE.KEYCARD then
			x,y = self.Keycard:GetPos()
		elseif AuthMode == bKeypads.AUTH_MODE.PIN then
			x,y = self.PIN:GetPos()
		elseif AuthMode == bKeypads.AUTH_MODE.FACEID then
			x,y = self.FaceID:GetPos()
		end

		authMethodAnimX = x

		return x,y
	end

	local function MethodBtnClickSwitch(self)
		authMethodAnimStart, authMethodAnimXStart = SysTime(), authMethodAnimX
		bkeypads_auth_mode:SetInt(self.AuthMode)
		self:GetParent().CPanel.AccessCategory:AuthModeChanged(self.AuthMode)
		self:GetParent().CPanel.AppearanceCategory:AuthModeChanged(self.AuthMode)
	end

	local function MethodBtnClick(self)
		self:DoSwitch(self)
		RunConsoleCommand("gmod_tool", "bkeypads")
		surface.PlaySound("ui/buttonclick.wav")
	end

	local function MethodBtnContainer_PaintOver(self, w, h)
		surface.SetDrawColor(0,0,0)

		local x,y = MethodBtnAnim(self)
		local frac = math.Clamp(math.TimeFraction(authMethodAnimStart, authMethodAnimStart + .2, SysTime()), 0, 1)
		x = Lerp(bKeypads.ease.InOutSine(frac), authMethodAnimXStart, authMethodAnimX)

		local methods = (self.PIN:IsVisible() and 1 or 0) + (self.Keycard:IsVisible() and 1 or 0) + (self.FaceID:IsVisible() and 1 or 0)
		local space = math.min((w - (10 * (methods - 1))) / 3, 75)
		surface.DrawOutlinedRect(x - 6 - 1, y - 6 - 1, space, space)
		surface.DrawOutlinedRect(x - 6, y - 6, space - 2, space - 2)
	end

	local function AccessBtnContainer_PerformLayout(self,w,h)
		self.WhitelistBtn:SetWide((w / 2) - 5)
		self.BlacklistBtn:SetWide((w / 2) - 5)
	end

	local function SaveKeypadAllowInput(self, c)
		return not c:match("[A-Za-z0-9-_]")
	end

	local function PaymentEntryAllowInput(self, c)
		if c == "0" then
			return #self:GetValue() ~= 0 and (self:GetValue() == "0" or self:GetCaretPos() == 0)
		else
			if not c:match("[1-9]") then return true end
			return self:GetValue() == "0" and self:GetCaretPos() ~= 0
		end
	end

	local function MaximumCharsAllowInput(self, c)
		if self._AllowInput and self:_AllowInput(c) == true then return true end
		if not self.m_MaximumChars then return end
		if #self:GetValue() + 1 >= self.m_MaximumChars then
			return true
		end
	end

	function bKeypads.STOOL.BuildCPanel(CPanel)
		local isMainCPanel = controlpanel.Get("bkeypads") == CPanel
		local AccessTable

		bKeypads:InjectSmoothScroll(CPanel)

		bkeypads_auth_mode = bkeypads_auth_mode or GetConVar("bkeypads_auth_mode")
		local bkeypads_background_color = GetConVar("bkeypads_background_color")
		local bkeypads_image_url = GetConVar("bkeypads_image_url")

		bKeypads:STOOLMatrix(CPanel)

		local KeypadName = bKeypads:RecursiveTooltip(L"KeypadNameTip", CPanel:TextEntry(L"Name", "bkeypads_name"))
		KeypadName.m_MaximumChars = 23
		KeypadName.AllowInput = MaximumCharsAllowInput

		local AutoFadingDoor = bKeypads:RecursiveTooltip(L"AutoFadingDoorTip", CPanel:CheckBox(L"AutoFadingDoor", "bkeypads_auto_fading_door"))
		local MirrorPlacement = bKeypads:RecursiveTooltip(L"MirrorPlacementTip", CPanel:CheckBox(L"MirrorPlacement", "bkeypads_mirror"))

		--## HELP ##--

		CPanel.HelpCategory = vgui.Create("DForm", CPanel)
		CPanel.HelpCategory:SetLabel(L"Help")
		CPanel.HelpCategory:SetExpanded(cookie.GetNumber("bkeypads_help_viewed", 0) == 0)
		CPanel.HelpCategory.OnToggle = HelpCategory_OnToggle

			local img = vgui.Create("bKeypads.DockedImage", CPanel.HelpCategory)
			img:SetMaterial(Material("bkeypads/keypads.png", "smooth"))
			CPanel.HelpCategory:AddItem(img)

			CPanel.HelpCategory:Help(L"ToolHelp1" .. "\n\n" .. L"ToolHelp2" .. "\n\n" .. L"ToolHelp3" .. "\n\n" .. L"ToolHelp4"):DockMargin(0, 0, 0, 0)

			CPanel.Tutorial = vgui.Create("DButton", CPanel)
			CPanel.Tutorial:SetText(L"Tutorial")
			CPanel.Tutorial:SetIcon("icon16/emoticon_grin.png")
			CPanel.Tutorial:SetTall(25)
			CPanel.Tutorial.DoClick = function()
				bKeypads.Tutorial:OpenMenu()
			end
			-- TODO write wiki and add https://youtu.be/IK4TrpkGBLs [FR]

			CPanel.HelpCategory:AddItem(CPanel.Tutorial)

		CPanel:AddItem(CPanel.HelpCategory)

		--## SAVING ##--

		CPanel.SavesCategory = vgui.Create("DForm", CPanel)
		CPanel.SavesCategory:SetLabel(L"SavedKeypads")
		CPanel.SavesCategory:SetExpanded(false)

			bKeypads:AddHelp(CPanel.SavesCategory, L"SaveLoadTip"):DockMargin(0, 0, 0, 0)

			CPanel.FileSelection = vgui.Create("DListView", CPanel.SavesCategory)
			CPanel.FileSelection:SetTall(150)
			CPanel.FileSelection:AddColumn(L"Name")
			CPanel.FileSelection:AddColumn(L"Added")
			function CPanel.FileSelection:Populate()
				self:Clear()

				local savedKeypads = {}
				for _, f in ipairs((file.Find("bkeypads/saved/*.json", "DATA"))) do
					table.insert(savedKeypads, {LastModified = file.Time("bkeypads/saved/" .. f, "DATA"), Name = f:sub(1,-2-5-5)})
				end
				table.SortByMember(savedKeypads, "LastModified")
				for _, f in ipairs(savedKeypads) do
					CPanel.FileSelection:AddLine(f.Name, os.date("%x %X", f.LastModified)).Name = f.Name
				end
			end
			CPanel.FileSelection:Populate()

		CPanel.SavesCategory:AddItem(CPanel.FileSelection)

			local BtnContainer = vgui.Create("DPanel", CPanel.SavesCategory)
			BtnContainer.Paint = nil
			BtnContainer.PerformLayout = BtnContainer_PerformLayout

				CPanel.LoadSave = vgui.Create("DButton", BtnContainer)
				CPanel.LoadSave:SetText(L"LoadSave")
				CPanel.LoadSave:SetIcon("icon16/page_lightning.png")
				CPanel.LoadSave:SetTall(25)
				CPanel.LoadSave:SetDisabled(true)

				CPanel.DeleteSave = vgui.Create("DButton", BtnContainer)
				CPanel.DeleteSave:SetText(L"Delete")
				CPanel.DeleteSave:SetIcon("icon16/cancel.png")
				CPanel.DeleteSave:SetTall(25)
				CPanel.DeleteSave:SetDisabled(true)
				CPanel.DeleteSave.DoClick = function(self)
					surface.PlaySound("common/warning.wav")

					bKeypads.STOOL.BlockSpawnmenuClose = true

					local _, line = CPanel.FileSelection:GetSelectedLine()
					Derma_Query((bKeypads.L("DeleteSaveConfirm")):format(line.Name), L"Delete", L"Yes", function()
						surface.PlaySound("npc/roller/remote_yes.wav")

						bKeypads.STOOL.BlockSpawnmenuClose = false

						file.Delete("bkeypads/saved/" .. line.Name .. "_stool.json")
						file.Delete("bkeypads/saved/" .. line.Name .. "_access.dat")

						self:SetDisabled(true)
						CPanel.LoadSave:SetDisabled(true)
						CPanel.FileSelection:Populate()
					end, L"Cancel", function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
				end

				BtnContainer.Button1 = CPanel.LoadSave
				BtnContainer.Button2 = CPanel.DeleteSave

		CPanel.SavesCategory:AddItem(BtnContainer)

			CPanel.SaveKeypad = vgui.Create("DButton", CPanel.SavesCategory)
			CPanel.SaveKeypad:SetText(L"SaveKeypad")
			CPanel.SaveKeypad:SetIcon("icon16/page_save.png")
			CPanel.SaveKeypad:SetTall(25)
			CPanel.SaveKeypad.DoClick = function()
				bKeypads.STOOL.BlockSpawnmenuClose = true

				local Window = Derma_StringRequest(L"SaveKeypad", L"SaveKeypadFileName", "", function(filename)
					if #filename > 0 then
						local function DoSave()
							surface.PlaySound("garrysmod/content_downloaded.wav")
							bKeypads.STOOL.BlockSpawnmenuClose = false

							local savedKeypad = {}
							for convar_name, def in pairs(bKeypads_STOOL_CONVARS) do
								local convar = GetConVar("bkeypads_" .. convar_name)
								if isnumber(def) then
									local fl = convar:GetFloat()
									savedKeypad[convar_name] = fl % 1 == 0 and convar:GetInt() or fl
								else
									savedKeypad[convar_name] = convar:GetString()
								end
							end
							file.Write("bkeypads/saved/" .. filename .. "_stool.json", util.TableToJSON(savedKeypad))
							bKeypads.KeypadData.File:Serialize(bKeypads.KeypadData.File:Open("bkeypads/saved/" .. filename .. "_access.dat", true, "DATA"), AccessTable:GetAccessMatrix())

							CPanel.LoadSave:SetDisabled(true)
							CPanel.DeleteSave:SetDisabled(true)
							CPanel.FileSelection:Populate()
						end
						if file.Exists("bkeypads/saved/" .. filename .. "_stool.json", "DATA") then
							surface.PlaySound("npc/roller/remote_yes.wav")
							Derma_Query((bKeypads.L("SaveKeypadAlreadyExists")):format(os.date("%c", file.Time("bkeypads/saved/" .. filename .. "_stool.json", "DATA"))), L"SaveKeypad", L"Yes", DoSave, L"Cancel")
						else
							DoSave()
						end
					else
						bKeypads.STOOL.BlockSpawnmenuClose = false
					end
				end, function() bKeypads.STOOL.BlockSpawnmenuClose = false end)

				local TextEntry = Window:Find("DTextEntry")
				TextEntry:SetAllowNonAsciiCharacters(false)
				TextEntry._AllowInput = SaveKeypadAllowInput
				TextEntry.m_MaximumChars = 30
				TextEntry.AllowInput = MaximumCharsAllowInput
			end

		function CPanel.FileSelection:OnRowSelected(index, line)
			CPanel.DeleteSave:SetDisabled(false)
			CPanel.LoadSave:SetDisabled(false)
		end

		CPanel.SavesCategory:AddItem(CPanel.SaveKeypad)

		CPanel:AddItem(CPanel.SavesCategory)

		--## DESTRUCTION ##--

		CPanel.DestructionCategory = vgui.Create("DForm", CPanel)
		CPanel.DestructionCategory:SetLabel(L"Destruction")
		CPanel.DestructionCategory:SetExpanded(false)

			CPanel.DestructionCategory.Indestructible = CPanel.DestructionCategory:CheckBox(L"Indestructible", "bkeypads_indestructible")
			bKeypads:AddShieldIcon(CPanel.DestructionCategory.Indestructible)

			CPanel.DestructionCategory.Destructible = CPanel.DestructionCategory:CheckBox(L"Destructible", "bkeypads_destructible")
			bKeypads:AddShieldIcon(CPanel.DestructionCategory.Destructible)

			CPanel.DestructionCategory.MaxHealth = CPanel.DestructionCategory:TextEntry(L"MaxHealth", "bkeypads_max_health")
			CPanel.DestructionCategory.MaxHealth.m_iDefault = bKeypads.Config.KeypadDestruction.KeypadHealth
			CPanel.DestructionCategory.MaxHealth.m_iMinimum = 1
			CPanel.DestructionCategory.MaxHealth.AllowInput = NumericOnly
			CPanel.DestructionCategory.MaxHealth.OnValueChange = NumericOnlyBounds
			bKeypads:AddShieldIcon(CPanel.DestructionCategory.MaxHealth)

			CPanel.DestructionCategory.Shield = CPanel.DestructionCategory:TextEntry(L"Shield", "bkeypads_shield")
			CPanel.DestructionCategory.Shield.m_iDefault = 0
			CPanel.DestructionCategory.Shield.m_iMinimum = 0
			CPanel.DestructionCategory.Shield.AllowInput = NumericOnly
			CPanel.DestructionCategory.Shield.OnValueChange = NumericOnlyBounds
			bKeypads:AddShieldIcon(CPanel.DestructionCategory.Shield)

		CPanel:AddItem(CPanel.DestructionCategory)

		--## NOTIFICATIONS ##--

		CPanel.NotificationsCategory = vgui.Create("DForm", CPanel)
		CPanel.NotificationsCategory:SetLabel(L"Notifications")
		CPanel.NotificationsCategory:SetExpanded(GetConVar("bkeypads_granted_notification"):GetBool() or GetConVar("bkeypads_denied_notification"):GetBool())

			CPanel.NotificationsCategory.AccessGranted = CPanel.NotificationsCategory:CheckBox(L"AccessGranted", "bkeypads_granted_notification")
			CPanel.NotificationsCategory.AccessDenied  = CPanel.NotificationsCategory:CheckBox(L"AccessDenied", "bkeypads_denied_notification")

			bKeypads:RecursiveTooltip(L"AccessGrantedNotificationTip", CPanel.NotificationsCategory.AccessGranted)
			bKeypads:RecursiveTooltip(L"AccessDeniedNotificationTip", CPanel.NotificationsCategory.AccessDenied)

		CPanel:AddItem(CPanel.NotificationsCategory)

		--## CONFIG ##--

		CPanel.ConfigCategory = vgui.Create("DForm", CPanel)
		CPanel.ConfigCategory:SetLabel(L"Configuration")

			local NoCollideCheckbox = bKeypads:RecursiveTooltip(L"NoCollideTip", CPanel.ConfigCategory:CheckBox(L"NoCollide", "bkeypads_nocollide"))
			local FreezeCheckbox = bKeypads:RecursiveTooltip(L"FreezeTip", CPanel.ConfigCategory:CheckBox(L"Freeze", "bkeypads_freeze"))
			local WeldCheckbox = bKeypads:RecursiveTooltip(L"WeldTip", CPanel.ConfigCategory:CheckBox(L"Weld", "bkeypads_weld"))

			local WiremodCheckbox = bKeypads:RecursiveTooltip(L"WiremodTip", CPanel.ConfigCategory:CheckBox("Wiremod", "bkeypads_wiremod"))

			local UncrackableCheckbox = CPanel.ConfigCategory:CheckBox(L"Uncrackable", "bkeypads_uncrackable")
			bKeypads:AddShieldIcon(UncrackableCheckbox)
			bKeypads:RecursiveTooltip(L"UncrackableTip" .. "\n" .. L"UncrackableIncompatibilitiesTip", UncrackableCheckbox)

		CPanel:AddItem(CPanel.ConfigCategory)

		--## METHOD ##--

		CPanel.MethodCategory = vgui.Create("DForm", CPanel)
		CPanel.MethodCategory:SetLabel(L"KeypadMethod")

			local MethodBtnContainer = vgui.Create("DPanel", CPanel.MethodCategory)
			MethodBtnContainer.CPanel = CPanel
			MethodBtnContainer.Paint = nil
			MethodBtnContainer:SetTall(64 + 20)
			MethodBtnContainer.PerformLayout = MethodBtnContainer_PerformLayout

			MethodBtnContainer.PIN = vgui.Create("DImageButton", MethodBtnContainer)
			MethodBtnContainer.PIN.AuthMode = bKeypads.AUTH_MODE.PIN
			MethodBtnContainer.PIN:SetSize(64,64)
			MethodBtnContainer.PIN.bKeypads_Tooltip = L"PINTip"
			MethodBtnContainer.PIN.DoClick = MethodBtnClick
			MethodBtnContainer.PIN.DoSwitch = MethodBtnClickSwitch
			MethodBtnContainer.PIN:SetMaterial(Material("bkeypads/method_pin"))
			MethodBtnContainer.PIN:SetColor(bKeypads.COLOR.BLACK)

			MethodBtnContainer.FaceID = vgui.Create("DImageButton", MethodBtnContainer)
			MethodBtnContainer.FaceID.AuthMode = bKeypads.AUTH_MODE.FACEID
			MethodBtnContainer.FaceID:SetSize(64,64)
			MethodBtnContainer.FaceID.bKeypads_Tooltip = L"FaceIDTip"
			MethodBtnContainer.FaceID.DoClick = MethodBtnClick
			MethodBtnContainer.FaceID.DoSwitch = MethodBtnClickSwitch
			MethodBtnContainer.FaceID:SetMaterial(Material("bkeypads/face_id"))
			MethodBtnContainer.FaceID:SetColor(bKeypads.COLOR.BLACK)

			MethodBtnContainer.Keycard = vgui.Create("DImageButton", MethodBtnContainer)
			MethodBtnContainer.Keycard.AuthMode = bKeypads.AUTH_MODE.KEYCARD
			MethodBtnContainer.Keycard:SetSize(64,64)
			MethodBtnContainer.Keycard.bKeypads_Tooltip = L"KeycardTip"
			MethodBtnContainer.Keycard.DoClick = MethodBtnClick
			MethodBtnContainer.Keycard.DoSwitch = MethodBtnClickSwitch
			MethodBtnContainer.Keycard:SetMaterial(matKeycard)
			MethodBtnContainer.Keycard:SetColor(bKeypads.COLOR.BLACK)

			MethodBtnAnim(MethodBtnContainer)
			authMethodAnimStart = SysTime() - .2
			authMethodAnimXStart = authMethodAnimX
			MethodBtnContainer.PaintOver = MethodBtnContainer_PaintOver

			bKeypads_AuthModeChangedCallbackID = (bKeypads_AuthModeChangedCallbackID or 0) + 1
			local myCallbackID = bKeypads_AuthModeChangedCallbackID
			cvars.AddChangeCallback("bkeypads_auth_mode", function(_, __, AuthMode)
				if IsValid(MethodBtnContainer) then
					local AuthMode = tonumber(AuthMode)
					if AuthMode == bKeypads.AUTH_MODE.PIN then
						MethodBtnContainer.PIN:DoSwitch()
					elseif AuthMode == bKeypads.AUTH_MODE.FACEID then
						MethodBtnContainer.FaceID:DoSwitch()
					elseif AuthMode == bKeypads.AUTH_MODE.KEYCARD then
						MethodBtnContainer.Keycard:DoSwitch()
					end
				else
					cvars.RemoveChangeCallback("bkeypads_auth_mode", "bkeypads_auth_mode_" .. myCallbackID)
				end
			end, "bkeypads_auth_mode_" .. bKeypads_AuthModeChangedCallbackID)

			CPanel.MethodCategory:AddItem(MethodBtnContainer)

		CPanel:AddItem(CPanel.MethodCategory)

		--## ACCESS ##--

		CPanel.AccessCategory = vgui.Create("DForm", CPanel)
		CPanel.AccessCategory:SetLabel(L"Access")

			local PINField = CPanel.AccessCategory:TextEntry(L"PIN", "bkeypads_pin")
			function PINField:AllowInput(c)
				return not tonumber(c) or #self:GetValue() >= 6
			end

			local ChargeUnauthorized = bKeypads:RecursiveTooltip(L"ChargeUnauthorizedTip", CPanel.AccessCategory:CheckBox(L"ChargeUnauthorized", "bkeypads_charge_unauthorized"))
			ChargeUnauthorized:SetDisabled(true)
			ChargeUnauthorized:SetChecked(false)

			local PaymentBtn = vgui.Create("DButton", CPanel.AccessCategory)
			PaymentBtn:SetTall(25)
			PaymentBtn:SetIcon("icon16/money.png")
			PaymentBtn:SetText(L"SetPayment")
			PaymentBtn.bKeypads_Tooltip = L"SetPaymentTip"
			PaymentBtn.DoClick = function()
				surface.PlaySound("garrysmod/ui_click.wav")

				bKeypads.STOOL.BlockSpawnmenuClose = true

				local txt = L"PaymentEntry"
				if bKeypads.Config.Payments.MaximumPayment > 0 or bKeypads.Config.Payments.MinimumPayment > 1 then
					txt = txt .. "\n"
					if bKeypads.Config.Payments.MinimumPayment > 1 then
						txt = txt .. "\n" .. (L"PaymentMinimum"):format(bKeypads.Economy:formatMoney(bKeypads.Config.Payments.MinimumPayment))
					end
					if bKeypads.Config.Payments.MaximumPayment > 0 then
						txt = txt .. "\n" .. (L"PaymentMaximum"):format(bKeypads.Economy:formatMoney(bKeypads.Config.Payments.MaximumPayment))
					end
				end
				Derma_StringRequest(L"Payment", txt, "",
					function(amount)
						bKeypads.STOOL.BlockSpawnmenuClose = false
						amount = tonumber(amount)
						if amount and amount >= 0 and amount % 1 == 0 then
							if amount == 0 then
								AccessTable:GetAccessMatrix()[bKeypads.ACCESS_GROUP.PAYMENT] = false
							elseif bKeypads.Config.Payments.MaximumPayment > 0 and amount > bKeypads.Config.Payments.MaximumPayment then
								surface.PlaySound("common/warning.wav")
								Derma_Message((L"PaymentAboveMaximum"):format(bKeypads.Economy:formatMoney(bKeypads.Config.Payments.MaximumPayment)), L"Payment", L"Dismiss")
								return
							elseif bKeypads.Config.Payments.MinimumPayment > 1 and amount < bKeypads.Config.Payments.MinimumPayment then
								surface.PlaySound("common/warning.wav")
								Derma_Message((L"PaymentBelowMinimum"):format(bKeypads.Economy:formatMoney(bKeypads.Config.Payments.MinimumPayment)), L"Payment", L"Dismiss")
								return
							else
								AccessTable:GetAccessMatrix()[bKeypads.ACCESS_GROUP.PAYMENT] = math.min(amount, (2^31)-1)
							end
							AccessTable:Populate()
							surface.PlaySound("bkeypads/cash.wav")
						end
					end,

					function()
						bKeypads.STOOL.BlockSpawnmenuClose = false
					end
				):Find("DTextEntry").AllowInput = PaymentEntryAllowInput
			end
			CPanel.AccessCategory:AddItem(PaymentBtn)

		do
			local AccessTip = bKeypads:AddHelp(CPanel.AccessCategory, L"KeypadAccessTip2")
			AccessTip:DockMargin(0, 0, 0, 0)

			AccessTable = vgui.Create("bKeypads.AccessMatrix", CPanel.AccessCategory)
			if isMainCPanel then bKeypads.AccessTable = AccessTable end
			AccessTable:SetUseConVar(true)
			AccessTable:Dock(TOP)
			AccessTable:SetTall(200)
			AccessTable.PostPopulate = function()
				if AccessTable:GetAccessMatrix()[bKeypads.ACCESS_GROUP.PAYMENT] ~= false then
					ChargeUnauthorized:SetDisabled(false)
				else
					ChargeUnauthorized:SetChecked(false)
					ChargeUnauthorized:SetDisabled(true)
				end
			end

			CPanel.AccessCategory:AddItem(AccessTable)

			local function AccessBtnClick(self)
				surface.PlaySound("garrysmod/ui_return.wav")

				local menu = DermaMenu(nil, self)

				if bkeypads_auth_mode:GetInt() == bKeypads.AUTH_MODE.KEYCARD then
					AccessOptions[bKeypads.ACCESS_GROUP.KEYCARD_LEVEL](AccessTable, self.AccessType, menu)
				end

				AccessOptions[bKeypads.ACCESS_GROUP.PLAYER](AccessTable, self.AccessType, menu)
				AccessOptions[bKeypads.ACCESS_GROUP.STEAM_FRIENDS](AccessTable, self.AccessType, menu)
				AccessOptions[bKeypads.ACCESS_GROUP.USERGROUP](AccessTable, self.AccessType, menu)
				if DarkRP then
					local DarkRPSubMenu = AccessOptions["DarkRP"](self.AccessType, menu)
					AccessOptions[bKeypads.ACCESS_GROUP.DARKRP_JOB](AccessTable, self.AccessType, menu, DarkRPSubMenu)
					AccessOptions[bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY](AccessTable, self.AccessType, menu, DarkRPSubMenu)
					AccessOptions[bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP](AccessTable, self.AccessType, menu, DarkRPSubMenu)
					AccessOptions[bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP](AccessTable, self.AccessType, menu, DarkRPSubMenu)
					AccessOptions[bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP](AccessTable, self.AccessType, menu, DarkRPSubMenu)
				else
					AccessOptions[bKeypads.ACCESS_GROUP.TEAM](AccessTable, self.AccessType, menu)
				end
				if ix and ix.flag then
					local HelixSubMenu = AccessOptions["Helix"](self.AccessType, menu)
					AccessOptions[bKeypads.ACCESS_GROUP.HELIX_FLAG](AccessTable, self.AccessType, menu, HelixSubMenu)
				end
				if MRS and MRS.Ranks then
					local MRSSubMenu = AccessOptions["Mac's Rank System"](self.AccessType, menu)
					AccessOptions[bKeypads.ACCESS_GROUP.MRS_RANK](AccessTable, self.AccessType, menu, MRSSubMenu)
				end

				if bKeypads.CustomAccess.UserConfig.Enabled then
					local spacer = false

					if not table.IsEmpty(bKeypads.CustomAccess.UserConfig.TeamGroups) then
						if not spacer then
							spacer = true
							menu:AddSpacer()
						end

						local TeamGroups, _ = menu:AddSubMenu(L("AddGroup"):format(L"GroupCustomTeamGroup"))
						_:SetIcon("icon16/script_code_red.png")

						for name in pairs(bKeypads.CustomAccess.UserConfig.TeamGroups) do
							TeamGroups:AddOption(name, function()
								AccessTable:GetAccessMatrix()[self.AccessType][bKeypads.ACCESS_GROUP.CUSTOM_TEAM_GROUP][name] = true
								AccessTable:ResolveConflicts(self.AccessType)
								AccessTable:Populate()
								surface.PlaySound("garrysmod/ui_click.wav")
							end):SetIcon("icon16/script_code_red.png")
						end
					end

					if not table.IsEmpty(bKeypads.CustomAccess.UserConfig.LuaFunctions) and bKeypads.Permissions:Check(LocalPlayer(), "keypads/custom_lua_functions") then
						if not spacer then
							spacer = true
							menu:AddSpacer()
						end

						local LuaFunctions, _ = menu:AddSubMenu(L("AddGroup"):format(L"GroupCustomLuaFunction"))
						_:SetIcon("icon16/script_code.png")

						for name in pairs(bKeypads.CustomAccess.UserConfig.LuaFunctions) do
							LuaFunctions:AddOption(name, function()
								AccessTable:GetAccessMatrix()[self.AccessType][bKeypads.ACCESS_GROUP.CUSTOM_LUA_FUNCTION][name] = true
								AccessTable:ResolveConflicts(self.AccessType)
								AccessTable:Populate()
								surface.PlaySound("garrysmod/ui_click.wav")
							end):SetIcon("icon16/script_code.png")
						end
					end
				end

				if bKeypads.CustomAccess.Addons.Enabled then
					menu:AddSpacer()

					local function addCustomAccessMember(parent, member)
						local option, btn
						if member.Members then
							option, btn = parent:AddSubMenu(member.Name)
							for id, member in SortedPairsByMemberValue(member.Members, "Name") do
								addCustomAccessMember(option, member)
							end
						else
							option = parent:AddOption(member.Name, function()
								AccessTable:GetAccessMatrix()[self.AccessType][bKeypads.ACCESS_GROUP.CUSTOM_ADDON_FUNCTION][member.ID] = true
								AccessTable:ResolveConflicts(self.AccessType)
								AccessTable:Populate()
								surface.PlaySound("garrysmod/ui_click.wav")
							end)
						end
						if IsColor(member.Icon) or (istable(member.Icon) and member.Icon.r and member.Icon.g and member.Icon.b) then
							bKeypads.DermaMenuOption_Color(btn or option, member.Icon)
						elseif isstring(member.Icon) then
							(btn or option):SetIcon(member.Icon)
						elseif type(member.Icon) == "IMaterial" then
							(btn or option):SetMaterial(member.Icon)
						end
					end
					for id, addon in SortedPairsByMemberValue(bKeypads.CustomAccess.Addons.Registry, "Name") do
						addCustomAccessMember(menu, addon)
					end
				end

				local x,y = self:LocalToScreen(0, self:GetTall() - 1)
				menu:Open(x,y,nil,self)
			end

			local AccessBtnContainer = vgui.Create("DPanel", CPanel.AccessCategory)
			AccessBtnContainer:SetTall(25)
			AccessBtnContainer.Paint = nil
			AccessBtnContainer.PerformLayout = AccessBtnContainer_PerformLayout
			CPanel.AccessCategory:AddItem(AccessBtnContainer)

			AccessBtnContainer.WhitelistBtn = vgui.Create("DButton", AccessBtnContainer)
			AccessBtnContainer.WhitelistBtn:Dock(LEFT)
			AccessBtnContainer.WhitelistBtn:SetIcon("icon16/accept.png")
			AccessBtnContainer.WhitelistBtn:SetText(L"Whitelist")
			AccessBtnContainer.WhitelistBtn.bKeypads_Tooltip = L"WhitelistTip"
			AccessBtnContainer.WhitelistBtn.DoClick = AccessBtnClick
			AccessBtnContainer.WhitelistBtn.AccessType = bKeypads.ACCESS_TYPE.WHITELIST

			AccessBtnContainer.BlacklistBtn = vgui.Create("DButton", AccessBtnContainer)
			AccessBtnContainer.BlacklistBtn:Dock(RIGHT)
			AccessBtnContainer.BlacklistBtn:SetIcon("icon16/delete.png")
			AccessBtnContainer.BlacklistBtn:SetText(L"Blacklist")
			AccessBtnContainer.BlacklistBtn.bKeypads_Tooltip = L"BlacklistTip"
			AccessBtnContainer.BlacklistBtn.DoClick = AccessBtnClick
			AccessBtnContainer.BlacklistBtn.AccessType = bKeypads.ACCESS_TYPE.BLACKLIST

			local ClearBtn = vgui.Create("DButton", CPanel.AccessCategory)
			ClearBtn:SetTall(25)
			ClearBtn:SetIcon("icon16/bin.png")
			ClearBtn:SetText(L"Clear")
			ClearBtn.DoClick = function()
				surface.PlaySound("common/warning.wav")

				bKeypads.STOOL.BlockSpawnmenuClose = true
				Derma_Query(L"ClearAccessMatrixConfirm", L"Clear", L"Yes", function()
					surface.PlaySound("npc/roller/remote_yes.wav")
					bKeypads.STOOL.BlockSpawnmenuClose = false
					AccessTable:ResetAccessMatrix()
					AccessTable:Populate()
				end, L"No", function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
			end
			CPanel.AccessCategory:AddItem(ClearBtn)

			function CPanel.AccessCategory:AuthModeChanged(authMode)
				local is_pin = authMode == bKeypads.AUTH_MODE.PIN

				PINField:GetParent():SetVisible(is_pin)
				ChargeUnauthorized:GetParent():SetVisible(not is_pin)
				PaymentBtn:GetParent():SetVisible(not is_pin)
				AccessTip:GetParent():SetVisible(not is_pin)
				AccessTable:GetParent():SetVisible(not is_pin)
				AccessBtnContainer.WhitelistBtn:GetParent():SetVisible(not is_pin)
				AccessBtnContainer.BlacklistBtn:GetParent():SetVisible(not is_pin)
				ClearBtn:GetParent():SetVisible(not is_pin)

				AccessTable:LoadAccessMatrix(authMode)

				CPanel:InvalidateChildren(true)
			end
			CPanel.AccessCategory:AuthModeChanged(bkeypads_auth_mode:GetInt())
		end

		CPanel:AddItem(CPanel.AccessCategory)

		--## BEHAVIOUR ##--

		CPanel.BehaviourCategory = vgui.Create("DForm", CPanel)
		CPanel.BehaviourCategory:SetLabel(L"Behaviour")

		local KeyBindersContainer = vgui.Create("DPanel", CPanel.BehaviourCategory)
		KeyBindersContainer:SetTall(75)
		KeyBindersContainer.Paint = nil

		do
			local ctrl = vgui.Create("CtrlNumPad", KeyBindersContainer)
			ctrl:Dock(FILL)
			ctrl:SetConVar1("bkeypads_granted_key")
			ctrl:SetConVar2("bkeypads_denied_key")
			ctrl:SetLabel1(L"AccessGrantedKey")
			ctrl:SetLabel2(L"AccessDeniedKey")

			CPanel.BehaviourCategory:AddItem(KeyBindersContainer)

			ctrl.NumPad1.bKeypads_Tooltip = L"AccessGrantedKeyTip" .. "\n" .. L"DBinderTip"
			ctrl.NumPad2.bKeypads_Tooltip = L"AccessDeniedKeyTip" .. "\n" .. L"DBinderTip"

			local AccessSettings = {"AccessGranted", "AccessDenied"}
			local AccessConVars = {"granted", "denied"}
			for i=1,2 do
				local AccessX = AccessSettings[i]
				local AccessConVar = AccessConVars[i]

				CPanel.BehaviourCategory[AccessX] = vgui.Create("DForm", CPanel.BehaviourCategory)
				CPanel.BehaviourCategory[AccessX]:SetLabel(L(AccessX))
				CPanel.BehaviourCategory[AccessX]:SetExpanded(i == 1)

				local AccessCategory = CPanel.BehaviourCategory[AccessX]

				AccessCategory.HoldLength = bKeypads:RecursiveTooltip(L"HoldLengthTip", AccessCategory:NumSlider(L"HoldLength", "bkeypads_" .. AccessConVar .. "_hold_time", bKeypads.Config.Scanning[AccessX].MinimumTime, bKeypads.Config.Scanning[AccessX].MaximumTime ~= 0 and bKeypads.Config.Scanning[AccessX].MaximumTime or 10, 2))
				AccessCategory.InitialDelay = bKeypads:RecursiveTooltip(L"InitialDelayTip", AccessCategory:NumSlider(L"InitialDelay", "bkeypads_" .. AccessConVar .. "_initial_delay", 0, 10, 2))
				AccessCategory.Repeats = bKeypads:RecursiveTooltip(L"RepeatsTip", AccessCategory:NumSlider(L"Repeats", "bkeypads_" .. AccessConVar .. "_repeats", 0, 10, 0))
				AccessCategory.RepeatDelay = bKeypads:RecursiveTooltip(L"RepeatDelayTip", AccessCategory:NumSlider(L"RepeatDelay", "bkeypads_" .. AccessConVar .. "_repeat_delay", 0.1, 10, 2))

				CPanel.BehaviourCategory:AddItem(AccessCategory)
			end
		end

		CPanel:AddItem(CPanel.BehaviourCategory)

		--## APPEARANCE ##--

		CPanel.AppearanceCategory = vgui.Create("DForm", CPanel)
		CPanel.AppearanceCategory:SetLabel(L"Appearance")
		CPanel.AppearanceCategory:SetExpanded(false)

			CPanel.AppearanceCategory.BackgroundColor = vgui.Create("DForm", CPanel.AppearanceCategory)
			CPanel.AppearanceCategory.BackgroundColor:SetLabel(L"BackgroundColor")
			CPanel.AppearanceCategory.BackgroundColor.Color = Color(255,255,255)

			CPanel.AppearanceCategory.BackgroundColor.Rainbow = CPanel.AppearanceCategory.BackgroundColor:CheckBox(L"RainbowBackground", "bkeypads_rainbow_background_color")
			CPanel.AppearanceCategory.BackgroundColor.Rainbow.Label.bkeypads_rainbow_background_color = GetConVar("bkeypads_rainbow_background_color")
			CPanel.AppearanceCategory.BackgroundColor.Rainbow.Label.Paint = RainbowLabelPaint

			do
				local BackgroundColor = vgui.Create("DPanel", CPanel.AppearanceCategory)
				CPanel.AppearanceCategory.BackgroundColor.ColorPicker = BackgroundColor
				BackgroundColor:SetTall(150)
				BackgroundColor.Paint = nil

					local RGBPicker = vgui.Create("DRGBPicker", BackgroundColor)
					RGBPicker:Dock(LEFT)
					RGBPicker:SetWide(30)
					RGBPicker:DockMargin(0, 0, 5, 0)

					local ColorCubeContainer = vgui.Create("DPanel", BackgroundColor)
					ColorCubeContainer.Paint = nil
					ColorCubeContainer:Dock(FILL)

						local ColorCube = vgui.Create("DColorCube", ColorCubeContainer)
						ColorCube:Dock(FILL)

						local Manual = vgui.Create("DPanel", ColorCubeContainer)
						Manual:Dock(BOTTOM)
						Manual:DockMargin(0, 5, 0, 0)
						Manual:SetTall(20)

							local r = vgui.Create("DTextEntry", Manual)
							r:SetNumeric(true)
							r:Dock(LEFT)
							r:SetWide(40)
							r:DockMargin(0, 0, 5, 0)

							local g = vgui.Create("DTextEntry", Manual)
							g:SetNumeric(true)
							g:Dock(LEFT)
							g:SetWide(40)
							g:DockMargin(0, 0, 5, 0)

							local b = vgui.Create("DTextEntry", Manual)
							b:SetNumeric(true)
							b:Dock(LEFT)
							b:SetWide(40)
							b:DockMargin(0, 0, 5, 0)

							local hex = vgui.Create("DTextEntry", Manual)
							hex:Dock(FILL)
							function hex:AllowInput(char)
								return (self:GetValue():sub(1, self:GetCaretPos()) .. char .. self:GetValue():sub(self:GetCaretPos() + 1)):match("^%#?%x?%x?%x?%x?%x?%x?$") == nil
							end

					local function UpdateColors(col)
						CPanel.AppearanceCategory.BackgroundColor.Color = col

						r:SetText(col.r)
						r.PrevText = r:GetText()

						g:SetText(col.g)
						g.PrevText = g:GetText()

						b:SetText(col.b)
						b.PrevText = b:GetText()

						hex:SetText("##" .. string.upper(bit.tohex(col.r, 2) .. bit.tohex(col.g, 2) .. bit.tohex(col.b, 2)))
						hex.PrevText = hex:GetText()

						bkeypads_background_color:SetInt(65536 * col.r + 256 * col.g + col.b)
					end

					function CPanel.AppearanceCategory.BackgroundColor:SetColors(col)
						ColorCube:SetColor(col)

						UpdateColors(col)

						local h = ColorToHSV(col)
						RGBPicker:SetRGB(HSVToColor(h, 1, 1))

						local _, height = RGBPicker:GetSize()
						RGBPicker.LastY = height*(1-(h/360))
					end

					function r:OnUserUpdate()
						local val = tonumber(self:GetValue())
						if val and val >= 0 and val <= 255 then
							CPanel.AppearanceCategory.BackgroundColor.Color.r = val
							CPanel.AppearanceCategory.BackgroundColor:SetColors(CPanel.AppearanceCategory.BackgroundColor.Color)
						else
							self:SetText(self.PrevText)
						end
					end

					function g:OnUserUpdate()
						local val = tonumber(self:GetValue())
						if val and val >= 0 and val <= 255 then
							CPanel.AppearanceCategory.BackgroundColor.Color.g = val
							CPanel.AppearanceCategory.BackgroundColor:SetColors(CPanel.AppearanceCategory.BackgroundColor.Color)
						else
							self:SetText(self.PrevText)
						end
					end

					function b:OnUserUpdate()
						local val = tonumber(self:GetValue())
						if val and val >= 0 and val <= 255 then
							CPanel.AppearanceCategory.BackgroundColor.Color.b = val
							CPanel.AppearanceCategory.BackgroundColor:SetColors(CPanel.AppearanceCategory.BackgroundColor.Color)
						else
							self:SetText(self.PrevText)
						end
					end

					function hex:OnUserUpdate()
						local val = tonumber(self:GetText():gsub("^%#+", ""), 16)
						if val then
							CPanel.AppearanceCategory.BackgroundColor:SetColors(bKeypads:IntToColor(val))
						else
							self:SetText(self.PrevText)
						end
					end

					for _, v in ipairs({r, g, b, hex}) do
						function v:OnFocusChanged(gained)
							if not gained then
								self:OnEnter()
							end
						end
						function v:OnEnter()
							self:OnUserUpdate()
						end
					end

					local RGBPicker_PerformLayout = RGBPicker.PerformLayout
					function RGBPicker:PerformLayout()
						CPanel.AppearanceCategory.BackgroundColor:SetColors(bKeypads:IntToColor(bkeypads_background_color:GetInt() or 0x0096FF))
						self.PerformLayout = RGBPicker_PerformLayout
						RGBPicker_PerformLayout = nil
					end

					function RGBPicker:OnChange(col)
						local h = ColorToHSV(col)
						local _, s, v = ColorToHSV(ColorCube:GetRGB())
						ColorCube:SetColor(HSVToColor(h, s, v))
						UpdateColors(col)
					end

					function ColorCube:OnUserChanged(col)
						UpdateColors(col)
					end

				CPanel.AppearanceCategory.BackgroundColor:AddItem(BackgroundColor)

				local reset = CPanel.AppearanceCategory.BackgroundColor:Button(L"Reset")
				CPanel.AppearanceCategory.BackgroundColor.ResetBtn = reset
				reset:SetIcon("icon16/arrow_refresh.png")
				function reset:DoClick()
					CPanel.AppearanceCategory.BackgroundColor:SetColors(Color(0,150,255))
				end
			end

			CPanel.AppearanceCategory:AddItem(CPanel.AppearanceCategory.BackgroundColor)

			CPanel.AppearanceCategory.LogoImage = vgui.Create("DForm", CPanel.AppearanceCategory)
			CPanel.AppearanceCategory.LogoImage:SetLabel(L"LogoImage")

			do
				local LogoImageContainer = vgui.Create("DPanel", CPanel.AppearanceCategory.LogoImage)
				LogoImageContainer:SetTall(128 + 10)
				LogoImageContainer.Paint = nil

				local LogoImageMaterial, CustomLogoImageMaterial

				local LogoImage = vgui.Create("DPanel", LogoImageContainer)
				LogoImage:SetSize(128 + 10, 128 + 10)
				function LogoImage:Paint(w,h)
					if CPanel.AppearanceCategory.BackgroundColor.Rainbow.Label.bkeypads_rainbow_background_color:GetBool() and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/rainbows") then
						if bKeypads.Performance:Optimizing() then
							surface.SetDrawColor(bKeypads:Rainbow((((CurTime() + 1) / 4) % 2) * math.pi))
							surface.DrawRect(0, 0, w, h)
						else
							bKeypads:DrawRainbow(w, h)
						end
					else
						surface.SetDrawColor(CPanel.AppearanceCategory.BackgroundColor.Color)
						surface.DrawRect(0,0,w,h)
					end

					if CustomLogoImageMaterial and not bKeypads.KeypadImages.Bans:Check(LocalPlayer()) then
						surface.SetDrawColor(255,255,255)
						surface.SetMaterial(CustomLogoImageMaterial)
						surface.DrawTexturedRect(5, 5, 128, 128)
					elseif LogoImageMaterial then
						surface.SetDrawColor(bKeypads:DarkenForeground(CPanel.AppearanceCategory.BackgroundColor.Color) and bKeypads.COLOR.SLATE or bKeypads.COLOR.WHITE)
						surface.SetMaterial(LogoImageMaterial)
						surface.DrawTexturedRect(5, 5, 128, 128)
					end

					surface.SetDrawColor(0,0,0)
					surface.DrawOutlinedRect(0,0,w,h)
				end

				function LogoImageContainer:PerformLayout()
					LogoImage:Center()
				end

				CPanel.AppearanceCategory.LogoImage:AddItem(LogoImageContainer)

				local setlogo = CPanel.AppearanceCategory.LogoImage:Button(L"SetLogoImage")
				setlogo:SetIcon("icon16/picture.png")
				setlogo.DoClick = function()
					if bKeypads.KeypadImages.Bans:Check(LocalPlayer()) then
						Derma_Message(L"BannedFromFeature", L"Error", L"Dismiss")
						surface.PlaySound("buttons/button2.wav")
					else
						bKeypads.STOOL.BlockSpawnmenuClose = true
						bKeypads.KeypadImages:Open(function(selected, url, mat)
							bKeypads.STOOL.BlockSpawnmenuClose = false
							if selected then
								CustomLogoImageMaterial = mat
								bkeypads_image_url:SetString(url)
								CPanel.AppearanceCategory.RemoveLogo:SetDisabled(false)
							end
						end)
					end
				end

				CPanel.AppearanceCategory.RemoveLogo = CPanel.AppearanceCategory.LogoImage:Button(L"Remove")
				CPanel.AppearanceCategory.RemoveLogo:SetIcon("icon16/delete.png")
				CPanel.AppearanceCategory.RemoveLogo:SetDisabled(bkeypads_image_url:GetString() == "")
				CPanel.AppearanceCategory.RemoveLogo.DoClick = function()
					bkeypads_image_url:SetString("")
					CustomLogoImageMaterial = nil
					CPanel.AppearanceCategory.RemoveLogo:SetDisabled(true)
				end

				if bkeypads_image_url:GetString() ~= "" and bKeypads.KeypadImages:VerifyURL(bkeypads_image_url:GetString()) then
					bKeypads.KeypadImages:GetImage(bkeypads_image_url:GetString(), function(success, mat)
						if success then
							CustomLogoImageMaterial = mat
						end
					end, false, true)
				end

				function CPanel.AppearanceCategory:AuthModeChanged(authMode)
					LogoImageMaterial = Material(authMode == bKeypads.AUTH_MODE.FACEID and "bkeypads/face_id" or "bkeypads/keycard")
				end
				CPanel.AppearanceCategory:AuthModeChanged(bkeypads_auth_mode:GetInt())
			end

			CPanel.AppearanceCategory:AddItem(CPanel.AppearanceCategory.LogoImage)

		CPanel:AddItem(CPanel.AppearanceCategory)

		local padding = vgui.Create("DPanel", CPanel)
		padding:SetTall(0)
		padding.Paint = nil
		CPanel:AddItem(padding)

		CPanel.LoadSave.DoClick = function(self)
			bKeypads.STOOL.BlockSpawnmenuClose = true

			local _, line = CPanel.FileSelection:GetSelectedLine()
			Derma_Query((bKeypads.L("LoadSaveWarning")):format(line.Name), L"LoadSave", L"Yes", function()
				bKeypads.STOOL.BlockSpawnmenuClose = false

				self:SetDisabled(true)
				CPanel.DeleteSave:SetDisabled(true)
				CPanel.FileSelection:ClearSelection()

				local stool = file.Read("bkeypads/saved/" .. line.Name .. "_stool.json", "DATA")
				local access = file.Read("bkeypads/saved/" .. line.Name .. "_access.dat", "DATA")
				if not stool then Derma_Message(L"LoadSaveFailed" .. " [1]", L"LoadSave", L"Dismiss") return end
				if not access then Derma_Message(L"LoadSaveFailed" .. " [2]", L"LoadSave", L"Dismiss") return end

				stool = util.JSONToTable(stool)
				if not stool then Derma_Message(L"LoadSaveFailed" .. " [3]", L"LoadSave", L"Dismiss") return end

				local success, SavedAccessMatrix = xpcall(bKeypads.KeypadData.File.Deserialize, print_err_stack, bKeypads.KeypadData.File, file.Open("bkeypads/saved/" .. line.Name .. "_access.dat", "rb", "DATA"))
				if not success or not SavedAccessMatrix then Derma_Message(L"LoadSaveFailed" .. " [4]", L"LoadSave", L"Dismiss") return end

				local success = xpcall(function()
					for convar_name, val in pairs(stool) do
						local convar = GetConVar("bkeypads_" .. convar_name)
						if isnumber(val) then
							if val % 1 == 0 then
								convar:SetInt(val)
							else
								convar:SetFloat(val)
							end
						else
							convar:SetString(val)
						end
					end

					local authMode = bkeypads_auth_mode:GetInt()

					AccessTable.AccessMatrices[authMode] = SavedAccessMatrix

					CPanel.AccessCategory:AuthModeChanged(authMode)
					CPanel.AppearanceCategory:AuthModeChanged(authMode)

					if bkeypads_image_url:GetString() ~= "" and bKeypads.KeypadImages:VerifyURL(bkeypads_image_url:GetString()) then
						bKeypads.KeypadImages:GetImage(bkeypads_image_url:GetString(), function(success, mat)
							if success then
								CustomLogoImageMaterial = mat
							end
						end, false, true)
					end

					CPanel.AppearanceCategory.BackgroundColor:SetColors(bKeypads:IntToColor(bkeypads_background_color:GetInt() or 0x0096FF))
				end, print_err_stack)

				if not success then Derma_Message(L"LoadSaveFailed" .. " [5]", L"LoadSave", L"Dismiss") return end

			end, L"Cancel", function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
		end

		CPanel.bKeypads_Think = CPanel.bKeypads_Think or CPanel.Think
		CPanel.Think = function()
			if CPanel.bKeypads_Think then
				CPanel.bKeypads_Think(CPanel)
			end

			local authMode = bkeypads_auth_mode:GetInt()

			-- Wiremod Checkbox
			local can_wiremod = WireLib ~= nil and bKeypads.Config.Wiremod.Enabled == true and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/wiremod")
			if can_wiremod ~= WiremodCheckbox:IsVisible() then
				WiremodCheckbox:SetVisible(can_wiremod)
				WiremodCheckbox:InvalidateParent()
			end

			-- Uncrackable Checkbox
			local can_uncrackable = bKeypads.Permissions:Cached(LocalPlayer(), "keypads/uncrackable_keypads")
			if can_uncrackable ~= UncrackableCheckbox:IsVisible() then
				UncrackableCheckbox:SetVisible(can_uncrackable)
				UncrackableCheckbox:InvalidateParent()
			end

			-- Access Method Selectors
			local can_pin     = bKeypads.Config.Scanning.ScanMethods.EnablePIN and bKeypads.Permissions:Cached(LocalPlayer(), "access_methods/pin")
			local can_faceid  = bKeypads.Config.Scanning.ScanMethods.EnableFaceID and bKeypads.Permissions:Cached(LocalPlayer(), "access_methods/faceid")
			local can_keycard = bKeypads.Config.Scanning.ScanMethods.EnableKeycards and bKeypads.Permissions:Cached(LocalPlayer(), "access_methods/keycard")

			MethodBtnContainer.PIN:SetVisible(can_pin)
			MethodBtnContainer.FaceID:SetVisible(can_faceid)
			MethodBtnContainer.Keycard:SetVisible(can_keycard)

			if bkeypads_auth_mode:GetInt() == bKeypads.AUTH_MODE.PIN and not can_pin then
				bkeypads_auth_mode:SetInt(bKeypads.AUTH_MODE.FACEID)
			end
			if bkeypads_auth_mode:GetInt() == bKeypads.AUTH_MODE.FACEID and not can_faceid then
				bkeypads_auth_mode:SetInt(bKeypads.AUTH_MODE.KEYCARD)
			end
			if bkeypads_auth_mode:GetInt() == bKeypads.AUTH_MODE.KEYCARD and not can_keycard then
				bkeypads_auth_mode:SetInt(bKeypads.AUTH_MODE.PIN)
			end

			-- Appearance Category
			local can_change_appearance = authMode ~= bKeypads.AUTH_MODE.PIN
			local can_rainbow_bg = can_change_appearance and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/rainbows")
			local can_change_bg  = (not can_rainbow_bg or not CPanel.AppearanceCategory.BackgroundColor.Rainbow.Label.bkeypads_rainbow_background_color:GetBool()) and can_change_appearance and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/bg_color")
			local can_change_img = can_change_appearance and bKeypads.Config.Appearance.CustomImages.Enable and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/custom_img")
			local show_bg_category = can_change_bg or can_rainbow_bg
			can_change_appearance = can_change_bg or can_rainbow_bg or can_change_img

			if can_change_appearance ~= CPanel.AppearanceCategory:IsVisible() then
				CPanel.AppearanceCategory:SetVisible(can_change_appearance)
				CPanel.AppearanceCategory:InvalidateParent()
			end
			if show_bg_category ~= CPanel.AppearanceCategory.BackgroundColor:IsVisible() then
				CPanel.AppearanceCategory.BackgroundColor:SetVisible(show_bg_category)
				CPanel.AppearanceCategory.BackgroundColor:InvalidateParent()
			end
			if show_bg_category then
				if can_change_bg ~= CPanel.AppearanceCategory.BackgroundColor.ColorPicker:IsVisible() then
					CPanel.AppearanceCategory.BackgroundColor.ColorPicker:SetVisible(can_change_bg)
					CPanel.AppearanceCategory.BackgroundColor.ColorPicker:InvalidateParent()
				end
				if can_change_bg ~= CPanel.AppearanceCategory.BackgroundColor.ResetBtn:IsVisible() then
					CPanel.AppearanceCategory.BackgroundColor.ResetBtn:SetVisible(can_change_bg)
					CPanel.AppearanceCategory.BackgroundColor.ResetBtn:InvalidateParent()
				end
				if can_rainbow_bg ~= CPanel.AppearanceCategory.BackgroundColor.Rainbow:IsVisible() then
					CPanel.AppearanceCategory.BackgroundColor.Rainbow:SetVisible(can_rainbow_bg)
					CPanel.AppearanceCategory.BackgroundColor.Rainbow:InvalidateParent()
				end
			end
			if can_change_img ~= CPanel.AppearanceCategory.LogoImage:IsVisible() then
				CPanel.AppearanceCategory.LogoImage:SetVisible(can_change_img)
				CPanel.AppearanceCategory.LogoImage:InvalidateParent()
			end
			if can_change_img then
				local img_banned = bKeypads.KeypadImages.Bans:Check(LocalPlayer())
				if img_banned == CPanel.AppearanceCategory.RemoveLogo:IsVisible() then
					CPanel.AppearanceCategory.RemoveLogo:SetVisible(not img_banned)
					CPanel.AppearanceCategory.RemoveLogo:InvalidateParent()
				end
			end

			-- Keyboard Button Simulation
			local can_simulate_keyboard_press = bKeypads.Config.EnableKeyboardPress and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/keyboard_button_simulation")
			if can_simulate_keyboard_press ~= KeyBindersContainer:IsVisible() then
				KeyBindersContainer:SetVisible(can_simulate_keyboard_press)
				KeyBindersContainer:InvalidateParent()
			end

			-- No-collide, freeze
			local can_create_unfrozen_keypads = bKeypads.Permissions:Cached(LocalPlayer(), "keypads/unfrozen_keypads")
			if can_create_unfrozen_keypads ~= FreezeCheckbox:IsVisible() then
				FreezeCheckbox:SetVisible(can_create_unfrozen_keypads)
				FreezeCheckbox:InvalidateParent()
			end
			local can_create_collidable_keypads = bKeypads.Permissions:Cached(LocalPlayer(), "keypads/collidable_keypads")
			if can_create_collidable_keypads ~= NoCollideCheckbox:IsVisible() then
				NoCollideCheckbox:SetVisible(can_create_collidable_keypads)
				NoCollideCheckbox:InvalidateParent()
			end

			-- Payments
			local can_set_payment = bKeypads.Economy:HasCashSystem() and bKeypads.Config.Payments.Enable and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/payments")
			if can_set_payment ~= ChargeUnauthorized:IsVisible() then
				ChargeUnauthorized:SetVisible(can_set_payment)
				ChargeUnauthorized:InvalidateParent()
			end
			if can_set_payment ~= PaymentBtn:IsVisible() then
				PaymentBtn:SetVisible(can_set_payment)
				PaymentBtn:InvalidateParent()
			end

			-- Notifications
			local can_access_granted_notification = bKeypads.Config.Notifications.Enable and bKeypads.Permissions:Cached(LocalPlayer(), "notifications/access_granted")
			local can_access_denied_notification  = bKeypads.Config.Notifications.Enable and bKeypads.Permissions:Cached(LocalPlayer(), "notifications/access_denied")
			local can_notify = can_access_granted_notification or can_access_denied_notification
			if can_notify ~= CPanel.NotificationsCategory:IsVisible() then
				CPanel.NotificationsCategory:SetVisible(can_notify)
				CPanel.NotificationsCategory:InvalidateParent()
			end
			if can_access_granted_notification ~= CPanel.NotificationsCategory.AccessGranted:IsVisible() then
				CPanel.NotificationsCategory.AccessGranted:SetVisible(can_access_granted_notification)
				CPanel.NotificationsCategory.AccessGranted:InvalidateParent()
			end
			if can_access_denied_notification ~= CPanel.NotificationsCategory.AccessDenied:IsVisible() then
				CPanel.NotificationsCategory.AccessDenied:SetVisible(can_access_denied_notification)
				CPanel.NotificationsCategory.AccessDenied:InvalidateParent()
			end

			-- Destruction
			local can_change_destruction = bKeypads.Config.KeypadDestruction.Enable and bKeypads.Permissions:Cached(LocalPlayer(), "destruction/indestructible") or bKeypads.Permissions:Cached(LocalPlayer(), "destruction/destructible")
			if can_change_destruction ~= CPanel.DestructionCategory:IsVisible() then
				CPanel.DestructionCategory:SetVisible(can_change_destruction)
				CPanel.DestructionCategory:InvalidateParent()
			end

			local can_change_destruction_values = bKeypads.Permissions:Cached(LocalPlayer(), "destruction/override_config")
			if can_change_destruction_values ~= CPanel.DestructionCategory.MaxHealth:IsVisible() then
				CPanel.DestructionCategory.MaxHealth:SetVisible(can_change_destruction_values)
				CPanel.DestructionCategory.MaxHealth:InvalidateParent()

				CPanel.DestructionCategory.Shield:SetVisible(can_change_destruction_values)
				CPanel.DestructionCategory.Shield:InvalidateParent()
			end

			if can_change_destruction_values then
				local indestructible
				if bKeypads.Config.KeypadDestruction.Enable then
					indestructible = CPanel.DestructionCategory.Indestructible:GetChecked()
				else
					indestructible = not CPanel.DestructionCategory.Destructible:GetChecked()
				end

				if CPanel.DestructionCategory.MaxHealth:GetDisabled() ~= indestructible then
					CPanel.DestructionCategory.MaxHealth:SetDisabled(indestructible)
				end
				if CPanel.DestructionCategory.Shield:GetDisabled() ~= indestructible then
					CPanel.DestructionCategory.Shield:SetDisabled(indestructible)
				end
			end

			if bKeypads.Config.KeypadDestruction.Enable ~= CPanel.DestructionCategory.Indestructible:IsVisible() then
				CPanel.DestructionCategory.Indestructible:SetVisible(bKeypads.Config.KeypadDestruction.Enable)
				CPanel.DestructionCategory.Indestructible:InvalidateParent()
			end
			if bKeypads.Config.KeypadDestruction.Enable ~= not CPanel.DestructionCategory.Destructible:IsVisible() then
				CPanel.DestructionCategory.Destructible:SetVisible(not bKeypads.Config.KeypadDestruction.Enable)
				CPanel.DestructionCategory.Destructible:InvalidateParent()
			end

			local can_mirror_keypads = bKeypads.Config.KeypadMirroring and bKeypads.Permissions:Cached(LocalPlayer(), "mirror_keypads")
			if can_mirror_keypads ~= MirrorPlacement:IsVisible() then
				MirrorPlacement:SetVisible(can_mirror_keypads)
				MirrorPlacement:InvalidateParent()
			end

			local can_see_auto_fading_door = not bKeypads.Config.KeypadOnlyFadingDoors or bKeypads.Permissions:Cached(LocalPlayer(), "keypads/bypass_keypad_only_fading_doors")
			if can_see_auto_fading_door ~= AutoFadingDoor:IsVisible() then
				AutoFadingDoor:SetVisible(can_see_auto_fading_door)
				AutoFadingDoor:InvalidateParent()
			end

			local can_create_unwelded_keypads = can_see_auto_fading_door and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/unwelded_keypads")
			if can_create_unwelded_keypads ~= WeldCheckbox:IsVisible() then
				WeldCheckbox:SetVisible(can_create_unwelded_keypads)
				WeldCheckbox:InvalidateParent()
			end

			local showConfigurationCategory = can_create_unfrozen_keypads or can_create_unwelded_keypads or can_create_collidable_keypads or WiremodCheckbox:IsVisible()
			if showConfigurationCategory ~= CPanel.ConfigCategory:IsVisible() then
				CPanel.ConfigCategory:SetVisible(showConfigurationCategory)
				CPanel.ConfigCategory:InvalidateParent()
			end
		end

		hook.Run("bKeypads.BuildCPanel", CPanel)
	end

	do
		local initialAccessMatrices = {}
		net.Receive("bKeypads.KeypadData.Fetch", function()
			local token = net.ReadUInt(16)

			if IsValid(bKeypads.AccessTable) and bKeypads.AccessTable:GetAccessMatrix() then
				net.Start("bKeypads.KeypadData.Push")
					net.WriteUInt(token, 16)
					bKeypads.KeypadData.Net:Serialize(bKeypads.AccessTable:GetAccessMatrix())
				net.SendToServer()
			else
				local authMode = GetConVar("bkeypads_auth_mode"):GetInt()
				if not initialAccessMatrices[authMode] then
					if file.Exists("bkeypads/stool/access_matrix_" .. authMode .. ".dat", "DATA") then
						local success, SavedAccessMatrix = pcall(bKeypads.KeypadData.File.Deserialize, bKeypads.KeypadData.File, file.Open("bkeypads/stool/access_matrix_" .. authMode .. ".dat", "rb", "DATA")) --true, bKeypads.KeypadData.File:Deserialize(bKeypads.KeypadData.File:Open("bkeypads/stool_access_matrices.dat", false, "DATA", true)) --
						if success and SavedAccessMatrix then
							initialAccessMatrices[authMode] = SavedAccessMatrix
						else
							file.Delete("bkeypads/stool/access_matrix_" .. authMode .. ".dat")
							initialAccessMatrices[authMode] = bKeypads.KeypadData:AccessMatrix()
						end
					else
						initialAccessMatrices[authMode] = bKeypads.KeypadData:AccessMatrix()
					end
				end

				net.Start("bKeypads.KeypadData.Push")
					net.WriteUInt(token, 16)
					bKeypads.KeypadData.Net:Serialize(initialAccessMatrices[authMode])
				net.SendToServer()
			end
		end)
	end

	local function KeypadAccessMatrixCopy()
		local CPanel
		if not IsValid(bKeypads.AccessTable) then
			CPanel = controlpanel.Get("bkeypads")
			bKeypads.STOOL.BuildCPanel(CPanel)
			CPanel:SetVisible(false)

			if not IsValid(bKeypads.AccessTable) then
				controlpanel.Clear("bkeypads")
				return
			end
		end

		local bkeypads_auth_mode = GetConVar("bkeypads_auth_mode")

		local accessMatrix = bKeypads.KeypadData.Net:Deserialize()
		local authMode = net.ReadUInt(4)

		bKeypads.AccessTable.AccessMatrices[authMode] = table.Copy(accessMatrix)
		bKeypads.AccessTable:SaveAccessMatrix()

		bkeypads_auth_mode:SetInt(0)
		bkeypads_auth_mode:SetInt(authMode)

		surface.PlaySound("garrysmod/content_downloaded.wav")
		notification.AddLegacy(L"KeypadAccessMatrixCopied", NOTIFY_GENERIC, 2)

		if CPanel then controlpanel.Clear("bkeypads") end
	end
	local function KeypadAccessMatrixCopyError(err)
		surface.PlaySound("buttons/button2.wav")
		notification.AddLegacy(L"KeypadAccessMatrixCopyError", NOTIFY_ERROR, 5)

		ErrorNoHalt("ERROR: " .. err .. "\n")
		debug.Trace()
	end
	net.Receive("bKeypads.KeypadAccessMatrix.Copy", function()
		notification.Kill("KeypadAccessMatrixCopying")
		xpcall(KeypadAccessMatrixCopy, KeypadAccessMatrixCopyError)
	end)
end]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/_gas_info.lua",[=[
return {
	DefaultEnabled = true,
	Name = "Billy's Whitelist",
	Category = GAS.MODULE_CATEGORY_PLAYER_MANAGEMENT,
	Wiki = "https://gmodsto.re/bwhitelist-wiki",
	Icon = "icon16/vcard_edit.png",
	DarkRP = true,
	GmodStore = "6017",
	License = '{"licensee":"76561197987428962","keys":{"xeon-de":"LXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX","xeon-us":"LXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"}}'
}]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/cl_menu.lua",[=[
local function L(phrase, ...)
	if (#({...}) == 0) then
		return GAS:Phrase(phrase, "jobwhitelist")
	else
		return GAS:PhraseFormat(phrase, "jobwhitelist", ...)
	end
end

if (IsValid(GAS.JobWhitelist.Menu)) then
	GAS.JobWhitelist.Menu:Close()
end

GAS:hook("gmodadminsuite:ModuleSize:jobwhitelist", "jobwhitelist:framesize", function()
	return 800,600
end)

local function CreateListingMenu(tab_content, job_index, is_blacklist)
	local is_operator = OpenPermissions:IsOperator(LocalPlayer())
	local job_id = OpenPermissions:GetTeamIdentifier(job_index)
	local listing_data_table = vgui.Create("bVGUI.Table", tab_content)
	if (is_blacklist) then
		tab_content:GetParent().BlacklistTable = listing_data_table
	else
		tab_content:GetParent().WhitelistTable = listing_data_table
	end
	listing_data_table:Dock(FILL)
	listing_data_table:AddColumn(L"type", bVGUI.TABLE_COLUMN_SHRINK, TEXT_ALIGN_CENTER)
	listing_data_table:AddColumn(L"value", bVGUI.TABLE_COLUMN_SHRINK, TEXT_ALIGN_CENTER)
	listing_data_table:AddColumn(L"name", bVGUI.TABLE_COLUMN_GROW, TEXT_ALIGN_LEFT)
	listing_data_table:AddColumn(L"added_by", bVGUI.TABLE_COLUMN_GROW, TEXT_ALIGN_LEFT)
	listing_data_table:SetLoading(true)
	listing_data_table:SetRowCursor("hand")
	listing_data_table:SetCookieName("gmodadminsuite:jobwhitelist:")
	function listing_data_table:OnColumnHovered(row, column_index)
		local delete_tip = self:GetCookie("delete_tip", "0")
		if (delete_tip == "0") then
			bVGUI.CreateTooltip({
				Text = L"click_delete_entry_tip",
				VGUI_Element = row
			})
		end

		if ((column_index == 2 or column_index == 3) and row.AccountID_1) then
			bVGUI.PlayerTooltip.Create({
				account_id = row.AccountID_1,
				creator = row,
				focustip = L"right_click_to_focus"
			})
		elseif (column_index == 4 and row.AccountID_2) then
			bVGUI.PlayerTooltip.Create({
				account_id = row.AccountID_2,
				creator = row,
				focustip = L"right_click_to_focus"
			})
		else
			bVGUI.PlayerTooltip.Close()
		end
	end
	function listing_data_table:OnRowClicked(row)
		self:SetCookie("delete_tip","1")
		GAS:PlaySound("btn_heavy")
		local menu = DermaMenu()

		local option_lbl
		local option_icon
		if (is_blacklist) then
			option_lbl = L"blacklisted"
			option_icon = "icon16/tag_red.png"
		else
			option_lbl = L"whitelisted"
			option_icon = "icon16/tag_green.png"
		end
		if (row.AccountID_1) then
			local sub,_sub = menu:AddSubMenu(option_lbl)
			_sub:SetIcon(option_icon)

			local value_option = sub:AddOption(GAS:MarkupToPlaintext(row.LabelsData[3]), function()
				bVGUI.PlayerTooltip.Focus()
			end)
			bVGUI_DermaMenuOption_PlayerTooltip(value_option, {focustip = L"click_to_focus", account_id = row.AccountID_1, copiedphrase = L"copied", creator = ply_option})
			
			sub:AddOption(L"copy_steamid", function()
				GAS:SetClipboardText(GAS:AccountIDToSteamID(row.AccountID_1))
			end):SetIcon("icon16/user.png")
			sub:AddOption(L"copy_steamid64", function()
				GAS:SetClipboardText(GAS:AccountIDToSteamID64(row.AccountID_1))
			end):SetIcon("icon16/user_gray.png")
		else
			local sub,_sub = menu:AddSubMenu(option_lbl)
			_sub:SetIcon(option_icon)

			sub:AddOption(GAS:MarkupToPlaintext(row.LabelsData[2])):SetIcon("icon16/tag_blue.png")
			sub:AddOption(L"copy", function()
				GAS:SetClipboardText(row.LabelsData[3])
			end):SetIcon("icon16/page_copy.png")
		end

		if (row.AccountID_2) then
			local sub,_sub = menu:AddSubMenu(L"added_by")
			_sub:SetIcon("icon16/add.png")

			local ply_option = sub:AddOption(GAS:MarkupToPlaintext(row.LabelsData[4]), function()
				bVGUI.PlayerTooltip.Focus()
			end)
			bVGUI_DermaMenuOption_PlayerTooltip(ply_option, {focustip = L"click_to_focus", account_id = row.AccountID_2, copiedphrase = L"copied", creator = ply_option})
			
			sub:AddOption(L"copy_steamid", function()
				GAS:SetClipboardText(GAS:AccountIDToSteamID(row.AccountID_2))
			end):SetIcon("icon16/user.png")
			sub:AddOption(L"copy_steamid64", function()
				GAS:SetClipboardText(GAS:AccountIDToSteamID64(row.AccountID_2))
			end):SetIcon("icon16/user_gray.png")
		end

		local data_type = GAS.JobWhitelist:GetListType(row.LabelsData[1])
		if (GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, false, is_blacklist, data_type)) then
			menu:AddSpacer()

			menu:AddOption(L"delete_entry", function()
				GAS:PlaySound("delete")
				GAS:netStart("jobwhitelist:delete_from_list")
					net.WriteBool(is_blacklist)
					net.WriteUInt(job_index, 16)
					net.WriteUInt(data_type, 4)
					if (data_type == GAS.JobWhitelist.LIST_TYPE_STEAMID) then
						net.WriteUInt(row.AccountID_1, 31)
					else
						net.WriteString(row.LabelsData[2])
					end
				net.SendToServer()
				self:RemoveRow(row)
			end):SetIcon("icon16/cancel.png")
		end

		menu:Open()
	end
	function listing_data_table:OnRowRightClicked(row)
		if (IsValid(bVGUI.PlayerTooltip.Panel)) then
			bVGUI.PlayerTooltip.Focus()
		else
			self:OnRowClicked(row)
		end
	end

	local pagination
	local function AddToListData(data_type, value_raw)
		GAS:netStart("jobwhitelist:add_to_list")
			net.WriteBool(is_blacklist)
			net.WriteUInt(job_index, 16)
			net.WriteUInt(data_type, 4)
			if (data_type == GAS.JobWhitelist.LIST_TYPE_STEAMID) then
				net.WriteUInt(value_raw, 31)
			else
				net.WriteString(value_raw)
			end
		net.SendToServer()
		GAS.JobWhitelist.Menu.RequiresRefresh = true
		pagination:SetPage(1)
		pagination:OnPageSelected(1)
	end

	local function RemoveFromListData(data_type, value_raw)
		GAS:netStart("jobwhitelist:delete_from_list")
			net.WriteBool(is_blacklist)
			net.WriteUInt(job_index, 16)
			net.WriteUInt(data_type, 4)
			if (data_type == GAS.JobWhitelist.LIST_TYPE_STEAMID) then
				net.WriteUInt(value_raw, 31)
			else
				net.WriteString(value_raw)
			end
		net.SendToServer()
		GAS.JobWhitelist.Menu.RequiresRefresh = true
		pagination:SetPage(1)
		pagination:OnPageSelected(1)
	end

	local controls_container = vgui.Create("DPanel", tab_content)
	function controls_container:Paint(w,h)
		surface.SetDrawColor(bVGUI.COLOR_SLATE)
		surface.DrawRect(0,0,w,h)
	end
	controls_container:Dock(BOTTOM)
	controls_container:SetTall(48)
	controls_container:DockPadding(10,10,10,10)

	local add_remove_selector = vgui.Create("bVGUI.OptionSelector", controls_container)
	add_remove_selector:Dock(LEFT)
	add_remove_selector:AddButton(L"add", bVGUI.BUTTON_COLOR_BLUE)
	add_remove_selector:AddButton(L"remove", bVGUI.BUTTON_COLOR_RED)
	add_remove_selector:DockMargin(0,0,10,0)

	function controls_container:PerformLayout()
		add_remove_selector:SizeToButtons()
		for i,v in ipairs(self:GetChildren()) do
			if (i == 1) then continue end
			v:SetWide((self:GetWide() - add_remove_selector:GetWide() - 50) / (#self:GetChildren() - 1))
		end
	end

	local add_player = vgui.Create("bVGUI.Button", controls_container)
	add_player:SetText(L"add_player")
	add_player:Dock(LEFT)
	add_player:DockMargin(0,0,10,0)
	add_player:SetColor(bVGUI.BUTTON_COLOR_BLUE)
	function add_player:DoClick()
		GAS.SelectionPrompts:PromptAccountID(function(account_id)
			if (not IsValid(self)) then return end
			if (self:GetText() == L"add_player") then
				AddToListData(GAS.JobWhitelist.LIST_TYPE_STEAMID, account_id)
				GAS:PlaySound("success")
			else
				RemoveFromListData(GAS.JobWhitelist.LIST_TYPE_STEAMID, account_id)
				GAS:PlaySound("delete")
			end
		end, nil, false)
	end
	add_player:SetDisabled(not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_STEAMID))

	local add_usergroup = vgui.Create("bVGUI.Button", controls_container)
	add_usergroup:SetText(L"add_usergroup")
	add_usergroup:Dock(LEFT)
	add_usergroup:DockMargin(0,0,10,0)
	add_usergroup:SetColor(bVGUI.BUTTON_COLOR_BLUE)
	function add_usergroup:DoClick()
		GAS.SelectionPrompts:PromptUsergroup(function(usergroup)
			if (self:GetText() == L"add_usergroup") then
				AddToListData(GAS.JobWhitelist.LIST_TYPE_USERGROUP, usergroup)
				GAS:PlaySound("success")
			else
				RemoveFromListData(GAS.JobWhitelist.LIST_TYPE_USERGROUP, usergroup)
				GAS:PlaySound("delete")
			end
		end, nil, false)
	end
	add_usergroup:SetDisabled(not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_USERGROUP))

	local add_lua_function = vgui.Create("bVGUI.Button", controls_container)
	add_lua_function:SetText(L"add_lua_function")
	add_lua_function:Dock(LEFT)
	add_lua_function:SetColor(bVGUI.BUTTON_COLOR_BLUE)
	if (GAS:table_IsEmpty(GAS.LuaFunctions)) then
		add_lua_function:SetDisabled(true)
		add_lua_function:SetTooltip({
			Text = L"no_lua_functions"
		})
	else
		add_lua_function:SetDisabled(not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION))
	end
	function add_lua_function:DoClick()
		GAS.SelectionPrompts:PromptLuaFunction(function(lua_function_name)
			if (self:GetText() == L"add_lua_function") then
				AddToListData(GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION, lua_function_name)
				GAS:PlaySound("success")
			else
				RemoveFromListData(GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION, lua_function_name)
				GAS:PlaySound("delete")
			end
		end, nil, false)
	end

	function add_remove_selector:OnChange()
		if (self:GetSelectedButton() == L"add") then
			add_player:SetColor(bVGUI.BUTTON_COLOR_BLUE)
			add_player:SetText(L"add_player")
			add_player:SetDisabled(not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_STEAMID))

			add_usergroup:SetColor(bVGUI.BUTTON_COLOR_BLUE)
			add_usergroup:SetText(L"add_usergroup")
			add_usergroup:SetDisabled(not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_USERGROUP))

			add_lua_function:SetColor(bVGUI.BUTTON_COLOR_BLUE)
			add_lua_function:SetText(L"add_lua_function")
			add_lua_function:SetDisabled(GAS:table_IsEmpty(GAS.LuaFunctions) or not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, true, is_blacklist, GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION))
		else
			add_player:SetColor(bVGUI.BUTTON_COLOR_RED)
			add_player:SetText(L"remove_player")
			add_player:SetDisabled(not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, false, is_blacklist, GAS.JobWhitelist.LIST_TYPE_STEAMID))

			add_usergroup:SetColor(bVGUI.BUTTON_COLOR_RED)
			add_usergroup:SetText(L"remove_usergroup")
			add_usergroup:SetDisabled(not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, false, is_blacklist, GAS.JobWhitelist.LIST_TYPE_USERGROUP))

			add_lua_function:SetColor(bVGUI.BUTTON_COLOR_RED)
			add_lua_function:SetText(L"remove_lua_function")
			add_lua_function:SetDisabled(GAS:table_IsEmpty(GAS.LuaFunctions) or (not is_operator and not GAS.JobWhitelist:ModificationPermissionCheck(LocalPlayer(), job_id, false, is_blacklist, GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION)))
		end
	end

	local pagination_container = vgui.Create("DPanel", tab_content)
	function pagination_container:Paint(w,h)
		surface.SetDrawColor(bVGUI.COLOR_DARK_GREY)
		surface.DrawRect(0,0,w,h)
	end
	pagination_container:Dock(BOTTOM)
	pagination_container:SetTall(30)

	pagination = vgui.Create("bVGUI.Pagination", pagination_container)
	pagination:SetPages(1)
	pagination:Dock(FILL)
	pagination:SetLoadingPanel(listing_data_table)
	function pagination:OnPageSelected(page)
		listing_data_table:Clear()
		listing_data_table:SetLoading(true)
		GAS.JobWhitelist:GetListDataPage(is_blacklist, job_index, page, listing_data_table.PopulateTable)
	end

	function pagination_container:PerformLayout()
		pagination:SetTall(self:GetTall())
		pagination:Center()
	end

	listing_data_table.PopulateTable = function(data_received, data, page_count)
		if (not IsValid(listing_data_table)) then return end
		listing_data_table:SetLoading(false)
		if (data_received) then
			pagination:SetPages(math.max(page_count, 1))
			for _,v in ipairs(data) do
				local account_id = tonumber(v.a)
				local usergroup = v.b
				local lua_function = v.c
				local added_by_account_id = tonumber(v.d)
				local added_by_nick = v.e
				local user_nick = v.f

				if (account_id ~= nil) then
					local added_ply = player.GetByAccountID(account_id)
					if (IsValid(added_ply)) then
						user_nick = "<color=" .. GAS:Unvectorize(team.GetColor(added_ply:Team())) .. ">" .. GAS:EscapeMarkup(added_ply:Nick()) .. "</color>"
					elseif (user_nick) then
						user_nick = GAS:EscapeMarkup(user_nick)
					else
						user_nick = GAS:EscapeMarkup(L"offline")
					end
				end

				if (added_by_account_id ~= nil) then
					local added_by_ply = player.GetByAccountID(added_by_account_id)
					if (IsValid(added_by_ply)) then
						added_by_nick = "<color=" .. GAS:Unvectorize(team.GetColor(added_by_ply:Team())) .. ">" .. GAS:EscapeMarkup(added_by_ply:Nick()) .. "</color>"
					elseif (added_by_nick) then
						added_by_nick = GAS:EscapeMarkup(added_by_nick)
					else
						added_by_nick = GAS:EscapeMarkup(L"offline")
					end
				elseif (added_by_nick) then
					added_by_nick = GAS:EscapeMarkup(added_by_nick)
				else
					added_by_nick = ""
				end

				local row
				if (account_id) then -- SteamID64
					row = listing_data_table:AddRow(L"steamid", GAS:AccountIDToSteamID(account_id), user_nick, added_by_nick)
				elseif (usergroup) then -- Usergroup
					row = listing_data_table:AddRow(L"usergroup", GAS:EscapeMarkup(usergroup), "", added_by_nick)
				elseif (lua_function) then -- Lua Function
					row = listing_data_table:AddRow(L"lua_function", GAS:EscapeMarkup(lua_function), "", added_by_nick)
				end
				row.AccountID_1 = account_id
				row.AccountID_2 = added_by_account_id
			end
		else
			pagination:SetPages(1)
		end
	end
	GAS.JobWhitelist:GetListDataPage(is_blacklist, job_index, 1, listing_data_table.PopulateTable)

	return pagination
end

local logo_mat = Material("gmodadminsuite/bwhitelist.vtf")
GAS:hook("gmodadminsuite:ModuleFrame:jobwhitelist", "jobwhitelist:menu", function(ModuleFrame)
	local is_operator = OpenPermissions:IsOperator(LocalPlayer())

	GAS.JobWhitelist.Menu = ModuleFrame

	ModuleFrame.Tabs = vgui.Create("bVGUI.Tabs", ModuleFrame)
	ModuleFrame.Tabs:Dock(TOP)
	ModuleFrame.Tabs:SetTall(40)

	local jobs_tab_content = ModuleFrame.Tabs:AddTab(L"jobs", bVGUI.COLOR_GMOD_BLUE)

	jobs_tab_content.Logo = vgui.Create("DImage", jobs_tab_content)
	jobs_tab_content.Logo:SetSize(256, 256)
	jobs_tab_content.Logo:SetMaterial(logo_mat)

	jobs_tab_content.LogoBtnContainer = vgui.Create("bVGUI.BlankPanel", jobs_tab_content)
	jobs_tab_content.LogoBtnContainer:SetWide(150)

	local script_page = vgui.Create("bVGUI.Button", jobs_tab_content.LogoBtnContainer)
	script_page:SetText(L"script_page")
	script_page:Dock(TOP)
	script_page:DockMargin(0,0,0,10)
	script_page:SetColor(bVGUI.BUTTON_COLOR_RED)
	function script_page:DoClick()
		GAS:OpenURL("https://gmodsto.re/bwhitelist")
	end

	local wiki = vgui.Create("bVGUI.Button", jobs_tab_content.LogoBtnContainer)
	wiki:SetText(L"wiki")
	wiki:Dock(TOP)
	wiki:DockMargin(0,0,0,10)
	wiki:SetColor(bVGUI.BUTTON_COLOR_GREEN)
	function wiki:DoClick()
		GAS:OpenURL("https://gmodsto.re/bwhitelist-wiki")
	end

	local discord = vgui.Create("bVGUI.Button", jobs_tab_content.LogoBtnContainer)
	discord:SetText("Discord")
	discord:Dock(TOP)
	discord:DockMargin(0,0,0,10)
	discord:SetColor(Color(114, 137, 218))
	function discord:DoClick()
		GAS:OpenURL("https://gmodsto.re/gmodadminsuite-discord")
	end

	jobs_tab_content.LogoBtnContainer:SetTall(3 * (30 + 10))

	jobs_tab_content.LeftPane = vgui.Create("DPanel", jobs_tab_content)
	jobs_tab_content.LeftPane.Paint = nil
	jobs_tab_content.LeftPane:Dock(LEFT)
	jobs_tab_content.LeftPane:SetWide(175)

	if (is_operator) then
		local function confirm(are_you_sure, snd, msg)
			GAS:PlaySound("error")

			ModuleFrame.CloseFrames = ModuleFrame.CloseFrames or {}
			ModuleFrame.CloseFrames[
				bVGUI.Query(are_you_sure, L"confirm_action", L"yes", function()

					GAS:PlaySound(snd)

					GAS:netStart(msg)
					net.SendToServer()

				end, L"no", function() GAS:PlaySound("btn_heavy") end)
			] = true
		end

		jobs_tab_content.BulkActions = vgui.Create("bVGUI.Button", jobs_tab_content.LeftPane)
		jobs_tab_content.BulkActions:Dock(TOP)
		jobs_tab_content.BulkActions:SetTall(25)
		jobs_tab_content.BulkActions:SetText(L"bulk_actions")
		jobs_tab_content.BulkActions:DockMargin(10,10,10,10)
		jobs_tab_content.BulkActions:SetColor(bVGUI.BUTTON_COLOR_BLUE)
		jobs_tab_content.BulkActions.DoClick = function()
			GAS:PlaySound("flash")

			local menu = DermaMenu()

			menu:AddOption(L"enable_all_whitelists", function()
				confirm(L"enable_all_whitelists", "success", "jobwhitelist:enable_all_whitelists")
			end):SetIcon("icon16/plugin.png")

			menu:AddOption(L"disable_all_whitelists", function()
				confirm(L"disable_all_whitelists", "delete", "jobwhitelist:disable_all_whitelists")
			end):SetIcon("icon16/plugin_delete.png")

			menu:AddSpacer()

			menu:AddOption(L"enable_all_blacklists", function()
				confirm(L"enable_all_blacklists", "success", "jobwhitelist:enable_all_blacklists")
			end):SetIcon("icon16/ruby.png")

			menu:AddOption(L"disable_all_blacklists", function()
				confirm(L"disable_all_blacklists", "delete", "jobwhitelist:disable_all_blacklists")
			end):SetIcon("icon16/ruby_delete.png")

			menu:Open()
		end
	end

	jobs_tab_content.Categories = vgui.Create("bVGUI.Categories", jobs_tab_content.LeftPane)
	jobs_tab_content.Categories:Dock(FILL)
	jobs_tab_content.Categories:EnableSearchBar()
	jobs_tab_content.Categories:SetLoading(true)
	function jobs_tab_content:PerformLayout()
		if (IsValid(self.Logo) and IsValid(self.LogoBtnContainer)) then
			local x,y = self.Categories:GetWide() / 2 + self:GetWide() / 2 - self.Logo:GetWide() / 2, self:GetTall() / 2 - self.Logo:GetTall() / 2 - self.LogoBtnContainer:GetTall() / 2 - 20
			self.Logo:SetPos(x,y)
			self.LogoBtnContainer:SetPos(x + self.Logo:GetWide() / 2 - self.LogoBtnContainer:GetWide() / 2,y + 209 + 20)
		end
	end
	function jobs_tab_content:RemoveLogo()
		if (IsValid(self.Logo) and IsValid(self.LogoBtnContainer)) then
			self.Logo:Remove()
			self.LogoBtnContainer:Remove()
		end
	end
	function jobs_tab_content:PaintOver(w,h)
		surface.SetDrawColor(255,255,255,255)
		surface.SetMaterial(bVGUI.MATERIAL_SHADOW)
		surface.DrawTexturedRect(self.Categories:GetWide(),0,10,h)
	end

	function jobs_tab_content.Categories:LoadContent()
		local duplicate_job_names_check, duplicate_jobs = {}, {}
		jobs_tab_content.Categories:SetLoading(false)
		for _,category in ipairs(DarkRP.getCategories().jobs) do
			if (#category.members == 0) then continue end
			local category_vgui
			for _,job in ipairs(category.members) do
				local job_index = job.team
				local perms_job_identifier = OpenPermissions:GetTeamIdentifier(job_index)
				if (not GAS.JobWhitelist:CanAccessJob(LocalPlayer(), perms_job_identifier)) then continue end
				category_vgui = category_vgui or jobs_tab_content.Categories:AddCategory(category.name, category.color)
				if (duplicate_job_names_check[job.name]) then
					duplicate_jobs[job.name] = true
					continue
				else
					duplicate_job_names_check[job.name] = true
				end
				category_vgui:AddItem(job.name, nil, job.color).ItemFunction = function()
					GAS.JobWhitelist.Menu.RequiresRefresh = nil
					jobs_tab_content:RemoveLogo()

					if (IsValid(jobs_tab_content.Content)) then
						jobs_tab_content.Content:Remove()
					end

					jobs_tab_content.Content = vgui.Create("bVGUI.LoadingPanel", jobs_tab_content)
					jobs_tab_content.Content:Dock(FILL)
					jobs_tab_content.Content:SetLoading(true)

					jobs_tab_content.Content.Title = vgui.Create("bVGUI.Header", jobs_tab_content.Content)
					jobs_tab_content.Content.Title:Dock(TOP)
					jobs_tab_content.Content.Title:SetText(job.name)
					jobs_tab_content.Content.Title:SetColor(job.color)

					GAS.JobWhitelist:GetJobData(job_index, function(whitelist_enabled, blacklist_enabled, autoswitch_disabled, is_default_whitelisted, is_default_blacklisted, autoswitch_setting_enabled, spawn_as_job_enabled)
						jobs_tab_content.Content:SetLoading(false)

						local is_operator = OpenPermissions:IsOperator(LocalPlayer())
						local can_enabledisable_whitelist = is_operator or OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite_jobwhitelist/" .. perms_job_identifier .. "/whitelist/enable_disable")
						local can_enabledisable_blacklist = is_operator or OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite_jobwhitelist/" .. perms_job_identifier .. "/blacklist/enable_disable")
						local can_modify_whitelist        = is_operator or GAS.JobWhitelist:CanModifyWhitelist(LocalPlayer(), perms_job_identifier)
						local can_modify_blacklist        = is_operator or GAS.JobWhitelist:CanModifyBlacklist(LocalPlayer(), perms_job_identifier)

						if ((GM or GAMEMODE).DefaultTeam ~= job_index and ((whitelist_enabled or can_enabledisable_whitelist) or (blacklist_enabled or can_enabledisable_blacklist))) then
							jobs_tab_content.Content.Tabs = vgui.Create("bVGUI.Tabs", jobs_tab_content.Content)
							jobs_tab_content.Content.Tabs:Dock(TOP)
							jobs_tab_content.Content.Tabs:SetTall(40)

							local whitelist_tab_content, whitelist_tab = jobs_tab_content.Content.Tabs:AddTab(L"whitelist", Color(76,218,100), can_modify_whitelist and whitelist_enabled)
							local whitelist_pagination
							if (whitelist_enabled) then
								whitelist_pagination = CreateListingMenu(whitelist_tab_content, job_index, false)
							end
							whitelist_tab:SetFunction(function()
								if (jobs_tab_content.Content.WhitelistTable) then
									jobs_tab_content.Content.WhitelistTable:InvalidateLayout(true)
								else
									whitelist_pagination = CreateListingMenu(whitelist_tab_content, job_index, false)
								end
							end)

							local blacklist_tab_content, blacklist_tab = jobs_tab_content.Content.Tabs:AddTab(L"blacklist", Color(216,75,75), can_modify_blacklist and blacklist_enabled)
							local blacklist_pagination
							if (blacklist_enabled) then
								blacklist_pagination = CreateListingMenu(blacklist_tab_content, job_index, true)
							end
							blacklist_tab:SetFunction(function()
								if (jobs_tab_content.Content.BlacklistTable) then
									jobs_tab_content.Content.BlacklistTable:InvalidateLayout(true)
								else
									blacklist_pagination = CreateListingMenu(blacklist_tab_content, job_index, true)
								end
							end)

							function jobs_tab_content.Content.Tabs:OnTabSelected(prev_tab, tab)
								if (GAS.JobWhitelist.Menu.RequiresRefresh or (tab == whitelist_tab and prev_tab == whitelist_tab) or (tab == blacklist_tab and prev_tab == blacklist_tab)) then
									local pagination
									if (tab == whitelist_tab) then
										pagination = whitelist_pagination
									elseif (tab == blacklist_tab) then
										pagination = blacklist_pagination
									else
										return
									end
									pagination:SetPage(1)
									pagination:OnPageSelected(1)
									GAS.JobWhitelist.Menu.RequiresRefresh = nil
								end
							end

							if (can_enabledisable_whitelist or can_enabledisable_blacklist) then
								local settings_tab_content = jobs_tab_content.Content.Tabs:AddTab(L"settings", bVGUI.COLOR_GMOD_BLUE)
								settings_tab_content:DockPadding(10,10,10,10)
								
								local default_whitelisted, default_blacklisted, clear_wlist, clear_blist

								if (can_enabledisable_whitelist) then
									local whitelist_checkbox = vgui.Create("bVGUI.Switch", settings_tab_content)
									whitelist_checkbox:SetChecked(whitelist_enabled)
									whitelist_checkbox:SetText(L"enable_whitelist")
									whitelist_checkbox:Dock(TOP)
									whitelist_checkbox:DockMargin(0,0,0,10)
									function whitelist_checkbox:OnChange()
										can_modify_whitelist = is_operator or GAS.JobWhitelist:CanModifyWhitelist(LocalPlayer(), perms_job_identifier)
										if (can_modify_whitelist) then
											whitelist_tab:SetEnabled(self:GetChecked())
										end
										GAS:netStart("jobwhitelist:enable_list")
											net.WriteBool(false)
											net.WriteBool(self:GetChecked())
											net.WriteUInt(job_index, 16)
										net.SendToServer()
										if (default_whitelisted) then
											default_whitelisted:SetDisabled(not self:GetChecked())
										end
										if (clear_wlist) then
											clear_wlist:SetDisabled(not self:GetChecked())
										end
									end
								end
								
								if (can_enabledisable_blacklist) then
									local blacklist_switch = vgui.Create("bVGUI.Switch", settings_tab_content)
									blacklist_switch:SetChecked(blacklist_enabled)
									blacklist_switch:SetText(L"enable_blacklist")
									blacklist_switch:Dock(TOP)
									blacklist_switch:DockMargin(0,0,0,10)
									function blacklist_switch:OnChange()
										can_modify_blacklist = is_operator or GAS.JobWhitelist:CanModifyBlacklist(LocalPlayer(), perms_job_identifier)
										if (can_modify_blacklist) then
											blacklist_tab:SetEnabled(self:GetChecked())
										end
										GAS:netStart("jobwhitelist:enable_list")
											net.WriteBool(true)
											net.WriteBool(self:GetChecked())
											net.WriteUInt(job_index, 16)
										net.SendToServer()
										if (default_blacklisted) then
											default_blacklisted:SetDisabled(not self:GetChecked())
										end
										if (clear_blist) then
											clear_blist:SetDisabled(not self:GetChecked())
										end
									end
								end
								
								if (is_operator) then
									default_whitelisted = vgui.Create("bVGUI.Switch", settings_tab_content)
									default_whitelisted:SetChecked(is_default_whitelisted)
									default_whitelisted:SetDisabled(not whitelist_enabled)
									default_whitelisted:SetText(L"default_whitelisted")
									default_whitelisted:Dock(TOP)
									default_whitelisted:DockMargin(0,0,0,10)
									function default_whitelisted:OnChange()
										GAS:netStart("jobwhitelist:default_whitelisted")
											net.WriteUInt(job_index, 16)
											net.WriteBool(self:GetChecked())
										net.SendToServer()
									end
									
									default_blacklisted = vgui.Create("bVGUI.Switch", settings_tab_content)
									default_blacklisted:SetChecked(is_default_blacklisted)
									default_blacklisted:SetDisabled(not blacklist_enabled)
									default_blacklisted:SetText(L"default_blacklisted")
									default_blacklisted:Dock(TOP)
									default_blacklisted:DockMargin(0,0,0,10)
									function default_blacklisted:OnChange()
										GAS:netStart("jobwhitelist:default_blacklisted")
											net.WriteUInt(job_index, 16)
											net.WriteBool(self:GetChecked())
										net.SendToServer()
									end
									
									local disable_autoswitch = vgui.Create("bVGUI.Switch", settings_tab_content)
									disable_autoswitch:SetChecked(autoswitch_disabled)
									disable_autoswitch:SetDisabled(not autoswitch_setting_enabled)
									disable_autoswitch:SetText(L"disable_autoswitch")
									disable_autoswitch:Dock(TOP)
									disable_autoswitch:DockMargin(0,0,0,10)
									function disable_autoswitch:OnChange()
										GAS:netStart("jobwhitelist:disable_autoswitch")
											net.WriteUInt(job_index, 16)
											net.WriteBool(self:GetChecked())
										net.SendToServer()
									end
									
									local spawn_as_job = vgui.Create("bVGUI.Switch", settings_tab_content)
									spawn_as_job:SetChecked(spawn_as_job_enabled)
									spawn_as_job:SetText(L"spawn_as_job")
									spawn_as_job:Dock(TOP)
									spawn_as_job:DockMargin(0,0,0,10)
									function spawn_as_job:OnChange()
										GAS:netStart("jobwhitelist:spawn_as_job")
											net.WriteUInt(job_index, 16)
											net.WriteBool(self:GetChecked())
										net.SendToServer()
									end
									bVGUI.AttachTooltip(spawn_as_job.ClickableArea, {
										Text = L"spawn_as_job_tip"
									})

									local clear_wlist_container = vgui.Create("bVGUI.BlankPanel", settings_tab_content)
									clear_wlist_container:Dock(TOP)
									clear_wlist_container:DockMargin(0,10,0,10)
									clear_wlist_container:SetTall(25)

									clear_wlist = vgui.Create("bVGUI.Button", clear_wlist_container)
									clear_wlist:SetSize(120,25)
									clear_wlist:SetText(L"clear_whitelist")
									clear_wlist:SetColor(bVGUI.BUTTON_COLOR_RED)
									function clear_wlist:DoClick()
										GAS:PlaySound("flash")
										
										ModuleFrame.CloseFrames = ModuleFrame.CloseFrames or {}
										ModuleFrame.CloseFrames[
											bVGUI.Query(L"clear_whitelist_confirm", L"clear_whitelist", L"yes", function()
												GAS:PlaySound("delete")
												GAS:netStart("jobwhitelist:clear_whitelist")
													net.WriteUInt(job_index, 16)
												net.SendToServer()
											end, L"no")
										] = true
									end

									local clear_blist_container = vgui.Create("bVGUI.BlankPanel", settings_tab_content)
									clear_blist_container:Dock(TOP)
									clear_blist_container:DockMargin(0,0,0,10)
									clear_blist_container:SetTall(25)

									clear_blist = vgui.Create("bVGUI.Button", clear_blist_container)
									clear_blist:SetSize(120,25)
									clear_blist:SetText(L"clear_blacklist")
									clear_blist:SetColor(bVGUI.BUTTON_COLOR_RED)
									function clear_blist:DoClick()
										GAS:PlaySound("flash")

										ModuleFrame.CloseFrames = ModuleFrame.CloseFrames or {}
										ModuleFrame.CloseFrames[
											bVGUI.Query(L"clear_blacklist_confirm", L"clear_blacklist", L"yes", function()
												GAS:PlaySound("delete")
												GAS:netStart("jobwhitelist:clear_blacklist")
													net.WriteUInt(job_index, 16)
												net.SendToServer()
											end, L"no")
										] = true
									end
								end
							end
						else
							jobs_tab_content.Content.Info = vgui.Create("bVGUI.BlankPanel", jobs_tab_content.Content)
							jobs_tab_content.Content.Info:Dock(FILL)
							jobs_tab_content.Content.Info:DockMargin(0,0,0,24)
							local font = bVGUI.FONT(bVGUI.FONT_RUBIK, "REGULAR", 16)
							if ((GM or GAMEMODE).DefaultTeam == job_index) then
								local phrase = L"default_team_error"
								function jobs_tab_content.Content.Info:PaintOver(w,h)
									draw.SimpleText(phrase, font, w / 2, h / 2 - 16 / 2, bVGUI.COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
								end
							else
								local phrase = string.Explode("\n", L"insufficient_permissions_jobwhitelist")
								function jobs_tab_content.Content.Info:PaintOver(w,h)
									draw.SimpleText(phrase[1], font, w / 2, h / 2 - 16 / 2, bVGUI.COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
									draw.SimpleText(phrase[2], font, w / 2, h / 2 + 16 / 2, bVGUI.COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
								end
							end
						end
					end)
				end
			end
		end

		if (not table.IsEmpty(duplicate_jobs)) then
			Derma_Message("You have duplicate jobs! Please change their names or remove them:\n\n" .. table.concat(table.GetKeys(duplicate_jobs), "\n"), "bWhitelist", "Dismiss")
		end
	end

	local player_tab_content, players_tab = ModuleFrame.Tabs:AddTab(L"players", bVGUI.COLOR_PURPLE)
	players_tab:SetFunction(function()
		if (IsValid(player_tab_content.Content)) then
			player_tab_content.Content:Remove()
		end
		player_tab_content.Content = vgui.Create("bVGUI.BlankPanel", player_tab_content)
		player_tab_content.Content:Dock(FILL)

		local refresh_container = vgui.Create("DPanel", player_tab_content.Content)
		refresh_container:Dock(BOTTOM)
		refresh_container:SetTall(30)
		function refresh_container:Paint(w,h)
			surface.SetDrawColor(bVGUI.COLOR_DARK_GREY)
			surface.DrawRect(0,0,w,h)
		end

		local refresh_text = vgui.Create("DLabel", refresh_container)
		refresh_text:SetFont(bVGUI.FONT(bVGUI.FONT_RUBIK, "REGULAR", 14))
		refresh_text:SetTextColor(bVGUI.COLOR_WHITE)
		refresh_text:SetMouseInputEnabled(true)
		refresh_text:SetCursor("hand")
		local o = refresh_text.OnMouseReleased
		function refresh_text:OnMouseReleased(m)
			if (m ~= MOUSE_LEFT) then return end
			GAS:PlaySound("flash")
			player_tab_content.Table.RefreshTime = CurTime()
			o(self, m)
		end

		player_tab_content.Table = vgui.Create("bVGUI.Table", player_tab_content.Content)
		player_tab_content.Table:Dock(FILL)
		player_tab_content.Table:AddColumn(L"name", bVGUI.TABLE_COLUMN_GROW)
		player_tab_content.Table:AddColumn(L"job", bVGUI.TABLE_COLUMN_SHRINK, TEXT_ALIGN_CENTER)
		player_tab_content.Table:AddColumn(L"usergroup", bVGUI.TABLE_COLUMN_SHRINK, TEXT_ALIGN_CENTER)
		player_tab_content.Table:AddColumn(L"distance", bVGUI.TABLE_COLUMN_SHRINK, TEXT_ALIGN_CENTER)
		player_tab_content.Table:SetRowCursor("hand")
		player_tab_content.Table:SetCookieName("gmodadminsuite:jobwhitelist:")
		function player_tab_content.Table:OnColumnHovered(row, column_index)
			if (column_index ~= nil and IsValid(row.Player)) then
				if (self.HoveredPlayer ~= row.Player) then
					self.HoveredPlayer = row.Player
					local options_tip = self:GetCookie("options_tip", "0")
					if (options_tip == "0") then
						bVGUI.CreateTooltip({
							Text = L"click_for_options_tip",
							VGUI_Element = row
						})
					end
					bVGUI.PlayerTooltip.Create({
						player = row.Player,
						copiedphrase = L"copied",
						creator = row,
						focustip = L"right_click_to_focus"
					})
				end
			else
				self.HoveredPlayer = nil
				bVGUI.PlayerTooltip.Close()
			end
		end
		function player_tab_content.Table:OnRowClicked(row)
			player_tab_content.Table:SetCookie("options_tip", "1")
			if (IsValid(row.Player)) then
				GAS:PlaySound("flash")
				local menu = DermaMenu()
				GAS.JobWhitelist:OpenContextMenu(menu, row.Player)
				menu:Open()
			else
				bVGUI.PlayerTooltip.Focus()
			end
		end
		function player_tab_content.Table:OnRowRightClicked(row)
			bVGUI.PlayerTooltip.Focus()
		end
		function player_tab_content.Table:Think()
			if (self.RefreshTime) then
				local seconds_left = math.max(math.Round(self.RefreshTime - CurTime()), 0)
				if (seconds_left == 0) then
					refresh_text:SetText(L"refreshing_ellipsis")
				elseif (seconds_left == 1) then
					refresh_text:SetText(L"refreshing_in_1_second")
				else
					refresh_text:SetText(L("refreshing_in_seconds", seconds_left))
				end
				refresh_text:SizeToContents()
				refresh_text:Center()
			end
			if (not self.RefreshTime or CurTime() >= self.RefreshTime) then
				self.RefreshTime = CurTime() + 20

				self:Clear()
				local distances = {}
				for _,v in ipairs(player.GetHumans()) do
					table.insert(distances, {ply = v, dist = math.Round(v:GetPos():Distance(LocalPlayer():GetPos()) / 16 * 0.3048)})
				end
				table.SortByMember(distances, "dist", true)
				for _,v in ipairs(distances) do
					local job = team.GetName(v.ply:Team())
					local job_col = team.GetColor(v.ply:Team())
					local row = self:AddRow(GAS:EscapeMarkup(v.ply:Nick()), "<color=" .. job_col.r .. "," .. job_col.g .. "," .. job_col.b .. ",255>" .. GAS:EscapeMarkup(job) .. "</color>", GAS:EscapeMarkup(v.ply:GetUserGroup()), v.dist .. "m")
					row.Player = v.ply
				end
			end
		end
	end)	

	if (OpenPermissions:IsOperator(LocalPlayer())) then
		local operator_tab_content, operator_tab = ModuleFrame.Tabs:AddTab(L"operator", Color(216,75,75))
			operator_tab_content.Tabs = vgui.Create("bVGUI.Tabs", operator_tab_content)
			operator_tab_content.Tabs:Dock(TOP)
			operator_tab_content.Tabs:SetTall(40)

			local settings_tab_content, settings_tab = operator_tab_content.Tabs:AddTab(L"settings", Color(216,75,75))
			settings_tab:SetFunction(function()
				if (IsValid(settings_tab_content.Content)) then
					settings_tab_content.Content:Remove()
				end
				settings_tab_content.Content = vgui.Create("bVGUI.LoadingScrollPanel", settings_tab_content)
				settings_tab_content.Content:Dock(FILL)
				settings_tab_content.Content:DockPadding(0,0,0,20)
				settings_tab_content.Content:SetLoading(true)

				GAS:GetConfig("jobwhitelist", function(config)
					settings_tab_content.Content:SetLoading(false)

					if (config.OldDataPresent) then
						local convert_btn_c = vgui.Create("bVGUI.ButtonContainer", settings_tab_content.Content)
						convert_btn_c:Dock(TOP)
						convert_btn_c:SetTall(25)
						convert_btn_c:DockMargin(10,10,0,0)

						local convert_btn = convert_btn_c.Button
						convert_btn:SetColor(bVGUI.BUTTON_COLOR_RED)
						convert_btn:SetText(L"convert_old_data")
						convert_btn:SetSize(175,25)
						function convert_btn:DoClick()
							GAS:PlaySound("success")
							bVGUI.MouseInfoTooltip.Create(bVGUI.L("done_exclamation"))

							GAS:netStart("jobwhitelist:ConvertOldData")
							net.SendToServer()

							self:SetDisabled(true)
						end
					end

					local permissions_btn_c = vgui.Create("bVGUI.ButtonContainer", settings_tab_content.Content)
					permissions_btn_c:Dock(TOP)
					permissions_btn_c:SetTall(25)
					permissions_btn_c:DockMargin(10,10,0,0)

					local permissions_btn = permissions_btn_c.Button
					permissions_btn:SetColor(bVGUI.BUTTON_COLOR_ORANGE)
					permissions_btn:SetText(L"permissions")
					permissions_btn:SetSize(150,25)
					function permissions_btn:DoClick()
						GAS:PlaySound("flash")
						RunConsoleCommand("openpermissions", "gmodadminsuite_jobwhitelist")
					end

					local OperatorsSkipWhitelists = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					OperatorsSkipWhitelists:Dock(TOP)
					OperatorsSkipWhitelists:SetText("OperatorsSkipWhitelists")
					OperatorsSkipWhitelists:DockMargin(10,10,0,0)
					OperatorsSkipWhitelists:SetHelpText(L"OperatorsSkipWhitelists_help")
					OperatorsSkipWhitelists:SetChecked(config.OperatorsSkipWhitelists)
					function OperatorsSkipWhitelists:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("OperatorsSkipWhitelists")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local OperatorsSkipBlacklists = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					OperatorsSkipBlacklists:Dock(TOP)
					OperatorsSkipBlacklists:SetText("OperatorsSkipBlacklists")
					OperatorsSkipBlacklists:DockMargin(10,10,0,0)
					OperatorsSkipBlacklists:SetHelpText(L"OperatorsSkipBlacklists_help")
					OperatorsSkipBlacklists:SetChecked(config.OperatorsSkipBlacklists)
					function OperatorsSkipBlacklists:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("OperatorsSkipBlacklists")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local ShowUnjoinableJobs = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					ShowUnjoinableJobs:Dock(TOP)
					ShowUnjoinableJobs:SetText("ShowUnjoinableJobs")
					ShowUnjoinableJobs:DockMargin(10,20,0,0)
					ShowUnjoinableJobs:SetHelpText(L"ShowUnjoinableJobs_help")
					ShowUnjoinableJobs:SetChecked(config.ShowUnjoinableJobs)
					function ShowUnjoinableJobs:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("ShowUnjoinableJobs")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local ContextMenu = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					ContextMenu:Dock(TOP)
					ContextMenu:SetText("ContextMenu")
					ContextMenu:DockMargin(10,20,0,0)
					ContextMenu:SetHelpText(L"ContextMenu_help")
					ContextMenu:SetChecked(config.ContextMenu)
					function ContextMenu:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("ContextMenu")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local FunctionMenuKey = vgui.Create("bVGUI.OptionSelector", settings_tab_content.Content)
					FunctionMenuKey:Dock(TOP)
					FunctionMenuKey:SetText("FunctionMenuKey")
					FunctionMenuKey:DockMargin(10,20,0,0)
					FunctionMenuKey:AddButton(L"off")
					FunctionMenuKey:AddButton("F1")
					FunctionMenuKey:AddButton("F2")
					FunctionMenuKey:AddButton("F3")
					FunctionMenuKey:AddButton("F4")
					FunctionMenuKey:SetHelpText(L"FunctionMenuKey_help")
					FunctionMenuKey:SetValue(config.FunctionMenuKey)
					function FunctionMenuKey:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("FunctionMenuKey")
							net.WriteString(self:GetValue())
						net.SendToServer()
					end

					local AutoSwitch = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					AutoSwitch:Dock(TOP)
					AutoSwitch:SetText("AutoSwitch")
					AutoSwitch:DockMargin(10,20,0,0)
					AutoSwitch:SetHelpText(L"AutoSwitch_help")
					AutoSwitch:SetChecked(config.AutoSwitch)
					function AutoSwitch:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("AutoSwitch")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local SwitchJobOnUnwhitelist = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					SwitchJobOnUnwhitelist:Dock(TOP)
					SwitchJobOnUnwhitelist:SetText("SwitchJobOnUnwhitelist")
					SwitchJobOnUnwhitelist:DockMargin(10,20,0,0)
					SwitchJobOnUnwhitelist:SetHelpText(L"SwitchJobOnUnwhitelist_help")
					SwitchJobOnUnwhitelist:SetChecked(config.SwitchJobOnUnwhitelist)
					function SwitchJobOnUnwhitelist:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("SwitchJobOnUnwhitelist")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local SwitchJobOnBlacklist = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					SwitchJobOnBlacklist:Dock(TOP)
					SwitchJobOnBlacklist:SetText("SwitchJobOnBlacklist")
					SwitchJobOnBlacklist:DockMargin(10,20,0,0)
					SwitchJobOnBlacklist:SetHelpText(L"SwitchJobOnBlacklist_help")
					SwitchJobOnBlacklist:SetChecked(config.SwitchJobOnBlacklist)
					function SwitchJobOnBlacklist:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("SwitchJobOnBlacklist")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local NotWhitelistedMsg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					NotWhitelistedMsg:Dock(TOP)
					NotWhitelistedMsg:SetLabel("NotWhitelistedMsg")
					NotWhitelistedMsg:DockMargin(10,20,0,0)
					NotWhitelistedMsg:SetHelpText(L"NotWhitelistedMsg_help")
					NotWhitelistedMsg.TextEntry:SetValue(config.NotWhitelistedMsg)
					function NotWhitelistedMsg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("NotWhitelistedMsg")
							net.WriteString(val)
						net.SendToServer()
					end

					local BlacklistedMsg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					BlacklistedMsg:Dock(TOP)
					BlacklistedMsg:SetLabel("BlacklistedMsg")
					BlacklistedMsg:DockMargin(10,20,0,0)
					BlacklistedMsg:SetHelpText(L"BlacklistedMsg_help")
					BlacklistedMsg.TextEntry:SetValue(config.BlacklistedMsg)
					function BlacklistedMsg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("BlacklistedMsg")
							net.WriteString(val)
						net.SendToServer()
					end

					local NotifyWhitelisted = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					NotifyWhitelisted:Dock(TOP)
					NotifyWhitelisted:SetText("NotifyWhitelisted")
					NotifyWhitelisted:DockMargin(10,20,0,0)
					NotifyWhitelisted:SetHelpText(L"NotifyWhitelisted_help")
					NotifyWhitelisted:SetChecked(config.NotifyWhitelisted)
					function NotifyWhitelisted:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("NotifyWhitelisted")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local NotifyWhitelisted_Msg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					NotifyWhitelisted_Msg:Dock(TOP)
					NotifyWhitelisted_Msg:SetLabel("NotifyWhitelisted_Msg")
					NotifyWhitelisted_Msg:DockMargin(10,20,0,0)
					NotifyWhitelisted_Msg:SetHelpText(L"NotifyWhitelisted_Msg_help")
					NotifyWhitelisted_Msg.TextEntry:SetValue(config.NotifyWhitelisted_Msg)
					function NotifyWhitelisted_Msg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("NotifyWhitelisted_Msg")
							net.WriteString(val)
						net.SendToServer()
					end

					local NotifyUnwhitelisted = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					NotifyUnwhitelisted:Dock(TOP)
					NotifyUnwhitelisted:SetText("NotifyUnwhitelisted")
					NotifyUnwhitelisted:DockMargin(10,20,0,0)
					NotifyUnwhitelisted:SetHelpText(L"NotifyUnwhitelisted_help")
					NotifyUnwhitelisted:SetChecked(config.NotifyUnwhitelisted)
					function NotifyUnwhitelisted:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("NotifyUnwhitelisted")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local NotifyUnwhitelisted_Msg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					NotifyUnwhitelisted_Msg:Dock(TOP)
					NotifyUnwhitelisted_Msg:SetLabel("NotifyUnwhitelisted_Msg")
					NotifyUnwhitelisted_Msg:DockMargin(10,20,0,0)
					NotifyUnwhitelisted_Msg:SetHelpText(L"NotifyUnwhitelisted_Msg_help")
					NotifyUnwhitelisted_Msg.TextEntry:SetValue(config.NotifyUnwhitelisted_Msg)
					function NotifyUnwhitelisted_Msg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("NotifyUnwhitelisted_Msg")
							net.WriteString(val)
						net.SendToServer()
					end

					local NotifyBlacklisted = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					NotifyBlacklisted:Dock(TOP)
					NotifyBlacklisted:SetText("NotifyBlacklisted")
					NotifyBlacklisted:DockMargin(10,20,0,0)
					NotifyBlacklisted:SetHelpText(L"NotifyBlacklisted_help")
					NotifyBlacklisted:SetChecked(config.NotifyBlacklisted)
					function NotifyBlacklisted:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("NotifyBlacklisted")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local NotifyBlacklisted_Msg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					NotifyBlacklisted_Msg:Dock(TOP)
					NotifyBlacklisted_Msg:SetLabel("NotifyBlacklisted_Msg")
					NotifyBlacklisted_Msg:DockMargin(10,20,0,0)
					NotifyBlacklisted_Msg:SetHelpText(L"NotifyBlacklisted_Msg_help")
					NotifyBlacklisted_Msg.TextEntry:SetValue(config.NotifyBlacklisted_Msg)
					function NotifyBlacklisted_Msg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("NotifyBlacklisted_Msg")
							net.WriteString(val)
						net.SendToServer()
					end

					local NotifyUnblacklisted = vgui.Create("bVGUI.Switch", settings_tab_content.Content)
					NotifyUnblacklisted:Dock(TOP)
					NotifyUnblacklisted:SetText("NotifyUnblacklisted")
					NotifyUnblacklisted:DockMargin(10,20,0,0)
					NotifyUnblacklisted:SetHelpText(L"NotifyUnblacklisted_help")
					NotifyUnblacklisted:SetChecked(config.NotifyUnblacklisted)
					function NotifyUnblacklisted:OnChange()
						GAS:netStart("jobwhitelist:ChangeSetting:bool")
							net.WriteString("NotifyUnblacklisted")
							net.WriteBool(self:GetChecked())
						net.SendToServer()
					end

					local NotifyUnblacklisted_Msg = vgui.Create("bVGUI.TextEntryContainer", settings_tab_content.Content)
					NotifyUnblacklisted_Msg:Dock(TOP)
					NotifyUnblacklisted_Msg:SetLabel("NotifyUnblacklisted_Msg")
					NotifyUnblacklisted_Msg:DockMargin(10,20,0,0)
					NotifyUnblacklisted_Msg:SetHelpText(L"NotifyUnblacklisted_Msg_help")
					NotifyUnblacklisted_Msg.TextEntry:SetValue(config.NotifyUnblacklisted_Msg)
					function NotifyUnblacklisted_Msg.TextEntry:OnValueChange(val)
						GAS:netStart("jobwhitelist:ChangeSetting:string")
							net.WriteString("NotifyUnblacklisted_Msg")
							net.WriteString(val)
						net.SendToServer()
					end

					local padding = vgui.Create("bVGUI.BlankPanel", settings_tab_content.Content)
					padding:Dock(TOP)
					padding:SetTall(10)
				end)
			end)
			
			local operator_tab_clicked_on = false
			operator_tab:SetFunction(function()
				if (operator_tab_clicked_on) then return end
				operator_tab_clicked_on = true
				settings_tab:OnMouseReleased(MOUSE_LEFT)
			end)

			local factions_content, factions_tab = operator_tab_content.Tabs:AddTab(L"factions", Color(76,76,216))
			factions_content.Tabs = vgui.Create("bVGUI.Tabs", factions_content)
			factions_content.Tabs:Dock(TOP)
			factions_content.Tabs:SetTall(40)

			local factions_settings, factions_settings_tab = factions_content.Tabs:AddTab(L"settings", Color(115,0,255))
			local factions_settings_content
			factions_settings_tab:SetFunction(function()
				if (IsValid(factions_settings_content)) then
					factions_settings_content:Remove()
				end
				factions_settings_content = vgui.Create("bVGUI.LoadingPanel", factions_settings)
				factions_settings_content:Dock(FILL)
				factions_settings_content:SetLoading(true)

				GAS:GetConfig("jobwhitelist_factions", function(config)
					GAS.JobWhitelist.Factions.Config = config
					factions_settings_content:SetLoading(false)

					factions_settings_content.Form = vgui.Create("bVGUI.Form", factions_settings_content)
					factions_settings_content.Form:Dock(FILL)
					factions_settings_content.Form:SetPaddings(15,15)
					factions_settings_content.Form:DockMargin(10,10,10,10)

					factions_settings_content.Form:AddSwitch(L"enable_factions", config.Enabled, "", function(checked)
						config.Enabled = checked
						GAS:netStart("factions:ChangeConfig:bool")
							net.WriteString("Enabled")
							net.WriteBool(checked)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddSwitch(L"factions_ShowOnFirstJoin", config.ShowOnFirstJoin, L"factions_ShowOnFirstJoin_help", function(checked)
						config.ShowOnFirstJoin = checked
						GAS:netStart("factions:ChangeConfig:bool")
							net.WriteString("ShowOnFirstJoin")
							net.WriteBool(checked)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddSwitch(L"factions_ShowOnEveryJoin", config.ShowOnEveryJoin, L"factions_ShowOnEveryJoin_help", function(checked)
						config.ShowOnEveryJoin = checked
						GAS:netStart("factions:ChangeConfig:bool")
							net.WriteString("ShowOnEveryJoin")
							net.WriteBool(checked)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddSwitch(L"factions_ShowOnEverySpawn", config.ShowOnEverySpawn, L"factions_ShowOnEverySpawn_help", function(checked)
						config.ShowOnEverySpawn = checked
						GAS:netStart("factions:ChangeConfig:bool")
							net.WriteString("ShowOnEverySpawn")
							net.WriteBool(checked)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddTextEntry(L"chat_command", config.ChatCommand or "", L"blank_to_disable", function(val)
						if (#val == 0) then
							config.ChatCommand = false
							GAS:netStart("factions:ChangeConfig:bool")
								net.WriteString("ChatCommand")
								net.WriteBool(false)
							net.SendToServer()
						else
							config.ChatCommand = val
							GAS:netStart("factions:ChangeConfig:string")
								net.WriteString("ChatCommand")
								net.WriteString(val)
							net.SendToServer()
						end
					end)
					factions_settings_content.Form:AddTextEntry(L"console_command", config.ConsoleCommand or "", L"blank_to_disable", function(val)
						if (#val == 0) then
							config.ConsoleCommand = false
							GAS:netStart("factions:ChangeConfig:bool")
								net.WriteString("ConsoleCommand")
								net.WriteBool(false)
							net.SendToServer()
						else
							config.ConsoleCommand = val
							GAS:netStart("factions:ChangeConfig:string")
								net.WriteString("ConsoleCommand")
								net.WriteString(val)
							net.SendToServer()
						end
					end)

					factions_settings_content.Form:AddTextEntry(L"factions_HelpText", config.HelpText, L"factions_HelpText_help", function(val)
						config.HelpText = val
						GAS:netStart("factions:ChangeConfig:string")
							net.WriteString("HelpText")
							net.WriteString(val)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddTextEntry(L"factions_OnPopupSound", config.OnPopupSound, L"factions_OnPopupSound_help", function(val)
						config.OnPopupSound = val
						GAS:netStart("factions:ChangeConfig:string")
							net.WriteString("OnPopupSound")
							net.WriteString(val)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddTextEntry(L"factions_OnHoverSound", config.OnHoverSound, L"factions_OnHoverSound_help", function(val)
						config.OnHoverSound = val
						GAS:netStart("factions:ChangeConfig:string")
							net.WriteString("OnHoverSound")
							net.WriteString(val)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddTextEntry(L"factions_OnSelectionSound", config.OnSelectionSound, L"factions_OnSelectionSound_help", function(val)
						config.OnSelectionSound = val
						GAS:netStart("factions:ChangeConfig:string")
							net.WriteString("OnSelectionSound")
							net.WriteString(val)
						net.SendToServer()
					end)

					factions_settings_content.Form:AddTextEntry(L"factions_PermissionDeniedSound", config.PermissionDeniedSound, L"factions_PermissionDeniedSound_help", function(val)
						config.PermissionDeniedSound = val
						GAS:netStart("factions:ChangeConfig:string")
							net.WriteString("PermissionDeniedSound")
							net.WriteString(val)
						net.SendToServer()
					end)
				end)
			end)
			factions_tab:SetFunction(function()
				factions_settings_tab:OnMouseReleased(MOUSE_LEFT)
			end)

			local edit_factions_content, edit_factions_tab = factions_content.Tabs:AddTab(L"edit_factions", Color(255,125,0))
			edit_factions_tab:SetFunction(function()
				if (IsValid(edit_factions_content.Content)) then
					edit_factions_content.Content:Remove()
				end
				edit_factions_content.Content = vgui.Create("bVGUI.BlankPanel", edit_factions_content)
				edit_factions_content.Content:Dock(FILL)

				function edit_factions_content.Content:PaintOver(w,h)
					surface.SetDrawColor(255,255,255,255)
					surface.SetMaterial(bVGUI.MATERIAL_SHADOW)
					surface.DrawTexturedRect(175,0,10,h)
				end

				local content_container, factions_categories, faction_category

				local function populate_faction_content()
					if (IsValid(content_container)) then
						content_container:Remove()
					end

					content_container = vgui.Create("bVGUI.BlankPanel", edit_factions_content.Content)
					content_container:Dock(FILL)
					content_container.Accessors = {}

					local save_faction, delete_faction

					local logo_container = vgui.Create("bVGUI.BlankPanel", content_container)
					logo_container:Dock(TOP)
					logo_container:DockMargin(0,10,0,0)
					logo_container:SetTall(128 + 20)
					function logo_container:Paint(w,h)
						surface.SetDrawColor(0,0,0,200)
						surface.DrawRect((w - (128 + 20)) / 2,0,128 + 20,h)

						if (content_container.URL._Invalid) then
							surface.SetDrawColor(255,0,0,100)
							surface.DrawRect((w - 128) / 2,10,128,h - 20)
						end
					end

					local loading = vgui.Create("bVGUI.LoadingPanel", logo_container)
					loading:Dock(FILL)
					loading:SetLoading(false)

					logo_container.Logo = vgui.Create("DImage", logo_container)
					logo_container.Logo:SetSize(128,128)
					logo_container.Logo:SetMaterial(logo_mat)

					local url_container = vgui.Create("bVGUI.BlankPanel", content_container)
					url_container:Dock(TOP)
					url_container:DockMargin(0,10,0,0)
					url_container:SetTall(25)

					content_container.URL = vgui.Create("bVGUI.TextEntry", url_container)
					content_container.URL:SetPlaceholderText(L"logo_url")
					content_container.URL:SetSize(128 + 20 + 40, 25)
					function content_container.URL:OnLoseFocus()
						self:ResetValidity()
						if (self:GetValue() == "") then
							logo_container.Logo:SetVisible(true)
							logo_container.Logo:SetMaterial(logo_mat)
							return save_faction:DoVerification()
						else
							save_faction:DoVerification()
						end

						logo_container.Logo:SetVisible(false)
						loading:SetLoading(true)

						local crc = util.CRC(os.date("%d%m%Y") .. self:GetValue()) .. ".png"

						http.Fetch(self:GetValue(), function(body, size, headers, code)
							loading:SetLoading(false)
							if (body:find("^.PNG")) then
								file.Write("gas_jobwhitelist_faction_imgs/" .. crc, body)
								logo_container.Logo:SetVisible(true)
								logo_container.Logo:SetMaterial(Material("data/gas_jobwhitelist_faction_imgs/" .. crc))
								self:SetValid(true)
							else
								self:SetInvalid(true)
							end
							save_faction:DoVerification()
						end, function()
							loading:SetLoading(false)
							self:SetInvalid(true)
							save_faction:DoVerification()
						end)
					end

					function logo_container:PerformLayout()
						self.Logo:Center()
					end
					function url_container:PerformLayout()
						content_container.URL:Center()
					end

					save_faction = vgui.Create("bVGUI.Button", content_container)
					save_faction:SetColor(bVGUI.BUTTON_COLOR_GREEN)
					save_faction:SetText(L"save_faction")
					save_faction:SetSize(140,25)
					save_faction:AlignLeft(10)
					save_faction:AlignTop(10)
					save_faction:SetDisabled(true)
					function save_faction:DoClick()
						GAS:PlaySound("success")
						delete_faction:SetDisabled(false)

						GAS:netStart("factions:new")
							net.WriteString(content_container.Accessors.FactionName:GetValue())
							net.WriteString(content_container.Accessors.FactionDescription:GetValue())
							net.WriteString(content_container.Accessors.Logo:GetValue())
							net.WriteBool(content_container.Accessors.ShowIfNotPermitted:GetChecked())
							net.WriteUInt(content_container.Accessors.SetTeam.TeamIndex, 8)

							net.WriteUInt(table.Count(content_container.Accessors.WhitelistedTo), 8)
							for t in pairs(content_container.Accessors.WhitelistedTo) do
								net.WriteUInt(t, 8)
							end

							net.WriteUInt(table.Count(content_container.Accessors.BlacklistedFrom), 8)
							for t in pairs(content_container.Accessors.BlacklistedFrom) do
								net.WriteUInt(t, 8)
							end

							if (content_container.Accessors.DeleteFaction.FactionID ~= nil) then
								net.WriteBool(true)
								net.WriteUInt(content_container.Accessors.DeleteFaction.FactionID, 16)
							else
								net.WriteBool(false)
							end
						net.SendToServer()

						bVGUI.MouseInfoTooltip.Create(L"saved_exclamation")

						GAS:netReceive("factions:new", function()
							if (IsValid(edit_factions_tab)) then
								edit_factions_tab:OnMouseReleased(MOUSE_LEFT)
							end
						end)
					end

					delete_faction = vgui.Create("bVGUI.Button", content_container)
					delete_faction:SetColor(bVGUI.BUTTON_COLOR_RED)
					delete_faction:SetText(L"delete_faction")
					delete_faction:SetSize(140,25)
					delete_faction:AlignLeft(10)
					delete_faction:AlignTop(10 + 25 + 10)
					delete_faction:SetDisabled(true)
					function delete_faction:DoClick()
						GAS:PlaySound("btn_heavy")

						ModuleFrame.CloseFrames = ModuleFrame.CloseFrames or {}
						ModuleFrame.CloseFrames[
							bVGUI.Query(L"delete_faction_confirm", L"confirm_action", L"yes", function()
								GAS:PlaySound("delete")

								content_container:Remove()
								factions_categories:RemoveItem(self.CategoriesItem)

								GAS:netStart("factions:delete")
									net.WriteUInt(self.FactionID, 16)
								net.SendToServer()

								GAS:UncacheConfig("jobwhitelist_factions")
								edit_factions_tab:OnMouseReleased(MOUSE_LEFT)
							end, L"no", function()
								GAS:PlaySound("btn_heavy")
							end)
						] = true
					end

					local form = vgui.Create("bVGUI.Form", content_container)
					form:Dock(FILL)
					form:DockMargin(10,25,10,10)
					form:SetPaddings(15,15)

					local _, FactionName = form:AddTextEntry(L"faction_name", "", L"faction_name_tip", function()
						save_faction:DoVerification()
					end)

					local _, FactionDescription = form:AddLongTextEntry(L"description", "", L"faction_description_tip", function()
						save_faction:DoVerification()
					end)

					local _, ShowIfNotPermitted = form:AddSwitch(L"ShowIfNotPermitted", true, L"ShowIfNotPermitted_help")

					local _, SetTeam
					_, SetTeam = form:AddButton(L"SetTeam", bVGUI.BUTTON_COLOR_BLUE, L"SetTeam_help", function()
						GAS.SelectionPrompts:PromptTeam(function(team_index)
							SetTeam:SetColor(team.GetColor(team_index))
							SetTeam:SetText(team.GetName(team_index))
							SetTeam.TeamIndex = team_index

							save_faction:DoVerification()
						end)
					end)

					local function WhatDoICallThisFunction(tbl)
						local menu = DermaMenu()

						local categories = {}
						for i,c in ipairs(DarkRP.getCategories().jobs) do
							if (GAS:table_IsEmpty(c.members)) then continue end
							table.insert(categories, {members = c.members, name = c.name, color = c.color})
						end
						table.SortByMember(categories, "name", true)
						for i,v in ipairs(categories) do
							local submenu, _submenu = menu:AddSubMenu(v.name)
							bVGUI_DermaMenuOption_ColorIcon(_submenu, v.color)

							local teams = {}
							for i,t in ipairs(v.members) do
								table.insert(teams, {index = t.team, name = t.name})
							end
							table.SortByMember(teams, "name", true)
							for i,v in ipairs(teams) do
								local op = submenu:AddOption(v.name)
								function op:OnMouseReleased(m)
									DButton.OnMouseReleased(self, m)
									if (m ~= MOUSE_LEFT or not self.m_MenuClicking) then return end
									self.m_MenuClicking = false

									if (tbl[v.index]) then
										GAS:PlaySound("delete")
										tbl[v.index] = nil
										op:SetIcon("icon16/cross.png")
									else
										GAS:PlaySound("success")
										tbl[v.index] = true
										op:SetIcon("icon16/tick.png")
									end
								end
								if (tbl[v.index]) then
									op:SetIcon("icon16/tick.png")
								else
									op:SetIcon("icon16/cross.png")
								end
							end
						end

						menu:Open()
					end

					local WhitelistedTo = {}
					local BlacklistedFrom = {}

					form:AddButton(L"WhitelistedTo", bVGUI.BUTTON_COLOR_GREEN, L"WhitelistedTo_help", function()
						WhatDoICallThisFunction(WhitelistedTo)
					end)

					form:AddButton(L"BlacklistedFrom", bVGUI.BUTTON_COLOR_RED, L"BlacklistedFrom_help", function()
						WhatDoICallThisFunction(BlacklistedFrom)
					end)

					content_container.Accessors = {
						FactionName = FactionName,
						FactionDescription = FactionDescription,
						ShowIfNotPermitted = ShowIfNotPermitted,
						SetTeam = SetTeam,
						WhitelistedTo = WhitelistedTo,
						BlacklistedFrom = BlacklistedFrom,
						Logo = content_container.URL,
						DeleteFaction = delete_faction,
						SaveFaction = save_faction
					}

					function save_faction:DoVerification()
						if (SetTeam.TeamIndex ~= nil and #FactionName:GetValue() > 0 and #FactionDescription:GetValue() > 0 and content_container.URL._Valid) then
							self:SetDisabled(false)
						else
							self:SetDisabled(true)
						end
					end
				end

				local left_container = vgui.Create("bVGUI.BlankPanel", edit_factions_content.Content)
				left_container:Dock(LEFT)
				left_container:SetWide(175)

				factions_categories = vgui.Create("bVGUI.Categories", left_container)
				factions_categories:Dock(FILL)
				factions_categories:SetLoading(true)

				faction_category = factions_categories:AddCategory(L"factions", Color(76,76,216))

				local btn_container = vgui.Create("bVGUI.BlankPanel", factions_categories)
				btn_container:Dock(BOTTOM)
				btn_container:SetTall(25 + 10 + 25 + 20)
				btn_container:DockPadding(10,10,10,10)

				local permissions_btn = vgui.Create("bVGUI.Button", btn_container)
				permissions_btn:Dock(TOP)
				permissions_btn:SetColor(bVGUI.BUTTON_COLOR_ORANGE)
				permissions_btn:SetTall(25)
				permissions_btn:DockMargin(0,0,0,10)
				permissions_btn:SetText(L"permissions")
				function permissions_btn:DoClick()
					GAS:PlaySound("flash")
					RunConsoleCommand("openpermissions", "gmodadminsuite_jobwhitelist_factions")
				end

				local new_faction = vgui.Create("bVGUI.Button", btn_container)
				new_faction:Dock(TOP)
				new_faction:SetTall(25)
				new_faction:SetColor(bVGUI.BUTTON_COLOR_BLUE)
				new_faction:SetText(L"new_faction")
				function new_faction:DoClick()
					populate_faction_content()
				end

				GAS:GetConfig("jobwhitelist_factions", function(config)
					GAS.JobWhitelist.Factions.Config = config
					factions_categories:SetLoading(false)
					
					for i, faction in pairs(GAS.JobWhitelist.Factions.Config.Factions) do
						local faction_item
						faction_item = faction_category:AddItem(faction.Name, function()
							populate_faction_content()

							content_container.Accessors.DeleteFaction.FactionID = faction.ID
							content_container.Accessors.DeleteFaction.CategoriesItem = faction_item

							content_container.Accessors.FactionName:SetValue(faction.Name)
							content_container.Accessors.FactionDescription:SetValue(faction.Description)
							content_container.Accessors.ShowIfNotPermitted:SetChecked(faction.ShowIfNotPermitted)

							local job_index = OpenPermissions:GetTeamFromIdentifier(faction.SetTeam)
							if (job_index ~= nil) then
								content_container.Accessors.SetTeam.TeamIndex = job_index
								content_container.Accessors.SetTeam:SetText(team.GetName(job_index))
								content_container.Accessors.SetTeam:SetColor(team.GetColor(job_index))
							end

							content_container.Accessors.Logo:SetValue(faction.Logo)
							content_container.Accessors.Logo:OnLoseFocus()

							for t_id in pairs(faction.WhitelistTo) do
								local t_index = OpenPermissions:GetTeamFromIdentifier(t_id)
								if (t_index ~= nil) then
									content_container.Accessors.WhitelistedTo[t_index] = true
								end
							end
							for t_id in pairs(faction.BlacklistFrom) do
								local t_index = OpenPermissions:GetTeamFromIdentifier(t_id)
								if (t_index ~= nil) then
									content_container.Accessors.BlacklistedFrom[t_index] = true
								end
							end

							content_container.Accessors.DeleteFaction:SetDisabled(false)
							content_container.Accessors.SaveFaction:DoVerification()
						end)
					end
				end)
			end)

			local resets_content = operator_tab_content.Tabs:AddTab(L"resets", Color(255,0,0))

			local buttons_container = vgui.Create("bVGUI.BlankPanel", resets_content)
			buttons_container:SetWide(225)

			function resets_content:PerformLayout()
				buttons_container:SizeToChildren(false,true)
				buttons_container:CenterHorizontal()
				buttons_container:CenterVertical(0.5 - (10 / self:GetTall()))
			end

			local enable_buttons = vgui.Create("bVGUI.Button", buttons_container)
			enable_buttons:Dock(TOP)
			enable_buttons:SetText(L"enable_buttons")
			enable_buttons:SetColor(bVGUI.BUTTON_COLOR_RED)
			enable_buttons:DockMargin(10,0,10,0)

			local reset_config = vgui.Create("bVGUI.Button", buttons_container)
			reset_config:Dock(TOP)
			reset_config:SetText(L"reset_config")
			reset_config:SetColor(bVGUI.BUTTON_COLOR_RED)
			reset_config:DockMargin(10,10,10,0)
			reset_config:SetDisabled(true)
			function reset_config:DoClick()
				GAS:PlaySound("success")
				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")

				GAS:netStart("jobwhitelist:reset_config")
				net.SendToServer()
			end

			local reset_factions_config = vgui.Create("bVGUI.Button", buttons_container)
			reset_factions_config:Dock(TOP)
			reset_factions_config:SetText(L"reset_factions_config")
			reset_factions_config:SetColor(bVGUI.BUTTON_COLOR_RED)
			reset_factions_config:DockMargin(10,10,10,10)
			reset_factions_config:SetDisabled(true)
			function reset_factions_config:DoClick()
				GAS:PlaySound("success")
				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")

				GAS:netStart("jobwhitelist:reset_factions_config")
				net.SendToServer()
			end

			local destroy_whitelist = vgui.Create("bVGUI.Button", buttons_container)
			destroy_whitelist:Dock(TOP)
			destroy_whitelist:SetText(L"destroy_whitelist")
			destroy_whitelist:SetColor(bVGUI.BUTTON_COLOR_RED)
			destroy_whitelist:DockMargin(10,10,10,0)
			destroy_whitelist:SetDisabled(true)
			function destroy_whitelist:DoClick()
				surface.PlaySound("garrysmod/ui_hover.wav")
			end

			local destroy_blacklist = vgui.Create("bVGUI.Button", buttons_container)
			destroy_blacklist:Dock(TOP)
			destroy_blacklist:SetText(L"destroy_blacklist")
			destroy_blacklist:SetColor(bVGUI.BUTTON_COLOR_RED)
			destroy_blacklist:DockMargin(10,10,10,10)
			destroy_blacklist:SetDisabled(true)
			function destroy_blacklist:DoClick()
				surface.PlaySound("garrysmod/ui_hover.wav")
			end

			local destroy_all_data = vgui.Create("bVGUI.Button", buttons_container)
			destroy_all_data:Dock(TOP)
			destroy_all_data:SetText(L"destroy_all_data")
			destroy_all_data:SetColor(bVGUI.BUTTON_COLOR_RED)
			destroy_all_data:SetTooltip({Text = L"destroy_all_data_help"})
			destroy_all_data:DockMargin(10,10,10,0)
			destroy_all_data:SetDisabled(true)
			function destroy_all_data:DoClick()
				GAS:PlaySound("success")
				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")

				GAS:netStart("jobwhitelist:destroy_all_data")
				net.SendToServer()
			end

			local destroy_faction_data = vgui.Create("bVGUI.Button", buttons_container)
			destroy_faction_data:Dock(TOP)
			destroy_faction_data:SetText(L"destroy_faction_data")
			destroy_faction_data:SetColor(bVGUI.BUTTON_COLOR_RED)
			destroy_faction_data:SetTooltip({Text = L"destroy_faction_data_help"})
			destroy_faction_data:DockMargin(10,10,10,0)
			destroy_faction_data:SetDisabled(true)
			function destroy_faction_data:DoClick()
				GAS:PlaySound("success")
				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")

				GAS:netStart("jobwhitelist:destroy_faction_data")
				net.SendToServer()
			end

			local reset_everything = vgui.Create("bVGUI.Button", buttons_container)
			reset_everything:Dock(TOP)
			reset_everything:SetText(L"reset_everything")
			reset_everything:SetColor(bVGUI.BUTTON_COLOR_RED)
			reset_everything:SetTooltip({Text = L"reset_everything_help"})
			reset_everything:DockMargin(10,10,10,0)
			reset_everything:SetDisabled(true)
			function reset_everything:DoClick()
				GAS:PlaySound("success")
				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")

				GAS:netStart("jobwhitelist:reset_everything")
				net.SendToServer()
			end

			function enable_buttons:DoClick()
				if (reset_config:GetDisabled()) then
					GAS:PlaySound("btn_on")
					enable_buttons:SetText(L"disable_buttons")
					enable_buttons:SetColor(bVGUI.BUTTON_COLOR_BLUE)
				else
					GAS:PlaySound("btn_off")
					enable_buttons:SetText(L"enable_buttons")
					enable_buttons:SetColor(bVGUI.BUTTON_COLOR_RED)
				end

				reset_config:SetDisabled(not reset_config:GetDisabled())
				reset_factions_config:SetDisabled(not reset_factions_config:GetDisabled())
				destroy_whitelist:SetDisabled(not destroy_whitelist:GetDisabled())
				destroy_blacklist:SetDisabled(not destroy_blacklist:GetDisabled())
				destroy_faction_data:SetDisabled(not destroy_faction_data:GetDisabled())
				destroy_all_data:SetDisabled(not destroy_all_data:GetDisabled())
				reset_everything:SetDisabled(not reset_everything:GetDisabled())
			end
	end

	jobs_tab_content.Categories:LoadContent()
end)

GAS:netReceive("jobwhitelist:CloseMenu", function()
	if (IsValid(GAS.JobWhitelist.Menu)) then
		GAS.JobWhitelist.Menu:Close()
		GAS:chatPrint("[JobWhitelist] Closed menu due to an operator reset.", GAS_PRINT_COLOR_BAD, GAS_PRINT_TYPE_INFO)
	end
end)

local function notify_listchange(main_color, text, job_index)
	if (text:find("%%job%%")) then
		local job = RPExtraTeams[job_index]
		local job_col = job.color
		local job_name = job.name

		local args = {main_color}
		local split = string.Explode("%job%", text)
		for i,v in ipairs(string.Explode("%job%", text)) do
			table.insert(args, main_color)
			table.insert(args, v)
			if (i ~= #split) then
				table.insert(args, job_col)
				table.insert(args, job_name)
			end
		end

		chat.AddText(unpack(args))
	else
		chat.AddText(main_color, text)
	end
end
GAS:netReceive("jobwhitelist:notifywhitelisted", function()
	local job_index = net.ReadUInt(12)
	notify_listchange(Color(0,200,0), GAS.JobWhitelist.Config.NotifyWhitelisted_Msg, job_index)
end)
GAS:netReceive("jobwhitelist:notifyunwhitelisted", function()
	local job_index = net.ReadUInt(12)
	notify_listchange(Color(200,0,0), GAS.JobWhitelist.Config.NotifyUnwhitelisted_Msg, job_index)
end)
GAS:netReceive("jobwhitelist:notifyblacklisted", function()
	local job_index = net.ReadUInt(12)
	notify_listchange(Color(200,0,0), GAS.JobWhitelist.Config.NotifyBlacklisted_Msg, job_index)
end)
GAS:netReceive("jobwhitelist:notifyunblacklisted", function()
	local job_index = net.ReadUInt(12)
	notify_listchange(Color(0,200,0), GAS.JobWhitelist.Config.NotifyUnblacklisted_Msg, job_index)
end)]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/lang/english.lua",[=[
return {
	Name = "English",
	Flag = "flags16/gb.png",
	Phrases = function() return {

		module_name = "Billy's Whitelist",

		insufficient_permissions_jobwhitelist = "The whitelist/blacklist is not enabled for this job,\nand you have insufficient permissions to enable them.",
		no_data                               = "No data",
		type                                  = "Type",
		value                                 = "Value",
		name                                  = "Name",
		added_by                              = "Added by",
		click_delete_entry_tip                = "Click on an entry to delete it!",
		copied                                = "Copied!",
		delete_entry                          = "Delete Entry",
		add_player                            = "Add Player",
		add_usergroup                         = "Add Usergroup",
		add_lua_function                      = "Add Lua Function",
		lua_function                          = "Lua Function",
		script_page                           = "Script Page",
		wiki                                  = "Wiki",
		jobs                                  = "Jobs",
		whitelist                             = "Whitelist",
		blacklist                             = "Blacklist",
		settings                              = "Settings",
		enable_whitelist                      = "Enable Whitelist",
		enable_blacklist                      = "Enable Blacklist",
		default_whitelisted                   = "Whitelisted to by default",
		default_blacklisted                   = "Blacklisted from by default",
		disable_autoswitch                    = "Disable AutoSwitch for this job",
		players                               = "Players",
		job                                   = "Job",
		usergroup                             = "Usergroup",
		distance                              = "Distance",
		click_for_options_tip                 = "Click for options!",
		refreshing_ellipsis                   = "Refreshing...",
		refreshing_in_1_second                = "Refreshing in 1 second",
		refreshing_in_seconds                 = "Refreshing in %s seconds",
		operator                              = "Operator",
		OperatorsSkipWhitelists_help          = "If this is on, Operators will skip whitelists.",
		OperatorsSkipBlacklists_help          = "If this is on, Operators will skip blacklists.",
		ShowUnjoinableJobs_help               = "If off, players won't see the jobs they're blacklisted from/not whitelisted to in the F4 menu.\nIf on, players will see the default state of the F4 menu.",
		ContextMenu_help                      = "If on, then players can interact with bWhitelist through the context menu (recommended)\nIf off, then this feature is disabled.",
		off                                   = "Off",
		FunctionMenuKey_help                  = "Allows you to assign a function key to the bWhitelist menu (F1/F2/F3/F4)",
		AutoSwitch_help                       = "If on, when a player is whitelisted to a job, they will be automatically switched to it. (Only works with SteamIDs)",
		SwitchJobOnUnwhitelist_help           = "If on, when a player is unwhitelisted from their job, they'll be switched back to the default team. (Only works with SteamIDs)",
		SwitchJobOnBlacklist_help             = "If on, when a player is blacklisted from their job, they'll be switched back to the default team. (Only works with SteamIDs)",
		NotWhitelistedMsg_help                = "This is the message the player will see in the bottom right corner when they try to join a job they are not whitelisted to.",
		BlacklistedMsg_help                   = "This is the message the player will see in the bottom right corner when they try to join a job they are blacklisted from.",
		NotifyWhitelisted_help                = "Turn on to notify players when they have been whitelisted to a job. (Only works with SteamIDs)",
		NotifyWhitelisted_Msg_help            = "This is the message the player will see in chat when they are notified of being whitelisted to a job.",
		NotifyUnwhitelisted_help              = "Turn on to notify players when they have been unwhitelisted from a job. (Only works with SteamIDs)",
		NotifyUnwhitelisted_Msg_help          = "This is the message the player will see in chat when they are notified of being unwhitelisted from a job.",
		NotifyBlacklisted_help                = "Turn on to notify players when they have been blacklisted from a job. (Only works with SteamIDs)",
		NotifyBlacklisted_Msg_help            = "This is the message the player will see in chat when they are notified of being blacklisted from a job.",
		NotifyUnblacklisted_help              = "Turn on to notify players when they have been unblacklisted from a job. (Only works with SteamIDs)",
		NotifyUnblacklisted_Msg_help          = "This is the message the player will see in chat when they are notified of being unblacklisted from a job.",
		permissions                           = "Permissions",
		modify_whitelist                      = "Modify Whitelist",
		modify_blacklist                      = "Modify Blacklist",
		enable_disable_whitelist              = "Enable/Disable Whitelist",
		enable_disable_blacklist              = "Enable/Disable Blacklist",
		job_category                          = "Job Category",
		steamid                               = "SteamID",
		all_jobs                              = "ALL JOBS",
		save                                  = "Save",
		all_jobs_in_category                  = "All jobs in category",
		job_categories                        = "Job Categories",
		usergroups                            = "Usergroups",
		steamids                              = "SteamIDs",
		lua_functions                         = "Lua Functions",
		usergroup_ellipsis                    = "Usergroup...",
		steamid_ellipsis                      = "SteamID...",
		enter_steamid_ellipsis                = "Enter SteamID...",
		resets                                = "Resets",
		enable_buttons                        = "Enable Buttons",
		reset_config                          = "Reset Config",
		done_exclamation                      = "Done!",
		reset_permissions_config              = "Reset Permissions Config",
		disable_all_whitelists                = "Disable All Whitelists",
		disable_all_blacklists                = "Disable All Blacklists",
		destroy_whitelist                     = "Destroy Whitelist Data...",
		destroy_blacklist                     = "Destroy Blacklist Data...",
		destroy_all_data                      = "Destroy All Data",
		destroy_all_data_help                 = "Destroys all whitelist and blacklist data, disables all whitelists and blacklists but does NOT reset your configuration.",
		reset_everything                      = "Reset Everything",
		reset_everything_help                 = "Destroys all whitelist and blacklist data, disables all whitelists and blacklists and resets your configuration.",
		disable_buttons                       = "Disable Buttons",
		open_menu                             = "Open Menu",
		add_to_whitelist                      = "Add to Whitelist",
		loading_ellipsis                      = "Loading...",
		no_whitelists_available               = "No whitelists available!",
		add_to_blacklist                      = "Add to Blacklist",
		no_blacklists_available               = "No blacklists available!",
		click_to_focus                        = "Click to focus",
		right_click_to_focus                  = "Right click to focus",
		copy_steamid                          = "Copy SteamID",
		copy_steamid64                        = "Copy SteamID64",
		copy                                  = "Copy",
		default_team_error                    = "You cannot whitelist/blacklist this job because it is the default job.",
		saved_exclamation                     = "Saved!",
		whitelisted                           = "Whitelisted",
		blacklisted                           = "Blacklisted",
		choose_faction                        = "Choose a faction",
		faction_not_permitted                 = "(You are not permitted to join this faction)",
		factions                              = "Factions",
		new_faction                           = "New Faction",
		destroy_faction_data                  = "Destroy Faction Data",
		destroy_faction_data_help             = "Destroys all faction data (e.g. what factions players have chosen)",
		reset_factions_config                 = "Reset Factions Config",
		logo_url                              = "Logo URL... (PNG)",
		faction_name                          = "Faction Name",
		faction_name_tip                      = "The name of this faction",
		description                           = "Description",
		faction_description_tip               = "Players will see the description after hovering over the faction",
		ShowIfNotPermitted                    = "Show even if not permitted",
		ShowIfNotPermitted_help               = "If the player is not permitted to join the faction, should it be shown?",
		SetTeam                               = "Job to set player to",
		SetTeam_help                          = "What job should the player be set to after choosing the faction?",
		WhitelistedTo                         = "Whitelist to",
		WhitelistedTo_help                    = "What jobs should the player be whitelisted to as this faction?",
		BlacklistedFrom                       = "Blacklist from",
		BlacklistedFrom_help                  = "What jobs should the player be blacklisted from as this faction?",
		delete_faction_confirm                = "Are you sure you want to delete this faction?",
		confirm_action                        = "Confirm Action",
		yes                                   = "Yes",
		no                                    = "No",
		save_faction                          = "Save Faction",
		delete_faction                        = "Delete Faction",
		factions_ShowOnFirstJoin              = "Show on first join",
		factions_ShowOnFirstJoin_help         = "Show the factions selector when a player first joins?",
		factions_ShowOnEveryJoin              = "Show on every join",
		factions_ShowOnEveryJoin_help         = "Show the factions selector whenever a player joins?",
		factions_ShowOnEverySpawn             = "Show on every spawn",
		factions_ShowOnEverySpawn_help        = "Show the factions selector whenever a player spawns?",
		factions_HelpText                     = "Help Tip",
		factions_HelpText_help                = "Text to display when no factions are being hovered over",
		factions_OnPopupSound                 = "Popup Sound",
		factions_OnPopupSound_help            = "Sound to play when the factions selector is opened",
		factions_OnHoverSound                 = "Hover Sound",
		factions_OnHoverSound_help            = "Sound to play when a faction is hovered over",
		factions_OnSelectionSound             = "Selection Sound",
		factions_OnSelectionSound_help        = "Sound to play when a faction is selected",
		factions_PermissionDeniedSound        = "Permission Denied Sound",
		factions_PermissionDeniedSound_help   = "Sound to play when a forbidden faction is selected",
		enable_factions                       = "Enable Factions",
		edit_factions                         = "Edit Factions",
		chat_command                          = "Chat Command",
		console_command                       = "Console Command",
		blank_to_disable                      = "Set to blank to disable",
		add_to_all_whitelists                 = "ADD to all whitelists",
		add_to_all_blacklists                 = "ADD to all blacklists",
		remove_from_all_whitelists            = "REMOVE from all whitelists",
		remove_from_all_blacklists            = "REMOVE from all blacklists",
		bulk_actions                          = "Bulk actions",
		add                                   = "Add",
		remove                                = "Remove",
		remove_player                         = "Remove Player",
		remove_usergroup                      = "Remove Usergroup",
		remove_lua_function                   = "Remove Lua Function",
		convert_old_data                      = "Convert old bWhitelist data",
		offline                               = "Offline",
		no_permission_action                  = "You do not have permission to do this!",
		clear_whitelist                       = "Clear Whitelist",
		clear_whitelist_confirm               = "Are you sure you want to clear this whitelist?",
		clear_blacklist                       = "Clear Blacklist",
		clear_blacklist_confirm               = "Are you sure you want to clear this blacklist?",
		enable_all_whitelists                 = "Enable All Whitelists",
		enable_all_blacklists                 = "Enable All Blacklists",
		spawn_as_job                          = "Spawn as job",
		spawn_as_job_tip                      = "The jobs nearer the bottom of your DarkRP jobs.lua file will be prioritized",

} end }]=])

