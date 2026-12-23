-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/68b-vendeur-armes.lua













KAVEN.VendeurArmes = KAVEN.VendeurArmes or {}
local VA = KAVEN.VendeurArmes
local N = KAVEN.Net

VA.Ecran = { centre = Vector(-5406, 3576, 128), normale = Vector(0, -1, 0), l = 40, h = 56 }
VA.Portee = 110
VA.Suivi = 45
VA.Arrive = 220
VA.Max = 3

function VA.Present()
	return KAVEN.Cartes and KAVEN.Cartes.EstRockford and KAVEN.Cartes.EstRockford() or false
end


function VA.Vendeurs(sauf)
	local t = {}
	if not TEAM_GUN then return t end
	for _, p in ipairs(player.GetAll()) do
		if p ~= sauf and p:Team() == TEAM_GUN and p:Alive() then t[#t + 1] = p end
	end
	return t
end


function VA.Vise(oeil, dir)
	local e = VA.Ecran
	local n = e.normale
	local d = dir:Dot(n)
	if d >= -0.05 then return nil end
	local t = (e.centre - oeil):Dot(n) / d
	if t < 0 or t > VA.Portee then return nil end
	local p = oeil + dir * t
	local droite = Vector(-n.y, n.x, 0)
	if math.abs((p - e.centre):Dot(droite)) > e.l / 2 or math.abs(p.z - e.centre.z) > e.h / 2 then return nil end
	return p, t
end


local champs = { { nom = "n", type = "entier", min = 0, max = VA.Max } }
for i = 1, VA.Max do
	champs[#champs + 1] = { nom = "x" .. i, type = "reel" }
	champs[#champs + 1] = { nom = "y" .. i, type = "reel" }
	champs[#champs + 1] = { nom = "z" .. i, type = "reel" }
end
N.Declarer("kvn.armes.vendeur", { champs = champs })

