-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_panneau.lua









local C = KvnDupe.Config
local F = KvnDupe.Format
local D = KvnDupe
local S = D.Style
local Fi = D.Fichiers

local E = S.E




local function empiler(p, margeX, haut, bas, ecart)
	local l = p:GetWide()
	local y = haut
	for _, enfant in ipairs(p:GetChildren()) do
		if enfant:IsVisible() and not enfant.HorsPile then
			enfant:SetPos(margeX, y)
			enfant:SetWide(l - margeX * 2)
			y = y + enfant:GetTall() + (enfant.EcartApres or ecart)
		end
	end
	local voulu = math.max(haut + bas, y - ecart + bas)
	if p:GetTall() ~= voulu then
		p:SetTall(voulu)
		local parent = p:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end


local function carte(parent, numero, titre)
	local p = vgui.Create("Panel", parent)
	p.numero, p.titre = numero, titre
	p.Paint = function(self, l, h)
		S.Boite(E(10), 0, 0, l, h, S.Encre)
		local r = E(20)
		S.Boite(r / 2, E(12), E(11), r, r, S.Lagon)
		S.Texte(tostring(self.numero), "KvnDupe.Touche", E(12) + r / 2, E(11) + E(2), S.Noir, TEXT_ALIGN_CENTER)
		S.Texte(self.titre, "KvnDupe.Fort", E(12) + r + E(8), E(11), S.Craie)
		if self.Droite then
			local t = self.Droite(self)
			if t then S.Texte(t, "KvnDupe.Petit", l - E(12), E(13), S.Craie66, TEXT_ALIGN_RIGHT) end
		end
	end
	p.PerformLayout = function(self) empiler(self, E(12), E(42), E(12), E(8)) end
	return p
end


local function rangee(parent, part)
	local p = vgui.Create("Panel", parent)
	p:SetTall(E(32))
	p.PerformLayout = function(self, l, h)
		local enfants = self:GetChildren()
		local a, b = enfants[1], enfants[2]
		if not a then return end
		if not b then a:SetPos(0, 0) a:SetSize(l, h) return end
		local la = math.floor((l - E(6)) * (part or 0.5))
		a:SetPos(0, 0) a:SetSize(la, h)
		b:SetPos(la + E(6), 0) b:SetSize(l - la - E(6), h)
	end
	return p
end


local function texte(parent, hauteur, peindre)
	local p = vgui.Create("Panel", parent)
	p:SetTall(hauteur)
	p.Paint = peindre
	return p
end



