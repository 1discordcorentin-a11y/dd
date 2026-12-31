-- oink.industries
-- lua source: addons/tbfy_shared_v2/lua/tbfy_shared/modules/hooks/cl_hooks.lua

hook.Add("PostPlayerDraw", "TBFY_PostPlayerDraw", function(Player)
	if LocalPlayer() != Player then
		TBFY_SH:DrawPlayerEquips(Player)
	end
end)

