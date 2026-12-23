-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/sh_format.lua




















KvnDupe = KvnDupe or {}
KvnDupe.Format = KvnDupe.Format or {}
local F = KvnDupe.Format
local C = KvnDupe.Config

local ENTETE = "KVNDUPE1"
F.Entete = ENTETE

local floor, abs, huge = math.floor, math.abs, math.huge
local sub, find, byte, gsub, lower, format = string.sub, string.find, string.byte, string.gsub, string.lower, string.format
local concat = table.concat




local function fini(v)
	if type(v) ~= "number" then return nil end
	if v ~= v or v == huge or v == -huge then return nil end
	return v
end
F.Fini = fini


local function lireNombre(s)
	if type(s) ~= "string" or #s == 0 or #s > 18 then return nil end
	if not find(s, "^%-?%d+%.?%d*$") then return nil end
	return fini(tonumber(s))
end
F.LireNombre = lireNombre


local function ecrireNombre(v)
	local s = format("%.2f", v)
	s = gsub(s, "0+$", "")
	s = gsub(s, "%.$", "")
	if s == "-0" then s = "0" end
	return s
end
F.EcrireNombre = ecrireNombre

local function entier(v, mini, maxi)
	v = fini(v)
	if not v or v ~= floor(v) or v < mini or v > maxi then return nil end
	return v
end


local function angle(v)
	v = fini(v)
	if not v or abs(v) > 36000 then return nil end
	v = (v + 180) % 360 - 180
	return v
end


local function triplet(t, bx, by, bz)
	if type(t) ~= "table" then return nil end
	local x, y, z = fini(t[1]), fini(t[2]), fini(t[3])
	if not (x and y and z) then return nil end
	if abs(x) > bx or abs(y) > by or abs(z) > bz then return nil end
	return { x, y, z }
end




local function couper(s, maxi)
	if #s <= maxi then return s end
	local fin = maxi

	while fin > 0 do
		local b = byte(s, fin + 1)
		if not b or b < 128 or b >= 192 then break end
		fin = fin - 1
	end
	return sub(s, 1, fin)
end
F.Couper = couper


local function texte(s, maxi)
	if type(s) ~= "string" then return "" end
	if #s > maxi * 4 then s = sub(s, 1, maxi * 4) end
	s = gsub(s, "[%z\1-\31\127]", " ")
	s = gsub(s, "^%s+", "")
	s = gsub(s, "%s+$", "")
	return couper(s, maxi)
end
F.Texte = texte



