-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/player/impl_sh.lua
---@class PAM.PlayerArgumentOpts : PAM.ArgumentOpts<Player|Player[]>
---@field multiple? boolean
---@field canEveryone? boolean
---@field ignoreCanTarget? boolean
---@field entireLine? boolean
---@field avoidCaller? boolean

---@type PAM.Argument<Player|Player[], PAM.PlayerArgumentOpts>
local arg = {
	name = "player",
	parse = SERVER and PAM.args.impl.playerParser or nil,
	canTarget = SERVER and PAM.args.impl.playerCanTarget or nil,

	isValid = function(value, opts)
		if opts and (opts.canEveryone or opts.multiple) then
			if type(value) ~= "table" then
				return false
			end

			for _, target in ipairs(value) do
				if not IsValid(target) or not target:IsPlayer() then
					return false
				end
			end
		elseif
			not isentity(value)
			or not IsValid(value)
			or not value--[[@cast -?]]:IsPlayer()
		then
			return false
		end

		return true
	end,

	netWriteOpts = function(opts)
		net.WriteBool(opts.multiple == true)
		net.WriteBool(opts.canEveryone == true)
		net.WriteBool(opts.ignoreCanTarget == true)
		net.WriteBool(opts.entireLine == true)
		net.WriteBool(opts.avoidCaller == true)
	end,

	netReadOpts = function()
		return {
			multiple = net.ReadBool(),
			canEveryone = net.ReadBool(),
			ignoreCanTarget = net.ReadBool(),
			entireLine = net.ReadBool(),
			avoidCaller = net.ReadBool(),
		}
	end,

	netWrite = function(targets, opts)
		if opts and (opts.canEveryone or opts.multiple) then
			---@cast targets Player[]

			net.WriteUInt(#targets, 8)

			for _, target in ipairs(targets) do
				net.WritePlayer(target)
			end
		else
			---@cast targets Player

			net.WritePlayer(targets)
		end
	end,

	netRead = function(opts)
		if opts and (opts.canEveryone or opts.multiple) then
			local cnt = net.ReadUInt(8)
			local players = {}

			for i = 1, cnt do
				players[i] = net.ReadPlayer()
			end

			return players
		else
			return net.ReadPlayer()
		end
	end,
}

PAM.args.list.player = arg

---@type PAM.WrappedArgumentBuilder<Player|Player[], PAM.PlayerArgumentOpts>
PAM.arg.player = PAM:wrapArgument(PAM.args.list.player)

