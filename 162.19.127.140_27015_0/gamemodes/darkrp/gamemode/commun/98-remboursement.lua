-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/98-remboursement.lua











KAVEN.Rembourse = KAVEN.Rembourse or {}
local RB = KAVEN.Rembourse








RB.Droit = "kaven_rembourser"

if CAMI and CAMI.RegisterPrivilege then
	CAMI.RegisterPrivilege({
		Name = RB.Droit,
		MinAccess = "admin",
		Description = "KAVEN : rembourser la mort d'un joueur (ses armes, son gilet, l'argent perdu)",
	})
end






do
	local J = KAVEN.Journal
	if J and J.Categories and J.TypeVersCategorie and not J.TypeVersCategorie.remboursement then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "morts" then
				cat.types[#cat.types + 1] = "remboursement"
				J.TypeVersCategorie.remboursement = "morts"
			end
		end
	end
	if J and J.TypesJournal then
		J.TypesJournal.remboursement = "mort remboursee par le staff : a qui, par qui, quelle mort, armes, gilet, argent"
	end

	if J and J.Motifs and not J.Motifs.remboursement then
		J.Motifs.remboursement = { nom = "Remboursement (staff)", sens = "+" }
		if J.OrdreMotifs then table.insert(J.OrdreMotifs, math.min(8, #J.OrdreMotifs + 1), "remboursement") end
	end
end

