-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_page_guerre.lua








local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette
local OP = G.OP

local P = { id = "guerre", nom = "Guerre", icone = "guerre", ordre = 30 }

local BLANC = Color(255, 255, 255)
local ORANGE = Color(255, 159, 67)
local NOIR = Color(0, 0, 0)
local ROUGE_DOUX = Color(240, 106, 90)


local MOTS = {
	guerre_eux = "En guerre", delai_eux = "Au repos", effectif_eux = "Trop peu", decideur_eux = "Pas de chef",
	demande_eux = "Occupée", repos = "A refusé",
}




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


local cache = { s = -1 }
local function chrono(fin)
	local reste = math.max(0, (fin or 0) - CurTime())
	local s = math.floor(reste)
	local c = cache[fin]
	if not c or c.s ~= s then
		c = c or {}
		c.s, c.texte = s, G.Minuteur(s)
		cache[fin] = c
	end
	return c.texte, reste
end



P.choix = nil
P.defile = 0

function P.pastille(etat)
	local g = etat.guerre
	if not g then return nil end
	if g.entrante or (g.actuelle and g.actuelle.paix and not g.actuelle.paix.deNous) then return D.ROUGE end
	if g.actuelle then return ROUGE_DOUX end
	return nil
end

function P.titre(etat)
	return (etat.guerre and etat.guerre.actuelle) and "En guerre" or "Guerre"
end

function P.sousTitre(etat)
	local g = etat.guerre
	if g and g.actuelle then return "Tir à vue autorisé entre vos deux familles, jusqu'à la fin du temps." end
	return "30 minutes de tir à vue entre deux familles. 3 joueurs en ville de chaque côté, chef compris."
end

local function retirerChamp()
	if IsValid(P.champ) then P.champ:Remove() end
	P.champ, P.raison = nil, ""
end

function P.Entree(p, etat)
	P.defile = 0
	P.choix = nil
	retirerChamp()
end

function P.Sortie(p)
	retirerChamp()
end

function P.Maj(p, etat, partie)


	local g = etat.guerre
	if g and (g.actuelle or g.sortante) then retirerChamp() P.choix = nil end
end

function P.Molette(p, delta)
	P.defile = math.max(0, (P.defile or 0) - delta * D.S(60))
end



local function blocActuelle(x, y, w, g, t, Z, decideur)
	local S = D.S
	local a = g.actuelle
	local h = S(176)
	local eux = D.ThemeOrga(a.contreId)
	carte(x, y, w, h, D.ROUGE, 46)

	D.Capitales("En guerre contre", 12, x + S(26), y + S(36), D.ROUGE_CLAIR, 0.12, 0)
	D.Embleme(G.Sigle(a.contreId), x + S(26), y + S(50), S(52), eux)
	local nomW = w * 0.34
	local cssN = D.Ajuster(a.contre, "titre", 26, nomW, 18)
	D.Texte(D.Tronquer(a.contre, "titre", cssN, nomW), "titre", cssN, x + S(92), y + S(84), t.texte, 0)
	D.Texte(a.declaree and "Vous avez déclaré" or "Ils ont déclaré", "moyen", 14, x + S(92), y + S(106), t.texte, 0, D.T3)

	local cxS = x + w * 0.56
	local nous, leur = tostring(a.nous or 0), tostring(a.eux or 0)
	D.Texte(nous, "titre", 56, cxS - S(22), y + S(98), t.accent, 2)
	D.Texte("à", "moyen", 18, cxS, y + S(92), t.texte, 1, D.T3)
	D.Texte(leur, "titre", 56, cxS + S(22), y + S(98), eux.accent, 0)
	D.Capitales("Éliminations", 11, cxS, y + S(122), t.texte, 0.12, 1, D.T3)

	local txt, reste = chrono(a.fin)
	D.Texte(txt, "titre", 34, x + w - S(26), y + S(76), t.texte, 2)
	D.Texte("restantes", "moyen", 14, x + w - S(26), y + S(98), t.texte, 2, D.T3)
	local duree = math.max(1, (a.fin or 0) - (a.debut or 0))
	D.Jauge(x + S(26), y + h - S(18), w - S(52), S(5), 1 - reste / duree, D.ROUGE, 220, 18, true)

	if a.raison and a.raison ~= "" then
		D.Texte(D.Tronquer("« " .. a.raison .. " »", "moyen", 14, w * 0.5), "moyen", 14, x + S(26), y + h - S(34), t.texte, 0, D.T2)
	end

	local bw, bh = S(196), S(40)
	local bx, by = x + w - S(26) - bw, y + h - S(34) - bh - S(4)
	if a.paix and a.paix.deNous then
		local ptxt = chrono(a.paix.expire)
		pastille("Paix proposée · " .. ptxt, x + w - S(26), by + S(8), D.VERT, 2)
	elseif a.paix then
		if decideur then
			D.Bouton(Z, "paix_oui", bx - bw - S(10), by, bw, bh, "Accepter la paix", t, "plein", true, function()
				TB.Action(OP.REPONDRE_PAIX, { oui = true })
			end)
			D.Bouton(Z, "paix_non", bx, by, bw, bh, "Refuser", t, "verre", true, function()
				TB.Action(OP.REPONDRE_PAIX, { oui = false })
			end)
		else
			pastille("Paix proposée par l'adversaire", x + w - S(26), by + S(8), D.VERT, 2)
		end
	elseif decideur then
		D.Bouton(Z, "paix", bx, by, bw, bh, "Proposer la paix", t, "verre", true, function()
			TB.Modale("Proposer la paix ?", "Si " .. a.contre .. " accepte dans la minute, la guerre s'arrête tout de suite, au score actuel. Le délai d'une heure s'applique quand même.",
				{ { texte = "Annuler", style = "verre" }, { texte = "Proposer", style = "plein", action = function() TB.Action(OP.PAIX) end } })
		end)
	end
	return h
