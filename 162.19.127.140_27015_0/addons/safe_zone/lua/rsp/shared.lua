-- oink.industries
-- lua source: addons/safe_zone/lua/rsp/shared.lua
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

function RSP:AddNewZone( map, tab )
	if ( string.lower( map ) != game.GetMap():lower() ) then return end
	
	tab.SizeForwards.x = math.abs( tab.SizeForwards.x )
	tab.SizeForwards.y = math.abs( tab.SizeForwards.y )
	tab.SizeForwards.z = math.abs( tab.SizeForwards.z )
	
	for k,v in pairs( { "x", "y", "z" } ) do
		tab.SizeForwards[ v ] = math.abs( tab.SizeForwards[ v ] )
		
		if ( tab.SizeBackwards[ v ] > 0 ) then
			tab.SizeBackwards[ v ] = tab.SizeBackwards[ v ] * -1
		end
	end
	
	table.insert( self.Data, tab )
end

function RSP:InsideSafeZone( pos )
	for k,v in pairs( self.Data ) do
		if ( pos:WithinAABox( v.Center + v.SizeBackwards, v.Center + v.SizeForwards ) ) then
			return true
		end
	end
	
	return false
end
