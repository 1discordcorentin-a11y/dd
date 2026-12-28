-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/animation-wheel/shared/wheel_themes.lua
local AnimationWheel = Aeris.AnimationWheel
local CFG = AnimationWheel.Config
local DEFAULT_THEME = "Divers"

local THEME_NAMES = {"Émotions", "Danses", "Assis", "Poses photo", "Combat", DEFAULT_THEME}

local MENU_CATEGORY_THEMES = {
	["Émotions"] = "Émotions",
	["Attente"] = "Divers",
	["Assis"] = "Assis",
	["Poses photo"] = "Poses photo",
	["Poses boutique"] = "Poses photo"
}

local MENU_SEQUENCE_THEMES = {
	["za_btl_wait"] = "Combat",
	["za_btl_idle"] = "Combat",
	["za_btl_advent"] = "Combat",
	["za_btl_win"] = "Combat"
}

local themesByName = {}
local wheelIndices = {}

AnimationWheel.Themes = {}
AnimationWheel.IndexBySequence = {}

for _, name in ipairs(THEME_NAMES) do
	local theme = {name = name, indices = {}}
	themesByName[name] = theme
	table.insert(AnimationWheel.Themes, theme)
end

local function addToTheme(theme, index, animation)
	table.insert(theme.indices, index)
	wheelIndices[index] = true
	AnimationWheel.IndexBySequence[animation.sequence] = index
end

for index, animation in ipairs(CFG.Animations) do
	addToTheme(themesByName[animation.theme] or themesByName[DEFAULT_THEME], index, animation)
end

for index, animation in ipairs(CFG.MenuAnimations) do
	local themeName = MENU_SEQUENCE_THEMES[animation.sequence] or MENU_CATEGORY_THEMES[animation.category]
	if themeName then addToTheme(themesByName[themeName], #CFG.Animations + index, animation) end
end

function AnimationWheel.GetAnimation(index)
	return CFG.Animations[index] or CFG.MenuAnimations[index - #CFG.Animations]
end

function AnimationWheel.CanPlay(ply, index)
	return wheelIndices[index] or Aeris:IsAdmin(ply)
end

