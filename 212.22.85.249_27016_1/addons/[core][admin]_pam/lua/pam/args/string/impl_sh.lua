-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/string/impl_sh.lua
---@class PAM.StringArgumentOpts : PAM.ArgumentOpts<string>
---@field entireLine? boolean

---@type PAM.Argument<string, PAM.StringArgumentOpts>
local arg = {
	name = "string",

	isValid = isstring,

	---@param opts PAM.StringArgumentOpts?
	---@param inStr string
	---@return PAM.ParsedArg<string>
	parse = function(opts, inStr)
		local got, next = PAM.args.utils.advanceStr(inStr, opts and opts.entireLine)

		return { value = got, nextStr = next }
	end,

	netWriteOpts = function(opts)
		net.WriteBool(opts.entireLine == true)
	end,

	netReadOpts = function()
		return { entireLine = net.ReadBool() }
	end,

	netWrite = net.WriteString,
	netRead = net.ReadString,
}

PAM.args.list.string = arg

---@type PAM.WrappedArgumentBuilder<string, PAM.StringArgumentOpts>
PAM.arg.string = PAM:wrapArgument(PAM.args.list.string)

