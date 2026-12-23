-- oink.industries
-- lua source: addons/kvn_tpe/lua/kvn_tpe/cl_fenetres.lua







local T = KvnTPE
local C = T.Config
local S = T.Style
local E = S.E


for _, cle in ipairs({ "FenSaisie", "FenDemande", "FenHisto" }) do
	if IsValid(T[cle]) then T[cle]:Remove() end
	T[cle] = nil
end



local BOUTON = {}

function BOUTON:Init()
	self:SetText("")
	self:SetCursor("hand")
	self.texte, self.genre, self.police = "", "second", "KvnTPE.Fort"
end

function BOUTON:Regler(texte, genre, action, police)
	self.texte, self.genre = texte, genre or self.genre
	if police then self.police = police end
	self.DoClick = function()
		if not self:Actif() then return end
		S.Son(self.son or "clic")
		action(self)
	end
	return self
end

function BOUTON:Actif()
	return self.Permis == nil or self.Permis(self) == true
end

function BOUTON:Paint(l, h)
	local actif = self:Actif()
	local survol = actif and self:IsHovered()
	local fond, texte = survol and S.PisteClaire or S.Piste, S.Craie
	if self.genre == "principal" then
		fond, texte = survol and S.Menthe or S.Lagon, S.Noir
	elseif self.genre == "touche" then
		fond = survol and S.PisteClaire or S.EncreProfond
	end
	if not actif then fond, texte = S.Piste, S.Craie46 end
	S.Boite(E(8), 0, 0, l, h, fond)
	local t = self.Texte and self.Texte(self) or self.texte
	S.Texte(t, self.police, l / 2, (h - S.Hauteur(self.police)) / 2, texte, TEXT_ALIGN_CENTER)
	return true
end

vgui.Register("KvnTPEBouton", BOUTON, "DButton")

local function bouton(parent, texte, genre, action, police)
	return vgui.Create("KvnTPEBouton", parent):Regler(texte, genre, action, police)
end


local function echapFerme(panneau)
	if input.IsKeyDown(KEY_ESCAPE) then
		if gui.IsGameUIVisible() then gui.HideGameUI() end
		panneau:Remove()
		return true
	end
	return false
end



local CHIFFRES_MAX = string.len(tostring(C.MontantMax))
local TOUCHES = {
	[KEY_0] = "0", [KEY_1] = "1", [KEY_2] = "2", [KEY_3] = "3", [KEY_4] = "4", [KEY_5] = "5", [KEY_6] = "6",
	[KEY_7] = "7", [KEY_8] = "8", [KEY_9] = "9", [KEY_PAD_0] = "0", [KEY_PAD_1] = "1", [KEY_PAD_2] = "2",
	[KEY_PAD_3] = "3", [KEY_PAD_4] = "4", [KEY_PAD_5] = "5", [KEY_PAD_6] = "6", [KEY_PAD_7] = "7", [KEY_PAD_8] = "8",
	[KEY_PAD_9] = "9",
}

