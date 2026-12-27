-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/client/cl_fonts.lua
--[[
	Create scaled fonts
--]]
CH_Bitminers.ScrW = ScrW()
CH_Bitminers.ScrH = ScrH()

local CH_Bitminers_FontSizes = { "10" }

local function CH_Bitminers_CreateFonts()
	for k, font in ipairs( CH_Bitminers_FontSizes ) do
		surface.CreateFont( "CH_Bitminers_Font_Size".. font, {
			font = "Montserrat", 
			size = ScreenScale( font ), 
			weight = 500,
		} )
	end
end

CH_Bitminers_CreateFonts()

--[[
	Update when screen sizes changes
--]]
local function CH_Bitminers_OnScreenSizeChanged()
	CH_Bitminers.ScrW = ScrW()
	CH_Bitminers.ScrH = ScrH()
	
	-- Recreate fonts
    CH_Bitminers_CreateFonts()
end
hook.Add( "OnScreenSizeChanged", "CH_Bitminers_OnScreenSizeChanged", CH_Bitminers_OnScreenSizeChanged )

--[[
	Create 3d2d fonts (non scaled)
--]]
surface.CreateFont( "CH_Bitminers_Font_Size40", {
    font = "Montserrat", 
    size = 40,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size50", {
    font = "Montserrat", 
    size = 50,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size60", {
    font = "Montserrat", 
    size = 60,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size65", {
    font = "Montserrat", 
    size = 65,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size75", {
    font = "Montserrat", 
    size = 75,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size85", {
    font = "Montserrat", 
    size = 85,
    weight = 800
} )

surface.CreateFont( "CH_Bitminers_Font_Size105", {
    font = "Montserrat", 
    size = 105,
    weight = 600
} )

surface.CreateFont( "CH_Bitminers_Font_Size110", {
    font = "Montserrat", 
    size = 110,
    weight = 800
} )

surface.CreateFont( "CH_Bitminers_Font_Size130", {
    font = "Montserrat", 
    size = 130,
    weight = 800
} )
