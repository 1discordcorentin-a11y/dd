-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/00-polices.lua




























local C = KAVEN.Charte





local TITRE      = "Kaven Titre"
local TEXTE      = "Kaven Texte"
local TEXTE_MOY  = "Kaven Texte Moyen"
local TEXTE_FORT = "Kaven Texte Fort"
local TEXTE_GRAS = "Kaven Texte Gras"














local MONO       = "Kaven Mono"







local FAMILLES = {
	[TITRE]      = { cellule = 1.1450, ascendante = 0.8472, normale = 1.1450 },
	[TEXTE]      = { cellule = 1.2510, ascendante = 0.7986, normale = 1.2100 },
	[TEXTE_MOY]  = { cellule = 1.2510, ascendante = 0.7986, normale = 1.2100 },
	[TEXTE_FORT] = { cellule = 1.2510, ascendante = 0.7986, normale = 1.2100 },
	[TEXTE_GRAS] = { cellule = 1.2510, ascendante = 0.7986, normale = 1.2100 },



	[MONO]       = { cellule = 1.3000, ascendante = 0.8000, normale = 1.3000 },
}






local REPLIS = {
	[TITRE]      = { "Trebuchet MS", "Verdana", "Tahoma" },
	[TEXTE]      = { "Segoe UI", "Tahoma", "Arial" },
	[TEXTE_MOY]  = { "Segoe UI", "Tahoma", "Arial" },
	[TEXTE_FORT] = { "Segoe UI Semibold", "Segoe UI", "Tahoma" },
	[TEXTE_GRAS] = { "Segoe UI Bold", "Segoe UI", "Tahoma" },



	[MONO]       = { "Consolas", "Lucida Console", "Courier New", "Tahoma" },
}




local POLICES = {
	{ nom = "Kaven.Logo",         famille = TITRE,      css = 30 },
	{ nom = "Kaven.Titre",        famille = TITRE,      css = 26 },
	{ nom = "Kaven.SousTitre",    famille = TITRE,      css = 20 },
	{ nom = "Kaven.GrosChiffres", famille = TITRE,      css = 34 },

	{ nom = "Kaven.Corps",        famille = TEXTE,      css = 18 },
	{ nom = "Kaven.Moyen",        famille = TEXTE_MOY,  css = 17 },
	{ nom = "Kaven.Petit",        famille = TEXTE_MOY,  css = 15 },
	{ nom = "Kaven.Minuscule",    famille = TEXTE_FORT, css = 13 },
	{ nom = "Kaven.Fort",         famille = TEXTE_FORT, css = 18 },
	{ nom = "Kaven.Gras",         famille = TEXTE_GRAS, css = 20 },




	{ nom = "Kaven.Chiffres",     famille = TEXTE_GRAS, css = 22 },
	{ nom = "Kaven.Monnaie",      famille = TEXTE_GRAS, css = 26 },











	{ nom = "Kaven.Hud.Argent",   famille = TITRE,      css = 25 },
	{ nom = "Kaven.Hud.Vie",      famille = TITRE,      css = 46 },
	{ nom = "Kaven.Hud.Armure",   famille = TITRE,      css = 30 },
	{ nom = "Kaven.Hud.Niveau",   famille = TITRE,      css = 18 },
	{ nom = "Kaven.Hud.Arme",     famille = TITRE,      css = 19 },
	{ nom = "Kaven.Hud.Chargeur", famille = TITRE,      css = 48 },
	{ nom = "Kaven.Hud.Reserve",  famille = TITRE,      css = 23 },




	{ nom = "Kaven.Hud.EtiqVie",  famille = TEXTE_GRAS, css = 14 },
	{ nom = "Kaven.Hud.EtiqArm",  famille = TEXTE_GRAS, css = 12 },




	{ nom = "Tab.Logo",       famille = TITRE,      css = 26 },
	{ nom = "Tab.Compteur",   famille = TITRE,      css = 24 },
	{ nom = "Tab.Initiale",   famille = TITRE,      css = 14 },

	{ nom = "Tab.Pseudo",     famille = TEXTE_FORT, css = 20 },
	{ nom = "Tab.Colonne",    famille = TEXTE_FORT, css = 12 },
	{ nom = "Tab.Choisi",     famille = TEXTE_FORT, css = 15 },

	{ nom = "Tab.Toi",        famille = TEXTE_GRAS, css = 11 },
	{ nom = "Tab.Grade",      famille = TEXTE_GRAS, css = 14 },
	{ nom = "Tab.Kills",      famille = TEXTE_GRAS, css = 17 },

	{ nom = "Tab.Metier",     famille = TEXTE_MOY,  css = 17 },
	{ nom = "Tab.Joueur",     famille = TEXTE_MOY,  css = 16 },
	{ nom = "Tab.Ping",       famille = TEXTE_MOY,  css = 16 },
	{ nom = "Tab.Info",       famille = TEXTE_MOY,  css = 15 },
	{ nom = "Tab.Pied",       famille = TEXTE_MOY,  css = 14 },



	{ nom = "Menu.Logo",      famille = TITRE,      css = 32 },
	{ nom = "Menu.K",         famille = TITRE,      css = 30 },
	{ nom = "Menu.Lame",      famille = TEXTE_FORT, css = 30 },
	{ nom = "Menu.LameGras",  famille = TEXTE_GRAS, css = 30 },

	{ nom = "Menu.Numero",    famille = MONO,       css = 14 },
	{ nom = "Menu.Etiquette", famille = MONO,       css = 13 },
	{ nom = "Menu.Pied",      famille = MONO,       css = 16 },
	{ nom = "Menu.Bientot",   famille = MONO,       css = 12 },




	{ nom = "F4.Ti26", famille = TITRE,      css = 26 },
	{ nom = "F4.Ti23", famille = TITRE,      css = 23 },
	{ nom = "F4.Ti21", famille = TITRE,      css = 21 },
	{ nom = "F4.Ti19", famille = TITRE,      css = 19 },
	{ nom = "F4.Ti18", famille = TITRE,      css = 18 },
	{ nom = "F4.Ti17", famille = TITRE,      css = 17 },
	{ nom = "F4.Ti16", famille = TITRE,      css = 16 },
	{ nom = "F4.Ti13", famille = TITRE,      css = 13 },
	{ nom = "F4.Ti12", famille = TITRE,      css = 12 },
	{ nom = "F4.Ti10", famille = TITRE,      css = 10 },

	{ nom = "F4.G15",  famille = TEXTE_GRAS, css = 15 },
	{ nom = "F4.G14",  famille = TEXTE_GRAS, css = 14 },
	{ nom = "F4.G10",  famille = TEXTE_GRAS, css = 10 },

	{ nom = "F4.F16",  famille = TEXTE_FORT, css = 16 },
	{ nom = "F4.F15",  famille = TEXTE_FORT, css = 15 },
	{ nom = "F4.F14",  famille = TEXTE_FORT, css = 14 },
	{ nom = "F4.F13",  famille = TEXTE_FORT, css = 13 },
	{ nom = "F4.F12",  famille = TEXTE_FORT, css = 12 },

	{ nom = "F4.M19",  famille = TEXTE_MOY,  css = 19 },
	{ nom = "F4.M15",  famille = TEXTE_MOY,  css = 15 },
	{ nom = "F4.M14",  famille = TEXTE_MOY,  css = 14 },
	{ nom = "F4.M12",  famille = TEXTE_MOY,  css = 12 },
	{ nom = "F4.M11",  famille = TEXTE_MOY,  css = 11 },

	{ nom = "F4.X15",  famille = TEXTE,      css = 15 },
}

