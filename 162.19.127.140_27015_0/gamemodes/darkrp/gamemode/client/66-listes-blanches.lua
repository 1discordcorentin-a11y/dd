-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/66-listes-blanches.lua




local LB = KAVEN.ListeBlanche
local C = KAVEN.Charte

local FOND = Color(10, 31, 38, 245)
local CARTE = Color(15, 42, 51, 255)
local CARTE_SURVOL = Color(22, 58, 70, 255)
local TURQ = C.Turquoise
local CRAIE = C.Craie
local FAIBLE = C.CraieFaible
local TRES_FAIBLE = C.CraieTresFaible
local OR = C.Etincelle
local ROUGE = C.Alerte

local etat = { admin = false, metiers = {} }
local choisi
local fen

local function envoyer(action, cmd, cible, valeur, nom)
	net.Start(LB.Net)
	net.WriteUInt(LB.Actions[action], 3)
	net.WriteString(cmd or "")
	net.WriteString(cible or "")
	net.WriteBool(valeur == true)
	net.WriteString(nom or "")
	net.SendToServer()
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

local function metierChoisi()
	for _, m in ipairs(etat.metiers) do
		if m.cmd == choisi then return m end
	end
end

local construire

local function ligneMembre(parent, m, membre)
	local l = vgui.Create("DPanel", parent)
	l:Dock(TOP)
	l:DockMargin(0, 0, 0, 6)
	l:SetTall(48)
	l.Paint = function(s, w, h)
		draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and CARTE_SURVOL or CARTE)
		local x = 14
		draw.SimpleText(membre.nom ~= "" and membre.nom or "Joueur inconnu", "Kaven.Corps", x, 15, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local etiquette = membre.joue and "en jeu dans la famille" or (membre.enLigne and "en ligne" or "hors ligne")
		draw.SimpleText(membre.sid .. "  ·  " .. etiquette, "Kaven.Minuscule", x, 34,
			membre.enLigne and FAIBLE or TRES_FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if membre.chef then
			surface.SetFont("Kaven.Corps")
			local lx = x + surface.GetTextSize(membre.nom ~= "" and membre.nom or "Joueur inconnu") + 12
			draw.RoundedBox(6, lx, 6, 46, 18, Color(OR.r, OR.g, OR.b, 46))
			draw.SimpleText("CHEF", "Kaven.Minuscule", lx + 23, 15, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	local droite = vgui.Create("DPanel", l)
	droite:Dock(RIGHT)
	droite:DockMargin(0, 9, 10, 9)
	droite:SetWide(etat.admin and 196 or 92)
	droite.Paint = function() end
	local retirer = bouton(droite, "Retirer", ROUGE, false, function()
		envoyer("retirer", m.cmd, membre.sid)
	end)
	retirer:Dock(RIGHT)
	retirer:SetWide(88)


	retirer:SetEnabled((etat.admin or not membre.chef) and not m.recruteur)
	if etat.admin then
		local chef = bouton(droite, membre.chef and "Plus chef" or "Nommer chef", OR, false, function()
			envoyer("chef", m.cmd, membre.sid, not membre.chef)
		end)
		chef:Dock(RIGHT)
		chef:DockMargin(0, 0, 8, 0)
		chef:SetWide(100)
	end
end

construire = function()
	if not IsValid(fen) then return end
	fen.gauche:Clear()
	fen.liste:Clear()

	if #etat.metiers == 0 then
		fen.titre, fen.sous = "Aucune famille", "Aucun métier n'est sur liste blanche, ou tu n'en gères aucun."
		return
	end
	if not metierChoisi() then choisi = etat.metiers[1].cmd end
	local m = metierChoisi()

	for _, x in ipairs(etat.metiers) do
		local b = vgui.Create("DButton", fen.gauche)
		b:SetText("")
		b:Dock(TOP)
		b:DockMargin(0, 0, 0, 6)
		b:SetTall(54)
		b.Paint = function(s, w, h)
			local actif = x.cmd == choisi
			draw.RoundedBox(8, 0, 0, w, h, (actif or s:IsHovered()) and CARTE_SURVOL or CARTE)
			local c = Color(x.couleur[1] or 244, x.couleur[2] or 154, x.couleur[3] or 193)
			draw.RoundedBox(2, 8, 12, 4, h - 24, c)
			draw.SimpleText(x.nom, "Kaven.Corps", 22, 18, actif and CRAIE or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("%d inscrit%s  ·  %d/%s en jeu", #x.membres, #x.membres > 1 and "s" or "",
				x.joueurs or 0, (x.places or 0) > 0 and tostring(x.places) or "∞"), "Kaven.Minuscule", 22, 37, TRES_FAIBLE,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			choisi = x.cmd
			construire()
		end
	end

	fen.titre = m.nom




	local places = (m.places or 0) > 0 and (m.places .. " places du F4") or "places du F4"
	fen.sous = #m.membres == 0 and "Personne n'est encore inscrit : ajoute les membres de la famille en bas."
		or ("Pas de limite d'inscrits : les " .. places .. ", c'est en jeu en même temps.")
	for _, membre in ipairs(m.membres) do ligneMembre(fen.liste, m, membre) end


	local deja = {}
	for _, membre in ipairs(m.membres) do deja[membre.sid] = true end
	fen.choix:Clear()
	fen.choix:SetValue("Choisir un joueur en ligne…")
	local joueurs = player.GetHumans()
	table.sort(joueurs, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
	for _, p in ipairs(joueurs) do
		if not deja[p:SteamID64()] then fen.choix:AddChoice(p:Nick(), p:SteamID64()) end
	end
end

local function ouvrir()
	if IsValid(fen) then fen:MakePopup() return end
	fen = vgui.Create("DFrame")
	fen:SetSize(math.min(820, ScrW() - 40), math.min(560, ScrH() - 40))
	fen:Center()
	fen:SetTitle("")
	fen:ShowCloseButton(false)
	fen:SetDraggable(true)
	fen:MakePopup()
	fen.titre, fen.sous = "Listes blanches", "Chargement…"
	fen.Paint = function(s, w, h)
		draw.RoundedBox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(TURQ)
		surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("LISTES BLANCHES", "Kaven.Minuscule", 20, 26, TURQ, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.titre, "Kaven.Titre", 254, 30, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.sous, "Kaven.Petit", 254, 58, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local x = vgui.Create("DButton", fen)
	x:SetText("")
	x:SetSize(34, 28)
	x:SetPos(fen:GetWide() - 44, 12)
	x.Paint = function(s, w, h)
		draw.SimpleText("X", "Kaven.Petit", w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	x.DoClick = function() fen:Remove() end

	fen.gauche = vgui.Create("DScrollPanel", fen)
	fen.gauche:Dock(LEFT)
	fen.gauche:SetWide(220)
	fen.gauche:DockMargin(14, 52, 14, 14)

	local bas = vgui.Create("DPanel", fen)
	bas:Dock(BOTTOM)
	bas:SetTall(40)
	bas:DockMargin(0, 8, 14, 14)
	bas.Paint = function() end

	fen.choix = vgui.Create("DComboBox", bas)
	fen.choix:Dock(LEFT)
	fen.choix:SetWide(220)
	fen.choix:SetFont("Kaven.Petit")
	fen.choix.OnSelect = function(_, _, nom, sid)
		local m = metierChoisi()
		if m then envoyer("ajouter", m.cmd, sid, nil, nom) end
	end

	local champ = vgui.Create("DTextEntry", bas)
	champ:Dock(FILL)
	champ:DockMargin(8, 0, 8, 0)
	champ:SetFont("Kaven.Petit")
	champ:SetPlaceholderText("ou son SteamID (7656119… ou STEAM_0:…), même hors ligne")

	local ajouter = bouton(bas, "Ajouter", TURQ, true, function()
		local m = metierChoisi()
		local v = string.Trim(champ:GetValue() or "")
		if m and v ~= "" then
			envoyer("ajouter", m.cmd, v)
			champ:SetValue("")
		end
	end)
	ajouter:Dock(RIGHT)
	ajouter:SetWide(110)
	champ.OnEnter = ajouter.DoClick

	fen.liste = vgui.Create("DScrollPanel", fen)
	fen.liste:Dock(FILL)
	fen.liste:DockMargin(0, 80, 14, 0)

	construire()


	envoyer("ouvrir")
end

net.Receive(LB.Net, function()
	local taille = net.ReadUInt(16)
	if taille > 60000 then return end
	local brut = util.Decompress(net.ReadData(taille), 400000)
	local t = brut and util.JSONToTable(brut)
	if not istable(t) then return end
	etat.admin = t.admin == true
	etat.metiers = istable(t.metiers) and t.metiers or {}
	if IsValid(fen) then construire() end
end)


concommand.Add("kaven_wl_menu", function()
	if LB.PeutOuvrir(LocalPlayer()) then ouvrir() end
end)

