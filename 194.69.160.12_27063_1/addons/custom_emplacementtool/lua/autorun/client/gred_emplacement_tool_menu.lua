-- oink.industries
-- lua source: addons/custom_emplacementtool/lua/autorun/client/gred_emplacement_tool_menu.lua
--[[ Outil d'emplacement (gred_emp_tool) — menu de construction (clic droit) et fenêtre « Modifier » (clic droit
     sur une pièce finie). CLIENT.

     Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       - cadre plein écran (voile, boîte centrée) dessiné par UI.RoundRect, en-tête icône + titre + aide, croix
         LimuleUIIconButton ; Échap ferme par le hook OnPauseMenuShow, retiré à la fermeture ;
       - menu : liste LimuleUIScroll, une catégorie = un en-tête cliquable + un LimuleUICollapse (repli animé
         par la lib), cases dessinées par UI.RoundRect, UI.DrawIcon et UI.TextMid ;
       - « Modifier » : boutons LimuleUIButton (le rouge de « Supprimer » vient de UI.Colors.Bad) ;
       - polices UI.Font aux tailles sûres (13, 14, 20, 24), couleurs lues dans UI.Colors au dessin, tailles en
         UI.S, sons de la lib ; plus aucun appel à l'ancienne lib (v2), plus de surface.CreateFont.
     Avant : CreateFrame, CreateScrollPanel, CreateCategoryContainer et CreateButton de la v2, cases peintes en
     kaki avec des polices à part (Barlow Condensed, Machine) et le nom en capitales.

     La disposition validée ne change pas (« planche technique », ébauche B du 02/10) : trois cases par rangée,
     rangées par catégorie repliable ; dans une case le calibre en haut à gauche, la pièce dessinée au trait au
     milieu, le nom puis le rôle en bas, quadrillage et repères d'angle ; une pièce pas encore débloquée est
     estompée et dit « Niveau N requis ». Le trait suit le thème : gris au repos, couleur d'accent au survol.

     Images : materials/lbdh/emplacements/<classe>.png (pack Military Stuff 1), traits blancs sur fond
     transparent, teintés ici. Le PNG est étiré à une taille en puissance de 2 pour les mips : son vrai rapport
     largeur / hauteur est dans gred.EmplacementTool.MenuImages (gred_emplacement_tool_images.lua, généré).
     Sans image (pack pas encore à jour), la case montre le calibre à la place.

     Sans la lib v3 : le menu de construction répond dans le chat ; « Modifier » passe par la boîte de question
     du jeu. Rien n'est décidé ici : le serveur revérifie le job, le niveau, la distance et le propriétaire. ]]

gred = gred or {}
gred.EmplacementTool = gred.EmplacementTool or {}

local ET = gred.EmplacementTool

local ECHAP = "gred_emp_tool_fenetre"

local AIDE_MENU     = "Clic gauche pour poser la pièce choisie, R pour la tourner"
local AIDE_MODIFIER = "Réservé au poseur et aux admins"

--------------------------------------------------------------------------------
-- Calibre et rôle d'une pièce (textes de la case)
--------------------------------------------------------------------------------

local function GetEmplacementStats(className, formattedName, catKey)
	-- Textes fixes de la config (poste radio...), quand il n'y a pas de calibre a deviner.
	local override = gred.EmplacementTool.MenuStats and gred.EmplacementTool.MenuStats[className]
	if override then
		return override.Calibre or "Spécial", override.Role or "Soutien / Divers"
	end

	local entTable = scripted_ents.Get(className)
	local calibre = "Inconnu"
	local role = "Soutien"

	if entTable then
		-- 1. Extraction du calibre
		local foundCal = string.match(formattedName, "%d+%.?%d*%s*mm") or string.match(formattedName, "%d+%.?%d*%s*cm")
		if foundCal then
			calibre = foundCal
		elseif entTable.AmmunitionTypes and entTable.AmmunitionTypes[1] and entTable.AmmunitionTypes[1][2] then
			local ammoClass = entTable.AmmunitionTypes[1][2]
			local foundAmmoCal = string.match(ammoClass, "%d+mm") or string.match(ammoClass, "%d+cm")
			if foundAmmoCal then calibre = foundAmmoCal end
		elseif entTable.AmmunitionType then
			local foundAmmoCal = string.match(entTable.AmmunitionType, "%d+mm") or string.match(entTable.AmmunitionType, "%d+cm")
			if foundAmmoCal then calibre = foundAmmoCal end
		end

		-- Fallbacks pour le calibre si non trouvé
		if calibre == "Inconnu" then
			local lowClass = string.lower(className)
			if string.find(lowClass, "m2browning") or string.find(lowClass, "m2gb") then
				calibre = "12.7mm"
			elseif string.find(lowClass, "mg34") or string.find(lowClass, "mg42") then
				calibre = "7.92mm"
			elseif string.find(lowClass, "m1919") or string.find(lowClass, "bar") then
				calibre = "7.62mm"
			elseif string.find(lowClass, "grw34") then
				calibre = "81mm"
			elseif string.find(lowClass, "m1mortar") then
				calibre = "81mm"
			elseif string.find(lowClass, "lefh18") then
				calibre = "105mm"
			elseif string.find(lowClass, "pak40") then
				calibre = "75mm"
			elseif string.find(lowClass, "pak38") then
				calibre = "50mm"
			elseif string.find(lowClass, "pak43") then
				calibre = "88mm"
			elseif string.find(lowClass, "flak36") then
				calibre = "88mm"
			elseif string.find(lowClass, "bofors") then
				calibre = "40mm"
			elseif string.find(lowClass, "trailer_flak") then
				calibre = "20mm"
			end
		end

		-- 2. Détermination du rôle principal
		-- IsAAA n'existe que sur les gred_emp_base : les DCA LVS sont des véhicules,
		-- sans ce champ, et se retrouvaient étiquetées « Soutien ».
		if entTable.IsAAA or string.find(string.lower(className), "bofors") or string.find(string.lower(className), "trailer_flak") then
			role = "Défense Anti-Aérienne"
		elseif entTable.EmplacementType == "Mortar" or string.find(string.lower(className), "mortar") or string.find(string.lower(className), "grw34") then
			role = "Artillerie / Mortier"
		elseif entTable.EmplacementType == "Cannon" or string.find(string.lower(className), "pak") or string.find(string.lower(className), "lefh") or string.find(string.lower(className), "zis") then
			role = "Anti-Blindé / Artillerie"
		elseif entTable.EmplacementType == "MG" then
			role = "Anti-Infanterie"
		end
	end

	if calibre == "Inconnu" and catKey == 5 then
		calibre = "Spécial"
		role = "Soutien / Divers"
	end

	return calibre, role
end

--------------------------------------------------------------------------------
-- Cadre commun aux deux fenêtres
--------------------------------------------------------------------------------

--[[ Panneau plein écran (le voile couvre le jeu) et, dedans, la boîte centrée. La boîte est un panneau à
     part : le hook GredEmplacementTool_EditMenu la reçoit et l'agrandit (SetTall, Center), voir plus bas.
     Rend le panneau plein écran, la boîte et la fonction qui ferme. Une seule fenêtre de l'outil à la fois. ]]
local function Cadre(UI, W, H, icone, titre, aide)
	if IsValid(ET.Fenetre) then ET.Fenetre:Remove() end

	local S = UI.S
	local marge = S(20)

	local fr = vgui.Create("EditablePanel")
	ET.Fenetre = fr
	fr:SetPos(0, 0)
	fr:SetSize(ScrW(), ScrH())
	fr:MakePopup()
	fr:SetAlpha(0)
	fr:AlphaTo(255, 0.16, 0)

	local function Fermer()
		if not IsValid(fr) or fr.ferme then return end
		fr.ferme = true
		UI.Sound("close")
		fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
	end
	fr.Fermer = Fermer

	-- voile : la couleur du thème, à l'opacité des autres menus LBDH. Un clic dessus ne fait rien.
	fr.Paint = function(_, w, h)
		surface.SetDrawColor(UI.Alpha(UI.Colors.Veil, 110))
		surface.DrawRect(0, 0, w, h)
	end

	local boite = vgui.Create("EditablePanel", fr)
	boite:SetSize(W, H)
	boite:SetPos(math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2))
	boite.Close = Fermer -- nom attendu par les abonnés du hook d'édition (ancienne fenêtre : frame:Close())

	boite.Paint = function(s, w, h)
		local C = UI.Colors

		UI.RoundRect(0, 0, w, h, S(12), C.Line)
		UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, C.Surface1)

		-- en-tête : icône dans un rond, titre, aide. Textes traduits avant d'être coupés à la largeur.
		local r = S(18)
		UI.RoundRect(marge, marge, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
		UI.DrawIcon(icone, marge + r, marge + r, 18, C.Accent)

		local tx = marge + r * 2 + S(12)
		local dispo = w - tx - marge - S(28) - S(10)
		UI.TextMidFit(s, ET.Tr(titre), UI.Font(20, 700), tx, marge + S(8), dispo, C.Text)
		UI.TextMidFit(s, ET.Tr(aide), UI.Font(13, 500), tx, marge + S(29), dispo, C.Text2)
	end

	local croix = vgui.Create("LimuleUIIconButton", boite)
	croix:SetIcon("x", 16)
	croix:SetPos(W - marge - croix:GetWide(), marge + S(4))
	croix.DoClick = Fermer

	--[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme. Si une fenêtre de la lib est ouverte
	     par-dessus (UI.Confirm), c'est elle qui se ferme d'abord : son propre hook s'en charge. Pendant le
	     fondu de fermeture, Échap reste retenu. Hook retiré quand la fenêtre disparaît. ]]
	hook.Add("OnPauseMenuShow", ECHAP, function()
		if not IsValid(fr) then
			hook.Remove("OnPauseMenuShow", ECHAP)
			return
		end
		if IsValid(UI.Dialog) then return end
		Fermer()
		return false
	end)

	fr.OnRemove = function()
		-- une fenêtre remplacée par une autre ne retire pas le hook de la suivante
		if ET.Fenetre == fr then
			ET.Fenetre = nil
			hook.Remove("OnPauseMenuShow", ECHAP)
		end
	end

	UI.Sound("open")

	return fr, boite, Fermer
end

--------------------------------------------------------------------------------
-- Cases du menu : « planche technique »
--------------------------------------------------------------------------------

local imagesCases = {}

local function ImageCase(className)
	local mat = imagesCases[className]

	if mat == nil then
		local chemin = "lbdh/emplacements/" .. className .. ".png"

		mat = file.Exists("materials/" .. chemin, "GAME") and Material(chemin, "smooth mips") or false
		if mat and mat:IsError() then mat = false end
		imagesCases[className] = mat
	end

	return mat or nil
end

local function CodeLangue()
	local Lg = LBDH_Langue
	return Lg and Lg.Code and Lg.Code() or "fr"
end

--[[ Textes d'une case, refaits seulement si la langue change (l'échelle, elle, refait toute la fenêtre).
     Traduits ici : UI.TextMidFit coupe ce qui dépasse, et un texte coupé ne serait plus reconnu par la
     version anglaise.
     Sous-titre trop long pour une ligne (fortifications : « 1 constructeur · 3 par pionnier ») : la partie
     après « · » monte en haut à droite, en face du calibre. ]]
