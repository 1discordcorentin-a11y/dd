-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00j-brinks-v3.lua












local V3 = KAVEN.V3

local REMPLACE = {
	["Boutique 1"] = { nom = "McDonald's", pos = Vector(-3336, 7000, 8), ang = Angle(0, 270, 0) },
	["Boutique 2"] = { nom = "Gare routière", pos = Vector(-10764, 6130, 8), ang = Angle(0, 90, 0) },
	["Boutique 5"] = { nom = "Casino", pos = Vector(-10016, 1640, 16), ang = Angle(0, 90, 0) },
	["Boutique 6"] = { nom = "Hôtel Castelmar", pos = Vector(7600, -7100, 72), ang = Angle(0, 270, 0) },
}

KAVEN.BrinksV3 = REMPLACE

local function appliquer()
	local cfg = UBS_GLOBAL and UBS_GLOBAL.Cfg
	local missions = istable(cfg) and cfg.Mission
	if not (istable(missions) and V3 and V3.Actif()) then return 0 end
	local n = 0
	for _, m in pairs(missions) do
		local r = istable(m) and REMPLACE[m.name]
		if r then
			m.name, m.pos, m.ang = r.nom, r.pos, r.ang
			n = n + 1
		end
	end
	return n
end

KAVEN.BrinksV3Appliquer = appliquer
appliquer()
hook.Add("InitPostEntity", "kaven_brinks_v3", function() appliquer() end)

