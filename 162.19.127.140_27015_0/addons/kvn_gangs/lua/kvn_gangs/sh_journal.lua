-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_journal.lua















local G = KvnGangs

G.TypesJournal = {
	guerre_famille = "guerre de familles : déclaration, réponse, début, paix, fin (qui, contre qui, raison, score)",
	casse_famille = "casse de familles : proposition, réponses, départ, action, main prise, butin, annulation",
	gestion_famille = "gestion d'une famille achetée : recrutement, renvoi, grade, bras droit, avertissement, nom d'un grade",
	mallette_famille = "mallette des familles : chute, ramassée, lâchée, livrée au Receleur, saisie, perdue",
}

local function inscrire()
	local J = KAVEN and KAVEN.Journal
	if J and J.TypesJournal then
		for t, d in pairs(G.TypesJournal) do J.TypesJournal[t] = J.TypesJournal[t] or d end
	end
	if J and J.Categories and J.TypeVersCategorie then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "vie" then
				for t in pairs(G.TypesJournal) do
					if not J.TypeVersCategorie[t] then
						cat.types[#cat.types + 1] = t
						J.TypeVersCategorie[t] = "vie"
					end
				end
			end
		end
	end

	if J and J.Motifs and not J.Motifs.casse then
		J.Motifs.casse = { nom = "Casse de familles", sens = "+" }
		if J.OrdreMotifs then J.OrdreMotifs[#J.OrdreMotifs + 1] = "casse" end
	end
	if J and J.Motifs and not J.Motifs.mallette then
		J.Motifs.mallette = { nom = "Mallette des familles", sens = "+" }
		if J.OrdreMotifs then J.OrdreMotifs[#J.OrdreMotifs + 1] = "mallette" end
	end
	if SERVER then
		local E = KAVEN and KAVEN.Events
		if E and istable(E.Types) then
			for t, d in pairs(G.TypesJournal) do E.Types[t] = E.Types[t] or d end
		end
		local L = KAVEN and KAVEN.Ledger
		if L and istable(L.Motifs) and not L.Motifs.casse then
			L.Motifs.casse = { sens = "+", texte = "part d'un casse de familles (kvn_gangs)" }
		end
		if L and istable(L.Motifs) and not L.Motifs.mallette then
			L.Motifs.mallette = { sens = "+", texte = "part d'une mallette livrée au Receleur (kvn_gangs)" }
		end
	end
end

hook.Add("PostGamemodeLoaded", "KvnGangs_Journal", function() inscrire() end)
if GAMEMODE then inscrire() end

if CLIENT then return end


function G.Journal(genre, acteur, data, cible)
	local E = KAVEN and KAVEN.Events
	if not (E and E.Log and E.Types and E.Types[genre]) then return end
	E.Log(genre, IsValid(acteur) and acteur or nil, { target64 = cible, data = data })
end



function G.Verser(ply, montant, ref, detail, rappel, motif)
	local L = KAVEN and KAVEN.Ledger
	if not (IsValid(ply) and L and L.Move) then
		if rappel then rappel(false, "absent") end
		return
	end
	L.Move(ply:SteamID64(), math.floor(montant), motif or "casse", ref, detail, function(ok, code)
		if (ok or code == "deja") and IsValid(ply) and L.RechargerSolde then L.RechargerSolde(ply) end
		if rappel then rappel(ok or code == "deja", code) end
	end)
end



function G.Notifier(cible, genre, texte, opts)
	if cible == nil then return end
	if KvnNotif and KvnNotif.Envoyer then
		KvnNotif.Envoyer(cible, genre, texte, opts)
		return
	end
	local liste = (istable(cible) and not cible.IsPlayer) and cible or { cible }
	for _, p in ipairs(liste) do
		if IsValid(p) and DarkRP and DarkRP.notify then DarkRP.notify(p, genre == "erreur" and 1 or 0, 6, texte) end
	end
end


function G.Chat(cible, ...)
	if cible == nil then return end
	G.Envoyer(G.OP.CHAT, { s = { ... } }, cible)
end

