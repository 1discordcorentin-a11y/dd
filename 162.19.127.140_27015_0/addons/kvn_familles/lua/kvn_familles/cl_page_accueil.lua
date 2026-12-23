-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/cl_page_accueil.lua








local F = KvnFamilles
local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette
local S3 = F.Scene
local CL = F.CL
if not (TB and TB.AjouterPage and D) then
	ErrorNoHalt("[Kaven Familles] page d'accueil : la tablette de kvn_gangs (cl_tablette.lua) est absente\n")
	return
end

local P = { id = "accueil", nom = "Accueil", icone = "maison", ordre = 10, pleinePage = true }

local cache = {}

function P.pour(etat) return F.PourFamille(etat) end

function P.Entree(p, etat)
	cache = {}

	CL.choix = nil
	S3.Entree()
end

function P.Sortie(p)
	S3.Sortie()
end

function P.Maj(p, etat, partie)
	if partie == nil or string.find(partie, "famille", 1, true) then S3.Invalider() end
end



local function ligneVille(fam, largeur)
	local n, total, places = fam.enVille or 0, fam.n or 0, fam.places or 0
	if cache.vN ~= n or cache.vT ~= total or cache.vP ~= places or cache.vL ~= largeur then
		cache.vN, cache.vT, cache.vP, cache.vL = n, total, places, largeur
		local s = n .. " en ville · " .. total .. (total > 1 and " membres" or " membre")
		if places > 0 then s = s .. " · " .. places .. " places en jeu" end
		cache.ville = D.Tronquer(s, "fort", 15, largeur)
	end
	return cache.ville
end


local function chrono(fin)
	local s = math.floor(math.max(0, (fin or 0) - CurTime()))
	if cache.cS ~= s or cache.cF ~= fin then
		cache.cS, cache.cF = s, fin
		cache.chrono = G.Minuteur(s)
	end
	return cache.chrono
end




local function titre(x, y, fam, t, largeur)
	local S = D.S
	local x0 = x + S(30)
	D.Capitales("La famille", 12, x0, y + S(42), t.accent, 0.14, 0, D.T2)
	largeur = math.floor(largeur)
	D.Texte(cache.nomAff, "titre", cache.nomCss, x0, y + S(84), t.texte, 0)
	D.Texte(ligneVille(fam, largeur), "fort", 15, x0, y + S(110), t.texte, 0, D.T2)
end



local function mesurerCommandes(w)
	local S = D.S
	local d = CL.decideur

	if cache.dec == d and cache.decK == D.k and cache.decV == CL.version and cache.decW then return cache.decW end
	cache.dec, cache.decK, cache.decV = d, D.k, CL.version
	cache.decNom = d and d.nom or "Personne"
	cache.decSous = d and (d.bd and (CL.txtDecBD or "Le bras droit, chef absent") or (CL.txtDecChef or "Le chef"))
		or (CL.txtDecPersonne or "Ni chef ni bras droit en ville")
	cache.decIcone = d and (d.bd and "etoile" or "couronne") or "horloge"
	local wt = math.max(D.Largeur(cache.decNom, "gras", 16), D.Largeur(cache.decSous, "moyen", 12.5),
		D.LargeurCapitales("Aux commandes", 10.5, 0.12))
	cache.decW = math.min(w * 0.4, wt + S(16 + 34 + 14 + 20))
	cache.decNomAff = D.Tronquer(cache.decNom, "gras", 16, cache.decW - S(84))
	cache.decSousAff = D.Tronquer(cache.decSous, "moyen", 12.5, cache.decW - S(84))
	return cache.decW
end

local function commandes(x, y, w, t)
	local S = D.S
	local d = CL.decideur
	mesurerCommandes(w)
	local cw, ch = cache.decW, S(66)
	local cx, cy = x + w - S(26) - cw, y + S(24)
	D.Boite(cx, cy, cw, ch, 20, t.fond, 196)
	D.Boite(cx, cy, cw, ch, 20, t.verre, 10)
	D.Filet(cx, cy, cw, ch, 20, t.filet, 40)

	local ix, iy, id = cx + S(16), cy + (ch - S(34)) / 2, S(34)
	if d then D.Lueur(ix + id / 2, iy + id / 2, S(70), S(70), t.lueur, 70) end
	D.Boite(ix, iy, id, id, 10, d and t.accent or t.texte, d and 60 or 16)
	D.Icone(cache.decIcone, ix + S(8), iy + S(8), S(18), d and t.accent or t.texte, d and 255 or D.T3)
	local tx = ix + id + S(14)
	D.Capitales("Aux commandes", 10.5, tx, cy + S(21), t.texte, 0.12, 0, D.T3)
	D.Texte(cache.decNomAff, "gras", 16, tx, cy + S(41), t.texte, 0, d and D.T1 or D.T2)
	D.Texte(cache.decSousAff, "moyen", 12.5, tx, cy + S(56), t.texte, 0, D.T3)
	return cy + ch
end


local function mesurerGuerre(etat, w)
	local g = etat.guerre and etat.guerre.actuelle
	if not g then return 0 end
	if cache.gContre ~= g.contre or cache.gK ~= D.k then
		local S = D.S
		cache.gContre, cache.gK = g.contre, D.k
		cache.gNom = D.Tronquer("Contre " .. tostring(g.contre or "?"), "fort", 14, w * 0.3)
		cache.gW = math.max(D.Largeur(cache.gNom, "fort", 14), D.LargeurCapitales("En guerre", 10.5, 0.12)) + S(32)
			+ D.Largeur("00:00", "titre", 16) + S(16)
	end
	return cache.gW
end

