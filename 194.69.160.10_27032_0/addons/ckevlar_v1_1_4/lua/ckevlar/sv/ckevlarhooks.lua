-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/ckevlar/sv/ckevlarhooks.lua
if SERVER then

	hook.Add("playerBoughtCustomEntity", "CKevlarSetOwner", function(ply, enttbl, ent, price)
		if (IsValid(ply)) then
		    ent:CPPISetOwner(ply)
		end        
	end)

end