local function PreparerTextes(UI, d, w)
	local langue = CodeLangue()
	if d.langue == langue then return end
	d.langue = langue

	local S = UI.S

	d.nomAffiche = ET.Tr(d.nom)
	d.calibreAffiche = ET.Tr(d.calibre)

	-- le nom en 14, en 13 s'il ne tient pas (au-delà, UI.TextMidFit le coupe et l'info-bulle le donne entier)
	d.policeNom = UI.Font(14, 700)
	if UI.TextW(d.nomAffiche, d.policeNom) > w - S(20) then d.policeNom = UI.Font(13, 700) end

	d.bas, d.haut = ET.Tr(d.role), nil

	local avant, apres = string.match(d.role, "^(.-)%s*·%s*(.+)$")
	if avant and not d.verrou then
		local entier = ET.Tr(avant) .. " · " .. ET.Tr(apres)

		if UI.TextW(entier, UI.Font(13, 500)) <= w - S(24) then
			d.bas = entier
		else
			d.bas, d.haut = ET.Tr(avant), ET.Tr(apres)
		end
	end
end

local function PeindreCase(s, w, h)
	local UI = ET.UIv3()
	local d = s.Dessin
	if not UI or not d then return true end

	local S, C = UI.S, UI.Colors

	PreparerTextes(UI, d, w)

	-- une pièce verrouillée ne réagit pas au survol
	local p = UI.Anim(s, "h", (s:IsHovered() and not d.verrou) and 1 or 0, 18)
	local trait = UI.Mix(C.Text2, C.Accent, p) -- gris au repos, accent au survol
	local rayon = S(10)

	UI.RoundRect(0, 0, w, h, rayon, UI.Mix(C.Line, C.Accent, p))
	UI.RoundRect(1, 1, w - 2, h - 2, rayon - 1, UI.Mix(C.Surface2, C.Accent, 0.05 * p))

	-- quadrillage de la planche, entre les coins arrondis
	local pas = S(15)
	surface.SetDrawColor(UI.Alpha(C.Text, 7))
	for x = pas, w - rayon, pas do surface.DrawRect(x, 1, 1, h - 2) end
	for y = pas, h - rayon, pas do surface.DrawRect(1, y, w - 2, 1) end

	-- repères d'angle
	local o, l = S(7), S(8)
	surface.SetDrawColor(UI.Alpha(trait, d.verrou and 45 or (95 + 160 * p)))
	surface.DrawRect(o, o, l, 1)
	surface.DrawRect(o, o, 1, l)
	surface.DrawRect(w - o - l, o, l, 1)
	surface.DrawRect(w - o - 1, o, 1, l)
	surface.DrawRect(o, h - o - 1, l, 1)
	surface.DrawRect(o, h - o - l, 1, l)
	surface.DrawRect(w - o - l, h - o - 1, l, 1)
	surface.DrawRect(w - o - 1, h - o - l, 1, l)

	-- la pièce au trait, entre la ligne du calibre et le nom ; estompée si elle est verrouillée
	local zx, zy, zw, zh = S(22), S(42), w - S(44), h - S(42) - S(66)

	if d.image then
		local iw = math.min(zw, zh * d.rapport)
		local ih = iw / d.rapport

		surface.SetMaterial(d.image)
		surface.SetDrawColor(trait.r, trait.g, trait.b, d.verrou and 80 or 255)
		surface.DrawTexturedRect(math.Round(zx + (zw - iw) / 2), math.Round(zy + (zh - ih) / 2), math.Round(iw), math.Round(ih))
	else
		UI.TextMid(d.calibreAffiche, UI.Font(24, 700), w / 2, math.Round(zy + zh / 2),
			UI.Alpha(C.Text3, d.verrou and 110 or 255), TEXT_ALIGN_CENTER)
	end

	-- ligne du haut : calibre à gauche, éventuel complément du rôle à droite
	local policeHaut = UI.Font(13, 600)
	local lc = UI.TextMid(d.calibreAffiche, policeHaut, S(16), S(24), d.verrou and C.Text3 or C.Text2)

	if d.haut then
		UI.TextMidFit(s, d.haut, UI.Font(13, 500), w - S(16), S(24), w - S(32) - lc - S(10), C.Text3, TEXT_ALIGN_RIGHT)
	end

	UI.TextMidFit(s, d.nomAffiche, d.policeNom, w / 2, h - S(44), w - S(20),
		d.verrou and C.Text3 or UI.Mix(C.Text, C.Accent, p), TEXT_ALIGN_CENTER)

	if d.verrou then
		-- « Niveau N requis » à la place du rôle, en couleur d'accent : c'est l'information utile
		local police = UI.Font(13, 600)
		local x = math.Round((w - UI.TextW(d.bas, police) - S(20)) / 2)

		UI.DrawIcon("lock", x + S(7), h - S(22), 14, C.Accent)
		UI.TextMid(d.bas, police, x + S(20), h - S(22), C.Accent)
	else
		UI.TextMidFit(s, d.bas, UI.Font(13, 500), w / 2, h - S(22), w - S(20), C.Text3, TEXT_ALIGN_CENTER)
	end

	return true
