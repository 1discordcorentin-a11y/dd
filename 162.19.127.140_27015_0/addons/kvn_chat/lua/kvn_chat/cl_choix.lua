-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_choix.lua




local K = KvnChat
local D, C, E = K.D, K.C, K.Emojis
K.Choix = K.Choix or {}
local CH = K.Choix

local actuel = nil

function CH.Ouvert() return actuel and IsValid(actuel.p) and actuel.nom or nil end


function CH.Panneau() return actuel and IsValid(actuel.p) and actuel.p or nil end

function CH.Fermer()
	if actuel and IsValid(actuel.p) then actuel.p:Remove() end
	actuel = nil
	local s = K.Fenetre.Saisie and K.Fenetre.Saisie()
	if IsValid(s) and K.Fenetre.Ouverte() then s:RequestFocus() end
end

function CH.Molette() return false end

local CREER = {}

function CH.Basculer(nom)
	if CH.Ouvert() == nom then return CH.Fermer() end
	CH.Fermer()
	local f = CREER[nom]
	if f and IsValid(K.Fenetre.P) then actuel = { nom = nom, p = f(K.Fenetre.P) } end
end



local function fond(w, h, a)
	local k = D.k
	local r = math.Round(14 * k)
	D.Ombre(0, 0, w, h, math.Round(16 * k), 0.34 * a)
	D.Boite(0, 0, w, h, r, C.LagonClair, 0.15 * a)

	D.Boite(1, 1, w - 2, h - 2, r - 1, C.Encre, a)
end


local function cadre(parent, l, h)
	local g = K.Geometrie()
	local k = D.k
	local w, hh = math.Round(l * k), math.Round(h * k)
	local x = math.Clamp(g.x + g.w - w - math.Round(4 * k), 8, ScrW() - w - 8)
	local y = g.y + g.h - g.pied - g.saisie - hh - math.Round(10 * k)
	if y < 8 then y = math.Clamp(g.y + g.h + math.Round(8 * k), 8, ScrH() - hh - 8) end
	local p = vgui.Create("EditablePanel", parent)
	p:SetPos(x, y)
	p:SetSize(w, hh)
	p.ouverture = RealTime()
	p.zones = { n = 0 }
	return p
end

local function zone(p, x, y, w, h, action, id)
	local zs = p.zones
	local n = zs.n + 1
	zs.n = n
	local z = zs[n]
	if not z then z = {} zs[n] = z end
	z[1], z[2], z[3], z[4], z[5], z[6] = x, y, w, h, action, id
end

local function zoneSous(p, mx, my)
	local zs = p.zones
	for i = 1, zs.n do
		local z = zs[i]
		if mx >= z[1] and my >= z[2] and mx < z[1] + z[3] and my < z[2] + z[4] then return z end
	end
end

local function opacite(p) return math.min(1, (RealTime() - p.ouverture) / 0.1) end

local function cliquer(p, code)
	if code ~= MOUSE_LEFT then return end
	local z = zoneSous(p, p:CursorPos())
	if z and z[5] then z[5](z[6]) end
end

local function curseur(p)
	local z = zoneSous(p, p:CursorPos())
	local c = (z and z[5]) and "hand" or "arrow"
	if p.curseur ~= c then p:SetCursor(c) p.curseur = c end
	p.survol = z and z[6] or nil
end



local function pilules(p, x, y, h, options, actif, choisir, a)
	local k = D.k
	local police = D.Police("bouton")
	local dx = 0
	for i, o in ipairs(options) do
		local tw = D.Largeur(o[1], police)
		local w = tw + math.Round(20 * k)
		local on = o[2] == actif
		local sur = p.survol == o
		D.Boite(x + dx, y, w, h, h / 2, on and C.Lagon or C.LagonClair, (on and 0.32 or (sur and 0.14 or 0.07)) * a)
		D.Texte(o[1], police, x + dx + math.Round(10 * k), y + math.floor((h - D.M.petitCellule) / 2), on and C.Craie or C.CraieDouce, a, false)
		zone(p, x + dx, y, w, h, choisir, o)
		dx = dx + w + math.Round(6 * k)
	end
	return dx
end

