-- oink.industries
-- lua source: addons/[core][misc]_player-replacement/lua/autorun/client/cl_player_replacement.lua
---@type { [string]: { SteamId64?: string, Nick: string }|false }
PlayerReplacements = {}

net.Receive("player_replacement", function()
	local replaceWho = net.ReadUInt64()
	local hasReplace = net.ReadBool()

	if not hasReplace then
		PlayerReplacements[replaceWho] = false

		return hook.Run("PlayerReplacementResponse", replaceWho, nil, nil)
	end

	local replaceWith = net.ReadBool() and net.ReadUInt64() or nil
	local replaceNick = net.ReadBool() and net.ReadString() or nil

	local function save()
		assert(type(replaceNick) == "string")

		PlayerReplacements[replaceWho] = { SteamId64 = replaceWith, Nick = replaceNick }

		hook.Run("PlayerReplacementResponse", replaceWho, replaceWith, replaceNick)
	end

	if replaceNick then
		save()
	elseif replaceWith then
		steamworks.RequestPlayerInfo(replaceWith, function(name)
			replaceNick = name

			save()
		end)
	else
		save()
	end
end)

---@param requestSid64 string
---@param callback? fun(replacement: { SteamId64?: string, Nick: string }?)
function RequestPlayerReplacement(requestSid64, callback)
	if PlayerReplacements[requestSid64] ~= nil then
		local replacement = PlayerReplacements[requestSid64]

		if callback then
			if replacement == false then
				callback(nil)
			else
				callback(replacement)
			end
		end

		return
	end

	PlayerReplacements[requestSid64] = false

	net.Start("player_replacement")
	net.WriteUInt64(requestSid64)
	net.SendToServer()

	if not callback then
		return
	end

	local id = tostring(os.clock())

	hook.Add("PlayerReplacementResponse", id, function(targetSid64, replaceWith, replaceNick)
		if targetSid64 ~= requestSid64 then
			return
		end

		hook.Remove("PlayerReplacementResponse", id)

		if replaceWith and replaceNick then
			callback({ SteamId64 = replaceWith, Nick = replaceNick })
		else
			callback(nil)
		end
	end)
end

---@param requestSid64 string
---@return { SteamId64?: string, Nick: string }|"wait"|nil
function RequestPlayerReplacementNow(requestSid64)
	if PlayerReplacements[requestSid64] ~= nil then
		local replacement = PlayerReplacements[requestSid64]

		if replacement == false then
			return nil
		else
			return replacement
		end
	end

	RequestPlayerReplacement(requestSid64)

	return "wait"
end

--
-- detours
--

-- AvatarImage:SetSteamID
-- AvatarImage:SetPlayer
timer.Simple(0, function()
	---@class (partial) Panel
	local PANEL = FindMetaTable("Panel")

	PANEL.__PR_oldSetPlayer = PANEL.__PR_oldSetPlayer or PANEL.SetPlayer
	PANEL.__PR_oldSetSteamID = PANEL.__PR_oldSetSteamID or PANEL.SetSteamID

	function PANEL:SetSteamID(sid64, size)
		self:__PR_oldSetSteamID(sid64, size)

		RequestPlayerReplacement(sid64, function(replacement)
			if IsValid(self) and replacement and replacement.SteamId64 then
				self:__PR_oldSetSteamID(replacement.SteamId64, size)
			end
		end)
	end

	function PANEL:SetPlayer(ply, size)
		if IsValid(ply) then
			self:SetSteamID(ply:SteamID64(), size)
		else
			self:SetSteamID(nil, size)
		end
	end
end)

-- Player:Nick
-- Player:GetName
-- Player:Name
-- Player:SteamID
-- Player:SteamID64
-- Player:ShowProfile
do
	---@class (partial) Player
	local PLAYER = FindMetaTable("Player")

	PLAYER.__PR_oldNick = PLAYER.__PR_oldNick or PLAYER.Nick

	function PLAYER:Nick()
		local replacement = RequestPlayerReplacementNow(self:__PR_oldSteamID64())

		if not replacement or replacement == "wait" then
			return self:__PR_oldNick()
		end

		return replacement.Nick
	end

	PLAYER.GetName = PLAYER.Nick
	PLAYER.Name = PLAYER.Nick

	PLAYER.__PR_oldSteamID64 = PLAYER.__PR_oldSteamID64 or PLAYER.SteamID64

	function PLAYER:SteamID64()
		local replacement = RequestPlayerReplacementNow(self:__PR_oldSteamID64())

		if not replacement or replacement == "wait" then
			return self:__PR_oldSteamID64()
		end

		if replacement.SteamId64 then
			return replacement.SteamId64
		end

		return self:__PR_oldSteamID64()
	end

	function PLAYER:SteamID()
		return util.SteamIDFrom64(self:SteamID64())
	end

	PLAYER.__PR_oldShowProfile = PLAYER.__PR_oldShowProfile or PLAYER.ShowProfile

	function PLAYER:ShowProfile()
		RequestPlayerReplacement(self:__PR_oldSteamID64(), function(replacement)
			if replacement then
				gui.OpenURL("https://steamcommunity.com/profiles/" .. replacement.SteamId64)
			elseif IsValid(self) then
				self:__PR_oldShowProfile()
			end
		end)
	end
end

local function reload()
	PlayerReplacements = {}

	-- restart scoreboard
	if IsValid(g_Scoreboard) then
		g_Scoreboard:Remove()
	end
end

concommand.Add("__player_replacement_reload", reload)

if GAMEMODE then
	reload()
end

