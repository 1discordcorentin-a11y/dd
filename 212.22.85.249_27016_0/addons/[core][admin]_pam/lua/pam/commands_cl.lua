-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/commands_cl.lua
---@param conCmdName string
---@param argStr string
local function autoComplete(conCmdName, argStr)
	local inArgs = argStr:Trim():Split(" ")
	local wantedCmd = table.remove(inArgs, 1)

	argStr = table.concat(inArgs, " ")

	---@type { name: string, args: string }[]
	local allCmds = {}

	for _, cmd in pairs(PAM.syncedCommands) do
		---@cast cmd PAM.SyncedCommand

		local args = {}

		for i, wrap in ipairs(cmd.args) do
			---@cast wrap PAM.AnyWrappedArgument

			args[i] = "<" .. wrap.arg.name .. ">"
		end

		local argsStr = table.concat(args, " ")

		table.insert(allCmds, { name = cmd.name, args = argsStr })

		for _, alias in ipairs(cmd.aliases) do
			table.insert(allCmds, { name = alias, args = argsStr })
		end
	end

	for i = #allCmds, 1, -1 do
		if not allCmds[i].name:lower():find(wantedCmd:lower()) then
			table.remove(allCmds, i)
		end
	end

	local complete = {}

	for i, matchedSubCmd in ipairs(allCmds) do
		complete[i] = conCmdName .. " " .. matchedSubCmd.name .. " " .. matchedSubCmd.args
	end

	return complete
end

concommand.Add("pam", function(ply, _, _, argStr)
	ply:ConCommand("pam_sv " .. argStr)
end, autoComplete)

