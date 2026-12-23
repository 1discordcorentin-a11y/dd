-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_butangas_damagehandler.lua
if !SERVER then return end


local function zrush_ButanGas_DamagePlayers()

    local players = player.GetAll()
    local drillHoles = ents.FindByClass("zrush_drillhole")

    for k, v in pairs(drillHoles) do
        if(IsValid(v) && v:GetState() == "NEED_BURNER" && v:GetGas() > 0)then

            for s, w in pairs(players) do
                if(IsValid(w) && w:IsPlayer() && w:Alive())then
                    if(w:GetPos():Distance(v:GetPos()) < zrush.config.Machine["DrillHole"].ButanGas_DamageRadius) then
                        w:TakeDamage( zrush.config.Machine["DrillHole"].ButanGas_Damage, v, v )
                    end
                end
            end
        end
    end

end

local function Check_ButanGasDamage_TimerExist()
	if timer.Exists("zrush_butangas_damagetimer_id") == false then
		timer.Create("zrush_butangas_damagetimer_id",zrush.config.Machine["DrillHole"].ButanGas_Speed,0,zrush_ButanGas_DamagePlayers)
	end
end
hook.Add( "InitPostEntity", "zrush_butangas_damagetimer_OnMapLoad", Check_ButanGasDamage_TimerExist )

