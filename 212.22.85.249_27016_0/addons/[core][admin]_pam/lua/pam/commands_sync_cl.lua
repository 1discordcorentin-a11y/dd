-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/commands_sync_cl.lua
---@class PAM.SyncedCommand
---@field name string
---@field aliases string[]
---@field args PAM.AnyWrappedArgument[]

---@type { [string]?: PAM.SyncedCommand }
PAM.syncedCommands = PAM.syncedCommands or {}

---@diagnostic disable-next-line: unused
function PAM:requestCommandsSync()
	net.Start("pam_commands_sync")
	net.SendToServer()
end

---@return PAM.AnyWrappedArgument
function PAM:readWrappedArgument()
	local developer = cvars.Bool("developer")

	local id = net.ReadUInt(8) --[[@as integer]]
	local arg = assert(self.args.fromIndex[id], "did you forget to call PAM:buildArgsIndices()?") --[[@as PAM.Argument<any, any>]]

	if developer then
		print("start reading wrapped argument", id, arg.name, "...")
	end

	local wrap = { arg = arg }

	local hasOpts = net.ReadBool()

	if hasOpts then
		---@type PAM.ArgumentOpts<any>
		local opts = {}

		if net.ReadBool() then
			opts.optional = true
		end

		if opts.optional then
			opts.default = net.ReadType()
		end

		if net.ReadBool() then
			opts.desc = net.ReadString()
		end

		if wrap.arg.netReadOpts then
			table.Merge(opts, wrap.arg.netReadOpts())
		end

		if developer then
			PrintTable({ opts = opts })
		end

		wrap.opts = opts
	end

	if developer then
		print("read wrapped argument", id, arg.name)
	end

	return wrap
end

---@param name? string
---@param aliases? string[]
---@return PAM.SyncedCommand
function PAM:readCommand(name, aliases)
	name = name or net.ReadString()

	local developer = cvars.Bool("developer")

	if developer then
		print("start reading command", name, "...")
	end

	if not aliases then
		aliases = {}

		for i = 1, net.ReadUInt(8) do
			aliases[i] = net.ReadString()
		end
	end

	---@type PAM.AnyWrappedArgument[]
	local args = {}

	for i = 1, net.ReadUInt(8) do
		args[i] = self:readWrappedArgument()
	end

	if developer then
		print("read command", name)
		PrintTable({ aliases = aliases, args = args })
	end

	return { name = name, aliases = aliases, args = args }
end

net.Receive("pam_commands_sync", function()
	local fullSync = net.ReadBool()

	if fullSync then
		PAM.syncedCommands = {}
	end

	local cnt = net.ReadUInt(32)

	---@type { name: string, aliases: string[] }[]
	local commandNameList

	local commandNameListCompressed = net.ReadBool()

	if commandNameListCompressed then
		commandNameList = {}

		local commandNameListCompressedDataLen = net.ReadUInt(16)
		local commandNameListCompressedData = net.ReadData(commandNameListCompressedDataLen)
		local commandNameListData = util.Decompress(commandNameListCompressedData)

		assert(commandNameListData, "failed to decompress command name list")

		local list = string.Split(commandNameListData, "\0")

		if #list ~= cnt then
			error("got corrupted comand name list. expected " .. cnt .. " args, but got " .. #list)
		end

		for i, cmdName in ipairs(list) do
			local aliasesEncodePos = string.find(cmdName, "\1", 1, true)
			local aliases

			if aliasesEncodePos then
				aliases = string.Split(string.sub(cmdName, aliasesEncodePos + 1), "\1")
				cmdName = string.sub(cmdName, 1, aliasesEncodePos - 1)
			end

			commandNameList[i] = { name = cmdName, aliases = aliases or {} }
		end
	end

	for i = 1, cnt do
		local cmd

		if commandNameList then
			cmd = PAM:readCommand(
				commandNameList
					[i]--[[@cast -?]]
					.name,
				commandNameList
					[i]--[[@cast -?]]
					.aliases
			)
		else
			cmd = PAM:readCommand()
		end

		PAM.syncedCommands[cmd.name] = cmd
	end

	hook.Run("PAM_CommandsSynced", fullSync, cnt)
end)

hook.Add("InitPostEntity", "PAM_SyncCommands", function()
	PAM:requestCommandsSync()
end)

