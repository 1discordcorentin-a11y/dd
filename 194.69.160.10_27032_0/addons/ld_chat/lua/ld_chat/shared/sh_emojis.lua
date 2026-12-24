-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/shared/sh_emojis.lua
-- LD Chat · emoji / shortcode registry (+ custom materials/ld_chat/emojis)
LD_Chat = LD_Chat or {}

LD_Chat.EMOJI_FS_DIR = "materials/ld_chat/emojis/"
LD_Chat.EMOJI_MAT_DIR = "ld_chat/emojis/"

-- Builtins (Twemoji via web). Custom PNGs in materials/ld_chat/emojis override same id.
LD_Chat.Emojis = {
	-- Faces
	{ id = "smile", codes = { ":)", ":smile:" }, glyph = ":)" },
	{ id = "grin", codes = { ":D", ":grin:", ":laugh:" }, glyph = ":D" },
	{ id = "joy", codes = { ":joy:" }, glyph = "JOY" },
	{ id = "rofl", codes = { ":rofl:" }, glyph = "ROFL" },
	{ id = "wink", codes = { ";)", ":wink:" }, glyph = ";)" },
	{ id = "blush", codes = { ":blush:" }, glyph = "BLUSH" },
	{ id = "innocent", codes = { ":innocent:" }, glyph = "INNO" },
	{ id = "heart_eyes", codes = { ":heart_eyes:" }, glyph = "<3*" },
	{ id = "kiss", codes = { ":kiss:" }, glyph = "KISS" },
	{ id = "tongue", codes = { ":p", ":P", ":tongue:" }, glyph = ":P" },
	{ id = "zany", codes = { ":zany:" }, glyph = "ZANY" },
	{ id = "sunglasses", codes = { ":sunglasses:", ":cool:" }, glyph = "COOL" },
	{ id = "smirk", codes = { ":smirk:" }, glyph = "SMIRK" },
	{ id = "unamused", codes = { ":unamused:" }, glyph = "-_-" },
	{ id = "rolling_eyes", codes = { ":rolling_eyes:" }, glyph = "EYER" },
	{ id = "grimace", codes = { ":grimace:" }, glyph = "GRIM" },
	{ id = "relieved", codes = { ":relieved:" }, glyph = "REL" },
	{ id = "pensive", codes = { ":pensive:" }, glyph = "PEN" },
	{ id = "sleepy", codes = { ":sleepy:" }, glyph = "ZZZ" },
	{ id = "drool", codes = { ":drool:" }, glyph = "DROOL" },
	{ id = "sleeping", codes = { ":sleeping:" }, glyph = "SLEEP" },
	{ id = "mask", codes = { ":mask:" }, glyph = "MASK" },
	{ id = "sick", codes = { ":sick:" }, glyph = "SICK" },
	{ id = "hot", codes = { ":hot:" }, glyph = "HOT" },
	{ id = "cold", codes = { ":cold:" }, glyph = "COLD" },
	{ id = "woozy", codes = { ":woozy:" }, glyph = "WOOZY" },
	{ id = "dizzy", codes = { ":dizzy:" }, glyph = "DIZZY" },
	{ id = "exploding", codes = { ":exploding:" }, glyph = "BOOM" },
	{ id = "cowboy", codes = { ":cowboy:" }, glyph = "COWBOY" },
	{ id = "partying", codes = { ":partying:" }, glyph = "PARTY" },
	{ id = "disguise", codes = { ":disguise:" }, glyph = "DISG" },
	{ id = "sunglasses_nerd", codes = { ":nerd:" }, glyph = "NERD" },
	{ id = "monocle", codes = { ":monocle:" }, glyph = "MONO" },
	{ id = "confused", codes = { ":confused:" }, glyph = "???" },
	{ id = "worried", codes = { ":worried:" }, glyph = "WORRY" },
	{ id = "frown", codes = { ":frown:" }, glyph = "FROWN" },
	{ id = "sad", codes = { ":(", ":sad:", ":unhappy:" }, glyph = ":(" },
	{ id = "cry", codes = { ":cry:", ":'(" }, glyph = ":'(" },
	{ id = "sob", codes = { ":sob:" }, glyph = "SOB" },
	{ id = "scream", codes = { ":scream:" }, glyph = "AAH" },
	{ id = "fearful", codes = { ":fearful:" }, glyph = "FEAR" },
	{ id = "cold_sweat", codes = { ":cold_sweat:" }, glyph = "SWEAT" },
	{ id = "hushed", codes = { ":hushed:" }, glyph = "HUSH" },
	{ id = "astonished", codes = { ":astonished:" }, glyph = "WOW" },
	{ id = "flushed", codes = { ":flushed:" }, glyph = "FLUSH" },
	{ id = "pleading", codes = { ":pleading:" }, glyph = "PLS" },
	{ id = "yawning", codes = { ":yawning:" }, glyph = "YAWN" },
	{ id = "angry", codes = { ":angry:", ">:(" }, glyph = ">:(" },
	{ id = "rage", codes = { ":rage:" }, glyph = "RAGE" },
	{ id = "triumph", codes = { ":triumph:" }, glyph = "HMPH" },
	{ id = "shock", codes = { ":O", ":o", ":shock:", ":surprised:" }, glyph = ":O" },
	{ id = "thinking", codes = { ":thinking:" }, glyph = "HMM" },
	{ id = "shush", codes = { ":shush:" }, glyph = "SHH" },
	{ id = "hand_over_mouth", codes = { ":hand_over_mouth:" }, glyph = "OMG" },
	{ id = "salute", codes = { ":salute:" }, glyph = "SALUTE" },
	{ id = "facepalm", codes = { ":facepalm:" }, glyph = "FACE" },
	{ id = "shrug", codes = { ":shrug:" }, glyph = "SHRUG" },
	{ id = "melting", codes = { ":melting:" }, glyph = "MELT" },
	{ id = "peeking", codes = { ":peeking:" }, glyph = "PEEK" },
	-- Hands / body
	{ id = "thumbsup", codes = { ":thumbsup:", ":+1:" }, glyph = "+1" },
	{ id = "thumbsdown", codes = { ":thumbsdown:", ":-1:" }, glyph = "-1" },
	{ id = "ok", codes = { ":ok:", ":ok_hand:" }, glyph = "OK" },
	{ id = "clap", codes = { ":clap:" }, glyph = "CLAP" },
	{ id = "wave", codes = { ":wave:" }, glyph = "WAVE" },
	{ id = "raised_hands", codes = { ":raised_hands:" }, glyph = "RAISE" },
	{ id = "pray", codes = { ":pray:" }, glyph = "PRAY" },
	{ id = "muscle", codes = { ":muscle:" }, glyph = "MUSCLE" },
	{ id = "point_right", codes = { ":point_right:" }, glyph = ">>" },
	{ id = "point_left", codes = { ":point_left:" }, glyph = "<<" },
	{ id = "point_up", codes = { ":point_up:" }, glyph = "UP" },
	{ id = "point_down", codes = { ":point_down:" }, glyph = "DOWN" },
	{ id = "v", codes = { ":v:", ":peace:" }, glyph = "V" },
	{ id = "crossed_fingers", codes = { ":crossed_fingers:" }, glyph = "LUCK" },
	{ id = "handshake", codes = { ":handshake:" }, glyph = "SHAKE" },
	{ id = "writing", codes = { ":writing:" }, glyph = "WRITE" },
	{ id = "eyes", codes = { ":eyes:" }, glyph = "EYES" },
	{ id = "eye", codes = { ":eye:" }, glyph = "EYE" },
	{ id = "brain", codes = { ":brain:" }, glyph = "BRAIN" },
	{ id = "bone", codes = { ":bone:" }, glyph = "BONE" },
	{ id = "tooth", codes = { ":tooth:" }, glyph = "TOOTH" },
	-- Hearts / symbols
	{ id = "heart", codes = { "<3", ":heart:" }, glyph = "<3" },
	{ id = "orange_heart", codes = { ":orange_heart:" }, glyph = "HRT_O" },
	{ id = "yellow_heart", codes = { ":yellow_heart:" }, glyph = "HRT_Y" },
	{ id = "green_heart", codes = { ":green_heart:" }, glyph = "HRT_G" },
	{ id = "blue_heart", codes = { ":blue_heart:" }, glyph = "HRT_B" },
	{ id = "purple_heart", codes = { ":purple_heart:" }, glyph = "HRT_P" },
	{ id = "black_heart", codes = { ":black_heart:" }, glyph = "HRT_K" },
	{ id = "broken_heart", codes = { ":broken_heart:" }, glyph = "</3" },
	{ id = "sparkling_heart", codes = { ":sparkling_heart:" }, glyph = "*<3" },
	{ id = "two_hearts", codes = { ":two_hearts:" }, glyph = "2HRT" },
	{ id = "100", codes = { ":100:" }, glyph = "100" },
	{ id = "sparkles", codes = { ":sparkles:" }, glyph = "**" },
	{ id = "star", codes = { ":star:" }, glyph = "STAR" },
	{ id = "star2", codes = { ":star2:" }, glyph = "STAR2" },
	{ id = "boom", codes = { ":boom:" }, glyph = "BOOM" },
	{ id = "collision", codes = { ":collision:" }, glyph = "BANG" },
	{ id = "zap", codes = { ":zap:" }, glyph = "ZAP" },
	{ id = "fire", codes = { ":fire:" }, glyph = "FIRE" },
	{ id = "snowflake", codes = { ":snowflake:" }, glyph = "SNOW" },
	{ id = "droplet", codes = { ":droplet:" }, glyph = "DROP" },
	{ id = "sweat_drops", codes = { ":sweat_drops:" }, glyph = "DROP2" },
	{ id = "dash", codes = { ":dash:" }, glyph = "DASH" },
	{ id = "hole", codes = { ":hole:" }, glyph = "HOLE" },
	{ id = "warning", codes = { ":warning:" }, glyph = "WARN" },
	{ id = "no_entry", codes = { ":no_entry:" }, glyph = "STOP" },
	{ id = "x", codes = { ":x:" }, glyph = "X" },
	{ id = "check", codes = { ":check:", ":white_check_mark:" }, glyph = "OK!" },
	{ id = "question", codes = { ":question:" }, glyph = "?" },
	{ id = "exclamation", codes = { ":exclamation:" }, glyph = "!" },
	{ id = "speech", codes = { ":speech:" }, glyph = "SAY" },
	{ id = "thought", codes = { ":thought:" }, glyph = "THINK" },
	{ id = "anger", codes = { ":anger:" }, glyph = "ANGER" },
	-- Objects / game
	{ id = "skull", codes = { ":skull:" }, glyph = "SKULL" },
	{ id = "ghost", codes = { ":ghost:" }, glyph = "GHOST" },
	{ id = "alien", codes = { ":alien:" }, glyph = "ALIEN" },
	{ id = "robot", codes = { ":robot:" }, glyph = "ROBOT" },
	{ id = "poop", codes = { ":poop:" }, glyph = "POOP" },
	{ id = "clown", codes = { ":clown:" }, glyph = "CLOWN" },
	{ id = "money", codes = { ":money:" }, glyph = "$$$" },
	{ id = "gem", codes = { ":gem:" }, glyph = "GEM" },
	{ id = "crown", codes = { ":crown:" }, glyph = "CROWN" },
	{ id = "trophy", codes = { ":trophy:" }, glyph = "TROPHY" },
	{ id = "medal", codes = { ":medal:" }, glyph = "MEDAL" },
	{ id = "gun", codes = { ":gun:" }, glyph = "GUN" },
	{ id = "knife", codes = { ":knife:" }, glyph = "KNIFE" },
	{ id = "bomb", codes = { ":bomb:" }, glyph = "BOMB" },
	{ id = "shield", codes = { ":shield:" }, glyph = "SHIELD" },
	{ id = "hammer", codes = { ":hammer:" }, glyph = "HAMMER" },
	{ id = "wrench", codes = { ":wrench:" }, glyph = "WRENCH" },
	{ id = "gear", codes = { ":gear:" }, glyph = "GEAR" },
	{ id = "magnet", codes = { ":magnet:" }, glyph = "MAGNET" },
	{ id = "key", codes = { ":key:" }, glyph = "KEY" },
	{ id = "lock", codes = { ":lock:" }, glyph = "LOCK" },
	{ id = "unlock", codes = { ":unlock:" }, glyph = "UNLOCK" },
	{ id = "keycard", codes = { ":keycard:" }, glyph = "CARD" },
	{ id = "radio", codes = { ":radio:" }, glyph = "RADIO" },
	{ id = "satellite", codes = { ":satellite:" }, glyph = "SAT" },
	{ id = "computer", codes = { ":computer:" }, glyph = "PC" },
	{ id = "phone", codes = { ":phone:" }, glyph = "PHONE" },
	{ id = "battery", codes = { ":battery:" }, glyph = "BAT" },
	{ id = "bulb", codes = { ":bulb:" }, glyph = "BULB" },
	{ id = "flashlight", codes = { ":flashlight:" }, glyph = "FLASH" },
	{ id = "candle", codes = { ":candle:" }, glyph = "CANDLE" },
	{ id = "book", codes = { ":book:" }, glyph = "BOOK" },
	{ id = "memo", codes = { ":memo:" }, glyph = "MEMO" },
	{ id = "mag", codes = { ":mag:" }, glyph = "MAG" },
	{ id = "package", codes = { ":package:" }, glyph = "BOX" },
	{ id = "gift", codes = { ":gift:" }, glyph = "GIFT" },
	{ id = "balloon", codes = { ":balloon:" }, glyph = "BALL" },
	{ id = "tada", codes = { ":tada:" }, glyph = "TADA" },
	{ id = "coffee", codes = { ":coffee:" }, glyph = "COFFEE" },
	{ id = "beer", codes = { ":beer:" }, glyph = "BEER" },
	{ id = "pizza", codes = { ":pizza:" }, glyph = "PIZZA" },
	{ id = "hamburger", codes = { ":hamburger:" }, glyph = "BURGER" },
	{ id = "apple", codes = { ":apple:" }, glyph = "APPLE" },
	{ id = "cake", codes = { ":cake:" }, glyph = "CAKE" },
	-- Nature / animals
	{ id = "dog", codes = { ":dog:" }, glyph = "DOG" },
	{ id = "cat", codes = { ":cat:" }, glyph = "CAT" },
	{ id = "fox", codes = { ":fox:" }, glyph = "FOX" },
	{ id = "wolf", codes = { ":wolf:" }, glyph = "WOLF" },
	{ id = "bear", codes = { ":bear:" }, glyph = "BEAR" },
	{ id = "frog", codes = { ":frog:" }, glyph = "FROG" },
	{ id = "monkey", codes = { ":monkey:" }, glyph = "MONKEY" },
	{ id = "see_no_evil", codes = { ":see_no_evil:" }, glyph = "SEE" },
	{ id = "hear_no_evil", codes = { ":hear_no_evil:" }, glyph = "HEAR" },
	{ id = "speak_no_evil", codes = { ":speak_no_evil:" }, glyph = "SPEAK" },
	{ id = "snake", codes = { ":snake:" }, glyph = "SNAKE" },
	{ id = "dragon", codes = { ":dragon:" }, glyph = "DRAGON" },
	{ id = "bug", codes = { ":bug:" }, glyph = "BUG" },
	{ id = "spider", codes = { ":spider:" }, glyph = "SPIDER" },
	{ id = "web", codes = { ":web:" }, glyph = "WEB" },
	{ id = "sun", codes = { ":sun:" }, glyph = "SUN" },
	{ id = "moon", codes = { ":moon:" }, glyph = "MOON" },
	{ id = "cloud", codes = { ":cloud:" }, glyph = "CLOUD" },
	{ id = "rainbow", codes = { ":rainbow:" }, glyph = "RAIN" },
	-- SCP / site vibe
	{ id = "scp", codes = { ":scp:" }, glyph = "SCP" },
	{ id = "biohazard", codes = { ":biohazard:" }, glyph = "BIO" },
	{ id = "radioactive", codes = { ":radioactive:" }, glyph = "RAD" },
	{ id = "alert", codes = { ":alert:" }, glyph = "ALERT" },
	{ id = "siren", codes = { ":siren:" }, glyph = "SIREN" },
	{ id = "hospital", codes = { ":hospital:" }, glyph = "HOSP" },
	{ id = "syringe", codes = { ":syringe:" }, glyph = "SYR" },
	{ id = "pill", codes = { ":pill:" }, glyph = "PILL" },
	{ id = "dna", codes = { ":dna:" }, glyph = "DNA" },
	{ id = "microscope", codes = { ":microscope:" }, glyph = "MICRO" },
	{ id = "test_tube", codes = { ":test_tube:" }, glyph = "TUBE" },
	{ id = "door", codes = { ":door:" }, glyph = "DOOR" },
	{ id = "elevator", codes = { ":elevator:" }, glyph = "ELEV" },
	{ id = "construction", codes = { ":construction:" }, glyph = "WORK" },
	{ id = "police", codes = { ":police:" }, glyph = "POLICE" },
	{ id = "detective", codes = { ":detective:" }, glyph = "DET" },
	{ id = "military", codes = { ":military:", ":helmet:" }, glyph = "HELM" },
}

