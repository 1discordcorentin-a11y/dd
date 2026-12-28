-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/cl_hooks.lua
local tCommands = {
	["!staff"] = {
		canExecute = function(pPlayer)
			return Aeris:IsStaff(pPlayer)
		end,
		doExecute = function()
			Aeris.Admin:ToggleDuty()
		end,
	},
	["!ticket"] = {
		acceptsArgs = true,
		canExecute = function(pPlayer)
			return true
		end,
		doExecute = function(pPlayer, sArgs)
			Aeris.Admin:OpenTicketMenu(sArgs)
		end,
	}
}

local function RunChatCommand(pPlayer, sText)
	local sName, sArgs = sText:match("^(%S+)%s*(.*)$")
	local tCommand = sName and tCommands[sName:lower()]
	if not tCommand or not tCommand.canExecute(pPlayer) then return false end
	if sArgs ~= "" and not tCommand.acceptsArgs then return false end

	tCommand.doExecute(pPlayer, sArgs)

	return true
end

hook.Add("OnPlayerChat","Aeris.Admin:OnPlayerChat",function(pPlayer, sText)
	if pPlayer != LocalPlayer() then return end

	if RunChatCommand(pPlayer, sText) then return true end
end)

hook.Add("Aeris:Chatbox:PreSend", "aeris/admin/run-chat-command", function(sText)
	if RunChatCommand(LocalPlayer(), sText) then return true end
end)

concommand.Add("aeris_ticket", function()
	Aeris.Admin:OpenTicketMenu()
end)