KAVEN.Polices = KAVEN.Polices or {}
local P = KAVEN.Polices



P.Mesures = P.Mesures or {}










local function etalonner(famille, metrique)
	local temoin = "Kaven.Etalon." .. famille
	surface.CreateFont(temoin, {
		font = famille, size = 100, weight = 400,
		antialias = true, extended = true,
	})

	local cellule = draw.GetFontHeight(temoin)
	if not cellule or cellule <= 0 then return metrique.cellule end

	return 100 * metrique.cellule / cellule
end



local function fabriquer(def, famille, metrique, facteur, echelle)
	local em = def.css * echelle
	local taille = math.max(1, math.Round(em * facteur))

	surface.CreateFont(def.nom, {
		font = famille, size = taille, weight = 400,
		antialias = true, extended = true,
	})




	surface.CreateFont(def.nom .. ".temoin", {
		font = "Tahoma", size = taille, weight = 400,
		antialias = true, extended = true,
	})

	P.Mesures[def.nom] = {
		famille   = famille,
		em        = em,
		cellule   = draw.GetFontHeight(def.nom),
		ascendante = metrique.ascendante,
		normale   = metrique.normale * em,
	}
end




local ESSAI = "Jean-Michel Bagarre 12 450 $ éèàçù"

local function trouvee(nom)
	surface.SetFont(nom)
	local a = surface.GetTextSize(ESSAI)
	surface.SetFont(nom .. ".temoin")
	local b = surface.GetTextSize(ESSAI)
	return a ~= b
end