-- Picker categories (order = tab order). First id of each group flips the active cat.
LD_Chat.EmojiCategories = {
	{ id = "faces", label = "Visages" },
	{ id = "gestures", label = "Gestes" },
	{ id = "symbols", label = "Symboles" },
	{ id = "objects", label = "Objets" },
	{ id = "nature", label = "Nature" },
	{ id = "site", label = "Site" },
	{ id = "custom", label = "Custom" },
}

do
	local cur = "faces"
	local switchAt = {
		thumbsup = "gestures",
		heart = "symbols",
		skull = "objects",
		dog = "nature",
		scp = "site",
	}
	for _, e in ipairs(LD_Chat.Emojis) do
		if switchAt[e.id] then cur = switchAt[e.id] end
		if not e.cat then e.cat = cur end
	end
end

LD_Chat._EmojiLookup = nil
LD_Chat._EmojiById = nil
LD_Chat._CustomEmojiIds = {}

local function rebuildIndexes()
	local map, byId = {}, {}
	for _, e in ipairs(LD_Chat.Emojis) do
		byId[e.id] = e
		for _, code in ipairs(e.codes or {}) do
			map[string.lower(code)] = e
		end
	end
	LD_Chat._EmojiLookup = map
	LD_Chat._EmojiById = byId
	return map
