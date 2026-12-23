-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_parser.lua
-- LD Chat · message text parser (color, url, spoiler, mentions, emojis)
LD_Chat = LD_Chat or {}

local UI = _G.LDUI
local C = UI and UI.C

local COL_URL = Color(120, 170, 220)
local COL_MENTION = Color(196, 168, 140)
local COL_SPOILER_BG = Color(20, 20, 20, 230)

local function pushPlain(segments, text, col)
	if not text or text == "" then return end
	segments[#segments + 1] = { type = "text", text = text, col = col }
end

local function parseColorTag(body)
	local r, g, b, rest = string.match(body, "^(%d+),(%d+),(%d+)>(.*)$")
	if not r then return nil end
	return Color(tonumber(r), tonumber(g), tonumber(b)), rest
end

local function parseRichChunk(text, segments, baseCol)
	local i = 1
	local n = #text
	local activeCol = baseCol
	local inSpoiler = false

	while i <= n do
		local ch = string.sub(text, i, i)

		if string.sub(text, i, i + 7) == "https://" or string.sub(text, i, i + 6) == "http://" then
			local url = string.match(text, "^(https?://[%w%-%._~:/%?#%[%]@!$&'()*+,;=%%]+)", i)
			if url then
				url = string.gsub(url, "[%)%]%.,;:!?]+$", "")
				segments[#segments + 1] = { type = "url", text = url, col = COL_URL }
				i = i + #url
			else
				pushPlain(segments, ch, inSpoiler and COL_SPOILER_BG or activeCol)
				i = i + 1
			end
		elseif string.sub(text, i, i + 2) == "<c=" then
			local col, rest = parseColorTag(string.sub(text, i + 3))
			if col then
				activeCol = col
				local full = "<c=" .. string.match(string.sub(text, i), "^(.-)>") .. ">"
				i = i + #full
			else
				pushPlain(segments, ch, activeCol)
				i = i + 1
			end
		elseif string.sub(text, i, i + 3) == "</c>" then
			activeCol = baseCol
			i = i + 4
		elseif string.sub(text, i, i + 8) == "<spoiler>" then
			inSpoiler = true
			i = i + 9
		elseif string.sub(text, i, i + 9) == "</spoiler>" then
			inSpoiler = false
			i = i + 10
		elseif ch == "@" then
			local clean = string.match(text, "^@([%w_%-%[%]][%w_%-%[%]]*)", i)
			if clean and #clean >= 2 then
				segments[#segments + 1] = {
					type = "mention",
					text = "@" .. clean,
					col = COL_MENTION,
				}
				i = i + #clean + 1
			else
				pushPlain(segments, ch, activeCol)
				i = i + 1
			end
		else
			local j = i
			while j <= n do
				local c2 = string.sub(text, j, j)
				if c2 == "<" or c2 == "@" or string.sub(text, j, j + 3) == "http" then
					break
				end
				j = j + 1
			end
			local chunk = string.sub(text, i, j - 1)
			if inSpoiler then
				segments[#segments + 1] = { type = "spoiler", text = chunk, col = baseCol }
			else
				pushPlain(segments, chunk, activeCol)
			end
			i = j
		end
	end
end

-- Returns list of segments: {type=text|url|spoiler|emoji|mention, ...}
function LD_Chat.ParseRichText(raw, baseCol)
	baseCol = baseCol or (C and C.text) or color_white
	local segments = {}
	local parts = LD_Chat.SplitByEmoji and LD_Chat.SplitByEmoji(raw or "") or { { type = "text", text = raw or "" } }

	for _, part in ipairs(parts) do
		if part.type == "emoji" and part.emoji then
			segments[#segments + 1] = {
				type = "emoji",
				emoji = part.emoji,
				glyph = part.emoji.glyph,
				matPath = part.emoji.matPath,
				col = baseCol,
			}
		else
			parseRichChunk(part.text or "", segments, baseCol)
		end
	end

	return segments
end

local function emojiSize(font)
	surface.SetFont(font or "LD.Body")
	local _, lineH = surface.GetTextSize("Ay")
	return math.max(lineH, 14)
end

local function nextCharIndex(str, i)
	if utf8 and utf8.offset then
		local n = utf8.offset(str, 2, i)
		if n then return n end
	end
	return i + 1
end

-- Hard-wrap a token so each piece fits in maxW. Font must already be set.
local function wrapToken(token, maxW)
	token = tostring(token or "")
	if token == "" then
		return { "" }
	end
	maxW = tonumber(maxW) or 40
	if maxW < 8 then
		return { token }
	end

	if surface.GetTextSize(token) <= maxW then
		return { token }
	end

	local parts = {}
	local i = 1
	local n = #token
	while i <= n do
		local lastOk = i
		local j = i
		while j <= n do
			local nj = nextCharIndex(token, j)
			local candidate = string.sub(token, i, nj - 1)
			if surface.GetTextSize(candidate) > maxW then
				break
			end
			lastOk = nj - 1
			j = nj
		end
		if lastOk < i then
			lastOk = nextCharIndex(token, i) - 1
		end
		parts[#parts + 1] = string.sub(token, i, lastOk)
		i = lastOk + 1
	end
	return parts
end

local function segmentTokens(seg)
	if seg.type == "url" or seg.type == "mention" then
		return { seg.text or "" }
	end
	local words = {}
	for w in string.gmatch(seg.text or "", "%S+%s*") do
		words[#words + 1] = w
	end
	if #words == 0 and (seg.text or "") ~= "" then
		words[1] = seg.text
	end
	return words
end

-- Walk segments with wrap that respects remaining space on the current line
-- (needed so body text can start after "Name: " on the first line).
-- Words stay whole; hard-wrap only if a single word is wider than maxW.
local function iterWrappedSegments(segments, state, onText, onEmoji)
	local maxW = state.maxW
	local eSize = state.eSize

	local function remain()
		return maxW - state.cx
	end

	local function emitPiece(piece, seg, pi, tw)
		tw = tw or surface.GetTextSize(piece)
		if onText then onText(piece, seg, pi, tw) end
		state.cx = state.cx + tw
	end

	-- Prefer moving the whole token to the next line; split only if wider than a full line.
	local function emitToken(token, seg)
		if token == "" then return end
		local tw = surface.GetTextSize(token)
		if state.cx > 0 and state.cx + tw > maxW then
			state.newLine()
		end
		if tw <= maxW then
			emitPiece(token, seg, 1, tw)
			return
		end
		-- Token longer than a full line — last resort character wrap
		local rest = token
		local pi = 0
		while rest ~= "" do
			if remain() < 1 and state.cx > 0 then
				state.newLine()
			end
			local room = math.max(1, remain())
			local fitted = wrapToken(rest, room)
			local piece = fitted[1]
			if not piece or piece == "" then
				local nj = nextCharIndex(rest, 1)
				piece = string.sub(rest, 1, nj - 1)
			end
			pi = pi + 1
			emitPiece(piece, seg, pi)
			rest = string.sub(rest, #piece + 1)
			if rest ~= "" and state.cx > 0 then
				state.newLine()
			end
		end
	end

	local function emitSpaces(ws, seg)
		if not ws or ws == "" then return end
		-- Spaces: keep on the line if possible, otherwise drop at wrap boundary
		local tw = surface.GetTextSize(ws)
		if state.cx > 0 and state.cx + tw > maxW then
			return
		end
		emitPiece(ws, seg, 1, tw)
	end

	for _, seg in ipairs(segments or {}) do
		if seg.type == "emoji" then
			local tw = eSize + 2
			if state.cx > 0 and state.cx + tw > maxW then
				state.newLine()
			end
			if onEmoji then onEmoji(seg, tw) end
			state.cx = state.cx + tw
		else
			local raw = seg.text or ""
			if seg.type == "url" or seg.type == "mention" then
				emitToken(raw, seg)
			else
				local pos = 1
				local len = #raw
				local lineNo = 0
				while pos <= len + 1 do
					local nl = string.find(raw, "\n", pos, true)
					local line = string.sub(raw, pos, nl and (nl - 1) or len)
					if lineNo > 0 then state.newLine() end
					if line ~= "" then
						local any = false
						for word, ws in string.gmatch(line, "(%S+)(%s*)") do
							any = true
							emitToken(word, seg)
							emitSpaces(ws, seg)
						end
						if not any then
							emitToken(line, seg)
						end
					end
					if not nl then break end
					pos = nl + 1
					lineNo = lineNo + 1
				end
			end
		end
	end
end

-- Build relative glyph positions once for a fixed message, width and font.
-- An optional per-row cache is safe because history segments are immutable.
local function segmentLayout(segments, maxW, font, offset, cache)
	local height = ScrH()
	local pack = UI and UI.ActiveFontPack
	surface.SetFont(font)
	local lineH = select(2, surface.GetTextSize("Ay"))
	if cache and cache.segments == segments and cache.maxW == maxW and cache.font == font
		and cache.offset == offset and cache.screenHeight == height and cache.fontPack == pack
		and cache.lineH == lineH then return cache end

	local layout = cache or {}
	local items = {}
	local eSize = math.max(lineH, 14)
	local state = {
		cx = offset,
		cy = 0,
		maxW = maxW,
		eSize = eSize,
	}
	state.newLine = function()
		state.cx = 0
		state.cy = state.cy + lineH + 2
	end

	iterWrappedSegments(segments, state, function(piece, seg, pi, tw)
		items[#items + 1] = {seg = seg, text = piece, x = state.cx, y = state.cy, width = tw,
			spoiler = seg.type == "spoiler" and (tostring(seg) .. piece .. tostring(pi)) or nil}
	end, function(seg)
		items[#items + 1] = {seg = seg, x = state.cx, y = state.cy, emoji = true}
	end)

	layout.segments, layout.maxW, layout.font, layout.offset = segments, maxW, font, offset
	layout.screenHeight, layout.fontPack, layout.lineH = height, pack, lineH
	layout.eSize, layout.items, layout.height = eSize, items, state.cy + lineH
	return layout
end

-- Draw wrapped segments into a panel width; returns height used.
-- firstLineX is the absolute start of the first line; cache is optional for fixed messages.
function LD_Chat.DrawSegments(segments, x, y, maxW, font, alpha, firstLineX, cache)
	font = font or "LD.Body"
	alpha = alpha or 255
	maxW = math.max(8, maxW or 40)
	local layout = segmentLayout(segments, maxW, font, (firstLineX or x) - x, cache)
	local revealed = LD_Chat._SpoilerReveal
	local opacity = alpha / 255
	for _, item in ipairs(layout.items) do
		local dx, dy = x + item.x, y + item.y
		local seg = item.seg
		if item.emoji and LD_Chat.DrawEmoji then
			LD_Chat.DrawEmoji(seg.emoji, dx, dy + math.floor((layout.lineH - layout.eSize) * 0.5), layout.eSize, alpha)
		elseif item.spoiler and not (revealed and revealed[item.spoiler]) then
			surface.SetDrawColor(30, 30, 30, math.floor(220 * opacity))
			surface.DrawRect(dx, dy, item.width, layout.lineH)
		else
			local text = item.emoji and seg.glyph or item.text
			if text and text ~= "" then
				local col = seg.col or color_white
				surface.SetFont(font)
				surface.SetTextPos(math.ceil(dx), math.ceil(dy))
				surface.SetTextColor(col.r, col.g, col.b, math.floor((col.a or 255) * opacity))
				surface.DrawText(text)
			end
		end
	end
	return layout.height
end

-- firstLineOffset: pixels already used on the first line (name prefix).
function LD_Chat.MeasureSegments(segments, maxW, font, firstLineOffset)
	font = font or "LD.Body"
	maxW = math.max(8, maxW or 40)
	firstLineOffset = math.max(0, tonumber(firstLineOffset) or 0)
	surface.SetFont(font)
	local lineH = select(2, surface.GetTextSize("Ay"))
	local eSize = emojiSize(font)
	local lines = 1

	local state = {
		cx = firstLineOffset,
		maxW = maxW,
		eSize = eSize,
	}
	state.newLine = function()
		lines = lines + 1
		state.cx = 0
	end

	iterWrappedSegments(segments, state, function() end, function() end)

	-- Match DrawSegments: (lines-1) gaps of (lineH+2), then final lineH.
	-- Extra 2px for glyph descent so the last line is not clipped by the row.
	return (lines - 1) * (lineH + 2) + lineH + 2
end

-- Plain text with the same line breaks as DrawSegments/MeasureSegments (for DTextEntry overlay).
-- firstLineOffset > 0 pads the first line with spaces so highlight lines up after a name prefix.
function LD_Chat.WrapSegmentsPlain(segments, maxW, font, firstLineOffset)
	font = font or "LD.Body"
	maxW = math.max(8, maxW or 40)
	firstLineOffset = math.max(0, tonumber(firstLineOffset) or 0)
	surface.SetFont(font)
	local eSize = emojiSize(font)
	local spaceW = math.max(1, select(1, surface.GetTextSize(" ")))
	local padCount = math.floor(firstLineOffset / spaceW)
	local outLines, line = {}, string.rep(" ", padCount)

	local state = {
		cx = firstLineOffset,
		maxW = maxW,
		eSize = eSize,
	}
	state.newLine = function()
		outLines[#outLines + 1] = line
		line = ""
		state.cx = 0
	end

	iterWrappedSegments(segments, state, function(piece)
		line = line .. piece
	end, function(seg)
		line = line .. ((seg.emoji and (":" .. tostring(seg.emoji) .. ":")) or (seg.glyph or " "))
	end)
	outLines[#outLines + 1] = line
	return table.concat(outLines, "\n")
end

function LD_Chat.SegmentsNeedRichPaint(segments)
	for _, seg in ipairs(segments or {}) do
		if seg.type ~= "text" then return true end
	end
	return false
end

function LD_Chat.WrapPlainText(text, maxW, font, firstLineOffset)
	local segs = { { type = "text", text = tostring(text or "") } }
	return LD_Chat.WrapSegmentsPlain(segs, maxW, font, firstLineOffset)
end

function LD_Chat.HitTestUrl(segments, localX, localY, maxW, font, firstLineOffset)
	font = font or "LD.Body"
	maxW = math.max(8, maxW or 40)
	firstLineOffset = math.max(0, tonumber(firstLineOffset) or 0)
	surface.SetFont(font)
	local lineH = select(2, surface.GetTextSize("Ay"))
	local eSize = emojiSize(font)
	local cy = 0
	local found

	local state = {
		cx = firstLineOffset,
		maxW = maxW,
		eSize = eSize,
	}
	state.newLine = function()
		state.cx = 0
		cy = cy + lineH + 2
	end

	iterWrappedSegments(segments, state, function(piece, seg, _, tw)
		if found then return end
		if seg.type == "url"
			and localX >= state.cx and localX <= state.cx + tw
			and localY >= cy and localY <= cy + lineH then
			found = seg.text
		end
	end, function() end)

	return found
end

