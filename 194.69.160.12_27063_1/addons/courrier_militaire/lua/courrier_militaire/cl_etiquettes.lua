-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_etiquettes.lua
--[[ CLIENT — Étiquettes posées dans le monde (boîte aux lettres, archives du courrier, lettre) et indication
     de l'enveloppe tenue en main.

     Refaites le 10/11 avec LimuleLib v3 : UI.RoundRect, UI.DrawIcon, UI.TextMid, UI.Font, couleurs de UI.Colors
     lues au dessin. Même contenu qu'avant : le nom, l'action « [ E ] … », le compte des lettres qui attendent ;
     le liseré de couleur est la barre des autres étiquettes v3 (PNJ d'accueil, râtelier).

     Tailles : celles qui sont sûres dans les menus, UI.Font(24) ou (20) pour le titre, UI.Font(14) pour
     l'action, icône de 18. Le dessin 3D2D agrandit une police comme une image : c'est l'échelle de pose qui
     donne à l'étiquette sa taille dans le monde, pas une police plus grosse. Les échelles sont réglées pour que
     chaque étiquette garde sa hauteur d'avant dans le monde :
       - boîte aux lettres : 0,1 comme avant (79 px de haut, 78 avant : 7,9 unités) ;
       - archives : 0,07 au lieu de 0,08 (79 px au lieu de 70 : 5,5 unités, 5,6 avant) ;
       - lettre posée : 0,065 au lieu de 0,08 (101 px au lieu de 76 : 6,6 unités, 6,1 avant).
     Pas de police doublée : à ces échelles, les lettres ont la finesse des anciennes étiquettes.
     UI.Font et UI.S suivent l'échelle de l'interface ; l'échelle de pose est divisée par elle, l'étiquette
     garde la même taille dans le monde sur tous les écrans. Sans la lib v3, les étiquettes ne sont pas
     dessinées (la touche E marche toujours) et l'enveloppe en main garde une ligne en police du jeu. ]]--

local C = COURRIER.Config
local K = COURRIER.UI

local ECHELLE_BOITE, ECHELLE_ARCHIVES, ECHELLE_LETTRE = 0.1, 0.07, 0.065
local PORTEE_BOITE = 350

-- Ce qu'il faut de la lib pour dessiner (test léger : appelé à chaque image près d'une étiquette).
local function Lib()
	local L = Limule
	if not L or not L.Booted or L.BootError then return nil end
	local UI = L.UI
	if not (UI and UI.Colors and UI.Colors.Accent and UI.Scale and UI.S and UI.Font and UI.RoundRect and UI.DrawIcon
		and UI.TextMid and UI.TextW and UI.Ellipsis and UI.Mix and UI.Alpha) then
		return nil
	end
	return UI
end

--[[ Une étiquette, centrée sur cx, cy (0, 0 dans le monde) :
     o = { icone, titre, action, teinte, gros (titre en 24), sur (ligne au-dessus du titre), pastille (texte) }
     La pastille s'ajoute sous l'étiquette, qui ne bouge pas. Renvoie sa largeur et sa hauteur. ]]
local function Etiquette(UI, o, cx, cy)
	local S, Co = UI.S, UI.Colors
	local pTitre, pAction = UI.Font(o.gros and 24 or 20, 700), UI.Font(14, 600)
	local icone, ecart = S(18), S(8)
	local ligne = icone + ecart + UI.TextW(o.titre, pTitre)
	local pastilleW = o.pastille and (UI.TextW(o.pastille, pAction) + S(42)) or 0
	local w = math.max(ligne, UI.TextW(o.action, pAction), o.sur and UI.TextW(o.sur, pAction) or 0, pastilleW) + S(24) * 2
	local base = S(79) + (o.sur and S(22) or 0)
	local h = base + (o.pastille and S(38) or 0)
	local x, y = math.Round(cx - w / 2), math.Round(cy - base / 2)

	-- boîte du thème, barre de couleur en bas
	UI.RoundRect(x, y, w, h, S(11), Co.Surface1)
	UI.RoundRect(x + S(20), y + h - S(10), w - S(40), S(3), S(2), o.teinte)

	local ty = y + S(26)
	if o.sur then
		UI.TextMid(o.sur, pAction, cx, y + S(20), o.teinte, TEXT_ALIGN_CENTER)
		ty = ty + S(22)
	end
	local gx = math.Round(cx - ligne / 2)
	UI.DrawIcon(o.icone, gx + icone / 2, ty, 18, o.teinte)
	UI.TextMid(o.titre, pTitre, gx + icone + ecart, ty, Co.Text)
	UI.TextMid(o.action, pAction, cx, ty + S(26), Co.Text2, TEXT_ALIGN_CENTER)

	if o.pastille then
		local py, ph = ty + S(46), S(26)
		local px = math.Round(cx - pastilleW / 2)
		UI.RoundRect(px, py, pastilleW, ph, ph / 2, UI.Mix(Co.Surface1, Co.Accent, 0.18))
		-- point qui bat : du courrier attend
		UI.RoundRect(px + S(12), py + ph / 2 - S(4), S(8), S(8), S(4),
			UI.Alpha(Co.Accent, 170 + math.sin(CurTime() * 4) * 80))
		UI.TextMid(o.pastille, pAction, px + S(28), py + ph / 2, Co.Accent)
	end
	return w, h
end

-- Enseigne d'une boîte aux lettres ; nonLues : lettres arrivées qui attendent le joueur.
function K.EtiquetteBoite(UI, cx, cy, nonLues)
	return Etiquette(UI, {
		icone = "mailbox", gros = true, teinte = UI.Colors.Accent,
		titre = C.NomBoite or "Poste aux Armées",
		action = "[ E ] Relever et poster le courrier",
		pastille = nonLues > 0 and (nonLues .. (nonLues > 1 and " lettres vous attendent" or " lettre vous attend")) or nil,
	}, cx, cy)
end

function K.EtiquetteArchives(UI, cx, cy)
	return Etiquette(UI, {
		icone = "archive", teinte = UI.Colors.Accent,
		titre = "Archives du courrier",
		action = "[ E ] Consulter vos archives",
	}, cx, cy)
end

-- Lettre posée dans le monde : son type au-dessus, son objet en titre (coupé s'il est long).
function K.EtiquetteLettre(UI, cx, cy, typ, sujet)
	local info = COURRIER.InfosType(typ)
	if not sujet or sujet == "" then sujet = "Lettre" end
	return Etiquette(UI, {
		icone = "envelope-simple", teinte = K.Teinte(UI, info, 0.45),
		sur = info.label,
		titre = UI.Ellipsis(sujet, UI.Font(20, 700), UI.S(460)),
		action = "[ E ] pour lire",
	}, cx, cy)
end

-- Pose une étiquette face au joueur, au-dessus de l'entité, s'il est à portée.
local function Poser(ent, portee, hauteur, echelle, dessiner)
	local ply = LocalPlayer()
	if not IsValid(ply) or not IsValid(ent) then return end
	if ply:GetPos():DistToSqr(ent:GetPos()) > portee * portee then return end
	local UI = Lib()
	if not UI then return end

	local ang = ply:EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	cam.Start3D2D(hauteur, ang, echelle / UI.Scale)
		dessiner(UI)
	cam.End3D2D()
end

-- Enseigne au-dessus d'une boîte aux lettres (partagée par les trois entités boîte).
function COURRIER.DessinerEnseigneBoite(ent)
	Poser(ent, PORTEE_BOITE, ent:GetPos() + Vector(0, 0, ent:OBBMaxs().z + 14), ECHELLE_BOITE, function(UI)
		K.EtiquetteBoite(UI, 0, 0, COURRIER.MesNonLues or 0)
	end)
end

function COURRIER.DessinerEtiquetteArchives(ent)
	Poser(ent, C.PorteeLecture or 100, ent:GetPos() + Vector(0, 0, ent:OBBMaxs().z + 8), ECHELLE_ARCHIVES, function(UI)
		K.EtiquetteArchives(UI, 0, 0)
	end)
end

function COURRIER.DessinerEtiquetteLettre(ent)
	Poser(ent, C.PorteeLecture or 100, ent:GetPos() + ent:GetUp() * 10, ECHELLE_LETTRE, function(UI)
		K.EtiquetteLettre(UI, 0, 0, ent:GetTypeLettre(), ent:GetSujetLettre())
	end)
end

------------------------------------------------------------------------
-- ENVELOPPE EN MAIN (appelé par SWEP:DrawHUD de courrier_enveloppe)
------------------------------------------------------------------------

local cvHUD = GetConVar("cl_drawhud")

function COURRIER.DessinerHUDEnveloppe(scellee, dest)
	-- HUD coupé (cl_drawhud 0) : rien, même si un autre addon appelait le dessin de l'arme
	if cvHUD and not cvHUD:GetBool() then return end
	local UI = Lib()
	if not UI then
		-- sans LimuleLib v3 : une ligne en police du jeu (le modèle de l'enveloppe en main est caché, il ne
		-- resterait rien pour dire ce que l'on tient)
		draw.SimpleTextOutlined(scellee and ("Lettre cachetée - pour " .. (dest or "")) or "Enveloppe vierge", "Trebuchet24",
			ScrW() / 2, ScrH() - 110, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		return
	end
	local S, Co = UI.S, UI.Colors
	local pTitre, pAide = UI.Font(14, 700), UI.Font(13, 500)

	local titre = scellee and ("Lettre cachetée - pour " .. UI.Ellipsis(dest or "", pTitre, S(360))) or "Enveloppe vierge"
	local aide = scellee
		and "Clic — modifier la lettre   |   Postez-la à la boîte aux lettres"
		or  "Clic — rédiger votre lettre"

	local r = S(16)
	local texteW = math.max(UI.TextW(titre, pTitre), UI.TextW(aide, pAide))
	local w, h = S(14) + r * 2 + S(12) + texteW + S(18), S(60)
	local x, y = math.floor((ScrW() - w) / 2), ScrH() - S(140)

	UI.RoundRect(x, y, w, h, S(10), Co.Line)
	UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, Co.Surface1)
	-- rond de l'icône : cachet doré quand la lettre est prête
	UI.RoundRect(x + S(14), y + h / 2 - r, r * 2, r * 2, r, UI.Mix(Co.Surface1, Co.Accent, scellee and 0.22 or 0.08))
	UI.DrawIcon(scellee and "seal-check" or "envelope-simple", x + S(14) + r, y + h / 2, 18, scellee and Co.Accent or Co.Text2)
	local tx = x + S(14) + r * 2 + S(12)
	UI.TextMid(titre, pTitre, tx, y + S(20), Co.Text)
	UI.TextMid(aide, pAide, tx, y + S(41), Co.Text2)
end

