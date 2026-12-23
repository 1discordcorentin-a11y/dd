-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/client/cl_rich.lua
-- LD_Docs · formatage inline (markdown leger) · selection DTextEntry
-- Marques: **gras** *italique* __souligne__ ~~barre~~ {#rrggbb}couleur{/}
-- Secret: {r:N}…{/r} [REDACTED] · {w:N}…{/w} bloc blanc (apres filtre)
-- Alignement reste au niveau bloc (pas de rich-text Derma natif).
if not CLIENT then return end

LD_Docs = LD_Docs or {}

-- Palette joueur (hex sans #)
LD_Docs.TEXT_COLORS = {
	{ id = "default", tip = "Couleur par defaut", hex = nil },
	{ id = "white",   tip = "Blanc",   hex = "e6e8ea" },
	{ id = "muted",   tip = "Gris",    hex = "949ca6" },
	{ id = "teal",    tip = "Teal",    hex = "48a094" },
	{ id = "blue",    tip = "Bleu",    hex = "5b8def" },
	{ id = "violet",  tip = "Violet",  hex = "9b7bde" },
	{ id = "ok",      tip = "Vert",    hex = "3f9e6e" },
	{ id = "warn",    tip = "Ambre",   hex = "d4a017" },
	{ id = "err",     tip = "Rouge",   hex = "c23b3b" },
}

--[[
LD_Docs.HexToColor — "#rrggbb" / "rrggbb" / "rgb" -> Color|nil.
@param hex string?
@return Color|nil
]]
function LD_Docs.HexToColor(hex)
	hex = string.lower(tostring(hex or ""))
	hex = string.gsub(hex, "^#", "")
	if #hex == 3 then
		hex = string.sub(hex, 1, 1) .. string.sub(hex, 1, 1)
			.. string.sub(hex, 2, 2) .. string.sub(hex, 2, 2)
			.. string.sub(hex, 3, 3) .. string.sub(hex, 3, 3)
	end
	if #hex ~= 6 or not string.match(hex, "^%x%x%x%x%x%x$") then return nil end
	local r = tonumber(string.sub(hex, 1, 2), 16)
	local g = tonumber(string.sub(hex, 3, 4), 16)
	local b = tonumber(string.sub(hex, 5, 6), 16)
	if not r or not g or not b then return nil end
	return Color(r, g, b)
end

--[[
LD_Docs.RichFont — police selon flags (+ gras bloc optionnel).
@param run table? {bold, italic}
@param blockBold boolean?
@return string
]]
function LD_Docs.RichFont(run, blockBold)
	local bold = (run and run.bold) or blockBold
	local italic = run and run.italic
	if bold and italic then return "LDN.BodyBI" end
	if bold then return "LDN.BodyB" end
	if italic then return "LDN.BodyI" end
	return "LDN.Body"
end

--[[
LD_Docs.ParseRichLines — parse markdown toggle en lignes de runs.
@param text string?
@return table[][] runs par ligne
]]
function LD_Docs.ParseRichLines(text)
	text = tostring(text or "")
	local lines = { {} }
	local bold, italic, under, strike = false, false, false, false
	local colorHex = nil
	local blank = false
	local buf = ""

	local function flush()
		if buf == "" then return end
		local line = lines[#lines]
		line[#line + 1] = {
			text = buf,
			bold = bold,
			italic = italic,
			underline = under,
			strike = strike,
			color = colorHex,
			blank = blank,
		}
		buf = ""
	end

	local i, n = 1, #text
	while i <= n do
		local rest = string.sub(text, i)
		local hexOpen = string.match(rest, "^%{#([0-9A-Fa-f]+)%}")
		local c2 = string.sub(text, i, i + 1)
		local c3 = string.sub(text, i, i + 2)
		local c1 = string.sub(text, i, i)

		if string.sub(rest, 1, 5) == "{_w_}" then
			flush()
			blank = true
			i = i + 5
		elseif string.sub(rest, 1, 6) == "{/_w_}" then
			flush()
			blank = false
			i = i + 6
		elseif hexOpen then
			flush()
			colorHex = string.lower(hexOpen)
			i = i + 2 + #hexOpen + 1 -- { # hex }
		elseif c3 == "{/}" then
			flush()
			colorHex = nil
			i = i + 3
		elseif c2 == "**" then
			flush()
			bold = not bold
			i = i + 2
		elseif c2 == "~~" then
			flush()
			strike = not strike
			i = i + 2
		elseif c2 == "__" then
			flush()
			under = not under
			i = i + 2
		elseif c1 == "*" then
			flush()
			italic = not italic
			i = i + 1
		elseif c1 == "\n" then
			flush()
			lines[#lines + 1] = {}
			i = i + 1
		else
			buf = buf .. c1
			i = i + 1
		end
	end
	flush()
	if #lines == 1 and #lines[1] == 0 then
		lines[1][1] = { text = "", bold = false, italic = false, underline = false, strike = false, color = nil, blank = false }
	end
	return lines
end

--[[
measureRun — largeur d'un fragment avec sa police et son éventuel caviardage.
@param run table
@param blockBold boolean?
@param text string? Texte à mesurer à la place du fragment entier.
@return number
]]
local function measureRun(run, blockBold, text)
	surface.SetFont(LD_Docs.RichFont(run, blockBold))
	local width = surface.GetTextSize(text or run.text or "")
	return run.blank and math.max(width, 8) or width
end

--[[
measureRuns — largeur totale d'une ligne de runs.
@param runs table
@param blockBold boolean?
@return number
]]
local function measureRuns(runs, blockBold)
	local w = 0
	for _, r in ipairs(runs) do
		w = w + measureRun(r, blockBold)
	end
	return w
end

-- Découpe les lignes selon la largeur réelle des mots et de leurs styles.
-- @param text string
-- @param width number Largeur disponible en pixels.
-- @param blockBold boolean?
-- @return table[][] Lignes de runs, avec les espaces de justification marqués.
function LD_Docs.WrapRichLines(text, width, blockBold)
	width = math.max(1, width)
	local wrapped = {}
	for _, runs in ipairs(LD_Docs.ParseRichLines(text)) do
		local tokens = {}
		for _, run in ipairs(runs) do
			local from = 1
			while from <= #run.text do
				local space = not run.blank and string.match(run.text, "^%s", from) ~= nil
				local piece = run.blank and run.text or string.match(run.text, space and "^%s+" or "^%S+", from)
				local token = tokens[#tokens]
				if not token or token.space ~= space then
					token = { space = space, runs = {} }
					tokens[#tokens + 1] = token
				end
				local part = table.Copy(run)
				part.text = piece
				token.runs[#token.runs + 1] = part
				from = from + #piece
			end
		end

		local line, lineWidth = {}, 0
		local function nextLine()
			wrapped[#wrapped + 1] = line
			line, lineWidth = {}, 0
		end
		local function append(run, runWidth)
			line[#line + 1] = run
			lineWidth = lineWidth + runWidth
		end
		local gap
		for _, token in ipairs(tokens) do
			if token.space then
				gap = token
			else
				local tokenWidth = measureRuns(token.runs, blockBold)
				local gapWidth = gap and measureRuns(gap.runs, blockBold) or 0
				if #line > 0 and lineWidth + gapWidth + tokenWidth > width then
					nextLine()
					gap = nil
				end
				if gap and lineWidth + gapWidth + tokenWidth <= width then
					gap.runs[#gap.runs].justifyGap = #line > 0
					for _, part in ipairs(gap.runs) do
						append(part, measureRun(part, blockBold))
					end
				end
				gap = nil
				for _, part in ipairs(token.runs) do
					local partWidth = measureRun(part, blockBold)
					if lineWidth + partWidth <= width then
						append(part, partWidth)
					else
						-- Un mot très long peut être coupé entre caractères UTF-8.
						local chunk = table.Copy(part)
						chunk.text = ""
						local chunkWidth = 0
						for char in string.gmatch(part.text, ".[\128-\191]*") do
							local candidate = chunk.text .. char
							local candidateWidth = measureRun(part, blockBold, candidate)
							if lineWidth + candidateWidth > width and (#line > 0 or chunk.text ~= "") then
								if chunk.text ~= "" then append(chunk, chunkWidth) end
								nextLine()
								chunk = table.Copy(part)
								candidate = char
								candidateWidth = measureRun(part, blockBold, char)
							end
							chunk.text, chunkWidth = candidate, candidateWidth
						end
						if chunk.text ~= "" then append(chunk, chunkWidth) end
					end
				end
			end
		end
		nextLine()
	end
	return wrapped
end

--[[
drawRuns — dessine une ligne de runs a partir de x (left).
@param runs table
@param x number
@param y number
@param col Color
@param blockBold boolean?
@param gapExtra number? Extension des espaces pour la justification.
@return number largeur
]]
local function drawRuns(runs, x, y, col, blockBold, gapExtra)
	local cx = x
	for _, r in ipairs(runs) do
		local font = LD_Docs.RichFont(r, blockBold)
		surface.SetFont(font)
		local tw, th = surface.GetTextSize(r.text or "")
		if r.blank then
			-- Caviardage blanc (apres filtre {w:N})
			tw = math.max(tw, 8)
			local bh = math.max(th, 12)
			draw.RoundedBox(3, cx, y, math.max(tw, 8), bh, Color(236, 238, 240, 255))
			surface.SetDrawColor(180, 186, 194, 120)
			surface.DrawOutlinedRect(cx, y, math.max(tw, 8), bh)
		else
			local useCol = col
			if r.color then
				useCol = LD_Docs.HexToColor(r.color) or col
			end
			draw.SimpleText(r.text or "", font, cx, y, useCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if r.underline and tw > 0 then
				surface.SetDrawColor(useCol)
				surface.DrawRect(cx, y + th - 1, tw, 1)
			end
			if r.strike and tw > 0 then
				surface.SetDrawColor(useCol)
				surface.DrawRect(cx, y + math.floor(th * 0.55), tw, 1)
			end
		end
		cx = cx + tw
		if r.justifyGap then cx = cx + (gapExtra or 0) end
	end
	return cx - x
end

--[[
drawJustifyPlain — justifie une ligne (sans styles inline, approx).
@param plain string
@param x number
@param y number
@param w number
@param col Color
@param blockBold boolean?
]]
local function drawJustifyPlain(plain, x, y, w, col, blockBold)
	local words = {}
	for word in string.gmatch(plain, "%S+") do
		words[#words + 1] = word
	end
	local font = LD_Docs.RichFont(nil, blockBold)
	surface.SetFont(font)
	if #words <= 1 then
		draw.SimpleText(plain, font, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		return
	end
	local total = 0
	for _, word in ipairs(words) do
		total = total + surface.GetTextSize(word)
	end
	local gap = (w - total) / (#words - 1)
	if gap < 2 then gap = 2 end
	local cx = x
	for _, word in ipairs(words) do
		draw.SimpleText(word, font, cx, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		cx = cx + surface.GetTextSize(word) + gap
	end
end

--[[
LD_Docs.DrawRichText — rendu multi-ligne aligne.
@param text string
@param x number
@param y number
@param w number
@param col Color
@param align string?
@param lineH number?
@param blockBold boolean?
@param wrappedLines table[][]? Lignes calculées pour la largeur du lecteur.
@return number hauteur
]]
function LD_Docs.DrawRichText(text, x, y, w, col, align, lineH, blockBold, wrappedLines)
	align = align or "left"
	lineH = lineH or 18
	local lines = wrappedLines or LD_Docs.ParseRichLines(text)
	local cy = y
	for li, runs in ipairs(lines) do
		local useJustify = align == "justify" and li < #lines
		if useJustify and not wrappedLines then
			local plain = ""
			for _, r in ipairs(runs) do
				plain = plain .. (r.text or "")
			end
			drawJustifyPlain(plain, x, cy, w, col, blockBold)
		else
			local lw = measureRuns(runs, blockBold)
			local lx = x
			local gapExtra = 0
			if align == "center" then
				lx = x + math.max(0, (w - lw) * 0.5)
			elseif align == "right" then
				lx = x + math.max(0, w - lw)
			elseif useJustify then
				local gaps = 0
				for _, run in ipairs(runs) do
					if run.justifyGap then gaps = gaps + 1 end
				end
				if gaps > 0 then gapExtra = math.max(0, (w - lw) / gaps) end
			end
			drawRuns(runs, lx, cy, col, blockBold, gapExtra)
		end
		cy = cy + lineH
	end
	return cy - y
end

--[[
LD_Docs.RichPlainHeight — estimation hauteur (lignes brutes).
@param text string?
@param lineH number?
@return number
]]
function LD_Docs.RichPlainHeight(text, lineH)
	lineH = lineH or 18
	local n = 1
	local _, count = string.gsub(tostring(text or ""), "\n", "\n")
	n = math.max(1, count + 1)
	return n * lineH
end

--[[
charToByte — offset caractere 0-based -> octet 0-based (GetCaretPos = chars).
@param str string
@param charOff number
@return number
]]
local function charToByte(str, charOff)
	charOff = tonumber(charOff) or 0
	if charOff <= 0 then return 0 end
	if not utf8 or not utf8.len or not utf8.offset then
		return math.Clamp(charOff, 0, #str)
	end
	local n = utf8.len(str)
	if not n then return math.Clamp(charOff, 0, #str) end
	if charOff >= n then return #str end
	local byte = utf8.offset(str, charOff + 1)
	if not byte then return #str end
	return byte - 1
end

--[[
byteToChar — octet 0-based -> caractere 0-based pour SetCaretPos.
@param str string
@param byteOff number
@return number
]]
local function byteToChar(str, byteOff)
	byteOff = math.Clamp(tonumber(byteOff) or 0, 0, #str)
	if byteOff <= 0 then return 0 end
	local prefix = string.sub(str, 1, byteOff)
	if utf8 and utf8.len then
		return utf8.len(prefix) or #prefix
	end
	return #prefix
end

--[[
findSelBytes — retrouve [s0,s1) octets a partir du texte selectionne + caret chars.
@param full string
@param sel string
@param caretChar number
@return number, number
]]
local function findSelBytes(full, sel, caretChar)
	full = tostring(full or "")
	sel = tostring(sel or "")
	local caret = charToByte(full, caretChar)
	if sel == "" then return caret, caret end
	local s0 = caret - #sel
	if s0 >= 0 and string.sub(full, s0 + 1, caret) == sel then
		return s0, caret
	end
	if string.sub(full, caret + 1, caret + #sel) == sel then
		return caret, caret + #sel
	end
	local bestS, bestE, bestDist = nil, nil, math.huge
	local from = 1
	while true do
		local found = string.find(full, sel, from, true)
		if not found then break end
		local a, b = found - 1, found - 1 + #sel
		local dist = math.min(math.abs(caret - a), math.abs(caret - b))
		if dist < bestDist then
			bestDist, bestS, bestE = dist, a, b
		end
		from = found + 1
	end
	if bestS then return bestS, bestE end
	return caret, caret
end

--[[
LD_Docs.CaptureSelection — snapshot selection (octets) depuis un DTextEntry.
Utilise GetSelectedTextRange si dispo.
@param entry Panel
@return table {full, sel, s0, s1, caret}
]]
function LD_Docs.CaptureSelection(entry)
	local full = ""
	if IsValid(entry) then
		full = entry:GetValue() or entry:GetText() or ""
	end
	local s0, s1 = 0, 0
	local sel = ""
	local caretChar = 0
	if IsValid(entry) then
		if entry.GetCaretPos then caretChar = entry:GetCaretPos() or 0 end
		if entry.GetSelectedText then sel = entry:GetSelectedText() or "" end
		if entry.GetSelectedTextRange then
			local a, b = entry:GetSelectedTextRange()
			a, b = tonumber(a) or 0, tonumber(b) or 0
			if b < a then a, b = b, a end
			if b > a then
				s0, s1 = charToByte(full, a), charToByte(full, b)
				sel = string.sub(full, s0 + 1, s1)
			end
		end
	end
	if s0 == s1 then
		s0, s1 = findSelBytes(full, sel, caretChar)
		if sel == "" and s1 > s0 then
			sel = string.sub(full, s0 + 1, s1)
		end
	end
	return {
		full = full,
		sel = sel,
		s0 = s0,
		s1 = s1,
		caret = caretChar,
	}
end

-- Alias legacy
function LD_Docs.ResolveSelection(full, sel, caret)
	return findSelBytes(full, sel, caret)
end

--[[
rangeFromSnap — bornes octets depuis snap.
@param full string
@param snap table?
@return number, number, string
]]
local function rangeFromSnap(full, snap)
	if snap and type(snap.full) == "string" then
		full = snap.full
	end
	full = tostring(full or "")
	if snap and isnumber(snap.s0) and isnumber(snap.s1)
		and snap.s1 >= snap.s0 and snap.s0 >= 0 and snap.s1 <= #full then
		return snap.s0, snap.s1, full
	end
	local sel = (snap and snap.sel) or ""
	local caret = (snap and snap.caret) or 0
	local s0, s1 = findSelBytes(full, sel, caret)
	return s0, s1, full
end

--[[
applyValue — ecrit le texte (SetText : SetValue no-op si focus).
@param entry Panel
@param newFull string
@param caretByte number offset octet
@return string
]]
local function applyValue(entry, newFull, caretByte)
	if IsValid(entry) then
		-- DTextEntry:SetValue ignore si le champ a le focus
		if entry.SetText then
			entry:SetText(newFull)
		elseif entry.SetValue then
			entry:SetValue(newFull)
		end
		if entry.OnValueChange then entry:OnValueChange(newFull) end
		if entry.OnChange then entry:OnChange() end
		if entry.SetCaretPos then
			entry:SetCaretPos(byteToChar(newFull, caretByte or #newFull))
		end
	end
	return newFull
end

--[[
stripOuterColor — retire {#hex}…{/} autour de [s0,s1) si present.
@return full, s0, s1, strippedHex|nil
]]
local function stripOuterColor(full, s0, s1)
	local before = string.sub(full, 1, s0)
	local openStart, openEnd, hex = string.find(before, "%{#([0-9A-Fa-f]+)%}$")
	local after = string.sub(full, s1 + 1)
	if openStart and string.sub(after, 1, 3) == "{/}" then
		local inner = string.sub(full, s0 + 1, s1)
		local newFull = string.sub(full, 1, openStart - 1) .. inner .. string.sub(full, s1 + 4)
		local ns0 = openStart - 1
		return newFull, ns0, ns0 + #inner, string.lower(hex)
	end
	local sel = string.sub(full, s0 + 1, s1)
	local ih, inner = string.match(sel, "^%{#([0-9A-Fa-f]+)%}(.*)$")
	if ih and string.sub(inner, -3) == "{/}" then
		inner = string.sub(inner, 1, #inner - 3)
		local newFull = string.sub(full, 1, s0) .. inner .. string.sub(full, s1 + 1)
		return newFull, s0, s0 + #inner, string.lower(ih)
	end
	return full, s0, s1, nil
end

--[[
wrapRange — insert open+inner+close sur [s0,s1), gere unwrap si deja wrappe.
@param full string
@param s0 number
@param s1 number
@param open string
@param close string
@return string newFull, number caretByte
]]
local function wrapRange(full, s0, s1, open, close)
	local o, c = #open, #close
	local inner = string.sub(full, s0 + 1, s1)

	if s0 >= o and (s1 + c) <= #full then
		local before = string.sub(full, s0 - o + 1, s0)
		local after = string.sub(full, s1 + 1, s1 + c)
		if before == open and after == close then
			local newFull = string.sub(full, 1, s0 - o) .. inner .. string.sub(full, s1 + c + 1)
			return newFull, s0 - o + #inner
		end
	end

	if #inner >= o + c
		and string.sub(inner, 1, o) == open
		and string.sub(inner, #inner - c + 1, #inner) == close then
		inner = string.sub(inner, o + 1, #inner - c)
		local newFull = string.sub(full, 1, s0) .. inner .. string.sub(full, s1 + 1)
		return newFull, s0 + #inner
	end

	local piece = open .. inner .. close
	local newFull = string.sub(full, 1, s0) .. piece .. string.sub(full, s1 + 1)
	local caret = (inner == "") and (s0 + o) or (s0 + #piece)
	return newFull, caret
end

--[[
LD_Docs.ToggleInlineMark — wrap/unwrap autour de la selection.
@param entry DTextEntry
@param open string
@param close string
@param snap table?
@return string|nil
]]
function LD_Docs.ToggleInlineMark(entry, open, close, snap)
	if not IsValid(entry) and not (snap and type(snap.full) == "string") then return nil end
	snap = snap or (IsValid(entry) and LD_Docs.CaptureSelection(entry)) or {}
	local full = tostring(snap.full or (IsValid(entry) and entry:GetValue()) or "")
	local s0, s1
	s0, s1, full = rangeFromSnap(full, snap)
	s0 = math.Clamp(tonumber(s0) or 0, 0, #full)
	s1 = math.Clamp(tonumber(s1) or s0, s0, #full)
	local newFull, caret = wrapRange(full, s0, s1, open, close)
	return applyValue(entry, newFull, caret)
end

--[[
LD_Docs.ApplyInlineColor — couleur {#hex}…{/} autour de la selection.
@param entry DTextEntry
@param hex string|nil
@param snap table?
@return string|nil
]]
function LD_Docs.ApplyInlineColor(entry, hex, snap)
	if not IsValid(entry) and not (snap and type(snap.full) == "string") then return nil end
	snap = snap or (IsValid(entry) and LD_Docs.CaptureSelection(entry)) or {}
	local full = tostring(snap.full or (IsValid(entry) and entry:GetValue()) or "")
	local s0, s1
	s0, s1, full = rangeFromSnap(full, snap)
	s0 = math.Clamp(tonumber(s0) or 0, 0, #full)
	s1 = math.Clamp(tonumber(s1) or s0, s0, #full)

	full, s0, s1 = stripOuterColor(full, s0, s1)

	hex = hex and string.lower(tostring(hex)) or nil
	if hex then
		hex = string.gsub(hex, "^#", "")
		if not LD_Docs.HexToColor(hex) then return nil end
	end

	if not hex then
		return applyValue(entry, full, s1)
	end

	local newFull, caret = wrapRange(full, s0, s1, "{#" .. hex .. "}", "{/}")
	return applyValue(entry, newFull, caret)
end

