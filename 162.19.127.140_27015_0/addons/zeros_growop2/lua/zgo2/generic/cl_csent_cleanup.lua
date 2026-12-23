-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/generic/cl_csent_cleanup.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/


/*
	Quick system to cleanup client models out of distance
*/
zgo2.ClientModels = zgo2.ClientModels or {}
zclib.Timer.Remove("zgo2_clientmodel_cleanup")

zclib.Timer.Create("zgo2_clientmodel_cleanup", 10, 0, function()
	if zgo2.ClientModels then
		for _, ent in pairs(zgo2.ClientModels) do
			if not IsValid(ent) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

			if not IsValid(ent:GetParent()) then
				ent:Remove()
				continue
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

			if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then
				ent:Remove()
			end
		end
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

