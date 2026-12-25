-- oink.industries
-- lua source: lua/zph/sh_tiktok.lua
-- comments translated from Ukrainian to English
-- TikTok: shared settings and reference tables (server and client).
ZPH.TT = ZPH.TT or {}
local TT = ZPH.TT

TT.MaxSeconds = 60            -- maximum video length
TT.Bitrate = 1000             -- TikTok camera recording bitrate in kbps: ~7.5 MB per 60 seconds, so net can keep up
TT.MaxCaption = 150
TT.MaxComment = 150
TT.MaxBio = 80
TT.MaxName = 30
TT.ViewSeconds = 3            -- a view is counted after this many seconds
TT.FeedPage = 8

-- Server-side media storage (shared with the future Snapchat feature)
ZPH.MediaQuota = 1024*1024*100-- 1024 * 1024 * 1024   -- 1 GB per player, changed to 100MB
ZPH.MediaMaxFile = 16 * 1024 * 1024   -- maximum size of one file
ZPH.MediaChunk = 60000                -- net chunk size (64 KB message limit)
ZPH.MediaUploaders = 2                -- number of simultaneous uploads to the server
ZPH.MediaCacheMB = 500                -- downloaded video cache per player

-- Recording speeds: playback multiplier (3x = faster, like on TikTok)
TT.Speeds = { 0.3, 0.5, 1, 2, 3 }

-- Filters: cm - DrawColorModify for the camera (baked into the recording), css - for the editor/player
TT.Filters = {
	{ id = "normal", name = "Normal" },
	{ id = "bw", name = "B&W", cm = { colour = 0, contrast = 1.1 }, css = "grayscale(1) contrast(1.1)" },
	{ id = "vintage", name = "Vintage", cm = { colour = 0.6, contrast = 0.95, addr = 0.06, addg = 0.03, mulb = -0.1 }, css = "sepia(0.45) contrast(0.95) saturate(0.8)" },
	{ id = "warm", name = "Warm", cm = { colour = 1.15, addr = 0.05, addb = -0.04 }, css = "saturate(1.15) sepia(0.15) hue-rotate(-8deg)" },
	{ id = "cool", name = "Cool", cm = { colour = 1.05, addb = 0.06, addr = -0.03 }, css = "saturate(1.05) hue-rotate(12deg) brightness(1.02)" },
	{ id = "vivid", name = "Vivid", cm = { colour = 1.6, contrast = 1.12 }, css = "saturate(1.6) contrast(1.12)" },
	{ id = "fade", name = "Fade", cm = { colour = 0.8, contrast = 0.82, brightness = 0.05 }, css = "saturate(0.8) contrast(0.82) brightness(1.08)" },
	{ id = "noir", name = "Noir", cm = { colour = 0, contrast = 1.45, brightness = -0.04 }, css = "grayscale(1) contrast(1.45) brightness(0.95)" },
}
TT.FilterById = {}
for _, f in ipairs(TT.Filters) do TT.FilterById[f.id] = f end

-- Stickers in the editor: Noto emoji codes from materials/zph/tg/e (in the player, <img> with asset:// is used)
TT.Stickers = { "1f602", "1f525", "2764", "1f60e", "1f480", "1f440", "1f921", "1f4af", "1f64f", "1f976",
	"1f451", "1f4b0", "1f62d", "1f92f", "1f973", "1f4a9", "1f47d", "1f680" }
TT.StickerOk = {}
for _, c in ipairs(TT.Stickers) do TT.StickerOk[c] = true end
TT.TextColors = { Color(255, 255, 255), Color(0, 0, 0), Color(254, 44, 85), Color(37, 244, 238), Color(255, 214, 10), Color(52, 199, 89) }

-- @username length and allowed characters, like on TikTok
function TT.ValidHandle(h)
	h = tostring(h or "")
	if #h < 2 or #h > 24 then return false end
	return h:match("^[%w_%.]+$") ~= nil and not h:match("^%.") and not h:match("%.$")
end

-- Video recipe: what to play and how.
-- Editing does not re-encode files - the player plays the clips sequentially.
--   segs = { { m = mediaId, a = start, b = end, r = rate }, ... }
--          (on the client, before uploading, m = filename)
--   filter, texts = { { t, x, y, c, s } },
--   stickers = { { e, x, y, s } },
--   muted (original audio is disabled; sound is played separately)
function TT.RecipeSeconds(rc)
	local t = 0
	for _, sg in ipairs(rc and rc.segs or {}) do
		t = t + math.max(0, (tonumber(sg.b) or 0) - (tonumber(sg.a) or 0)) / math.max(0.1, tonumber(sg.r) or 1)
	end
	return t
end

