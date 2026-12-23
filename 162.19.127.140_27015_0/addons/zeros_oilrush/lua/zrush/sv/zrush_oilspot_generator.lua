-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_oilspot_generator.lua
if !SERVER then return end


local function zrush_OilSpotGeneratorChecker()
	for k, v in pairs(ents.FindByClass( "zrush_oilspot_generator" ) ) do
		if(IsValid(v))then
			v:OilSpot_Request()
		end
	end
end

local function zrush_OilSpotGeneratorChecker_TimerExist()
	if zrush.config.Drill_Mode == 2 then
		if timer.Exists("zrush_OilSpotGeneratorChecker_id") then
			timer.Remove( "zrush_OilSpotGeneratorChecker_id" )
		end
		timer.Create("zrush_OilSpotGeneratorChecker_id",zrush.config.OilSpot_Generator.Rate,0,zrush_OilSpotGeneratorChecker)
	end
end
hook.Add( "InitPostEntity", "zrush_OilSpotGeneratorChecker_spawn_OnMapLoad", zrush_OilSpotGeneratorChecker_TimerExist )

