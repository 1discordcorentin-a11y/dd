-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/sh_peintures.lua
-- LBDH Canons : peintures des pièces allemandes (sa demande du 25/10 : « pas le camo sable en skin
-- de base, c'est bien en option de skin »). Chaque pièce porte une peinture de base à la pose (gris
-- foncé ou vert olive : son choix sur les ébauches) ; le poseur, ou un admin, en change dans le menu
-- « Modifier » de l'outil d'emplacement (clic droit sur la pièce).
--
-- Mécanique : SetSubMaterial sur toutes les parties de la pièce (tube, berceau, affût, roues), matériau
-- par matériau, d'après le nom court du matériau d'origine ; skin 0, celui des matériaux remplacés.
-- Le serveur pose la peinture et le moteur la réseaute (sous-matériaux de l'entité). Une peinture dont
-- les matériaux manquent sur le serveur n'est pas posée : la pièce garde ses matériaux d'origine au lieu
-- d'un damier (contenu pas encore publié).
--
-- Interface (client, en bas du fichier) : la ligne « Peinture » de la fenêtre « Modifier », faite avec les
-- composants de LimuleLib v3. Message réseau lbdh_canons_peinture et contrôles du serveur inchangés.

local C = LBDH_CANONS

C.PEINTURE_BASE = "gris"   -- gris foncé RAL 7021 : son choix du 26/10 (le sable reste en option dans le menu)
C.DOSSIER_PEINTURES = "models/lbdh/canons/peintures"
C.OrdrePeintures = { "gris", "vert", "sable", "camo", "hiver", "hivercamo" }
C.NomsPeintures = {
	gris  = { court = "Gris",  long = "Gris foncé, RAL 7021 (ordre du 31/07/1940, jusqu'en février 1943)" },
	vert  = { court = "Vert",  long = "Vert olive, RAL 6003 (couleur de base de fin 1944)" },
	sable = { court = "Sable", long = "Sable, RAL 7028 dunkelgelb (février 1943 à fin 1944)" },
	camo = { court = "Camo", long = "Camouflage d'origine (texture d'origine du jeu)" },
	hiver = { court = "Hiver", long = "Badigeon d'hiver d'origine (texture d'origine du jeu)" },
	hivercamo = { court = "Hiver camo", long = "Camouflage d'hiver d'origine (texture d'origine du jeu)" },
	-- 29/10 (essais) : pièces sans peinture de base (les US n'ont que « hiver ») : on doit pouvoir revenir à la
	-- texture d'origine, sinon la ligne Peinture n'avait qu'un choix et n'apparaissait jamais. Hors OrdrePeintures.
	origine = { court = "Origine", long = "Texture d'origine de la pièce" },
}
-- Pastille de couleur du menu (teinte moyenne de la peinture en jeu)
C.TeintesPeintures = { gris = Color(75, 77, 77), vert = Color(87, 92, 64), sable = Color(145, 128, 87),
	camo = Color(118, 104, 70), hiver = Color(205, 205, 200), hivercamo = Color(170, 165, 150), origine = Color(95, 98, 78) }

-- dossier : sous-dossier de C.DOSSIER_PEINTURES ; materiaux : noms courts (minuscules) des matériaux du
-- skin 0 ; jeux : peintures offertes par la pièce (pièces US : variantes Panpito seulement) ; base : peinture
-- posée à la création si ce n'est pas C.PEINTURE_BASE.
C.Peintures = {
	-- Pièces Panpito : généré par forge-simfphys/sources_jeux/panpito/integration_panpito.py d'après
	-- peintures_panpito.json (gris / vert / sable sur les pièces allemandes, variantes Panpito camo / hiver / hivercamo)
	gred_emp_panpito_gpf_us_155 = { dossier = "gpf_us_155", materiaux = { "155mm_gpf_us", "155mm_schneider_us" }, jeux = { "hiver" } },
	gred_emp_panpito_grw34_81 = { dossier = "grw34_81", materiaux = { "srgw34" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_grw42_120 = { dossier = "grw42_120", materiaux = { "grw42", "wheels_all" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_lefh18_105 = { dossier = "lefh18_105", materiaux = { "lefh18" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_flak37_37 = { dossier = "flak37_37", materiaux = { "flak37" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_flakvierling38_20 = { dossier = "flakvierling38_20", materiaux = { "flakvierling" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_lefh18_40_105 = { dossier = "lefh18_40_105", materiaux = { "lefh_18_40" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_m1897_75 = { dossier = "m1897_75", materiaux = { "75mm_m1897" }, jeux = { "hiver" } },
	gred_emp_panpito_m1a1_90 = { dossier = "m1a1_90", materiaux = { "90mm_m1_aa" }, jeux = { "hiver" } },
	gred_emp_panpito_m1_114 = { dossier = "m1_114", materiaux = { "4_5inch_m1_howitzer" }, jeux = { "hiver" } },
	gred_emp_panpito_m1_155 = { dossier = "m1_155", materiaux = { "155mm_m1" }, jeux = { "hiver" } },
	gred_emp_panpito_m1_57 = { dossier = "m1_57", materiaux = { "57mm_m1" }, jeux = { "hiver" } },
	gred_emp_panpito_m1_81 = { dossier = "m1_81", materiaux = { "81mm_m1" }, jeux = { "hiver" } },
	gred_emp_panpito_m2_107 = { dossier = "m2_107", materiaux = { "4_2_inch_m2_mortar" }, jeux = { "hiver" } },
	gred_emp_panpito_m2_60 = { dossier = "m2_60", materiaux = { "m2_mortar" }, jeux = { "hiver" } },
	gred_emp_panpito_m2a1_105 = { dossier = "m2a1_105", materiaux = { "105mm_m2a1" }, jeux = { "hiver" } },
	gred_emp_panpito_m3_105 = { dossier = "m3_105", materiaux = { "105mm_m3" }, jeux = { "hiver" } },
	gred_emp_panpito_m3_37 = { dossier = "m3_37", materiaux = { "37mm_m3a1" }, jeux = { "hiver" } },
	gred_emp_panpito_m3a3_75 = { dossier = "m3a3_75", materiaux = { "75mm_m3a3" }, jeux = { "hiver" } },
	gred_emp_panpito_m5_m1_76 = { dossier = "m5_m1_76", materiaux = { "3inch_m5_early" }, jeux = { "hiver" } },
	gred_emp_panpito_m5_m6_76 = { dossier = "m5_m6_76", materiaux = { "3inch_m5_late" }, jeux = { "hiver" } },
	gred_emp_panpito_nbw35_100 = { dossier = "nbw35_100", materiaux = { "nbw35" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_nbw41_150 = { dossier = "nbw41_150", materiaux = { "nebel_wheel", "nebel" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_nbw42_210 = { dossier = "nbw42_210", materiaux = { "nbw42" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_nbw42_300 = { dossier = "nbw42_300", materiaux = { "nebelwerfer42" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_pak36_37 = { dossier = "pak36_37", materiaux = { "pak36" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_pak38_50 = { dossier = "pak38_50", materiaux = { "pak38" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_pak40_75 = { dossier = "pak40_75", materiaux = { "pak40" }, jeux = { "gris", "vert", "sable", "camo", "hiver", "hivercamo" } },
	gred_emp_panpito_pak43_88 = { dossier = "pak43_88", materiaux = { "pak43" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_pak9738_75 = { dossier = "pak9738_75", materiaux = { "75mm_pak9738" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_pakt_47 = { dossier = "pakt_47", materiaux = { "pak34t" }, jeux = { "gris", "vert", "sable", "hiver" } },
	gred_emp_panpito_rocketproj_50 = { dossier = "rocketproj_50", materiaux = { "lca_barge" }, jeux = {  } },
	gred_emp_panpito_sfh18_150 = { dossier = "sfh18_150", materiaux = { "sfh18" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
	gred_emp_panpito_sig33_150 = { dossier = "sig33_150", materiaux = { "sig33", "details" }, jeux = { "gris", "vert", "sable" } },
	gred_emp_panpito_sk18_105 = { dossier = "sk18_105", materiaux = { "sk18_105" }, jeux = { "gris", "vert", "sable", "camo", "hiver" } },
}
for _, def in pairs(C.Peintures) do
	def.index = {}
	for _, m in ipairs(def.materiaux) do def.index[m] = true end
end

function C.CheminPeinture(def, jeu, mat)
	return C.DOSSIER_PEINTURES .. "/" .. def.dossier .. "/" .. jeu .. "/" .. mat
end

-- La peinture existe-t-elle chez nous (serveur : contenu monté ; client : contenu téléchargé) ?
function C.PeintureDisponible(def, jeu)
	if not C.NomsPeintures[jeu] then return false end
	-- « origine » : seulement pour une pièce sans peinture de base (sinon la base joue ce rôle)
	if jeu == "origine" then return not C.PeintureDisponible(def, def.base or C.PEINTURE_BASE) end
	def.dispo = def.dispo or {}
	if def.dispo[jeu] == nil then
		def.dispo[jeu] = file.Exists("materials/" .. C.CheminPeinture(def, jeu, def.materiaux[1]) .. ".vmt", "GAME")
	end
	return def.dispo[jeu]
end

-- Parties visibles d'une pièce : le tube (l'entité gred_emp elle-même), l'affût, le berceau, les roues
function C.Parties(ent)
	local t = { ent }
	for _, getter in ipairs({ "GetHull", "GetYaw", "GetWheels" }) do
		local f = ent[getter]
		if f then
			local ok, e = pcall(f, ent)
			if ok and IsValid(e) and e ~= ent then t[#t + 1] = e end
		end
	end
	return t
end

if SERVER then
	util.AddNetworkString("lbdh_canons_peinture")

	-- Pose la peinture `jeu` (ou la peinture actuelle, ou celle de base) sur toutes les parties.
	function C.AppliquerPeinture(ent, jeu)
		if not IsValid(ent) then return false end
		local def = C.Peintures[ent:GetClass()]
		if not def then return false end
		jeu = jeu or ent.LBDH_Peinture or def.base or C.PEINTURE_BASE
		if not C.PeintureDisponible(def, jeu) then return false end
		if ent:GetSkin() ~= 0 then ent:SetSkin(0) end   -- le Think de Gredwitch recopie ce skin sur les parties
		for _, e in ipairs(C.Parties(ent)) do
			if e:GetSkin() ~= 0 then e:SetSkin(0) end
			for i, chemin in ipairs(e:GetMaterials()) do
				local court = string.lower(string.GetFileFromFilename(chemin))
				if def.index[court] then
					e:SetSubMaterial(i - 1, jeu ~= "origine" and C.CheminPeinture(def, jeu, court) or "")
				end
			end
		end
		ent.LBDH_Peinture = jeu
		ent:SetNW2String("lbdh_peinture", jeu)
		return true
	end

	-- Peinture de base à la création (outil d'emplacement, menu de spawn, duplication) : les parties sont
	-- créées dans Initialize, pendant le Spawn qui suit ents.Create, donc présentes à la frame suivante.
	hook.Add("OnEntityCreated", "lbdh_canons_peinture", function(ent)
		if not C.Peintures[ent:GetClass()] then return end
		timer.Simple(0, function()
			if IsValid(ent) and not ent.LBDH_Peinture then C.AppliquerPeinture(ent) end
		end)
	end)

	-- Choix dans le menu « Modifier » de l'outil : mêmes contrôles que Figer / Supprimer
	-- (custom_emplacementtool, gred_emplacement_tool_sv.lua) : pièce visée par le serveur lui-même.
	net.Receive("lbdh_canons_peinture", function(_, ply)
		local jeu = net.ReadString()
		if not IsValid(ply) or not C.NomsPeintures[jeu] then return end
		if (ply.LBDH_PeintureSuivante or 0) > CurTime() then return end
		ply.LBDH_PeintureSuivante = CurTime() + 1

		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= "gred_emp_tool" then return end
		local outil = gred and gred.EmplacementTool
		if not outil or not outil.GetEditableEmplacement then return end

		local tr = ply:GetEyeTrace()
		if not IsValid(tr.Entity) then return end
		local ent = outil.GetEditableEmplacement(tr.Entity)
		if not IsValid(ent) or not C.Peintures[ent:GetClass()] then return end
		if ent:GetPos():DistToSqr(tr.StartPos) > (wep.MaxSpawnDistanceSqr or 250000) then return end
		if ent:GetNWFloat("BuildPercentage", 100) < 100 then return end
		if ent.GredOwner ~= ply and not ply:IsAdmin() then return end

		if C.AppliquerPeinture(ent, jeu) then
			ent:EmitSound("physics/metal/metal_box_impact_soft" .. math.random(1, 3) .. ".wav", 65, 110)
		end
	end)
else
	--[[ Ligne « Peinture » de la fenêtre « Modifier » de l'outil d'emplacement, ajoutée par le hook
	     GredEmplacementTool_EditMenu(frame, container, ent) de custom_emplacementtool, entre « Figer » et
	     « Supprimer ».

	     Refaite le 10/11 avec LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib v3 ») :
	       - une peinture = un LimuleUIButton (fond, survol, appui et son du clic sont ceux de la lib) ; dedans, la
	         pastille (UI.RoundRect) et le nom (UI.TextMid) sont centrés ensemble ;
	       - les boutons se rangent sur autant de rangées qu'il en faut pour que le nom le plus long tienne en
	         entier : six peintures = trois et trois dans la fenêtre étroite (avant : une seule rangée, « Camo »
	         et « Hiver camo » coupés) ;
	       - peinture portée : nom en couleur d'accent (comme avant) et pastille cerclée d'accent ;
	       - description longue en info-bulle de la lib (LimuleTip), police UI.Font(13), tailles en UI.S, couleurs
	         lues dans UI.Colors au dessin ; plus aucun appel à l'ancienne lib (v2).
	     Sans la lib v3, la fenêtre « Modifier » est la boîte de question du jeu et n'appelle pas ce hook : pas de
	     ligne Peinture. Rien n'est décidé ici : le serveur revérifie l'outil, la pièce visée et le poseur. ]]

	-- Limule.UI complète, bouton compris ; nil sinon (lib absente, pas démarrée, ou plantée au démarrage).
	local function UIv3()
		local L = Limule
		if not L or not L.Booted or L.BootError then return nil end

		local UI = L.UI
		if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Font and UI.S and UI.TextMid
			and UI.TextW and UI.Mix) then
			return nil
		end
		if not vgui.GetControlTable("LimuleUIButton") then return nil end

		return UI
	end

	-- La version anglaise (lbdh_langue) traduit au dessin ; un texte qu'on mesure pour le placer, ou que la lib
	-- coupe en lignes (info-bulle), doit être traduit avant.
	local function Tr(texte)
		local Lg = LBDH_Langue
		if Lg and Lg.T then return Lg.T(texte) end
		return texte
	end

	hook.Add("GredEmplacementTool_EditMenu", "lbdh_canons_peinture", function(frame, container, ent)
		local def = IsValid(ent) and C.Peintures[ent:GetClass()]
		if not def then return end

		local UI = UIv3()
		if not UI then return end

		local jeux = {}
		if C.PeintureDisponible(def, "origine") then jeux[1] = "origine" end
		for _, jeu in ipairs(def.jeux or C.OrdrePeintures) do
			if C.PeintureDisponible(def, jeu) then jeux[#jeux + 1] = jeu end
		end
		if #jeux < 2 then return end

		local actuelle = ent:GetNW2String("lbdh_peinture", "")
		if actuelle == "" and jeux[1] == "origine" then actuelle = "origine" end

		local S = UI.S
		local titreH, boutonH, ecart = S(24), S(34), S(8)
		local pastille = math.floor(S(12) / 2) * 2 -- diamètre pair : un rond net
		local espace, bord = S(7), S(6)            -- entre la pastille et le nom ; marge mini de chaque côté

		-- Largeur offerte : celle du panneau de l'outil, une fois la fenêtre mise en page.
		frame:InvalidateLayout(true)
		local largeur = container:GetWide()
		if largeur < S(200) then largeur = frame:GetWide() - 2 * S(20) end

		-- Autant de boutons par rangée que le nom le plus long le permet, puis des rangées équilibrées
		-- (six peintures : trois et trois, pas quatre et deux).
		local police = UI.Font(13, 600)
		local besoin = 0
		for _, jeu in ipairs(jeux) do
			besoin = math.max(besoin, UI.TextW(Tr(C.NomsPeintures[jeu].court), police))
		end
		besoin = besoin + pastille + espace + 2 * bord

		local parRangee = math.Clamp(math.floor((largeur + ecart) / (besoin + ecart)), 1, #jeux)
		local rangees = math.ceil(#jeux / parRangee)
		parRangee = math.ceil(#jeux / rangees)

		local bloc = vgui.Create("Panel", container)
		bloc:Dock(TOP)
		bloc:DockMargin(0, 0, 0, S(12))
		bloc:SetTall(titreH + rangees * boutonH + (rangees - 1) * ecart)
		bloc.Paint = function()
			UI.TextMid("Peinture", UI.Font(13, 600), 0, S(9), UI.Colors.Text2)
		end

		local boutons = {}

		-- Chaque rangée occupe toute la largeur (une dernière rangée plus courte a des boutons plus larges).
		bloc.PerformLayout = function(_, w)
			for i, b in ipairs(boutons) do
				local rang = math.floor((i - 1) / parRangee)
				local col = (i - 1) % parRangee
				local dansLeRang = math.min(parRangee, #boutons - rang * parRangee)
				local bw = (w - ecart * (dansLeRang - 1)) / dansLeRang
				local x0 = math.Round(col * (bw + ecart))

				b:SetPos(x0, titreH + rang * (boutonH + ecart))
				b:SetSize(math.Round(col * (bw + ecart) + bw) - x0, boutonH)
			end
		end

		for _, jeu in ipairs(jeux) do
			local nom = C.NomsPeintures[jeu]
			local teinte = C.TeintesPeintures[jeu]
			local portee = jeu == actuelle

			local b = vgui.Create("LimuleUIButton", bloc)
			b:SetVariant("secondary")
			b:SetLabel("") -- le nom est dessiné plus bas, avec sa pastille
			b.LimuleTip = function() return Tr(nom.long) end
			b.DoClick = function()
				frame:Close()
				net.Start("lbdh_canons_peinture")
					net.WriteString(jeu)
				net.SendToServer()
			end

			-- pastille et nom centrés ensemble dans le bouton ; ils descendent d'un pixel à l'appui, comme le
			-- libellé d'un bouton de la lib
			b.PaintOver = function(s, w, h)
				local Co = UI.Colors
				local p = UI.Font(13, 600)
				local texte = Tr(nom.court)
				local x = math.Round((w - pastille - espace - UI.TextW(texte, p)) / 2)
				local cy = math.floor(h / 2) + (s:IsDown() and 1 or 0)
				local cercle = portee and S(2) or 1

				UI.RoundRect(x - cercle, cy - pastille / 2 - cercle, pastille + 2 * cercle, pastille + 2 * cercle,
					pastille / 2 + cercle, portee and Co.Accent or UI.Mix(Co.Surface3, Co.Text, 0.28))
				UI.RoundRect(x, cy - pastille / 2, pastille, pastille, pastille / 2, teinte)
				UI.TextMid(texte, p, x + pastille + espace, cy, portee and Co.Accent or Co.Text)
			end

			boutons[#boutons + 1] = b
		end

		-- contrat du hook : l'abonné agrandit la fenêtre de la hauteur de ce qu'il ajoute
		frame:SetTall(frame:GetTall() + bloc:GetTall() + S(12))
		frame:Center()
	end)
end

