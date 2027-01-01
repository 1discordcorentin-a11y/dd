-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_fonts.lua
--[[
	Create scaled fonts
--]]
local CH_Mining_FontSizes = { "6", "7", "8", "9", "10", "12", "14" }

local function CH_Mining_CreateFonts()
	for k, font in ipairs( CH_Mining_FontSizes ) do
		local font_path = "Open Sans"
		local boldness = 500
		
		-- Fonts
		surface.CreateFont( "CH_Mining_Font_Size".. font, {
			font = font_path, 
			size = ScreenScale( font ), 
			weight = boldness
		} )
	end
end

CH_Mining_CreateFonts()

--[[
	Non-Scaled fonts
--]]
surface.CreateFont( "CH_Mining_Font_3D2D_35", {
    font = "Open Sans", 
    size = 35,
    weight = 500
} )

surface.CreateFont( "CH_Mining_Font_3D2D_60", {
    font = "Open Sans", 
    size = 60,
    weight = 500
} )

surface.CreateFont( "CH_Mining_Font_3D2D_100", {
    font = "Open Sans", 
    size = 100,
    weight = 500
} )

surface.CreateFont( "CH_Mining_Font_3D2D_120", {
    font = "Open Sans", 
    size = 120,
    weight = 500
} )

surface.CreateFont( "CH_Mining_Font_3D2D_300", {
    font = "Open Sans", 
    size = 300,
    weight = 500
} )

surface.CreateFont( "CH_Mining_Font_Toolgun", {
    font = "Open Sans", 
    size = 30,
    weight = 500
} )

--[[
	Update when screen sizes changes
--]]
local function CH_Mining_OnScreenSizeChanged()
	CH_Mining.ScrW = ScrW()
	CH_Mining.ScrH = ScrH()
	
	-- Recreate fonts
    CH_Mining_CreateFonts()
end
hook.Add( "OnScreenSizeChanged", "CH_Mining_OnScreenSizeChanged", CH_Mining_OnScreenSizeChanged )
