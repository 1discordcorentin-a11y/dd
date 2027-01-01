-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/client/ch_fire_display_fires.lua
local fire_icon = Material( "materials/craphead_scripts/fire_system/fire.png", "noclamp smooth" )

--[[
	Util function to round distance in units to meters
--]]
local function CH_FireSystem_UnitToMeter( unit )
	return math.Round( unit * 0.0195 ) .."m"
end

function CH_FireSystem.DrawActiveFires()
	if not CH_FireSystem.Config.DrawActiveFires then
		return
	end
	
	local ply = LocalPlayer()
	
	if not ply:IsFireFighter() or not ply:Alive() then
		return
	end

	for k, fire in ipairs( ents.FindByClass( "fire" ) ) do
		if ply:IsLineOfSightClear( fire ) then
			continue
		end
		
		local pos = fire:GetPos():ToScreen()

		surface.SetDrawColor( color_white )
		surface.SetMaterial( fire_icon )
		surface.DrawTexturedRect( pos.x, pos.y, 32, 32 )
	end
end
hook.Add( "HUDPaint", "CH_FireSystem.DrawActiveFires", CH_FireSystem.DrawActiveFires )
