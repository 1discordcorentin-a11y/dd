-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/53b-sondages.lua














KAVEN.Sondages = KAVEN.Sondages or {}
local S = KAVEN.Sondages

S.QuestionMax = 80
S.ChoixMax = 30
S.ChoixMin, S.ChoixNb = 2, 4
S.Durees = { 30, 60, 120, 300 }
S.DureeDefaut = 60
S.ResultatDuree = 12


S.FINI, S.VOTE, S.RESULTAT = 0, 1, 2


local REPLI = { fondateur = true, superadmin = true, gerant = true, responsable = true }
function S.Peut(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	local ST = KAVEN.Staff
	if ST and ST.EstHautGrade then return ST.EstHautGrade(ply) == true end
	local V = KAVEN.VIP
	local g = string.lower((V and V.GroupeReel and V.GroupeReel(ply)) or ply:GetUserGroup() or "")
	return REPLI[g] == true
end



function S.Nettoyer(s, max)
	local H = KAVEN.AnnoncesAdmin
	if H and H.Nettoyer then return H.Nettoyer(s, max) end
	s = string.Trim((string.gsub(string.gsub(tostring(s or ""), "[%c\127]", " "), " +", " ")))
	return string.sub(s, 1, max * 2)
end


function S.Temps(secondes)
	secondes = math.max(0, math.floor(tonumber(secondes) or 0))
	return string.format("%d:%02d", math.floor(secondes / 60), secondes % 60)
end



local N = KAVEN.Net


N.Declarer("kvn.sondage.ouvrir", { cadence = 2 })


N.Declarer("kvn.sondage.menu", {
	champs = {
		{ nom = "actif", type = "booleen" },
	},
})


N.Declarer("kvn.sondage.lancer", {
	cadence = 1,
	champs = {
		{ nom = "question", type = "chaine", max = S.QuestionMax * 4 },
		{ nom = "n", type = "entier", min = S.ChoixMin, max = S.ChoixNb },
		{ nom = "c1", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c2", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c3", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c4", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "duree", type = "entier", min = 10, max = 600 },
	},
})


N.Declarer("kvn.sondage.terminer", { cadence = 1 })


N.Declarer("kvn.sondage.reponse", {
	champs = {
		{ nom = "ok", type = "booleen" },
		{ nom = "texte", type = "chaine", max = 200 },
	},
})


N.Declarer("kvn.sondage.voter", {
	cadence = 2,
	champs = {
		{ nom = "id", type = "entier", min = 0, max = 2147483647 },
		{ nom = "choix", type = "entier", min = 1, max = S.ChoixNb },
	},
})



N.Declarer("kvn.sondage.etat", {
	champs = {
		{ nom = "id", type = "entier", min = 0, max = 2147483647 },
		{ nom = "phase", type = "entier", min = 0, max = 2 },
		{ nom = "question", type = "chaine", max = S.QuestionMax * 4 },
		{ nom = "n", type = "entier", min = 0, max = S.ChoixNb },
		{ nom = "c1", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c2", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c3", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "c4", type = "chaine", max = S.ChoixMax * 4 },
		{ nom = "v1", type = "entier", min = 0, max = 65535 },
		{ nom = "v2", type = "entier", min = 0, max = 65535 },
		{ nom = "v3", type = "entier", min = 0, max = 65535 },
		{ nom = "v4", type = "entier", min = 0, max = 65535 },
		{ nom = "reste", type = "entier", min = 0, max = 600 },
		{ nom = "duree", type = "entier", min = 0, max = 600 },
		{ nom = "moi", type = "entier", min = 0, max = S.ChoixNb },
		{ nom = "auteur", type = "chaine", max = 128 },
	},
})

