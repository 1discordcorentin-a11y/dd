-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_emoji_web.lua
-- LD Chat · Twemoji CDN cache (styled icons via web, stored in DATA)
LD_Chat = LD_Chat or {}

-- Twemoji 14 72x72 codepoints (jsDelivr)
LD_Chat.EmojiTwemoji = {
	-- Faces
	smile = "1f642",
	grin = "1f600",
	joy = "1f602",
	rofl = "1f923",
	wink = "1f609",
	blush = "1f60a",
	innocent = "1f607",
	heart_eyes = "1f60d",
	kiss = "1f618",
	tongue = "1f61b",
	zany = "1f92a",
	sunglasses = "1f60e",
	smirk = "1f60f",
	unamused = "1f612",
	rolling_eyes = "1f644",
	grimace = "1f62c",
	relieved = "1f60c",
	pensive = "1f614",
	sleepy = "1f62a",
	drool = "1f924",
	sleeping = "1f634",
	mask = "1f637",
	sick = "1f912",
	hot = "1f975",
	cold = "1f976",
	woozy = "1f974",
	dizzy = "1f635",
	exploding = "1f92f",
	cowboy = "1f920",
	partying = "1f973",
	disguise = "1f978",
	sunglasses_nerd = "1f913",
	monocle = "1f9d0",
	confused = "1f615",
	worried = "1f61f",
	frown = "1f641",
	sad = "1f641",
	cry = "1f622",
	sob = "1f62d",
	scream = "1f631",
	fearful = "1f628",
	cold_sweat = "1f630",
	hushed = "1f62f",
	astonished = "1f632",
	flushed = "1f633",
	pleading = "1f97a",
	yawning = "1f971",
	angry = "1f620",
	rage = "1f621",
	triumph = "1f624",
	shock = "1f62e",
	thinking = "1f914",
	shush = "1f92b",
	hand_over_mouth = "1f92d",
	salute = "1fae1",
	facepalm = "1f926",
	shrug = "1f937",
	melting = "1fae0",
	peeking = "1fae3",
	-- Hands / body
	thumbsup = "1f44d",
	thumbsdown = "1f44e",
	ok = "1f44c",
	clap = "1f44f",
	wave = "1f44b",
	raised_hands = "1f64c",
	pray = "1f64f",
	muscle = "1f4aa",
	point_right = "1f449",
	point_left = "1f448",
	point_up = "1f446",
	point_down = "1f447",
	v = "270c",
	crossed_fingers = "1f91e",
	handshake = "1f91d",
	writing = "270d",
	eyes = "1f440",
	eye = "1f441",
	brain = "1f9e0",
	bone = "1f9b4",
	tooth = "1f9b7",
	-- Hearts / symbols
	heart = "2764",
	orange_heart = "1f9e1",
	yellow_heart = "1f49b",
	green_heart = "1f49a",
	blue_heart = "1f499",
	purple_heart = "1f49c",
	black_heart = "1f5a4",
	broken_heart = "1f494",
	sparkling_heart = "1f496",
	two_hearts = "1f495",
	["100"] = "1f4af",
	sparkles = "2728",
	star = "2b50",
	star2 = "1f31f",
	boom = "1f4a5",
	collision = "1f4a5",
	zap = "26a1",
	fire = "1f525",
	snowflake = "2744",
	droplet = "1f4a7",
	sweat_drops = "1f4a6",
	dash = "1f4a8",
	hole = "1f573",
	warning = "26a0",
	alert = "26a0",
	no_entry = "26d4",
	x = "274c",
	check = "2705",
	question = "2753",
	exclamation = "2757",
	speech = "1f4ac",
	thought = "1f4ad",
	anger = "1f4a2",
	-- Objects / game
	skull = "1f480",
	ghost = "1f47b",
	alien = "1f47d",
	robot = "1f916",
	poop = "1f4a9",
	clown = "1f921",
	money = "1f4b0",
	gem = "1f48e",
	crown = "1f451",
	trophy = "1f3c6",
	medal = "1f3c5",
	gun = "1f52b",
	knife = "1f52a",
	bomb = "1f4a3",
	shield = "1f6e1",
	hammer = "1f528",
	wrench = "1f527",
	gear = "2699",
	magnet = "1f9f2",
	key = "1f511",
	lock = "1f512",
	unlock = "1f513",
	keycard = "1f3ab",
	radio = "1f4e1",
	satellite = "1f4e1",
	computer = "1f4bb",
	phone = "1f4f1",
	battery = "1f50b",
	bulb = "1f4a1",
	flashlight = "1f526",
	candle = "1f56f",
	book = "1f4d6",
	memo = "1f4dd",
	mag = "1f50d",
	package = "1f4e6",
	gift = "1f381",
	balloon = "1f388",
	tada = "1f389",
	coffee = "2615",
	beer = "1f37a",
	pizza = "1f355",
	hamburger = "1f354",
	apple = "1f34e",
	cake = "1f370",
	-- Nature / animals
	dog = "1f436",
	cat = "1f431",
	fox = "1f98a",
	wolf = "1f43a",
	bear = "1f43b",
	frog = "1f438",
	monkey = "1f435",
	see_no_evil = "1f648",
	hear_no_evil = "1f649",
	speak_no_evil = "1f64a",
	snake = "1f40d",
	dragon = "1f409",
	bug = "1f41b",
	spider = "1f577",
	web = "1f578",
	sun = "2600",
	moon = "1f319",
	cloud = "2601",
	rainbow = "1f308",
	-- SCP / site
	scp = "2623",
	biohazard = "2623",
	radioactive = "2622",
	siren = "1f6a8",
	hospital = "1f3e5",
	syringe = "1f489",
	pill = "1f48a",
	dna = "1f9ec",
	microscope = "1f52c",
	test_tube = "1f9ea",
	door = "1f6aa",
	elevator = "1f6d7",
	construction = "1f6a7",
	police = "1f46e",
	detective = "1f575",
	military = "26d1",
}