local function champ(p, x, y, w, h, indication, quandChange)
	local e = vgui.Create("DTextEntry", p)
	e:SetPos(x + math.Round(30 * D.k), y)
	e:SetSize(w - math.Round(36 * D.k), h)
	e:SetFont(D.Police("texte"))
	e:SetDrawLanguageID(false)
	e:SetUpdateOnType(true)
	e:SetHistoryEnabled(false)
	e.Paint = function(s, sw, sh)
		if s:GetValue() == "" then
			surface.SetFont(D.Police("texte"))
			local _, th = surface.GetTextSize("Ég")
			surface.SetTextColor(C.CraieFaible.r, C.CraieFaible.g, C.CraieFaible.b, 140)
			surface.SetTextPos(2, math.floor((sh - th) / 2))
			surface.DrawText(indication)
		end
		s:DrawTextEntryText(C.Craie, CH.Surligne, C.LagonClair)
	end
	e.OnChange = function(s) quandChange(s:GetValue()) end
	e.OnKeyCodeTyped = function(s, code)
		if code == KEY_ESCAPE then K.Fenetre.Echap() return true end
		if code == KEY_ENTER or code == KEY_PAD_ENTER then quandChange(s:GetValue(), true) return true end
	end
	return e
end
CH.Surligne = Color(34, 201, 190, 120)

local function dessinerChamp(x, y, w, h, a, actif)
	local k = D.k
	D.Boite(x, y, w, h, math.Round(10 * k), C.LagonClair, (actif and 0.3 or 0.1) * a)
	D.Boite(x + 1, y + 1, w - 2, h - 2, math.Round(10 * k) - 1, C.Nuit, 0.9 * a)
	local m = D.Image("i_loupe")
	if m then
		local s = math.Round(15 * k)
		surface.SetMaterial(m)
		surface.SetDrawColor(C.Craie.r, C.Craie.g, C.Craie.b, 120 * a)
		surface.DrawTexturedRect(x + math.Round(10 * k), y + math.floor((h - s) / 2), s, s)
	end
end



CH.Categorie = CH.Categorie or "recents"

