-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_page_casses.lua







local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette
local OP = G.OP

local P = { id = "casses", nom = "Casses", icone = "casse", ordre = 40 }

local OR = Color(255, 209, 102)
local ORANGE = Color(255, 159, 67)

local ICONES = { remorque = "camion", coffre = "perceuse", largage = "parachute", planque = "etagere" }

local function carte(x, y, w, h, c, a)
	D.Verre(x, y, w, h, 20, 12, 34, nil, 70)
	if c and (a or 0) > 0 then
		D.Masque(x, y, w, h, 20)
		D.Lueur(x + w * 0.08, y + h * 0.1, w * 0.9, h * 1.6, c, a)
		D.FinMasque()
	end
end

local function pastille(texte, x, y, c, align)
	local css = 11
	local w = D.LargeurCapitales(texte, css, 0.1) + D.S(20)
	local h = D.S(24)
	if align == 2 then x = x - w end
	D.Boite(x, y, w, h, 10, c, 34)
	D.Filet(x, y, w, h, 10, c, 110)
	D.Capitales(texte, css, x + w / 2, y + h / 2 + css * 0.36 * D.k, c, 0.1, 1)
	return w
end

local cache = {}
local function chrono(fin)
	local s = math.floor(math.max(0, (fin or 0) - CurTime()))
	local c = cache[fin]
	if not c or c.s ~= s then
		c = c or {}
		c.s, c.texte = s, G.Minuteur(s)
		cache[fin] = c
	end
	return c.texte
end

function P.pastille(etat)
	local c = etat.casse
	if c and c.proposition and c.proposition.reponse == nil and c.decideur then return OR end
	if c and c.enCours and c.enCours.phase ~= "fini" and c.enCours.phase ~= "annule" then return OR end
	return nil
end

function P.titre(etat)
	local c = etat.casse
	if c and c.enCours then return "Casse en cours" end
	if c and c.proposition then return "Un casse se monte" end
	return "Casses"
end

function P.sousTitre(etat)
	return "Rappel : 3 sommations avant de tirer."
end



