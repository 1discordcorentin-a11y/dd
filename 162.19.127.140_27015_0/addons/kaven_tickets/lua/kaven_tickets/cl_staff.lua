-- oink.industries
-- lua source: addons/kaven_tickets/lua/kaven_tickets/cl_staff.lua











local T = KavenTickets

local function couleurs()
	local ch = KAVEN and KAVEN.Charte or {}
	return {
		fond = ch.EncreProfond or Color(10, 31, 38), panneau = ch.Encre or Color(15, 42, 51),
		turq = ch.Turquoise or Color(34, 201, 190), turqc = ch.TurquoiseClair or Color(127, 232, 220),
		or_ = ch.Etincelle or Color(255, 209, 102), blanc = ch.Craie or Color(244, 247, 243),
		faible = ch.CraieFaible or Color(244, 247, 243, 158), tfaible = ch.CraieTresFaible or Color(244, 247, 243, 102),
		rouge = ch.Alerte or Color(240, 106, 90),
	}
end
local BORD, CARTE, CARTE_SURVOL = Color(6, 20, 25, 240), Color(255, 255, 255, 7), Color(255, 255, 255, 12)
local VOILE, VOILE_SURVOL, PASTILLE_NON = Color(255, 255, 255, 12), Color(255, 255, 255, 26), Color(255, 255, 255, 16)
local CROIX_SURVOL, CROIX, CONTOUR, ETEINTE = Color(240, 106, 90, 60), Color(255, 255, 255, 14), Color(6, 20, 25), Color(255, 255, 255, 30)
local GRIP = Color(255, 255, 255, 40)

