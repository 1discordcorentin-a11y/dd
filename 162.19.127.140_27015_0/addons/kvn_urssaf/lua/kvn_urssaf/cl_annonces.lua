-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_annonces.lua









KvnUrssaf = KvnUrssaf or {}
local N = {}
KvnUrssaf.Annonces = N

local H = KvnUrssaf.Hud
local attente, courante = {}, nil
local promo, dore = nil, nil

local STYLES = {
	service = { "Lagon", "bloc", "URSSAF" },
	suspension = { "Alerte", "enveloppe", "INSPECTION INTERNE" },
	inspection = { "Alerte", "loupe", "INSPECTION INTERNE" },
	info = { "Lagon", "bloc", "URSSAF" },
}

local function texteAnnonce(genre, t)
	local nom = tostring(t.nom or "")
	if genre == "service" then
		return "Un contrôleur vient de prendre son service", "T'as des ventes pas déclarées ? Ton téléphone sait combien."
	elseif genre == "suspension" then
		return (nom ~= "" and nom or "Le contrôleur") .. " suspendu : une enveloppe de trop",
			"Il rend le double à la mairie et range son porte-bloc pour 30 minutes."
	elseif genre == "inspection" then
		return "L'inspection a trouvé l'enveloppe", "Tu rends le double à la mairie et tu es suspendu 30 minutes."
	end
	return tostring(t.titre or ""), t.texte and tostring(t.texte) or nil
end

function N.Ajouter(genre, t)
	t = t or {}
	local style = STYLES[genre] or STYLES.info
	local titre, texte = texteAnnonce(genre, t)
	if titre == "" then return end
	attente[#attente + 1] = { couleur = H[style[1]], icone = style[2], label = style[3], titre = titre, texte = texte,
		duree = genre == "service" and 7 or 8, son = genre == "service" and "avis" or (genre == "inspection" and "rate" or "refus"),
		volumeSon = genre == "service" and 0.45 or 0.7 }
	if #attente > 3 then table.remove(attente, 1) end
end

function N.Promotion(nomGrade, t)
	promo = { debut = RealTime(), titre = tostring(nomGrade or ""), commission = t and t.commission, prochain = t and t.nomProchain }
	if KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer("promotion") end
end

function N.Dore(t)
	dore = { debut = RealTime(), secteur = tostring(t.secteur or ""), somme = t.montant and H.Euros(t.montant) or tostring(t.tranche or ""),
		quartier = tostring(t.quartier or ""), age = tonumber(t.age) or 0 }
	if KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer("identifie") end
end

hook.Add("KvnUrssaf_Recu", "KvnUrssaf_Annonces", function(op, t)
	if not KvnUrssaf.OP or op ~= KvnUrssaf.OP.ANNONCE then return end
	local genre = tostring(t.genre or "info")
	if genre == "dore" then N.Dore(t) else N.Ajouter(genre, t) end
end)




local SOURCES = { URSSAF = "URSSAF", ["INSPECTION INTERNE"] = "Inspection interne" }

local function bandeau(a)
	local S = H.S
	local t = RealTime() - a.debut
	if t > a.duree then return false end


	local KA = KAVEN and KAVEN.Annonces
	if KA and KA.CarteVerre and KA.Verre then
		a.verre = a.verre or { couleur = a.couleur, source = SOURCES[a.label] or KA.Phrase(a.label), titre = a.titre,
			ligne = a.texte, brut = true,
			dessinIcone = function(cx, cy, taille, couleur) H.Icone(a.icone, cx - taille / 2, cy - taille / 2, taille, taille, couleur) end }
		KA.CarteVerre(a.verre, t, a.duree, S(26))
		return true
	end
	local entree = H.Rebond(t / 0.45)
	surface.SetAlphaMultiplier(math.Clamp((a.duree - t) / 0.4, 0, 1))
	local lt = H.Largeur(a.titre, "KvnUrssaf.Titre24")
	local ld = a.texte and H.Largeur(a.texte, "KvnUrssaf.Moyen14") or 0
	local ll = H.LargeurEspacee(a.label, "KvnUrssaf.Label", S(2.2))
	local l = S(14) + S(52) + S(16) + math.max(lt, ld, ll) + S(28)
	local h = a.texte and S(80) or S(70)
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(S(26) - (1 - entree) * (h + S(40)))
	H.Ombre(x, y, l, h, S(24), 1.2)
	H.Boite(x, y, l, h, S(24), H.A(H.Encre, 240), H.A(a.couleur, 102), S(2))
	local mx, my, r = x + S(14) + S(26), y + h / 2, S(26)
	H.Disque(mx, my, r + S(3), H.Contour)
	H.Disque(mx, my, r, a.couleur)
	H.Icone(a.icone, mx - S(15), my - S(15), S(30), S(30), a.couleur == H.Alerte and H.Craie or H.Encre)
	local tx = x + S(14) + S(52) + S(16)
	local ty = y + (a.texte and S(12) or S(14))
	H.TexteEspace(a.label, "KvnUrssaf.Label", tx, ty, a.couleur, S(2.2))
	H.Texte(a.titre, "KvnUrssaf.Titre24", tx, ty + S(15), H.Craie)
	if a.texte then H.Texte(a.texte, "KvnUrssaf.Moyen14", tx, ty + S(15) + S(29), H.A(H.Craie, 184)) end
	surface.SetAlphaMultiplier(1)
	return true
end




