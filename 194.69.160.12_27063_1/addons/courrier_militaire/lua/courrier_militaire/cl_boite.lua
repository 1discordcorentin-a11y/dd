-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_boite.lua
--[[ CLIENT — Boîte aux lettres (Poste aux Armées), archives du courrier et page de journal de guerre.
     S'ouvrent en appuyant sur E sur les entités physiques — aucune commande chat.

     Refaites le 10/11 avec LimuleLib v3 (fenêtre et outils dans cl_ui.lua) :
       - listes dans un LimuleUIScroll, boutons LimuleUIButton, champs LimuleUIEntry ;
       - dossiers des archives : un LimuleUIButton par dossier (le dossier ouvert est le bouton plein), posés en
         lignes au lieu de la bande à défilement horizontal ;
       - « + Dossier » et « Renommer » par UI.Prompt, « Supprimer le dossier » par UI.Confirm
         (avant : Derma_StringRequest et Derma_Query).
     Même disposition : la liste, puis les actions en bas ; aux archives, dossiers, ligne de gestion, liste,
     « Écrire une page ». ]]--

local C = COURRIER.Config
local K = COURRIER.UI

------------------------------------------------------------------------
-- BOÎTE AUX LETTRES
------------------------------------------------------------------------

local function ActionBoite(action, id)
	net.Start("Courrier.BoiteAction")
		net.WriteString(action)
		net.WriteString(id or "")
	net.SendToServer()
end