function T.OuvrirSaisie()
	if IsValid(T.FenSaisie) then T.FenSaisie:Remove() end
	local f = vgui.Create("EditablePanel")
	T.FenSaisie = f
	local l, h = E(340), E(486)
	f:SetSize(l, h)
	f:Center()
	f:MakePopup()

	local chiffres = T.Montant(T.Saisie.montant) and tostring(T.Saisie.montant) or ""
	local alerte = { texte = "", t = -10 }
	local affiche = { c = nil, texte = "" }

	local function montant() return tonumber(chiffres) end
	local function dire(t) alerte.texte, alerte.t = t, RealTime() end
	local function taper(c)
		if c == "<" then
			chiffres = string.sub(chiffres, 1, -2)
		elseif c == "C" then
			chiffres = ""
		else
			if chiffres == "" and c == "0" then return end
			local essai = chiffres .. c
			if #essai > CHIFFRES_MAX or tonumber(essai) > C.MontantMax then
				dire(T.Argent(C.MontantMax) .. " au plus.")
				S.Son("refus")
				return
			end
			chiffres = essai
		end
		S.Son("touche")
	end

	local libelle = vgui.Create("DTextEntry", f)
	libelle:SetFont("KvnTPE.Texte")
	libelle:SetPaintBackground(false)
	libelle:SetTextColor(S.Craie)
	libelle:SetCursorColor(S.Menthe)
	libelle:SetHighlightColor(Color(34, 201, 190, 110))
	libelle:SetText(T.Saisie.libelle or "")
	libelle:SetUpdateOnType(true)
	libelle:SetMaximumCharCount(C.LibelleMax)
	libelle.Paint = function(self, pl, ph)
		S.Boite(E(6), 0, 0, pl, ph, self:HasFocus() and S.Lagon or S.Piste)
		S.Boite(E(5), 1, 1, pl - 2, ph - 2, S.Noir)
		if self:GetText() == "" and not self:HasFocus() then
			S.Texte("Libellé (facultatif)", "KvnTPE.Texte", E(9), (ph - S.Hauteur("KvnTPE.Texte")) / 2, S.Craie46)
		end
		self:DrawTextEntryText(S.Craie, self:GetHighlightColor(), self:GetCursorColor())
	end

	local m = E(18)
	local ecranH = E(130)
	libelle:SetPos(m + E(10), m + E(48) + ecranH - E(46))
	libelle:SetSize(l - (m + E(10)) * 2, E(32))

	local function valider()
		local v = T.Montant(montant())
		if not v then
			dire("Saisis un montant.")
			S.Son("refus")
			return
		end
		T.Saisie.montant = v
		T.Saisie.libelle = T.Libelle(libelle:GetText())
		S.Son("clic")
		f:Remove()
	end
	libelle.OnEnter = function() valider() end


	local pave = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "<" }
	local py = m + E(48) + ecranH + E(14)
	local ecart = E(8)
	local tl = math.floor((l - m * 2 - ecart * 2) / 3)
	local th = E(44)
	for i, c in ipairs(pave) do
		local col, lig = (i - 1) % 3, math.floor((i - 1) / 3)
		local nom = c == "<" and "Effacer" or (c == "C" and "Vider" or c)
		local b = bouton(f, nom, "touche", function() taper(c) f:RequestFocus() end, (c == "<" or c == "C") and "KvnTPE.Fort" or "KvnTPE.Pave")
		b.son = "none"
		b:SetPos(m + col * (tl + ecart), py + lig * (th + ecart))
		b:SetSize(tl, th)
	end
	local by = py + 4 * (th + ecart) + E(6)
	local ba = bouton(f, "Annuler", "second", function() f:Remove() end)
	ba:SetPos(m, by)
	ba:SetSize(math.floor((l - m * 2 - ecart) * 0.4), E(40))
	local bv = bouton(f, "Valider", "principal", function() valider() end)
	bv:SetPos(m + ba:GetWide() + ecart, by)
	bv:SetSize(l - m * 2 - ba:GetWide() - ecart, E(40))
	bv.Permis = function() return T.Montant(montant()) ~= nil end

	f.OnKeyCodePressed = function(self, code)
		if TOUCHES[code] then taper(TOUCHES[code])
		elseif code == KEY_BACKSPACE then taper("<")
		elseif code == KEY_DELETE then taper("C")
		elseif code == KEY_ENTER or code == KEY_PAD_ENTER then valider()
		end
	end
	f.OnMousePressed = function(self) self:RequestFocus() end
	f.Think = function(self) echapFerme(self) end

	f.Paint = function(self, pl, ph)
		S.Carte(E(16), 0, 0, pl, ph, S.Encre)
		S.Texte("Encaisser par carte", "KvnTPE.Titre", m, m, S.Craie)

		local ex, ey, el = m, m + E(40), pl - m * 2
		S.Boite(E(10), ex, ey, el, ecranH, S.Ecran)
		local v = montant()
		if affiche.c ~= chiffres then
			affiche.c = chiffres
			affiche.texte = v and T.Argent(v) or "0 $"
		end
		S.Texte(affiche.texte, "KvnTPE.Montant", ex + el - E(12), ey + E(12), v and S.Or or S.Craie46, TEXT_ALIGN_RIGHT)
		if RealTime() - alerte.t < 3 then
			S.Texte(alerte.texte, "KvnTPE.Petit", ex + E(12), ey + E(14), S.Corail)
		end
	end

	f:RequestFocus()
	return f