local function blocProposition(x, y, w, c, t, Z)
	local S = D.S
	local pr = c.proposition
	local h = S(214)
	carte(x, y, w, h, OR, 46)
	D.Filet(x, y, w, h, 20, OR, 90)
	D.Icone(ICONES[pr.scenario] or "casse", x + S(26), y + S(28), S(44), OR, 255)
	D.Capitales("Proposition de casse", 12, x + S(86), y + S(40), OR, 0.12, 0)
	D.Texte(D.Tronquer(pr.nom .. " · " .. pr.lieu, "titre", 24, w - S(300)), "titre", 24, x + S(86), y + S(70), t.texte, 0)
	local lignes = D.Couper(pr.accroche or "", "moyen", 15, w - S(330))
	for i = 1, math.min(2, #lignes) do
		D.Texte(lignes[i], "moyen", 15, x + S(86), y + S(96) + (i - 1) * S(20), t.texte, 0, D.T2)
	end
	local butin = pr.butin == "armes" and (G.Config.ButinArmes() .. " en mallettes, sans argent.")
		or (G.Argent(c.butin or 400000) .. " au total, partagés entre les présents, sans armes.")
	D.Texte(D.Tronquer("Butin : " .. butin,
		"moyen", 14, w - S(330)), "moyen", 14, x + S(86), y + S(146), t.texte, 0, D.T3)
	D.Texte(D.Tronquer((pr.acceptes or 0) .. " famille" .. ((pr.acceptes or 0) > 1 and "s" or "") .. " sur le coup (" .. (pr.min or 2) .. " au minimum)",
		"fort", 14, w - S(330)), "fort", 14, x + S(86), y + S(176), t.texte, 0, D.T2)
	D.Texte(chrono(pr.expire), "titre", 30, x + w - S(26), y + S(64), OR, 2)
	D.Texte("pour répondre", "moyen", 13, x + w - S(26), y + S(86), t.texte, 2, D.T3)
	local bw, bh = S(150), S(44)
	if pr.reponse == true then
		pastille("Ta famille est sur le coup", x + w - S(26), y + h - S(26) - S(24), D.VERT, 2)
	elseif pr.reponse == false then
		pastille("Ta famille passe", x + w - S(26), y + h - S(26) - S(24), t.texte, 2)
	elseif c.decideur then
		D.Bouton(Z, "c_oui", x + w - S(26) - bw * 2 - S(10), y + h - S(26) - bh, bw, bh, "On y va", t, "plein", true, function()
			TB.Action(OP.REPONDRE_CASSE, { oui = true })
		end)
		D.Bouton(Z, "c_non", x + w - S(26) - bw, y + h - S(26) - bh, bw, bh, "On passe", t, "verre", true, function()
			TB.Action(OP.REPONDRE_CASSE, { oui = false })
		end)
	else
		D.Texte("Ton chef doit répondre.", "fort", 14, x + w - S(26), y + h - S(34), t.texte, 2, D.T2)
	end
	return h
end

local function blocEnCours(x, y, w, c, t)
	local S = D.S
	local e = c.enCours
	local sc = G.Config.Scenarios[e.scenario] or {}
	local h = S(232)
	local tenant = e.tenant
	if tenant and not tenant.couleurC then tenant.couleurC = Color(tenant.couleur[1], tenant.couleur[2], tenant.couleur[3]) end
	local tc = tenant and tenant.couleurC or t.accent
	carte(x, y, w, h, tc, 40)
	D.Icone(ICONES[e.scenario] or "casse", x + S(26), y + S(28), S(44), t.accent, 255)
	D.Capitales(e.phase == "fini" and "Casse terminé" or "Casse en cours", 12, x + S(86), y + S(40), t.accent, 0.12, 0)
	D.Texte(D.Tronquer((sc.nom or "Casse") .. " · " .. (e.lieu or ""), "titre", 24, w - S(300)), "titre", 24, x + S(86), y + S(70), t.texte, 0)
	D.Texte(D.Tronquer(e.consigne or "", "fort", 15, w - S(330)), "fort", 15, x + S(86), y + S(98), t.texte, 0, D.T2)
	if e.phase ~= "fini" and e.phase ~= "annule" then
		D.Texte(chrono(e.fin), "titre", 30, x + w - S(26), y + S(64), t.texte, 2)
		D.Texte("avant l'annulation", "moyen", 13, x + w - S(26), y + S(86), t.texte, 2, D.T3)
	end

	local by = y + S(134)
	local prog = G.ProgressionCasse and (G.EtatCasse.actif and G.ProgressionCasse() or e.prog) or (e.prog or 0)
	local tenir = e.tenir or 300
	local qui = tenant and tenant.nom or "Personne ne tient"
	D.Texte(D.Tronquer(qui, "fort", 16, w * 0.6), "fort", 16, x + S(26), by, tenant and tc or t.texte, 0, tenant and 255 or D.T3)
	D.Texte(G.Minuteur(tenir - prog), "titre", 18, x + w - S(26), by, t.texte, 2)
	D.Jauge(x + S(26), by + S(14), w - S(52), S(10), prog / tenir, tc, 255, 22)
	local etatTxt
	if e.phase == "fini" then
		etatTxt = e.gagnant and ("Gagné par " .. e.gagnant.nom) or "Terminé"
	elseif not e.action then etatTxt = "En attente de l'action sur place"
	elseif e.bloque then etatTxt = sc.bloque or "La barre attend"
	elseif e.conteste then etatTxt = "Zone contestée : la barre attend"
	elseif e.perteFin then etatTxt = "Personne dans la zone : la barre va être perdue"
	elseif tenant then etatTxt = e.nous and "Ta famille tient la zone" or "Une autre famille tient la zone"
	else etatTxt = "Reprends la main sur place (E tenu sur l'objet)" end
	D.Texte(D.Tronquer(etatTxt, "moyen", 14, w - S(52)), "moyen", 14, x + S(26), by + S(46), (e.conteste or e.perteFin) and ORANGE or t.texte, 0, D.T2)
	D.Icone("repere", x + S(26), y + h - S(34), S(16), t.texte, 160)
	D.Texte("Le GPS de ton téléphone t'y mène.", "moyen", 13, x + S(48), y + h - S(21), t.texte, 0, D.T3)
	if e.part and e.part > 0 then
		D.Texte(((e.payes or 0) > 1 and "Par présent : " or "Au seul présent : ") .. G.Argent(e.part), "titre", 18, x + w - S(26), y + h - S(20), OR, 2)
	elseif e.butin and e.phase ~= "annule" and not (e.phase == "fini" and e.butin == "argent") then

		D.Texte("Butin : " .. G.Config.ButinTexte(e.butin), "titre", 18, x + w - S(26), y + h - S(20), OR, 2)
	end
	return h
end

local function blocRegles(x, y, w, c, t)
	local S = D.S
	local h = S(158)
	carte(x, y, w, h, t.lueur, 22)
	D.Icone("casse", x + S(26), y + S(28), S(40), t.accent, 230)
	D.Texte("Pas de casse en ce moment", "titre", 22, x + S(82), y + S(54), t.texte, 0)
	local texte = "Un casse tombe toutes les 30 min environ, quand " .. (c.orgasMin or 2) .. " familles sont en ville avec "
		.. (c.presentsMin or 2) .. " joueurs chacune. Toutes les familles en ville y vont : le GPS du téléphone vous y mène. Sur place : une action, puis "
		.. G.Duree(c.tenir or 300) .. " à tenir la zone. Butin, annoncé au départ : " .. G.Argent(c.butin or 400000)
		.. " partagés entre les présents de la famille qui gagne, ou " .. G.Config.ButinArmes() .. "."
	local lignes = D.Couper(texte, "moyen", 14, w - S(110))
	for i = 1, math.min(4, #lignes) do
		D.Texte(lignes[i], "moyen", 14, x + S(82), y + S(80) + (i - 1) * S(19), t.texte, 0, D.T2)
	end
	return h
end


local function blocScenarios(x, y, w, t)
	local S = D.S
	D.Texte("Ce qui peut tomber", "fort", 17, x, y + S(20), t.texte, 0)
	local gap = S(12)
	local n = #G.Config.OrdreScenarios
	local tw = (w - gap * (n - 1)) / n
	local th = S(150)
	local ty = y + S(36)
	for i, cle in ipairs(G.Config.OrdreScenarios) do
		local sc = G.Config.Scenarios[cle]
		local tx = x + (i - 1) * (tw + gap)
		D.Verre(tx, ty, tw, th, 14, 10, 30)
		D.Icone(ICONES[cle] or "casse", tx + S(16), ty + S(18), S(30), t.accent, 230)
		D.Texte(D.Tronquer(sc.nom, "titre", 17, tw - S(32)), "titre", 17, tx + S(16), ty + S(74), t.texte, 0)
		D.Texte(D.Tronquer(sc.lieu, "fort", 13, tw - S(32)), "fort", 13, tx + S(16), ty + S(94), t.accent, 0, 220)
		local lignes = D.Couper(sc.accroche or "", "moyen", 12, tw - S(32))
		for j = 1, math.min(2, #lignes) do
			D.Texte(lignes[j], "moyen", 12, tx + S(16), ty + S(114) + (j - 1) * S(16), t.texte, 0, D.T3)
		end
	end
	return S(36) + th
end

local function blocDerniers(x, y, w, etat, t)
	local S = D.S
	local hist = etat.historique and etat.historique.casses
	if not hist or #hist == 0 then return 0 end
	D.Texte("Derniers casses", "fort", 17, x, y + S(20), t.texte, 0)
	local ly = y + S(34)
	for i = 1, math.min(3, #hist) do
		local l = hist[i]
		local sc = G.Config.Scenarios[l.scenario] or {}
		D.Verre(x, ly, w, S(44), 10, 8, 22)
		D.Texte(D.Tronquer((sc.nom or "Casse") .. " · " .. (l.lieu or ""), "fort", 14, w * 0.5), "fort", 14, x + S(16), ly + S(28), t.texte, 0)
		D.Texte(G.Date(l.debut), "moyen", 13, x + w * 0.52, ly + S(28), t.texte, 0, D.T3)
		local mot, c = "Annulé", t.texte
		if l.issue == "gagne" then
			if l.nous then mot, c = "Gagné · " .. G.Argent(l.part) .. ((l.presents or 0) > 1 and (" × " .. l.presents) or ""), D.VERT else mot, c = "Perdu · " .. (l.gagnant or "?"), ORANGE end
		end
		D.Texte(D.Tronquer(mot, "fort", 13, w * 0.3), "fort", 13, x + w - S(16), ly + S(28), c, 2)
		ly = ly + S(50)
	end
	return ly - y
end

function P.Dessiner(p, x, y, w, h, etat, Z)
	local c = etat.casse
	if not c then return end
	local t = D.T
	local S = D.S
	local cy = y
	if c.proposition then cy = cy + blocProposition(x, cy, w, c, t, Z) + S(16) end
	if c.enCours then cy = cy + blocEnCours(x, cy, w, c, t) + S(16) end
	if not c.proposition and not c.enCours then cy = cy + blocRegles(x, cy, w, c, t) + S(16) end
	if cy + S(186) <= y + h then cy = cy + blocScenarios(x, cy, w, t) + S(16) end
	if cy + S(80) <= y + h then blocDerniers(x, cy, w, etat, t) end
end

TB.AjouterPage(P)