end

local function blocPaix(x, y, w, g, t)
	local S = D.S
	local h = S(116)
	carte(x, y, w, h, t.lueur, 26)
	D.Icone("paix", x + S(26), y + S(30), S(36), t.accent, 230)
	D.Texte("En paix", "titre", 26, x + S(78), y + S(58), t.texte, 0)
	local sous
	if g.delai then
		local txt = chrono(g.delai)
		sous = "Prochaine guerre possible dans " .. txt .. "."
	else
		sous = "Aucune guerre en cours."
	end
	D.Texte(sous, "moyen", 15, x + S(78), y + S(82), t.texte, 0, D.T2)
	return h
end

local function blocEntrante(x, y, w, g, t, Z, decideur)
	local S = D.S
	local e = g.entrante
	local th = D.ThemeOrga(e.de)
	local lignes = D.Couper("« " .. (e.raison or "") .. " »", "moyen", 15, w - S(330))
	local h = S(104) + math.min(3, #lignes) * S(20) + S(18)
	carte(x, y, w, h, D.ROUGE, 70)
	D.Filet(x, y, w, h, 20, D.ROUGE, 120)
	D.Embleme(G.Sigle(e.de), x + S(24), y + S(24), S(52), th)
	D.Capitales("Déclaration de guerre", 12, x + S(92), y + S(36), D.ROUGE_CLAIR, 0.12, 0)
	local nom = D.Tronquer(e.deNom, "titre", 22, w - S(340))
	D.Texte(nom, "titre", 22, x + S(92), y + S(64), t.texte, 0)
	for i = 1, math.min(3, #lignes) do
		D.Texte(lignes[i], "moyen", 15, x + S(92), y + S(90) + (i - 1) * S(20), t.texte, 0, D.T2)
	end
	D.Texte("Par " .. (e.parNom or "?"), "moyen", 13, x + S(92), y + h - S(16), t.texte, 0, D.T3)
	local txt = chrono(e.expire)
	D.Texte(txt, "titre", 28, x + w - S(24), y + S(56), D.ROUGE_CLAIR, 2)
	D.Texte("pour répondre", "moyen", 13, x + w - S(24), y + S(76), t.texte, 2, D.T3)
	local bw, bh = S(150), S(42)
	if decideur then
		D.Bouton(Z, "g_oui", x + w - S(24) - bw * 2 - S(10), y + h - S(24) - bh, bw, bh, "Accepter", t, "danger", true, function()
			TB.Modale("Accepter la guerre ?", "Pendant 30 minutes, le tir à vue est autorisé entre ta famille et " .. e.deNom .. ". Ensuite, une heure avant la prochaine guerre.",
				{ { texte = "Annuler", style = "verre" }, { texte = "Accepter la guerre", style = "danger", action = function()
					TB.Action(OP.REPONDRE_GUERRE, { oui = true })
				end } })
		end)
		D.Bouton(Z, "g_non", x + w - S(24) - bw, y + h - S(24) - bh, bw, bh, "Refuser", t, "verre", true, function()
			TB.Action(OP.REPONDRE_GUERRE, { oui = false })
		end)
	else
		D.Texte("Ton chef doit répondre.", "fort", 14, x + w - S(24), y + h - S(30), t.texte, 2, D.T2)
	end
	return h
end

local function blocSortante(x, y, w, g, t, Z, decideur)
	local S = D.S
	local s = g.sortante
	local h = S(100)
	carte(x, y, w, h, ORANGE, 30)
	D.Capitales("Déclaration envoyée", 12, x + S(26), y + S(34), ORANGE, 0.12, 0)
	D.Texte(D.Tronquer("Contre " .. s.versNom, "titre", 20, w - S(330)), "titre", 20, x + S(26), y + S(62), t.texte, 0)
	D.Texte(D.Tronquer("« " .. (s.raison or "") .. " »", "moyen", 14, w - S(330)), "moyen", 14, x + S(26), y + S(84), t.texte, 0, D.T2)
	local txt = chrono(s.expire)
	D.Texte("Réponse dans " .. txt, "fort", 15, x + w - S(26), y + S(40), t.texte, 2, D.T2)
	if decideur then
		D.Bouton(Z, "g_retirer", x + w - S(26) - S(140), y + h - S(22) - S(40), S(140), S(40), "Retirer", t, "verre", true, function()
			TB.Action(OP.ANNULER_DEMANDE)
		end)
	end
	return h
end


local function blocDeclarer(x, y, w, g, t, Z, decideur)
	local S = D.S
	local y0 = y
	D.Texte("Déclarer la guerre", "fort", 18, x, y + S(20), t.texte, 0)

	local bloque
	for _, c in ipairs(g.cibles or {}) do
		if c.code and string.find(c.code, "_nous$") or c.code == "demande_recue" then bloque = c.pourquoi break end
	end
	if bloque then
		D.Icone("alerte", x, y + S(34), S(18), ORANGE, 255)
		D.Texte(D.Tronquer(bloque, "moyen", 14, w - S(30)), "moyen", 14, x + S(26), y + S(48), ORANGE, 0)
	elseif not decideur then
		D.Texte("Seul le chef (ou le bras droit en son absence) déclare une guerre.", "moyen", 14, x, y + S(46), t.texte, 0, D.T3)
	else
		D.Texte("Choisis une famille, écris la raison RP, et envoie. Leur chef a " .. (G.Config.Guerre.Reponse) .. " s pour répondre.", "moyen", 14, x, y + S(46), t.texte, 0, D.T3)
	end
	y = y + S(62)

	local cols = 3
	local gap = S(12)
	local cw = (w - gap * (cols - 1)) / cols
	local ch = S(84)
	for i, c in ipairs(g.cibles or {}) do
		local col, lig = (i - 1) % cols, math.floor((i - 1) / cols)
		local cx, cy = x + col * (cw + gap), y + lig * (ch + gap)
		local th = D.ThemeOrga(c.id)
		local possible = c.code == nil
		local choisi = P.choix == c.id
		c.zid = c.zid or ("cible_" .. c.id)
		local sv = Z:Survol(c.zid)
		D.Verre(cx, cy, cw, ch, 14, choisi and 22 or (10 + 6 * sv), choisi and 0 or 30)
		if choisi then
			D.Masque(cx, cy, cw, ch, 14)
			D.Lueur(cx + cw * 0.2, cy + ch * 0.2, cw, ch * 1.4, th.lueur, 50)
			D.FinMasque()
			D.Filet(cx, cy, cw, ch, 14, th.accent, 170)
		end
		D.Embleme(G.Sigle(c.id), cx + S(14), cy + (ch - S(36) * 1.16) / 2, S(36), th, possible and 255 or 140)
		local nw = cw - S(70) - S(10)
		D.Texte(D.Tronquer(c.nom, "fort", 16, nw), "fort", 16, cx + S(62), cy + S(34), t.texte, 0, possible and D.T1 or D.T2)
		local ligne2 = c.enGuerre and ("En guerre contre " .. c.enGuerre) or ((c.presents or 0) .. " en ville" .. (c.chef and "" or " · sans chef"))
		D.Texte(D.Tronquer(ligne2, "moyen", 13, nw), "moyen", 13, cx + S(62), cy + S(54), t.texte, 0, D.T3)
		local mot = possible and "Possible" or (MOTS[c.code] or "Indisponible")
		local pc = possible and D.VERT or (c.code == "decideur_eux" or c.code == "effectif_eux") and t.texte or ORANGE
		if not (c.code and (string.find(c.code, "_nous$") or c.code == "demande_recue")) then
			pastille(mot, cx + S(62), cy + ch - S(30), pc, 0)
		end
		if decideur and possible then
			Z:Ajouter(c.zid, cx, cy, cw, ch, function()
				P.choix = c.id
				if not IsValid(P.champ) then
					P.champ = TB.Champ(0, 0, 10, 10, { css = 15, max = g.raisonMax or 200, multiligne = true,
						indication = "Ex. : ils ont tué notre lieutenant devant le motel et nié." })
					if IsValid(P.champ) then
						P.champ:SetVisible(false)
						P.champ.kvnChange = function(v) P.raison = v end
						P.champ:RequestFocus()
					end
				end
			end)
		end
	end
	local lignes = math.ceil(#(g.cibles or {}) / cols)
	y = y + lignes * (ch + gap) + S(6)

	local cible
	for _, c in ipairs(g.cibles or {}) do if c.id == P.choix then cible = c end end
	if decideur and cible then
		D.Texte("Raison RP (elle sera lue par leur chef et gardée au journal du staff)", "fort", 14, x, y + S(16), t.texte, 0, D.T2)
		local fx, fy, fw, fh = x, y + S(28), w - S(230), S(74)
		if IsValid(P.champ) then TB.Placer(P.champ, fx, fy, fw, fh) end
		local n = G.Longueur(P.raison or "")
		D.Texte(n .. " / " .. (g.raisonMax or 200), "moyen", 12, fx + fw, fy + fh + S(16), t.texte, 2, D.T3)
		local ok = cible.code == nil and n >= (g.raisonMin or 10)
		D.Bouton(Z, "declarer", x + w - S(210), fy + S(16), S(210), S(44), "Déclarer la guerre", t, "danger", ok, function()
			TB.Modale("Déclarer la guerre à " .. cible.nom .. " ?",
				"Leur chef reçoit ta déclaration et ta raison, et a " .. G.Config.Guerre.Reponse .. " s pour répondre. S'il accepte : 30 min de tir à vue entre vos deux familles.",
				{ { texte = "Annuler", style = "verre" }, { texte = "Déclarer", style = "danger", action = function()
					TB.Action(OP.DECLARER, { cible = cible.id, raison = P.raison or "" })
					retirerChamp()
					P.choix = nil
				end } })
		end)
		y = fy + fh + S(28)
	elseif IsValid(P.champ) then
		retirerChamp()
	end
	return y - y0
end



function P.Dessiner(p, x, y, w, h, etat, Z)
	local g = etat.guerre
	local t = D.T
	if not g then return end
	local S = D.S
	local decideur = g.decideur == true
	render.SetScissorRect(x - S(4), y - S(2), x + w + S(4), y + h, true)
	local cy = y - (P.defile or 0)
	if g.entrante then cy = cy + blocEntrante(x, cy, w, g, t, Z, decideur) + S(14) end
	if g.actuelle then
		cy = cy + blocActuelle(x, cy, w, g, t, Z, decideur) + S(14)
	else
		cy = cy + blocPaix(x, cy, w, g, t) + S(14)
	end
	if g.sortante then cy = cy + blocSortante(x, cy, w, g, t, Z, decideur) + S(14) end
	if not g.actuelle and not g.sortante then cy = cy + blocDeclarer(x, cy + S(6), w, g, t, Z, decideur) + S(6) end
	render.SetScissorRect(0, 0, 0, 0, false)

	local total = cy + (P.defile or 0) - y
	P.defile = math.Clamp(P.defile or 0, 0, math.max(0, total - h))

	if IsValid(P.champ) then
		local _, fy = P.champ:GetPos()
		P.champ:SetVisible(fy >= y and fy + P.champ:GetTall() <= y + h)
	end
end

TB.AjouterPage(P)

