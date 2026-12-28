-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/shared/codec.lua
Aeris.Academy.Codec = {}

local Codec = Aeris.Academy.Codec
local KIND_TEXT = Aeris.Academy.KIND_TEXT

local CONTINUE = 128
local U8, U16 = 256, 65536
local HEADER_SIZE = 8
local META_SIZE = 5
local TEXT_HEADER = 4
local LIVE_FLAG = 128

local char, byte, sub = string.char, string.byte, string.sub
local floor = math.floor

local function writeDelta(tOut, iValue)
	local iZigzag = iValue >= 0 and iValue * 2 or -iValue * 2 - 1
	if iZigzag < CONTINUE then
		tOut[#tOut + 1] = char(iZigzag)
	else
		tOut[#tOut + 1] = char(CONTINUE + iZigzag % CONTINUE, floor(iZigzag / CONTINUE))
	end
end

local function readDelta(sData, iPos)
	local iLow = byte(sData, iPos)
	if not iLow then return end

	iPos = iPos + 1
	if iLow >= CONTINUE then
		local iHigh = byte(sData, iPos)
		if not iHigh then return end

		iLow = iLow - CONTINUE + iHigh * CONTINUE
		iPos = iPos + 1
	end

	return iLow % 2 == 0 and iLow / 2 or -(iLow + 1) / 2, iPos
end

function Codec.EncodePoints(tPoints, iFrom, iLastX, iLastY)
	local tOut = {}
	for i = iFrom, #tPoints, 2 do
		local iX, iY = tPoints[i], tPoints[i + 1]
		writeDelta(tOut, iX - iLastX)
		writeDelta(tOut, iY - iLastY)
		iLastX, iLastY = iX, iY
	end

	return table.concat(tOut), iLastX, iLastY
end

function Codec.DecodePoints(sData, tOut, iLastX, iLastY)
	local tCanvas = Aeris.Academy.Config.Canvas
	local iPos, iLength = 1, #sData

	while iPos <= iLength do
		local iX, iY
		iX, iPos = readDelta(sData, iPos)
		if not iX then return end

		iY, iPos = readDelta(sData, iPos)
		if not iY then return end

		iLastX, iLastY = iLastX + iX, iLastY + iY
		if iLastX < 0 or iLastY < 0 or iLastX > tCanvas.width or iLastY > tCanvas.height then return end

		tOut[#tOut + 1] = iLastX
		tOut[#tOut + 1] = iLastY
	end

	return iLastX, iLastY
end

function Codec.EncodeText(iX, iY, sText)
	return char(iX % U8, floor(iX / U8), iY % U8, floor(iY / U8)) .. sText
end

function Codec.DecodeText(sData)
	local a, b, c, d = byte(sData, 1, TEXT_HEADER)

	return a + b * U8, c + d * U8, sub(sData, TEXT_HEADER + 1)
end

local function packOp(tOp, iAuthor, tOut)
	local iId, iLength = tOp.id, #tOp.data
	tOut[#tOut + 1] = char(
		iId % U8, floor(iId / U8) % U8, floor(iId / U16),
		tOp.kind + (tOp.live and LIVE_FLAG or 0), tOp.color, tOp.size,
		iLength % U8, floor(iLength / U8)
	)
	if iAuthor then
		local iTime = tOp.time
		tOut[#tOut + 1] = char(
			iAuthor, iTime % U8, floor(iTime / U8) % U8, floor(iTime / U16) % U8, floor(iTime / U16 / U8)
		)
	end
	tOut[#tOut + 1] = tOp.data
end

function Codec.Pack(tOps, iFrom, iTo, bAuthors)
	local tOut, tAuthors, tIndex = {}, {}, {}

	for i = iFrom, iTo do
		local tOp = tOps[i]
		local iAuthor

		if bAuthors then
			iAuthor = tIndex[tOp.author.id]
			if not iAuthor then
				iAuthor = #tAuthors + 1
				tAuthors[iAuthor] = tOp.author
				tIndex[tOp.author.id] = iAuthor
			end
		end

		packOp(tOp, iAuthor, tOut)
	end

	return table.concat(tOut), tAuthors
end

function Codec.Unpack(sData, tAuthors)
	local tOps, iPos = {}, 1

	while iPos + HEADER_SIZE - 1 <= #sData do
		local a, b, c, iKind, iColor, iSize, d, e = byte(sData, iPos, iPos + HEADER_SIZE - 1)
		iPos = iPos + HEADER_SIZE

		local tOp = {
			id = a + b * U8 + c * U16,
			kind = iKind % LIVE_FLAG,
			live = iKind >= LIVE_FLAG or nil,
			color = iColor,
			size = iSize,
		}

		if tAuthors then
			local iAuthor, t1, t2, t3, t4 = byte(sData, iPos, iPos + META_SIZE - 1)
			tOp.author = tAuthors[iAuthor]
			tOp.time = t1 + t2 * U8 + t3 * U16 + t4 * U16 * U8
			iPos = iPos + META_SIZE
		end

		local iLength = d + e * U8
		tOp.data = sub(sData, iPos, iPos + iLength - 1)
		iPos = iPos + iLength
		tOps[#tOps + 1] = tOp
	end

	return tOps
end

function Codec.GetPoints(tOp)
	if tOp.kind == KIND_TEXT then return {} end

	local tPoints = {}
	Codec.DecodePoints(tOp.data, tPoints, 0, 0)

	return tPoints
end

