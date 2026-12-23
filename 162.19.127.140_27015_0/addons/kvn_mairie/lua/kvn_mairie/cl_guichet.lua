-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_guichet.lua






KvnMairie = KvnMairie or {}
local H = KvnMairie.HUD
local G = {}
KvnMairie.Guichet = G

local DISTANCE = 160
local DUREE_COMPTE = 2.4
local FLOU = Material("pp/blurscreen")

local function fermer(envoyer)
	if IsValid(G.fen) then G.fen:Remove() end
	G.fen = nil
	if envoyer and KvnMairie.Envoyer then KvnMairie.Envoyer(KvnMairie.OP.GUICHET_FERMER, {}) end
end
G.Fermer = fermer

local function flou(panneau, force)
	local x, y = panneau:LocalToScreen(0, 0)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(FLOU)
	for i = 1, 3 do
		FLOU:SetFloat("$blur", force * i / 3)
		FLOU:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
	end
end

local function bouton(parent, texte, fond, encre, clic)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = function(self, w, h)
		local survol = self:IsHovered() and 1 or 0
		self.anim = Lerp(FrameTime() * 12, self.anim or 0, survol)
		draw.RoundedBox(H.S(14), 0, 0, w, h, fond)
		if self.anim > 0.01 then draw.RoundedBox(H.S(14), 0, 0, w, h, H.A(H.Craie, 26 * self.anim)) end
		H.Texte(texte, "KvnMairie.Fort17", w / 2, h / 2 - H.S(11), encre, 1)
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") clic() end
	return b
end

