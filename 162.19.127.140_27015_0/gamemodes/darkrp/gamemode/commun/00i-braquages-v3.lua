-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00i-braquages-v3.lua












KAVEN.V3 = KAVEN.V3 or {}
local V3 = KAVEN.V3

V3.PlacesGardees = {
	Vector(9240, -6420, 72),
}


function V3.Gardee(pos)
	if not isvector(pos) then return false end
	for _, p in ipairs(V3.PlacesGardees) do
		if p:DistToSqr(pos) < 64 then return true end
	end
	return false
end

