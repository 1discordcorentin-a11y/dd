-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_theme.lua
-- LD_Identity - client theme (fonts, colors, draw helpers) — no LDUI
LD_Identity = LD_Identity or {}
LD_Identity.Theme = LD_Identity.Theme or {}

local T = LD_Identity.Theme

T.Paper = Color(242, 232, 210)
T.PaperEdge = Color(180, 160, 120)
T.Ink = Color(36, 28, 20)
T.InkMuted = Color(90, 72, 52)
T.Seal = Color(42, 48, 72)
T.SealGold = Color(168, 140, 72)
T.RedStamp = Color(160, 40, 36)
T.Shadow = Color(0, 0, 0, 90)
T.ScpBg = Color(28, 22, 22)
T.ScpPaper = Color(38, 32, 30)
T.ScpInk = Color(220, 210, 200)
T.ScpRed = Color(194, 59, 59)
T.InputBg = Color(255, 255, 255, 180)
T.InputBorder = Color(120, 100, 70)
T.Btn = Color(48, 52, 72)
T.BtnHover = Color(68, 74, 98)
T.BtnText = Color(245, 240, 230)
T.Err = Color(170, 40, 36)

--[[ S(v) — scale px for 1080p baseline. ]]
function LD_Identity.S(v)
	return math.floor((tonumber(v) or 0) * ScrH() / 1080)
end

local fontsReady = false

