-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/34-listes-blanches.lua


























KAVEN.ListeBlanche = KAVEN.ListeBlanche or {}
local LB = KAVEN.ListeBlanche

LB.NW = "kvn_wl"
LB.NWChef = "kvn_wl_chef"
LB.Net = "kvn_wl"
LB.Actions = { ouvrir = 1, ajouter = 2, retirer = 3, chef = 4 }
LB.Refus = "Famille sur liste blanche : demande au chef de la famille ou ouvre un ticket (@ dans le chat)."







LB.NWActifs = "kvn_wl_actifs"
LB.NetListes = "kvn_listes"
LB.ActionsListes = { ouvrir = 1, renvoyer = 2, interdire = 3, lever = 4, activer = 5, ajouter = 6, retirer = 7,
	chef = 8, grade = 9 }

LB.Durees = {
	{ s = 1800, nom = "30 minutes" }, { s = 3600, nom = "1 heure" }, { s = 86400, nom = "1 jour" },
	{ s = 3 * 86400, nom = "3 jours" }, { s = 7 * 86400, nom = "7 jours" }, { s = 30 * 86400, nom = "30 jours" },
	{ s = 0, nom = "Définitive" },
}
LB.DureeMaxChef = 7 * 86400
LB.RenvoiDelai = 5 * 60



LB.GradesResponsables = { superadmin = true, fondateur = true, gerant = true, responsable = true, sadmin = true }



function LB.EstGere(metier)
	if not istable(metier) then return false end
	if metier.kaven_wl == true then return true end
	if not isstring(metier.command) then return false end

	if SERVER and LB.Actifs then return LB.Actifs[metier.command] ~= nil end
	return string.find(GetGlobalString(LB.NWActifs, ""), "," .. metier.command .. ",", 1, true) ~= nil
end


function LB.Responsable(ply)
	if not IsValid(ply) then return false end
	local g = ply.GetUserGroup and ply:GetUserGroup() or "user"
	return LB.GradesResponsables[g] == true
end


function LB.Metiers()
	local t = {}
	for i, m in ipairs(RPExtraTeams or {}) do
		if LB.EstGere(m) and isstring(m.command) then
			t[#t + 1] = { cmd = m.command, nom = m.name, equipe = m.team or i, couleur = m.color, max = m.max }
		end
	end
	return t
end


function LB.Metier(cmd)
	for _, m in ipairs(RPExtraTeams or {}) do
		if m.command == cmd and LB.EstGere(m) then return m end
	end
end

local function dans(liste, cmd)
	return isstring(cmd) and string.find(liste, "," .. cmd .. ",", 1, true) ~= nil
end


function LB.A(ply, cmd)
	if not IsValid(ply) then return false end
	return dans(ply:GetNWString(LB.NW, ""), cmd) or dans(ply:GetNWString(LB.NWChef, ""), cmd)
end


function LB.Chef(ply, cmd)
	return IsValid(ply) and dans(ply:GetNWString(LB.NWChef, ""), cmd)
end






function LB.Admin(ply)
	return LB.Responsable(ply)
end



function LB.PeutGerer(ply, cmd)
	if LB.Chef(ply, cmd) then return true end
	for _, m in ipairs(RPExtraTeams or {}) do
		if m.command == cmd then
			if m.kaven_wl == true then return LB.Admin(ply) end
			return LB.Responsable(ply)
		end
	end
	return false
end


function LB.PeutOuvrir(ply)

	return LB.Admin(ply) or (IsValid(ply) and ply:GetNWString(LB.NWChef, "") ~= "")
		or (LB.EstRecruteur ~= nil and LB.EstRecruteur(ply))
end


function LB.PeutOuvrirListes(ply)
	return LB.Responsable(ply) or (IsValid(ply) and ply:GetNWString(LB.NWChef, "") ~= "")
end



do
	local J = KAVEN.Journal
	if J and J.TypesJournal then
		J.TypesJournal.liste_metier = "liste blanche ou noire d'un metier, renvoi, chef, grade : quoi, qui, par qui, duree, raison"
	end
	if J and J.Categories and J.TypeVersCategorie and not J.TypeVersCategorie.liste_metier then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "metiers" then
				cat.types[#cat.types + 1] = "liste_metier"
				J.TypeVersCategorie.liste_metier = "metiers"
			end
		end
	end
end