end

function LD_Chat.GetEmojisByCategory(catId)
	local out = {}
	for _, e in ipairs(LD_Chat.Emojis or {}) do
		local cat = e.cat or (e.custom and "custom") or "faces"
		if cat == catId then
			out[#out + 1] = e
		end
	end
	return out
end

function LD_Chat.CategoryHasEmojis(catId)
	for _, e in ipairs(LD_Chat.Emojis or {}) do
		local cat = e.cat or (e.custom and "custom") or "faces"
		if cat == catId then return true end
	end
	return false
end

function LD_Chat.BuildEmojiLookup()
	return rebuildIndexes()
end

function LD_Chat.ResolveEmoji(code)
	local map = LD_Chat._EmojiLookup or rebuildIndexes()
	return map[string.lower(code or "")]
end

local function materialOk(mat)
	return mat and not mat:IsError()
end

local function tryMaterial(path)
	if not path or path == "" then return nil end
	local mat = Material(path, "smooth noclamp")
	if materialOk(mat) then return mat end
	mat = Material(path, "smooth")
	if materialOk(mat) then return mat end
	mat = Material(path)
	if materialOk(mat) then return mat end
	return nil
end

-- GMod often fails Material(addon png); copying into DATA + ../data/ is reliable
local function materialFromDataPng(id, fname)
	if not id or not fname then return nil end
	if not string.match(string.lower(fname), "%.png$") then return nil end

	local dataRel = "ld_chat/emojis/" .. id .. ".png"
	if not file.Exists(dataRel, "DATA") then
		local raw = file.Read(LD_Chat.EMOJI_FS_DIR .. fname, "GAME")
			or file.Read(LD_Chat.EMOJI_FS_DIR .. fname, "MOD")
		if not raw or raw == "" then return nil end
		file.CreateDir("ld_chat")
		file.CreateDir("ld_chat/emojis")
		file.Write(dataRel, raw)
	end

	return tryMaterial("../data/" .. dataRel)
end

function LD_Chat.GetEmojiMaterial(entry)
	if not CLIENT or not entry then return nil end
	if materialOk(entry._matObj) then
		return entry._matObj
	end

	local id = entry.id
	local fname = nil
	if entry.matPath then
		fname = string.match(entry.matPath, "([^/]+)$")
	end
	if (not fname or fname == "") and id then
		fname = id .. ".png"
	end

	-- 1) DATA mirror (most reliable for PNG)
	local mat = materialFromDataPng(id, fname)
	if mat then
		entry._matObj = mat
		return mat
	end

	-- 2) Direct materials/ paths
	local candidates = {
		entry.matPath,
		id and (LD_Chat.EMOJI_MAT_DIR .. id .. ".png") or nil,
		id and (LD_Chat.EMOJI_MAT_DIR .. id .. ".vtf") or nil,
		id and (LD_Chat.EMOJI_MAT_DIR .. id) or nil,
	}
	for _, path in ipairs(candidates) do
		if path then
			mat = tryMaterial(path)
			if mat then
				entry._matObj = mat
				entry.matPath = path
				return mat
			end
		end
	end

	return nil
