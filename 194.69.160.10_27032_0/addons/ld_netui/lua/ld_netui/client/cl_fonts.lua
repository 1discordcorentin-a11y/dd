-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_fonts.lua
-- LDNet kit · fonts LDN.* · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local function S(v)
	return LDNet.S(v)
end

LDNet.FontPacks = {
	{
		id = "aros",
		name = "A.R.O.S.",
		tag = "DEFAUT",
		desc = "Titres Trebuchet · corps Tahoma · mono Consolas. Tablette intranet.",
		display = "Trebuchet MS",
		body = "Tahoma",
		mono = "Consolas",
	},
	{
		id = "terminal",
		name = "TERMINAL",
		tag = "OPS",
		desc = "Consolas dominant — monitoring / ops.",
		display = "Consolas",
		body = "Consolas",
		mono = "Lucida Console",
	},
}

LDNet.ActiveFontPack = "aros"

local ROLE_SIZES = {
	{"LDN.BrandHero", "display", 40, 700},
	{"LDN.Display",  "display", 32, 700},
	{"LDN.Headline", "display", 22, 700},
	{"LDN.Subhead",  "display", 16, 600},
	{"LDN.Body",     "body",    16, 500},
	{"LDN.BodyB",    "body",    16, 700},
	{"LDN.Small",    "body",    13, 500},
	{"LDN.Caption",  "body",    11, 500},
	{"LDN.CaptionB", "body",    11, 700},
	{"LDN.Mono",     "mono",    13, 500},
}

local function packById(id)
	for _, p in ipairs(LDNet.FontPacks) do
		if p.id == id then return p end
	end
	return LDNet.FontPacks[1]
end

local function familyFor(pack, role)
	if role == "display" then return pack.display end
	if role == "mono" then return pack.mono end
	return pack.body
end

--[[
Applique un pack de polices LDN.*.
@param id string "aros"|"terminal"
@return table pack
]]
function LDNet.ApplyFontPack(id)
	local pack = packById(id)
	LDNet.ActiveFontPack = pack.id

	for _, def in ipairs(ROLE_SIZES) do
		local name, role, size, weight = def[1], def[2], def[3], def[4]
		surface.CreateFont(name, {
			font = familyFor(pack, role),
			size = S(size),
			weight = weight,
			extended = true,
			antialias = true,
		})
	end

	-- Variantes italique corps (docs rich text)
	local bodyFam = familyFor(pack, "body")
	local bodySize = S(16)
	surface.CreateFont("LDN.BodyI", {
		font = bodyFam, size = bodySize, weight = 500,
		italic = true, extended = true, antialias = true,
	})
	surface.CreateFont("LDN.BodyBI", {
		font = bodyFam, size = bodySize, weight = 700,
		italic = true, extended = true, antialias = true,
	})

	for i, p in ipairs(LDNet.FontPacks) do
		surface.CreateFont("LDN.PackPrev.Display." .. i, {
			font = p.display,
			size = S(20),
			weight = 700,
			extended = true,
			antialias = true,
		})
		surface.CreateFont("LDN.PackPrev.Body." .. i, {
			font = p.body,
			size = S(14),
			weight = 500,
			extended = true,
			antialias = true,
		})
		surface.CreateFont("LDN.PackPrev.Mono." .. i, {
			font = p.mono,
			size = S(13),
			weight = 500,
			extended = true,
			antialias = true,
		})
	end

	return pack
end

function LDNet.CreateFonts()
	LDNet.ApplyFontPack(LDNet.ActiveFontPack or "aros")
end

LDNet.CreateFonts()

hook.Add("OnScreenSizeChanged", "LDNet.Fonts", function()
	LDNet.CreateFonts()
end)

