-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args_sh.lua
PAM.args = PAM.args or {}

PAM.arg = PAM.arg or {}

---@type { [string]?: PAM.Argument<any, any> }
PAM.args.list = PAM.args.list or {}

PAM.args.impl = PAM.args.impl or {}

---@class PAM.ArgumentOpts<T>
---@field optional? true
---@field default? T
---@field desc? string

---@class PAM.ParsedArg<T>
---@field value T
---@field nextStr string

---@alias PAM.ParsedArgResult<T> PAM.ParsedArg<T>|string

---@alias PAM.ArgumentParser<T, Opts: PAM.ArgumentOpts<T>> fun(opts?: Opts, inStr: string, caller: Player?, cmdName: string): PAM.ParsedArgResult<T>

---@alias PAM.ArgumentCanTarget<T, Opts: PAM.ArgumentOpts<T>> fun(opts?: Opts, caller: Player?, target: T, cmdName: string): boolean

---@class PAM.Argument<T, Opts: PAM.ArgumentOpts<T>>
---@field id string?
---@field name string
---@field parse PAM.ArgumentParser<T, Opts>
---@field requireOpts? boolean
---@field netReadOpts? fun(): Opts
---@field netWriteOpts? fun(opts: Opts)
---@field netRead fun(opts?: Opts): T
---@field netWrite fun(value: T, opts?: Opts)
---@field isValid fun(value: any, opts?: Opts): boolean
---@field canTarget? PAM.ArgumentCanTarget<T, Opts>
---@field map? fun(value: T, opts?: Opts): T
---@field usage? fun(opts?: Opts): string
---@field wrapCheck? fun(opts?: Opts): string?

---@type { [PAM.AnyArgument]?: integer }
PAM.args.toIndex = PAM.args.toIndex or {}

---@type { [integer]?: PAM.AnyArgument }
PAM.args.fromIndex = PAM.args.fromIndex or {}

---@class PAM.WrappedArgument<T, Opts: PAM.ArgumentOpts<T>>
---@field opts? Opts
---@field arg PAM.Argument<T, Opts>

---@alias PAM.AnyArgument PAM.Argument<any, PAM.ArgumentOpts<any>>

---@alias PAM.AnyWrappedArgument PAM.WrappedArgument<any, PAM.ArgumentOpts<any>>

---@alias PAM.WrappedArgumentBuilder<T, Opts: PAM.ArgumentOpts<T>> fun(opts?: Opts): PAM.WrappedArgument<T, Opts>

---@generic T
---@generic Opts : PAM.ArgumentOpts<T>
---@param arg PAM.Argument<T, Opts>
---@return fun(opts?: Opts): PAM.WrappedArgument<T, Opts>
---@diagnostic disable-next-line: unused
function PAM:wrapArgument(arg)
	---@param opts? Opts
	return function(opts)
		if arg.requireOpts and not opts then
			error("argument type " .. arg.name .. " require options!")
		end

		if arg.wrapCheck then
			local err = arg.wrapCheck(opts)

			if err then
				error("failed to wrap argument " .. arg.name .. ": " .. err)
			end
		end

		return { opts = opts, arg = arg }
	end
end

---@diagnostic disable-next-line: unused
function PAM:loadArgs()
	print("loading args...")

	hook.Run("PAM_PreLoadArgs")

	hook.Run("PAM_LoadArgs")

	CLib.IncludeWildcard({ "args/*/init_*.lua", "args/*/*.lua" })

	hook.Run("PAM_ArgsLoaded")

	print("args loaded!")
end

function PAM:buildArgsIndices()
	self.args.toIndex = {}
	self.args.fromIndex = {}

	local idx = 0

	for _, arg in SortedPairs(self.args.list) do
		self.args.toIndex[arg] = idx
		self.args.fromIndex[idx] = arg

		idx = idx + 1
	end
end

function PAM:identifyArgs()
	for k, arg in pairs(self.args.list) do
		---@cast arg PAM.AnyArgument

		arg.id = k
	end
end