end

-- Vector icons for every builtin (no text placeholders)
function LD_Chat.PaintEmojiFallback(id, x, y, size, alpha)
	if not CLIENT then return false end
	alpha = alpha or 255
	local s = size
	local t = math.max(1, math.floor(s * 0.07))
	local function col(r, g, b, a)
		surface.SetDrawColor(r, g, b, a or alpha)
	end
	local function face()
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.12, y + s * 0.12, s * 0.76, s * 0.76)
		col(194, 59, 59, math.floor(alpha * 0.35))
		surface.DrawOutlinedRect(x + s * 0.12, y + s * 0.12, s * 0.76, s * 0.76, t)
	end
	local function eyeDot(ex, ey)
		col(30, 30, 30)
		surface.DrawRect(x + s * ex, y + s * ey, s * 0.1, s * 0.12)
	end
	local function mouth(kind)
		col(30, 30, 30)
		if kind == "smile" then
			surface.DrawRect(x + s * 0.3, y + s * 0.58, s * 0.4, t)
			surface.DrawRect(x + s * 0.28, y + s * 0.52, t, s * 0.1)
			surface.DrawRect(x + s * 0.7, y + s * 0.52, t, s * 0.1)
		elseif kind == "sad" then
			surface.DrawRect(x + s * 0.3, y + s * 0.62, s * 0.4, t)
			surface.DrawRect(x + s * 0.28, y + s * 0.62, t, s * 0.1)
			surface.DrawRect(x + s * 0.7, y + s * 0.62, t, s * 0.1)
		elseif kind == "flat" then
			surface.DrawRect(x + s * 0.32, y + s * 0.6, s * 0.36, t)
		elseif kind == "open" then
			surface.DrawRect(x + s * 0.4, y + s * 0.55, s * 0.2, s * 0.18)
		elseif kind == "grin" then
			surface.DrawRect(x + s * 0.28, y + s * 0.55, s * 0.44, s * 0.14)
			col(236, 234, 230)
			surface.DrawRect(x + s * 0.32, y + s * 0.57, s * 0.36, s * 0.05)
		elseif kind == "tongue" then
			surface.DrawRect(x + s * 0.32, y + s * 0.55, s * 0.36, t)
			col(194, 59, 59)
			surface.DrawRect(x + s * 0.42, y + s * 0.58, s * 0.16, s * 0.16)
		end
	end

	if id == "smile" or id == "wink" then
		face()
		eyeDot(0.28, 0.32)
		if id == "wink" then
			col(30, 30, 30)
			surface.DrawRect(x + s * 0.58, y + s * 0.36, s * 0.14, t)
		else
			eyeDot(0.58, 0.32)
		end
		mouth("smile")
		return true
	elseif id == "grin" then
		face()
		eyeDot(0.28, 0.3)
		eyeDot(0.58, 0.3)
		mouth("grin")
		return true
	elseif id == "tongue" then
		face()
		eyeDot(0.28, 0.32)
		eyeDot(0.58, 0.32)
		mouth("tongue")
		return true
	elseif id == "sad" or id == "cry" then
		face()
		eyeDot(0.28, 0.34)
		eyeDot(0.58, 0.34)
		mouth("sad")
		if id == "cry" then
			col(59, 111, 160)
			surface.DrawRect(x + s * 0.3, y + s * 0.48, t, s * 0.14)
			surface.DrawRect(x + s * 0.62, y + s * 0.48, t, s * 0.14)
		end
		return true
	elseif id == "angry" then
		face()
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.22, y + s * 0.28, s * 0.2, t)
		surface.DrawRect(x + s * 0.58, y + s * 0.28, s * 0.2, t)
		eyeDot(0.28, 0.36)
		eyeDot(0.58, 0.36)
		mouth("flat")
		return true
	elseif id == "shock" then
		face()
		eyeDot(0.28, 0.3)
		eyeDot(0.58, 0.3)
		mouth("open")
		return true
	elseif id == "heart" then
		col(194, 59, 59)
		draw.NoTexture()
		surface.DrawPoly({
			{ x = x + s * 0.5, y = y + s * 0.82 },
			{ x = x + s * 0.12, y = y + s * 0.4 },
			{ x = x + s * 0.32, y = y + s * 0.18 },
			{ x = x + s * 0.5, y = y + s * 0.32 },
			{ x = x + s * 0.68, y = y + s * 0.18 },
			{ x = x + s * 0.88, y = y + s * 0.4 },
		})
		surface.DrawRect(x + s * 0.18, y + s * 0.22, s * 0.26, s * 0.22)
		surface.DrawRect(x + s * 0.56, y + s * 0.22, s * 0.26, s * 0.22)
		return true
	elseif id == "thumbsup" or id == "thumbsdown" then
		col(236, 234, 230)
		local flip = id == "thumbsdown"
		local y0 = flip and (y + s * 0.2) or (y + s * 0.28)
		surface.DrawRect(x + s * 0.38, y0, s * 0.36, s * 0.42)
		surface.DrawRect(x + s * 0.28, y0 + s * 0.08, s * 0.14, s * 0.28)
		col(194, 59, 59)
		if flip then
			surface.DrawRect(x + s * 0.22, y + s * 0.55, s * 0.2, s * 0.28)
		else
			surface.DrawRect(x + s * 0.22, y + s * 0.12, s * 0.2, s * 0.28)
		end
		return true
	elseif id == "fire" then
		col(194, 59, 59)
		draw.NoTexture()
		surface.DrawPoly({
			{ x = x + s * 0.5, y = y + s * 0.08 },
			{ x = x + s * 0.78, y = y + s * 0.42 },
			{ x = x + s * 0.7, y = y + s * 0.85 },
			{ x = x + s * 0.3, y = y + s * 0.85 },
			{ x = x + s * 0.22, y = y + s * 0.42 },
		})
		col(196, 168, 140)
		surface.DrawPoly({
			{ x = x + s * 0.5, y = y + s * 0.35 },
			{ x = x + s * 0.62, y = y + s * 0.55 },
			{ x = x + s * 0.5, y = y + s * 0.78 },
			{ x = x + s * 0.38, y = y + s * 0.55 },
		})
		return true
	elseif id == "ok" then
		col(194, 59, 59)
		surface.DrawOutlinedRect(x + s * 0.14, y + s * 0.14, s * 0.72, s * 0.72, math.max(2, t + 1))
		col(236, 234, 230)
		-- OK hand: circle + finger stubs
		surface.DrawRect(x + s * 0.38, y + s * 0.3, s * 0.24, s * 0.24)
		surface.DrawRect(x + s * 0.3, y + s * 0.52, s * 0.1, s * 0.22)
		surface.DrawRect(x + s * 0.42, y + s * 0.54, s * 0.1, s * 0.24)
		surface.DrawRect(x + s * 0.54, y + s * 0.52, s * 0.1, s * 0.22)
		return true
	elseif id == "eyes" or id == "eye" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.08, y + s * 0.32, s * 0.36, s * 0.36)
		surface.DrawRect(x + s * 0.56, y + s * 0.32, s * 0.36, s * 0.36)
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.18, y + s * 0.4, s * 0.16, s * 0.2)
		surface.DrawRect(x + s * 0.66, y + s * 0.4, s * 0.16, s * 0.2)
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.22, y + s * 0.46, s * 0.08, s * 0.1)
		surface.DrawRect(x + s * 0.7, y + s * 0.46, s * 0.08, s * 0.1)
		return true
	elseif id == "thinking" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.2, y + s * 0.12, s * 0.6, s * 0.55)
		col(194, 59, 59, math.floor(alpha * 0.5))
		surface.DrawOutlinedRect(x + s * 0.2, y + s * 0.12, s * 0.6, s * 0.55, t)
		eyeDot(0.32, 0.28)
		eyeDot(0.55, 0.28)
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.35, y + s * 0.48, s * 0.28, t)
		-- thought dots
		col(196, 168, 140)
		surface.DrawRect(x + s * 0.62, y + s * 0.72, s * 0.1, s * 0.1)
		surface.DrawRect(x + s * 0.74, y + s * 0.8, s * 0.08, s * 0.08)
		return true
	elseif id == "clap" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.12, y + s * 0.28, s * 0.28, s * 0.48)
		surface.DrawRect(x + s * 0.6, y + s * 0.28, s * 0.28, s * 0.48)
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.36, y + s * 0.4, s * 0.28, s * 0.22)
		return true
	elseif id == "skull" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.18, y + s * 0.12, s * 0.64, s * 0.55)
		surface.DrawRect(x + s * 0.28, y + s * 0.6, s * 0.44, s * 0.22)
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.28, y + s * 0.32, s * 0.16, s * 0.18)
		surface.DrawRect(x + s * 0.56, y + s * 0.32, s * 0.16, s * 0.18)
		surface.DrawRect(x + s * 0.44, y + s * 0.5, s * 0.12, s * 0.1)
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.32, y + s * 0.7, s * 0.08, t)
		surface.DrawRect(x + s * 0.46, y + s * 0.7, s * 0.08, t)
		surface.DrawRect(x + s * 0.6, y + s * 0.7, s * 0.08, t)
		return true
	elseif id == "scp" then
		col(194, 59, 59)
		surface.DrawOutlinedRect(x + s * 0.12, y + s * 0.12, s * 0.76, s * 0.76, t)
		draw.NoTexture()
		surface.DrawPoly({
			{ x = x + s * 0.5, y = y + s * 0.2 },
			{ x = x + s * 0.38, y = y + s * 0.42 },
			{ x = x + s * 0.62, y = y + s * 0.42 },
		})
		surface.DrawPoly({
			{ x = x + s * 0.28, y = y + s * 0.68 },
			{ x = x + s * 0.46, y = y + s * 0.5 },
			{ x = x + s * 0.42, y = y + s * 0.74 },
		})
		surface.DrawPoly({
			{ x = x + s * 0.72, y = y + s * 0.68 },
			{ x = x + s * 0.54, y = y + s * 0.5 },
			{ x = x + s * 0.58, y = y + s * 0.74 },
		})
		return true
	elseif id == "radio" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.3, y + s * 0.32, s * 0.4, s * 0.5)
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.42, y + s * 0.1, t, s * 0.22)
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.36, y + s * 0.42, s * 0.28, t)
		surface.DrawRect(x + s * 0.36, y + s * 0.52, s * 0.28, t)
		return true
	elseif id == "lock" then
		col(196, 168, 140)
		surface.DrawOutlinedRect(x + s * 0.3, y + s * 0.18, s * 0.4, s * 0.28, math.max(2, t))
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.24, y + s * 0.4, s * 0.52, s * 0.42)
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.44, y + s * 0.52, s * 0.12, s * 0.18)
		return true
	elseif id == "alert" then
		col(194, 59, 59)
		draw.NoTexture()
		surface.DrawPoly({
			{ x = x + s * 0.5, y = y + s * 0.1 },
			{ x = x + s * 0.9, y = y + s * 0.88 },
			{ x = x + s * 0.1, y = y + s * 0.88 },
		})
		col(30, 30, 30)
		surface.DrawRect(x + s * 0.46, y + s * 0.36, s * 0.08, s * 0.28)
		surface.DrawRect(x + s * 0.46, y + s * 0.7, s * 0.08, s * 0.08)
		return true
	elseif id == "keycard" then
		col(236, 234, 230)
		surface.DrawRect(x + s * 0.12, y + s * 0.28, s * 0.76, s * 0.44)
		col(194, 59, 59)
		surface.DrawRect(x + s * 0.12, y + s * 0.28, s * 0.76, s * 0.1)
		col(196, 168, 140)
		surface.DrawRect(x + s * 0.2, y + s * 0.46, s * 0.18, s * 0.14)
		return true
	end
	return false
