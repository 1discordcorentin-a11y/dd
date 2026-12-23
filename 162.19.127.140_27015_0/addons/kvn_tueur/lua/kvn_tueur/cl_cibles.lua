-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_cibles.lua





KvnTueur = KvnTueur or {}

local cibles = {}

hook.Add("KvnTueur_Poussee", "KvnTueur_Cibles", function(nom, d)
	if nom ~= "cibles" then return end
	cibles = {}
	for _, i in ipairs(istable(d) and istable(d.ents) and d.ents or {}) do
		i = tonumber(i)
		if i then cibles[i] = true end
	end
end)




hook.Add("EntityRemoved", "KvnTueur_Cibles", function(e, plein)
	if not plein then cibles[e:EntIndex()] = nil end
end)


function KvnTueur.EstCible(ent)
	return IsValid(ent) and cibles[ent:EntIndex()] == true
end


function KvnTueur.Cibles()
	local l = {}
	for i in pairs(cibles) do
		local e = Entity(i)
		if IsValid(e) then l[#l + 1] = e end
	end
	return l
end





function KvnTueur.RecettePortrait()
	return (KvnPolice and KvnPolice.Rendu and KvnPolice.Rendu.PortraitDataURL)
		or (KvnPolice and KvnPolice.PortraitDataURL) or (KvnMairie and KvnMairie.PortraitDataURL)
end

