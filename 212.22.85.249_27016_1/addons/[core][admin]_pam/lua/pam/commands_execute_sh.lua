-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/commands_execute_sh.lua
PAM.EXEC_ERROR_INVALID_CMD = 0
PAM.EXEC_ERROR_ARGS_EXPECTED = 1
PAM.EXEC_ERROR_NOT_ENOUGH_ARGS = 2
PAM.EXEC_ERROR_UNEXPECTED_EOB = 3
PAM.EXEC_ERROR_TOO_MUCH_ARGS = 4
PAM.EXEC_ERROR_NO_PERMISSION = 5
PAM.EXEC_ERROR_NO_ARGS_EXPECTED = 6
PAM.EXEC_ERROR_DISALLOWED = 7
PAM.EXEC_ERROR_CANT_TARGET = 8
PAM.EXEC_ERROR_INVALID_ARG = 9
PAM.EXEC_ERROR_IN_COOLDOWN = 10

PAM.EXEC_ERROR__BITS = 8

---@alias PAM.ExecErrorStr
---| "invalid_cmd"
---| "args_expected"
---| "not_enough_args"
---| "unexpected_eob"
---| "too_much_args"
---| "no_permission"
---| "no_args_expected"
---| "disallowed"
---| "cant_target"
---| "invalid_arg"
---| "in_cooldown"

---@type { [PAM.ExecErrorStr]: integer }
PAM.TO_EXEC_ERROR = {
	["invalid_cmd"] = PAM.EXEC_ERROR_INVALID_CMD,
	["args_expected"] = PAM.EXEC_ERROR_ARGS_EXPECTED,
	["not_enough_args"] = PAM.EXEC_ERROR_NOT_ENOUGH_ARGS,
	["unexpected_eob"] = PAM.EXEC_ERROR_UNEXPECTED_EOB,
	["too_much_args"] = PAM.EXEC_ERROR_TOO_MUCH_ARGS,
	["no_permission"] = PAM.EXEC_ERROR_NO_PERMISSION,
	["no_args_expected"] = PAM.EXEC_ERROR_NO_ARGS_EXPECTED,
	["disallowed"] = PAM.EXEC_ERROR_DISALLOWED,
	["cant_target"] = PAM.EXEC_ERROR_CANT_TARGET,
	["invalid_arg"] = PAM.EXEC_ERROR_INVALID_ARG,
	["in_cooldown"] = PAM.EXEC_ERROR_IN_COOLDOWN,
}

---@type { [integer]: PAM.ExecErrorStr }
PAM.FROM_EXEC_ERROR = {
	[PAM.EXEC_ERROR_INVALID_CMD] = "invalid_cmd",
	[PAM.EXEC_ERROR_ARGS_EXPECTED] = "args_expected",
	[PAM.EXEC_ERROR_NOT_ENOUGH_ARGS] = "not_enough_args",
	[PAM.EXEC_ERROR_UNEXPECTED_EOB] = "unexpected_eob",
	[PAM.EXEC_ERROR_TOO_MUCH_ARGS] = "too_much_args",
	[PAM.EXEC_ERROR_NO_PERMISSION] = "no_permission",
	[PAM.EXEC_ERROR_NO_ARGS_EXPECTED] = "no_args_expected",
	[PAM.EXEC_ERROR_DISALLOWED] = "disallowed",
	[PAM.EXEC_ERROR_CANT_TARGET] = "cant_target",
	[PAM.EXEC_ERROR_INVALID_ARG] = "invalid_arg",
	[PAM.EXEC_ERROR_IN_COOLDOWN] = "in_cooldown",
}

---@alias PAM.TryExecuteCommandError
---| { err: "invalid_cmd"|"no_permission"|"console_cant_exec"|"no_args_expected"|"disallowed"|"unexpected_eob"|"too_much_args"|"args_expected" }
---| { err: "not_enough_args"|"invalid_arg", arg: integer }
---| { err: "cant_target", what: any }
---| { err: "in_cooldown", endTime: number }

---@param err PAM.TryExecuteCommandError
function PAM:netWriteExecError(err)
	net.WriteUInt(self.TO_EXEC_ERROR[err.err], self.EXEC_ERROR__BITS)

	if err.err == "not_enough_args" or err.err == "invalid_arg" then
		net.WriteUInt(err.arg --[[@cast -?]], 8)
	elseif err.err == "cant_target" then
		net.WriteType(err.what)
	elseif err.err == "in_cooldown" then
		net.WriteDouble(err.endTime --[[@cast -?]])
	end
end

---@return PAM.TryExecuteCommandError
function PAM:netReadExecError()
	local errNum = net.ReadUInt(self.EXEC_ERROR__BITS) --[[@as integer]]
	local err = self.FROM_EXEC_ERROR[errNum]

	if not err then
		error("failed to convert " .. errNum .. " to exec error string")
	end

	if err == "not_enough_args" or err == "invalid_arg" then
		return {
			err = err,
			arg = net.ReadUInt(8) --[[@as integer]],
		}
	elseif err == "cant_target" then
		return { err = err, what = net.ReadType() }
	elseif err == "in_cooldown" then
		return { err = err, endTime = net.ReadDouble() }
	else
		return { err = err }
	end
end

