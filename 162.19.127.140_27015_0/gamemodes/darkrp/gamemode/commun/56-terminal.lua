-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/56-terminal.lua






















KAVEN.Terminal = KAVEN.Terminal or {}
local T = KAVEN.Terminal
local C = KAVEN.Charte

T.Ordre = { "mairie", "riche", "indus", "port" }
T.Noms = { mairie = "Mairie", riche = "Quartier riche", indus = "Zone industrielle", port = "Port" }


T.Couleurs = {
	mairie = C.Turquoise,
	riche = C.Etincelle,
	indus = C.Alerte,
	port = Color(78, 168, 240),
}



T.Pnj = {
	boutique = {
		nom = "Boutique", ligne = "E · la boutique Kaven",
		modeles = { "models/player/suits/group1/male_01_open_tie.mdl", "models/player/suits/group2/male_08_open.mdl",
			"models/player/group01/male_07.mdl" },
	},
	recompenses = {
		nom = "Récompenses", ligne = "E · tes récompenses (F6)",
		modeles = { "models/player/suits/group3/male_06_shirt_tie.mdl", "models/player/suits/group2/male_02_open_tie.mdl",
			"models/player/group01/male_03.mdl" },
	},
	reglement = {
		nom = "Règlement", ligne = "E · les règles et les armes",
		modeles = { "models/player/suits/group3/male_09_shirt.mdl", "models/player/suits/group1/male_04_shirt.mdl",
			"models/player/group02/male_06.mdl" },
	},
}
T.PnjOrdre = { "boutique", "recompenses", "reglement" }
T.PnjDistance = 160
T.PnjBoite = { Vector(-14, -14, 0), Vector(24, 14, 76) }




function T.Donnees()
	return T.Cartes and T.Cartes[string.lower(game.GetMap() or "")] or nil
end



function T.Present()
	if SERVER then return T.EstLa == true end
	return GetGlobal2Bool("kvn_terminal", false)
end

function T.Dans(b, p)
	if not (b and p) then return false end
	local mn, mx = b.min, b.max
	return p.x >= mn.x and p.x <= mx.x and p.y >= mn.y and p.y <= mx.y and p.z >= mn.z and p.z <= mx.z
end

function T.DansTerminal(p) local d = T.Donnees() return d ~= nil and T.Dans(d.terminal.boite, p) end
function T.DansSalon(p) local d = T.Donnees() return d ~= nil and T.Dans(d.salon.boite, p) end
function T.DansDefi(p) local d = T.Donnees() return d ~= nil and d.defi ~= nil and T.Dans(d.defi.boite, p) end
function T.DansStaff(p) local d = T.Donnees() return d ~= nil and T.Dans(d.staff.boite, p) end

function T.DansZoneAFK(p) return T.DansSalon(p) or T.DansDefi(p) end


function T.Quartier(p)
	local d = T.Donnees()
	if not d then return nil end
	for _, nom in ipairs(T.Ordre) do
		local po = d.portails[nom]
		if po and T.Dans(po.quartier, p) then return nom end
	end
	return nil
end




function T.Portail(p)
	local d = T.Donnees()
	if not d then return nil end
	for _, nom in ipairs(T.Ordre) do
		local po = d.portails[nom]
		if po then
			local c, n = po.centre, po.normale
			local dx, dy = p.x - c.x, p.y - c.y
			local prof = -(dx * n[1] + dy * n[2])
			local lat = dx * -n[2] + dy * n[1]
			if prof >= po.declencheur[1] and prof <= po.declencheur[2] and math.abs(lat) <= po.largeur / 2 - 12
				and p.z >= c.z - 24 and p.z <= c.z + po.hauteur then
				return nom
			end
		end
	end
	return nil
end



function T.EstAFK(ply)
	return IsValid(ply) and TEAM_AFK ~= nil and ply:Team() == TEAM_AFK
end



function T.AfkRefus(ply)
	if not IsValid(ply) then return "Indisponible." end
	if not T.Present() then return "Le Salon n'est pas encore ouvert." end
	if ply.getDarkRPVar and ply:getDarkRPVar("wanted") then return "Pas pendant un avis de recherche." end
	if ply.isArrested and ply:isArrested() then return "Pas en prison." end
	if (KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(ply)) or (ply.IsHandcuffed and ply:IsHandcuffed()) then
		return "Pas avec les menottes aux poignets."
	end
	if ply:InVehicle() then return "Descends d'abord de ton véhicule." end
	return nil
end

function T.AfkPossible(ply) return T.AfkRefus(ply) == nil end



local N = KAVEN.Net

N.Declarer("kvn.terminal.pnj", { champs = { { nom = "genre", type = "chaine", max = 16 } } })

N.Declarer("kvn.terminal.quartiers", { champs = {
	{ nom = "mairie", type = "entier" }, { nom = "riche", type = "entier" },
	{ nom = "indus", type = "entier" }, { nom = "port", type = "entier" },
} })

