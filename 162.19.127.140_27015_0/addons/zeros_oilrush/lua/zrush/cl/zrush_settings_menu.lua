-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/cl/zrush_settings_menu.lua
if(!CLIENT)then return end
local Created = false;
CreateConVar("zrush_cl_vfx_updatedistance", "1000", { FCVAR_ARCHIVE } )


local function oilrushssettings( CPanel )
	Created = true;

	CPanel:AddControl( 'label', { Text = 'This is the Distance for Rendering Particles and VFX Updates'}  )
	local VFXUpdateDistance = CPanel:NumSlider( "VFX Render Distance", "zrush_cl_vfx_updatedistance", 100, 10000, 0 )
	VFXUpdateDistance.OnChange = function( panel, bVal )
		if( !Created ) then
			RunConsoleCommand( "zrush_cl_vfx_updatedistance", tostring(bVal) )
		end
	end


	timer.Simple( 0.1, function()
		if( VFXUpdateDistance ) then
			VFXUpdateDistance:SetValue(GetConVarNumber( "zrush_cl_vfx_updatedistance" ) )
		end
		Created = false;
	end )
end

hook.Add( "PopulateToolMenu", "PopulatezrushMenus", function()
	spawnmenu.AddToolMenuOption( "Options", "OilRush", "zrushSettings", "Client Settings", "", "", oilrushssettings )
end )

hook.Add( "AddToolMenuCategories", "CreatezrushCategories", function()
	spawnmenu.AddToolCategory( "Options", "OilRush", "OilRush" );
end )

