-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_oilspot_refresher.lua
if !SERVER then return end


local function zrush_OilSpotChecker()
	for k, v in pairs(ents.FindByClass( "zrush_oilspot" ) ) do
		if(IsValid(v) && v.NoOil_TimeStamp > 0 && v:ReadyForRefresh_OilSpot())then
			if(v.NoOil_TimeStamp < CurTime())then
				v:Reset_OilSpot()
			end
		end
	end
end

local function zrush_OilSpotChecker_TimerExist()
	if (zrush.config.OilSpot.Cooldown > 0 && zrush.config.Drill_Mode == 1)then
		if timer.Exists("zrush_OilSpotChecker_id") then
			timer.Remove( "zrush_OilSpotChecker_id" )
		end
		timer.Create("zrush_OilSpotChecker_id",zrush.config.OilSpot.Cooldown,0,zrush_OilSpotChecker)
	end
end
hook.Add( "InitPostEntity", "zrush_OilSpotChecker_spawn_OnMapLoad", zrush_OilSpotChecker_TimerExist )

