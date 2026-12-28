-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/shared/sh_bsp.lua
local HEADER_SIZE = 8
local LUMP_SIZE = 16
local GAME_LUMP = 35
local GAME_ENTRY_SIZE = 16
local STATIC_PROPS = 0x73707270
local MAX_GAME_LUMPS = 64
local MAX_LUMP_BYTES = 64 * 1024 * 1024
local LZMA_HEADER_SIZE = 17
local LZMA_PROPS_START = 13
local NAME_SIZE = 128
local MIN_PROP_SIZE = 26
local TYPE_OFFSET = 24
local FLOAT_SIZE = 4
local EXPONENT_BIAS = 127
local MANTISSA = 2 ^ 23

local function readUShort(data, offset)
	local a, b = string.byte(data, offset + 1, offset + 2)

	return a + b * 256
end

local function readInt(data, offset)
	return readUShort(data, offset) + readUShort(data, offset + 2) * 65536
end

local function readFloat(data, offset)
	local bits = readInt(data, offset)
	local sign = 1
	if bits >= 2 ^ 31 then
		sign, bits = -1, bits - 2 ^ 31
	end

	local exponent = math.floor(bits / MANTISSA)
	if exponent == 0 then return 0 end

	return sign * (1 + bits % MANTISSA / MANTISSA) * 2 ^ (exponent - EXPONENT_BIAS)
end

local function findStaticProps(bsp)
	if bsp:Read(4) ~= "VBSP" then return end

	bsp:Seek(HEADER_SIZE + LUMP_SIZE * GAME_LUMP)
	local lumpStart, lumpLength = bsp:ReadLong(), bsp:ReadLong()
	bsp:Seek(lumpStart)
	local count = bsp:ReadLong()
	if count < 1 or count > MAX_GAME_LUMPS then return end

	local entries = bsp:Read(count * GAME_ENTRY_SIZE)
	for i = 0, count - 1 do
		local entry = i * GAME_ENTRY_SIZE
		if readInt(entries, entry) == STATIC_PROPS then
			local start, length = readInt(entries, entry + 8), readInt(entries, entry + 12)
			local isLast = i == count - 1
			local nextStart = isLast and lumpStart + lumpLength or readInt(entries, entry + GAME_ENTRY_SIZE + 8)

			return start, length, nextStart - start, readUShort(entries, entry + 4) % 2 == 1
		end
	end
end

local function decompress(data, length)
	if string.sub(data, 1, 4) ~= "LZMA" or readInt(data, 4) ~= length then return end

	local size = string.sub(data, 5, 8) .. "\0\0\0\0"
	local properties = string.sub(data, LZMA_PROPS_START, LZMA_HEADER_SIZE)
	local stream = string.sub(data, LZMA_HEADER_SIZE + 1, LZMA_HEADER_SIZE + readInt(data, 8))

	return util.Decompress(properties .. size .. stream, length)
end

local function readLump(bsp)
	local start, length, stored, isCompressed = findStaticProps(bsp)
	local size = isCompressed and stored or length
	if not start or length > MAX_LUMP_BYTES or size < 1 or size > MAX_LUMP_BYTES then return end

	bsp:Seek(start)
	local data = bsp:Read(size)
	if isCompressed then data = decompress(data, length) end
	if not data or #data ~= length then return end

	return data
end

local function readVector(data, offset, constructor)
	return constructor(
		readFloat(data, offset),
		readFloat(data, offset + FLOAT_SIZE),
		readFloat(data, offset + FLOAT_SIZE * 2)
	)
end

local function parseProps(data, models)
	local modelCount = readInt(data, 0)
	local wanted = {}
	for i = 0, modelCount - 1 do
		local name = string.sub(data, 5 + i * NAME_SIZE, 4 + (i + 1) * NAME_SIZE)
		wanted[i] = models[string.lower(string.match(name, "^%Z*"))]
	end

	local offset = 4 + modelCount * NAME_SIZE
	offset = offset + 4 + readInt(data, offset) * 2
	local propCount = readInt(data, offset)
	offset = offset + 4

	local props = {}
	if propCount == 0 then return props end

	local propSize = (#data - offset) / propCount
	if propSize < MIN_PROP_SIZE or propSize % 1 ~= 0 then return end

	for i = 0, propCount - 1 do
		local prop = offset + i * propSize
		local model = wanted[readUShort(data, prop + TYPE_OFFSET)]
		if model then
			props[#props + 1] = {
				model = model,
				pos = readVector(data, prop, Vector),
				ang = readVector(data, prop + FLOAT_SIZE * 3, Angle)
			}
		end
	end

	return props
end

function Aeris.Seats.ReadStaticProps(path, models)
	local bsp = file.Open(path, "rb", "GAME")
	if not bsp then return end

	local data = readLump(bsp)
	bsp:Close()

	return data and parseProps(data, models)
end

