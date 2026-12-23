-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/59c-blogs-metiers.lua














local function poser()
	local G = GAS and GAS.Logging
	if not (G and isfunction(G.ProcessReplacement) and G.FORMAT_TEAM and OpenPermissions) then return false end
	if G.kavenMetiers then return true end
	G.kavenMetiers = true
	local avant = G.ProcessReplacement
	G.ProcessReplacement = function(self, r, ...)
		if istable(r) and isstring(r[1]) and tonumber(r[1]) == G.FORMAT_TEAM then
			r[1] = G.FORMAT_TEAM
			if r[3] == nil or r[4] == nil then
				local id = tonumber(r[2]) or r[2]
				local t = id ~= -1 and OpenPermissions:GetTeamFromIdentifier(id) or nil
				if t and team.Valid(t) then
					r[3], r[4] = team.GetName(t), team.GetColor(t)
				else

					r[2] = -1
				end
			end
		end
		return avant(self, r, ...)
	end
	return true
end


hook.Add("InitPostEntity", "kaven_blogs_metiers", function()
	local essais = 0
	timer.Create("kaven_blogs_metiers", 5, 0, function()
		essais = essais + 1
		if poser() or essais >= 60 then timer.Remove("kaven_blogs_metiers") end
	end)
end)
poser()

