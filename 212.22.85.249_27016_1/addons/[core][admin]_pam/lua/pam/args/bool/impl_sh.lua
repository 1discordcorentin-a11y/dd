-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/bool/impl_sh.lua
---@type PAM.Argument<boolean, PAM.ArgumentOpts<boolean>>
local arg = {
	name = "bool",
	isValid = isbool,
	parse = SERVER and PAM.args.impl.boolParser or nil,
	netRead = net.ReadBool,
	netWrite = net.WriteBool,
}

PAM.args.list.bool = arg

---@type PAM.WrappedArgumentBuilder<boolean, PAM.ArgumentOpts<boolean>>
PAM.arg.bool = PAM:wrapArgument(PAM.args.list.bool)

