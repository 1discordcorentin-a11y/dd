-- oink.industries
-- lua source: lua/melon_commander/client/fonts.lua
MelonCommander.FontWeak = MelonCommander.Utility.String.Decorate("weak")
MelonCommander.FontRegular = MelonCommander.Utility.String.Decorate("regular")
MelonCommander.FontMedium = MelonCommander.Utility.String.Decorate("medium")
MelonCommander.FontBig = MelonCommander.Utility.String.Decorate("big")
MelonCommander.FontBigBold = MelonCommander.Utility.String.Decorate("big_bold")
MelonCommander.FontBigIndependent = MelonCommander.Utility.String.Decorate("big_independent")

surface.CreateFont(MelonCommander.FontWeak, {
	font = "Outfit",
	extended = false,
	size = 16,
	weight = 400,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont(MelonCommander.FontRegular, {
	font = "Outfit",
	extended = false,
	size = 18,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont(MelonCommander.FontMedium, {
	font = "Outfit",
	extended = false,
	size = 20,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont(MelonCommander.FontBig, {
	font = "Outfit",
	extended = false,
	size = 24,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont(MelonCommander.FontBigBold, {
	font = "Outfit",
	extended = false,
	size = 24,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont(MelonCommander.FontBigIndependent, {
	font = "Outfit",
	extended = false,
	size = 28,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})