local function OuvrirBoite(lettres, brouillonPret, brouillonDest, enRoute)
	local UI = K.UIv3()
	if not UI then return K.SansLib() end
	local S = UI.S

	local nonLues = 0
	for _, l in ipairs(lettres) do
		if not l.lue then nonLues = nonLues + 1 end
	end

	local o = {
		cle = "PanneauBoite", w = 640, h = 680, icone = "mailbox", titre = C.NomBoite, sousTitre = true,
		refaire = function() OuvrirBoite(lettres, brouillonPret, brouillonDest, enRoute) end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
	local zoneW = W - 2 * pad
	local bh = S(38)

	-- de bas en haut : aide (deux lignes), « Poster ma lettre » s'il y en a une, enveloppe et courrier officiel
	local aideY = by + H - pad - S(36)
	local rangeeY = aideY - S(12) - bh
	local posterY
	if brouillonPret then
		posterY = rangeeY
		rangeeY = rangeeY - S(8) - bh
	end
	local listeY = fr.hautY
	local listeH = rangeeY - S(12) - listeY

	local etat = nonLues > 0 and (nonLues .. " non lu(s)") or (#lettres > 0 and "Courrier relevé" or "Pas de courrier")
	local transit = enRoute > 0 and (enRoute .. " en acheminement") or nil

	o.peindre = function(s, Co)
		-- sous le titre : l'état de la boîte, puis le courrier en chemin
		local f13 = UI.Font(13, 500)
		local cy = by + pad + S(29)
		local tw = UI.TextMid(etat, f13, fr.tx, cy, nonLues > 0 and Co.Accent or Co.Text2)
		if transit then
			local x = fr.tx + tw + S(10)
			UI.RoundRect(x, cy - S(2), S(4), S(4), S(2), Co.Text3)
			UI.TextMid(transit, f13, x + S(14), cy, Co.Text2)
		end

		if #lettres == 0 then
			UI.TextMid("— Aucun courrier en attente —", UI.Font(14, 500), bx + W / 2, listeY + math.floor(listeH / 2),
				Co.Text3, TEXT_ALIGN_CENTER)
		end

		K.Paragraphe(UI, "Achetez une enveloppe, prenez-la en main et cliquez pour rédiger. Revenez ensuite la poster ici.",
			f13, bx + W / 2, aideY, Co.Text3, zoneW, S(18), TEXT_ALIGN_CENTER)
	end

	-- Courrier arrivé
	local liste = vgui.Create("LimuleUIScroll", fr)
	liste:SetPos(bx + pad, listeY)
	liste:SetSize(zoneW + S(6), listeH)
	for _, l in ipairs(lettres) do
		K.LigneLettre(UI, liste, l, function(lettre) ActionBoite("lire", lettre.id) end)
	end

	-- Se procurer de quoi écrire : enveloppe et courrier officiel côte à côte, de même largeur.
	local demi = math.floor((zoneW - S(10)) / 2)
	local env = vgui.Create("LimuleUIButton", fr)
	env:SetVariant("secondary")
	env:SetIcon("envelope-simple")
	env:SetLabel("Enveloppe — " .. COURRIER.FormaterArgent(C.CoutEnveloppe))
	env:SetPos(bx + pad, rangeeY)
	env:SetSize(demi, bh)
	env.DoClick = function()
		ActionBoite("acheter_env")
		fr.Fermer()
	end

	if COURRIER.PeutEnvoyerOfficiel(LocalPlayer()) then
		local officiel = vgui.Create("LimuleUIButton", fr)
		officiel:SetVariant("secondary")
		officiel:SetIcon("stamp")
		officiel:SetLabel("Courrier officiel")
		officiel:SetPos(bx + pad + demi + S(10), rangeeY)
		officiel:SetSize(zoneW - demi - S(10), bh)
		officiel.DoClick = function()
			fr.Fermer(true) -- la fenêtre du courrier officiel s'ouvre à la suite : un seul son
			COURRIER.OuvrirCommandement()
		end
	end

	-- Poster la lettre cachetée
	if brouillonPret then
		local poster = vgui.Create("LimuleUIButton", fr)
		poster:SetVariant("primary")
		poster:SetIcon("paper-plane-tilt")
		poster:SetLabel("Poster ma lettre -> " .. UI.Ellipsis(brouillonDest, poster:LabelFont(), S(380)))
		poster:SetPos(bx + pad, posterY)
		poster:SetSize(zoneW, bh)
		-- Un seul envoi : le bouton attend la réponse du serveur, qui refait la fenêtre quand la lettre est partie.
		-- S'il refuse (délai entre deux lettres), la fenêtre reste : le bouton se libère au bout de trois secondes.
		poster.DoClick = function(s)
			if s:IsBusy() then return end
			s:SetBusy(true)
			ActionBoite("poster")
			timer.Simple(3, function()
				if IsValid(s) then s:SetBusy(false) end
			end)
		end
	end

	return fr
end

net.Receive("Courrier.BoiteOuvrir", function()
	local n = net.ReadUInt(16)
	local lettres = {}
	for i = 1, n do lettres[i] = net.ReadTable() end
	local brouillonPret = net.ReadBool()
	local brouillonDest = net.ReadString()
	local enRoute       = net.ReadUInt(8)
	OuvrirBoite(lettres, brouillonPret, brouillonDest, enRoute)
end)

------------------------------------------------------------------------
-- ARCHIVES DU COURRIER (universelles : chacun y consulte LES SIENNES,
-- avec ses lettres classées, ses pages de journal et ses dossiers)
------------------------------------------------------------------------

-- Dossier actuellement affiché (nil = tout) — conservé entre deux ouvertures.
COURRIER.CarnetDossierActif = COURRIER.CarnetDossierActif or nil

local function EnvoyerArchives(action, ...)
	net.Start("Courrier.CarnetAction")
		net.WriteString(action)
		for _, v in ipairs({ ... }) do net.WriteString(v) end
	net.SendToServer()
end

local function OuvrirArchives(capMax, dossiers, lettres)
	local UI = K.UIv3()
	if not UI then return K.SansLib() end
	local S = UI.S

	-- Mémorisé pour la liste « Classer dans... » de la lecture.
	COURRIER.DernierDossiers = dossiers

	-- Si le dossier ouvert a été supprimé entre-temps, on revient à « Tout ».
	if COURRIER.CarnetDossierActif then
		local existe = false
		for _, d in ipairs(dossiers) do
			if d.id == COURRIER.CarnetDossierActif then existe = true break end
		end
		if not existe then COURRIER.CarnetDossierActif = nil end
	end

	local o = {
		cle = "PanneauCarnet", w = 640, h = 680, icone = "archive", titre = "Archives du courrier",
		aide = "Archives de " .. LocalPlayer():Nick(), droite = #lettres .. " / " .. capMax .. " pages",
		refaire = function() OuvrirArchives(capMax, dossiers, lettres) end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
	local zoneW = W - 2 * pad
	local bh = S(38)

	local function Compter(did)
		local c = 0
		for _, l in ipairs(lettres) do
			if did == nil or l.dossier == did then c = c + 1 end
		end
		return c
	end

	local function NomDossier(id)
		for _, d in ipairs(dossiers) do
			if d.id == id then return d.nom end
		end
		return "?"
	end

	--------------------------------------------------------------------
	-- Dossiers : un bouton par dossier, en lignes (quatre au plus, au-delà la zone défile)
	--------------------------------------------------------------------

	local chipH, pasLigne = S(30), S(36)
	local zoneDossiers = vgui.Create("LimuleUIScroll", fr)
	zoneDossiers:SetPos(bx + pad, fr.hautY)
	local planche = vgui.Create("Panel", zoneDossiers)
	planche:Dock(TOP)

	local Rendre -- déclarée plus bas
	local boutonsDossier = {}

	local function Demander(titre, texte, valeur, surValide)
		UI.Prompt({
			title = K.Tr(titre), text = K.Tr(texte), value = valeur, max = C.LongueurMaxDossier,
			cancel = K.Tr("Annuler"),
			onSubmit = function(txt)
				txt = string.Trim(tostring(txt or ""))
				if txt ~= "" then surValide(txt) end
			end,
		})
	end

	local lignes = 1
	do
		local x, y = 0, 0
		local function Poser(label, icone, id, surClic)
			local b = vgui.Create("LimuleUIButton", planche)
			if icone then b:SetIcon(icone) end
			b:SetLabel(label)
			b:SetTall(chipH)
			if x > 0 and x + b:GetWide() > zoneW then
				x, y = 0, y + pasLigne
				lignes = lignes + 1
			end
			b:SetPos(x, y)
			x = x + b:GetWide() + S(6)
			b.DoClick = surClic
			if id ~= false then boutonsDossier[#boutonsDossier + 1] = { b = b, id = id } end
			return b
		end

		Poser("Tout (" .. Compter(nil) .. ")", nil, nil, function()
			COURRIER.CarnetDossierActif = nil
			Rendre()
		end)
		local police = UI.Font(13, 600)
		for _, d in ipairs(dossiers) do
			Poser(UI.Ellipsis(d.nom, police, S(150)) .. " (" .. Compter(d.id) .. ")", "folder-simple", d.id, function()
				COURRIER.CarnetDossierActif = d.id
				Rendre()
			end)
		end
		Poser("+ Dossier", nil, false, function()
			Demander("Nouveau dossier", "Nom du dossier :", "", function(txt) EnvoyerArchives("dossier_creer", txt) end)
		end):SetVariant("ghost")
		planche:SetTall(y + chipH)
	end
	-- quatre lignes au plus : les douze dossiers permis par défaut et « + Dossier » restent visibles sans défiler
	local dossiersH = math.min(lignes, 4) * pasLigne - (pasLigne - chipH)
	zoneDossiers:SetSize(zoneW + S(6), dossiersH)

	--------------------------------------------------------------------
	-- Ligne de gestion du dossier ouvert, liste, barre du bas
	--------------------------------------------------------------------

	local gestionY = fr.hautY + dossiersH + S(8)
	local gestionH = S(34)
	local barreY = by + H - pad - bh
	local listeY = gestionY + gestionH + S(8)
	local listeH = barreY - S(12) - listeY

	local gestion = vgui.Create("Panel", fr)
	gestion:SetPos(bx + pad, gestionY)
	gestion:SetSize(zoneW, gestionH)

	local liste = vgui.Create("LimuleUIScroll", fr)
	liste:SetPos(bx + pad, listeY)
	liste:SetSize(zoneW + S(6), listeH)

	local ecrire = vgui.Create("LimuleUIButton", fr)
	ecrire:SetVariant("primary")
	ecrire:SetIcon("pencil-simple-line")
	ecrire:SetLabel("Écrire une page")
	ecrire:SetTall(bh)
	ecrire:SetPos(bx + pad, barreY)
	ecrire.DoClick = function() COURRIER.OuvrirRedactionJournal() end
	local noteX = bx + pad + ecrire:GetWide() + S(14)

	local visibles = 0

	o.peindre = function(s, Co)
		local f13 = UI.Font(13, 500)
		if COURRIER.CarnetDossierActif == nil then
			UI.TextMidFit(s, "Cliquez sur une lettre pour la lire — classez-la dans un dossier depuis la lecture.", f13,
				bx + pad, gestionY + gestionH / 2, zoneW, Co.Text3)
		end
		if visibles == 0 then
			UI.TextMid(COURRIER.CarnetDossierActif == nil
				and "— Archives vides : classez une lettre ou écrivez une page —"
				or "— Ce dossier est vide —", UI.Font(14, 500), bx + W / 2, listeY + math.floor(listeH / 2),
				Co.Text3, TEXT_ALIGN_CENTER)
		end
		UI.TextMidFit(s, "Chaque soldat retrouve ici ses propres archives.", f13, noteX, barreY + bh / 2,
			bx + W - pad - noteX, Co.Text3)
	end

	Rendre = function()
		local actif = COURRIER.CarnetDossierActif
		for _, d in ipairs(boutonsDossier) do
			d.b:SetVariant(d.id == actif and "secondary" or "ghost")
		end

		-- gestion du dossier ouvert (rien pour « Tout » : la ligne d'aide est dessinée à la place)
		gestion:Clear()
		if actif ~= nil then
			local nom = NomDossier(actif)
			local renommer = vgui.Create("LimuleUIButton", gestion)
			renommer:SetVariant("secondary")
			renommer:SetIcon("pencil-simple")
			renommer:SetLabel("Renommer le dossier")
			renommer:SetPos(0, 0)
			renommer:SetTall(gestionH)
			renommer.DoClick = function()
				Demander("Renommer le dossier", "Nouveau nom :", nom, function(txt)
					EnvoyerArchives("dossier_renommer", actif, txt)
				end)
			end

			local supprimer = K.BoutonRouge(UI, vgui.Create("LimuleUIButton", gestion))
			supprimer:SetIcon("trash")
			supprimer:SetLabel("Supprimer le dossier")
			supprimer:SetPos(renommer:GetWide() + S(8), 0)
			supprimer:SetTall(gestionH)
			supprimer.DoClick = function()
				UI.Confirm({
					kind = "danger",
					title = K.Tr("Supprimer le dossier"),
					text = K.Tr("Supprimer le dossier « " .. nom .. " » ?\nLes lettres qu'il contient retournent dans « Tout »."),
					confirm = K.Tr("Supprimer"), cancel = K.Tr("Annuler"),
					guard = false, -- une seule confirmation, comme avant
					onConfirm = function()
						COURRIER.CarnetDossierActif = nil
						EnvoyerArchives("dossier_supprimer", actif)
					end,
				})
			end
		end

		-- lettres du dossier
		liste:Clear()
		liste:GetVBar():SetScroll(0)
		visibles = 0
		for _, l in ipairs(lettres) do
			if actif == nil or l.dossier == actif then
				visibles = visibles + 1
				K.LigneLettre(UI, liste, l, function(lettre) EnvoyerArchives("lire", lettre.id or "") end)
			end
		end
	end
	Rendre()

	return fr
end

net.Receive("Courrier.CarnetOuvrir", function()
	local capMax = net.ReadUInt(16)
	local nd = net.ReadUInt(8)
	local dossiers = {}
	for i = 1, nd do
		dossiers[i] = { id = net.ReadString(), nom = net.ReadString() }
	end
	local n = net.ReadUInt(16)
	local lettres = {}
	for i = 1, n do lettres[i] = net.ReadTable() end
	OuvrirArchives(capMax, dossiers, lettres)
end)

------------------------------------------------------------------------
-- PAGE DE JOURNAL DE GUERRE
------------------------------------------------------------------------

-- etat (facultatif) : { titre, corps, style } pour rouvrir la page en cours (changement d'échelle).
function COURRIER.OuvrirRedactionJournal(etat)
	local UI = K.UIv3()
	if not UI then return K.SansLib() end
	local S = UI.S
	etat = istable(etat) and etat or {}
	local styleActif = etat.style or "plume"
	local titre, corps

	local o = {
		cle = "PanneauJournal", w = 640, h = 660, icone = "notebook", titre = "Écrire une page",
		aide = "Journal de guerre — le " .. COURRIER.FormaterDate(os.time()),
		refaire = function()
			COURRIER.OuvrirRedactionJournal({ titre = titre:GetValue(), corps = corps:GetValue(), style = styleActif })
		end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
	local bh = S(38)
	local barreY = by + H - pad - bh
	local px, py, pw = bx + pad, fr.hautY, W - 2 * pad
	local ph = barreY - S(14) - py
	local m = S(28)

	o.peindre = function()
		K.Papier(UI, px, py, pw, ph)
	end

	-- Titre de la page, sur sa ligne d'écriture
	titre = K.ChampPapier(UI, fr, {
		police = COURRIER.PoliceStyle("machine"),
		attente = "Titre de la page (ex. « Première nuit au front »)",
	})
	titre:SetPos(px + m, py + S(22))
	titre:SetSize(pw - 2 * m, S(30))
	titre:SetValue(etat.titre or "")

	-- Corps de la page, dans l'écriture choisie
	corps = K.ChampPapier(UI, fr, {
		police = COURRIER.PoliceStyle(styleActif), multi = true,
		attente = "Racontez votre journée, soldat...",
	})
	corps:SetPos(px + m, py + S(66))
	corps:SetSize(pw - 2 * m, ph - S(66) - S(22))
	corps:SetValue(etat.corps or "")
	corps.OnChange = function(s) s:SetError(false) end

	-- Barre du bas : écriture, ajouter
	K.ChoixStyle(UI, fr, px, barreY, bh, styleActif, function(id)
		styleActif = id
		corps.entry:SetFont(COURRIER.PoliceStyle(id))
	end)

	local ajouter = vgui.Create("LimuleUIButton", fr)
	ajouter:SetVariant("primary")
	ajouter:SetIcon("plus")
	ajouter:SetLabel("Ajouter au journal")
	ajouter:SetTall(bh)
	ajouter:SetPos(px + pw - ajouter:GetWide(), barreY)
	ajouter.DoClick = function()
		if #string.Trim(corps:GetValue()) == 0 then
			corps:SetError(true)
			K.Dire("La page est vide.", "ERROR", 4)
			return
		end
		-- La page est rangée dans le dossier actuellement ouvert des archives.
		EnvoyerArchives("ecrire",
			string.Left(titre:GetValue(), C.LongueurMaxSujet),
			string.Left(corps:GetValue(), C.LongueurMaxCorps),
			styleActif,
			COURRIER.CarnetDossierActif or "")
		fr.Fermer()
	end

	corps:Focus()
	return fr
end

