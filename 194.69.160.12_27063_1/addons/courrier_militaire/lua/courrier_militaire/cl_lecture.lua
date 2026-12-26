-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_lecture.lua
--[[ CLIENT — Lecture d'une lettre : la feuille de papier (expéditeur, objet, date, tampon du type, texte dans
     l'écriture de son auteur, signature) et, dessous, les boutons du contexte : boîte aux lettres, lettre
     posée dans le monde, archives.

     Refaite le 10/11 avec LimuleLib v3 : fenêtre de K.Fenetre (cl_ui.lua), boutons LimuleUIButton, « Classer
     dans... » en LimuleUISelect (avant : DermaMenu), texte dans un LimuleUIScroll et coupé par UI.Wrap (avant :
     DLabel). Même disposition : la feuille, le tampon en haut à droite, deux rangées de boutons. ]]--

local C = COURRIER.Config
local K = COURRIER.UI

-- Ligne d'aide de l'en-tête : d'où la lettre est ouverte.
local AIDES = {
	[COURRIER.CTX_ATTENTE]  = "Reçue à la boîte aux lettres",
	[COURRIER.CTX_PHYSIQUE] = "Lettre trouvée sur place",
	[COURRIER.CTX_CARNET]   = "Conservée dans vos archives",
}

-- lettre = { id, type, sujet, corps, style, de = {nom,grade,steamid}, date }
-- contexte = COURRIER.CTX_* ; extra = EntIndex de la lettre physique (CTX_PHYSIQUE)
function COURRIER.OuvrirLecture(lettre, contexte, extra)
	if not istable(lettre) then return end
	local UI = K.UIv3()
	if not UI then return K.SansLib() end

	local S = UI.S
	local info = COURRIER.InfosType(lettre.type)
	local exp = lettre.de or {}

	local o = {
		cle = "PanneauLecture", w = 660, h = 740,
		icone = lettre.type == "journal" and "notebook" or "envelope-simple-open",
		titre = info.label, aide = AIDES[contexte],
		refaire = function() COURRIER.OuvrirLecture(lettre, contexte, extra) end,
	}
	local fr = K.Fenetre(UI, o)
	local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad

	-- deux rangées de boutons en bas, la feuille occupe le reste
	local bh = S(38)
	local basY = by + H - pad - bh
	local hautY = basY - S(8) - bh
	local px, py, pw = bx + pad, fr.hautY, W - 2 * pad
	local ph = hautY - S(14) - py
	local m = S(28)

	--------------------------------------------------------------------
	-- La feuille : en-tête, tampon
	--------------------------------------------------------------------

	-- Les valeurs sont tapées à la machine (comme avant) ; le texte suit l'écriture choisie par l'auteur.
	local machine = COURRIER.PoliceStyle("machine")
	local policeCorps = COURRIER.PoliceStyle(lettre.style or "machine")
	-- grade sans le symbole de camp (✠, ✪) : les polices d'écriture ne l'ont pas, il sortirait en petit rectangle
	local grade = K.SansSymbole(exp.grade)
	if grade ~= "" then grade = grade .. " " end
	local expTxt = grade .. (exp.nom or "Inconnu")
	local sujetTxt = lettre.sujet or ""
	local dateTxt = "Le " .. COURRIER.FormaterDate(lettre.date)

	o.peindre = function(s)
		local T = C.Theme
		K.Papier(UI, px, py, pw, ph)

		local gras = UI.Font(13, 700)
		local x = px + m
		if lettre.type == "commandement" then
			UI.TextMid(C.EnTeteCommandement, gras, x, py + S(26), T.encrePale)
		end

		-- tampon du type, penché, dans le coin supérieur droit ; les textes sont coupés avant lui
		local policeTampon = UI.Font(20, 700)
		local tw, th = UI.TextW(info.tampon, policeTampon) + S(36), S(46)
		local cx, cy = px + pw - m - math.floor(tw / 2), py + S(60)
		local mat = Matrix()
		mat:Translate(Vector(cx, cy, 0))
		mat:Rotate(Angle(0, -12, 0))
		mat:Translate(Vector(-cx, -cy, 0))
		local encreTampon = UI.Alpha(info.couleur, 215)
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		cam.PushModelMatrix(mat, true)
			surface.SetDrawColor(encreTampon)
			surface.DrawOutlinedRect(cx - tw / 2, cy - th / 2, tw, th, S(3))
			surface.DrawOutlinedRect(cx - tw / 2 + S(5), cy - th / 2 + S(5), tw - S(10), th - S(10), 1)
			UI.TextMid(info.tampon, policeTampon, cx, cy, encreTampon, TEXT_ALIGN_CENTER)
		cam.PopModelMatrix()
		render.PopFilterMin()
		render.PopFilterMag()

		local lw = math.max(UI.TextW("De :", gras), UI.TextW("Objet :", gras)) + S(10)
		local maxW = (px + pw - m - tw - S(16)) - (x + lw)
		UI.TextMid("De :", gras, x, py + S(52), T.encre)
		UI.Text(UI.Ellipsis(expTxt, machine, maxW), machine, x + lw, py + S(52), T.encre,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.TextMid("Objet :", gras, x, py + S(78), T.encre)
		UI.Text(UI.Ellipsis(sujetTxt, machine, maxW), machine, x + lw, py + S(78), T.encre,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.TextMid(dateTxt, UI.Font(13, 500), x, py + S(104), T.encrePale)

		surface.SetDrawColor(T["liseré"])
		surface.DrawRect(x, py + S(122), pw - 2 * m, 1)
	end

	--------------------------------------------------------------------
	-- Le texte (défile), puis la signature
	--------------------------------------------------------------------

	local defil = vgui.Create("LimuleUIScroll", fr)
	defil:SetPos(px + m, py + S(134))
	defil:SetSize(pw - 2 * m, ph - S(134) - S(22))

	-- Traduit en entier avant d'être coupé : la version anglaise connaît les courriers du serveur (bienvenue).
	local largeur = pw - 2 * m - S(14)
	local lignes = UI.Wrap(K.Tr(lettre.corps or ""), policeCorps, largeur)
	local signature = UI.Wrap("— " .. grade .. (exp.nom or ""), policeCorps, largeur)
	local pas = K.HauteurLigne(policeCorps) + S(2)

	local texte = vgui.Create("Panel", defil)
	texte:Dock(TOP)
	texte:SetTall(#lignes * pas + S(18) + #signature * pas + S(6))
	texte.Paint = function()
		local T = C.Theme
		local y = 0
		for _, ligne in ipairs(lignes) do
			UI.Text(ligne, policeCorps, 0, y, T.encre)
			y = y + pas
		end
		y = y + S(18)
		for _, ligne in ipairs(signature) do
			UI.Text(ligne, policeCorps, 0, y, T.encrePale)
			y = y + pas
		end
	end

	--------------------------------------------------------------------
	-- Boutons : rangée haute (garder, prendre, répondre, classer), rangée basse (détruire, fermer)
	--------------------------------------------------------------------

	local xHaut, xBas = px, px
	local function Bouton(rangee, label, variante, icone)
		local b = vgui.Create("LimuleUIButton", fr)
		b:SetVariant(variante or "secondary")
		if icone then b:SetIcon(icone) end
		b:SetLabel(label)
		b:SetTall(bh)
		if rangee == "haut" then
			b:SetPos(xHaut, hautY)
			xHaut = xHaut + b:GetWide() + S(8)
		else
			b:SetPos(xBas, basY)
			xBas = xBas + b:GetWide() + S(8)
		end
		return b
	end

	local function ActionBoite(action)
		net.Start("Courrier.BoiteAction")
			net.WriteString(action)
			net.WriteString(lettre.id or "")
		net.SendToServer()
		fr.Fermer()
	end

	local function ActionArchives(action, dossier)
		net.Start("Courrier.CarnetAction")
			net.WriteString(action)
			net.WriteString(lettre.id or "")
			if dossier then net.WriteString(dossier) end
		net.SendToServer()
		fr.Fermer()
	end

	-- Répondre : lettres personnelles, expéditeur identifié, autre que soi.
	if lettre.type == "perso" and exp.steamid and exp.steamid ~= "0"
		and exp.steamid ~= LocalPlayer():SteamID64() then
		Bouton("haut", "Répondre", "secondary", "arrow-bend-up-left").DoClick = function()
			if not LocalPlayer():HasWeapon("courrier_enveloppe") then
				K.Dire("Procurez-vous une enveloppe à la boîte pour répondre.", "ERROR", 5)
				return
			end
			COURRIER.PreRemplissage = {
				dest  = exp.steamid,
				objet = "RE: " .. (lettre.sujet or ""),
			}
			fr.Fermer(true) -- l'éditeur s'ouvre à la suite : un seul son
			COURRIER.DemanderEditeur()
		end
	end

	if contexte == COURRIER.CTX_ATTENTE then
		Bouton("haut", "Classer aux archives", "primary", "archive").DoClick = function() ActionBoite("garder") end
		Bouton("haut", "Prendre", "secondary", "hand-grabbing").DoClick = function() ActionBoite("prendre") end
		K.BoutonRouge(UI, Bouton("bas", "Détruire la lettre", "secondary", "trash")).DoClick = function()
			ActionBoite("detruire")
		end

	elseif contexte == COURRIER.CTX_PHYSIQUE then
		-- Lettre posée dans le monde : on peut la ranger dans ses archives (il faut être près des archives).
		local ent = Entity(extra or 0)
		if IsValid(ent) and ent:GetClass() == "courrier_lettre" then
			Bouton("haut", "Ranger aux archives", "primary", "archive").DoClick = function()
				net.Start("Courrier.LettreRanger")
					net.WriteEntity(ent)
				net.SendToServer()
				fr.Fermer()
			end
		end

	elseif contexte == COURRIER.CTX_CARNET then
		-- Archives : classer dans un dossier (liste déroulante), retirer.
		local choix = { { value = "", label = "Aucun dossier" } }
		for _, d in ipairs(COURRIER.DernierDossiers or {}) do
			choix[#choix + 1] = { value = d.id, label = d.nom }
		end
		local classer = vgui.Create("LimuleUISelect", fr)
		classer:SetOptions(choix)
		classer:SetPlaceholder("Classer dans...")
		classer:SetPos(xHaut, hautY)
		classer:SetSize(S(240), bh)
		classer.OnSelect = function(_, dossier) ActionArchives("classer", dossier) end
		fr.listes[#fr.listes + 1] = classer
		xHaut = xHaut + S(240) + S(8)

		K.BoutonRouge(UI, Bouton("bas", "Retirer des archives", "secondary", "trash")).DoClick = function()
			ActionArchives("retirer")
		end
	end

	local fermer = vgui.Create("LimuleUIButton", fr)
	fermer:SetVariant("secondary")
	fermer:SetLabel("Fermer")
	fermer:SetSize(S(120), bh)
	fermer:SetPos(px + pw - S(120), basY)
	fermer.DoClick = function() fr.Fermer() end

	return fr
end