end



function T.FermerDemande()
	if IsValid(T.FenDemande) then T.FenDemande:Remove() end
	T.FenDemande = nil
end


local function soldeBanque()
	local ply = LocalPlayer()
	if not IsValid(ply) or not isfunction(ply.SlownLS_ATM_Balance) then return nil end
	local ok, v = pcall(ply.SlownLS_ATM_Balance, ply)
	return ok and tonumber(v) or nil
end

function T.OuvrirDemande(d)
	T.FermerDemande()
	local f = vgui.Create("EditablePanel")
	T.FenDemande = f
	local l, h = E(420), E(262)
	f:SetSize(l, h)
	f:SetPos(math.floor((ScrW() - l) / 2), math.floor(ScrH() * 0.56))
	f:MakePopup()
	f:SetKeyboardInputEnabled(false)

	local m = E(20)
	local qui = d.vendeur .. (d.metier ~= "" and ("  ·  " .. d.metier) or "")
	local quiCourt = S.Tronquer(qui, "KvnTPE.Fort", l - m * 2)
	local montant = T.Argent(d.montant)
	local pour = d.libelle ~= "" and S.Tronquer(d.libelle, "KvnTPE.Texte", l - m * 2) or nil
	local solde = soldeBanque()
	local manque = solde ~= nil and solde < d.montant
	local ligneSolde = solde and ((manque and "Solde insuffisant : " or "Ton compte en banque : ") .. T.Argent(solde)) or nil

	local ecart = E(10)
	local by = h - m - E(42)
	local br = bouton(f, "Refuser", "second", function() T.Repondre(false) end)
	br:SetPos(m, by)
	br:SetSize(math.floor((l - m * 2 - ecart) * 0.38), E(42))
	br.Permis = function() return not d.repondu end
	local payer = "Payer " .. montant
	local bp = bouton(f, payer, "principal", function() T.Repondre(true) end)
	bp:SetPos(m + br:GetWide() + ecart, by)
	bp:SetSize(l - m * 2 - br:GetWide() - ecart, E(42))

	bp.Permis = function() return not d.repondu and RealTime() - d.debut > C.DelaiAccord + 0.2 end
	bp.Texte = function() return d.repondu and "Paiement..." or payer end

	f.Think = function(self)
		if RealTime() > d.fin + 1.5 then T.FermerDemande() return end
		if input.IsKeyDown(KEY_ESCAPE) and not d.repondu then
			if gui.IsGameUIVisible() then gui.HideGameUI() end
			T.Repondre(false)
		end
	end

	f.Paint = function(self, pl, ph)
		S.Carte(E(16), 0, 0, pl, ph, S.EncreVerre)
		S.Texte("Paiement par carte", "KvnTPE.Petit", m, m - E(2), S.Menthe)
		S.Texte(quiCourt, "KvnTPE.Fort", m, m + E(16), S.Craie)
		S.Texte(montant, "KvnTPE.Montant", m, m + E(40), S.Or)
		local y = m + E(92)
		if pour then
			S.Texte(pour, "KvnTPE.Texte", m, y, S.Craie)
			y = y + E(22)
		end
		if ligneSolde then S.Texte(ligneSolde, "KvnTPE.Petit", m, y, manque and S.Corail or S.Craie66) end

		local reste = math.max(0, d.fin - RealTime())
		if self.reste ~= math.ceil(reste) then
			self.reste = math.ceil(reste)
			self.resteTexte = self.reste .. " s"
		end
		S.Texte(self.resteTexte or "", "KvnTPE.Fort", pl - m, m - E(2), reste < 5 and S.Corail or S.Craie66, TEXT_ALIGN_RIGHT)
		S.Boite(E(2), m, by - E(14), pl - m * 2, E(4), S.Piste)
		S.Boite(E(2), m, by - E(14), math.max(E(4), (pl - m * 2) * reste / d.duree), E(4), reste < 5 and S.Corail or S.Lagon)
	end
	return f
end



