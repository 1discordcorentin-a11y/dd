-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/66b-listes-metiers.lua






local LB = KAVEN.ListeBlanche
local C = KAVEN.Charte

local FOND = Color(10, 31, 38, 245)


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["î"] = "Î", ["ï"] = "Ï",
	["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç" }
local function majuscules(s)
	s = string.upper(tostring(s or ""))
	for petit, grand in pairs(ACCENTS) do s = string.gsub(s, petit, grand) end
	return s
end


local CARTE = Color(15, 42, 51, 255)
local CARTE_SURVOL = Color(22, 58, 70, 255)
local TURQ = C.Turquoise
local CRAIE = C.Craie
local FAIBLE = C.CraieFaible
local TRES_FAIBLE = C.CraieTresFaible
local OR = C.Etincelle
local ROUGE = C.Alerte

local etat = { responsable = false, metiers = {}, maxChef = 7 * 86400 }
local choisi
local onglet = "jeu"
local filtre = ""
local fen

local function envoyer(action, cmd, cible, valeur, texte)
	net.Start(LB.NetListes)
	net.WriteUInt(LB.ActionsListes[action], 4)
	net.WriteString(cmd or "")
	net.WriteString(cible or "")
	net.WriteString(tostring(valeur or ""))
	net.WriteString(texte or "")
	net.SendToServer()
end

local function duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s >= 86400 then
		local j, h = math.floor(s / 86400), math.floor((s % 86400) / 3600)
		return j .. " j" .. (h > 0 and (" " .. h .. " h") or "")
	end
	if s >= 3600 then return math.floor(s / 3600) .. " h " .. math.floor((s % 3600) / 60) .. " min" end
	return math.max(1, math.ceil(s / 60)) .. " min"
end