--[[ EnsureFonts() — create LD_Identity.* fonts once (Tahoma/Arial = reliable in GMod). ]]
function LD_Identity.EnsureFonts()
	if fontsReady then return end
	fontsReady = true
	local s = LD_Identity.S
	-- Prefer fonts that exist on Windows GMod clients; serif via Times if available
	local serif = "Times New Roman"
	local sans = "Tahoma"
	surface.CreateFont("LD_Identity.Title", {
		font = serif,
		size = math.max(16, s(26)),
		weight = 700,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Head", {
		font = serif,
		size = math.max(14, s(20)),
		weight = 700,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Body", {
		font = sans,
		size = math.max(12, s(14)),
		weight = 500,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Small", {
		font = sans,
		size = math.max(11, s(12)),
		weight = 500,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Mono", {
		font = "Courier New",
		size = math.max(13, s(16)),
		weight = 600,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Btn", {
		font = sans,
		size = math.max(12, s(14)),
		weight = 700,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.ScpTitle", {
		font = sans,
		size = math.max(16, s(22)),
		weight = 800,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("LD_Identity.Seal", {
		font = sans,
		size = math.max(8, s(9)),
		weight = 700,
		antialias = true,
		extended = true,
	})
end

hook.Add("InitPostEntity", "LD_Identity.Fonts", function()
	fontsReady = false
	LD_Identity.EnsureFonts()
end)

hook.Add("OnScreenSizeChanged", "LD_Identity.Fonts", function()
	fontsReady = false
	LD_Identity.EnsureFonts()
end)

--[[ DrawRect(x,y,w,h,col) ]]
function LD_Identity.DrawRect(x, y, w, h, col)
	surface.SetDrawColor(col)
	surface.DrawRect(x, y, w, h)
end

--[[ DrawOutlined(x,y,w,h,col,thick) ]]
function LD_Identity.DrawOutlined(x, y, w, h, col, thick)
	surface.SetDrawColor(col)
	for i = 0, (thick or 1) - 1 do
		surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2)
	end
end

--[[ DrawPaperShadow(x,y,w,h,alpha,spread) — soft drop shadow under paper. ]]
function LD_Identity.DrawPaperShadow(x, y, w, h, alpha, spread)
	alpha = alpha or 90
	spread = spread or LD_Identity.S(10)
	for i = spread, 1, -1 do
		local a = math.floor(alpha * (i / spread) * 0.35)
		surface.SetDrawColor(0, 0, 0, a)
		surface.DrawRect(x + i, y + i, w, h)
	end
end

--[[ Utf8Chars(str) — list of UTF-8 characters (fallback to bytes). ]]
local function Utf8Chars(str)
	str = tostring(str or "")
	local chars = {}
	if utf8 and utf8.codes then
		for _, code in utf8.codes(str) do
			chars[#chars + 1] = utf8.char(code)
		end
		if #chars > 0 then return chars end
	end
	for i = 1, #str do
		chars[#chars + 1] = str:sub(i, i)
	end
	return chars
end

--[[ SplitLongWord(word, maxW) — break a single word that exceeds maxW (UTF-8 safe). ]]
local function SplitLongWord(word, maxW)
	local chunks = {}
	local buf = ""
	for _, ch in ipairs(Utf8Chars(word)) do
		local trial = buf .. ch
		if surface.GetTextSize(trial) > maxW and buf ~= "" then
			chunks[#chunks + 1] = buf
			buf = ch
		else
			buf = trial
		end
	end
	if buf ~= "" then chunks[#chunks + 1] = buf end
	return chunks
end

-- Custom align token (GMod only defines LEFT/CENTER/RIGHT)
LD_Identity.TEXT_JUSTIFY = "justify"

--[[ DrawWrapped(text, font, x, y, maxW, col, lineH, align) — wrap + newlines; returns bottom y.
	align: TEXT_ALIGN_LEFT|CENTER|RIGHT or LD_Identity.TEXT_JUSTIFY
]]
function LD_Identity.DrawWrapped(text, font, x, y, maxW, col, lineH, align)
	if maxW < 8 then return y end
	surface.SetFont(font)
	align = align or TEXT_ALIGN_LEFT
	local justify = (align == LD_Identity.TEXT_JUSTIFY or align == "justify")
	local _, th = surface.GetTextSize("Ay")
	lineH = lineH or (th + 2)
	local cy = y
	text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")

	--[[ Draw one visual line; justify spreads spaces (not on last line of para). ]]
	local function drawLine(line, isLastOfPara)
		if line == "" then return end
		if justify and not isLastOfPara then
			local words = {}
			for _, w in ipairs(string.Explode(" ", line)) do
				if w ~= "" then words[#words + 1] = w end
			end
			if #words <= 1 then
				draw.SimpleText(line, font, x, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			else
				local totalW = 0
				for _, w in ipairs(words) do
					totalW = totalW + surface.GetTextSize(w)
				end
				local gaps = #words - 1
				local gap = (maxW - totalW) / gaps
				-- Clamp absurd stretch on short lines
				local spaceW = surface.GetTextSize(" ")
				gap = math.Clamp(gap, spaceW, spaceW * 4.5)
				-- If still short of maxW after clamp, left-align leftover (no over-stretch)
				local used = totalW + gap * gaps
				local cursor = x
				if used < maxW * 0.82 then
					draw.SimpleText(line, font, x, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				else
					for i, w in ipairs(words) do
						draw.SimpleText(w, font, cursor, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
						cursor = cursor + surface.GetTextSize(w) + gap
					end
				end
			end
		else
			local tx = x
			local a = justify and TEXT_ALIGN_LEFT or align
			if a == TEXT_ALIGN_CENTER then
				tx = x + maxW * 0.5
			elseif a == TEXT_ALIGN_RIGHT then
				tx = x + maxW
			end
			draw.SimpleText(line, font, tx, cy, col, a, TEXT_ALIGN_TOP)
		end
		cy = cy + lineH
	end

	for _, paragraph in ipairs(string.Explode("\n", text)) do
		if paragraph == "" then
			cy = cy + lineH * 0.55
		else
			local lines = {}
			local line = ""
			for _, word in ipairs(string.Explode(" ", paragraph)) do
				if word ~= "" then
					local pieces = { word }
					if surface.GetTextSize(word) > maxW then
						pieces = SplitLongWord(word, maxW)
					end
					for _, piece in ipairs(pieces) do
						local trial = (line == "") and piece or (line .. " " .. piece)
						if surface.GetTextSize(trial) > maxW and line ~= "" then
							lines[#lines + 1] = line
							line = piece
						else
							line = trial
						end
					end
				end
			end
			if line ~= "" then lines[#lines + 1] = line end
			for i, ln in ipairs(lines) do
				drawLine(ln, i == #lines)
			end
		end
	end
	return cy
end

--[[ PaperSize() — A4-ish portrait size clamped to screen. ]]
function LD_Identity.PaperSize(opts)
	opts = opts or {}
	local margin = LD_Identity.S(opts.margin or 36)
	local maxH = math.max(200, ScrH() - margin * 2)
	local maxW = math.max(200, ScrW() - margin * 2)
	local ratio = tonumber(opts.ratio) or 1.414
	local h = math.min(LD_Identity.S(opts.height or 780), maxH)
	local w = math.floor(h / ratio)
	if w > maxW then
		w = maxW
		h = math.floor(w * ratio)
	end
	if w > h then
		w = math.floor(h / ratio)
	end
	w = math.max(280, w)
	h = math.max(360, h)
	return w, h
end

--[[ DrawCircleOutline(cx, cy, r, col, steps) ]]
local function DrawCircleOutline(cx, cy, r, col, steps)
	surface.SetDrawColor(col)
	steps = steps or 48
	for i = 0, steps - 1 do
		local a0 = (i / steps) * math.pi * 2
		local a1 = ((i + 1) / steps) * math.pi * 2
		surface.DrawLine(
			cx + math.cos(a0) * r, cy + math.sin(a0) * r,
			cx + math.cos(a1) * r, cy + math.sin(a1) * r
		)
	end
end

--[[ DrawFilledDisc(cx, cy, r, col) — approximate filled circle. ]]
local function DrawFilledDisc(cx, cy, r, col)
	surface.SetDrawColor(col)
	for dy = -r, r do
		local half = math.floor(math.sqrt(math.max(0, r * r - dy * dy)))
		surface.DrawRect(cx - half, cy + dy, half * 2 + 1, 1)
	end
end

--[[ DrawStar(cx, cy, r, col) — 5-point star. ]]
local function DrawStar(cx, cy, r, col)
	surface.SetDrawColor(col)
	local pts = {}
	for i = 0, 4 do
		local a = -math.pi / 2 + i * (2 * math.pi / 5)
		pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
		local a2 = a + math.pi / 5
		pts[#pts + 1] = { x = cx + math.cos(a2) * (r * 0.4), y = cy + math.sin(a2) * (r * 0.4) }
	end
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		surface.DrawLine(a.x, a.y, b.x, b.y)
	end
end

--[[ DrawJusticeSeal(cx, cy, r, col) — federal justice seal (disc + scales + star). ]]
function LD_Identity.DrawJusticeSeal(cx, cy, r, col)
	col = col or T.Seal
	local gold = T.SealGold or Color(168, 140, 72)
	local s = LD_Identity.S

	-- Outer filled disc + rings
	DrawFilledDisc(cx, cy, r, Color(col.r, col.g, col.b, 35))
	DrawCircleOutline(cx, cy, r, col, 56)
	DrawCircleOutline(cx, cy, r - s(3), gold, 56)
	DrawCircleOutline(cx, cy, r - s(6), col, 48)

	-- Ring of dots (stars substitute)
	local ringR = r - s(11)
	for i = 0, 15 do
		local a = -math.pi / 2 + (i / 16) * math.pi * 2
		local sx = cx + math.cos(a) * ringR
		local sy = cy + math.sin(a) * ringR
		DrawFilledDisc(sx, sy, s(1.4), gold)
	end

	-- Center star
	DrawStar(cx, cy - s(14), s(7), gold)

	-- Scales of justice
	local beamY = cy + s(2)
	surface.SetDrawColor(col)
	-- Beam
	surface.DrawRect(cx - s(20), beamY, s(40), s(2))
	-- Pillar
	surface.DrawRect(cx - s(1), cy - s(6), s(3), s(22))
	-- Base
	surface.DrawRect(cx - s(8), cy + s(16), s(16), s(2))

	local lx, rx = cx - s(18), cx + s(18)
	-- Chains
	surface.DrawLine(lx, beamY, lx, beamY + s(10))
	surface.DrawLine(rx, beamY, rx, beamY + s(10))
	-- Pans (triangles)
	surface.DrawLine(lx - s(7), beamY + s(10), lx + s(7), beamY + s(10))
	surface.DrawLine(lx - s(7), beamY + s(10), lx, beamY + s(16))
	surface.DrawLine(lx + s(7), beamY + s(10), lx, beamY + s(16))
	surface.DrawLine(rx - s(7), beamY + s(10), rx + s(7), beamY + s(10))
	surface.DrawLine(rx - s(7), beamY + s(10), rx, beamY + s(16))
	surface.DrawLine(rx + s(7), beamY + s(10), rx, beamY + s(16))
end

