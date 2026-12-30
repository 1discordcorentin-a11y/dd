-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/utils_cl.lua
---@param channel number # Color component in the 0..255 range
---@return number # Linear component in the 0..1 range
local function toLinear(channel)
	local c = channel / 255

	if c <= 0.03928 then
		return c / 12.92
	end

	return ((c + 0.055) / 1.055) ^ 2.4
end

---@param c number # Linear component in the 0..1 range
---@return integer # Color component in the 0..255 range
local function toSrgb(c)
	local s

	if c <= 0.0031308 then
		s = 12.92 * c
	else
		s = 1.055 * c ^ (1 / 2.4) - 0.055
	end

	return math.Round(s * 255)
end

---@param clr Color # Any color, usually a text or foreground color
---@return number # Relative luminance in the 0..1 range
local function luminance(clr)
	return 0.2126 * toLinear(clr.r) + 0.7152 * toLinear(clr.g) + 0.0722 * toLinear(clr.b)
end

---Returns how much a color blends with a background color, relative to the threshold.
---
---The raw contrast ratio of two colors goes from 1 (identical colors) to 21 (black against white).
---Dividing it by the threshold maps "exactly at the threshold" to 1, so the result reads as:
---below 1 - blends, worse than the threshold
---1 - exactly at the threshold
---above 1 - readable
---
---With the default threshold of 1.5, white on black: identical colors return 0.67, gray 128 on black
---returns 3.5, white on black returns 14. Accessibility guidelines recommend a contrast ratio of at
---least 3 for large text and 4.5 for body text, so pass that as the threshold for those checks.
---@param fgClr Color # Foreground color
---@param bgClr Color # Background color
---@param threshold? number # Minimum readable contrast ratio, 1.5 by default
---@return number # Ratio to the threshold, below 1 means fgClr blends with bgClr
function ReScoreboard:colorBlendsWith(fgClr, bgClr, threshold)
	threshold = threshold or 1.5

	local fgLuminance, bgLuminance = luminance(fgClr), luminance(bgClr)

	if fgLuminance < bgLuminance then
		fgLuminance, bgLuminance = bgLuminance, fgLuminance
	end

	return ((fgLuminance + 0.05) / (bgLuminance + 0.05)) / threshold
end

---Returns a color that is guaranteed to stand out against bgClr, for use as a shadow or outline.
---
---Unlike plain black or white, the result is a tint of bgClr itself: its luminance is solved from the
---threshold, so the contrast ratio against bgClr is always at least the threshold, whatever the actual
---background color is. The direction is picked away from fgClr, so the shadow never sits next to the
---text color. Because scaling linear channels keeps the hue, a warm dark background yields a warm,
---almost black shadow instead of a neutral one.
---
---When the background sits close to mid gray, neither direction can reach the threshold, and the nearest
---extreme (black or white) is returned instead - that is the best contrast it can possibly have.
---
---Allocates a new Color on every call, so cache the result instead of calling it from Paint.
---@param fgClr Color # Foreground color the shadow is drawn around
---@param bgClr Color # Background color the text sits on
---@param threshold? number # Contrast ratio the result must reach against bgClr, 4.5 by default
---@return Color # Darker or lighter tint of bgClr, never bgClr itself
function ReScoreboard:colorContrast(fgClr, bgClr, threshold)
	threshold = threshold or 4.5

	local fgLuminance, bgLuminance = luminance(fgClr), luminance(bgClr)

	-- solve (target + 0.05) / (bgLuminance + 0.05) = threshold for the luminance the shadow needs
	local darkerTarget = (bgLuminance + 0.05) / threshold - 0.05
	local lighterTarget = threshold * (bgLuminance + 0.05) - 0.05

	local target

	if fgLuminance > bgLuminance then
		-- the text is lighter than the background, so the shadow has to go darker
		target = darkerTarget >= 0 and darkerTarget or lighterTarget
	else
		target = lighterTarget <= 1 and lighterTarget or darkerTarget
	end

	target = math.Clamp(target, 0, 1)

	local r, g, b

	if target < bgLuminance then
		-- scaling every linear channel keeps the hue and scales the luminance by the same factor
		local factor = target / bgLuminance

		r = toSrgb(toLinear(bgClr.r) * factor)
		g = toSrgb(toLinear(bgClr.g) * factor)
		b = toSrgb(toLinear(bgClr.b) * factor)
	else
		-- mixing toward white in linear space keeps the hue and adds (1 - bgLuminance) of headroom
		local factor = (target - bgLuminance) / (1 - bgLuminance)
		local rLinear, gLinear, bLinear = toLinear(bgClr.r), toLinear(bgClr.g), toLinear(bgClr.b)

		r = toSrgb(rLinear + (1 - rLinear) * factor)
		g = toSrgb(gLinear + (1 - gLinear) * factor)
		b = toSrgb(bLinear + (1 - bLinear) * factor)
	end

	return Color(r, g, b)
end

-- HACK: fuck it, global delay
local lastSay = 0.0

---@param msg string
---@diagnostic disable-next-line: unused
function ReScoreboard:say(msg)
	if (lastSay + 1) > CurTime() then
		return
	end

	lastSay = CurTime()

	if CustomChat then
		net.Start("customchat.say", false)
		net.WriteString(CustomChat.ToJSON({
			channel = "global",
			text = msg,
		}))
		net.SendToServer()
	else
		RunConsoleCommand("say", msg)
	end
end

---@param msgs string[]
function ReScoreboard:sayRandom(msgs)
	self:say(msgs[math.random(#msgs)])
end

---@param msg string
---@param ply Player
---@return string
function ReScoreboard:formatSay(msg, ply)
	return msg:Replace("{nick}", ply:Nick())
end

---@param msg string
---@param ply Player
function ReScoreboard:sayFormatted(msg, ply)
	self:say(self:formatSay(msg, ply))
end

---@param msgs string[]
---@param ply Player
function ReScoreboard:sayRandomFormatted(msgs, ply)
	self:say(self:formatSay(msgs[math.random(#msgs)], ply))
end

