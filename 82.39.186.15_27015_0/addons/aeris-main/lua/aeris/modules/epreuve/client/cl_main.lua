-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/epreuve/client/cl_main.lua
local tConfig = Aeris.Epreuve.Config

local PANEL = FindMetaTable("Panel")
local MODULE_PATTERN = "aeris/modules/([^/]+)/"

function Aeris.Epreuve.AreMenusBlocked()
	local pLocal = LocalPlayer()

	return Aeris.Epreuve.IsInTrial(pLocal) and not Aeris.Bosses:IsPlayerInDungeon(pLocal)
end

local function isBlockedCaller()
	local tInfo = debug.getinfo(3, "S")
	local sModule = tInfo and string.match(tInfo.source, MODULE_PATTERN)
	if not sModule then return false end

	if tConfig.AllowedPopupModules[sModule] then return false end

	return not (tConfig.DungeonPopupModules[sModule] and Aeris.Bosses:IsPlayerInDungeon(LocalPlayer()))
end

local fnMakePopup = PANEL.AerisEpreuveMakePopup or PANEL.MakePopup
PANEL.AerisEpreuveMakePopup = fnMakePopup

function PANEL:MakePopup(...)
	if Aeris.Epreuve.IsInTrial(LocalPlayer()) and isBlockedCaller() then
		self:SetVisible(false)
		self:Remove()

		return
	end

	return fnMakePopup(self, ...)
end

local function muteChatbox()
	local tChatbox = Aeris.Chatbox
	if not tChatbox or not tChatbox.AddMessage then return end

	local fnAddMessage = tChatbox.AerisEpreuveAddMessage or tChatbox.AddMessage
	tChatbox.AerisEpreuveAddMessage = fnAddMessage

	function tChatbox:AddMessage(...)
		if Aeris.Epreuve.AreMenusBlocked() then return end

		return fnAddMessage(self, ...)
	end
end

muteChatbox()

local tStashed = {}
local sLastZone

hook.Add("Think", "aeris/epreuve/toggle-menu-hooks", function()
	local sZone = Aeris.Epreuve.GetZone(LocalPlayer())
	if sZone == sLastZone then return end

	sLastZone = sZone

	local bDungeon = Aeris.Bosses:IsDungeonZone(sZone)

	for _, tHook in ipairs(tConfig.RemovedHooks) do
		local sKey = tHook[1] .. "/" .. tHook[2]

		if sZone and not (bDungeon and tHook.dungeon) then
			local fn = (hook.GetTable()[tHook[1]] or {})[tHook[2]]
			if fn then
				tStashed[sKey] = fn
				hook.Remove(tHook[1], tHook[2])
			end
		elseif tStashed[sKey] then
			hook.Add(tHook[1], tHook[2], tStashed[sKey])
			tStashed[sKey] = nil
		end
	end

	if sZone and IsValid(Aeris.vMainFrame) then Aeris.vMainFrame:Remove() end
end)

hook.Add("ScoreboardShow", "aeris/epreuve/block-scoreboard", function()
	if Aeris.Epreuve.AreMenusBlocked() then return true end
end)

hook.Add("SpawnMenuOpen", "aeris/epreuve/block-spawnmenu", function()
	if Aeris.Epreuve.IsInTrial(LocalPlayer()) then return false end
end)

hook.Add("ContextMenuOpen", "aeris/epreuve/block-contextmenu", function()
	if Aeris.Epreuve.IsInTrial(LocalPlayer()) then return false end
end)

