-- oink.industries
-- lua source: addons/ld_ui/lua/ld_ui/client/cl_fonts.lua
-- LDUI kit · fonts LD.* · .cursor/DESIGN.md
LDUI = LDUI or {}

local function S(v)
	return LDUI.S(v)
end

LDUI.FontPacks = {
	{
		id = "lockdown",
		name = "LOCKDOWN",
		tag = "DÉFAUT",
		desc = "Titres Trebuchet · corps Tahoma · mono Consolas. Compact SCP.",
		display = "Trebuchet MS",
		body = "Tahoma",
		mono = "Consolas",
	},
	{
		id = "dossier",
		name = "DOSSIER",
		tag = "LORE",
		desc = "Georgia titres · Verdana corps — docs classifiés / lore.",
		display = "Georgia",
		body = "Verdana",
		mono = "Courier New",
	},
	{
		id = "terminal",
		name = "TERMINAL",
		tag = "OPS",
		desc = "Consolas dominant — vibe console / monitoring.",
		display = "Consolas",
		body = "Consolas",
		mono = "Lucida Console",
	},
}

LDUI.ActiveFontPack = "lockdown"

-- Echelle permanente du HUD : glyphes rasterises directement a leur taille finale.
LDUI.HUDScale = 1.12

local HUD_ROLES = {
	["LD.Subhead"] = true,
	["LD.Body"] = true,
	["LD.Caption"] = true,
	["LD.Overline"] = true,
}

local ROLE_SIZES = {
	{"LD.Display",  "display", 32, 700},
	{"LD.Headline", "display", 22, 700},
	{"LD.Subhead",  "display", 16, 600},
	{"LD.Body",     "body",    15, 500},
	{"LD.Small",    "body",    13, 500},
	{"LD.Caption",  "body",    11, 500},
	{"LD.Overline", "body",    10, 700},
	{"LD.Mono",     "mono",    13, 500},
}

local createdPack, createdHeight, createdHUDScale
LDUI.ManagedFonts = {}
for _, def in ipairs(ROLE_SIZES) do
	local name = def[1]
	LDUI.ManagedFonts[name] = true
	if HUD_ROLES[name] then LDUI.ManagedFonts[string.Replace(name, "LD.", "LD.HUD.")] = true end
end

local function packById(id)
	for _, p in ipairs(LDUI.FontPacks) do
		if p.id == id then return p end
	end
	return LDUI.FontPacks[1]
end

local function familyFor(pack, role)
	if role == "display" then return pack.display end
	if role == "mono" then return pack.mono end
	return pack.body
end

function LDUI.ApplyFontPack(id)
	local pack = packById(id)
	LDUI.ActiveFontPack = pack.id

	for _, def in ipairs(ROLE_SIZES) do
		local name, role, size, weight = def[1], def[2], def[3], def[4]
		surface.CreateFont(name, {
			font = familyFor(pack, role),
			size = S(size),
			weight = weight,
			extended = true,
			antialias = true,
		})
		if HUD_ROLES[name] then
			surface.CreateFont(string.Replace(name, "LD.", "LD.HUD."), {
				font = familyFor(pack, role),
				size = math.max(1, math.floor(S(size) * LDUI.HUDScale + 0.5)),
				weight = weight,
				extended = true,
				antialias = true,
			})
		end
	end

	-- Previews pack cards
	for i, p in ipairs(LDUI.FontPacks) do
		surface.CreateFont("LD.PackPrev.Display." .. i, {
			font = p.display,
			size = S(20),
			weight = 700,
			extended = true,
			antialias = true,
		})
		surface.CreateFont("LD.PackPrev.Body." .. i, {
			font = p.body,
			size = S(14),
			weight = 500,
			extended = true,
			antialias = true,
		})
		surface.CreateFont("LD.PackPrev.Mono." .. i, {
			font = p.mono,
			size = S(13),
			weight = 500,
			extended = true,
			antialias = true,
		})
	end

	createdPack, createdHeight, createdHUDScale = pack.id, ScrH(), LDUI.HUDScale
	LDUI.FontRevision = (LDUI.FontRevision or 0) + 1
	return pack
end

-- Recreate fonts only when their pack or pixel size changes (-> nil).
function LDUI.CreateFonts()
	local pack = LDUI.ActiveFontPack or "lockdown"
	if createdPack == pack and createdHeight == ScrH() and createdHUDScale == LDUI.HUDScale then return end
	LDUI.ApplyFontPack(pack)
end

LDUI.CreateFonts()

hook.Add("OnScreenSizeChanged", "LDUI.Fonts", function()
	LDUI.CreateFonts()
end)