CREER.emojis = function(parent)
	local k = D.k
	local p = cadre(parent, 360, 330)
	local w, h = p:GetSize()
	local pad = math.Round(12 * k)
	local champH = math.Round(30 * k)
	local recherche = ""
	local defil = 0

	if #E.Recents < 8 and CH.Categorie == "recents" then CH.Categorie = "visages" end
	local e = champ(p, pad, pad, w - 2 * pad, champH, "Chercher un emoji (coeur, rire, fire…)", function(v)
		recherche = v
		defil = 0
	end)
	local ongletY = pad + champH + math.Round(8 * k)
	local ongletS = math.Round(28 * k)
	local grilleY = ongletY + ongletS + math.Round(8 * k)
	local piedH = math.Round(28 * k)
	local grilleH = h - grilleY - piedH - pad
	local case = math.Round(36 * k)
	local cols = math.floor((w - 2 * pad) / case)
	local gx = pad + math.floor((w - 2 * pad - cols * case) / 2)

	local function liste()
		if recherche ~= "" then return E.Chercher(recherche) end
		if CH.Categorie == "recents" then return E.Recents end
		for _, c in ipairs(E.Categories) do
			if c.cle == CH.Categorie then return c.liste end
		end
		return {}
	end

	p.OnMouseWheeled = function(_, delta)
		local n = #liste()
		local rangs = math.ceil(n / cols)
		defil = math.Clamp(defil - delta * case * 2, 0, math.max(0, rangs * case - grilleH))
		return true
	end

	local choisirCategorie = { recents = function() CH.Categorie, defil, recherche = "recents", 0, "" e:SetText("") end }
	for _, c in ipairs(E.Categories) do
		local cle = c.cle
		choisirCategorie[cle] = function() CH.Categorie, defil, recherche = cle, 0, "" e:SetText("") end
	end

	local function poser(id)
		local nom = liste()[id]
		if not nom then return end
		K.Fenetre.Inserer(":" .. nom .. ": ")
		E.Utilise(nom)
	end
	p.OnMousePressed = cliquer
	p.Think = curseur
	p.Paint = function(s, sw, sh)
		local a = opacite(s)
		s.zones.n = 0
		fond(sw, sh, a)
		dessinerChamp(pad, pad, sw - 2 * pad, champH, a, e:HasFocus())

		local x = pad
		local ecart = math.max(2, math.floor((sw - 2 * pad - 10 * ongletS) / 9))
		for i = 0, #E.Categories do
			local c = E.Categories[i]
			local cle = c and c.cle or "recents"
			local mat = c and E.Materiau(c.icone) or D.Image("i_horloge")
			local on = recherche == "" and CH.Categorie == cle
			local sur = s.survol == cle
			if on or sur then D.Boite(x, ongletY, ongletS, ongletS, math.Round(8 * k), C.Lagon, (on and 0.3 or 0.12) * a) end
			if mat then
				local t = math.Round(18 * k)
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, ((on or sur) and 255 or 150) * a)
				surface.DrawTexturedRect(x + math.floor((ongletS - t) / 2), ongletY + math.floor((ongletS - t) / 2), t, t)
			end
			zone(s, x, ongletY, ongletS, ongletS, choisirCategorie[cle], cle)
			x = x + ongletS + ecart
		end

		local l = liste()
		local sx, sy = s:LocalToScreen(0, grilleY)
		render.SetScissorRect(sx, sy, sx + sw, sy + grilleH, true)
		local survole = nil
		local t = math.Round(26 * k)
		local premier = math.floor(defil / case) * cols + 1
		local dernier = math.min(#l, premier + (math.ceil(grilleH / case) + 1) * cols - 1)
		for i = premier, dernier do
			local nom = l[i]
			local col, rang = (i - 1) % cols, math.floor((i - 1) / cols)
			local cx, cy = gx + col * case, grilleY + rang * case - defil
			local id = i
			if s.survol == id then
				survole = nom
				D.Boite(cx + 2, cy + 2, case - 4, case - 4, math.Round(8 * k), C.LagonClair, 0.13 * a)
			end
			local m = E.Materiau(nom)
			if m then
				surface.SetMaterial(m)
				surface.SetDrawColor(255, 255, 255, 255 * a)
				surface.DrawTexturedRect(cx + math.floor((case - t) / 2), cy + math.floor((case - t) / 2), t, t)
			end
			if cy + case > grilleY and cy < grilleY + grilleH then
				zone(s, cx, math.max(cy, grilleY), case, math.min(cy + case, grilleY + grilleH) - math.max(cy, grilleY), poser, id)
			end
		end
		render.SetScissorRect(0, 0, 0, 0, false)
		if #l == 0 then
			local police = D.Police("petit")
			local texte = recherche ~= "" and "Aucun emoji pour cette recherche." or "Les emojis que tu utilises arrivent ici."
			D.Texte(texte, police, pad + math.Round(4 * k), grilleY + math.Round(8 * k), C.CraieFaible, a, false)
		end

		surface.SetDrawColor(C.LagonClair.r, C.LagonClair.g, C.LagonClair.b, 16 * a)
		surface.DrawRect(pad, sh - pad - piedH, sw - 2 * pad, 1)
		if survole then
			local m = E.Materiau(survole)
			local ts = math.Round(20 * k)
			local py = sh - pad - piedH + math.floor((piedH - ts) / 2) + 1
			if m then
				surface.SetMaterial(m)
				surface.SetDrawColor(255, 255, 255, 255 * a)
				surface.DrawTexturedRect(pad, py, ts, ts)
			end
			D.Texte(":" .. survole .. ":", D.Police("petit"), pad + ts + math.Round(8 * k), sh - pad - piedH + math.floor((piedH - D.M.petitCellule) / 2) + 1, C.CraieDouce, a, false)
		end
	end
	return p
end





local FICHIER = "kvn_chat/gifs.txt"
local gifs = { favoris = {}, recents = {} }
do
	local t = util.JSONToTable(file.Read(FICHIER, "DATA") or "") or {}
	for _, l in ipairs({ "favoris", "recents" }) do
		for _, code in ipairs(istable(t[l]) and t[l] or {}) do
			if K.Gif.Valide(code) and #gifs[l] < 100 then gifs[l][#gifs[l] + 1] = code end
		end
	end
end
local function sauver() file.Write(FICHIER, util.TableToJSON(gifs)) end

local function indexDe(liste, code)
	for i, c in ipairs(liste) do
		if c == code then return i end
	end
end

function CH.EstFavori(code) return indexDe(gifs.favoris, code) ~= nil end


function CH.BasculerFavori(code)
	if not K.Gif.Valide(code) then return false end
	local i = indexDe(gifs.favoris, code)
	if i then table.remove(gifs.favoris, i) else table.insert(gifs.favoris, 1, code) end
	sauver()
	return i == nil
end

function CH.GifUtilise(code)
	if not K.Gif.Valide(code) then return end
	local i = indexDe(gifs.recents, code)
	if i then table.remove(gifs.recents, i) end
	table.insert(gifs.recents, 1, code)
	while #gifs.recents > 24 do table.remove(gifs.recents) end
	sauver()
end







CH.OngletGif = CH.OngletGif or "recents"
local grille = nil

local ONGLETS_GIF = { { cle = "recents", nom = "Récents", image = "i_horloge" }, { cle = "favoris", nom = "Favoris", image = "i_etoile_pleine" } }
for _, c in ipairs(K.Gif.Categories) do ONGLETS_GIF[#ONGLETS_GIF + 1] = c end


local function listeGif(onglet, q)
	if q ~= "" then return K.Gif.Chercher(q) end
	local codes = (onglet == "recents" and gifs.recents) or (onglet == "favoris" and gifs.favoris) or nil
	if codes then
		local l = {}
		for _, code in ipairs(codes) do l[#l + 1] = K.Gif.ParCode[code] end
		return l
	end
	for _, c in ipairs(K.Gif.Categories) do
		if c.cle == onglet then return c.liste end
	end
	return {}
end

local function montrer(liste)
	if not (grille and IsValid(grille.html)) then return end
	grille.liste = liste
	if not grille.pret then return end
	local items = {}
	for i, g in ipairs(liste) do
		items[i] = { u = K.Gif.Url(g.code), w = g.w, h = g.h, f = CH.EstFavori(g.code) and 1 or 0 }
	end
	grille.html:RunJavascript("afficher(" .. util.TableToJSON(items) .. ")")
end

CREER.gifs = function(parent)
	local k = D.k
	local p = cadre(parent, 440, 410)
	local w, h = p:GetSize()
	local pad = math.Round(12 * k)
	local champH = math.Round(30 * k)
	local ongletY = pad + champH + math.Round(8 * k)
	local ongletS = math.Round(30 * k)
	local titreY = ongletY + ongletS + math.Round(8 * k)
	local grilleY = titreY + D.M.petitCellule + math.Round(6 * k)
	local recherche = ""

	if CH.OngletGif == "recents" and #gifs.recents == 0 then
		CH.OngletGif = #gifs.favoris > 0 and "favoris" or "reactions"
	end
	local connu = false
	for _, o in ipairs(ONGLETS_GIF) do
		if o.cle == CH.OngletGif then connu = true end
	end
	if not connu then CH.OngletGif = "reactions" end

	local html = vgui.Create("DHTML", p)
	html:SetAllowLua(false)
	html.ConsoleMessage = function() end
	html:SetPos(pad, grilleY)
	html:SetSize(w - 2 * pad + math.Round(4 * k), h - grilleY - pad)
	grille = { html = html, pret = false, liste = {} }
	local maGrille = grille
	local function envoyer(g)
		if not g then return end
		CH.GifUtilise(g.code)
		K.Fenetre.EnvoyerGif(g.code)
	end
	html.OnDocumentReady = function(s)
		if maGrille.pret then return end
		maGrille.pret = true
		s:AddFunction("kvnchat", "choisir", function(i)
			envoyer(maGrille.liste[(tonumber(i) or -1) + 1])
		end)
		s:AddFunction("kvnchat", "favori", function(i)
			local g = maGrille.liste[(tonumber(i) or -1) + 1]
			if not g then return end
			local on = CH.BasculerFavori(g.code)
			s:RunJavascript("marquer(" .. (tonumber(i) or 0) .. "," .. (on and "true" or "false") .. ")")
			if recherche == "" and CH.OngletGif == "favoris" then montrer(listeGif("favoris", "")) end
		end)
		montrer(maGrille.liste)
	end
	html:SetHTML(K.Pages.choix)
	montrer(listeGif(CH.OngletGif, recherche))


	local e = champ(p, pad, pad, w - 2 * pad, champH, "Chercher un GIF (bravo, police, mdr…)", function(v, entree)
		v = string.Trim(v)
		if entree then
			if v ~= "" then envoyer(listeGif(CH.OngletGif, v)[1]) end
			return
		end
		if v == recherche then return end
		recherche = v
		montrer(listeGif(CH.OngletGif, recherche))
	end)
	e:RequestFocus()

	local choisirOnglet = {}
	for _, o in ipairs(ONGLETS_GIF) do
		local cle = o.cle
		choisirOnglet[cle] = function()
			CH.OngletGif, recherche = cle, ""
			e:SetText("")
			montrer(listeGif(cle, ""))
		end
	end

	p.OnMousePressed = cliquer
	p.Think = curseur
	p.Paint = function(s, sw, sh)
		local a = opacite(s)
		s.zones.n = 0
		fond(sw, sh, a)
		dessinerChamp(pad, pad, sw - 2 * pad, champH, a, e:HasFocus())

		local x = pad
		local n = #ONGLETS_GIF
		local ecart = math.max(2, math.floor((sw - 2 * pad - n * ongletS) / (n - 1)))
		local survole = nil
		for _, o in ipairs(ONGLETS_GIF) do
			local on = recherche == "" and CH.OngletGif == o.cle
			local sur = s.survol == o
			if sur then survole = o end
			if on or sur then D.Boite(x, ongletY, ongletS, ongletS, math.Round(8 * k), C.Lagon, (on and 0.3 or 0.12) * a) end
			local mat = o.image and D.Image(o.image) or E.Materiau(o.icone)
			if mat then
				local t = math.Round(19 * k)
				surface.SetMaterial(mat)
				if o.image then

					local c = o.cle == "favoris" and C.Or or C.Craie
					surface.SetDrawColor(c.r, c.g, c.b, ((on or sur) and 255 or 150) * a)
				else
					surface.SetDrawColor(255, 255, 255, ((on or sur) and 255 or 150) * a)
				end
				surface.DrawTexturedRect(x + math.floor((ongletS - t) / 2), ongletY + math.floor((ongletS - t) / 2), t, t)
			end
			zone(s, x, ongletY, ongletS, ongletS, choisirOnglet[o.cle], o)
			x = x + ongletS + ecart
		end

		local petit = D.Police("petit")
		local liste = grille == maGrille and maGrille.liste or {}
		local titre
		if survole then titre = survole.nom
		elseif recherche ~= "" then titre = "Recherche"
		else
			for _, o in ipairs(ONGLETS_GIF) do
				if o.cle == CH.OngletGif then titre = o.nom break end
			end
		end
		D.Texte(titre or "", D.Police("bouton"), pad + math.Round(2 * k), titreY, C.CraieDouce, a, false)
		if not survole then
			local nb = #liste == 1 and "1 GIF" or (#liste .. " GIF")
			D.Texte(nb, petit, sw - pad - D.Largeur(nb, petit) - math.Round(2 * k), titreY, C.CraieFaible, a, false)
		end

		if #liste == 0 then
			local texte = (recherche ~= "" and "Aucun GIF pour cette recherche.")
				or (CH.OngletGif == "favoris" and "Pas encore de favori : l'étoile d'un GIF le garde ici.")
				or "Les GIF que tu envoies arrivent ici."
			D.Texte(texte, petit, pad + math.Round(4 * k), grilleY + math.Round(10 * k), C.CraieFaible, a, false)
		end
	end
	p.OnRemove = function()
		if grille == maGrille then grille = nil end
	end
	return p
end



local TAILLES = { { "Petit", 0.9 }, { "Normal", 1 }, { "Grand", 1.15 }, { "Très grand", 1.3 } }
local DUREES = { { "8 s", 8 }, { "12 s", 12 }, { "20 s", 20 }, { "30 s", 30 } }
local MODES_GIF = { { "Animés", 2 }, { "Au survol", 1 }, { "Masqués", 0 } }
local OUI_NON = { { "Non", false }, { "Oui", true } }

CREER.reglages = function(parent)
	local k = D.k
	local p = cadre(parent, 330, 432)
	local w, h = p:GetSize()
	local pad = math.Round(14 * k)
	local RG = K.Reglages
	local function choixTaille(o) RG.echelle:SetFloat(o[2]) end
	local function choixDuree(o) RG.duree:SetFloat(o[2]) end
	local function choixGif(o) RG.gifs:SetInt(o[2]) end
	local function choixHeure(o) RG.heure:SetBool(o[2]) end
	local function choixEffets(o) RG.effets:SetBool(o[2]) end
	local function choixPhotos(o) RG.photos:SetBool(o[2]) end
	local function remettre()
		for _, n in ipairs({ "kvn_chat_x", "kvn_chat_bas", "kvn_chat_l", "kvn_chat_h" }) do
			local cv = GetConVar(n)
			if cv then cv:SetString(cv:GetDefault()) end
		end
	end
	p.OnMousePressed = cliquer
	p.Think = curseur
	p.Paint = function(s, sw, sh)
		local a = opacite(s)
		s.zones.n = 0
		fond(sw, sh, a)
		local titre = D.Police("titre")
		D.Texte("RÉGLAGES DU CHAT", titre, pad, pad, C.Craie, 0.92 * a, false)
		local y = pad + math.Round(30 * k)
		local ph = math.Round(24 * k)
		local petit = D.Police("petit")
		local function rangee(libelle, options, actif, choisir)
			D.Texte(libelle, petit, pad, y, C.CraieFaible, a, false)
			y = y + D.M.petitCellule + math.Round(5 * k)
			pilules(s, pad, y, ph, options, actif, choisir, a)
			y = y + ph + math.Round(12 * k)
		end
		local ech = RG.echelle:GetFloat()
		local actifEch = (ech < 0.95 and 0.9) or (ech < 1.07 and 1) or (ech < 1.22 and 1.15) or 1.3
		rangee("Taille du texte", TAILLES, actifEch, choixTaille)
		local du = RG.duree:GetFloat()
		local actifDu = (du < 10 and 8) or (du < 16 and 12) or (du < 25 and 20) or 30
		rangee("Messages à l'écran, chat fermé", DUREES, actifDu, choixDuree)
		rangee("GIF", MODES_GIF, RG.gifs:GetInt(), choixGif)
		rangee("Heure devant les messages", OUI_NON, RG.heure:GetBool(), choixHeure)
		rangee("Couleurs qui bougent (carte Black, VIP)", OUI_NON, RG.effets:GetBool(), choixEffets)
		rangee("Photo de profil devant le pseudo", OUI_NON, RG.photos:GetBool(), choixPhotos)

		local police = D.Police("bouton")
		local t = "Remettre le chat à sa place"
		local bw = D.Largeur(t, police) + math.Round(24 * k)
		local sur = s.survol == "place"
		D.Boite(pad, y - math.Round(2 * k), bw, ph, ph / 2, C.LagonClair, (sur and 0.16 or 0.07) * a)
		D.Texte(t, police, pad + math.Round(12 * k), y - math.Round(2 * k) + math.floor((ph - D.M.petitCellule) / 2), C.CraieDouce, a, false)
		zone(s, pad, y - math.Round(2 * k), bw, ph, remettre, "place")
	end
	return p
end




function CH.Menu(options)
	CH.Fermer()
	local P = K.Fenetre.P
	if not IsValid(P) or #options == 0 then return end
	local k = D.k
	local police = D.Police("texte")
	local pad = math.Round(6 * k)
	local lh = math.Round(30 * k)
	local w = 0
	for _, o in ipairs(options) do w = math.max(w, D.Largeur(o[1], police)) end
	w = w + math.Round(32 * k)
	local h = #options * lh + 2 * pad
	local mx, my = gui.MousePos()
	local p = vgui.Create("EditablePanel", P)
	p:SetPos(math.Clamp(mx + 4, 4, ScrW() - w - 4), math.Clamp(my + 4, 4, ScrH() - h - 4))
	p:SetSize(w, h)
	p.ouverture = RealTime()
	p.zones = { n = 0 }
	p.OnMousePressed = function(s, code)
		if code ~= MOUSE_LEFT then return end
		local z = zoneSous(s, s:CursorPos())
		if z and z[5] then
			local f = z[5]
			CH.Fermer()
			f()
		end
	end
	p.Think = curseur
	p.Paint = function(s, sw, sh)
		local a = opacite(s)
		s.zones.n = 0
		fond(sw, sh, a)
		for i, o in ipairs(options) do
			local y = pad + (i - 1) * lh
			if s.survol == o then D.Boite(pad, y, sw - 2 * pad, lh, math.Round(8 * k), C.Lagon, 0.22 * a) end
			D.Texte(o[1], police, pad + math.Round(10 * k), y + math.floor((lh - D.M.cellule) / 2), C.Craie, a, false)
			zone(s, pad, y, sw - 2 * pad, lh, o[2], o)
		end
	end
	actuel = { nom = "menu", p = p }
end