end

function LD_Chat.DrawEmoji(entry, x, y, size, alpha)
	if not entry then return end
	alpha = alpha or 255
	local id = entry.id

	-- 1) Addon custom PNG/VTF
	if entry.matPath or entry.custom then
		local mat = LD_Chat.GetEmojiMaterial(entry)
		if mat then
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, alpha)
			surface.DrawTexturedRect(x, y, size, size)
			return
		end
	end

	-- 2) Twemoji CDN cache (client)
	if CLIENT and LD_Chat.GetWebEmojiMaterial then
		local wmat = LD_Chat.GetWebEmojiMaterial(id)
		if wmat then
			surface.SetMaterial(wmat)
			surface.SetDrawColor(255, 255, 255, alpha)
			surface.DrawTexturedRect(x, y, size, size)
			return
		end
		if LD_Chat.PrefetchWebEmoji then
			LD_Chat.PrefetchWebEmoji(id)
		end
	end

	-- 3) Vector fallback while downloading / offline
	if LD_Chat.PaintEmojiFallback(id, x, y, size, alpha) then
		return
	end

	surface.SetDrawColor(172, 168, 162, alpha)
	surface.DrawOutlinedRect(x + size * 0.2, y + size * 0.2, size * 0.6, size * 0.6, 1)
end

