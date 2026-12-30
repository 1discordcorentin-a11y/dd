-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/steamid/impl_sh.lua
---@class PAM.SteamIdArgumentOpts : PAM.ArgumentOpts<string>
---@field use32Format? boolean
---@field avoidCaller? boolean

---@type PAM.Argument<string, PAM.SteamIdArgumentOpts>
local arg = {
	name = "steam id",
	parse = SERVER and PAM.args.impl.steamIdParser or nil,
	canTarget = SERVER and PAM.args.impl.steamIdCanTarget or nil,
	map = SERVER and PAM.args.impl.steamIdMap or nil,

	isValid = function(value, opts)
		if type(value) ~= "string" then
			return false
		end

		local formatExpected = (opts and opts.use32Format) and "32" or "64"

		return PAM.utils.determineSteamIdFormat(value) == formatExpected
	end,

	netWriteOpts = function(opts)
		net.WriteBool(opts.use32Format == true)
		net.WriteBool(opts.avoidCaller == true)
	end,

	netReadOpts = function()
		return { use32Format = net.ReadBool(), avoidCaller = net.ReadBool() }
	end,

	netWrite = function(value, opts)
		if opts and opts.use32Format then
			value = util.SteamIDTo64(value)
		end

		net.WriteUInt64(value)
	end,

	netRead = function(opts)
		local sid64 = net.ReadUInt64()

		if opts and opts.use32Format then
			return util.SteamIDFrom64(sid64)
		end

		return sid64
	end,
}

PAM.args.list.steamId = arg

---@type PAM.WrappedArgumentBuilder<string, PAM.SteamIdArgumentOpts>
PAM.arg.steamId = PAM:wrapArgument(PAM.args.list.steamId)

