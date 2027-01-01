-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/shared/ch_fire_utils.lua
--[[
	Get amount of active fire fighters on duty
--]]
function CH_FireSystem.GetFireFighterAmount()
	local ff_amount = 0
	
	for k, ply in ipairs( player.GetAll() ) do
		if ply:IsFireFighter() then
			ff_amount = ff_amount + 1
		end
	end
	
	return ff_amount
end

--[[
	Language functions
--]]
function CH_FireSystem.LangString( text )
	local translation = text .." (Translation missing)"
	local lang = CH_FireSystem.Config.Language or "en"
	
	if CH_FireSystem.Config.Lang[ text ] then
		translation = CH_FireSystem.Config.Lang[ text ][ lang ]
	end
	
	return translation
end
