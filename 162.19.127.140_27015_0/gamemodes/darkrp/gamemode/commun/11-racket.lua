-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/11-racket.lua










































KAVEN.Racket = KAVEN.Racket or {}
local R = KAVEN.Racket

R.Min, R.Max, R.Pas = 1000, 25000, 500
R.Propositions = { 2000, 5000, 10000, 25000 }
R.Defaut = 10000

R.Portee = 150
R.Fuite = 450
R.Delai = 20
R.Attente = 60
R.Refus = 180
R.Repos = 1200
R.Arrivee = 600
R.Touche = KEY_G





R.Illegaux = { ["Criminels"] = true, ["Farm illégal"] = true, ["Famille"] = true }
R.Proteges = { ["Police"] = true, ["Gouvernement"] = true }


R.VarPret = "kvn_racket_pret"
R.VarTranquille = "kvn_racket_tranquille"

local function categorie(ply)
	local metier = RPExtraTeams and RPExtraTeams[ply:Team()]
	return metier and metier.category
end



local CLANS = { parrain = "mafieux" }
function R.Clan(ply)
	local nom = string.lower(team.GetName(ply:Team()) or "")
	nom = string.gsub(nom, "^chef%s+", "")
	return CLANS[nom] or nom
end


function R.ArmeEnMain(ply)
	local arme = ply:GetActiveWeapon()
	return IsValid(arme) and string.sub(arme:GetClass(), 1, 5) == "arc9_"
end


function R.Racketteur(ply)
	if not (IsValid(ply) and ply:Alive()) then return false end
	if not R.Illegaux[categorie(ply)] then return false end
	if ply:InVehicle() then return false end
	if ply.getDarkRPVar and ply:getDarkRPVar("Arrested") then return false end
	return R.ArmeEnMain(ply)
end



function R.Cible(ply, cible)
	if not (IsValid(cible) and cible:IsPlayer() and cible:Alive()) or cible == ply then return false end
	if cible:InVehicle() or cible:GetMoveType() == MOVETYPE_NOCLIP then return false end
	if R.Proteges[categorie(cible)] then return false end
	if R.Clan(cible) == R.Clan(ply) then return false end
	if cible.getDarkRPVar and cible:getDarkRPVar("Arrested") then return false end
	return true
end


function R.Arrondir(montant)
	montant = math.floor((tonumber(montant) or R.Defaut) / R.Pas + 0.5) * R.Pas
	return math.Clamp(montant, R.Min, R.Max)
end


function R.Duree(secondes)
	secondes = math.max(0, math.ceil(secondes))
	if secondes < 60 then return secondes .. " s" end
	local m, s = math.floor(secondes / 60), secondes % 60
	return s == 0 and (m .. " min") or string.format("%d min %02d", m, s)
end



local N = KAVEN.Net


N.Declarer("kvn.racket.exiger", {
	cadence = 1,
	vivant = true,
	champs = {
		{ nom = "cible", type = "joueur", distance = R.Portee + 60 },
		{ nom = "montant", type = "entier", min = R.Min, max = R.Max },
	},
})


N.Declarer("kvn.racket.repondre", {
	cadence = 2,
	vivant = true,
	champs = {
		{ nom = "payer", type = "booleen" },
	},
})


N.Declarer("kvn.racket.demande", {
	champs = {
		{ nom = "racketteur", type = "joueur" },
		{ nom = "montant", type = "entier", min = 0, max = R.Max },
		{ nom = "delai", type = "entier", min = 0, max = 60 },
	},
})


N.Declarer("kvn.racket.attente", {
	champs = {
		{ nom = "victime", type = "joueur" },
		{ nom = "montant", type = "entier", min = 0, max = R.Max },
		{ nom = "delai", type = "entier", min = 0, max = 60 },
	},
})



N.Declarer("kvn.racket.fin", {
	champs = {},
})

