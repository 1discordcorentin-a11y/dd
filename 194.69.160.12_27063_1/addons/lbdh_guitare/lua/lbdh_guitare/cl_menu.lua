-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/cl_menu.lua
--[[ Roue de choix des morceaux (clic droit, guitare en main). CLIENT.

     Refaite le 10/11 avec LimuleLib v3 (Limule.UI) seulement :
       - onglets, pastille et filets en UI.RoundRect, textes en UI.TextMid avec UI.Font aux tailles sûres
         (13, 14, 20), sans capitales, icônes Phosphor (UI.DrawIcon), titres trop longs repliés (UI.Wrap)
         puis coupés (UI.Ellipsis) ;
       - couleurs lues dans UI.Colors au moment de dessiner, tailles en UI.S (repère 1920x1080) : la roue suit le
         thème et l'échelle choisis par le joueur dans les préférences de la lib ;
       - sons de la lib (UI.Sound : open, close, tab, hover, pick), refus par Limule.Notify.Show.
     Avant : couleurs et polices de l'ancienne lib (v2), capitales espacées lettre à lettre, flou de l'écran,
     sons propres à la roue, notification du jeu.

     La forme et les gestes validés ne changent pas : couronne de secteurs (un par air) autour d'un cœur, onglets
     des groupes au-dessus (le survol change de groupe), secteur visé qui sort et s'allume, pointe qui suit la
     souris, cœur qui donne le titre visé ou l'air en cours (clic au centre = arrêter), clic gauche pour jouer,
     clic droit, clic dans le vide ou Échap pour fermer. Tout est animé (déploiement au ressort, entrée en
     cascade, survol lissé, halo, repli à la fermeture).

     La couronne elle-même reste un maillage maison : la lib n'a pas de secteur d'anneau à rayon variable, et
     GMod n'adoucit rien en 2D (voir ANTICRÉNELAGE). Ses couleurs viennent du thème, passées par UI.UnGM comme
     le fait la lib pour ses propres maillages.

     Dessinée dans HUDPaint plutôt qu'en fenêtre : on vise avec la souris au lieu de cliquer des boutons, et le
     joueur garde ses touches (il peut marcher en choisissant) ; gui.EnableScreenClicker rend le curseur.
     Avec cl_drawhud 0 le jeu n'appelle plus HUDPaint : la roue ne s'ouvre pas (elle serait invisible, curseur
     libre) et se referme si le HUD est coupé pendant qu'elle est ouverte.
     Sans la lib v3 : pas de roue, un message dans le chat ; le clic gauche joue toujours un air.

     Échap : crochet OnPauseMenuShow posé à l'ouverture, qui renvoie false, retiré à la fermeture. Le menu Échap
     (lbdh_echap) lit en plus LBDH_Guitare.Roue pour ne pas s'ouvrir : ce champ reste posé tant que la roue est
     à l'écran, repli de fermeture compris. ]]

LBDH_Guitare = LBDH_Guitare or {}
local G = LBDH_Guitare

-- Gardée pour ne pas casser le réglage enregistré des joueurs ; sans effet depuis le 10/11 : plus de flou
-- d'écran derrière la roue, un simple voile (UI.Colors.Veil).
CreateClientConVar("lbdh_guitare_flou", "1", true, false,
	"Flouter le jeu derriere la roue de la guitare")

local cvHUD = GetConVar("cl_drawhud")
local function HUDCoupe() return cvHUD ~= nil and not cvHUD:GetBool() end

-- -------------------------------------------------------------------------
-- LimuleLib v3
-- -------------------------------------------------------------------------

-- Limule.UI complète, ou nil. Gardée une fois trouvée (la lib ne se décharge pas) ; les couleurs, elles, sont
-- lues dans UI.Colors à chaque image (l'or de lbdh_limule3 arrive après le chargement).
local UI
local function Lib()
	if UI then return UI end
	local L = Limule
	if not L or not L.Booted or L.BootError then return nil end
	local u = L.UI
	if not (u and u.Colors and u.Colors.Accent and u.RoundRect and u.Font and u.S and u.R and u.TextMid
		and u.TextW and u.Ellipsis and u.Wrap and u.DrawIcon and u.Mix and u.Alpha and u.UnGM and u.Sound) then
		return nil
	end
	UI = u
	return UI
end

-- Tailles de la roue : UI.S (écran et échelle choisie par le joueur), réduites d'autant qu'il le faut quand
-- la roue et ses onglets ne tiendraient pas dans la hauteur de l'écran (720p avec une grande échelle) : un
-- onglet hors de l'écran serait un groupe d'airs qu'on ne peut plus choisir.
local AU_DESSUS = 280 + 76 + 4 + 8   -- rayon, onglets, cran de l'onglet actif, marge (px à 1080p)
local function S(px)
	local besoin, dispo = UI.S(AU_DESSUS), ScrH() * 0.5
	if besoin <= dispo then return UI.S(px) end
	if px == 0 then return 0 end
	local v = math.Round(px * UI.Scale * dispo / besoin)
	if v == 0 then return px > 0 and 1 or -1 end
	return v
end

-- Tailles liées au texte (interlignes, icônes) : elles suivent les polices de la lib, jamais réduites.
local function ST(px) return UI.S(px) end

-- Version anglaise (lbdh_langue) : elle traduit seule ce qui est dessiné tel quel ; un texte qu'on coupe ou
-- qu'on replie doit être traduit AVANT, sinon elle ne le reconnaît plus.
local function Tr(texte)
	if LBDH_Langue and LBDH_Langue.T then return LBDH_Langue.T(texte) end
	return texte
end

local COULEUR_CHAT = Color(210, 160, 50)   -- chat : texte posé sur le jeu, hors thème
local function DireChat(texte)
	chat.AddText(COULEUR_CHAT, "[Guitare] ", color_white, texte)
end

-- Retour d'une action refusée : notification de la lib (elle joue son propre son), sinon le chat.
local function Refuser(texte)
	local L = Limule
	if Lib() and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
		L.Notify.Show(Tr(texte), L.NOTIFY.ERROR, 5)
	else
		DireChat(texte)
	end
end

-- -------------------------------------------------------------------------
-- Couleurs
-- -------------------------------------------------------------------------

-- Couleur du thème à l'opacité a (0 à 255) : fondus d'ouverture et de fermeture.
local function Fondu(c, a)
	if a >= 254.5 then return c end
	return UI.Alpha(c, a)
end

-- Couleur d'un MAILLAGE : les maillages échappent à l'assombrissement des tons sombres que GMod applique à
-- surface.* ; UI.UnGM rend la couleur à leur donner pour obtenir la même à l'écran. Un seul tampon, réutilisé :
-- chaque primitive lit sa couleur tout de suite, ne jamais en garder deux à la fois.
local tampon = Color(0, 0, 0)
local function Maille(c, a)
	UI.UnGM(tampon, c)
	tampon.a = math.Clamp(a, 0, 255)
	return tampon
end

-- -------------------------------------------------------------------------
-- Primitives de la couronne
-- -------------------------------------------------------------------------

local math_cos, math_sin, math_rad = math.cos, math.sin, math.rad

-- ANTICRÉNELAGE. GMod n'adoucit rien en 2D : surface.DrawPoly remplit ses
-- pixels en tout ou rien, et un cercle en sort en escalier. On dessine donc des
-- maillages dont chaque bord est bordé d'une frange d'un pixel qui passe de
-- l'opaque au transparent ; la carte graphique interpole l'alpha entre les
-- sommets, et le bord tombe pile entre deux pixels. C'est la méthode des
-- bibliothèques d'interface (NanoVG, Skia) : un lissage exact à la résolution
-- de l'écran, sans texture intermédiaire.
--
-- Essais écartés (mesures) : une texture deux fois plus grande puis réduite
-- coûtait près de 15 ms par image, et Source ne dessine rien au-delà de la
-- taille de l'écran — la roue doublée sortait coupée, sur fond noir.
--
-- Ce matériau n'est pas un décor : c'est le blanc uni que demandent les maillages à couleur par sommet.
local MAT_AA = CreateMaterial("lbdh_guitare_aa", "UnlitGeneric", {
	["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
	["$translucent"] = "1", ["$ignorez"] = "1", ["$nocull"] = "1",
})
local FRANGE = 1                     -- pixels
local P = Vector()
local mesh_Position, mesh_Color, mesh_Advance = mesh.Position, mesh.Color, mesh.AdvanceVertex

local function Sommet(x, y, r, g, b, a)
	P:SetUnpacked(x, y, 0)
	mesh_Position(P)
	mesh_Color(r, g, b, a)
	mesh_Advance()
end

-- Maillage d'une couronne : rangées de rayons R[k], alpha de la couleur multiplié
-- par A[k], sur l'arc a1..a2 (degrés, 0 = droite, sens horaire à l'écran). Avec
-- « franges », une colonne transparente borde chaque bout à « bout » pixels de
-- distance (un par défaut ; l'écart angulaire vaut bout / rayon, par rangée).
local function Couronne(cx, cy, R, A, a1, a2, couleur, franges, bout)
	bout = bout or FRANGE
	local plein = (a2 - a1) >= 359.99
	local rmax = R[#R]
	local pas = math.Clamp(math.deg(math.sqrt(1.2 / math.max(rmax, 1))), 1.5, 10)
	local n = math.max(1, math.ceil((a2 - a1) / pas))
	local bouts = franges and not plein

	-- colonnes : angle (radians) et facteur d'alpha, par rangée pour les bouts
	local colonnes = {}
	if bouts then colonnes[#colonnes + 1] = { bout = -1 } end
	for j = 0, n do
		local t = math_rad(a1 + (a2 - a1) * j / n)
		colonnes[#colonnes + 1] = { c = math_cos(t), s = math_sin(t) }
	end
	if bouts then colonnes[#colonnes + 1] = { bout = 1 } end

	local function Position(col, k)
		local r = R[k]
		if col.bout then
			local t = math_rad(col.bout < 0 and a1 or a2) + col.bout * bout / math.max(r, 1)
			return cx + math_cos(t) * r, cy + math_sin(t) * r, 0
		end
		return cx + col.c * r, cy + col.s * r, A[k]
	end

	local cr, cg, cb, ca = couleur.r, couleur.g, couleur.b, couleur.a
	render.SetMaterial(MAT_AA)
	mesh.Begin(MATERIAL_TRIANGLES, (#colonnes - 1) * (#R - 1) * 2)
	for j = 1, #colonnes - 1 do
		local c1, c2 = colonnes[j], colonnes[j + 1]
		for k = 1, #R - 1 do
			local x1, y1, m1 = Position(c1, k)
			local x2, y2, m2 = Position(c1, k + 1)
			local x3, y3, m3 = Position(c2, k + 1)
			local x4, y4, m4 = Position(c2, k)
			Sommet(x1, y1, cr, cg, cb, ca * m1)
			Sommet(x2, y2, cr, cg, cb, ca * m2)
			Sommet(x3, y3, cr, cg, cb, ca * m3)
			Sommet(x1, y1, cr, cg, cb, ca * m1)
			Sommet(x3, y3, cr, cg, cb, ca * m3)
			Sommet(x4, y4, cr, cg, cb, ca * m4)
		end
	end
	mesh.End()
end

-- Secteur plein (disque si r1 vaut 0), tous bords adoucis.
local function Secteur(cx, cy, r1, r2, a1, a2, couleur)
	if r2 <= r1 or a2 <= a1 or couleur.a <= 0 then return end
	if r1 <= 0.5 then
		Couronne(cx, cy, { 0, r2, r2 + FRANGE }, { 1, 1, 0 }, a1, a2, couleur, true)
	else
		Couronne(cx, cy, { math.max(0, r1 - FRANGE), r1, r2, r2 + FRANGE }, { 0, 1, 1, 0 },
			a1, a2, couleur, true)
	end
end

-- Trait circulaire d'épaisseur ep, à l'intérieur du rayon r.
local function Arc(cx, cy, r, a1, a2, couleur, ep)
	Secteur(cx, cy, r - (ep or 2), r, a1, a2, couleur)
end

-- Dégradé radial de a_int (au rayon r1) à a_ext (au rayon r2), fractions de
-- l'alpha de la couleur. Sert à l'ombre : un vrai fondu en un seul maillage.
local function Degrade(cx, cy, r1, r2, a1, a2, couleur, a_int, a_ext)
	if r2 <= r1 or a2 <= a1 then return end
	Couronne(cx, cy, { r1, r2 }, { a_int, a_ext }, a1, a2, couleur, false)
end

-- Trait radial, bords adoucis de part et d'autre : c'est lui qui sépare deux
-- secteurs, pas un vide dans le fond.
local function Rayon(cx, cy, r1, r2, angle, couleur, ep)
	if couleur.a <= 0 then return end
	local a = math_rad(angle)
	local ca, sa = math_cos(a), math_sin(a)
	local nx, ny = -sa, ca
	local e = (ep or 1) * 0.5
	local d = { -e - FRANGE, -e, e, e + FRANGE }
	local m = { 0, 1, 1, 0 }
	local cr, cg, cb, al = couleur.r, couleur.g, couleur.b, couleur.a
	render.SetMaterial(MAT_AA)
	mesh.Begin(MATERIAL_TRIANGLES, 6)
	for k = 1, 3 do
		local xa, ya = cx + ca * r1 + nx * d[k], cy + sa * r1 + ny * d[k]
		local xb, yb = cx + ca * r2 + nx * d[k], cy + sa * r2 + ny * d[k]
		local xc, yc = cx + ca * r2 + nx * d[k + 1], cy + sa * r2 + ny * d[k + 1]
		local xd, yd = cx + ca * r1 + nx * d[k + 1], cy + sa * r1 + ny * d[k + 1]
		Sommet(xa, ya, cr, cg, cb, al * m[k])
		Sommet(xb, yb, cr, cg, cb, al * m[k])
		Sommet(xc, yc, cr, cg, cb, al * m[k + 1])
		Sommet(xa, ya, cr, cg, cb, al * m[k])
		Sommet(xc, yc, cr, cg, cb, al * m[k + 1])
		Sommet(xd, yd, cr, cg, cb, al * m[k + 1])
	end
	mesh.End()
end

-- Halo : un fondu qui part du bord du secteur visé, pour qu'il paraisse allumé
-- et non simplement colorié. Il s'éteint aussi sur les côtés, sur la même
-- largeur : un halo coupé net au bout du secteur faisait un angle vif.
local function Halo(cx, cy, r, a1, a2, couleur, force)
	if force <= 0.01 then return end
	local l = S(20)
	Couronne(cx, cy, { r, r + l }, { 0.42 * force, 0 }, a1, a2, couleur, (a2 - a1) < 359.99, l)
end

-- Écart constant en pixels le long de l'arc, converti en degrés pour ce rayon.
local function EcartDeg(rayon, pixels)
	if rayon <= 1 then return 0 end
	return math.deg(pixels / rayon)
end

-- -------------------------------------------------------------------------
-- Textes
-- -------------------------------------------------------------------------

local function Minutes(s)
	s = math.Round(s or 0)
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- Texte centré sur (x, cy), à l'opacité o (0 à 1).
local function Texte(txt, police, x, cy, col, o)
	UI.TextMid(txt, police, x, cy, Fondu(col, 255 * o), TEXT_ALIGN_CENTER)
end

-- Le même, posé sur le jeu et non sur une surface du thème : blanc, avec une ombre portée.
local function TexteSurJeu(txt, police, x, cy, o)
	local d = math.max(1, S(1))
	UI.TextMid(txt, police, x + d, cy + d, UI.Alpha(color_black, 170 * o), TEXT_ALIGN_CENTER)
	UI.TextMid(txt, police, x, cy, UI.Alpha(color_white, 215 * o), TEXT_ALIGN_CENTER)
end

-- Plus grande police (20 puis 14) où txt tient dans large ; à 14, ce qui dépasse encore est coupé (…).
local function Ajuster(txt, large, graisse)
	local police = UI.Font(20, graisse)
	if UI.TextW(txt, police) <= large then return txt, police end
	police = UI.Font(14, graisse)
	return UI.Ellipsis(txt, police, large), police
end

local function DouxSortie(x) return 1 - (1 - x) ^ 3 end
local function Ressort(x) return 1 + 2.22 * (x - 1) ^ 3 + 1.22 * (x - 1) ^ 2 end
local function Vers(actuel, cible, vitesse)
	return actuel + (cible - actuel) * math.Clamp(FrameTime() * vitesse, 0, 1)
end

-- -------------------------------------------------------------------------
-- État
-- -------------------------------------------------------------------------

local function ArmeTenue()
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or not G.Config or not G.Config[arme:GetClass()] then return nil end
	return arme
end

local function Envoyer(ordre, id)
	net.Start("lbdh_guitare")
	net.WriteUInt(ordre, 2)
	if ordre == G.MSG_JOUER then net.WriteString(id or "") end
	net.SendToServer()
end

-- Réglages de l'instrument tenu (guitare, trompette) : nom et icône du cœur, catalogue proposé.
local function Instrument()
	local arme = ArmeTenue()
	return arme and G.Config[arme:GetClass()] or nil
end

local function Categories()
	local ordre, par_nom = {}, {}
	local cfg = Instrument()
	for _, m in ipairs(G.Jouables(nil, cfg and cfg.instrument or "guitare")) do
		local nom = m.groupe or "Musique"
		if not par_nom[nom] then
			par_nom[nom] = { nom = nom, airs = {} }
			ordre[#ordre + 1] = par_nom[nom]
		end
		table.insert(par_nom[nom].airs, m)
	end
	return ordre
end

-- Le rayon intérieur vaut 40 % de l'extérieur : ce rapport tient la couronne.
local function Rayons()
	local ext = S(280)
	return { air = ext, centre = math.Round(ext * 0.40), onglet = S(36) }
end

local function EnCours()
	local arme = ArmeTenue()
	if not arme then return nil end
	local fin = arme:GetNW2Float("lbdh_guitare_fin", 0)
	if CurTime() >= fin then return nil end
	local m = G.Morceaux[arme:GetNW2String("lbdh_guitare_air", "")]
	if not m then return nil end
	local debut = arme:GetNW2Float("lbdh_guitare_debut", 0)
	return m, math.Clamp((CurTime() - debut) / math.max(0.1, fin - debut), 0, 1)
end

-- -------------------------------------------------------------------------
-- Dessin
-- -------------------------------------------------------------------------

-- Onglets des groupes, au-dessus de la couronne : l'onglet du groupe affiché monte d'un cran, souligné de
-- la couleur d'accent. Leurs places sont gardées pour la visée (le survol change de groupe).
local function Onglets(roue, C, cx, cy, R, o)
	local police, gras = UI.Font(14, 600), UI.Font(14, 700)
	local h, pad, gap = R.onglet, S(16), S(8)
	local larges, total = {}, -gap
	for i, cat in ipairs(roue.categories) do
		cat.libelle = Tr(cat.nom)
		larges[i] = UI.TextW(cat.libelle, gras) + pad * 2   -- mesuré en gras : l'onglet ne change pas de largeur
		total = total + larges[i] + gap
	end

	local x = math.Round(cx - total * 0.5)
	local y0 = cy - R.air - S(76)
	local trait = S(3)
	for i, cat in ipairs(roue.categories) do
		local actif = roue.categorie == i
		cat.anim = Vers(cat.anim or 0, actif and 1 or 0, 14)
		local a = cat.anim
		local y = math.Round(y0 - a * S(4))

		UI.RoundRect(x, y, larges[i], h, UI.R(), Fondu(C.Surface2, (206 + 34 * a) * o))
		if a > 0.02 then
			UI.RoundRect(x + pad, y + h - trait, larges[i] - pad * 2, trait, trait, Fondu(C.Accent, 255 * a * o))
		end
		Texte(cat.libelle, actif and gras or police, x + larges[i] * 0.5, y + h * 0.5,
			UI.Mix(C.Text2, C.AccentText or C.Accent, a), o)

		cat.x, cat.larg, cat.y, cat.haut = x, larges[i], y, h
		x = x + larges[i] + gap
	end
end

-- Toutes les FORMES de la roue, dessinées autour de (cx, cy). Chaque bord est
-- adouci par les primitives elles-mêmes (voir ANTICRÉNELAGE plus haut).
local function Formes(roue, C, cx, cy, etat)
	local o, rc, rair = etat.o, etat.rc, etat.rair
	local na = etat.na

	-- ombre portée : un seul fondu, du bord de la couronne vers l'extérieur
	Degrade(cx, cy, rair * etat.ouv, (rair + S(28)) * etat.ouv, -90, 270,
		Maille(color_black, 255 * o), 0.34, 0)

	Secteur(cx, cy, (rc + S(4)) * etat.ouv, rair * etat.ouv, -90, 270, Maille(C.Surface2, 214 * o))

	-- Le secteur visé couvre toute sa part, bord à bord : ce sont les traits de
	-- séparation, tracés par-dessus, qui le délimitent.
	for i = 1, na do
		local a1, a2 = (i - 1) * (360 / na) - 90, i * (360 / na) - 90
		local v = roue.anim[i] or 0
		local retard = etat.retards[i]
		if retard > 0 and v > 0.01 then
			local ouv = DouxSortie(retard)
			Secteur(cx, cy, (rc + S(4)) * ouv, (rair + S(12) * v) * ouv,
				a1, a2, Maille(C.Accent, 236 * v * o))
			Halo(cx, cy, (rair + S(12) * v) * ouv, a1, a2, Maille(C.Accent, 255), v * o)
		end
	end

	if etat.ouv > 0.1 then
		-- Un trait clair ne creuse pas une couronne déjà claire : la séparation est
		-- une ombre, doublée d'un mince reflet — c'est ce qui donne du relief.
		for i = 0, na - 1 do
			local ang = i * (360 / na) - 90
			Rayon(cx, cy, (rc + S(4)) * etat.ouv, rair * etat.ouv, ang,
				Maille(color_black, 150 * o), S(3))
			Rayon(cx, cy, (rc + S(4)) * etat.ouv, rair * etat.ouv,
				ang + EcartDeg(rair, S(2)), Maille(C.Text, 26 * o), S(1))
		end

		-- Liseré extérieur, secteur par secteur : sur la part visée il sort avec
		-- elle et se referme par deux petits retours radiaux. Un cercle d'un seul
		-- tenant restait à sa place et coupait le secteur agrandi en travers.
		local clair = Maille(C.Text, 105 * o)   -- seule couleur de maillage de cette boucle
		local ep = S(1)
		for i = 1, na do
			local a1, a2 = (i - 1) * (360 / na) - 90, i * (360 / na) - 90
			local v = roue.anim[i] or 0
			local base = rair * etat.ouv
			local r = base + S(12) * v * etat.ouv
			Arc(cx, cy, r, a1, a2, clair, ep)
			if r - base > 1 then
				Rayon(cx, cy, base - ep, r, a1, clair, ep)
				Rayon(cx, cy, base - ep, r, a2, clair, ep)
			end
		end
	end

	-- cœur
	local vc = roue.coeur or 0
	Secteur(cx, cy, 0, rc, -90, 270, Maille(C.Bg, 242 * o))
	if etat.joue then
		-- avancement de l'air en cours ; rouge quand un clic au centre l'arrêterait
		Arc(cx, cy, rc - S(4), -90, 270, Maille(C.Surface3, 255 * o), S(3))
		Arc(cx, cy, rc - S(4), -90, -90 + 360 * etat.avance,
			Maille(vc > 0.5 and C.Bad or C.Accent, 240 * o), S(3))
	end
	Arc(cx, cy, rc, -90, 270, Maille(C.Text, (16 + 64 * vc) * o), S(1))
	if vc > 0.02 and etat.joue then Halo(cx, cy, rc, -90, 270, Maille(C.Bad, 255), vc * o) end

	-- pointe qui suit la souris : un petit secteur fin, donc adouci lui aussi
	if roue.angle then
		Secteur(cx, cy, rair + S(8), rair + S(18), roue.angle - 3, roue.angle + 3,
			Maille(C.Accent, 235 * o))
	end
end

-- Place libre sur la ligne horizontale y = py autour du point (px, py), dans une part de couronne (repère du
-- centre de la roue) : bornes gauche et droite, entre le cœur, le bord extérieur et les deux traits de séparation.
local function Intervalle(px, py, rInt, rExt, a1, a2)
	if math.abs(py) >= rExt then return px, px end
	local xe = math.sqrt(rExt * rExt - py * py)
	local xl, xr = -xe, xe
	if math.abs(py) < rInt then
		local xi = math.sqrt(rInt * rInt - py * py)
		if px >= 0 then xl = math.max(xl, xi) else xr = math.min(xr, -xi) end
	end
	for k = 1, 2 do
		local ang = math_rad(k == 1 and a1 or a2)
		local s = math_sin(ang)
		if math.abs(s) > 1e-4 and py / s > 0 then   -- le trait (un rayon) croise bien cette ligne
			local x = py / s * math_cos(ang)
			if x <= px then xl = math.max(xl, x) else xr = math.min(xr, x) end
		end
	end
	return xl, xr
end

-- Où poser le texte dans l'épaisseur de la couronne (0 = contre le cœur, 1 = au bord) : au milieu ; plus
-- vers le bord pour les parts larges (quatre airs ou moins), où la couronne laisse plus de place à une ligne.
local function Assise(na) return na <= 4 and 0.65 or 0.5 end

--[[ Mise en page des titres de la couronne, au repos. Une seule taille (20) pour toute la couronne. Un titre
     qui ne tient pas sur une ligne dans sa part se replie sur deux ; ce qui dépasse encore est coupé (le titre
     entier se lit au centre). Un titre reste au milieu de sa part ; s'il toucherait le bord de la couronne, le
     cœur ou un trait (parts larges, à trois airs), il glisse de côté juste ce qu'il faut.
     Refaite quand le groupe, l'écran ou l'échelle de la lib change. ]]
local function MiseEnPage(roue, R, airs)
	local na = #airs
	local cle = roue.categorie .. "/" .. na .. "/" .. ScrW() .. "x" .. ScrH() .. "/" .. tostring(UI.Scale)
	local page = roue.page
	if page and page.cle == cle then return page end

	local rInt, rExt = R.centre + S(4), R.air
	local rm = rInt + (rExt - rInt) * Assise(na)
	local marge, pas, pied = S(10), ST(22), ST(24)
	local gras = UI.Font(20, 700)   -- mesuré en gras : le titre ne bouge pas quand sa part s'allume

	-- place libre de la part i pour un titre de n lignes (bornes gauche et droite), et milieu de la part
	local function Place(i, n)
		local a1, a2 = (i - 1) * (360 / na) - 90, i * (360 / na) - 90
		local am = math_rad((a1 + a2) * 0.5)
		local px, py = math_cos(am) * rm, math_sin(am) * rm
		local haut = py - (n * pas + pied) * 0.5
		local xl, xr = -math.huge, math.huge
		for k = 0, 2 do   -- haut, milieu et bas des lignes du titre
			local l, r = Intervalle(px, haut + n * pas * k * 0.5, rInt, rExt, a1, a2)
			xl, xr = math.max(xl, l), math.min(xr, r)
		end
		return xl + marge, xr - marge, px
	end

	page = { cle = cle }
	for i, m in ipairs(airs) do
		-- Passé un certain nombre de parts, un titre entier ne tient plus et
		-- seize « Air à la g... » ne renseignent personne : on met le libellé
		-- court, le titre complet restant au centre.
		local libelle = Tr((na > 9 and m.court) or m.titre)
		local xl, xr, px = Place(i, 1)
		local lignes = { libelle }
		if UI.TextW(libelle, gras) > xr - xl then
			local l2, r2 = Place(i, 2)
			local coupe = UI.Wrap(libelle, gras, math.max(math.Round(r2 - l2), S(40)))
			if #coupe >= 2 then
				xl, xr = l2, r2
				lignes = { coupe[1], table.concat(coupe, " ", 2) }
			end
		end
		local large, demi = math.max(math.Round(xr - xl), S(40)), 0
		for k, l in ipairs(lignes) do
			lignes[k] = UI.Ellipsis(l, gras, large)
			demi = math.max(demi, UI.TextW(lignes[k], gras) * 0.5)
		end
		local x = px
		if xr - xl >= demi * 2 then x = math.Clamp(px, xl + demi, xr - demi) end
		page[i] = { lignes = lignes, dx = x - px }
	end
	roue.page = page
	return page
end

-- Titres et durées posés sur les secteurs : bloc (une ou deux lignes de titre, puis la durée) centré sur le
-- milieu de la part.
local function TextesSecteurs(roue, C, cx, cy, R, etat)
	local airs, na, o = etat.airs, etat.na, etat.o
	local page = MiseEnPage(roue, R, airs)
	local gras, normal, duree = UI.Font(20, 700), UI.Font(20, 500), UI.Font(13, 500)
	local pas, pied, assise = ST(22), ST(24), Assise(na)

	for i, m in ipairs(airs) do
		local retard = etat.retards[i]
		if retard > 0 then
			local ouv = DouxSortie(retard)
			local v = roue.anim[i] or 0
			local a1, a2 = (i - 1) * (360 / na) - 90, i * (360 / na) - 90
			local am = math_rad((a1 + a2) * 0.5)
			local r1, r2 = (etat.rc + S(4)) * ouv, (etat.rair + S(12) * v) * ouv
			local rm = r1 + (r2 - r1) * assise
			local lignes = page[i].lignes
			local x = cx + math_cos(am) * rm + page[i].dx
			local haut = cy + math_sin(am) * rm - (#lignes * pas + pied) * 0.5
			-- sur le secteur allumé : la couleur du texte posé sur l'accent
			local police, col = v > 0.5 and gras or normal, UI.Mix(C.Text, C.OnAccent, v)
			for k, l in ipairs(lignes) do
				Texte(l, police, x, haut + (k - 0.5) * pas, col, o * ouv)
			end
			Texte(Minutes(m.duree), duree, x, haut + #lignes * pas + ST(13),
				UI.Mix(C.Text2, C.OnAccent, v), o * ouv * (198 + 57 * v) / 255)
		end
	end
end

-- Cœur de la roue : le titre visé, sinon l'air en cours (clic = arrêter), sinon l'invite.
local function TextesCoeur(roue, C, cx, cy, R, o, vise, joue, avance)
	-- largeurs qui tiennent dans le disque : le titre, près du milieu, a plus de place que le crédit dessous
	local large, largeTitre = math.Round(R.centre * 1.55), math.Round(R.centre * 1.7)

	if vise then
		-- Bloc centré sur le nombre de lignes réellement affichées. Le crédit (auteur, licence) rend l'usage
		-- du morceau légal : il n'est jamais coupé, il se replie (jusqu'à trois lignes).
		local credit = {}
		if vise.detail then
			local pd = UI.Font(13, 500)
			local detail = Tr(vise.detail)
			if UI.TextW(detail, pd) <= largeTitre then
				credit[1] = detail
			else
				-- « auteur — licence » trop long : la licence passe à la ligne, entière
				local coupe = UI.Wrap((string.gsub(detail, " — ", "\n")), pd, large)
				for k = 1, math.min(#coupe, 2) do credit[k] = coupe[k] end
				if #coupe > 2 then credit[3] = table.concat(coupe, " ", 3) end
			end
		end
		-- à cinq lignes, le titre est plus haut dans le disque : il y a moins de place
		local titre, pt = Ajuster(Tr(vise.titre), #credit > 2 and large or largeTitre, 700)
		local lignes = {
			{ titre, pt, C.AccentText or C.Accent, ST(26) },
			{ Minutes(vise.duree), UI.Font(14, 500), C.Text2, ST(22) },
		}
		for _, l in ipairs(credit) do
			lignes[#lignes + 1] = { l, UI.Font(13, 500), C.Text3, ST(18) }
		end
		local total = 0
		for _, l in ipairs(lignes) do total = total + l[4] end
		local y = cy - total * 0.5
		for _, l in ipairs(lignes) do
			Texte(l[1], l[2], cx, y + l[4] * 0.5, l[3], o)
			y = y + l[4]
		end
		return
	end

	if joue then
		local vc = roue.coeur or 0
		local arret = vc > 0.5
		local col = Fondu(UI.Mix(C.Text2, C.Bad, vc), 255 * o)
		local libelle = Tr(arret and "Arrêter" or "En cours")
		local pl = UI.Font(14, 700)
		local icone, ecart = ST(14), ST(6)
		local x = math.Round(cx - (icone + ecart + UI.TextW(libelle, pl)) * 0.5)
		local y = cy - ST(24)
		UI.DrawIcon(arret and "stop" or "music-notes", x + icone * 0.5, y, 14, col, arret and "fill" or nil)
		UI.TextMid(libelle, pl, x + icone + ecart, y, col)

		local titre, pt = Ajuster(Tr(joue.titre), largeTitre, 700)
		Texte(titre, pt, cx, cy, C.Text, o)
		Texte(Minutes((1 - avance) * joue.duree) .. " restant", UI.Font(13, 500), cx, cy + ST(22), C.Text3, o)
		return
	end

	local r = ST(16)
	local y = cy - ST(21)
	UI.RoundRect(cx - r, y - r, r * 2, r * 2, r, Fondu(UI.Mix(C.Bg, C.Accent, 0.16), 255 * o))
	local cfg = Instrument()
	UI.DrawIcon(cfg and cfg.icone or "guitar", cx, y, 18, Fondu(C.AccentText or C.Accent, 255 * o))
	Texte(cfg and cfg.instrument == "trompette" and "Trompette" or "Guitare", UI.Font(14, 700), cx, cy + ST(11), C.Text, o)
	Texte("choisissez un air", UI.Font(13, 500), cx, cy + ST(30), C.Text3, o)
end

local function Dessiner()
	local roue = G.Roue
	if not roue or not Lib() then return end

	local C, R = UI.Colors, Rayons()
	local larg, haut = ScrW(), ScrH()
	local cx, cy = math.Round(larg * 0.5), math.Round(haut * 0.5)

	local t = SysTime() - roue.naissance
	local p = math.Clamp(t / 0.26, 0, 1)
	local entree = Ressort(p)
	if roue.ferme_a then
		local s = math.Clamp((SysTime() - roue.ferme_a) / 0.14, 0, 1)
		entree = entree * (1 - s * 0.12)
		roue.opacite = 1 - s
	else
		roue.opacite = DouxSortie(p)
	end
	local o = roue.opacite

	-- voile sur le jeu (plus de flou d'écran)
	surface.SetDrawColor(UI.Alpha(C.Veil, 110 * o))
	surface.DrawRect(0, 0, larg, haut)

	local rc, rair = R.centre * entree, R.air * entree
	local cats = roue.categories
	local airs = cats[roue.categorie].airs
	local na = #airs
	local vise = roue.survol and roue.survol.type == "air" and airs[roue.survol.indice] or nil
	local joue, avance = EnCours()

	Onglets(roue, C, cx, cy, R, o)

	roue.anim = roue.anim or {}
	local retards = {}
	for i = 1, na do
		local sur = roue.survol and roue.survol.type == "air" and roue.survol.indice == i
		roue.anim[i] = Vers(roue.anim[i] or 0, sur and 1 or 0, 13)
		retards[i] = math.Clamp((t - i * 0.022) / 0.2, 0, 1)
	end
	local sur_coeur = roue.survol and roue.survol.type == "centre"
	roue.coeur = Vers(roue.coeur or 0, sur_coeur and 1 or 0, 13)

	local mx, my = gui.MousePos()
	local dx, dy = mx - cx, my - cy
	if dx * dx + dy * dy > S(8) ^ 2 then
		local cible = math.deg(math.atan2(dy, dx))
		roue.angle = roue.angle and math.ApproachAngle(roue.angle, cible, FrameTime() * 900) or cible
	end

	local etat = {
		o = o, rc = rc, rair = rair, na = na, airs = airs, retards = retards,
		joue = joue, avance = avance, ouv = DouxSortie(math.Clamp(t / 0.22, 0, 1)),
	}

	Formes(roue, C, cx, cy, etat)
	TextesSecteurs(roue, C, cx, cy, R, etat)
	TextesCoeur(roue, C, cx, cy, R, o, vise, joue, avance)

	if not vise then
		TexteSurJeu("Clic gauche pour jouer · clic droit pour fermer", UI.Font(13, 500),
			cx, cy + rair + S(44), o)
	end
end

-- Accessible de l'extérieur pour les captures de contrôle : on peut dessiner la
-- roue sur une seule image, sans ouvrir le curseur ni exiger la guitare en main.
G.DessinerRoue = Dessiner

-- -------------------------------------------------------------------------
-- Ouverture, visée, fermeture
-- -------------------------------------------------------------------------

local function Retirer()
	G.Roue = nil
	gui.EnableScreenClicker(false)
	hook.Remove("HUDPaint", "lbdh_guitare_roue")
	hook.Remove("GUIMousePressed", "lbdh_guitare_roue")
	hook.Remove("Think", "lbdh_guitare_roue")
	hook.Remove("OnPauseMenuShow", "lbdh_guitare_roue_echap")
end

-- immediat : sans repli ni son (réouverture, HUD coupé). Sinon la roue se replie ; elle joue le son de
-- fermeture de la lib, sauf si un air vient d'être choisi (le son du choix a déjà répondu au clic).
function G.FermerRoue(immediat)
	local roue = G.Roue
	if not roue then return end
	if immediat then Retirer() return end
	if roue.ferme_a then return end
	roue.ferme_a = SysTime()
	if not roue.choisi and Lib() then UI.Sound("close") end
	gui.EnableScreenClicker(false)
	hook.Remove("GUIMousePressed", "lbdh_guitare_roue")
	timer.Simple(0.15, Retirer)
end

local function Viser(roue)
	local R = Rayons()
	local cx, cy = math.Round(ScrW() * 0.5), math.Round(ScrH() * 0.5)
	local mx, my = gui.MousePos()

	for i, cat in ipairs(roue.categories) do
		if cat.x and mx >= cat.x and mx <= cat.x + cat.larg
			and my >= cat.y and my <= cat.y + (cat.haut or R.onglet) then
			return { type = "cat", indice = i }
		end
	end

	local dx, dy = mx - cx, my - cy
	local r = math.sqrt(dx * dx + dy * dy)
	if r < R.centre then return { type = "centre" } end
	if r < R.air + S(52) then
		local a = (math.deg(math.atan2(dy, dx)) + 90) % 360
		local n = #roue.categories[roue.categorie].airs
		return { type = "air", indice = math.Clamp(math.floor(a / (360 / n)) + 1, 1, n) }
	end
	return nil
end

function G.Ouvrir()
	if G.Roue then G.FermerRoue(true) end
	if not ArmeTenue() then return end

	if not Lib() then
		-- au plus une fois toutes les cinq secondes : le clic droit se répète
		if (G.RepliDit or 0) <= RealTime() then
			G.RepliDit = RealTime() + 5
			DireChat("Le menu demande LimuleLib v3.")
		end
		return
	end
	if HUDCoupe() then return end

	local categories = Categories()
	if #categories == 0 then
		Refuser("Aucun morceau disponible : le contenu n'est pas installé.")
		return
	end

	local roue = { categories = categories, categorie = 1, naissance = SysTime(), anim = {} }
	for i, cat in ipairs(categories) do
		for _, m in ipairs(cat.airs) do
			if m.id == G.DernierChoix then roue.categorie = i end
		end
	end
	G.Roue = roue

	gui.EnableScreenClicker(true)
	UI.Sound("open")

	hook.Add("Think", "lbdh_guitare_roue", function()
		local r = G.Roue
		if not r or r.ferme_a then return end
		if HUDCoupe() then G.FermerRoue(true) return end
		if not ArmeTenue() then G.FermerRoue() return end

		local v = Viser(r)
		local avant = r.survol
		r.survol = v
		if not v then return end

		if v.type == "cat" and v.indice ~= r.categorie then
			r.categorie = math.Clamp(v.indice, 1, #r.categories)
			r.anim = {}
			r.naissance = SysTime() - 0.12
			UI.Sound("tab")
		elseif v.type == "air" and (not avant or avant.type ~= "air" or avant.indice ~= v.indice) then
			UI.Sound("hover")   -- coupé par défaut chez les joueurs (préférences de la lib)
		end
	end)

	hook.Add("HUDPaint", "lbdh_guitare_roue", Dessiner)

	hook.Add("GUIMousePressed", "lbdh_guitare_roue", function(code)
		local r = G.Roue
		if not r or r.ferme_a then return end
		if code == MOUSE_RIGHT then G.FermerRoue() return end
		if code ~= MOUSE_LEFT then return end

		local v = r.survol
		if not v then G.FermerRoue() return end
		if v.type == "centre" then
			Envoyer(G.MSG_ARRETER)
			G.FermerRoue()
		elseif v.type == "air" then
			local m = r.categories[r.categorie].airs[v.indice]
			if m then
				G.DernierChoix = m.id
				Envoyer(G.MSG_JOUER, m.id)
				r.choisi = true
				UI.Sound("pick")
			end
			G.FermerRoue()
		end
	end)

	-- Échap ferme la roue au lieu d'ouvrir le menu du jeu ; retiré avec elle (Retirer).
	hook.Add("OnPauseMenuShow", "lbdh_guitare_roue_echap", function()
		if not G.Roue then return end
		G.FermerRoue()
		return false
	end)
end

-- Rechargement à chaud : une roue ouverte garde les anciennes fonctions dans ses crochets ; l'ancienne version
-- laissait aussi son crochet Échap en place en permanence.
if G.Roue then Retirer() else hook.Remove("OnPauseMenuShow", "lbdh_guitare_roue_echap") end

net.Receive("lbdh_guitare", function()
	if net.ReadUInt(2) ~= G.MSG_MENU then return end
	G.Ouvrir()
end)

