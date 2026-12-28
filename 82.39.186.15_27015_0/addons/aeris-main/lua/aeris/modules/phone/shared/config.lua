-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/shared/config.lua
Aeris.Phone.Config = Aeris.Phone.Config or {}

local CFG = Aeris.Phone.Config

CFG.Weapon = "aeris_phone"
CFG.Model = "models/aeris/phone/phone.mdl"
CFG.BindConVar = "aeris_phone_key"
CFG.DisplayMaterial = "models/aeris/phone/phone_display"
CFG.EyesMaterial = "models/aeris/phone/phone_eyes"

CFG.Hold = {
	Slant = 45,
	Down = 4.7,
	Right = 1.9,
	Back = 1.7,
}

CFG.NumberDigits = 6
CFG.MaxContacts = 60
CFG.MaxNameLength = 24
CFG.MaxMessageLength = 240
CFG.HistorySize = 400
CFG.RetentionDays = 30
CFG.ShareDistance = 200
CFG.ShareTimeout = 20

CFG.RingTime = 25
CFG.RingLevel = 65

CFG.EmergencyCooldown = 60
CFG.EmergencyReasons = {"Vol", "Agression", "Blessé", "Accident", "Combat illégal", "Autre"}

CFG.Photo = {
	Width = 600,
	Height = 800,
	Quality = 82,
	ThumbWidth = 150,
	ThumbHeight = 200,
	MaxBytes = 180000,
	ChunkBytes = 24000,
	ChunkDelay = 0.08,
	MaxLocal = 60,
	MaxStored = 2000,
	Folder = "aeris_phone",
	MinFOV = 18,
	MaxFOV = 75,
	SelfieFOV = 62,
	AvatarSize = 160,
}

CFG.Editor = {
	Colors = {
		Color(255, 255, 255), Color(24, 26, 34), Color(238, 62, 62), Color(255, 140, 40), Color(255, 212, 58),
		Color(66, 200, 96), Color(52, 152, 240), Color(140, 92, 246), Color(255, 120, 186),
	},
	Brushes = {4, 8, 16, 30},
	TextSizes = {22, 32, 46, 64},
	MaxTextLength = 60,
}

CFG.Social = {
	Name = "Roucoo",
	MaxPostLength = 280,
	MaxCommentLength = 140,
	MaxBioLength = 100,
	MaxSearchLength = 24,
	PageSize = 10,
	RowsPerPage = 20,
	StoryHours = 24,
	StorySeconds = 6,
	MaxStories = 10,
	MaxFollowing = 500,
	MaxFriends = 100,
	PostDays = 60,
	NoticeDays = 14,
	MaxNotices = 40,
	Limits = {
		READ = {count = 60, seconds = 30},
		PUBLISH = {count = 6, seconds = 600},
		STORY = {count = 6, seconds = 600},
		COMMENT = {count = 10, seconds = 60},
		LIKE = {count = 40, seconds = 60},
		FOLLOW = {count = 30, seconds = 60},
		FRIEND = {count = 20, seconds = 60},
		BLOCK = {count = 20, seconds = 60},
		EDIT = {count = 10, seconds = 300},
		REPORT = {count = 5, seconds = 300},
	},
}

CFG.Cases = {
	{name = "Motisma", color = Color(255, 127, 91)},
	{name = "Poké Ball", color = Color(238, 59, 59)},
	{name = "Super Ball", color = Color(47, 127, 224)},
	{name = "Hyper Ball", color = Color(43, 44, 51)},
	{name = "Master Ball", color = Color(122, 63, 192)},
	{name = "Pikachu", color = Color(255, 212, 58)},
	{name = "Évoli", color = Color(185, 121, 63)},
	{name = "Ectoplasma", color = Color(107, 74, 160)},
	{name = "Sakura", color = Color(255, 179, 204)},
	{name = "Océan", color = Color(43, 166, 232)},
	{name = "Nuit étoilée", color = Color(38, 40, 110)},
	{name = "Carbone", color = Color(44, 47, 54)},
}