local function paragraphe(parent, lire, couleur, lignesMax, lignesFixes)
	local p = vgui.Create("Panel", parent)
	local hl = E(16)
	p.lignes = {}
	p:SetTall(hl * (lignesFixes or 1))
	p.Think = function(self)
		local t, l = lire(), self:GetWide() - (self.retrait or 0) * 2
		if t == self.texte and l == self.largeur then return end
		self.texte, self.largeur = t, l
		local lignes = S.Envelopper(t, "KvnDupe.Petit", l)
		if lignesMax and #lignes > lignesMax then
			local reste = table.concat(lignes, " ", lignesMax)
			for i = #lignes, lignesMax, -1 do lignes[i] = nil end
			lignes[lignesMax] = S.Tronquer(reste, "KvnDupe.Petit", l)
		end
		self.lignes = lignes
		local h = hl * (lignesFixes or math.max(1, #lignes))
		if self:GetTall() ~= h then
			self:SetTall(h)
			local parentP = self:GetParent()
			if IsValid(parentP) then parentP:InvalidateLayout() end
		end
	end
	p.Paint = function(self)
		local c = isfunction(couleur) and couleur() or couleur or S.Craie66
		for i, ligne in ipairs(self.lignes) do S.Texte(ligne, "KvnDupe.Petit", self.retrait or 0, (i - 1) * hl, c) end
	end
	return p
end

local function bouton(parent, libelle, genre, action)
	local b = vgui.Create("KvnDupeBouton", parent)
	b:Regler(libelle, genre, action)
	return b
end



local LIGNE = {}

function LIGNE:Init()
	self:SetTall(E(46))
	self:SetCursor("hand")
	self.mode = "lire"

	self.ren = bouton(self, "Renommer", "discret", function() self:Mode("renommer") end)
	self.sup = bouton(self, "Supprimer", "danger", function() self:Mode("supprimer") end)
	self.ren.police, self.sup.police = "KvnDupe.Petit", "KvnDupe.Petit"

	self.champ = vgui.Create("KvnDupeChamp", self)
	self.champ.OnEnter = function() self:Valider() end
	self.oui = bouton(self, "OK", "principal", function() self:Valider() end)
	self.non = bouton(self, "Annuler", "second", function() self:Mode("lire") end)
	self:Mode("lire")
end

function LIGNE:Mode(mode)
	self.mode = mode
	self.depuis = RealTime()
	local lire = mode == "lire"

	self.survol = false
	self.ren:SetVisible(false)
	self.sup:SetVisible(false)
	self.champ:SetVisible(mode == "renommer")
	self.oui:SetVisible(not lire)
	self.non:SetVisible(not lire)
	self.oui.texte = mode == "supprimer" and "Supprimer" or "OK"
	self.oui.genre = mode == "supprimer" and "danger" or "principal"
	if mode == "renommer" and self.e then
		self.champ:SetText(self.e.nom)
		self.champ:RequestFocus()
		self.champ:SelectAllText()
	end
	self:InvalidateLayout()
end

function LIGNE:Think()
	local survol = self.mode == "lire" and (self:IsHovered() or self:IsChildHovered())
	if survol == self.survol then return end
	self.survol = survol
	self.ren:SetVisible(survol)
	self.sup:SetVisible(survol)
end

function LIGNE:Valider()
	if not self.e then return end
	if self.mode == "supprimer" then
		Fi.Supprimer(self.e.fichier)
		if self.Retour then self.Retour("Construction supprimée.", false) end
	elseif self.mode == "renommer" then
		local ok, res = Fi.Renommer(self.e.fichier, self.champ:GetText())
		if self.Retour then self.Retour(ok and "Construction renommée." or res, not ok) end
		if not ok then return end
	end
	self:Mode("lire")
end

function LIGNE:PerformLayout(l, h)
	local m = E(8)
	if self.mode == "lire" then
		local hb = E(20)
		local ls = S.Largeur("Supprimer", "KvnDupe.Petit") + E(12)
		local lr = S.Largeur("Renommer", "KvnDupe.Petit") + E(12)
		self.sup:SetSize(ls, hb)
		self.ren:SetSize(lr, hb)
		self.sup:SetPos(l - m - ls, h - hb - E(4))
		self.ren:SetPos(l - m - ls - lr - E(2), h - hb - E(4))
		return
	end
	local hb = E(26)
	local lo = (self.mode == "supprimer" and S.Largeur("Supprimer", "KvnDupe.Fort") or S.Largeur("OK", "KvnDupe.Fort")) + E(18)
	local ln = S.Largeur("Annuler", "KvnDupe.Fort") + E(18)
	local y = math.floor((h - hb) / 2)
	self.non:SetSize(ln, hb)
	self.oui:SetSize(lo, hb)
	self.non:SetPos(l - m - ln, y)
	self.oui:SetPos(l - m - ln - E(4) - lo, y)
	self.champ:SetSize(l - m * 2 - ln - lo - E(10), hb)
	self.champ:SetPos(m, y)
end

function LIGNE:OnMousePressed(code)
	if code ~= MOUSE_LEFT or self.mode ~= "lire" or not self.e then return end
	surface.PlaySound("ui/buttonclick.wav")
	local ok, raison = Fi.Ouvrir(self.e.fichier)
	if self.Retour then
		if ok then self.Retour("Envoi de « " .. self.e.nom .. " » au serveur...", false) else self.Retour(raison, true) end
	end
end

function LIGNE:Paint(l, h)
	local e = self.e
	if not e then return end
	local enMain = D.PresseNom == e.fichier
	local survol = self.survol
	if enMain or survol or self.mode ~= "lire" then
		S.Boite(E(8), 0, 0, l, h, enMain and S.Piste or S.EncreProfond)
	end
	if self.mode == "renommer" then return end
	local m = E(8)
	if self.mode == "supprimer" then
		S.Texte(self.tSuppr or "", "KvnDupe.Texte", m, math.floor((h - E(18)) / 2), S.Craie)
		return
	end
	S.Texte(self.tNom or "", "KvnDupe.Fort", m, E(5), S.Craie)
	S.Texte((survol and self.tMetaCourt or self.tMeta) or "", "KvnDupe.Petit", m, E(25), self.autreCarte and S.Or or S.Craie66)
	if enMain then S.Texte("En main", "KvnDupe.Petit", l - m, E(7), S.Lagon, TEXT_ALIGN_RIGHT) end
end


function LIGNE:Montrer(e, largeur)
	self.e = e
	self.autreCarte = e.carte ~= "" and e.carte ~= string.lower(game.GetMap())
	self.tNom = S.Tronquer(e.nom, "KvnDupe.Fort", largeur - E(80))
	local meta = e.objets .. (e.objets > 1 and " objets" or " objet")
	self.tMetaCourt = meta
	if self.autreCarte then
		meta = meta .. " · autre carte"
	elseif e.modifie and e.modifie > 0 then
		meta = meta .. " · " .. os.date("%d/%m à %H:%M", e.modifie)
	end
	self.tMeta = S.Tronquer(meta, "KvnDupe.Petit", largeur - E(16))
	self.tSuppr = S.Tronquer("Supprimer « " .. e.nom .. " » ?", "KvnDupe.Texte", largeur - E(170))
end

vgui.Register("KvnDupeLigne", LIGNE, "Panel")



local function construire(racine)
	local message = { texte = "", erreur = false, t = -100 }
	local function retour(t, erreur)
		message.texte, message.erreur, message.t = t or "", erreur and true or false, RealTime()
	end

	racine.Paint = function(self, l, h) S.Boite(E(12), 0, 0, l, h, S.EncreProfond) end
	racine.PerformLayout = function(self) empiler(self, E(8), E(8), E(8), E(8)) end


	local props, propsCle = "", nil
	texte(racine, E(30), function(self, l, h)
		S.Texte("Duplicateur", "KvnDupe.Titre", E(6), E(2), S.Craie)
		local restantes, poses = D.PlacesRestantes()
		local cle = restantes and (poses * 100000 + D.Joueur.limite) or -1
		if cle ~= propsCle then
			propsCle = cle
			props = restantes and (poses .. " / " .. D.Joueur.limite .. " props") or "Props sans limite"
		end
		S.Texte(props, "KvnDupe.Petit", l - E(6), E(8), restantes == 0 and S.Corail or S.Craie66, TEXT_ALIGN_RIGHT)
	end).EcartApres = E(2)



	local function dernierMessage()
		local maintenant = RealTime()
		if maintenant - message.t < 6 and message.t >= D.Message.t then return message.texte, message.erreur, true end
		if maintenant - D.Message.t < 6 then return D.Message.texte, D.Message.erreur, true end
		return "Copie, enregistre, recolle.", false, false
	end
	local msg = paragraphe(racine, function() return (dernierMessage()) end, function()
		local _, erreur, frais = dernierMessage()
		return erreur and S.Corail or (frais and S.Menthe or S.Craie46)
	end, 2, 2)
	msg.retrait = E(6)


	local c1 = carte(racine, 1, "Copier")
	local modes = rangee(c1)
	local bVise = bouton(modes, "Objet visé", "second", function() D.Regler("mode", 0) end)
	bVise.Choisi = function() return not D.ModeZone() end
	local bZone = bouton(modes, "Zone (cercle)", "second", function() D.Regler("mode", 1) end)
	bZone.Choisi = function() return D.ModeZone() end

	paragraphe(c1, function()
		if D.ModeZone() then
			return "Vise le sol puis clic droit : tout ce qui est à toi dans le cercle est copié, à tous les étages."
		end
		return "Clic droit sur un de tes objets : il est copié avec tout ce qui lui est soudé."
	end)


	local rayon = vgui.Create("KvnDupeCurseur", c1)
	rayon:Regler("Taille du cercle", "rayon", C.RayonMin, C.RayonMax, C.RayonPas, C.RayonDefaut)
	local zoneVue = nil
	c1.Think = function(self)
		local zone = D.ModeZone()
		if zone ~= zoneVue then
			zoneVue = zone
			rayon:SetVisible(zone)
			self:InvalidateLayout()
		end
	end

	bouton(c1, "Copier tout ce qui est à moi", "second", function()
		D.Action(1)
		retour("Demande envoyée : garde le duplicateur en main.", false)
	end)


	local c2 = carte(racine, 2, "En main")
	local enMain = { cle = nil, l1 = "", l2 = "" }
	texte(c2, E(38), function(self, l, h)
		local c = D.Presse
		local cle = c and (D.Version .. (D.PresseNom or "")) or false
		if enMain.cle ~= cle or enMain.largeur ~= l then
			enMain.cle, enMain.largeur = cle, l
			if c then
				enMain.l1 = S.Tronquer(c.nom ~= "" and c.nom or "Copie non enregistrée", "KvnDupe.Fort", l)
				local t = #c.objets .. (#c.objets > 1 and " objets" or " objet")
				if #c.liaisons > 0 then t = t .. " · " .. #c.liaisons .. (#c.liaisons > 1 and " liaisons" or " liaison") end
				if c.carte ~= "" and c.carte ~= string.lower(game.GetMap()) then t = t .. " · copiée sur une autre carte" end
				enMain.l2 = S.Tronquer(t, "KvnDupe.Petit", l)
			else
				enMain.l1 = "Rien en main"
				enMain.l2 = S.Tronquer("Copie une construction, ou ouvres-en une plus bas.", "KvnDupe.Petit", l)
			end
		end
		S.Texte(enMain.l1, "KvnDupe.Fort", 0, 0, c and (D.PresseNom and S.Craie or S.Or) or S.Craie46)
		S.Texte(enMain.l2, "KvnDupe.Petit", 0, E(20), S.Craie66)
	end)

	local sauver = rangee(c2, 0.54)
	local nom = vgui.Create("KvnDupeChamp", sauver)
	nom.invite = "Son nom"
	nom:SetMaximumCharCount(C.NomMax)
	local confirme = 0
	local bSauver
	local function enregistrer()
		local n = nom:GetText()
		if Fi.Existe(n) and (F.NomFichier(n) .. ".txt") ~= D.PresseNom and RealTime() > confirme then
			confirme = RealTime() + 4
			retour("Ce nom existe déjà : clique encore pour le remplacer.", true)
			return
		end
		confirme = 0
		local ok, res = Fi.Enregistrer(n)
		retour(ok and ("Enregistrée : « " .. F.Texte(n, C.NomMax) .. " »") or res, not ok)
	end
	bSauver = bouton(sauver, "Enregistrer", "principal", enregistrer)
	bSauver.Permis = function() return D.Presse ~= nil and F.NomFichier(nom:GetText()) ~= "" end
	bSauver.Think = function(self)
		local t = RealTime() < confirme and "Remplacer ?" or "Enregistrer"
		if self.texte ~= t then self.texte = t end
	end
	nom.OnEnter = function() if bSauver:Actif() then enregistrer() end end

	local bVider = bouton(c2, "Vider ce que j'ai en main", "discret", function() D.Action(2) end)
	bVider.Permis = function() return D.Presse ~= nil and D.Progres == nil end
	bVider:SetTall(E(26))


	local c3 = carte(racine, 3, "Coller")
	vgui.Create("KvnDupeBascule", c3):Regler("Refaire les soudures", "liaisons")
	local origine = vgui.Create("KvnDupeBascule", c3):Regler("À l'endroit d'origine", "origine")
	origine.Permis = function() return D.AOrigine(D.Presse) end
	local libre = function() return not (D.Lire("origine") ~= 0 and D.AOrigine(D.Presse)) end
	local reglages = {
		{ "Hauteur", "hauteur", -C.HauteurReglageMax, C.HauteurReglageMax, 1, "" },
		{ "Rotation", "rotation", -180, 180, 1, "°" },
		{ "Pencher en avant / en arrière", "tangage", -180, 180, 1, "°", true },
		{ "Pencher à gauche / à droite", "roulis", -180, 180, 1, "°", true },
	}


	local pencher = D.Lire("tangage") ~= 0 or D.Lire("roulis") ~= 0
	local penches = {}
	for _, r in ipairs(reglages) do
		local cu = vgui.Create("KvnDupeCurseur", c3)
		cu:Regler(r[1], r[2], r[3], r[4], r[5], 0, r[6])
		cu.Permis = libre
		if r[7] then
			penches[#penches + 1] = cu
			cu:SetVisible(pencher)
		end
	end
	local bas = rangee(c3, 0.38)
	bas:SetTall(E(26))
	local bPencher = bouton(bas, "Pencher", "discret", function(self)
		pencher = not pencher
		for _, cu in ipairs(penches) do cu:SetVisible(pencher) end
		c3:InvalidateLayout()
	end)
	bPencher.Choisi = function() return pencher end
	local bZero = bouton(bas, "Remettre à zéro", "discret", function()
		for _, r in ipairs(reglages) do D.Regler(r[2], 0) end
	end)
	bPencher.police, bZero.police = "KvnDupe.Texte", "KvnDupe.Texte"


	local c4 = carte(racine, 4, "Mes constructions")
	local nombre = 0
	c4.Droite = function() return nombre > 0 and tostring(nombre) or nil end
	local cherche = vgui.Create("KvnDupeChamp", c4)
	cherche.invite = "Chercher"
	cherche:SetTall(E(28))

	local texteVide = ""
	local vide = paragraphe(c4, function() return texteVide end)

	local liste = vgui.Create("DScrollPanel", c4)
	local barre = liste:GetVBar()
	barre:SetWide(E(6))
	barre:SetHideButtons(true)
	barre.Paint = function() end
	barre.btnGrip.Paint = function(self, l, h) S.Boite(l / 2, 0, 0, l, h, S.Piste) end

	local lignes = {}
	local function remplir()
		if not IsValid(liste) then return end
		local tout = Fi.Lister()
		local filtre = F.NomFichier(cherche:GetText())
		local montrees = {}
		for _, e in ipairs(tout) do
			if filtre == "" or string.find(F.NomFichier(e.nom), filtre, 1, true) or string.find(e.fichier, filtre, 1, true) then
				montrees[#montrees + 1] = e
			end
		end
		nombre = #tout
		local largeur = math.max(E(160), liste:GetWide() - E(8))
		for i, e in ipairs(montrees) do
			local li = lignes[i]
			if not IsValid(li) then
				li = vgui.Create("KvnDupeLigne", liste)
				li:Dock(TOP)
				li:DockMargin(0, 0, E(8), E(2))
				li.Retour = retour
				lignes[i] = li
			end
			li:SetVisible(true)
			li:Mode("lire")
			li:Montrer(e, largeur)
		end
		for i = #montrees + 1, #lignes do
			if IsValid(lignes[i]) then lignes[i]:Remove() end
			lignes[i] = nil
		end

		local aucune = #montrees == 0
		vide:SetVisible(aucune)
		liste:SetVisible(not aucune)
		if aucune then
			if #tout == 0 then
				texteVide = "Aucune construction enregistrée. Copie une construction, donne-lui un nom dans la carte 2, puis clique sur Enregistrer."
			else
				texteVide = "Aucune construction ne porte ce nom."
			end
		end
		liste:SetTall(math.min(#montrees, 6) * (E(46) + E(2)) + (#montrees > 6 and E(20) or 0))
		c4:InvalidateLayout()
		liste:InvalidateLayout()
	end
	cherche.OnValueChange = function() remplir() end
	local defilant = vgui.GetControlTable("DScrollPanel")
	liste.PerformLayout = function(self, l, h)
		if defilant and defilant.PerformLayout then defilant.PerformLayout(self, l, h) end
		if self.largeurVue ~= l then
			self.largeurVue = l
			timer.Simple(0, remplir)
		end
	end

	hook.Add("KvnDupe_FichiersChanges", racine, remplir)
	hook.Add("KvnDupe_PresseChange", racine, function()
		local c = D.Presse
		if c and IsValid(nom) and not nom:HasFocus() then nom:SetText(c.nom or "") end
	end)
	hook.Add("OnSpawnMenuOpen", racine, function()
		D.Action(3)
		if Fi.Change() then remplir() end
	end)

	if D.Presse and D.Presse.nom then nom:SetText(D.Presse.nom) end
	remplir()
end


function D.Panneau(cp)
	if cp.ClearControls then cp:ClearControls() end
	local racine = vgui.Create("Panel", cp)
	racine:SetTall(E(400))
	construire(racine)
	if cp.AddPanel then cp:AddPanel(racine) elseif cp.AddItem then cp:AddItem(racine) end
	D.PanneauOuvert = racine
	return racine
end