local SANS_ACCENT = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ã"] = "a",
	["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
	["î"] = "i", ["ï"] = "i", ["í"] = "i",
	["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["õ"] = "o",
	["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ú"] = "u",
	["ç"] = "c", ["ñ"] = "n",
	["À"] = "a", ["Â"] = "a", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o", ["Ù"] = "u",
	["Û"] = "u", ["Ç"] = "c",
}
function F.NomFichier(s)
	s = texte(s, C.NomMax * 2)
	s = gsub(s, "[\192-\255][\128-\191]*", function(c) return SANS_ACCENT[c] or "" end)
	s = lower(s)
	s = gsub(s, "[^%w _%-]", "")
	s = gsub(s, "%s+", " ")
	s = gsub(s, "^[ _%-]+", "")
	s = gsub(s, "[ _%-]+$", "")
	return couper(s, C.NomMax)
end


local function modele(s)
	if type(s) ~= "string" or #s < 12 or #s > C.ModeleMax then return nil end
	s = lower(gsub(s, "\\", "/"))
	if find(s, "[%z\1-\31\127\"';<>|%*%?]") then return nil end
	if find(s, "..", 1, true) or find(s, "//", 1, true) then return nil end
	if sub(s, 1, 7) ~= "models/" or sub(s, -4) ~= ".mdl" then return nil end
	return s
end
F.Modele = modele



local function matiere(s)
	if type(s) ~= "string" or #s == 0 or #s > 160 then return nil end
	s = lower(gsub(s, "\\", "/"))
	if find(s, "[^%w_%-%./ ]") or find(s, "..", 1, true) then return nil end
	return s
end
F.Matiere = matiere





local function cleExtra(k)
	return type(k) == "string" and #k >= 1 and #k <= 24 and find(k, "^[%l%d_%.]+$") ~= nil
end

local function valeurExtra(v)
	local tv = type(v)
	if tv == "number" then
		v = fini(v)
		if not v then return nil end
		return ecrireNombre(v)
	elseif tv == "boolean" then
		return v and "1" or "0"
	elseif tv == "string" then
		if #v > C.ExtraValeurMax then return nil end
		if find(v, "[%z\1-\8\11\12\14-\31\127]") then return nil end
		return v
	end
	return nil
end

local function echapper(v)
	v = gsub(v, "\\", "\\\\")
	v = gsub(v, "\t", "\\t")
	v = gsub(v, "\r", "")
	v = gsub(v, "\n", "\\n")
	return v
end

local function desechapper(v)
	return (gsub(v, "\\(.)", function(c)
		if c == "t" then return "\t" elseif c == "n" then return "\n" end
		return c
	end))
end




local function nettoyerObjet(o)
	if type(o) ~= "table" then return nil, "objet illisible" end
	local classe = o.classe
	if type(classe) ~= "string" or not C.Classes[classe] then return nil, "classe refusee" end
	local m = modele(o.modele)
	if not m then return nil, "modele refuse" end
	local pos = triplet(o.pos, C.EtendueMax, C.EtendueMax, C.HauteurMax)
	if not pos then return nil, "position hors limites" end
	if type(o.ang) ~= "table" then return nil, "angle illisible" end
	local p, y, r = angle(o.ang[1]), angle(o.ang[2]), angle(o.ang[3])
	if not (p and y and r) then return nil, "angle illisible" end

	local n = { classe = classe, modele = m, pos = pos, ang = { p, y, r } }

	if type(o.couleur) == "table" then
		local cr, cg, cb = entier(o.couleur[1], 0, 255), entier(o.couleur[2], 0, 255), entier(o.couleur[3], 0, 255)
		local ca = entier(o.couleur[4] == nil and 255 or o.couleur[4], 0, 255)
		if cr and cg and cb and ca and not (cr == 255 and cg == 255 and cb == 255 and ca == 255) then
			n.couleur = { cr, cg, cb, ca }
		end
	end
	local rendu = entier(o.rendu, 0, 10)
	if rendu and rendu ~= 0 and C.RendusPermis[rendu] then n.rendu = rendu end
	local fx = entier(o.fx, 0, C.EffetMax)
	if fx and fx ~= 0 then n.fx = fx end
	local mat = matiere(o.matiere)
	if mat then n.matiere = mat end
	local skin = entier(o.skin, 0, 63)
	if skin and skin ~= 0 then n.skin = skin end

	if type(o.corps) == "table" then
		local corps, utile = {}, false
		for i = 1, 32 do
			local v = o.corps[i]
			if v == nil then break end
			v = entier(v, 0, 63)
			if not v then corps = nil break end
			corps[i] = v
			if v ~= 0 then utile = true end
		end
		if corps and utile then n.corps = corps end
	end

	if type(o.extra) == "table" then
		local extra, nb = {}, 0
		for k, v in pairs(o.extra) do
			if cleExtra(k) then
				v = valeurExtra(v)
				if v then
					nb = nb + 1
					if nb > C.ExtrasMax then return nil, "trop de reglages sur un objet" end
					extra[k] = v
				end
			end
		end
		if nb > 0 then n.extra = extra end
	end

	return n
end
F.NettoyerObjet = nettoyerObjet



local TYPES_LIAISON = { w = true, n = true }



function F.Nettoyer(c, plafond)
	if type(c) ~= "table" then return nil, "Construction illisible." end
	plafond = math.min(plafond or C.ObjetsMax, C.ObjetsMax)

	local objets = c.objets
	if type(objets) ~= "table" then return nil, "Construction illisible." end
	local nb = #objets
	if nb == 0 then return nil, "Cette construction est vide." end
	if nb > plafond then
		return nil, format("Cette construction fait %d objets : le maximum est de %d.", nb, plafond)
	end

	local propre = {
		nom = texte(c.nom, C.NomMax),
		auteur = texte(c.auteur, 32),
		date = entier(c.date, 0, 4102444800) or 0,
		carte = lower(texte(c.carte, 64)),
		objets = {},
		liaisons = {},
	}
	if find(propre.carte, "[^%w_%-]") then propre.carte = "" end
	propre.origine = triplet(c.origine, 65536, 65536, 65536)
	propre.rayon = math.min(fini(c.rayon) or 0, C.EtendueMax * 1.5)
	propre.haut = math.min(fini(c.haut) or 0, C.HauteurMax * 2)
	if propre.rayon < 0 then propre.rayon = 0 end
	if propre.haut < 0 then propre.haut = 0 end

	local props = 0
	for i = 1, nb do
		local o, raison = nettoyerObjet(objets[i])
		if not o then
			return nil, format("Objet n° %d refusé (%s).", i, raison or "?")
		end
		propre.objets[i] = o
		if o.classe == C.ClasseProp then props = props + 1 end
	end

	propre.props = props

	local liaisons = c.liaisons
	if type(liaisons) == "table" then
		local nl = #liaisons
		if nl > C.LiaisonsMax then
			return nil, format("Cette construction a %d liaisons : le maximum est de %d.", nl, C.LiaisonsMax)
		end
		local vues = {}
		for i = 1, nl do
			local l = liaisons[i]
			if type(l) == "table" and TYPES_LIAISON[l.type] then
				local a, b = entier(l.a, 1, nb), entier(l.b, 1, nb)
				if a and b and a ~= b then
					if a > b then a, b = b, a end
					local cle = l.type .. a .. ":" .. b
					if not vues[cle] then
						vues[cle] = true
						propre.liaisons[#propre.liaisons + 1] = { type = l.type, a = a, b = b }
					end
				end
			end
		end
	end

	return propre
end



local function ecrireTriplet(t)
	return ecrireNombre(t[1]) .. " " .. ecrireNombre(t[2]) .. " " .. ecrireNombre(t[3])
end



function F.Encoder(c)
	local L = { ENTETE }
	L[#L + 1] = "nom\t" .. (c.nom or "")
	L[#L + 1] = "auteur\t" .. (c.auteur or "")
	L[#L + 1] = "date\t" .. format("%d", c.date or 0)
	L[#L + 1] = "carte\t" .. (c.carte or "")
	if c.origine then L[#L + 1] = "origine\t" .. ecrireTriplet(c.origine) end
	L[#L + 1] = "taille\t" .. ecrireNombre(c.rayon or 0) .. " " .. ecrireNombre(c.haut or 0)

	for _, o in ipairs(c.objets) do
		local P = { "o", o.classe, o.modele, ecrireTriplet(o.pos), ecrireTriplet(o.ang) }
		if o.couleur then
			P[#P + 1] = format("c=%d %d %d %d", o.couleur[1], o.couleur[2], o.couleur[3], o.couleur[4])
		end
		if o.rendu then P[#P + 1] = format("rm=%d", o.rendu) end
		if o.fx then P[#P + 1] = format("fx=%d", o.fx) end
		if o.matiere then P[#P + 1] = "mat=" .. o.matiere end
		if o.skin then P[#P + 1] = format("skin=%d", o.skin) end
		if o.corps then
			local t = {}
			for i, v in ipairs(o.corps) do t[i] = format("%d", v) end
			P[#P + 1] = "bg=" .. concat(t, " ")
		end
		if o.extra then
			local cles = {}
			for k in pairs(o.extra) do cles[#cles + 1] = k end
			table.sort(cles)
			for _, k in ipairs(cles) do P[#P + 1] = "x." .. k .. "=" .. echapper(o.extra[k]) end
		end
		L[#L + 1] = concat(P, "\t")
	end

	for _, l in ipairs(c.liaisons or {}) do
		L[#L + 1] = format("l\t%s\t%d\t%d", l.type, l.a, l.b)
	end
	L[#L + 1] = format("fin\t%d\t%d", #c.objets, #(c.liaisons or {}))
	return concat(L, "\n") .. "\n"
end



local function lireTriplet(s)
	if type(s) ~= "string" or #s > 64 then return nil end
	local a, b, c = string.match(s, "^(%S+) (%S+) (%S+)$")
	a, b, c = lireNombre(a), lireNombre(b), lireNombre(c)
	if not (a and b and c) then return nil end
	return { a, b, c }
end

local function lireEntiers(s, maxi)
	local t, n = {}, 0
	for mot in string.gmatch(s, "%S+") do
		n = n + 1
		if n > maxi then return nil end
		local v = lireNombre(mot)
		if not v then return nil end
		t[n] = v
	end
	return t
end


local function champs(ligne, maxi)
	local t, n, debut = {}, 0, 1
	while true do
		local i = find(ligne, "\t", debut, true)
		n = n + 1
		if n > maxi then return nil end
		if not i then
			t[n] = sub(ligne, debut)
			break
		end
		t[n] = sub(ligne, debut, i - 1)
		debut = i + 1
	end
	return t
end



function F.LireEntete(txt)
	if type(txt) ~= "string" or sub(txt, 1, #ENTETE) ~= ENTETE then return nil end
	local e = { nom = "", auteur = "", date = 0, carte = "", objets = 0, liaisons = 0 }
	local debut, lignes = #ENTETE + 2, 0
	while lignes < 8 do
		local i = find(txt, "\n", debut, true)
		if not i then break end
		local ligne = sub(txt, debut, i - 1)
		debut = i + 1
		lignes = lignes + 1
		local cle, val = string.match(ligne, "^(%l+)\t(.*)$")
		if cle == "nom" then e.nom = texte(val, C.NomMax)
		elseif cle == "auteur" then e.auteur = texte(val, 32)
		elseif cle == "date" then e.date = entier(lireNombre(val), 0, 4102444800) or 0
		elseif cle == "carte" then e.carte = lower(texte(val, 64))
		elseif cle == "o" or cle == "l" or cle == "fin" then break end
	end
	local no, nl = string.match(sub(txt, -64), "\nfin\t(%d+)\t(%d+)\n?$")
	if not no then return nil end
	e.objets = math.min(tonumber(no) or 0, C.ObjetsMax)
	e.liaisons = math.min(tonumber(nl) or 0, C.LiaisonsMax)
	return e
end


function F.Decoder(txt, plafond)
	if type(txt) ~= "string" then return nil, "Construction illisible." end
	if #txt > C.TexteMax then return nil, "Ce fichier est trop lourd." end
	if sub(txt, 1, #ENTETE + 1) ~= ENTETE .. "\n" then
		return nil, "Ce fichier n'est pas une construction du duplicateur KAVEN."
	end

	local brut = { objets = {}, liaisons = {} }
	local nbObjets, nbLiaisons, fin = 0, 0, nil
	local debut, taille = #ENTETE + 2, #txt
	local lignesMax = C.ObjetsMax + C.LiaisonsMax + 16
	local lignes = 0

	while debut <= taille do
		local i = find(txt, "\n", debut, true)
		local ligne
		if i then
			ligne = sub(txt, debut, i - 1)
			debut = i + 1
		else
			ligne = sub(txt, debut)
			debut = taille + 1
		end
		if #ligne > 0 then
			lignes = lignes + 1
			if lignes > lignesMax then return nil, "Ce fichier a trop de lignes." end
			if #ligne > C.LigneMax then return nil, "Ce fichier a une ligne trop longue." end
			if fin then return nil, "Ce fichier continue après sa fin." end
			if sub(ligne, -1) == "\r" then ligne = sub(ligne, 1, -2) end

			local t = champs(ligne, C.ExtrasMax + 16)
			if not t then return nil, "Ce fichier a une ligne illisible." end
			local genre = t[1]

			if genre == "o" then
				nbObjets = nbObjets + 1
				if nbObjets > C.ObjetsMax then return nil, "Cette construction a trop d'objets." end
				local o = { classe = t[2], modele = t[3], pos = lireTriplet(t[4]), ang = lireTriplet(t[5]) }
				for k = 6, #t do
					local cle, val = string.match(t[k], "^([%l%d_%.]+)=(.*)$")
					if cle == "c" then o.couleur = lireEntiers(val, 4)
					elseif cle == "rm" then o.rendu = lireNombre(val)
					elseif cle == "fx" then o.fx = lireNombre(val)
					elseif cle == "mat" then o.matiere = val
					elseif cle == "skin" then o.skin = lireNombre(val)
					elseif cle == "bg" then o.corps = lireEntiers(val, 32)
					elseif cle and sub(cle, 1, 2) == "x." and #cle > 2 then
						o.extra = o.extra or {}
						o.extra[sub(cle, 3)] = desechapper(val)
					end
				end
				brut.objets[nbObjets] = o
			elseif genre == "l" then
				nbLiaisons = nbLiaisons + 1
				if nbLiaisons > C.LiaisonsMax then return nil, "Cette construction a trop de liaisons." end
				brut.liaisons[nbLiaisons] = { type = t[2], a = lireNombre(t[3]), b = lireNombre(t[4]) }
			elseif genre == "nom" then brut.nom = t[2]
			elseif genre == "auteur" then brut.auteur = t[2]
			elseif genre == "date" then brut.date = lireNombre(t[2])
			elseif genre == "carte" then brut.carte = t[2]
			elseif genre == "origine" then brut.origine = lireTriplet(t[2])
			elseif genre == "taille" then
				local a, b = string.match(t[2] or "", "^(%S+) (%S+)$")
				brut.rayon, brut.haut = lireNombre(a), lireNombre(b)
			elseif genre == "fin" then
				fin = { lireNombre(t[2]), lireNombre(t[3]) }
			end

		end
	end

	if not fin then return nil, "Ce fichier est incomplet (il a été coupé)." end
	if fin[1] ~= nbObjets or fin[2] ~= nbLiaisons then return nil, "Ce fichier est abîmé." end
	return F.Nettoyer(brut, plafond)
end



local rad, cos, sin = math.rad, math.cos, math.sin



function F.DansCercle(x, y, cx, cy, r)
	local dx, dy = x - cx, y - cy
	return dx * dx + dy * dy <= r * r
end


function F.Rayon(v)
	v = fini(tonumber(v)) or C.RayonDefaut
	if v < C.RayonMin then v = C.RayonMin elseif v > C.RayonMax then v = C.RayonMax end
	return floor(v + 0.5)
end


function F.Reglages(hauteur, rotation, tangage, roulis)
	local h = fini(tonumber(hauteur)) or 0
	if h > C.HauteurReglageMax then h = C.HauteurReglageMax elseif h < -C.HauteurReglageMax then h = -C.HauteurReglageMax end
	return h, angle(tonumber(rotation) or 0) or 0, angle(tonumber(tangage) or 0) or 0, angle(tonumber(roulis) or 0) or 0
end



function F.Tourner(x, y, rotation)
	local a = rad(rotation)
	local c, s = cos(a), sin(a)
	return x * c - y * s, x * s + y * c
end

