-- oink.industries
-- lua source: addons/[wire]_wire_6ffacfd/lua/entities/gmod_wire_expression2/core/cl_player.lua
hook.Add("OnEntityCreated", "wire_expression2_extension_player", function(ent)
	if ent:IsPlayer() then
		local friends = {}

		for _, ply in ipairs(player.GetHumans()) do
			if ply:GetFriendStatus() == "friend" then
				table.insert(friends, ply:EntIndex())
			end
		end

		RunConsoleCommand("wire_expression2_friend_status", table.concat(friends, ","))
	end
end)