function P.Construire()


	local echelle = math.Clamp(ScrH() / 1080, 0.7, 2)

	P.Facteurs = {}
	P.Absentes = {}

	for famille, metrique in pairs(FAMILLES) do
		P.Facteurs[famille] = etalonner(famille, metrique)
	end

	for _, def in ipairs(POLICES) do
		local metrique = FAMILLES[def.famille]
		fabriquer(def, def.famille, metrique, P.Facteurs[def.famille], echelle)
	end



	local verdict = {}
	for _, def in ipairs(POLICES) do
		if verdict[def.famille] == nil then
			verdict[def.famille] = trouvee(def.nom)
		end
	end

	for famille, ok in pairs(verdict) do
		if not ok then
			P.Absentes[#P.Absentes + 1] = famille




			local test
			for _, def in ipairs(POLICES) do
				if def.famille == famille and not test then test = def.nom end
			end

			for _, repli in ipairs(REPLIS[famille] or {}) do
				for _, def in ipairs(POLICES) do
					if def.famille == famille then
						fabriquer(def, repli, FAMILLES[famille],
							P.Facteurs[famille], echelle)
					end
				end



				if repli == "Tahoma" or trouvee(test) then break end
			end
		end
	end
end

P.Construire()











local function attendues()
	local l = {}
	for _, f in ipairs(P.Absentes or {}) do
		if f ~= MONO then l[#l + 1] = f end
	end
	return l
end

local function arrivee(famille)
	surface.CreateFont("Kaven.Attente.Essai", { font = famille, size = 40, weight = 400, antialias = true, extended = true })
	surface.CreateFont("Kaven.Attente.Essai.temoin", { font = "Tahoma", size = 40, weight = 400, antialias = true, extended = true })
	return trouvee("Kaven.Attente.Essai")
end



local ESSAIS = { 3, 8, 15, 30, 60, 120 }
local function essayer(i)
	for _, f in ipairs(attendues()) do
		if arrivee(f) then
			P.Construire()
			MsgN("[KAVEN] polices arrivees apres le chargement : refaites (" .. #attendues() .. " famille(s) encore absente(s))")
			hook.Run("Kaven_PolicesRefaites")
			break
		end
	end
	if #attendues() > 0 and ESSAIS[i + 1] then
		timer.Create("Kaven.Polices.Attente", ESSAIS[i + 1] - ESSAIS[i], 1, function() essayer(i + 1) end)
	end
end
if #attendues() > 0 then
	timer.Create("Kaven.Polices.Attente", ESSAIS[1], 1, function() essayer(1) end)
end








function P.Mesure(nom)
	return P.Mesures[nom]
end










function P.Decalage(nom, hauteurLigne)
	local m = P.Mesures[nom]
	if not m then return 0 end
	return ((hauteurLigne or m.normale) - m.cellule) / 2
end




function P.LigneDeBase(nom, hauteurLigne)
	local m = P.Mesures[nom]
	if not m then return 0 end
	return P.Decalage(nom, hauteurLigne) + m.ascendante * m.cellule
end


function P.Normale(nom)
	local m = P.Mesures[nom]
	return m and m.normale or 0
end




function P.Ascendante(nom)
	local m = P.Mesures[nom]
	return m and m.ascendante * m.cellule or 0
end

concommand.Add("kaven_polices", function()
	MsgN("")
	MsgN("  L'etalonnage — ce que le moteur fait du champ « size » :")
	for famille, f in SortedPairs(P.Facteurs or {}) do
		local m = FAMILLES[famille]
		MsgC(C.Turquoise, string.format(
			"    %-20s facteur %.4f   (cellule du fichier : %.4f)  -> %s\n",
			famille, f, m.cellule,
			math.abs(f - m.cellule) < 0.02 and "size = hauteur de cellule"
				or "size = cadratin"))
	end

	MsgN("")
	MsgN("  police                famille                 cadratin cellule  etat")
	MsgN("  " .. string.rep("-", 74))

	local manquantes = 0
	for _, def in ipairs(POLICES) do
		local m = P.Mesures[def.nom] or {}
		local ok = m.famille == def.famille
		if not ok then manquantes = manquantes + 1 end
		MsgC(ok and C.Turquoise or C.Alerte, string.format(
			"  %-20s %-22s %7.1f %7d  %s\n", def.nom, m.famille or "?",
			m.em or 0, m.cellule or 0,
			ok and "ok" or ("repli sur " .. (m.famille or "?"))))
	end

	MsgN("")
	if #(P.Absentes or {}) == 0 then
		MsgC(C.Turquoise, "  Les 5 familles de la charte sont en place.\n")
	else
		MsgC(C.Etincelle, string.format(
			"  %d famille(s) absente(s) : %s\n" ..
			"  L'addon kvn_contenu n'est pas monte cote joueur : il doit etre\n" ..
			"  dans la collection d'atelier du serveur.\n",
			#P.Absentes, table.concat(P.Absentes, ", ")))
	end
	MsgN("")
end)



hook.Add("OnScreenSizeChanged", "kaven_polices", P.Construire)

