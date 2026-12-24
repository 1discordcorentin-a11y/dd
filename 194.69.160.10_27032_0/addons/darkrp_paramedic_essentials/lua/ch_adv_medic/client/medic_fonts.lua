-- oink.industries
-- lua source: addons/darkrp_paramedic_essentials/lua/ch_adv_medic/client/medic_fonts.lua
--[[
	Scaled fonts
--]]
local function CH_AdvMedic_CreateFonts()
	-- UI
	surface.CreateFont( "MEDIC_UIFontTitle", {
		font = "Violet Sans", 
		size = ScreenScale( 20 ), 
		weight = ScreenScale( 12 ),
	} )

	surface.CreateFont( "MEDIC_UIText", {
		font = "Violet Sans", 
		size = ScreenScale( 8 ), 
		weight = ScreenScale( 10 ),
	} )

	surface.CreateFont( "MEDIC_UITextSmall", {
		font = "Violet Sans", 
		size = ScreenScale( 5 ), 
		weight = ScreenScale( 100 ),
	} )
end

CH_AdvMedic_CreateFonts()

CH_AdvMedic.ScrW = ScrW()
CH_AdvMedic.ScrH = ScrH()

--[[
	Update when screen sizes changes
--]]
local function CH_AdvMedic_OnScreenSizeChanged()
	CH_AdvMedic.ScrW = ScrW()
	CH_AdvMedic.ScrH = ScrH()
	
	-- Recreate fonts
    CH_AdvMedic_CreateFonts()
end
hook.Add( "OnScreenSizeChanged", "CH_AdvMedic_OnScreenSizeChanged", CH_AdvMedic_OnScreenSizeChanged )

--[[
	Non-scaled fonts
--]]
surface.CreateFont( "ADV_MEDIC_EntHeader", {
	font = "Violet Sans", 
	size = 75, 
	weight = 400,
} )

surface.CreateFont( "ADV_MEDIC_EntText", {
	font = "Violet Sans", 
	size = 53, 
	weight = 400,
} )
	
surface.CreateFont( "MEDIC_RechargeStationLarge", {
    font = "Violet Sans", 
    size = 65, 
    weight = 500,
} )

surface.CreateFont( "MEDIC_RechargeStationMedium", {
    font = "Violet Sans", 
    size = 40, 
    weight = 500,
} )

surface.CreateFont( "MEDIC_RechargeStationSmall", {
    font = "Violet Sans", 
    size = 35, 
    weight = 500,
} )

surface.CreateFont( "MEDIC_NPC_Overhead", {
    font = "Violet Sans", 
    size = 60, 
    weight = 400,
} )

surface.CreateFont( "MEDIC_NPC_OverheadSmall", {
    font = "Violet Sans", 
    size = 50, 
    weight = 400,
} )

surface.CreateFont( "MEDIC_NPC_OverheadSmaller", {
    font = "Violet Sans", 
    size = 35, 
    weight = 400,
} )