local echellePolices
local function polices(s)
	if echellePolices == s then return end
	echellePolices = s
	surface.CreateFont("KavenStaff.Titre", { font = "Kaven Titre", size = math.floor(32 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenStaff.Chiffre", { font = "Kaven Titre", size = math.floor(24 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenStaff.Nom", { font = "Kaven Texte Gras", size = math.floor(18 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenStaff.Texte", { font = "Kaven Texte Moyen", size = math.floor(15 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenStaff.Petit", { font = "Kaven Texte Fort", size = math.floor(12 * s), weight = 400, antialias = true, extended = true })
end

local function grade(rang)
	local R = KAVEN and KAVEN.Roles
	local g = R and R.Grades and R.Grades[rang or ""]
	return g
end
local function virgule(x) return (string.gsub(string.format("%.1f", x), "%.", ",")) end
local function etoile(cx, cy, r, c)
	if not T.DessinerEtoile then return end
	T.DessinerEtoile(cx, cy, r + 1, CONTOUR)
	T.DessinerEtoile(cx, cy, r, c)
end

local fen, donnees
local vue = "equipe"

local function demander(index)
	net.Start("kaven_tickets_menu")
	net.WriteUInt(math.Clamp(index or 0, 0, 255), 8)
	net.SendToServer()
end

local function bouton(parent, texte, x, y, w, h, police, actifFn, clic, C)
	local b = parent:Add("DButton")
	b:SetText("") b:SetPos(x, y) b:SetSize(w, h)
	b.Paint = function(self, bw, bh)
		local actif = actifFn and actifFn()
		local dispo = self:IsEnabled()
		draw.RoundedBox(8, 0, 0, bw, bh, actif and C.turq or (self:IsHovered() and dispo and VOILE_SURVOL or VOILE))
		draw.SimpleText(texte, police, bw / 2, bh / 2, actif and C.panneau or (dispo and C.blanc or C.tfaible), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = clic
	return b
end



local function ligneStaff(liste, l, d, s, C, w)
	local h = math.floor(56 * s)
	local row = liste:Add("DPanel")
	row:Dock(TOP) row:SetTall(h) row:DockMargin(0, 0, 0, math.floor(6 * s))
	local g = grade(l.rang)
	local nomGrade = g and g.nom or nil
	local couleurGrade = g and g.couleur or C.faible
	local tickets = tostring(l.tickets or 0)
	local note = l.moyenne and virgule(l.moyenne) or nil
	local nbNotes = l.notes and l.notes > 0 and ("(" .. l.notes .. ")") or nil
	local pastille, pastilleFond, pastilleTexte
	if l.enligne == false then pastille, pastilleFond, pastilleTexte = "HORS LIGNE", nil, C.tfaible
	elseif l.service then pastille, pastilleFond, pastilleTexte = "OUI", C.turq, C.panneau
	else pastille, pastilleFond, pastilleTexte = "NON", PASTILLE_NON, C.faible end
	local xNom, pw = math.floor(132 * s), math.floor(96 * s)
	local xTickets = d.notesVisibles and (w - math.floor(170 * s)) or (w - math.floor(40 * s))
	row.Paint = function(self, rw, rh)
		draw.RoundedBox(12, 0, 0, rw, rh, self:IsHovered() and CARTE_SURVOL or CARTE)
		if l.service then draw.RoundedBoxEx(12, 0, 0, math.floor(5 * s), rh, C.turq, true, false, true, false) end

		local py, ph = (rh - 26 * s) / 2, 26 * s
		if pastilleFond then draw.RoundedBox(13, 18 * s, py, pw, ph, pastilleFond)
		else surface.SetDrawColor(C.tfaible) surface.DrawOutlinedRect(18 * s, py, pw, ph, 1) end
		draw.SimpleText(pastille, "KavenStaff.Petit", 18 * s + pw / 2, rh / 2, pastilleTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		draw.SimpleText(l.nom or "?", "KavenStaff.Nom", xNom, nomGrade and rh / 2 - 9 * s or rh / 2, l.enligne == false and C.faible or C.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if nomGrade then draw.SimpleText(nomGrade, "KavenStaff.Petit", xNom, rh / 2 + 11 * s, couleurGrade, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end

		draw.SimpleText(tickets, "KavenStaff.Chiffre", xTickets, rh / 2, C.or_, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		if d.notesVisibles then
			local xn = w - math.floor(118 * s)
			if note then
				etoile(xn + 9 * s, rh / 2, math.floor(9 * s), C.or_)
				draw.SimpleText(note, "KavenStaff.Nom", xn + 24 * s, rh / 2, C.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if nbNotes then draw.SimpleText(nbNotes, "KavenStaff.Petit", xn + 64 * s, rh / 2 + 1, C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
			else
				draw.SimpleText("—", "KavenStaff.Nom", xn + 24 * s, rh / 2, C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
end

local function ligneNote(liste, n, s, C, w)
	local row = liste:Add("DPanel")
	row:Dock(TOP) row:SetTall(math.floor(62 * s)) row:DockMargin(0, 0, 0, math.floor(6 * s))
	local qui = tostring(n.joueur or "?")
	local pour = "a noté " .. tostring(n.staff or "?")
	local quand = "#" .. tostring(n.ticket or "?") .. " · " .. (n.le and os.date("%d/%m %H:%M", n.le) or "")
	local aCom = isstring(n.com) and n.com ~= ""
	local com = aCom and ("« " .. n.com .. " »") or "Pas de commentaire"
	local note = math.Clamp(tonumber(n.note) or 0, 0, 5)
	row.Paint = function(_, rw, rh)
		draw.RoundedBox(12, 0, 0, rw, rh, CARTE)
		local r = math.floor(8 * s)
		for i = 1, 5 do etoile(18 * s + (i - 1) * 20 * s + r, 20 * s, r, i <= note and C.or_ or ETEINTE) end
		surface.SetFont("KavenStaff.Nom")
		local x = 128 * s
		draw.SimpleText(qui, "KavenStaff.Nom", x, 20 * s, C.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(pour, "KavenStaff.Texte", x + surface.GetTextSize(qui) + 8 * s, 20 * s, C.turqc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(quand, "KavenStaff.Petit", rw - 16 * s, 20 * s, C.tfaible, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText(com, "KavenStaff.Texte", 18 * s, 44 * s, aCom and C.blanc or C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	if aCom then row:SetTooltip(n.com) end
end

local function vide(liste, texte, s, C)
	local v = liste:Add("DPanel")
	v:Dock(TOP) v:SetTall(math.floor(90 * s))
	v.Paint = function(_, vw, vh)
		draw.DrawText(texte, "KavenStaff.Texte", vw / 2, vh / 2 - 18 * s, C.faible, TEXT_ALIGN_CENTER)
	end
end



local function construire()
	local d = donnees
	if not d then return end
	local C = couleurs()
	local s = math.Clamp(ScrH() / 1080, 0.82, 1.15)
	polices(s)
	local estStaff = d.staff == true
	local voitNotes = d.notesVisibles == true
	if not voitNotes then vue = "equipe" end

	local lignes = d.lignes or {}
	local notes = d.notes or {}
	local enService, connectes = 0, 0
	for _, l in ipairs(lignes) do
		if l.enligne ~= false then connectes = connectes + 1 end
		if l.service then enService = enService + 1 end
	end

	local w = math.floor(660 * s)
	local hHaut = math.floor((estStaff and 150 or 112) * s)
	local hBas = math.floor(54 * s)
	local n = vue == "notes" and #notes or #lignes
	local hLigne = math.floor((vue == "notes" and 68 or 62) * s)
	local hListe = math.Clamp(n * hLigne + math.floor(34 * s), math.floor(130 * s), math.min(7 * hLigne + math.floor(34 * s), ScrH() - hHaut - hBas - 60))
	local h = hHaut + hListe + hBas

	local x, y
	if IsValid(fen) then x, y = fen:GetPos() fen:Remove() end
	fen = vgui.Create("EditablePanel")
	fen:SetSize(w, h)
	if x then fen:SetPos(math.Clamp(x, 0, ScrW() - w), math.Clamp(y, 0, math.max(0, ScrH() - h))) else fen:Center() end
	fen:MakePopup()
	fen:SetKeyboardInputEnabled(false)

	local titreSemaine = d.enCours and ("Semaine du " .. tostring(d.du) .. " au " .. tostring(d.au) .. " · remise à zéro vendredi à minuit")
		or ("Semaine passée : du " .. tostring(d.du) .. " au " .. tostring(d.au))
	local sous
	if not d.enCours then sous = "Les tickets traités cette semaine-là"
	elseif connectes == 0 then sous = "Personne du staff n'est connecté"
	else sous = enService .. " en service · " .. connectes .. " connecté" .. (connectes > 1 and "s" or "") end
	local moyenneSemaine = d.moyenne and ("Moyenne de la semaine : " .. virgule(d.moyenne) .. " / 5") or nil
	local pied = voitNotes and "Les notes des joueurs ne sont montrées qu'à la direction."
		or estStaff and "Les joueurs voient le service et les tickets de chacun."
		or "Besoin d'aide ? Écris @ suivi de ton problème dans le chat."

	fen.Paint = function(_, pw, ph)
		draw.RoundedBox(math.floor(18 * s), 0, 0, pw, ph, BORD)
		draw.RoundedBox(math.floor(16 * s), 3, 3, pw - 6, ph - 6, C.fond)
		draw.RoundedBoxEx(math.floor(16 * s), 3, 3, pw - 6, math.floor(6 * s), C.turq, true, true, false, false)
		draw.SimpleText("STAFF", "KavenStaff.Titre", 24 * s, 20 * s, C.blanc)
		surface.SetFont("KavenStaff.Titre")
		local tw = surface.GetTextSize("STAFF")
		draw.SimpleText(sous, "KavenStaff.Texte", 24 * s + tw + 14 * s, 33 * s, d.enCours and C.turqc or C.or_)
		draw.SimpleText(titreSemaine, "KavenStaff.Petit", 24 * s, 64 * s, C.tfaible)

		if vue == "equipe" then
			local yc = hHaut - 20 * s
			draw.SimpleText("EN SERVICE", "KavenStaff.Petit", 24 * s + 48 * s, yc, C.tfaible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("NOM", "KavenStaff.Petit", 18 * s + 132 * s, yc, C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local xt = voitNotes and (pw - 18 * s - 170 * s) or (pw - 18 * s - 40 * s)
			draw.SimpleText("TICKETS", "KavenStaff.Petit", xt, yc, C.tfaible, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if voitNotes then draw.SimpleText("NOTE", "KavenStaff.Petit", pw - 18 * s - 94 * s, yc, C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		elseif moyenneSemaine then
			draw.SimpleText(moyenneSemaine, "KavenStaff.Texte", 24 * s, hHaut - 20 * s, C.or_, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText(pied, "KavenStaff.Petit", pw / 2, ph - hBas / 2, C.tfaible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local croix = fen:Add("DButton")
	croix:SetText("") croix:SetSize(32 * s, 32 * s) croix:SetPos(w - 46 * s, 18 * s)
	croix.Paint = function(b, bw, bh)
		draw.RoundedBox(8, 0, 0, bw, bh, b:IsHovered() and CROIX_SURVOL or CROIX)
		draw.SimpleText("×", "KavenStaff.Nom", bw / 2, bh / 2 - 1, b:IsHovered() and C.rouge or C.faible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	croix.DoClick = function() if IsValid(fen) then fen:Remove() end end


	if estStaff then
		local yb, hb = math.floor(88 * s), math.floor(32 * s)
		if voitNotes then
			bouton(fen, "Équipe", 24 * s, yb, 110 * s, hb, "KavenStaff.Texte", function() return vue == "equipe" end,
				function() if vue ~= "equipe" then vue = "equipe" construire() end end, C)
			bouton(fen, "Notes (" .. #notes .. ")", 140 * s, yb, 120 * s, hb, "KavenStaff.Texte", function() return vue == "notes" end,
				function() if vue ~= "notes" then vue = "notes" construire() end end, C)
		end
		local index, total = tonumber(d.index) or 0, tonumber(d.semaines) or 0
		local avant = bouton(fen, "‹ Avant", w - 24 * s - 210 * s, yb, 100 * s, hb, "KavenStaff.Texte", nil, function() demander(index + 1) end, C)
		avant:SetEnabled(index < total)
		local apres = bouton(fen, index <= 1 and "Cette semaine" or "Après ›", w - 24 * s - 104 * s, yb, 104 * s, hb, "KavenStaff.Texte", nil, function() demander(index - 1) end, C)
		apres:SetEnabled(index > 0)
	end

	local liste = fen:Add("DScrollPanel")
	liste:SetPos(18 * s, hHaut) liste:SetSize(w - 36 * s, hListe)
	local barre = liste:GetVBar()
	if IsValid(barre) then
		barre:SetWide(6) barre:SetHideButtons(true) barre.Paint = function() end
		barre.btnGrip.Paint = function(_, bw, bh) draw.RoundedBox(3, 0, 0, bw, bh, GRIP) end
	end
	local lw = w - 36 * s - 8
	if vue == "notes" then
		if #notes == 0 then vide(liste, "Aucune note cette semaine.\nLes joueurs notent leur ticket quand il est fermé.", s, C) end
		for _, nt in ipairs(notes) do ligneNote(liste, nt, s, C, lw) end
	else
		if #lignes == 0 then
			vide(liste, d.enCours and "Personne du staff n'est connecté pour l'instant.\nÉcris @ suivi de ton problème : ton ticket attendra le premier qui arrive."
				or "Aucun ticket traité cette semaine-là.", s, C)
		end
		for _, l in ipairs(lignes) do ligneStaff(liste, l, d, s, C, lw) end
	end
end

net.Receive("kaven_tickets_menu", function()
	local taille = net.ReadUInt(16)
	if taille > 60000 then return end
	local brut = util.Decompress(net.ReadData(taille), 200000)
	local d = brut and util.JSONToTable(brut)
	if not istable(d) then return end

	if not IsValid(fen) then vue = "equipe" end
	donnees = d
	construire()
end)

concommand.Add("kaven_staff_menu", function() demander(0) end)
hook.Add("OnScreenSizeChanged", "KavenTickets.Staff", function() if IsValid(fen) then construire() end end)



local function pret()
	net.Start("kaven_tickets_pret")
	net.WriteUInt(2, 8)
	net.SendToServer()
end
hook.Add("InitPostEntity", "KavenTickets.Pret", function() timer.Simple(2, pret) end)
if IsValid(LocalPlayer()) then timer.Simple(1, pret) end

