-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/client/ch_fire_fonts.lua
CH_FireSystem.ScrW = ScrW()
CH_FireSystem.ScrH = ScrH()

local function CH_FireSystem_CreateFonts()
	surface.CreateFont( "CH_FireSystem_Font6", {
		font = "Trebuchet MS", 
		size = ScreenScale( 6.5 ), 
		weight = 700
	} )
	
	surface.CreateFont( "CH_FireSystem_Font7", {
		font = "Trebuchet MS", 
		size = ScreenScale( 7 ), 
		weight = 700
	} )
	
	surface.CreateFont( "CH_FireSystem_Font10", {
		font = "Trebuchet MS", 
		size = ScreenScale( 10 ), 
		weight = 700,
		blursize = 0
	} )
end

CH_FireSystem_CreateFonts()

surface.CreateFont( "CH_FireSystem_Font_3D2D_50", {
	font = "Trebuchet MS", 
	size = 50, 
	weight = 700,
} )

surface.CreateFont( "CH_FireSystem_Font_3D2D_30", {
	font = "Trebuchet MS", 
	size = 30, 
	weight = 700,
} )

--[[
	Update when screen sizes changes
--]]
local function CH_FireSystem_OnScreenSizeChanged()
	CH_FireSystem.ScrW = ScrW()
	CH_FireSystem.ScrH = ScrH()
	
	-- Recreate fonts
    CH_FireSystem_CreateFonts()
end
hook.Add( "OnScreenSizeChanged", "CH_FireSystem_OnScreenSizeChanged", CH_FireSystem_OnScreenSizeChanged )
