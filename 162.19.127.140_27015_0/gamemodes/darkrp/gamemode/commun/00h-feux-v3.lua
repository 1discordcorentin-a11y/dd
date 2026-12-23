-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00h-feux-v3.lua










local CA = KAVEN.Cartes
local V3 = KAVEN.V3

local NEUFS = {
	{ id = "gare_routiere", nom = "Gare routière", type = "Feu de commerce", repere = Vector(-10764, 6110, 108),

		foyers = { { Vector(-10760, 5900, 8), "grand" }, { Vector(-11000, 5822, 8), "petit" }, { Vector(-10900, 5880, 8), "moyen" },
			{ Vector(-10840, 5960, 8), "petit" }, { Vector(-10700, 5840, 8), "moyen" } } },
	{ id = "usine", nom = "Usine désaffectée", type = "Feu d'entrepôt", repere = Vector(-5944, -3160, 120),

		foyers = { { Vector(-5944, -3600, 8), "grand" }, { Vector(-6100, -3500, 8), "petit" }, { Vector(-5800, -3700, 8), "moyen" },
			{ Vector(-6200, -3700, 8), "petit" }, { Vector(-5700, -3450, 8), "moyen" } } },
	{ id = "palace", nom = "Hôtel Castelmar · bord de mer", type = "Feu d'hôtel", repere = Vector(7600, -7040, 172),

		foyers = { { Vector(7600, -6800, 88), "grand" }, { Vector(7330, -6700, 88), "petit" }, { Vector(7880, -6800, 88), "moyen" },
			{ Vector(7500, -6750, 88), "petit" }, { Vector(7700, -6750, 88), "moyen" } } },
}


local function lieu(l)
	local foyers, centre = {}, Vector(0, 0, 0)
	for i, f in ipairs(l.foyers) do
		foyers[i] = { pos = f[1], taille = f[2] }
		centre:Add(f[1])
	end
	centre:Div(#foyers)
	local rayon = 0
	for i, f in ipairs(foyers) do
		rayon = math.max(rayon, centre:Distance(f.pos))
		local v = {}
		for j, g in ipairs(foyers) do
			if j ~= i then v[#v + 1] = { j = j, d = f.pos:Distance(g.pos) } end
		end
		table.sort(v, function(a, b) return a.d < b.d end)
		f.voisins = v
	end
	return { id = l.id, nom = l.nom, type = l.type, repere = l.repere, foyers = foyers, depart = { 1 }, centre = centre,
		rayon = rayon }
end

local function brancher()
	local KP = KvnPompiers
	if not (KP and KP.LieuxCarte and V3 and V3.Actif()) or KP.KvnFeuxV3 then return end
	KP.KvnFeuxV3 = true
	local origine = KP.LieuxCarte
	local fait = false
	function KP.LieuxCarte()
		local r = origine()

		if not fait and istable(r) and string.lower(game.GetMap()) == CA.Nouvelle then
			fait = true
			for _, l in ipairs(NEUFS) do
				if not r.parId[l.id] then
					local x = lieu(l)
					r.liste[#r.liste + 1] = x
					r.parId[l.id] = x
				end
			end
		end
		return r
	end
end

KAVEN.FeuxV3 = NEUFS
brancher()
hook.Add("InitPostEntity", "kaven_feux_v3", function() brancher() end)