local function ouvrir(t)
	fermer(false)
	local S = H.S
	G.ent = tonumber(t.ent)
	G.montant = tonumber(t.montant) or 0
	G.origine = tonumber(t.origine) or 1
	G.etape = G.montant > 0 and (t.gele and "gele" or "attente") or "vide"

	G.seulEtatCivil = t.etatCivil == true
	if G.seulEtatCivil then G.etape = "etatcivil" end


	G.receleur = t.receleur == true
	G.autreSac = t.autreSac == true
	G.ouvert = RealTime()

	local fen = vgui.Create("EditablePanel")
	fen:SetSize(ScrW(), ScrH())
	fen:MakePopup()
	fen:SetKeyboardInputEnabled(true)
	G.fen = fen

	local l = math.Round(S(480))

	local etatCivil = G.seulEtatCivil and KvnPerso ~= nil and KvnPerso.DemanderGuichet ~= nil
	local h
	if G.seulEtatCivil then
		h = math.Round(S(92) + (G.montant > 0 and S(56) or 0) + (etatCivil and S(84) or S(56)))
	else
		h = math.Round((G.etape == "vide" and S(214) or S(300)) + (etatCivil and S(84) or 0))
	end
	local cx, cy = math.Round((ScrW() - l) / 2), math.Round((ScrH() - h) / 2)

	fen.Paint = function(self, w, hh)
		local a = H.Sortie((RealTime() - G.ouvert) / 0.18)
		flou(self, 4 * a)
		surface.SetDrawColor(8, 24, 32, 150 * a)
		surface.DrawRect(0, 0, w, hh)
		surface.SetAlphaMultiplier(a)
		local y = cy + (1 - a) * S(16)
		H.Ombre(cx, y, l, h, S(26), 1.4, S(16))
		H.Boite(cx, y, l, h, S(26), H.A(H.Encre, 240), H.A(H.Lagon, 61), S(2))
		local px = cx + S(28)
		H.TexteEspace(G.seulEtatCivil and "MAIRIE DE KAVEN" or G.receleur and "MARCHÉ NOIR" or "BANQUE DE KAVEN", "KvnMairie.Label", px, y + S(24), H.Lagon, S(2))
		H.Texte(G.seulEtatCivil and "État civil" or G.receleur and "Receleur du port" or "Guichet", "KvnMairie.Titre24", px, y + S(40), H.Craie)

		if G.seulEtatCivil then
			local ly = y + S(92)
			if G.montant > 0 then
				H.Texte("Ton sac de billets, c'est au guichet de la banque.", "KvnMairie.Fort15", px, ly, H.Or)
				H.Texte("Ici on ne s'occupe que des papiers.", "KvnMairie.Moyen14", px, ly + S(24), H.A(H.Craie, 168))
			end
			if not etatCivil then
				H.Texte("Le guichet de l'état civil est fermé pour l'instant.", "KvnMairie.Fort15", px, y + h - S(44), H.Craie)
			end
		end

		if G.seulEtatCivil then

		elseif G.etape == "gele" then
			H.Texte(G.receleur and "Le receleur ne paie rien pour l'instant." or "Le guichet ne verse rien pour l'instant.", "KvnMairie.Fort17", px, y + S(206), H.Craie)
			H.Texte(G.receleur and "Trop risqué en ce moment. Garde ton sac." or "Vérification en cours à la banque. Garde ton sac.", "KvnMairie.Moyen14", px, y + S(232), H.A(H.Craie, 168))
		end
		if G.seulEtatCivil then

		elseif G.etape == "vide" and G.receleur then
			H.Texte("Tu n'as rien pour moi.", "KvnMairie.Fort17", px, y + S(96), H.Craie)
			H.Texte(G.autreSac and "L'argent de la mairie, c'est au guichet de la banque." or "Je ne rachète que le butin de la banque.",
				"KvnMairie.Moyen14", px, y + S(122), H.A(H.Craie, 168))
		elseif G.etape == "vide" then
			H.Texte("Tu n'as rien à déposer.", "KvnMairie.Fort17", px, y + S(96), H.Craie)
			H.Texte("On encaisse ici les sacs de billets.", "KvnMairie.Moyen14", px, y + S(122), H.A(H.Craie, 168))
		else

			local by, bh = y + S(88), S(92)
			H.Boite(px, by, l - S(56), bh, S(18), H.A(H.EncreProfond, 179))
			H.Boite(px + S(18), by + (bh - S(60)) / 2, S(60), S(60), S(16), H.Or)
			H.Icone("g_sac", px + S(18) + S(13), by + (bh - S(34)) / 2, S(34), S(34), H.Encre)
			local tx = px + S(18) + S(60) + S(16)
			H.Texte("Sac de billets", "KvnMairie.Moyen14", tx, by + S(12), H.A(H.Craie, 168))
			H.Texte(H.Euros(G.montant), "KvnMairie.Titre36", tx, by + S(28), H.Or)
			H.Texte(G.receleur and "Provenance : le coffre de la banque" or G.origine == 2 and "Provenance : on ne pose pas de questions"
				or "Provenance : coffre de la mairie", "KvnMairie.Moyen14", tx, by + S(68), H.A(H.Craie, 168))

			local ay = y + S(198)
			if G.etape == "gele" then

			elseif G.etape == "compte" then
				local f = math.Clamp((RealTime() - G.compteDebut) / DUREE_COMPTE, 0, 1)
				H.Texte(G.receleur and "Le receleur compte les billets…" or "Le guichetier compte les billets…", "KvnMairie.Fort15", px, ay + S(18), H.Craie)
				draw.RoundedBox(S(3), px, ay + S(46), l - S(56), S(6), H.A(H.Craie, 26))
				draw.RoundedBox(S(3), px, ay + S(46), math.max(S(6), (l - S(56)) * f), S(6), H.Or)
				if f >= 1 then G.etape = "fini" G.finA = RealTime() end
			elseif G.etape == "fini" then
				H.Disque(px + S(18), ay + S(36), S(18), H.Vert)
				H.Icone("g_coche", px + S(8), ay + S(26), S(20), S(20), H.Encre)
				H.Texte(G.receleur and "Payé en liquide. Il garde le sac." or "Versé sur ton compte. Le sac reste ici.", "KvnMairie.Fort17", px + S(48), ay + S(24), H.Craie)
			else
				H.Texte("Échap pour repartir avec le sac", "KvnMairie.Moyen13", cx + l / 2, ay + S(62), H.A(H.Craie, 115), 1)
			end
		end
		if etatCivil then
			local ey = y + h - S(84)
			surface.SetDrawColor(H.Craie.r, H.Craie.g, H.Craie.b, 24)
			surface.DrawRect(px, ey, l - S(56), 1)
			H.Texte("État civil", "KvnMairie.Fort17", px, ey + S(18), H.Craie)
			H.Texte("Nouveau nom, nouvelle carte : " .. ((KvnPerso.Prix or 0) > 0 and H.Euros(KvnPerso.Prix) or "gratuit"), "KvnMairie.Moyen14", px, ey + S(44), H.A(H.Craie, 168))
		end
		surface.SetAlphaMultiplier(1)
	end

	local croix = vgui.Create("DButton", fen)
	croix:SetText("")
	croix:SetSize(S(32), S(32))
	croix:SetPos(cx + l - S(28) - S(32), cy + S(26))
	croix.Paint = function(self, w, hh)
		H.Disque(w / 2, hh / 2, w / 2, self:IsHovered() and H.Alerte or H.A(H.Craie, 20))
		H.Texte("×", "KvnMairie.Titre19", w / 2, hh / 2 - S(12), self:IsHovered() and H.Craie or H.A(H.Craie, 179), 1)
	end
	croix.DoClick = function() fermer(true) end

	if G.etape == "attente" then
		local b = bouton(fen, G.receleur and "Revendre" or "Encaisser", H.Or, H.Encre, function()
			if G.etape ~= "attente" then return end
			G.etape = "compte"
			G.compteDebut = RealTime()
			if IsValid(G.bouton) then G.bouton:Remove() end
			KvnMairie.Envoyer(KvnMairie.OP.GUICHET_ENCAISSER, { ent = G.ent })
			surface.PlaySound("ambient/levels/labs/coinslot1.wav")
		end)
		b:SetSize(l - S(56), S(52))
		b:SetPos(cx + S(28), cy + S(198))
		G.bouton = b
	end

	if etatCivil then
		local b = bouton(fen, "Changer", H.Lagon, H.Encre, function()
			local ent = G.ent
			fermer(true)
			KvnPerso.DemanderGuichet(ent)
		end)
		b:SetSize(S(128), S(44))
		b:SetPos(cx + l - S(28) - S(128), cy + h - S(84) + S(20))
	end

	fen.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE or k == KEY_E then fermer(true) end end
	fen.OnMousePressed = function(self)
		local mx, my = self:CursorPos()
		if mx < cx or mx > cx + l or my < cy or my > cy + h then fermer(true) end
	end
end

local function brancher()
	local R, OP = KvnMairie.Recevoir, KvnMairie.OP
	if not R or not OP then return false end
	R[OP.GUICHET_OUVRIR] = ouvrir
	return true
end
if not brancher() then timer.Simple(0, brancher) end


hook.Add("OnPauseMenuShow", "KvnMairie_Guichet", function()
	if IsValid(G.fen) then
		fermer(true)
		return false
	end
end)


timer.Create("KvnMairie_GuichetDistance", 0.3, 0, function()
	if not IsValid(G.fen) then return end
	local ply = LocalPlayer()
	local e = Entity(G.ent or 0)
	if not ply:Alive() or not IsValid(e) or ply:GetPos():Distance(e:GetPos()) > DISTANCE then fermer(true) return end
	if G.etape == "fini" and RealTime() - (G.finA or 0) > 2.2 then fermer(true) end
end)

