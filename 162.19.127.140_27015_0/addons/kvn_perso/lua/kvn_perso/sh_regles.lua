-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/sh_regles.lua










local C = KvnPerso.Config
local R = {}
KvnPerso.Regles = R




local function caracteres(s)
	local t = {}
	for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do t[#t + 1] = c end
	return t
end
R.Caracteres = caracteres

function R.Longueur(s)
	local n = 0
	for _ in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
	return n
end


local PAIRES = {
	{ "À", "à", "a" }, { "Â", "â", "a" }, { "Ä", "ä", "a" }, { "Æ", "æ", "ae" }, { "Ç", "ç", "c" },
	{ "È", "è", "e" }, { "É", "é", "e" }, { "Ê", "ê", "e" }, { "Ë", "ë", "e" }, { "Î", "î", "i" },
	{ "Ï", "ï", "i" }, { "Ô", "ô", "o" }, { "Ö", "ö", "o" }, { "Ù", "ù", "u" }, { "Û", "û", "u" },
	{ "Ü", "ü", "u" }, { "Ÿ", "ÿ", "y" }, { "Œ", "œ", "oe" },
}
local MAJ, MIN, BASE = {}, {}, {}
for c = 65, 90 do
	local u, l = string.char(c), string.char(c + 32)
	MAJ[l], MIN[u], BASE[u], BASE[l] = u, l, l, l
end
for _, p in ipairs(PAIRES) do
	MAJ[p[2]], MIN[p[1]], BASE[p[1]], BASE[p[2]] = p[1], p[2], p[3], p[3]
end
R.Majuscule = function(c) return MAJ[c] or c end
R.Minuscule = function(c) return MIN[c] or c end



local SANS = {
	["Á"] = "A", ["á"] = "a", ["Ã"] = "A", ["ã"] = "a", ["Å"] = "A", ["å"] = "a", ["Í"] = "I", ["í"] = "i",
	["Ì"] = "I", ["ì"] = "i", ["Ó"] = "O", ["ó"] = "o", ["Ò"] = "O", ["ò"] = "o", ["Õ"] = "O", ["õ"] = "o",
	["Ø"] = "O", ["ø"] = "o", ["Ú"] = "U", ["ú"] = "u", ["Ñ"] = "N", ["ñ"] = "n", ["Ý"] = "Y", ["ý"] = "y",
	["Ł"] = "L", ["ł"] = "l", ["Ś"] = "S", ["ś"] = "s", ["Š"] = "S", ["š"] = "s", ["Ž"] = "Z", ["ž"] = "z",
	["Ź"] = "Z", ["ź"] = "z", ["Ż"] = "Z", ["ż"] = "z", ["Č"] = "C", ["č"] = "c", ["Ć"] = "C", ["ć"] = "c",
	["Ř"] = "R", ["ř"] = "r", ["Ń"] = "N", ["ń"] = "n", ["Ą"] = "A", ["ą"] = "a", ["Ę"] = "E", ["ę"] = "e",
	["Ș"] = "S", ["ș"] = "s", ["Ş"] = "S", ["ş"] = "s", ["Ț"] = "T", ["ț"] = "t", ["Ţ"] = "T", ["ţ"] = "t",
	["Ă"] = "A", ["ă"] = "a", ["Ğ"] = "G", ["ğ"] = "g", ["İ"] = "I", ["ı"] = "i", ["Ő"] = "O", ["ő"] = "o",
	["Ű"] = "U", ["ű"] = "u", ["Ě"] = "E", ["ě"] = "e", ["Ů"] = "U", ["ů"] = "u", ["Ď"] = "D", ["ď"] = "d",
	["Ť"] = "T", ["ť"] = "t", ["Ň"] = "N", ["ň"] = "n",
	["’"] = "'", ["‘"] = "'", ["`"] = "'", ["´"] = "'", ["ʼ"] = "'", ["‐"] = "-", ["‑"] = "-", ["–"] = "-", ["—"] = "-",
	["\t"] = " ", ["\194\160"] = " ",
}

local SEP = { [" "] = true, ["-"] = true, ["'"] = true }
local function estLettre(c) return BASE[c] ~= nil end
R.EstLettre = estLettre


function R.Autorise(c, estNom)
	c = SANS[c] or c
	return estLettre(c) or c == "-" or c == "'" or (estNom and c == " ")
end


function R.Convertir(s)
	if type(s) ~= "string" then return "" end
	local t = caracteres(string.sub(s, 1, 256))
	for i, c in ipairs(t) do t[i] = SANS[c] or c end
	return table.concat(t)
end


function R.Nettoyer(s)
	s = R.Convertir(s)
	s = string.gsub(s, "[%z\1-\31\127]", "")
	s = string.gsub(s, " +", " ")
	return string.match(s, "^%s*(.-)%s*$") or ""
end




local PARTICULES = { de = true, du = true, des = true, la = true, le = true }




function R.MettreEnForme(s, estNom)
	local cs = caracteres(s)
	for i, c in ipairs(cs) do cs[i] = MIN[c] or c end
	local debutMot, indexMot, i = 1, 1, 1
	local n = #cs
	while i <= n + 1 do
		if i > n or cs[i] == " " then
			local mot = table.concat(cs, "", debutMot, i - 1)
			local particule = estNom and indexMot > 1 and PARTICULES[mot]
			local dApostrophe = estNom and indexMot > 1 and string.sub(mot, 1, 2) == "d'"
			for j = debutMot, i - 1 do
				local c = cs[j]
				local enTete = j == debutMot or SEP[cs[j - 1]]
				if enTete and not particule and estLettre(c) and not (dApostrophe and j == debutMot) then
					cs[j] = MAJ[c] or c
				end
			end
			debutMot = i + 1
			indexMot = indexMot + 1
		end
		i = i + 1
	end
	return table.concat(cs)
end





R.MESSAGES = {
	pris = "Ce nom est déjà pris à Kaven.",
	identiques = "Prénom et nom identiques ? Pas crédible.",
	noire = "Ce nom-là n'est pas possible ici, choisis-en un autre.",
	court = "Deux lettres minimum.",
	caractere = "Que des lettres, des tirets ou des apostrophes.",
	triple = "Trois fois la même lettre d'affilée, ça ne passe pas.",
	long = "16 lettres maximum.",
	total = "Prénom et nom : 30 lettres en tout, au plus.",
	serveur = "La mairie ne répond pas, réessaie dans un instant.",
}
local PRIORITE = { pris = 1, identiques = 2, noire = 3, court = 4, caractere = 5, triple = 6, long = 7, total = 8 }
R.PRIORITE = PRIORITE


function R.CodeChamp(s, champ)
	local estNom = champ == "nom"
	if s == nil or s == "" then return "vide" end
	local cs = caracteres(s)
	for _, c in ipairs(cs) do
		if not (estLettre(c) or c == "-" or c == "'" or (estNom and c == " ")) then return "caractere" end
	end
	if #cs < C.LongueurMin then return "court" end
	if #cs > C.LongueurMax then return "long" end

	if SEP[cs[1]] or SEP[cs[#cs]] then return "caractere" end
	for i = 2, #cs do
		if SEP[cs[i]] and SEP[cs[i - 1]] then return "caractere" end
	end

	local longueur = 0
	for i = 1, #cs + 1 do
		local c = cs[i]
		if c == nil or SEP[c] then
			if longueur == 1 and c ~= "'" then return "court" end
			longueur = 0
		else
			longueur = longueur + 1
		end
	end
	local suite, prec = 0, nil
	for _, c in ipairs(cs) do
		local b = BASE[c]
		if b ~= nil and b == prec then suite = suite + 1 else suite = 1 end
		prec = b
		if suite >= 3 then return "triple" end
	end
	return nil
end


function R.Normaliser(s)
	local t = {}
	for _, c in ipairs(caracteres(s or "")) do
		local b = BASE[c]
		if b then t[#t + 1] = b end
	end
	return table.concat(t)
end


local function morceaux(s)
	local t = {}
	for m in string.gmatch(s or "", "[^ %-']+") do
		local n = R.Normaliser(m)
		if n ~= "" then t[#t + 1] = n end
	end
	return t
end

function R.Cle(prenom, nom)
	return R.Normaliser(prenom) .. "|" .. R.Normaliser(nom)
end


local noire
local function compiler()
	local L = C.ListeNoire or {}
	noire = { partout = {}, mots = {}, couples = {} }
	for _, t in ipairs(L.partout or {}) do
		local n = R.Normaliser(t)
		if n ~= "" then noire.partout[#noire.partout + 1] = n end
	end
	for _, t in ipairs(L.mots or {}) do noire.mots[R.Normaliser(t)] = true end
	for _, c in ipairs(L.couples or {}) do
		local p, n = R.Normaliser(c[1]), R.Normaliser(c[2])
		noire.couples[p .. "|" .. n] = true
		noire.couples[n .. "|" .. p] = true
	end
end


function R.ListeNoire(prenom, nom)
	if not noire then compiler() end
	local np, nn = R.Normaliser(prenom), R.Normaliser(nom)
	for _, t in ipairs(noire.partout) do
		if np ~= "" and string.find(np, t, 1, true) then return "prenom" end
		if nn ~= "" and string.find(nn, t, 1, true) then return "nom" end
	end
	if np ~= "" and nn ~= "" then
		for _, t in ipairs(noire.partout) do
			if string.find(np .. nn, t, 1, true) then return "nom" end
		end
	end
	if noire.mots[np] then return "prenom" end
	if noire.mots[nn] then return "nom" end
	for _, m in ipairs(morceaux(prenom)) do if noire.mots[m] then return "prenom" end end
	for _, m in ipairs(morceaux(nom)) do if noire.mots[m] then return "nom" end end
	if np ~= "" and nn ~= "" and noire.couples[np .. "|" .. nn] then return "nom" end
	return nil
end




function R.Analyser(prenom, nom)
	local rouges, vides = { prenom = false, nom = false }, { prenom = false, nom = false }
	local meilleur, rang = nil, 99
	local function erreur(code, champ)
		if champ == "prenom" or champ == "tous" then rouges.prenom = true end
		if champ == "nom" or champ == "tous" then rouges.nom = true end
		if PRIORITE[code] < rang then meilleur, rang = code, PRIORITE[code] end
	end
	local cp, cn = R.CodeChamp(prenom, "prenom"), R.CodeChamp(nom, "nom")
	vides.prenom, vides.nom = cp == "vide", cn == "vide"
	if not vides.prenom and not vides.nom and R.Normaliser(prenom) == R.Normaliser(nom) then erreur("identiques", "tous") end
	local noir = R.ListeNoire(vides.prenom and "" or prenom, vides.nom and "" or nom)
	if noir then erreur("noire", noir) end
	if cp and cp ~= "vide" then erreur(cp, "prenom") end
	if cn and cn ~= "vide" then erreur(cn, "nom") end
	if not cp and not cn and R.Longueur(prenom) + 1 + R.Longueur(nom) > C.NomCompletMax then erreur("total", "nom") end
	return meilleur and R.MESSAGES[meilleur] or nil, rouges, vides, meilleur
end


function R.Verifier(prenom, nom)
	local message, rouges, vides = R.Analyser(prenom, nom)
	if message then return message, rouges.nom and "nom" or "prenom" end
	if vides.prenom then return R.MESSAGES.court, "prenom" end
	if vides.nom then return R.MESSAGES.court, "nom" end
	return nil
end





function R.Hasard(sexe)
	local prenoms = C.Prenoms[sexe == "F" and "F" or "M"]
	for _ = 1, 30 do
		local p = prenoms[math.random(#prenoms)]
		local n = C.Noms[math.random(#C.Noms)]
		if type(n) == "table" then n = sexe == "F" and n[2] or n[1] end
		if not R.Verifier(p, n) then return p, n end
	end
	return sexe == "F" and "Camille" or "Julien", "Martin"
end




function R.Modele(modele)
	modele = string.lower(tostring(modele or ""))
	for sexe, liste in pairs(C.Modeles) do
		for i, m in ipairs(liste) do
			if m.modele == modele then return sexe, m, i end
		end
	end
end