end

-- Categories dans l'ordre de leur champ Ordre (sinon de leur indice), pas dans
-- l'ordre alphabetique : armes, puis DCA et transmissions, puis murs et bunkers.
local function CategoriesDansLOrdre(EmplacementList)
	local ordre = {}

	for k in pairs(EmplacementList) do ordre[#ordre + 1] = k end

	table.sort(ordre, function(a, b)
		local oa, ob = EmplacementList[a].Ordre or a * 10, EmplacementList[b].Ordre or b * 10
		if oa ~= ob then return oa < ob end
		return a < b
	end)

	local i = 0

	return function()
		i = i + 1
		local k = ordre[i]
		if k then return k, EmplacementList[k] end
	end
end

-- Pièces que le job du joueur peut voir, par catégorie non vide. Même tri qu'avant.
local function CategoriesDuJoueur(ply)
	local EmplacementList = gred.GetEmplacementList()
	local Team = ply:Team()
	local Niveau = gred.EmplacementTool.PlayerLevel(ply)
	local categories = {}

	for k,v in CategoriesDansLOrdre(EmplacementList) do
		local allowedItems = {}

		for EmplacementID, EmplacementTab in pairs(v.Tab) do
			local ClassName = EmplacementTab.ClassName

			local allowed = true
			if gred.EmplacementTool.TeamWhiteList then
				local whitelist = gred.EmplacementTool.GetTeamConfig(Team, gred.EmplacementTool.TeamWhiteList)
				if not whitelist or not whitelist[ClassName] then allowed = false end
			end
			if allowed and gred.EmplacementTool.TeamBlackList then
				local blacklist = gred.EmplacementTool.GetTeamConfig(Team, gred.EmplacementTool.TeamBlackList)
				if blacklist and blacklist[ClassName] then allowed = false end
			end

			if allowed then
				-- Piece du job pas encore debloquee : montree, mais verrouillee
				local requis = gred.EmplacementTool.RequiredLevel(Team, ClassName)

				table.insert(allowedItems, {
					id = EmplacementID,
					class = ClassName,
					name = EmplacementTab.Name,
					catKey = k,
					requis = requis > Niveau and requis or nil,
				})
			end
		end

		-- Pieces debloquees d'abord, les autres par niveau croissant
		table.sort(allowedItems, function(a, b)
			if (a.requis or 0) ~= (b.requis or 0) then return (a.requis or 0) < (b.requis or 0) end
			return a.id < b.id
		end)

		if #allowedItems > 0 then
			categories[#categories + 1] = { cle = k, nom = v.Name, pieces = allowedItems }
		end
	end

	return categories
end

--------------------------------------------------------------------------------
-- Menu de construction
--------------------------------------------------------------------------------

local PAR_RANGEE = 3

function ET.OuvrirMenu(Weapon)
	local UI = ET.UIv3()
	if not UI then
		ET.DireChat("Le menu de construction demande LimuleLib v3.")
		return
	end

	local S = UI.S
	local categories = CategoriesDuJoueur(LocalPlayer())

	local W = math.min(S(800), ScrW() - S(40))
	local H = math.min(S(900), ScrH() - S(40))
	local marge, haut = S(20), S(80)
	local ecart = S(12)
	local grilleW = W - 2 * marge
	local caseW = math.floor((grilleW - (PAR_RANGEE - 1) * ecart) / PAR_RANGEE)
	local caseH = math.Round(caseW * 0.88)

	local fr, boite, Fermer = Cadre(UI, W, H, "hammer", "Menu de construction d'emplacements", AIDE_MENU)

	-- La liste déborde de S(14) dans la marge de droite : la barre de défilement s'y loge, et les cases
	-- gardent la même largeur qu'il y ait une barre ou non.
	local liste = vgui.Create("LimuleUIScroll", boite)
	liste:SetPos(marge, haut)
	liste:SetSize(grilleW + S(14), H - haut - marge)

	if #categories == 0 then
		liste.PaintOver = function(_, _, h)
			UI.TextMid("Aucune pièce à construire pour ce poste.", UI.Font(14, 500), grilleW / 2, h / 2,
				UI.Colors.Text3, TEXT_ALIGN_CENTER)
		end
	end

	-- État ouvert / replié de chaque catégorie, gardé sur l'arme comme avant
	Weapon.CategoryStates = Weapon.CategoryStates or {}

	for i, cat in ipairs(categories) do
		local ouvert = Weapon.CategoryStates[cat.nom]
		if ouvert == nil then ouvert = true end

		local entete = vgui.Create("DButton", liste)
		entete:SetText("")
		entete:Dock(TOP)
		entete:SetTall(S(34))
		entete:DockMargin(0, i > 1 and S(12) or 0, 0, S(10))

		local bloc = vgui.Create("LimuleUICollapse", liste)
		bloc:Dock(TOP)

		entete.Paint = function(s, _, h)
			local C = UI.Colors
			local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)

			UI.RoundRect(0, 0, grilleW, h, S(8), UI.Mix(C.Surface2, C.Surface3, hov))
			UI.DrawIcon(bloc.open and "caret-down" or "caret-right", S(16), math.Round(h / 2), 14, C.Text2)
			UI.TextMid(cat.nom, UI.Font(14, 700), S(32), h / 2, C.Text)
			UI.TextMid(tostring(#cat.pieces), UI.Font(13, 500), grilleW - S(14), h / 2, C.Text3, TEXT_ALIGN_RIGHT)
			return true
		end
		entete.DoClick = function()
			local etat = not bloc.open

			bloc:SetOpen(etat)
			if IsValid(Weapon) then Weapon.CategoryStates[cat.nom] = etat end
			UI.Sound(etat and "expand" or "collapse")
		end

		-- grille : positions posées à la main, la taille des cases ne dépend pas de la barre de défilement
		local rangees = math.ceil(#cat.pieces / PAR_RANGEE)
		local grille = vgui.Create("Panel", bloc.content)
		grille:Dock(TOP)
		grille:SetTall(rangees * caseH + (rangees - 1) * ecart)

		for n, item in ipairs(cat.pieces) do
			local case = vgui.Create("DButton", grille)
			case:SetText("")
			case:SetSize(caseW, caseH)
			case:SetPos(((n - 1) % PAR_RANGEE) * (caseW + ecart), math.floor((n - 1) / PAR_RANGEE) * (caseH + ecart))

			local calibre, role = GetEmplacementStats(item.class, item.name, cat.cle)
			local image = ImageCase(item.class)
			local rapport = image and gred.EmplacementTool.MenuImages and gred.EmplacementTool.MenuImages[item.class]

			if image and not rapport then
				rapport = image:GetInt("$realwidth") / math.max(1, image:GetInt("$realheight"))
			end

			case.Dessin = {
				verrou = item.requis ~= nil, -- niveau general pas atteint : case eteinte
				nom = item.name or "",
				calibre = calibre,
				role = item.requis and ("Niveau " .. item.requis .. " requis") or role,
				image = image,
				rapport = rapport or 1,
			}
			case.Paint = PeindreCase

			case.DoClick = function()
				if item.requis then
					UI.Sound("refused")
					return
				end

				if not IsValid(Weapon) then
					Fermer()
					return
				end

				net.Start("gred_net_emplacementtool_selectemplacement")
					net.WriteUInt(item.catKey, 3)
					net.WriteUInt(item.id, 8)
				net.SendToServer()

				Weapon.LastSelectedEmplacement = item.class
				UI.Sound("click")
				Fermer()
			end
		end

		-- hauteur du contenu connue tout de suite : la catégorie s'ouvre à sa taille, sans se déplier
		bloc.content:InvalidateLayout(true)
		bloc:SetOpen(ouvert, true)
		bloc:SetTall(ouvert and bloc.content:GetTall() or 0)
	end

	-- l'outil n'est plus en main (mort, arme retirée) : la fenêtre ne sert plus à rien
	fr.Think = function()
		if not IsValid(Weapon) or LocalPlayer():GetActiveWeapon() ~= Weapon then Fermer() end
	end

	fr.Rouvrir = function() ET.OuvrirMenu(Weapon) end

	return fr
end

net.Receive("gred_net_emplacementtool_menu",function()
	local Weapon = LocalPlayer():GetActiveWeapon()

	if not IsValid(Weapon) or not Weapon.GetClass or Weapon:GetClass() != "gred_emp_tool" then return end

	ET.OuvrirMenu(Weapon)
end)

--------------------------------------------------------------------------------
-- Fenêtre « Modifier »
--------------------------------------------------------------------------------

--[[ Hook GredEmplacementTool_EditMenu(frame, container, ent) : d'autres addons ajoutent leurs lignes entre
     « Figer » et « Supprimer » (peinture des canons, lbdh_canons). Le contrat ne change pas :
       frame     : la boîte ; frame:Close() ferme la fenêtre, frame:GetTall() / SetTall() / Center() marchent ;
       container : panneau où ranger ses lignes par Dock(TOP) ;
     et l'abonné agrandit la boîte de la hauteur de ce qu'il ajoute, comme avant. ]]
function ET.OuvrirModifier(Weapon, ent)
	local phys = gred.EmplacementTool.GetEmplacementPhysics(ent)
	local nom = GetFormatedEmplacementName(ent) or "Emplacement"
	-- KeepFrozen (fortifications) : le serveur refuse de les liberer, pas de bouton
	local liberable = not gred.EmplacementTool.GetBuildSettings(ent:GetClass()).KeepFrozen
	local libre = IsValid(phys) and phys:IsMotionEnabled()
	local texteFiger = IsValid(phys) and (libre and "Figer l'emplacement" or "Libérer l'emplacement") or "Figer / Libérer"

	local function Figer()
		net.Start("gred_net_emplacementtool_togglemotion")
		net.SendToServer()
	end

	local function Supprimer()
		net.Start("gred_net_emplacementtool_remove")
		net.SendToServer()
	end

	local UI = ET.UIv3()

	if not UI then
		-- sans la lib v3 : la boîte de question du jeu, les mêmes actions
		if liberable then
			Derma_Query(AIDE_MODIFIER, "Modifier " .. nom, texteFiger, Figer, "Supprimer l'emplacement", Supprimer, "Annuler")
		else
			Derma_Query(AIDE_MODIFIER, "Modifier " .. nom, "Supprimer l'emplacement", Supprimer, "Annuler")
		end
		return
	end

	local S = UI.S
	local marge, haut = S(20), S(78)
	local boutonH, ecart = S(38), S(12)
	local titre = "Modifier " .. nom
	-- la boîte s'élargit pour un nom long (« Canon de 3 pouces M5 (affût M1) ») : rond, titre, croix et marges
	local W = math.Clamp(UI.TextW(ET.Tr(titre), UI.Font(20, 700)) + S(20 + 36 + 12 + 10 + 28 + 20) + S(4), S(400), S(600))
	local H = haut + (liberable and (boutonH + ecart) or 0) + boutonH + marge

	local fr, boite, Fermer = Cadre(UI, W, H, "wrench", titre, AIDE_MODIFIER)

	local contenu = vgui.Create("Panel", boite)
	boite.PerformLayout = function(_, w, h)
		contenu:SetPos(marge, haut)
		contenu:SetSize(w - 2 * marge, h - haut - marge)
	end

	if liberable then
		local figer = vgui.Create("LimuleUIButton", contenu)
		figer:SetVariant("secondary")
		figer:SetIcon((IsValid(phys) and not libre) and "lock-open" or "lock")
		figer:SetLabel(texteFiger)
		figer:Dock(TOP)
		figer:DockMargin(0, 0, 0, ecart)
		figer:SetTall(boutonH)
		figer.DoClick = function()
			Fermer()
			Figer()
		end
	end

	-- Une ligne d'un autre addon qui plante ne doit pas emporter le bouton « Supprimer ».
	local ok, err = pcall(hook.Run, "GredEmplacementTool_EditMenu", boite, contenu, ent)
	if not ok then ErrorNoHalt("[gred_emp_tool] GredEmplacementTool_EditMenu : " .. tostring(err) .. "\n") end

	local supprimer = vgui.Create("LimuleUIButton", contenu)
	supprimer:SetIcon("trash")
	supprimer:SetLabel("Supprimer l'emplacement")
	supprimer:Dock(TOP)
	supprimer:SetTall(boutonH)
	supprimer.DoClick = function()
		Fermer()
		Supprimer()
	end

	-- les abonnés du hook ont pu agrandir la boîte : on la recentre
	boite:SetPos(math.floor((ScrW() - boite:GetWide()) / 2), math.floor((ScrH() - boite:GetTall()) / 2))
	boite:InvalidateLayout(true)

	local rouge
	fr.Think = function()
		-- l'outil n'est plus en main ou la pièce a disparu : la fenêtre ne sert plus à rien
		if not IsValid(ent) or not IsValid(Weapon) or LocalPlayer():GetActiveWeapon() ~= Weapon then
			Fermer()
			return
		end

		-- rouge du thème, relu s'il change pendant que la fenêtre est ouverte
		local C = UI.Colors
		if rouge ~= C.Bad then
			rouge = C.Bad
			supprimer:SetColors(C.Bad, UI.Mix(C.Bad, C.Text, 0.14), C.OnBad)
		end
	end
	fr.Think()

	fr.Rouvrir = function()
		if IsValid(ent) then ET.OuvrirModifier(Weapon, ent) end
	end

	return fr
end

net.Receive("gred_net_emplacementtool_edit",function()
	local Weapon = LocalPlayer():GetActiveWeapon()

	if not IsValid(Weapon) or not Weapon.GetClass or Weapon:GetClass() != "gred_emp_tool" then return end

	local EyeTrace = LocalPlayer():GetEyeTrace()

	if not IsValid(EyeTrace.Entity) then return end

	local ent = gred.EmplacementTool.GetEditableEmplacement(EyeTrace.Entity)

	if not IsValid(ent) or ent:GetPos():DistToSqr(EyeTrace.StartPos) > Weapon.MaxSpawnDistanceSqr or ent:GetNWFloat("BuildPercentage",100) < 100 then return end

	ET.OuvrirModifier(Weapon, ent)
end)

-- L'échelle de l'interface change : la fenêtre ouverte se refait à la bonne taille.
hook.Add("Limule.UI.ScaleChanged", ECHAP, function()
	local fr = ET.Fenetre
	if not (IsValid(fr) and fr.Rouvrir) or fr.ferme then return end

	timer.Simple(0, function()
		if IsValid(fr) and ET.Fenetre == fr and not fr.ferme then fr.Rouvrir() end
	end)
end)

