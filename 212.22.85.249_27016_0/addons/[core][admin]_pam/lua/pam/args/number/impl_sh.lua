-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/number/impl_sh.lua
---@class PAM.NumberArgumentOpts : PAM.ArgumentOpts<number>
---@field min? number
---@field max? number
---@field decimals? number

---@type PAM.Argument<number, PAM.NumberArgumentOpts>
local arg = {
	name = "number",
	parse = SERVER and PAM.args.impl.numberParser or nil,

	isValid = function(value, opts)
		if type(value) ~= "number" then
			return false
		end

		if opts then
			if value < opts.min then
				return false
			end

			if value > opts.max then
				return false
			end

			if opts.decimals == 0 and value % 1 ~= 0 then
				return false
			end
		end

		return true
	end,

	netWriteOpts = function(opts)
		net.WriteBool(opts.min ~= nil)

		if opts.min then
			net.WriteDouble(opts.min)
		end

		net.WriteBool(opts.max ~= nil)

		if opts.max then
			net.WriteDouble(opts.max)
		end

		net.WriteBool(opts.decimals ~= nil)

		print(213)

		if opts.decimals then
			net.WriteUInt(opts.decimals, 8)
		end
	end,

	netReadOpts = function()
		local min = net.ReadBool() and net.ReadDouble() or nil
		local max = net.ReadBool() and net.ReadDouble() or nil
		local decimals = net.ReadBool() and net.ReadUInt(8) or nil

		return { min = min, max = max, decimals = decimals }
	end,

	netWrite = function(value, opts)
		if opts and opts.decimals == 0 then
			net.WriteUInt(value, 32)
		else
			net.WriteDouble(value)
		end
	end,

	netRead = function(opts)
		local value

		if opts and opts.decimals == 0 then
			value = net.ReadUInt(32)
		else
			value = net.ReadDouble()
		end

		if opts then
			if opts.min then
				value = math.max(opts.min, value)
			end

			if opts.max then
				value = math.min(opts.max, value)
			end

			if opts.decimals then
				value = math.Round(value, opts.decimals)
			end
		end

		return value
	end,
}

PAM.args.list.number = arg

---@type PAM.WrappedArgumentBuilder<number, PAM.NumberArgumentOpts>
PAM.arg.number = PAM:wrapArgument(PAM.args.list.number)