local function dateCourte(ts)
	return os.date("%d/%m · %H:%M", ts)
end

function T.MontrerHisto()
	local f = T.FenHisto
	if IsValid(f) and f.Remplir then f:Remplir() end
end

function T.OuvrirHisto()
	if IsValid(T.FenHisto) then T.FenHisto:Remove() return end
	local f = vgui.Create("EditablePanel")
	T.FenHisto = f
	local l, h = E(470), E(560)
	f:SetSize(l, h)
	f:Center()
	f:MakePopup()
	f:SetKeyboardInputEnabled(false)
	local m = E(20)
	local charge = T.DemanderHisto() or T.Histo ~= nil
	local enCours = T.Histo == nil

	local liste = vgui.Create("DScrollPanel", f)
	liste:SetPos(m, m + E(58))
	liste:SetSize(l - m * 2, h - m * 2 - E(58) - E(96))
	local barre = liste:GetVBar()
	barre:SetWide(E(6))
	barre:SetHideButtons(true)
	barre.Paint = function() end
	barre.btnGrip.Paint = function(self, bl, bh) S.Boite(bl / 2, 0, 0, bl, bh, S.Piste) end

	local total, n, totalTexte = 0, 0, ""
	function f:Remplir()
		enCours = false
		liste:Clear()
		total, n = 0, 0
		local largeur = l - m * 2 - E(12)
		for _, ligne in ipairs(T.Histo or {}) do
			n = n + 1
			total = total + ligne.montant
			local p = liste:Add("DPanel")
			p:Dock(TOP)
			p:DockMargin(0, 0, E(8), E(4))
			p:SetTall(E(52))
			local montant = "+" .. T.Argent(ligne.montant)
			local lm = S.Largeur(montant, "KvnTPE.MontantMoyen") + E(16)
			local nom = S.Tronquer(ligne.nom, "KvnTPE.Fort", largeur - lm - E(20))
			local sous = S.Tronquer(dateCourte(ligne.ts) .. (ligne.libelle ~= "" and ("  ·  " .. ligne.libelle) or ""), "KvnTPE.Petit", largeur - lm - E(20))
			p.Paint = function(_, pl, ph)
				S.Boite(E(8), 0, 0, pl, ph, S.EncreProfond)
				S.Texte(nom, "KvnTPE.Fort", E(12), E(7), S.Craie)
				S.Texte(sous, "KvnTPE.Petit", E(12), E(28), S.Craie66)
				S.Texte(montant, "KvnTPE.MontantMoyen", pl - E(12), (ph - S.Hauteur("KvnTPE.MontantMoyen")) / 2, S.Or, TEXT_ALIGN_RIGHT)
			end
		end
		totalTexte = "+" .. T.Argent(total)
	end
	if not enCours then f:Remplir() end

	local bf = bouton(f, "Fermer", "second", function() f:Remove() end)
	bf:SetPos(m, h - m - E(40))
	bf:SetSize(l - m * 2, E(40))

	local sousTitre = C.HistoMax .. " derniers paiements par carte, sur ton compte en banque"
	f.Think = function(self) echapFerme(self) end
	f.Paint = function(self, pl, ph)
		S.Carte(E(16), 0, 0, pl, ph, S.Encre)
		S.Texte("Mes encaissements", "KvnTPE.Titre", m, m, S.Craie)
		S.Texte(sousTitre, "KvnTPE.Petit", m, m + E(30), S.Craie66)
		local ly = m + E(58)
		if enCours then
			S.Texte(charge and "Chargement..." or "Réessaie dans un instant.", "KvnTPE.Texte", m, ly + E(8), S.Craie66)
		elseif n == 0 then
			S.Texte("Aucun paiement encaissé pour l'instant.", "KvnTPE.Texte", m, ly + E(8), S.Craie66)
		end
		if n > 0 then
			local ty = ph - m - E(40) - E(42)
			S.Texte("Total", "KvnTPE.Fort", m, ty + E(8), S.Craie66)
			S.Texte(totalTexte, "KvnTPE.MontantMoyen", pl - m, ty + E(2), S.Or, TEXT_ALIGN_RIGHT)
		end
	end
	return f
end