local DATA_DIR = "ld_chat/emojis/web/"
local pending = {}
local ready = {}

local function dataPath(id)
	return DATA_DIR .. id .. ".png"
end

local function matPath(id)
	return "../data/" .. dataPath(id)
end

local function loadMat(id)
	if not file.Exists(dataPath(id), "DATA") then return nil end
	local mat = Material(matPath(id), "smooth noclamp")
	if mat and not mat:IsError() then return mat end
	mat = Material(matPath(id), "smooth")
	if mat and not mat:IsError() then return mat end
	mat = Material(matPath(id))
	if mat and not mat:IsError() then return mat end
	if file.Exists(dataPath(id), "DATA") then return mat end
	return nil
end

function LD_Chat.GetWebEmojiMaterial(id)
	if not id then return nil end
	if ready[id] and not ready[id]:IsError() then
		return ready[id]
	end
	local mat = loadMat(id)
	if mat then
		ready[id] = mat
		return mat
	end
	return nil
end

function LD_Chat.PrefetchWebEmoji(id)
	if not id or not LD_Chat.EmojiTwemoji[id] then return end
	if LD_Chat.GetWebEmojiMaterial(id) then return end
	if pending[id] then return end

	pending[id] = true
	local code = LD_Chat.EmojiTwemoji[id]
	local urls = {
		string.format("https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/%s.png", code),
		string.format("https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/%s-fe0f.png", code),
		string.format("https://cdnjs.cloudflare.com/ajax/libs/twemoji/14.0.2/72x72/%s.png", code),
	}

	local function saveBody(body)
		file.CreateDir("ld_chat")
		file.CreateDir("ld_chat/emojis")
		file.CreateDir("ld_chat/emojis/web")
		file.Write(dataPath(id), body)
		ready[id] = loadMat(id)
		hook.Run("LD_Chat_WebEmojiReady", id)
	end

	local function try(i)
		if i > #urls then
			pending[id] = nil
			return
		end
		http.Fetch(urls[i], function(body, _, _, codeHttp)
			if codeHttp == 200 and body and #body >= 32 then
				pending[id] = nil
				saveBody(body)
			else
				try(i + 1)
			end
		end, function()
			try(i + 1)
		end)
	end
	try(1)
end

-- Prefetch only a list of ids (category open / visible messages). Never bulk-load all.
function LD_Chat.PrefetchWebEmojiList(ids)
	if not istable(ids) then return end
	for i, id in ipairs(ids) do
		timer.Simple((i - 1) * 0.035, function()
			LD_Chat.PrefetchWebEmoji(id)
		end)
	end
end

-- Legacy no-op: do not download the full pack at once
function LD_Chat.PrefetchAllWebEmojis()
end

