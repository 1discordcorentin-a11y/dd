-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/disable_door_buy/cl_init.lua
--[[---------------------------------------------------------------------------
Hide DarkRP door ownership / buy HUD.
---------------------------------------------------------------------------]]

hook.Add("HUDDrawDoorData", "LockDown_DisableDoorHUD", function(ent)
	if IsValid(ent) and ent.isDoor and ent:isDoor() then
		return true
	end
end)

