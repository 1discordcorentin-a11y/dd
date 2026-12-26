-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_officier.lua
--[[ CLIENT — Courrier officiel : convocations et ordres (Feldgendarmerie / Military Police, sous-officiers,
     officiers), courrier du commandement (officiers). Accessible depuis la boîte aux lettres.

     Refait le 10/11 avec LimuleLib v3 (fenêtre et outils dans cl_ui.lua) : listes déroulantes LimuleUISelect
     (avant : DComboBox), champs LimuleUIEntry, destinataires dans un LimuleUIScroll avec un LimuleUIToggle par
     joueur (avant : DCheckBox), copie physique en LimuleUIToggle, bouton LimuleUIButton.
     Même disposition : à gauche le type, le modèle, l'objet et le message ; à droite les destinataires ;
     en bas la copie physique et « Transmettre ». ]]--

local C = COURRIER.Config
local K = COURRIER.UI

local CIBLE_JOUEURS, CIBLE_JOB = 0, 2

-- etat (facultatif) : { type, objet, corps, physique, cible, grade, coches = { [joueur] = true } } pour rouvrir
-- la fenêtre en cours dans le même état (changement d'échelle).
function COURRIER.OuvrirCommandement(etat)
	-- Le courrier officiel ne sort jamais de sa propre faction.
	local maFaction = COURRIER.FactionJoueur(LocalPlayer())
	if not maFaction then
		K.Dire("Votre affectation ne vous rattache à aucune unité.", "ERROR", 5)
		return
	end

	-- Types disponibles selon le grade du joueur.
	local types = {}
	if COURRIER.PeutConvoquer(LocalPlayer()) then
		types[#types + 1] = { value = "convocation", label = "Convocation" }
		types[#types + 1] = { value = "ordre", label = "Ordre de mission" }
	end
	if COURRIER.PeutCommandement(LocalPlayer()) then
		types[#types + 1] = { value = "commandement", label = "Courrier du commandement" }
	end
	if #types == 0 then return end

	local UI = K.UIv3()
	if not UI then return K.SansLib() end
	local S = UI.S
	etat = istable(etat) and etat or {}

	local selType, selModele, objet, corps, selCible, selGrade, copie
	local etatCible = etat.cible == CIBLE_JOB and CIBLE_JOB or CIBLE_JOUEURS
	local coches = {}

	-- Fenêtre large : les noms de destinataires sont longs (grade + unité + nom RP).
	local o = {
		cle = "PanneauCmd", w = 980, h = 720, icone = "stamp", titre = "Courrier officiel",
		aide = C.NomsFactions[maFaction] or maFaction,
		refaire = function()
			local garde = {}
			for _, c in ipairs(coches) do
				if c.box:GetValue() and IsValid(c.ply) then garde[c.ply] = true end
			end
			COURRIER.OuvrirCommandement({
				type = selType:GetValue(), objet = objet:GetValue(), corps = corps:GetValue(), physique = copie:GetValue(),
				cible = etatCible, grade = selGrade:GetValue(), coches = garde,
			})
		end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
	local bh = S(38)
	local basY = by + H - pad - bh
	local carteY, carteH = fr.hautY, basY - S(14) - fr.hautY
	local ecart, ci = S(12), S(14)
	-- un peu moins de la moitié à gauche : le reste va aux destinataires, qui en ont davantage besoin
	local gaucheW = math.floor((W - 2 * pad - ecart) * 0.47)
	local droiteW = W - 2 * pad - ecart - gaucheW
	local gx, dx = bx + pad, bx + pad + gaucheW + ecart
	local champH = S(34)

	-- colonne gauche : quatre libellés, chacun au-dessus de son champ
	local yType, yModele, yObjet, yCorps = carteY + S(36), carteY + S(100), carteY + S(164), carteY + S(228)
	-- colonne droite : libellé, cible, puis la liste des joueurs ou le choix du grade
	local yCible, yListe = carteY + S(36), carteY + S(82)
	local listeH = carteH - S(82) - ci

	o.peindre = function(s, Co)
		local f13 = UI.Font(13, 500)
		K.Carte(UI, gx, carteY, gaucheW, carteH)
		UI.TextMid("Type de courrier :", f13, gx + ci, yType - S(14), Co.Text3)
		UI.TextMid("Modèle pré-rédigé :", f13, gx + ci, yModele - S(14), Co.Text3)
		UI.TextMid("Objet :", f13, gx + ci, yObjet - S(14), Co.Text3)
		UI.TextMidFit(s, "Message : (balises {nom} {grade} {date} auto-remplies)", f13, gx + ci, yCorps - S(14),
			gaucheW - 2 * ci, Co.Text3)

		K.Carte(UI, dx, carteY, droiteW, carteH)
		UI.TextMid("Destinataires :", f13, dx + ci, yCible - S(14), Co.Text3)
		if etatCible == CIBLE_JOUEURS and #coches == 0 then
			K.Paragraphe(UI, "Aucun camarade de votre unité n'est en ligne.", f13, dx + droiteW / 2, yListe + S(24),
				Co.Text3, droiteW - 2 * ci, S(18), TEXT_ALIGN_CENTER)
		end
	end

	------------------------------------------------------------------
	-- Colonne gauche : type, modèle, objet, message
	------------------------------------------------------------------

	local function Liste(x, y, w)
		local sel = vgui.Create("LimuleUISelect", fr)
		sel:SetPos(x, y)
		sel:SetSize(w, champH)
		fr.listes[#fr.listes + 1] = sel
		return sel
	end

	selType = Liste(gx + ci, yType, gaucheW - 2 * ci)
	selType:SetOptions(types)

	selModele = Liste(gx + ci, yModele, gaucheW - 2 * ci)
	selModele:SetPlaceholder("— Aucun (rédaction libre) —")

	objet = vgui.Create("LimuleUIEntry", fr)
	objet:SetPos(gx + ci, yObjet)
	objet:SetSize(gaucheW - 2 * ci, champH)
	objet:SetValue(etat.objet or "")

	-- les documents officiels sont tapés à la machine : police à chasse fixe de la lib
	corps = vgui.Create("LimuleUIEntry", fr)
	corps:SetMultiline(true)
	corps:SetMono(true)
	corps:SetPos(gx + ci, yCorps)
	corps:SetSize(gaucheW - 2 * ci, carteH - S(228) - ci)
	corps:SetValue(etat.corps or "")
	corps.OnChange = function(s) s:SetError(false) end

	-- Modèles du type choisi ; en choisir un remplit l'objet et le message.
	local function ChargerModeles(typeId)
		local choix = {}
		for i, mod in ipairs(C.Modeles[typeId] or {}) do
			choix[i] = { value = i, label = mod.nom }
		end
		selModele:CloseDrop(true)
		selModele:SetOptions(choix)
		selModele:SetValue(nil)
	end

	selType.OnSelect = function(_, typeId) ChargerModeles(typeId) end
	local depart = types[1].value
	for _, t in ipairs(types) do
		if t.value == etat.type then depart = t.value end
	end
	selType:SetValue(depart)
	ChargerModeles(depart)

	selModele.OnSelect = function(_, i)
		local mod = (C.Modeles[selType:GetValue()] or {})[i]
		if not mod then return end
		objet:SetValue(mod.sujet or "")
		corps:SetValue(mod.corps or "")
		corps:SetError(false)
	end

	------------------------------------------------------------------
	-- Colonne droite : destinataires (à cocher un par un, ou tout un grade)
	------------------------------------------------------------------

	selCible = Liste(dx + ci, yCible, droiteW - 2 * ci)
	selCible:SetOptions({
		{ value = CIBLE_JOUEURS, label = "Sélection manuelle" },
		{ value = CIBLE_JOB, label = "Par grade" },
	})
	selCible:SetValue(etatCible)

	selGrade = Liste(dx + ci, yListe, droiteW - 2 * ci)
	selGrade:SetPlaceholder("— Choisir un grade —")
	selGrade:SetVisible(etatCible == CIBLE_JOB)

	local joueurs = vgui.Create("LimuleUIScroll", fr)
	joueurs:SetPos(dx + ci, yListe)
	joueurs:SetSize(droiteW - 2 * ci + S(6), listeH)
	joueurs:SetVisible(etatCible == CIBLE_JOUEURS)

	local dejaCoches = istable(etat.coches) and etat.coches or {}

	local grades = {}
	for _, p in ipairs(player.GetAll()) do
		-- Uniquement les camarades de sa propre faction.
		if COURRIER.MemeFaction(maFaction, COURRIER.FactionJoueur(p)) then
			local job = team.GetName(p:Team())
			grades[job] = true
			local nom = K.SansSymbole(job) .. " " .. p:Nick()

			local ligne = vgui.Create("DButton", joueurs)
			ligne:SetText("")
			ligne:Dock(TOP)
			ligne:DockMargin(0, 0, S(6), S(4))
			ligne:SetTall(S(34))

			local coche = vgui.Create("LimuleUIToggle", ligne)
			coche:SetPos(S(8), math.floor((S(34) - coche:GetTall()) / 2))
			if dejaCoches[p] then coche:SetValue(true, true) end
			coches[#coches + 1] = { box = coche, ply = p }

			ligne.Paint = function(s, w, h)
				local Co = UI.Colors
				local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
				local on = coche:GetValue()
				UI.RoundRect(0, 0, w, h, S(6), on and UI.Mix(Co.Surface3, Co.Accent, 0.14)
					or UI.Mix(Co.Surface2, Co.Surface3, 0.5 + 0.5 * hov))
				-- un nom trop long est coupé, le nom entier passe en info-bulle
				UI.TextMidFit(s, nom, UI.Font(13, 500), S(60), h / 2, w - S(70), on and Co.Text or Co.Text2)
				return true
			end
			-- un clic n'importe où sur la ligne coche le joueur
			ligne.DoClick = function() coche:DoClick() end
		end
	end

	local choixGrades = {}
	for job in pairs(grades) do
		choixGrades[#choixGrades + 1] = { value = job, label = K.SansSymbole(job) }
	end
	table.sort(choixGrades, function(a, b) return a.label < b.label end)
	selGrade:SetOptions(choixGrades)
	if etat.grade and grades[etat.grade] then selGrade:SetValue(etat.grade) end

	selCible.OnSelect = function(_, cible)
		etatCible = cible
		selGrade:SetVisible(cible == CIBLE_JOB)
		joueurs:SetVisible(cible == CIBLE_JOUEURS)
	end

	------------------------------------------------------------------
	-- Bas : copie physique, envoi
	------------------------------------------------------------------

	copie = vgui.Create("LimuleUIToggle", fr)
	copie:SetPos(gx, basY + math.floor((bh - copie:GetTall()) / 2))
	copie:SetValue(etat.physique == true, true)

	-- son libellé se clique aussi, comme celui de la case à cocher d'avant
	local libelleCopie = vgui.Create("DButton", fr)
	libelleCopie:SetText("")
	libelleCopie:SetPos(gx + S(52), basY)
	libelleCopie:SetSize(UI.TextW("Poser une copie physique devant moi", UI.Font(13, 500)) + S(8), bh)
	libelleCopie.Paint = function(s, _, h)
		local Co = UI.Colors
		UI.TextMid("Poser une copie physique devant moi", UI.Font(13, 500), 0, h / 2,
			(s:IsHovered() or copie:GetValue()) and Co.Text or Co.Text2)
		return true
	end
	libelleCopie.DoClick = function() copie:DoClick() end

	local envoyer = vgui.Create("LimuleUIButton", fr)
	envoyer:SetVariant("primary")
	envoyer:SetIcon("paper-plane-tilt")
	envoyer:SetLabel("Transmettre")
	envoyer:SetSize(S(240), bh)
	envoyer:SetPos(bx + W - pad - S(240), basY)
	envoyer.DoClick = function()
		local typeId = selType:GetValue()
		if not typeId then return end

		local txt = corps:GetValue()
		if #string.Trim(txt) == 0 then
			corps:SetError(true)
			K.Dire("Le message est vide.", "ERROR", 4)
			return
		end

		local selection = {}
		if etatCible == CIBLE_JOUEURS then
			for _, c in ipairs(coches) do
				if c.box:GetValue() and IsValid(c.ply) then
					selection[#selection + 1] = c.ply:SteamID64()
				end
			end
			if #selection == 0 then
				K.Dire("Aucun destinataire coché.", "ERROR", 4)
				return
			end
		end

		net.Start("Courrier.OfficierEnvoi")
			net.WriteString(typeId)
			net.WriteString(string.Left(objet:GetValue(), C.LongueurMaxSujet))
			net.WriteString(string.Left(txt, C.LongueurMaxCorps))
			net.WriteUInt(etatCible, 3)
			net.WriteBool(copie:GetValue())
			if etatCible == CIBLE_JOB then
				net.WriteString(selGrade:GetValue() or "")
			else
				net.WriteUInt(#selection, 8)
				for _, sid in ipairs(selection) do net.WriteString(sid) end
			end
		net.SendToServer()
		fr.Fermer()
	end

	return fr
end

