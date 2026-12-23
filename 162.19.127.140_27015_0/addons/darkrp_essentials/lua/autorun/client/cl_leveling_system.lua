-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/client/cl_leveling_system.lua
if( CUSTOM_ADDONS.CONFIG.Enable_Leveling == true ) then
	local playerMeta = FindMetaTable("Player")

	i_experience = 0
	net.Receive("ply_SetExperience", function(length)
		local amount = net.ReadInt(32)

		i_experience = amount
	end)

	i_level = 0
	net.Receive("ply_SetLevel", function(length)
		local amount = net.ReadInt(32)

		i_level = amount
	end)

	surface.CreateFont( "PL_HUD_Font", {
		font = "Impact",
		extended = false,
		size = 25,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "PL_Armory_Font", {
		font = "Impact",
		extended = false,
		size = 80,
		weight = 500,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "PL_ArmoryMenuButton_Font", {
		font = "Impact",
		extended = false,
		size = 22,
		weight = 500,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "PL_ArmoryMenuTitle_Font", {
		font = "Impact",
		extended = false,
		size = 45,
		weight = 500,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "PL_ArmoryMenuItem_Font", {
		font = "Impact",
		extended = false,
		size = 35,
		weight = 500,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "PL_ArmoryMenuItem_Font_Sm", {
		font = "Impact",
		extended = false,
		size = 30,
		weight = 500,
		shadow = true,
		outline = false,
	} )
end
