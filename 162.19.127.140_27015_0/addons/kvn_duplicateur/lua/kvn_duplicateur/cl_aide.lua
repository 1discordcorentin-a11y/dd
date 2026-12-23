-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_aide.lua









local D = KvnDupe
local S = D.Style

local lignes = {}
local titre, droite = "", ""


local vu = { etat = -1, version = -1, candidats = -1, rayon = -1, raison = false, ok = nil, nom = false, touches = 0 }

local touches = { gauche = "Clic gauche", droit = "Clic droit", maj = "Maj", alt = "Alt", r = "R" }
local prochainesTouches = 0

local function relireTouches()
	touches.gauche = S.Touche("+attack", "Clic gauche")
	touches.droit = S.Touche("+attack2", "Clic droit")
	touches.maj = S.Touche("+speed", "Maj")
	touches.alt = S.Touche("+walk", "Alt")
	touches.r = S.Touche("+reload", "R")
end

local function ligne(t, texte, couleur)
	local l = { touches = t, larg = {}, texte = texte, couleur = couleur or S.Craie66 }
	for i, nom in ipairs(t) do l.larg[i] = S.Largeur(nom, "KvnDupe.Touche") end
	lignes[#lignes + 1] = l
end

local function pluriel(n, mot)
	return n .. " " .. mot .. (n > 1 and "s" or "")
end

local function refaire(etat)
	lignes = {}
	local Vue = D.Vue
	local c = D.Presse
	if etat == 1 then
		titre = "Copie de zone"
		droite = Vue.candidats > 0 and (pluriel(Vue.candidats, "objet") .. " dans le cercle") or "Aucun objet à toi dans le cercle"
		ligne({ "Molette" }, "Taille du cercle (" .. Vue.rayon .. ")")
		ligne({ touches.droit }, "Copier tout ce qui est à toi dans le cercle", Vue.candidats > 0 and S.Craie or S.Craie46)
		ligne({ touches.maj, touches.droit }, "Quitter la copie de zone")
	elseif etat == 2 then
		local nom = c.nom ~= "" and c.nom or "Copie non enregistrée"
		titre = S.Tronquer(nom, "KvnDupe.Titre", S.E(300))
		droite = pluriel(#c.objets, "objet")
		if #c.liaisons > 0 then droite = droite .. " · " .. pluriel(#c.liaisons, "liaison") end
		if Vue.ok then
			ligne({ touches.gauche }, Vue.origine and "Coller à l'endroit d'origine" or "Coller ici", S.Craie)
		else
			ligne({ touches.gauche }, Vue.raison or "Coller ici", Vue.raison and S.Corail or S.Craie46)
		end
		if not Vue.origine then ligne({ touches.r }, "Tourner l'aperçu") end
		ligne({ touches.droit }, "Copier autre chose")
		ligne({ touches.maj, touches.droit }, "Copier une zone (cercle)")
		if not D.PresseNom then
			ligne({}, "Pas encore enregistrée : ouvre le menu des props pour lui donner un nom.", S.Or)
		end
	else
		titre = "Duplicateur"
		droite = "Rien en main"
		ligne({ touches.droit }, "Copier l'objet visé et ce qui lui est soudé", S.Craie)
		ligne({ touches.alt, touches.droit }, "Ajouter ou retirer un objet")
		ligne({ touches.maj, touches.droit }, "Copier une zone (cercle)")
		ligne({}, "Tes constructions enregistrées sont dans le menu des props.", S.Craie46)
	end
end


function D.DessinerAide()
	local Vue = D.Vue
	local t = RealTime()
	if t >= prochainesTouches then
		prochainesTouches = t + 5
		relireTouches()
		vu.touches = vu.touches + 1
		vu.etat = -1
	end

	local c = D.Presse
	local etat = D.ModeZone() and 1 or (c and 2 or 0)
	local nom = c and c.nom or false
	if vu.etat ~= etat or vu.version ~= D.Version or vu.candidats ~= Vue.candidats or vu.rayon ~= Vue.rayon
		or vu.raison ~= (Vue.raison or false) or vu.ok ~= Vue.ok or vu.nom ~= nom or vu.fichier ~= (D.PresseNom or false)
		or vu.origine ~= Vue.origine then
		vu.etat, vu.version, vu.candidats, vu.rayon = etat, D.Version, Vue.candidats, Vue.rayon
		vu.raison, vu.ok, vu.nom, vu.fichier, vu.origine = Vue.raison or false, Vue.ok, nom, D.PresseNom or false, Vue.origine
		refaire(etat)
	end

	local E = S.E
	local l = E(540)
	local marge = E(16)
	local hTitre, hLigne = E(34), E(27)
	local progres = D.Progres
	local h = marge + hTitre + #lignes * hLigne + (progres and E(26) or 0) + E(10)
	local x = math.floor((ScrW() - l) / 2)
	local y = ScrH() - h - E(118)

	local Zones = KAVEN and KAVEN.Zones
	if Zones and Zones.Poser then Zones.Poser("kvn_duplicateur", x, y, l, h, 40) end

	S.Carte(E(12), x, y, l, h, S.Noir)
	S.Carte(E(12), x + 1, y + 1, l - 2, h - 2, S.Encre)


	local ty = y + E(11)
	S.Texte(titre, "KvnDupe.Titre", x + marge, ty, etat == 1 and S.Menthe or S.Craie)
	S.Texte(droite, "KvnDupe.Texte", x + l - marge, ty + E(4), S.Craie66, TEXT_ALIGN_RIGHT)
	surface.SetDrawColor(S.Piste.r, S.Piste.g, S.Piste.b, 255)
	surface.DrawRect(x + marge, y + marge + hTitre - E(6), l - marge * 2, 1)

	local ly = y + marge + hTitre
	local hTouche = E(21)
	for _, li in ipairs(lignes) do
		local cx = x + marge
		for i, touche in ipairs(li.touches) do
			local lt = li.larg[i] + E(14)
			S.Boite(E(5), cx, ly + math.floor((hLigne - hTouche) / 2), lt, hTouche, S.Piste)
			S.Texte(touche, "KvnDupe.Touche", cx + E(7), ly + math.floor((hLigne - hTouche) / 2) + E(2), S.Craie)
			cx = cx + lt + E(5)
		end
		if #li.touches > 0 then cx = cx + E(5) end
		S.Texte(li.texte, "KvnDupe.Texte", cx, ly + E(4), li.couleur)
		ly = ly + hLigne
	end

	if progres and progres.total > 0 then
		local part = math.Clamp(progres.i / progres.total, 0, 1)
		local bx, by, bl, bh = x + marge, ly + E(8), l - marge * 2, E(8)
		S.Boite(E(4), bx, by, bl, bh, S.Piste)
		if part > 0 then S.Boite(E(4), bx, by, math.max(bh, math.floor(bl * part)), bh, S.Lagon) end
	end
end



local ecran = { etat = -1, version = -1, rayon = -1, gros = "", sous = "" }


function D.DessinerEcranOutil(l, h)
	local c = D.Presse
	local etat = D.ModeZone() and 1 or (c and 2 or 0)
	local rayon = D.Vue.rayon
	if ecran.etat ~= etat or ecran.version ~= D.Version or ecran.rayon ~= rayon then
		ecran.etat, ecran.version, ecran.rayon = etat, D.Version, rayon
		if etat == 1 then
			ecran.gros, ecran.sous = tostring(rayon), "rayon du cercle"
		elseif etat == 2 then
			ecran.gros, ecran.sous = tostring(#c.objets), #c.objets > 1 and "objets en main" or "objet en main"
		else
			ecran.gros, ecran.sous = "Prêt", "rien en main"
		end
	end

	surface.SetDrawColor(S.EncreProfond.r, S.EncreProfond.g, S.EncreProfond.b, 255)
	surface.DrawRect(0, 0, l, h)
	surface.SetDrawColor(S.Lagon.r, S.Lagon.g, S.Lagon.b, 255)
	surface.DrawRect(0, 0, l, 6)
	S.Texte("Duplicateur", "KvnDupe.Ecran", l / 2, 26, S.Craie, TEXT_ALIGN_CENTER)
	S.Texte(ecran.gros, "KvnDupe.EcranGros", l / 2, 84, etat == 1 and S.Menthe or (etat == 2 and S.Lagon or S.Craie46), TEXT_ALIGN_CENTER)
	S.Texte(ecran.sous, "KvnDupe.EcranPetit", l / 2, 196, S.Craie66, TEXT_ALIGN_CENTER)
end

