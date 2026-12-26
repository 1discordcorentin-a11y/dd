-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_enveloppe.lua
--[[ CLIENT — Éditeur de lettre (enveloppe tenue en main).
     Tout se rédige sur la feuille : expéditeur, destinataire, objet, texte, écriture.

     Refait le 10/11 avec LimuleLib v3 (fenêtre et outils dans cl_ui.lua) : les champs sont des LimuleUIEntry
     écrits à l'encre sur le papier, le destinataire un LimuleUISelect (avant : DComboBox repeint), la recherche
     filtre ses choix, les boutons sont des LimuleUIButton. Même disposition : De et la date, la recherche,
     À, Objet, le texte, puis l'écriture et « Cacheter la lettre » en bas. ]]--

local C = COURRIER.Config
local K = COURRIER.UI

-- Demande au serveur d'ouvrir l'éditeur (appelé par l'arme enveloppe).
function COURRIER.DemanderEditeur()
	net.Start("Courrier.DemanderEditeur")
	net.SendToServer()
end

net.Receive("Courrier.EditerLettre", function()
	local brouillon = net.ReadTable()
	local n = net.ReadUInt(8)
	local annuaire = {}
	for i = 1, n do
		annuaire[i] = {
			sid   = net.ReadString(),
			nom   = net.ReadString(),
			grade = net.ReadString(),
			ligne = net.ReadBool(),
		}
	end
	COURRIER.OuvrirEditeur(brouillon, annuaire)
end)

function COURRIER.OuvrirEditeur(brouillon, annuaire)
	local UI = K.UIv3()
	if not UI then return K.SansLib() end
	local S = UI.S
	brouillon = istable(brouillon) and brouillon or {}
	annuaire = istable(annuaire) and annuaire or {}

	-- Réponse : pré-remplit destinataire + objet si aucun brouillon en cours.
	if istable(COURRIER.PreRemplissage) and not brouillon.dest then
		brouillon.dest  = COURRIER.PreRemplissage.dest
		brouillon.objet = COURRIER.PreRemplissage.objet
	end
	COURRIER.PreRemplissage = nil

	local styleActif = brouillon.style or "machine"
	local champExp, recherche, choixDest, champObjet, champCorps
	local parSid = {}
	-- Destinataire retenu : celui du brouillon (ou de la réponse), puis le dernier choisi dans la liste. Il reste
	-- retenu même quand la recherche l'écarte de la liste.
	local destChoisi = brouillon.dest

	local o = {
		cle = "PanneauEditeur", w = 660, h = 760, icone = "envelope-simple", titre = "Enveloppe militaire",
		aide = "Rédigez votre lettre, cachetez-la, puis postez-la à la boîte aux lettres.",
		refaire = function()
			local sid = destChoisi
			COURRIER.OuvrirEditeur({
				dest = sid, destNom = (sid and parSid[sid] and parSid[sid].nom) or brouillon.destNom,
				expediteur = champExp:GetValue(), objet = champObjet:GetValue(), corps = champCorps:GetValue(),
				style = styleActif,
			}, annuaire)
		end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
	local bh = S(38)
	local barreY = by + H - pad - bh
	local px, py, pw = bx + pad, fr.hautY, W - 2 * pad
	local ph = barreY - S(14) - py
	local m = S(28)
	local ligneH = S(30)
	local yDe, yRecherche, yA, yObjet, yCorps = py + S(20), py + S(60), py + S(100), py + S(140), py + S(186)

	local gras = UI.Font(13, 700)
	local lw = math.max(UI.TextW("De :", gras), UI.TextW("À :", gras), UI.TextW("Objet :", gras)) + S(12)
	local dateTxt = "Le " .. COURRIER.FormaterDate(os.time())
	local dateW = UI.TextW(dateTxt, UI.Font(13, 500))

	o.peindre = function()
		local T = C.Theme
		K.Papier(UI, px, py, pw, ph)
		UI.TextMid("De :", gras, px + m, yDe + ligneH / 2, T.encre)
		UI.TextMid("À :", gras, px + m, yA + ligneH / 2, T.encre)
		UI.TextMid("Objet :", gras, px + m, yObjet + ligneH / 2, T.encre)
		-- date en haut à droite de la feuille (le champ « De » s'arrête avant elle)
		UI.TextMid(dateTxt, UI.Font(13, 500), px + pw - m, yDe + ligneH / 2, T.encrePale, TEXT_ALIGN_RIGHT)
	end

	local machine = COURRIER.PoliceStyle("machine")
	local champX, champW = px + m + lw, pw - 2 * m - lw

	-- De (expéditeur, modifiable — on peut signer d'un pseudonyme)
	local defaut = team.GetName(LocalPlayer():Team()) .. " " .. LocalPlayer():Nick()
	champExp = K.ChampPapier(UI, fr, { police = machine })
	champExp:SetPos(champX, yDe)
	champExp:SetSize(champW - dateW - S(16), ligneH)
	champExp:SetValue(brouillon.expediteur or defaut)

	-- Destinataire : la recherche filtre les choix de la liste
	recherche = K.ChampPapier(UI, fr, {
		police = UI.Font(13, 500), cadre = true, icone = "magnifying-glass",
		attente = "Rechercher un destinataire (nom, grade)...",
	})
	recherche:SetPos(px + m, yRecherche)
	recherche:SetSize(pw - 2 * m, ligneH)

	choixDest = K.ListePapier(UI, vgui.Create("LimuleUISelect", fr))
	choixDest:SetPos(champX, yA)
	choixDest:SetSize(champW, ligneH)
	fr.listes[#fr.listes + 1] = choixDest

	for _, e in ipairs(annuaire) do parSid[e.sid] = e end

	-- Ligne d'un camarade dans la liste : grade sans symbole, nom, « (hors ligne) ».
	local function Libelle(e)
		local grade = K.SansSymbole(e.grade)
		return (grade ~= "" and (grade .. " ") or "") .. (e.nom or "?") .. (e.ligne and "" or K.Tr("  (hors ligne)"))
	end

	--[[ Ce que la liste montre quand le destinataire retenu n'est pas dans ses choix (écarté par la recherche,
	     ou absent de l'annuaire) : son nom, à l'encre pâle. Jamais celui d'un autre. ]]
	local function MontrerRetenu()
		local e = destChoisi and parSid[destChoisi]
		if e then
			choixDest:SetPlaceholder(Libelle(e))
		elseif destChoisi and destChoisi == brouillon.dest and brouillon.destNom then
			choixDest:SetPlaceholder(brouillon.destNom)
		else
			choixDest:SetPlaceholder("— Choisir le destinataire —")
		end
	end

	choixDest.OnSelect = function(s, sid)
		destChoisi = sid
		s.error = nil
		MontrerRetenu()
	end

	local Minus = (Limule.String and Limule.String.Lower) or string.lower
	local function Filtrer(texte)
		local filtre = Minus(string.Trim(texte or ""))
		local choix, trouve = {}, false
		for _, e in ipairs(annuaire) do
			if not COURRIER.DestinataireCourrierBloque(e.sid, e.grade) then
				local cherche = Minus((e.nom or "") .. " " .. (e.grade or "") .. " " .. (e.sid or ""))
				if filtre == "" or string.find(cherche, filtre, 1, true) then
					choix[#choix + 1] = { value = e.sid, label = Libelle(e) }
					if e.sid == destChoisi then trouve = true end
				end
			end
		end
		choixDest:CloseDrop(true)
		choixDest:SetOptions(choix)
		-- le destinataire retenu est coché tant qu'il est dans la liste filtrée ; écarté par la recherche, il
		-- reste retenu (destChoisi) et son nom reste affiché
		choixDest:SetValue(trouve and destChoisi or nil)
	end
	MontrerRetenu()
	recherche.OnChange = function(_, v) Filtrer(v) end
	Filtrer("")

	-- Objet
	champObjet = K.ChampPapier(UI, fr, { police = machine })
	champObjet:SetPos(champX, yObjet)
	champObjet:SetSize(champW, ligneH)
	champObjet:SetValue(brouillon.objet or "")

	-- Texte de la lettre, dans l'écriture choisie
	champCorps = K.ChampPapier(UI, fr, {
		police = COURRIER.PoliceStyle(styleActif), multi = true,
		attente = "Écrivez votre lettre ici...",
	})
	champCorps:SetPos(px + m, yCorps)
	champCorps:SetSize(pw - 2 * m, ph - (yCorps - py) - S(22))
	champCorps:SetValue(brouillon.corps or "")
	champCorps.OnChange = function(s) s:SetError(false) end

	-- Barre du bas : écriture, cacheter
	K.ChoixStyle(UI, fr, px, barreY, bh, styleActif, function(id)
		styleActif = id
		champCorps.entry:SetFont(COURRIER.PoliceStyle(id))
	end)

	local cacheter = vgui.Create("LimuleUIButton", fr)
	cacheter:SetVariant("primary")
	cacheter:SetIcon("seal-check")
	cacheter:SetLabel("Cacheter la lettre")
	cacheter:SetTall(bh)
	cacheter:SetPos(px + pw - cacheter:GetWide(), barreY)
	cacheter.DoClick = function()
		local sid = destChoisi
		local dest = sid and parSid[sid] or nil
		local nom = dest and dest.nom or brouillon.destNom

		if not sid or sid == "" then
			choixDest.error = true
			K.Dire("Écrivez l'adresse : choisissez un destinataire.", "ERROR", 4)
			return
		end
		if #string.Trim(champCorps:GetValue()) == 0 then
			champCorps:SetError(true)
			K.Dire("La lettre est vide.", "ERROR", 4)
			return
		end

		net.Start("Courrier.SauverBrouillon")
			net.WriteString(sid)
			net.WriteString(nom or "?")
			net.WriteString((dest and dest.grade) or "")
			net.WriteString(string.Left(champExp:GetValue(), C.LongueurMaxExpediteur))
			net.WriteString(string.Left(champObjet:GetValue(), C.LongueurMaxSujet))
			net.WriteString(string.Left(champCorps:GetValue(), C.LongueurMaxCorps))
			net.WriteString(styleActif)
		net.SendToServer()
		fr.Fermer()
	end

	champCorps:Focus()
	return fr
end

