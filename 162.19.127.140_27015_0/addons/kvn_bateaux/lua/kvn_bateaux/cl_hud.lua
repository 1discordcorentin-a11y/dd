-- oink.industries
-- lua source: addons/kvn_bateaux/lua/kvn_bateaux/cl_hud.lua








local B = KvnBateaux

hook.Add("Glide_CanDrawHUDSeats", "kvn_bateaux", function(vehicule)
	if not (IsValid(vehicule) and B.EstBateau(vehicule:GetClass())) then return end
	if vehicule:GetDriver() ~= LocalPlayer() then return end
	if RCD and isfunction(RCD.GetSetting) and RCD.GetSetting("speedometerActivate", "boolean") then return false end
end)