local function bouton(parent, texte, couleur, plein, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.texte = texte
	b.Paint = function(s, w, h)
		local actif = s:IsEnabled()
		local c = actif and couleur or TRES_FAIBLE
		if plein then
			draw.RoundedBox(7, 0, 0, w, h, Color(c.r, c.g, c.b, s:IsHovered() and actif and 255 or 225))
			draw.SimpleText(s.texte, "Kaven.Petit", w / 2, h / 2, FOND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(7, 0, 0, w, h, Color(c.r, c.g, c.b, s:IsHovered() and actif and 46 or 22))
			draw.SimpleText(s.texte, "Kaven.Petit", w / 2, h / 2, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") rappel() end
	return b
end

local function champ(parent, indice)
	local t = vgui.Create("DTextEntry", parent)
	t:SetFont("Kaven.Petit")
	t:SetPlaceholderText(indice)
	return t
end

local function metierChoisi()
	for _, m in ipairs(etat.metiers) do
		if m.cmd == choisi then return m end
	end
end

local construire, construireListe


local function ligne(parent, nom, sous, couleurSous, chef, large)
	local l = vgui.Create("DPanel", parent)
	l:Dock(TOP)
	l:DockMargin(0, 0, 0, 6)
	l:SetTall(48)
	l.Paint = function(s, w, h)
		draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and CARTE_SURVOL or CARTE)
		local n = (nom and nom ~= "") and nom or "Joueur inconnu"
		draw.SimpleText(n, "Kaven.Corps", 14, 15, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sous or "", "Kaven.Minuscule", 14, 34, couleurSous or TRES_FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if chef then
			surface.SetFont("Kaven.Corps")
			local lx = 14 + surface.GetTextSize(n) + 12
			draw.RoundedBox(6, lx, 6, 46, 18, Color(OR.r, OR.g, OR.b, 46))
			draw.SimpleText("CHEF", "Kaven.Minuscule", lx + 23, 15, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	local droite = vgui.Create("DPanel", l)
	droite:Dock(RIGHT)
	droite:DockMargin(0, 9, 10, 9)
	droite:SetWide(large or 0)
	droite.Paint = function() end
	return l, droite
end

local function aDroite(droite, b, large)
	b:Dock(RIGHT)
	b:DockMargin(8, 0, 0, 0)
	b:SetWide(large)
end



local ONGLETS = {
	{ id = "jeu", nom = "En jeu" },
	{ id = "noire", nom = "Liste noire" },
	{ id = "blanche", nom = "Liste blanche" },
	{ id = "grades", nom = "Grades", pompiers = true },
}

local function nombre(m, id)
	if id == "jeu" then return #m.enJeu end
	if id == "noire" then return #m.noire end
	if id == "blanche" then return #m.blanche end
	if id == "grades" then return m.grades and #m.grades or 0 end
	return 0
end

local LISTES = {}

LISTES.jeu = function(m)
	if #m.enJeu == 0 then return "Personne ne joue ce métier en ce moment." end
	for _, p in ipairs(m.enJeu) do
		local _, droite = ligne(fen.liste, p.nom, p.sid, FAIBLE, p.chef, 196)
		aDroite(droite, bouton(droite, "Interdire…", ROUGE, false, function()
			fen.cible = { sid = p.sid, nom = p.nom }
			onglet = "noire"
			construire()
		end), 96)
		aDroite(droite, bouton(droite, "Renvoyer", OR, false, function()
			envoyer("renvoyer", m.cmd, p.sid, nil, IsValid(fen.raison) and fen.raison:GetValue() or "")
		end), 88)
	end
	return #m.enJeu .. " en jeu. « Renvoyer » le remet Citoyen (5 min sans pouvoir revenir), avec la raison écrite en bas."
end

LISTES.noire = function(m)
	if #m.noire == 0 then return "Personne n'est interdit de ce métier." end
	for _, b in ipairs(m.noire) do
		local sous = (b.reste == 0 and "définitive" or ("encore " .. duree(b.reste))) .. "  ·  " .. (b.raison or "")
			.. "  ·  par " .. (b.par or "?")
		local _, droite = ligne(fen.liste, b.nom, sous, b.reste == 0 and ROUGE or FAIBLE, false, 88)
		local lever = bouton(droite, "Lever", TURQ, false, function() envoyer("lever", m.cmd, b.sid) end)
		aDroite(droite, lever, 80)

		lever:SetEnabled(etat.responsable or not b.staff)
	end
	return #m.noire .. " interdit" .. (#m.noire > 1 and "s" or "") .. " : le serveur refuse le métier jusqu'à la fin."
end

LISTES.blanche = function(m)
	local n = 0
	for _, x in ipairs(m.blanche) do
		if m.wl or x.chef then
			n = n + 1
			local sous = x.sid .. "  ·  " .. (x.joue and "en jeu dans le métier" or (x.enLigne and "en ligne" or "hors ligne"))
			local large = (m.wl and 92 or 0) + (etat.responsable and 112 or 0)
			local _, droite = ligne(fen.liste, x.nom, sous, x.enLigne and FAIBLE or TRES_FAIBLE, x.chef, large)
			if m.wl then
				local retirer = bouton(droite, "Retirer", ROUGE, false, function() envoyer("retirer", m.cmd, x.sid) end)
				aDroite(droite, retirer, 84)
				retirer:SetEnabled(etat.responsable or not x.chef)
			end
			if etat.responsable then
				aDroite(droite, bouton(droite, x.chef and "Plus chef" or "Nommer chef", OR, false, function()
					envoyer("chef", m.cmd, x.sid, x.chef and "0" or "1", x.nom)
				end), 104)
			end
		end
	end
	if not m.wl then
		return (n > 0 and "Le chef du métier le gère avec !listes. " or "")
			.. "Ce métier est ouvert à tous" .. (etat.responsable and " : « Mettre sur liste blanche » pour le réserver." or ".")
	end
	if n == 0 then return "Liste blanche active, personne d'inscrit : seuls les inscrits peuvent prendre le métier." end
	return "Liste blanche active : seuls les inscrits peuvent prendre le métier dans le F4."
end

LISTES.grades = function(m)
	if not m.grades or #m.grades == 0 then return "Aucun pompier n'a encore de temps de service." end
	local noms = m.nomsGrades or {}
	local max = etat.responsable and #noms or (#noms - 1)
	for _, p in ipairs(m.grades) do
		local sous = (noms[p.grade] or "?") .. "  ·  " .. (p.joue and "en service" or (p.enLigne and "en ligne" or "hors ligne"))
		local _, droite = ligne(fen.liste, p.nom, sous, p.joue and TURQ or FAIBLE, false, 190)
		local choix = vgui.Create("DComboBox", droite)
		choix:SetFont("Kaven.Petit")
		choix:SetValue("Changer le grade…")
		for g = 1, max do choix:AddChoice(g .. ". " .. noms[g], g, false) end
		choix.OnSelect = function(_, _, _, g)
			if g ~= p.grade then envoyer("grade", m.cmd, p.sid, g) end
		end
		aDroite(droite, choix, 182)
	end
	return "Le grade vient du temps de service : en poser un met son compteur au début de ce grade."
		.. (etat.responsable and "" or " Jusqu'à " .. (noms[max] or "?") .. ".")
end



local function choixJoueurs(parent, sauf)
	local c = vgui.Create("DComboBox", parent)
	c:SetFont("Kaven.Petit")
	c:SetValue("Joueur en ligne…")
	local joueurs = player.GetHumans()
	table.sort(joueurs, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
	for _, p in ipairs(joueurs) do
		if not (sauf and sauf[p:SteamID64()]) then c:AddChoice(p:Nick(), p:SteamID64()) end
	end
	return c
end


local function cibleDe(choix, id)
	local v = string.Trim(IsValid(id) and id:GetValue() or "")
	if v ~= "" then return v, nil end
	if IsValid(choix) then
		local nom, sid = choix:GetSelected()
		if sid then return sid, nom end
	end
end

local FORMS = {}

FORMS.jeu = function(bas, m)
	fen.raison = champ(bas, "Raison du renvoi (facultative), puis « Renvoyer » sur la ligne")
	fen.raison:Dock(FILL)
end

FORMS.noire = function(bas, m)
	local choix = choixJoueurs(bas)
	choix:Dock(LEFT)
	choix:SetWide(170)
	local id = champ(bas, "ou SteamID")
	id:Dock(LEFT)
	id:DockMargin(8, 0, 0, 0)
	id:SetWide(150)
	if fen.cible then
		id:SetValue(fen.cible.sid)
		choix:SetValue(fen.cible.nom or "Joueur")
		fen.cible = nil
	end
	local d = vgui.Create("DComboBox", bas)
	d:SetFont("Kaven.Petit")
	d:Dock(LEFT)
	d:DockMargin(8, 0, 0, 0)
	d:SetWide(118)
	local premier = true
	for _, x in ipairs(LB.Durees) do
		local ok = etat.responsable or (x.s > 0 and x.s <= (etat.maxChef or 0))
		if ok then d:AddChoice(x.nom, x.s, premier) premier = false end
	end
	local go = bouton(bas, "Interdire", ROUGE, true, function() end)
	go:Dock(RIGHT)
	go:SetWide(100)
	local raison = champ(bas, "Raison (obligatoire)")
	raison:Dock(FILL)
	raison:DockMargin(8, 0, 8, 0)
	go.DoClick = function()
		local sid, nom = cibleDe(choix, id)
		local _, s = d:GetSelected()
		local r = string.Trim(raison:GetValue() or "")
		if not sid then notification.AddLegacy("Choisis un joueur ou colle son SteamID.", NOTIFY_ERROR, 4) return end
		if string.len(r) < 3 then notification.AddLegacy("Écris la raison.", NOTIFY_ERROR, 4) return end
		surface.PlaySound("ui/buttonclick.wav")
		envoyer("interdire", m.cmd, sid, s or 3600, r)
		raison:SetValue("")
		id:SetValue("")
	end
end

FORMS.blanche = function(bas, m)
	if etat.responsable and not m.famille then
		local bascule = bouton(bas, m.wl and "Ouvrir à tous" or "Mettre sur liste blanche", m.wl and ROUGE or TURQ, not m.wl, function()
			envoyer("activer", m.cmd, nil, m.wl and "0" or "1")
		end)
		bascule:Dock(LEFT)
		bascule:SetWide(190)
		bascule:DockMargin(0, 0, 8, 0)
	end
	if not (m.wl or etat.responsable) then return end
	local deja = {}
	for _, x in ipairs(m.blanche) do deja[x.sid] = true end
	local choix = choixJoueurs(bas, deja)
	choix:Dock(LEFT)
	choix:SetWide(170)
	local id = champ(bas, "ou SteamID, même hors ligne")
	id:Dock(FILL)
	id:DockMargin(8, 0, 8, 0)
	if etat.responsable then
		local chef = bouton(bas, "Nommer chef", OR, false, function()
			local sid, nom = cibleDe(choix, id)
			if sid then envoyer("chef", m.cmd, sid, "1", nom) id:SetValue("") end
		end)
		chef:Dock(RIGHT)
		chef:SetWide(110)
		chef:DockMargin(8, 0, 0, 0)
	end
	if m.wl then
		local ajouter = bouton(bas, "Inscrire", TURQ, true, function()
			local sid, nom = cibleDe(choix, id)
			if sid then envoyer("ajouter", m.cmd, sid, nil, nom) id:SetValue("") end
		end)
		ajouter:Dock(RIGHT)
		ajouter:SetWide(96)
	end
end

FORMS.grades = function(bas, m)
	local t = vgui.Create("DLabel", bas)
	t:Dock(FILL)
	t:SetFont("Kaven.Petit")
	t:SetTextColor(FAIBLE)
	t:SetText("Choisis le grade sur la ligne du pompier : il change tout de suite, même hors ligne.")
end



construireListe = function()
	if not IsValid(fen) then return end
	fen.liste:Clear()
	local m = metierChoisi()
	if not m then
		fen.titre, fen.sous = "Aucun métier", "Tu ne gères aucun métier."
		return
	end
	if onglet == "grades" and not m.grades then onglet = "jeu" end
	local s = LISTES[onglet](m)
	fen.titre = m.nom
	fen.sous = s or ""
end

local function construireGauche()
	fen.gauche:Clear()
	local cat
	local f = string.lower(filtre)
	for _, x in ipairs(etat.metiers) do
		if f == "" or string.find(string.lower(x.nom), f, 1, true) then
			if x.cat ~= cat and etat.responsable then
				cat = x.cat
				local t = vgui.Create("DLabel", fen.gauche)
				t:Dock(TOP)
				t:DockMargin(4, 6, 0, 4)
				t:SetFont("Kaven.Minuscule")
				t:SetTextColor(TURQ)
				t:SetText(majuscules(cat ~= "" and cat or "Autres"))
			end
			local b = vgui.Create("DButton", fen.gauche)
			b:SetText("")
			b:Dock(TOP)
			b:DockMargin(0, 0, 0, 6)
			b:SetTall(50)
			b.Paint = function(s, w, h)
				local actif = x.cmd == choisi
				draw.RoundedBox(8, 0, 0, w, h, (actif or s:IsHovered()) and CARTE_SURVOL or CARTE)
				local c = Color(x.couleur[1] or 34, x.couleur[2] or 201, x.couleur[3] or 190)
				draw.RoundedBox(2, 8, 12, 4, h - 24, c)
				draw.SimpleText(x.nom, "Kaven.Corps", 22, 17, actif and CRAIE or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local bits = { #x.enJeu .. "/" .. ((x.places or 0) > 0 and tostring(x.places) or "∞") .. " en jeu" }
				if x.wl then bits[#bits + 1] = "liste blanche" end
				if #x.noire > 0 then bits[#bits + 1] = #x.noire .. " interdit" .. (#x.noire > 1 and "s" or "") end
				draw.SimpleText(table.concat(bits, "  ·  "), "Kaven.Minuscule", 22, 35, x.chef and OR or TRES_FAIBLE,
					TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				choisi = x.cmd
				construire()
			end
		end
	end
end

local function construireOnglets()
	fen.onglets:Clear()
	local m = metierChoisi()
	if not m then return end
	for _, o in ipairs(ONGLETS) do
		if not o.pompiers or m.grades then
			local b = vgui.Create("DButton", fen.onglets)
			b:SetText("")
			b:Dock(LEFT)
			b:DockMargin(0, 0, 8, 0)
			b:SetWide(128)
			b.Paint = function(s, w, h)
				local actif = onglet == o.id
				draw.RoundedBox(7, 0, 0, w, h, actif and Color(TURQ.r, TURQ.g, TURQ.b, 40) or (s:IsHovered() and CARTE_SURVOL or CARTE))
				local mm = metierChoisi()
				draw.SimpleText(o.nom .. (mm and ("  " .. nombre(mm, o.id)) or ""), "Kaven.Petit", w / 2, h / 2,
					actif and TURQ or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				surface.PlaySound("ui/buttonclick.wav")
				onglet = o.id
				construire()
			end
		end
	end
end

local function construireBas()
	fen.bas:Clear()
	fen.raison = nil
	local m = metierChoisi()
	if m and FORMS[onglet] then FORMS[onglet](fen.bas, m) end
end


construire = function()
	if not IsValid(fen) then return end
	if #etat.metiers > 0 and not metierChoisi() then choisi = etat.metiers[1].cmd end
	construireGauche()
	construireOnglets()
	construireListe()
	construireBas()
end


local function rafraichir()
	if not IsValid(fen) then return end
	if #etat.metiers > 0 and not metierChoisi() then
		choisi = etat.metiers[1].cmd
		construire()
		return
	end
	construireGauche()
	construireOnglets()
	construireListe()

	if onglet == "blanche" then construireBas() end
end

local function ouvrir()
	if IsValid(fen) then fen:MakePopup() return end
	fen = vgui.Create("DFrame")
	fen:SetSize(math.min(1000, ScrW() - 40), math.min(640, ScrH() - 40))
	fen:Center()
	fen:SetTitle("")
	fen:ShowCloseButton(false)
	fen:SetDraggable(true)
	fen:MakePopup()
	fen.titre, fen.sous = "Listes des métiers", "Chargement…"
	fen.Paint = function(s, w, h)
		draw.RoundedBox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(TURQ)
		surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("LISTES DES MÉTIERS", "Kaven.Minuscule", 20, 26, TURQ, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.titre, "Kaven.Titre", 274, 30, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.sous, "Kaven.Petit", 274, 58, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local x = vgui.Create("DButton", fen)
	x:SetText("")
	x:SetSize(34, 28)
	x:SetPos(fen:GetWide() - 44, 12)
	x.Paint = function(s, w, h)
		draw.SimpleText("X", "Kaven.Petit", w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	x.DoClick = function() fen:Remove() end

	local gauche = vgui.Create("DPanel", fen)
	gauche:Dock(LEFT)
	gauche:SetWide(240)
	gauche:DockMargin(14, 48, 14, 14)
	gauche.Paint = function() end
	local recherche = champ(gauche, "Chercher un métier")
	recherche:Dock(TOP)
	recherche:SetTall(30)
	recherche:DockMargin(0, 0, 0, 8)
	recherche:SetUpdateOnType(true)
	recherche.OnValueChange = function(_, v)
		filtre = string.Trim(v or "")
		construireGauche()
	end
	fen.gauche = vgui.Create("DScrollPanel", gauche)
	fen.gauche:Dock(FILL)

	fen.onglets = vgui.Create("DPanel", fen)
	fen.onglets:Dock(TOP)
	fen.onglets:SetTall(32)
	fen.onglets:DockMargin(0, 80, 14, 8)
	fen.onglets.Paint = function() end

	fen.bas = vgui.Create("DPanel", fen)
	fen.bas:Dock(BOTTOM)
	fen.bas:SetTall(36)
	fen.bas:DockMargin(0, 8, 14, 14)
	fen.bas.Paint = function() end

	fen.liste = vgui.Create("DScrollPanel", fen)
	fen.liste:Dock(FILL)
	fen.liste:DockMargin(0, 0, 14, 0)

	construire()
	envoyer("ouvrir")
end

net.Receive(LB.NetListes, function()
	local taille = net.ReadUInt(16)
	if taille > 60000 then return end
	local brut = util.Decompress(net.ReadData(taille), 600000)
	local t = brut and util.JSONToTable(brut)
	if not istable(t) then return end
	etat.responsable = t.responsable == true
	etat.maxChef = tonumber(t.maxChef) or etat.maxChef
	etat.metiers = istable(t.metiers) and t.metiers or {}
	for _, m in ipairs(etat.metiers) do
		m.enJeu, m.noire, m.blanche = m.enJeu or {}, m.noire or {}, m.blanche or {}
		m.couleur = istable(m.couleur) and m.couleur or {}
	end
	if IsValid(fen) then rafraichir() end
end)


concommand.Add("kaven_listes_menu", function()
	if LB.PeutOuvrirListes(LocalPlayer()) then ouvrir() end
end)