function LD_Chat.EmojiFileExists(fname)
	return file.Exists(LD_Chat.EMOJI_FS_DIR .. fname, "GAME")
		or file.Exists(LD_Chat.EMOJI_FS_DIR .. fname, "MOD")
end

-- Drop PNG/VTF into materials/ld_chat/emojis → shortcode :filename:
function LD_Chat.ScanCustomEmojis()
	local found = {}
	for _, path in ipairs({ "GAME", "MOD" }) do
		local files = file.Find(LD_Chat.EMOJI_FS_DIR .. "*", path) or {}
		for _, fname in ipairs(files) do
			found[fname] = true
		end
	end

	local customIds = {}
	for fname in pairs(found) do
		local base, ext = string.match(string.lower(fname), "^([%w_%-]+)%.([%w]+)$")
		if base and (ext == "png" or ext == "vtf") then
			customIds[base] = true
			-- Keep original filename casing for Material path
			local matPath = LD_Chat.EMOJI_MAT_DIR .. fname
			local existing = (LD_Chat._EmojiById or rebuildIndexes())[base]
			if existing then
				existing.matPath = matPath
				existing._matObj = nil
				existing.custom = true
				local has = false
				for _, c in ipairs(existing.codes or {}) do
					if string.lower(c) == (":" .. base .. ":") then has = true break end
				end
				if not has then
					existing.codes = existing.codes or {}
					existing.codes[#existing.codes + 1] = ":" .. base .. ":"
				end
			else
				LD_Chat.Emojis[#LD_Chat.Emojis + 1] = {
					id = base,
					codes = { ":" .. base .. ":" },
					matPath = matPath,
					custom = true,
					cat = "custom",
					glyph = string.upper(base),
				}
			end
		end
	end

	LD_Chat._CustomEmojiIds = customIds
	rebuildIndexes()
	return customIds
end

function LD_Chat.AddCustomEmojisToFastDL()
	if not SERVER then return 0 end
	local found = {}
	for _, path in ipairs({ "GAME", "MOD" }) do
		local files = file.Find(LD_Chat.EMOJI_FS_DIR .. "*", path) or {}
		for _, fname in ipairs(files) do found[fname] = true end
	end
	local n = 0
	for fname in pairs(found) do
		local lower = string.lower(fname)
		if string.match(lower, "%.png$")
			or string.match(lower, "%.vtf$")
			or string.match(lower, "%.vmt$") then
			resource.AddFile(LD_Chat.EMOJI_FS_DIR .. fname)
			n = n + 1
		end
	end
	return n
end

local function emojisEnabled()
	if LD_Chat.ServerCfg and LD_Chat.ServerCfg.EnableEmojis == false then return false end
	if LD_Chat.Config and LD_Chat.Config.EnableEmojis == false then return false end
	return true
end

function LD_Chat.SplitByEmoji(text)
	if not text or text == "" then return {} end
	if not emojisEnabled() then
		return { { type = "text", text = text } }
	end

	local map = LD_Chat._EmojiLookup or rebuildIndexes()
	local codes = {}
	for code in pairs(map) do
		codes[#codes + 1] = code
	end
	table.sort(codes, function(a, b) return #a > #b end)

	local lower = string.lower(text)
	local out = {}
	local i = 1
	local n = #text
	local bufStart = 1

	local function flushText(to)
		if to >= bufStart then
			local chunk = string.sub(text, bufStart, to)
			if chunk ~= "" then
				out[#out + 1] = { type = "text", text = chunk }
			end
		end
	end

	while i <= n do
		local matched = false
		for _, code in ipairs(codes) do
			local len = #code
			if i + len - 1 <= n and string.sub(lower, i, i + len - 1) == code then
				flushText(i - 1)
				out[#out + 1] = { type = "emoji", emoji = map[code], code = code }
				i = i + len
				bufStart = i
				matched = true
				break
			end
		end
		if not matched then
			i = i + 1
		end
	end
	flushText(n)
	return out
end

function LD_Chat.ApplyEmojis(text)
	if not text or text == "" then return text end
	if LD_Chat.Config and LD_Chat.Config.EnableEmojis == false then return text end

	local parts = LD_Chat.SplitByEmoji(text)
	local out = {}
	for _, p in ipairs(parts) do
		if p.type == "emoji" and p.emoji then
			if p.emoji.glyph and p.emoji.glyph ~= "" then
				out[#out + 1] = p.emoji.glyph
			else
				out[#out + 1] = ":" .. p.emoji.id .. ":"
			end
		else
			out[#out + 1] = p.text or ""
		end
	end
	return table.concat(out)
end

rebuildIndexes()
LD_Chat.ScanCustomEmojis()

if CLIENT then
	hook.Add("InitPostEntity", "LD_Chat_ScanEmojis", function()
		LD_Chat.ScanCustomEmojis()
	end)
end

