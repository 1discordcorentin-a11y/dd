-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/client/cl_outfit.lua
local function WatchOutfit(ply)
	ply:SetNWVarProxy(Aeris.VeloSeller.NW_OUTFIT, function(pTarget)
		Aeris.CharacterCreator:ScheduleTrainerBodyPartsReload(pTarget)
	end)
end

hook.Add("NetworkEntityCreated", "Aeris:VeloSeller:WatchOutfit", function(ent)
	if not ent:IsPlayer() then return end

	WatchOutfit(ent)
end)

hook.Add("InitPostEntity", "Aeris:VeloSeller:WatchOutfit", function()
	for _, ply in player.Iterator() do
		WatchOutfit(ply)
	end
end)

for _, ply in player.Iterator() do
	WatchOutfit(ply)
end

