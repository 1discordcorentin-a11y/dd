-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/cs_autorun_files.lua

if( SERVER ) then

	// Content Download code
	hook.Add( "Initialize", "CSContentDownloadHook", function()
		if( CUSTOM_ADDONS.CONFIG.UseFastDL == true and CUSTOM_ADDONS.CONFIG.UseWorkshop != true ) then
			//CS HUD Content
			resource.AddFile( "materials/cs_hud/job.png" )
			resource.AddFile( "materials/cs_hud/name.png" )
			resource.AddFile( "materials/cs_hud/wallet.png" )
			resource.AddFile( "materials/cs_entities/clock.png" )
			resource.AddFile( "resource/evogria.ttf" )
			resource.AddFile( "resource/nougat.ttf" )
			resource.AddFile( "models/sterling/c_bolt_cutters.mdl" )
			resource.AddFile( "models/sterling/safe_deposits.mdl" )
			resource.AddFile( "models/sterling/w_bolt_cutters.mdl" )
			resource.AddFile( "models/sterling/weapon_locker.mdl" )
			resource.AddFile( "models/sterling/weapon_locker_v2.mdl" )
		elseif( CUSTOM_ADDONS.CONFIG.UseWorkshop == true and CUSTOM_ADDONS.CONFIG.UseFastDL != true ) then
			resource.AddWorkshop( "1412947345" )
		elseif( CUSTOM_ADDONS.CONFIG.UseFastDL == true and CUSTOM_ADDONS.CONFIG.UseWorkshop == true ) then
			hook.Add( "PlayerInitialSpawn", "CS_Addons_Error1_Hook", function( ply )
				ply:SendLua( [[ chat.AddText( Color( 255, 80, 80 ), "[Custom Addon] Workshop and FastDL are in-use, only one is needed!" ) ]] )
			end )
		elseif( CUSTOM_ADDONS.CONFIG.DisableContentMsg == false and  CUSTOM_ADDONS.CONFIG.UseFastDL != true and CUSTOM_ADDONS.CONFIG.UseWorkshop != true ) then
			hook.Add( "PlayerInitialSpawn", "CS_Addons_Error1_Hook", function( ply )
				ply:SendLua( [[ chat.AddText( Color( 255, 80, 80 ), "[Custom Addon] Content has not been downloaded!" ) ]] )
			end )
		end
	end )

	// Warns players who died to a hit that it was a hit
	hook.Add( "onHitCompleted", "LevelingonHitCompletedHook", function( hitman, target, customer )
		if( target:IsPlayer() ) then
			DarkRP.notify( target, 1, 5,  "You were killed for a hit, this was not RDM." )
		end
	end )
end

if( CLIENT ) then

	local HUDsToHide = {
		["DarkRP_HUD"] = true,
		["DarkRP_EntityDisplay"] = false,
		["DarkRP_LocalPlayerHUD"] = true,
		["DarkRP_Hungermod"] = false,
		["DarkRP_Agenda"] = false,
		["DarkRP_LockdownHUD"] = false,
		["DarkRP_ArrestedHUD"] = false,
		["CHudAmmo"] = false,
		["CHudBattery"] = true,
		["CHudHealth"] = true,
		["CHudHintDisplay"] = true
	}

	hook.Add( "HUDShouldDraw", "HUDHiderHook", function( name )
		if ( HUDsToHide[ name ] ) then return false end
	end )

	local g_grds, g_wgrd, g_sz
	function draw.GradientBox(x, y, w, h, al, ...)
		g_grds = {...}
		al = math.Clamp(math.floor(al), 0, 1)
		if(al == 1) then
			local t = w
			w, h = h, t
		end
		g_wgrd = w / (#g_grds - 1)
		local n
		for i = 1, w do
			for c = 1, #g_grds do
				n = c
				if(i <= g_wgrd * c) then
					break
				end
			end
			g_sz = i - (g_wgrd * (n - 1))
			surface.SetDrawColor(
				Lerp(g_sz/g_wgrd, g_grds[n].r, g_grds[n + 1].r),
				Lerp(g_sz/g_wgrd, g_grds[n].g, g_grds[n + 1].g),
				Lerp(g_sz/g_wgrd, g_grds[n].b, g_grds[n + 1].b),
				Lerp(g_sz/g_wgrd, g_grds[n].a, g_grds[n + 1].a))
			if(al == 1) then
				surface.DrawRect(x, y + i, h, 1)
			else
				surface.DrawRect(x + i, y, 1, h)
			end
		end
	end

	//Fonts

	surface.CreateFont( "CS_LockPickFont", {
		font = "Nougat",
		extended = false,
		size = 30,
		weight = 500,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "P_LevelingHUD_TargetID", {
		font = "Nougat",
		extended = false,
		size = 23,
		weight = 1000,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "P_LevelingHUD_TargetID_Small", {
		font = "Nougat",
		extended = false,
		size = 17,
		weight = 1000,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "LevelingHUD_TargetID", {
		font = "Evogria",
		extended = false,
		size = 16,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "LevelingHUD_TargetID_not", {
		font = "Evogria",
		extended = false,
		size = 14,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "LevelingHUD_TargetIDSmall", {
		font = "Evogria",
		extended = false,
		size = 13,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "HUD_Bar_Font", {
		font = "Evogria",
		extended = false,
		size = 25,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "HUD_Bar_Font_sm", {
		font = "Evogria",
		extended = false,
		size = 20,
		weight = 100,
		shadow = true,
		outline = false,
	} )

	surface.CreateFont( "StationEnt_Main_Font", {
		font = "Nougat",
		extended = false,
		size = 50,
		weight = 1000,
		antialias = true,
	} )

	surface.CreateFont( "StationEnt_Main_Font_sm", {
		font = "Nougat",
		extended = false,
		size = 30,
		weight = 1000,
		antialias = true,
	} )

	surface.CreateFont( "BankEnt_Main_Font", {
		font = "Nougat",
		extended = false,
		size = 100,
		weight = 1000,
		antialias = true,
	} )

	surface.CreateFont( "BankEnt_Main_Font_sm", {
		font = "Nougat",
		extended = false,
		size = 65,
		weight = 1000,
		antialias = true,
	} )

	surface.CreateFont( "BankEnt_Main_Font_xsm", {
		font = "Nougat",
		extended = false,
		size = 35,
		weight = 1000,
		antialias = true,
	} )

	surface.CreateFont( "DepositBox_Main_Font", {
		font = "Evogria",
		extended = false,
		size = 150,
		weight = 1000,
		antialias = true,
	} )
end

