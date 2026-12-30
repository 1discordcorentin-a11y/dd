-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/args/enum/impl_sh.lua
---@class PAM.EnumArgumentOpts : PAM.ArgumentOpts<string|integer|string[]|integer[]>
---@field choices string[]
---@field asIndex? boolean
---@field multiple? boolean
---@field entireLine? boolean
---@field noDuplicate? boolean
---@field aliases? string[]

---@type PAM.Argument<string|integer|string[]|integer[], PAM.EnumArgumentOpts>
local arg = {
	name = "enum",
	parse = SERVER and PAM.args.impl.enumParser or nil,
	map = SERVER and PAM.args.impl.enumMap or nil,
	requireOpts = true,

	usage = function(opts)
		---@cast opts -?

		local choices = {}

		if opts.asIndex then
			table.insert(choices, "1-" .. #opts.choices)
		else
			for i, choice in ipairs(opts.choices) do
				choices[i] = ("%q"):format(choice)
			end
		end

		if opts.aliases then
			for _, alias in ipairs(opts.aliases) do
				table.insert(choices, ("%q"):format(alias))
			end
		end

		local usage = table.concat(choices, "|")

		if opts.desc then
			usage = opts.desc .. ": " .. usage
		end

		return usage
	end,

	wrapCheck = function(opts)
		---@cast opts -?

		if opts.aliases and #opts.aliases ~= #opts.choices then
			return ("aliases items count is not equal to choices (%d != %d)"):format(#opts.aliases, #opts.choices)
		end
	end,

	isValid = function(value, opts)
		---@cast opts -?

		---@param enum string|integer
		---@return boolean
		local function checkEnum(enum)
			if opts.asIndex then
				if type(enum) ~= "number" then
					return false
				end
			elseif type(enum) ~= "string" then
				return false
			end

			if opts.asIndex then
				if enum <= 0 or enum > #opts.choices then
					return false
				end
			elseif not table.HasValueInSequence(opts.choices, enum) then
				return false
			end

			return true
		end

		if not opts.multiple then
			---@cast value string|integer

			return checkEnum(value)
		else
			---@cast value string[]|integer[]

			---@type { [string|integer]?: true }
			local contains = {}

			for _, v in ipairs(value) do
				if contains[v] then
					return false
				end

				contains[v] = true

				if not checkEnum(v) then
					return false
				end
			end

			return true
		end
	end,

	netWriteOpts = function(opts)
		net.WriteBool(opts.asIndex == true)
		net.WriteBool(opts.multiple == true)
		net.WriteBool(opts.entireLine == true)
		net.WriteBool(opts.noDuplicate == true)
		net.WriteBool(opts.aliases ~= nil)

		local encodedChoicesList

		if opts.aliases then
			encodedChoicesList = {}

			for i, choice in ipairs(opts.choices) do
				encodedChoicesList[i] = choice .. "\1" .. opts.aliases[i]
			end
		else
			encodedChoicesList = opts.choices
		end

		local encodedChoices = table.concat(encodedChoicesList, "\0")
		local compressedChoices = util.Compress(encodedChoices)
		local shouldCompress = #compressedChoices < #encodedChoices

		net.WriteBool(shouldCompress)

		if shouldCompress then
			net.WriteUInt(#compressedChoices, 16)
			net.WriteData(compressedChoices)
		else
			net.WriteUInt(#opts.choices, 8)

			for i, choice in ipairs(opts.choices) do
				net.WriteString(choice)

				if opts.aliases then
					net.WriteString(opts.aliases[i])
				end
			end
		end
	end,

	netReadOpts = function()
		local asIndex = net.ReadBool()
		local multiple = net.ReadBool()
		local entireLine = net.ReadBool()
		local noDuplicate = net.ReadBool()
		local aliases = net.ReadBool() and {} or nil

		local compressed = net.ReadBool()

		local choices = {}

		if compressed then
			local compressedData = net.ReadData(net.ReadUInt(16))
			local data = util.Decompress(compressedData)

			assert(data, "failed to decompress enum choices")

			for i, encodedChoice in ipairs(string.Split(data, "\0")) do
				if not aliases then
					choices[i] = encodedChoice
				else
					local v = encodedChoice:Split("\1")

					choices[i] = v[1]
					aliases[i] = v[2]
				end
			end
		else
			for i = 1, net.ReadUInt(8) do
				choices[i] = net.ReadString()

				if aliases then
					aliases[i] = net.ReadString()
				end
			end
		end

		return {
			choices = choices,
			asIndex = asIndex,
			multiple = multiple,
			entireLine = entireLine,
			noDuplicate = noDuplicate,
			aliases = aliases,
		}
	end,

	netWrite = function(value, opts)
		---@cast opts -?

		---@param v string
		---@return integer?
		local function findIndex(v)
			for i, choice in ipairs(opts.choices) do
				if choice == v then
					return i
				end
			end
		end

		if not opts.asIndex then
			if opts.multiple then
				---@cast value string[]

				local out = {}

				for i, v in ipairs(value) do
					out[i] = findIndex(v) or 1
				end

				value = out
			else
				value = findIndex(value --[[@as string]]) or 1
			end
		end
		---@cast value -string, -string[]

		if opts.multiple then
			---@cast value integer[]

			net.WriteUInt(#value, 8)

			for _, idx in ipairs(value) do
				net.WriteUInt(idx, 8)
			end
		else
			---@cast value integer

			net.WriteUInt(value, 8)
		end
	end,

	netRead = function(opts)
		---@cast opts -?

		if opts.multiple then
			local out = {}

			for i = 1, net.ReadUInt(8) do
				local idx = net.ReadUInt(8) --[[@as integer]]

				if opts.asIndex then
					out[i] = idx
				else
					out[i] = opts.choices[idx] or ""
				end
			end

			return out
		else
			local idx = net.ReadUInt(8) --[[@as integer]]

			if opts.asIndex then
				return idx
			else
				return opts.choices[idx] or ""
			end
		end
	end,
}

PAM.args.list.enum = arg

---@type PAM.WrappedArgumentBuilder<string|integer, PAM.EnumArgumentOpts>
PAM.arg.enum = PAM:wrapArgument(PAM.args.list.enum)