local DEBLOCAGES = {
	[2] = "Les dossiers te donnent maintenant le montant exact.",
	[3] = "Tu as droit au porte-bloc en cuir noir.",
	[4] = "Ton titre s'imprime désormais sur chaque tampon que tu poses.",
	[5] = "Tu es prévenu dès qu'un dossier doré s'ouvre, où que tu sois.",
	[6] = "Porte-bloc doré, et les autres voient ton titre au-dessus de ta tête.",
}

local function niveauGrade(nom)
	for i, d in ipairs((KvnUrssaf.Config and KvnUrssaf.Config.Grades) or {}) do
		if d.nom == nom then return i end
	end
end

local function promotion(p)
	local S = H.S
	local t = RealTime() - p.debut
	local duree = 5.5
	if t > duree then return false end
	local entree = H.Rebond(t / 0.5)
	surface.SetAlphaMultiplier(math.Clamp((duree - t) / 0.5, 0, 1) * math.Clamp(t / 0.15, 0, 1))
	local l, h = S(520), S(250)
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(ScrH() * 0.4 - h / 2 + (1 - entree) * S(60))
	H.Ombre(x, y, l, h, S(26), 1.6, S(14))
	H.Boite(x, y + S(6), l, h, S(26), H.Contour)
	H.Boite(x, y, l, h, S(26), H.A(H.Encre, 246), H.Contour, S(3))
	local cx = ScrW() / 2

	local k = math.Clamp((t - 0.15) / 0.35, 0, 1)
	local echelle = 1 + (1 - H.Rebond(k)) * 0.8
	local rr = S(38) * echelle
	H.Disque(cx, y + S(22) + S(38), rr, H.Rouge)
	H.Disque(cx, y + S(22) + S(38), rr * 0.8, H.A(H.Rouge, 255))
	H.Icone("coche", cx - S(24) * echelle, y + S(22) + S(38) - S(24) * echelle, S(48) * echelle, S(48) * echelle, H.Craie)
	H.TexteEspace("PROMOTION", "KvnUrssaf.Label", cx, y + S(108), H.Or, S(2.4), 1)
	H.Texte(p.titre, "KvnUrssaf.Titre34", cx, y + S(124), H.Craie, 1)

	local car = KvnUrssaf.Etat and KvnUrssaf.Etat.carriere
	local com = car and car.nomGrade == p.titre and car.commission or p.commission
	if com and com > 1 then com = com / 100 end
	local prochain = car and car.nomGrade == p.titre and car.nomProchain or p.prochain
	local sous = com and ("Ta part passe à " .. math.Round(com * 100) .. " %.") or "Nouveau grade."
	local debloque = DEBLOCAGES[niveauGrade(p.titre) or 0]
	if debloque then
		sous = sous .. " " .. debloque
	elseif prochain and prochain ~= "" then
		sous = sous .. " Prochain palier : " .. prochain .. "."
	end
	for i, ligne in ipairs(H.Lignes(sous, "KvnUrssaf.Moyen15", l - S(60))) do
		H.Texte(ligne, "KvnUrssaf.Moyen15", cx, y + S(170) + (i - 1) * S(21), H.A(H.Craie, 200), 1)
	end
	surface.SetAlphaMultiplier(1)
	return true
end



local function carteDore(d)
	local S = H.S
	local t = RealTime() - d.debut
	local duree = 9
	if t > duree then return false end
	local entree = H.Sortie(t / 0.4)
	surface.SetAlphaMultiplier(math.Clamp((duree - t) / 0.5, 0, 1))
	local titre = d.secteur .. " · " .. d.somme
	local sous = "près de : " .. d.quartier .. (d.age > 0 and (" · non déclaré depuis " .. KvnUrssaf.Duree(d.age * 60)) or "")
	local l = S(12) + S(48) + S(14) + math.max(H.Largeur(titre, "KvnUrssaf.Titre21"), H.Largeur(sous, "KvnUrssaf.Moyen14")) + S(24)
	local h = S(76)
	local x = math.Round(S(26) - (1 - entree) * (l + S(40)))

	local y = math.Round(S(300))
	H.Boite(x, y, l, h, S(20), H.A(H.Encre, 242), H.A(H.Or, 128), S(2))
	local pulse = 0.5 + 0.5 * math.sin(RealTime() * 2.6)
	H.Disque(x + S(12) + S(24), y + h / 2, S(24) + S(4) * pulse, H.A(H.Or, 60))
	H.Disque(x + S(12) + S(24), y + h / 2, S(24), H.Or)
	H.Icone("dossier", x + S(12) + S(10), y + h / 2 - S(14), S(28), S(28), H.Encre)
	local tx = x + S(12) + S(48) + S(14)
	H.TexteEspace("DOSSIER DORÉ", "KvnUrssaf.Label11", tx, y + S(12), H.Or, S(2))
	H.Texte(titre, "KvnUrssaf.Titre21", tx, y + S(26), H.Craie)
	H.Texte(sous, "KvnUrssaf.Moyen14", tx, y + S(51), H.A(H.Craie, 184))
	surface.SetAlphaMultiplier(1)
	return true
end




hook.Add("HUDPaint", "KvnUrssaf_Annonces", function()
	if not courante and #attente == 0 and not promo and not dore then return end
	if not courante and #attente > 0 then
		courante = table.remove(attente, 1)
		courante.debut = RealTime()
		if courante.son and KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer(courante.son, courante.volumeSon) end
	end
	if courante and not bandeau(courante) then courante = nil end
	if promo and not promotion(promo) then promo = nil end
	if dore and not carteDore(dore) then dore = nil end
end)