CFG.Wallpapers = {
	{name = "Motisma", top = Color(255, 138, 92), bottom = Color(214, 54, 96)},
	{name = "Lagon", top = Color(60, 214, 200), bottom = Color(20, 92, 190)},
	{name = "Aurore", top = Color(122, 92, 255), bottom = Color(255, 122, 172)},
	{name = "Forêt", top = Color(132, 214, 98), bottom = Color(14, 110, 104)},
	{name = "Soleil", top = Color(255, 186, 52), bottom = Color(255, 104, 56)},
	{name = "Minuit", top = Color(44, 54, 130), bottom = Color(12, 14, 34)},
	{name = "Sucre", top = Color(255, 150, 190), bottom = Color(122, 142, 245)},
	{name = "Graphite", top = Color(84, 92, 108), bottom = Color(24, 27, 34)},
}

CFG.Ringtones = {
	{name = "Motisma", sound = "aeris/phone/ring_motisma.mp3"},
	{name = "Centre Pokémon", sound = "aeris/phone/ring_centre.mp3"},
	{name = "Rétro", sound = "aeris/phone/ring_retro.mp3"},
	{name = "Cristal", sound = "aeris/phone/ring_cristal.mp3"},
}

CFG.Sounds = {
	Message = "aeris/phone/message.wav",
	Shutter = "aeris/phone/shutter.wav",
	Dial = "aeris/phone/dial.wav",
	Hangup = "aeris/phone/hangup.wav",
	Vibrate = "aeris/phone/vibrate.wav",
	Open = "aeris/phone/open.wav",
	Close = "aeris/phone/close.wav",
	Key = "aeris/phone/key.wav",
}

CFG.Clicker = {
	Growth = 1.15,
	MaxLevel = 1000,
	MaxClicksPerSecond = 20,
	OfflineHours = 8,
	SaveInterval = 60,
	Balls = {
		{name = "Poké Ball", multiplier = 1, color = Color(238, 59, 59)},
		{name = "Super Ball", multiplier = 2, color = Color(47, 127, 224), accent = Color(238, 59, 59)},
		{name = "Hyper Ball", multiplier = 5, color = Color(52, 54, 64), accent = Color(255, 205, 52)},
		{name = "Master Ball", multiplier = 10, color = Color(122, 63, 192), accent = Color(244, 112, 190)},
	},
	Upgrades = {
		{id = "ball", prices = {1000, 100000, 10000000}, icons = {
			"items/Items Cles/great", "items/Items Cles/ultra", "items/Items Cles/master",
		}},
		{id = "razz", name = "Baie Framby", click = 1, price = 50, icon = "items/Nourriture/razz"},
		{id = "golden_razz", name = "Framby Dorée", click = 25, price = 5000, icon = "items/Nourriture/golden-razz"},
		{id = "golden_pinap", name = "Nanana Dorée", click = 600, price = 500000,
			icon = "items/Nourriture/golden-pinap"},
		{id = "magicarpe", name = "Magicarpe", rate = 0.1, price = 15, icon = "pokemons/magicarpe"},
		{id = "pikachu", name = "Pikachu", rate = 1, price = 100, icon = "pokemons/pikachu"},
		{id = "evoli", name = "Évoli", rate = 8, price = 1100, icon = "pokemons/evoli"},
		{id = "lucario", name = "Lucario", rate = 47, price = 12000, icon = "pokemons/lucario"},
		{id = "ronflex", name = "Ronflex", rate = 260, price = 130000, icon = "pokemons/ronflex"},
		{id = "dracaufeu", name = "Dracaufeu", rate = 1400, price = 1400000, icon = "pokemons/dracaufeu"},
		{id = "dracolosse", name = "Dracolosse", rate = 7800, price = 20000000, icon = "pokemons/dracolosse"},
		{id = "mewtwo", name = "Mewtwo", rate = 44000, price = 330000000, icon = "pokemons/mewtwo"},
	},
}

