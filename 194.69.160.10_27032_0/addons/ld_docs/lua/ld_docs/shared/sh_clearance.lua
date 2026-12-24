-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/shared/sh_clearance.lua
-- LD_Docs · player clearance from keycard inventory (+ omni)
LD_Docs = LD_Docs or {}

local function cardLevelFromWeapon(wep)
	if not IsValid(wep) then return nil end
	local meta = wep.SCPKC
	if meta then
		if meta.Cosmetic or meta.Hacker then return nil end
		if meta.Omni then return LD_Docs.MAX_CLEARANCE end
		if isnumber(meta.Level) then return meta.Level end
	end
	if isnumber(wep.GuthSCPLVL) then return wep.GuthSCPLVL end
	local class = wep:GetClass() or ""
	if string.find(class, "omni", 1, true) then
		return LD_Docs.MAX_CLEARANCE
	end
	local n = tonumber(string.match(class, "weapon_keycard_level(%d+)"))
	if n then return n end
	n = tonumber(string.match(class, "level(%d+)"))
	if n and string.find(class, "keycard", 1, true) then return n end
	return nil
end

--[[ GetPlayerClearance(ply) -> number 0..MAX_CLEARANCE
  Max keycard level in inventory; omni = MAX_CLEARANCE.
]]
function LD_Docs.GetPlayerClearance(ply)
	if not IsValid(ply) then return 0 end
	local best = 0
	local weapons = ply.GetWeapons and ply:GetWeapons() or {}
	for _, wep in ipairs(weapons) do
		local lvl = cardLevelFromWeapon(wep)
		if lvl and lvl > best then best = lvl end
	end
	if best > LD_Docs.MAX_CLEARANCE then best = LD_Docs.MAX_CLEARANCE end
	if best < 0 then best = 0 end
	return best
end

--[[ RedactText(text) -> string of ████ matching length (approx) ]]
function LD_Docs.RedactText(text)
	text = tostring(text or "")
	local n = math.Clamp(#text, 1, 48)
	return string.rep("█", n)
end

--[[
LD_Docs.ApplyInlineClearance — balises secretes inline.
  {r:N}…{/r} → [REDACTED] si clearance < N
  {w:N}…{/w} → bloc blanc si clearance < N
  revealAll / clearance OK → texte nu (balises retirees)
@param text string?
@param plyClearance number
@param opts table? revealAll
@return string
]]
function LD_Docs.ApplyInlineClearance(text, plyClearance, opts)
	opts = opts or {}
	text = tostring(text or "")
	local reveal = opts.revealAll and true or false
	plyClearance = tonumber(plyClearance) or 0

	--[[
	processTag — remplace toutes les occurrences {tag:N}…{/tag}.
	@param src string
	@param tag string "r"|"w"
	@return string
	]]
	local function processTag(src, tag)
		local openPrefix = "{" .. tag .. ":"
		local close = "{/" .. tag .. "}"
		local out = {}
		local i = 1
		local n = #src
		while i <= n do
			local s = string.find(src, openPrefix, i, true)
			if not s then
				out[#out + 1] = string.sub(src, i)
				break
			end
			out[#out + 1] = string.sub(src, i, s - 1)
			local after = s + #openPrefix
			local lvlEnd = string.find(src, "}", after, true)
			if not lvlEnd then
				out[#out + 1] = string.sub(src, s)
				break
			end
			local need = tonumber(string.sub(src, after, lvlEnd - 1)) or 0
			local contentStart = lvlEnd + 1
			local e = string.find(src, close, contentStart, true)
			if not e then
				out[#out + 1] = string.sub(src, s)
				break
			end
			local inner = string.sub(src, contentStart, e - 1)
			if reveal or plyClearance >= need then
				out[#out + 1] = inner
			elseif tag == "r" then
				out[#out + 1] = "[REDACTED]"
			else
				-- marqueur drawable client ({_w_} espaces {/_w_})
				local w = math.max(4, math.min(64, #inner))
				out[#out + 1] = "{_w_}" .. string.rep(" ", w) .. "{/_w_}"
			end
			i = e + #close
		end
		return table.concat(out)
	end

	text = processTag(text, "r")
	text = processTag(text, "w")
	return text
end

--[[ FilterDocForReader(doc, plyClearance, opts) -> doc copy
  opts.revealAll = true skips redaction (editeur)
  Redaction: balises {r:N}/{w:N} + legacy block.clearance
]]
function LD_Docs.FilterDocForReader(doc, plyClearance, opts)
	opts = opts or {}
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return nil end
	if opts.revealAll then return doc end
	plyClearance = tonumber(plyClearance) or 0
	local out = table.Copy(doc)
	if plyClearance < (out.clearance or 0) then
		out._sealed = true
		out.blocks = {
			LD_Docs.NewBlock("callout", {
				text = "Document scelle — clearance insuffisante (requis L" .. tostring(out.clearance) .. ").",
				tone = "warn",
			}),
		}
		return out
	end
	for _, b in ipairs(out.blocks or {}) do
		if b.type ~= "divider" and b.text then
			b.text = LD_Docs.ApplyInlineClearance(b.text, plyClearance, opts)
		end
		-- Legacy: accreditation par bloc
		local need = tonumber(b.clearance) or 0
		if need > plyClearance then
			if b.type == "image" then
				b.url = ""
				b.text = "[REDACTED · ACC." .. tostring(need) .. "]"
			elseif b.type ~= "divider" then
				b.text = LD_Docs.RedactText(b.text)
			end
			b._redacted = true
		end
	end
	return out
end

