-- oink.industries
-- lua source: addons/safe_zone/lua/rsp/cl_init.lua
--  _      _____  ___   _   __ ___________  ________   __
-- | |    |  ___|/ _ \ | | / /|  ___|  _  \ | ___ \ \ / /
-- | |    | |__ / /_\ \| |/ / | |__ | | | | | |_/ /\ V / 
-- | |    |  __||  _  ||    \ |  __|| | | | | ___ \ \ /  
-- | |____| |___| | | || |\  \| |___| |/ /  | |_/ / | |  
-- \_____/\____/\_| |_/\_| \_/\____/|___/   \____/  \_/                                                                                                            
--      ___      .__   __.   ______   .__   __. ____    ____ .___  ___.   ______    __    __       _______.    __       _______     ___       __  ___ .______      
--     /   \     |  \ |  |  /  __  \  |  \ |  | \   \  /   / |   \/   |  /  __  \  |  |  |  |     /       |   |  |     |   ____|   /   \     |  |/  / |   _  \     
--    /  ^  \    |   \|  | |  |  |  | |   \|  |  \   \/   /  |  \  /  | |  |  |  | |  |  |  |    |   (----`   |  |     |  |__     /  ^  \    |  '  /  |  |_)  |    
--   /  /_\  \   |  . `  | |  |  |  | |  . `  |   \_    _/   |  |\/|  | |  |  |  | |  |  |  |     \   \       |  |     |   __|   /  /_\  \   |    <   |      /     
--  /  _____  \  |  |\   | |  `--'  | |  |\   |     |  |     |  |  |  | |  `--'  | |  `--'  | .----)   |      |  `----.|  |____ /  _____  \  |  .  \  |  |\  \----.
-- /__/     \__\ |__| \__|  \______/  |__| \__|     |__|     |__|  |__|  \______/   \______/  |_______/       |_______||_______/__/     \__\ |__|\__\ | _| `._____|

surface.CreateFont( "SafeZoneBig", {
	font = "Trebuchet MS",
	size = 27,
	weight = 400,
	antialias = true,
} )

surface.CreateFont( "SafeZoneSmall", {
	font = "Trebuchet MS",
	size = 21,
	weight = 400,
	antialias = true,
} )

concommand.Add( "rsp_view_all", function()
	hook.Add( "PostDrawOpaqueRenderables", "rspRenderZones", function()
		for k,v in pairs( RSP.Data ) do
			render.DrawWireframeBox( v.Center, Angle( 0, 0, 0 ), v.SizeBackwards, v.SizeForwards, color_white, true )
		end
	end )
end )

timer.Create( "rsp_manage", 1, 0, function()
	if ( !IsValid( LocalPlayer() ) or !LocalPlayer().GetPos ) then return end
	
	RSP.DrawHUD = RSP:InsideSafeZone( LocalPlayer():GetPos() )
end )

hook.Add( "HUDPaint", "rsp_draw_safezone", function()
	if ( !RSP.DrawHUD ) then return end
	
	local w = ScrW()
	local h = ScrH()
	
	draw.SimpleTextOutlined( "Safe Zone", "SafeZoneBig", w/2, 60, Color( 50, 220, 50 ), 1, 1, 2, color_black )
	draw.SimpleTextOutlined( "You are free of all damage", "SafeZoneSmall", w/2, 90, Color( 220, 220, 220 ), 1, 1, 1, color_black )
end )
