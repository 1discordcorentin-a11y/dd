-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/commands_execute_cl.lua
PAM.freeCommandRequestId = PAM.freeCommandRequestId or 0

---@type { [integer]?: fun(err?: PAM.TryExecuteCommandError) }
PAM.commandRequestCallbacks = PAM.commandRequestCallbacks or {}

---@param cmdName string
---@param args any[]
---@param callback? fun(err?: PAM.TryExecuteCommandError)
---@return "too_many_args"|"not_enough_args"|nil error
function PAM:tryRequestCommandExecute(cmdName, args, callback)
	local cmd = assert(self.syncedCommands[cmdName], "command " .. cmdName .. " is invalid!")

	if #args > #cmd.args then
		return "too_many_args"
	end

	local reqId = PAM.freeCommandRequestId

	if
		reqId == 4294967295 --[[MAX_UINT]]
	then
		PAM.freeCommandRequestId = 0
	else
		PAM.freeCommandRequestId = reqId + 1
	end

	if callback then
		PAM.commandRequestCallbacks[reqId] = callback
	end

	net.Start("pam_execute_cmd")
	net.WriteUInt(reqId, 32)
	net.WriteString(cmdName)
	net.WriteUInt(#args, 8)

	for i, wrap in ipairs(cmd.args) do
		---@cast wrap PAM.AnyWrappedArgument

		local argValue = args[i]

		if argValue == nil then
			if not wrap.opts or not wrap.opts.optional then
				net.Abort()

				if cvars.Bool("developer") then
					print(
						"warn: cannot request comand execution because not enough arguments. argument at",
						i,
						"in command",
						cmdName,
						"aka",
						wrap.arg.name,
						"is required!"
					)
				end

				return "not_enough_args"
			end

			break
		end

		wrap.arg.netWrite(argValue, wrap.opts)
	end

	net.SendToServer()

	if cvars.Bool("developer") then
		print("sent command", cmdName, "execute request. request id is", reqId)
	end
end

---@param cmdName string
---@param args any[]
---@param callback? fun(err?: PAM.TryExecuteCommandError): true?
function PAM:requestCommandExecute(cmdName, args, callback)
	if not self.syncedCommands[cmdName] then
		error("unknown command " .. cmdName)
	end

	local prepareErr = PAM:tryRequestCommandExecute(cmdName, args, function(svErr)
		if callback and callback(svErr) then
			return
		end

		if not svErr then
			return
		end

		ErrorNoHaltWithStack("command execution " .. cmdName .. " failed: " .. svErr.err)
	end)

	if prepareErr == "not_enough_args" then
		error("not enough arguments to execute " .. cmdName .. " command")
	elseif prepareErr == "too_many_args" then
		error("too many arguments to execute " .. cmdName .. " command")
	end
end

net.Receive("pam_execute_cmd", function()
	local reqId = net.ReadUInt(32) --[[@as integer]]
	local callback = PAM.commandRequestCallbacks[reqId]

	if cvars.Bool("developer") then
		print("got execute command ack. request is", reqId)
	end

	if callback then
		PAM.commandRequestCallbacks[reqId] = nil

		local ok = net.ReadBool()
		local err = not ok and PAM:netReadExecError() or nil

		if cvars.Bool("developer") then
			PrintTable({ reqId = reqId, ok = ok, err = err })
		end

		callback(err)
	end
end)