local function guerre(x, y, w, haut, etat, t)
	local g = etat.guerre and etat.guerre.actuelle
	if not g then return end
	local S = D.S
	local txt = chrono(g.fin)
	local cw = mesurerGuerre(etat, w)
	local ch = S(50)
	local cx, cy = x + w - S(26) - cw, haut + S(10)
	D.Boite(cx, cy, cw, ch, 14, t.fond, 196)
	D.Boite(cx, cy, cw, ch, 14, D.ROUGE, 34)
	D.Filet(cx, cy, cw, ch, 14, D.ROUGE, 110)
	D.Capitales("En guerre", 10.5, cx + S(16), cy + S(20), D.ROUGE_CLAIR, 0.12, 0)
	D.Texte(cache.gNom, "fort", 14, cx + S(16), cy + S(38), t.texte, 0, D.T1)
	D.Texte(txt, "titre", 16, cx + cw - S(16), cy + S(31), D.ROUGE_CLAIR, 2)
end



local BILAN_H, BILAN_BAS = 60, 22
local function mesurerBilan(etat)
	local b = etat.historique and etat.historique.bilan
	if not b then return nil end
	if cache.bilan ~= b or cache.bK ~= D.k then
		local S = D.S
		cache.bilan, cache.bK = b, D.k
		cache.chiffres = {
			{ tostring(tonumber(b.guerresGagnees) or 0), "Guerres gagnées" },
			{ tostring(tonumber(b.cassesGagnes) or 0), "Casses gagnés" },
			{ G.Argent(tonumber(b.butinTotal) or 0), "Butin des casses" },
		}
		local total = 0
		for _, c in ipairs(cache.chiffres) do
			c.w = math.max(D.Largeur(c[1], "titre", 22), D.Largeur(c[2], "moyen", 12.5)) + S(48)
			total = total + c.w
		end
		cache.bW = total
	end
	return cache.bW
end

local function palmares(x, y, w, h, etat, t)
	local bw = mesurerBilan(etat)
	if not bw then return end
	local S = D.S
	local bh = S(BILAN_H)
	local bx, by = x + (w - bw) / 2, y + h - S(BILAN_BAS) - bh
	D.Boite(bx, by, bw, bh, 20, t.fond, 186)
	D.Filet(bx, by, bw, bh, 20, t.filet, 30)
	local cx = bx
	for i, c in ipairs(cache.chiffres) do
		if i > 1 then D.Rect(cx, by + S(14), math.max(1, S(1)), bh - S(28), t.filet, 22) end
		D.Texte(c[1], "titre", 22, cx + c.w / 2, by + S(30), i == 3 and t.accent or t.texte, 1)
		D.Texte(c[2], "moyen", 12.5, cx + c.w / 2, by + S(48), t.texte, 1, D.T3)
		cx = cx + c.w
	end
end


local function mesurerTitre(fam, largeur)
	largeur = math.floor(largeur)
	if cache.nomK ~= D.k or cache.nom ~= fam.nom or cache.nomL ~= largeur then
		cache.nomK, cache.nom, cache.nomL = D.k, fam.nom, largeur
		cache.nomCss = D.Ajuster(fam.nom or "", "titre", 36, largeur, 24)
		cache.nomAff = D.Tronquer(fam.nom or "", "titre", cache.nomCss, largeur)
		cache.nomW = math.max(D.Largeur(cache.nomAff, "titre", cache.nomCss), D.LargeurCapitales("La famille", 12, 0.14))
	end
	return math.max(cache.nomW, D.Largeur(ligneVille(fam, largeur), "fort", 15))
end




local cadre = { bas = 0, cle = 0, reserves = {} }
local rects = { {}, {}, {}, {} }
local function reserver(n, rx, ry, rw, rh)
	local r = rects[n]
	r[1], r[2], r[3], r[4] = rx, ry, rw, rh
	cadre.reserves[n] = r
	cadre.cle = cadre.cle + rx * 3 + ry * 5 + rw * 7 + rh * 11
end

function P.Dessiner(p, x, y, w, h, etat, Z)
	local fam = F.Donnees(etat)
	if not fam then return end
	local t = D.T
	local S = D.S
	F.Vivant(fam)

	local wDec, wGuerre = mesurerCommandes(w), mesurerGuerre(etat, w)
	local largeurTitre = math.min(w * 0.56, w - S(30 + 26 + 28) - math.max(wDec, wGuerre))
	local wTitre = mesurerTitre(fam, largeurTitre)
	local wBilan = mesurerBilan(etat)
	cadre.cle = 0
	for i = #cadre.reserves, 1, -1 do cadre.reserves[i] = nil end
	reserver(1, S(22), S(18), wTitre + S(16), S(104))
	reserver(2, w - S(32) - wDec, S(18), wDec + S(12), S(78))
	local n = 2
	if wGuerre > 0 then
		n = n + 1
		reserver(n, w - S(32) - wGuerre, S(94), wGuerre + S(12), S(62))
	end
	if wBilan then
		n = n + 1
		reserver(n, (w - wBilan) / 2 - S(8), h - S(BILAN_BAS) - S(BILAN_H) - S(8), wBilan + S(16), S(BILAN_H) + S(16))
		cadre.bas = h - S(BILAN_BAS) - S(BILAN_H)
	else
		cadre.bas = h - S(BILAN_BAS)
	end
	cadre.cle = cadre.cle + cadre.bas
	S3.Dessiner(x, y, w, h, fam, Z, t, cadre)
	titre(x, y, fam, t, largeurTitre)
	local bas = commandes(x, y, w, t)
	guerre(x, y, w, bas, etat, t)
	palmares(x, y, w, h, etat, t)
end

TB.AjouterPage(P)

