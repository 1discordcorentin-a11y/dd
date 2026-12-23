-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_drillhole_remover.lua
if !SERVER then return end


local function zrush_DrillholeChecker()
	for k, v in pairs(ents.FindByClass( "zrush_drillhole" ) ) do
		if(IsValid(v))then
			v:RemoverCheck()
		end
	end
end

local function zrush_DrillholeChecker_TimerExist()
	if (zrush.config.Drill_Mode == 0)then
		if timer.Exists("zrush_DrillholeChecker_id") then
			timer.Remove( "zrush_DrillholeChecker_id" )
		end
		timer.Create("zrush_DrillholeChecker_id",zrush.config.Machine["DrillHole"].Cooldown ,0,zrush_DrillholeChecker)
	end
end
hook.Add( "InitPostEntity", "zrush_DrillholeChecker_spawn_OnMapLoad", zrush_DrillholeChecker_TimerExist )

