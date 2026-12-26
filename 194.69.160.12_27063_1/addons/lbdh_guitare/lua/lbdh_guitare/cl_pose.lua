-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/cl_pose.lua
-- Pose du joueur qui tient une guitare, vue par les AUTRES (troisieme personne).
--
-- La guitare n'est plus collee a la main droite : elle est posee contre le ventre,
-- dans un repere tire du buste (colonne + clavicules), et ce sont les bras qui
-- viennent la chercher. A chaque calcul d'os du joueur (rappel BuildBonePositions),
-- on refait les deux bras par cinematique inverse a deux segments :
--   - main gauche derriere le manche, doigts sur la touche, qui change de case ;
--   - main droite au-dessus de la rosace, qui gratte quand un morceau joue.
-- Le reste du corps garde l'animation du jeu (marche, course, accroupi, saut).
--
-- Tout est local au client qui regarde : rien sur le reseau, rien cote serveur.

if SERVER then return end

LBDH_Guitare = LBDH_Guitare or {}
local G = LBDH_Guitare

local Vector, Matrix = Vector, Matrix
local math_sin, math_cos, math_sqrt, math_abs, math_atan2 = math.sin, math.cos, math.sqrt, math.abs, math.atan2
local math_Clamp, math_max, math_floor = math.Clamp, math.max, math.floor
local CurTime, IsValid = CurTime, IsValid

-- -------------------------------------------------------------------------
-- Matrices : tout passe par des rotations exprimees en repere monde et
-- appliquees a gauche des matrices d'os (D * M). L'echelle des os (joueur
-- redimensionne) est donc conservee.
-- -------------------------------------------------------------------------

local function Colonnes(x, y, z, t)
	return Matrix({
		{ x.x, y.x, z.x, t.x },
		{ x.y, y.y, z.y, t.y },
		{ x.z, y.z, z.z, t.z },
		{ 0, 0, 0, 1 },
	})
end

-- Rotation qui envoie le repere orthonorme direct (a1, a2, a3) sur (b1, b2, b3),
-- le point p0 allant en p1.
local function Passage(a1, a2, a3, b1, b2, b3, p0, p1)
	local c1 = b1 * a1.x + b2 * a2.x + b3 * a3.x
	local c2 = b1 * a1.y + b2 * a2.y + b3 * a3.y
	local c3 = b1 * a1.z + b2 * a2.z + b3 * a3.z
	return Colonnes(c1, c2, c3, p1 - (c1 * p0.x + c2 * p0.y + c3 * p0.z))
end

-- Rotation d'angle a (radians) autour de l'axe unitaire k passant par p.
local function Rotation(k, a, p)
	local c, s = math_cos(a), math_sin(a)
	local t = 1 - c
	local x, y, z = k.x, k.y, k.z
	local c1 = Vector(c + x * x * t, x * y * t + z * s, x * z * t - y * s)
	local c2 = Vector(x * y * t - z * s, c + y * y * t, y * z * t + x * s)
	local c3 = Vector(x * z * t + y * s, y * z * t - x * s, c + z * z * t)
	return Colonnes(c1, c2, c3, p - (c1 * p.x + c2 * p.y + c3 * p.z))
end

local function Appliquer(ent, os, D)
	for i = 1, #os do
		local b = os[i]
		local m = ent:GetBoneMatrix(b)
		if m then ent:SetBoneMatrix(b, D * m) end
	end
end

-- Angle signe de u vers v autour de l'axe k (u et v ramenes dans le plan normal a k).
local function AngleAutour(u, v, k)
	u = u - k * u:Dot(k)
	v = v - k * v:Dot(k)
	return math_atan2(k:Dot(u:Cross(v)), u:Dot(v))
end

local function Normal(v)
	local l = v:Length()
	if l < 1e-6 then return nil end
	return v / l
end

-- -------------------------------------------------------------------------
-- Squelette : indices des os et sous-arbres, une fois par modele.
-- Squelette ValveBiped (celui de tous les playermodels : ils partagent les
-- animations de m_anm.mdl, donc les memes orientations d'os). Os : X vers
-- l'enfant ; le coude plie autour de l'axe Z du bras ; main : Y = dos de la main.
-- -------------------------------------------------------------------------

G.Squelettes = G.Squelettes or {}

local VB = "ValveBiped.Bip01_"
local TORSION = {   -- os d'aide de l'avant-bras : part de la rotation de la main qu'ils suivent
	{ "_Forearm_twist1", 0.25 }, { "_Forearm_twist2", 0.5 }, { "_Forearm_twist3", 0.75 },
	{ "_Ulna", 0.5 }, { "_Wrist", 1 },
}

local function Squelette(ent)
	local mdl = ent:GetModel()
	if not mdl then return nil end
	local sq = G.Squelettes[mdl]
	if sq ~= nil then return sq or nil end

	local n = ent:GetBoneCount()
	if not n or n <= 0 then return nil end   -- modele pas encore charge : on reessaiera

	local enfants = {}
	for i = 0, n - 1 do
		local p = ent:GetBoneParent(i)
		if p and p >= 0 then
			enfants[p] = enfants[p] or {}
			enfants[p][#enfants[p] + 1] = i
		end
	end
	local function SousArbre(racine)
		local out, pile = {}, { racine }
		while #pile > 0 do
			local b = table.remove(pile)
			out[#out + 1] = b
			for _, c in ipairs(enfants[b] or {}) do pile[#pile + 1] = c end
		end
		return out
	end
	local function Os(nom) return ent:LookupBone(VB .. nom) end

	sq = {
		colonne1 = Os("Spine1"), colonne2 = Os("Spine2"), colonne4 = Os("Spine4"),
		clavG = Os("L_Clavicle"), clavD = Os("R_Clavicle"),
	}
	for _, cote in ipairs({ "L", "R" }) do
		local b = { bras = Os(cote .. "_UpperArm"), avbras = Os(cote .. "_Forearm"), main = Os(cote .. "_Hand") }
		if not (b.bras and b.avbras and b.main) then G.Squelettes[mdl] = false return nil end
		b.sousBras, b.sousAvbras, b.sousMain = SousArbre(b.bras), SousArbre(b.avbras), SousArbre(b.main)
		b.torsion = {}
		for _, t in ipairs(TORSION) do
			local i = Os(cote .. t[1])
			if i then b.torsion[#b.torsion + 1] = { i, t[2] } end
		end
		b.doigts = {}
		for f = 0, 4 do
			local seg = {}
			for s, suf in ipairs({ "", "1", "2" }) do
				local i = Os(cote .. "_Finger" .. f .. suf)
				if i then seg[s] = { i, SousArbre(i) } end
			end
			b.doigts[f] = seg
		end
		sq[cote] = b
	end
	if not (sq.colonne1 and sq.colonne2 and sq.colonne4 and sq.clavG and sq.clavD) then
		G.Squelettes[mdl] = false
		return nil
	end

	G.Squelettes[mdl] = sq
	return sq
end
G.Squelette = Squelette

-- -------------------------------------------------------------------------
-- Reperes
-- -------------------------------------------------------------------------

-- Repere du buste : O (os Spine2), F devant, L a gauche, U vers la tete.
local function Buste(ent, sq)
	local m1, m2, m4 = ent:GetBoneMatrix(sq.colonne1), ent:GetBoneMatrix(sq.colonne2), ent:GetBoneMatrix(sq.colonne4)
	local mg, md = ent:GetBoneMatrix(sq.clavG), ent:GetBoneMatrix(sq.clavD)
	if not (m1 and m2 and m4 and mg and md) then return nil end
	local U = Normal(m4:GetTranslation() - m1:GetTranslation())
	if not U then return nil end
	local L = mg:GetTranslation() - md:GetTranslation()
	L = Normal(L - U * L:Dot(U))
	if not L then return nil end
	return { O = m2:GetTranslation(), F = L:Cross(U), L = L, U = U }
end

-- Repere de la guitare dans le monde : N le long du manche (caisse -> tete),
-- T normale de la table (vers l'exterieur), D = N x T (vers le sol quand on joue).
-- Renvoie aussi l'origine et la rotation du modele pour le dessin.
function G.Cadre(ent, cfg)
	local sq = Squelette(ent)
	if not sq then return nil end
	local B = Buste(ent, sq)
	if not B then return nil end

	local P = cfg.pose
	local a, b, g = math.rad(P.elevation), math.rad(P.avance), math.rad(P.inclinaison)
	local N = Normal(B.L * (math_cos(a) * math_cos(b)) + B.F * (math_cos(a) * math_sin(b)) + B.U * math_sin(a))
	local T0 = B.F * math_cos(g) + B.U * math_sin(g) - B.L * math_sin(b)
	local T = Normal(T0 - N * T0:Dot(N))
	local D = N:Cross(T)

	local ech = (cfg.echelle or 1) * (ent:GetModelScale() or 1)
	local o = P.position
	local A = B.O + B.F * (o.x * ech) + B.L * (o.y * ech) + B.U * (o.z * ech)

	local n, t = cfg.manche, cfg.table
	local d = n:Cross(t)
	local M = Passage(n, t, d, N, T, D, cfg.ancre * ech, A)

	local c = {
		B = B, N = N, T = T, D = D, echelle = ech, matrice = M,
		origine = M:GetTranslation(), angles = M:GetAngles(),
	}
	-- point local du modele -> monde
	function c.Point(p)
		return M * (p * ech)
	end
	return c
end

-- -------------------------------------------------------------------------
-- Bras : cinematique inverse a deux segments, puis orientation de la main,
-- puis report de la torsion sur les os d'aide, puis doigts.
-- -------------------------------------------------------------------------

local function Bras(ent, b, cible, pole, xMain, yMain, doigts)
	local mU, mF, mH = ent:GetBoneMatrix(b.bras), ent:GetBoneMatrix(b.avbras), ent:GetBoneMatrix(b.main)
	if not (mU and mF and mH) then return end
	local pU, pF, pH = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
	local la, lb = pU:Distance(pF), pF:Distance(pH)
	if la < 0.5 or lb < 0.5 then return end

	local n = Normal(cible - pU)
	if not n then return end
	local d = math_Clamp(pU:Distance(cible), math_abs(la - lb) + 0.1, (la + lb) * 0.995)

	-- position du coude : dans le plan (epaule, main, pole)
	local m = Normal(pole - n * pole:Dot(n))
	if not m then return end
	local cosA = (la * la + d * d - lb * lb) / (2 * la * d)
	local sinA = math_sqrt(math_max(0, 1 - cosA * cosA))
	local pE = pU + n * (la * cosA) + m * (la * sinA)
	local pT = pU + n * d

	-- 1) bras : (axe, charniere) ancien -> nouveau. Sur ValveBiped, u x f est
	-- oppose a l'axe Z du bras (flexion autour de -Z).
	local u0 = Normal(pF - pU)
	local z0 = mU:GetUp()
	z0 = Normal(z0 - u0 * z0:Dot(u0))
	if not (u0 and z0) then return end
	local u1 = Normal(pE - pU)
	local f1 = Normal(pT - pE)
	if not (u1 and f1) then return end
	local z1 = Normal(f1:Cross(u1))
	if not z1 then return end
	Appliquer(ent, b.sousBras, Passage(u0, z0:Cross(u0), z0, u1, z1:Cross(u1), z1, pU, pU))

	-- 2) avant-bras : rotation autour de la charniere pour viser la main
	mH = ent:GetBoneMatrix(b.main)
	local fc = Normal(mH:GetTranslation() - pE)
	if fc then
		Appliquer(ent, b.sousAvbras, Rotation(z1, AngleAutour(fc, f1, z1), pE))
	end

	-- 3) main : X = doigts, Y = dos de la main
	mH = ent:GetBoneMatrix(b.main)
	local xh, zh = mH:GetForward(), mH:GetUp()
	xh, zh = Normal(xh), Normal(zh)
	local X = Normal(xMain)
	local Y = X and Normal(yMain - X * yMain:Dot(X))
	if xh and zh and X and Y then
		local avant = zh
		Appliquer(ent, b.sousMain, Passage(xh, zh:Cross(xh), zh, X, Y, X:Cross(Y), pT, pT))
		-- 4) torsion reportee sur les os d'aide de l'avant-bras (sinon poignet tordu)
		local apres = ent:GetBoneMatrix(b.main):GetUp()
		local tw = AngleAutour(avant, apres, f1)
		for _, t in ipairs(b.torsion) do
			local mb = ent:GetBoneMatrix(t[1])
			if mb then Appliquer(ent, { t[1] }, Rotation(f1, tw * t[2], mb:GetTranslation())) end
		end
	end

	-- 5) doigts
	if doigts then G.Doigts(ent, b, doigts) end
end

-- Doigts : d'abord l'opposition du pouce (vers la paume, autour de l'axe Y de sa
-- premiere phalange : c'est ce qui le fait passer derriere le manche), puis la
-- flexion (degres) de chaque phalange autour de son axe Z.
function G.Doigts(ent, b, doigts)
	do
		local oppo, pouce = doigts.oppo, b.doigts[0]
		if oppo and oppo ~= 0 and pouce and pouce[1] then
			local mb = ent:GetBoneMatrix(pouce[1][1])
			if mb then
				local x, z = Normal(mb:GetForward()), Normal(mb:GetUp())
				local k = x and z and Normal(z:Cross(x))
				if k then Appliquer(ent, pouce[1][2], Rotation(k, math.rad(oppo), mb:GetTranslation())) end
			end
		end
		-- ecartement des doigts (degres, autour de l'axe Y de la premiere phalange) : doigts.ecarts[f]
		local ecarts = doigts.ecarts
		if ecarts then
			for f = 1, 4 do
				local a, seg = ecarts[f], b.doigts[f]
				if a and a ~= 0 and seg and seg[1] then
					local mb = ent:GetBoneMatrix(seg[1][1])
					if mb then
						local x, z = Normal(mb:GetForward()), Normal(mb:GetUp())
						local k = x and z and Normal(z:Cross(x))
						if k then Appliquer(ent, seg[1][2], Rotation(k, math.rad(a), mb:GetTranslation())) end
					end
				end
			end
		end
		for f = 0, 4 do
			local plis, seg = doigts[f], b.doigts[f]
			if plis and seg then
				for s = 1, 3 do
					local a = plis[s]
					if a and a ~= 0 and seg[s] then
						local mb = ent:GetBoneMatrix(seg[s][1])
						if mb then
							local k = Normal(mb:GetUp())
							if k then Appliquer(ent, seg[s][2], Rotation(k, -math.rad(a), mb:GetTranslation())) end
						end
					end
				end
			end
		end
	end
end

-- Direction exprimee dans le repere guitare (n, d, t) ou buste (f, l, u).
local function DirG(c, v) return c.N * v.x + c.D * v.y + c.T * v.z end
local function DirB(c, v) return c.B.F * v.x + c.B.L * v.y + c.B.U * v.z end

-- Position du repere guitare : point local + decalage (n, d, t) en unites de modele.
local function PointG(c, p, v)
	local w = c.Point(p)
	if v then w = w + DirG(c, v) * c.echelle end
	return w
end

-- Case k de la touche (0 = sillet) : point sur l'axe du manche, en coordonnees locales.
local function Case(cfg, k)
	local t = cfg.touche
	local l = t.sillet - t.diapason * (1 - 2 ^ (-k / 12))
	return t.axe + cfg.manche * l
end

-- -------------------------------------------------------------------------
-- Jeu : ou sont les mains a l'instant t.
-- -------------------------------------------------------------------------

local function Lisse(x) return x * x * (3 - 2 * x) end

-- Main gauche : change de position sur le manche toutes les ~1,6 s quand on joue.
local POSITIONS = { 2, 3, 1, 5, 3, 2, 7, 3 }
local function CaseGauche(graine, t, joue)
	if not joue then return 2 end
	local periode = 1.6
	local i = math_floor(t / periode)
	local a = POSITIONS[(i + graine) % #POSITIONS + 1]
	local b = POSITIONS[(i + graine + 1) % #POSITIONS + 1]
	local x = (t / periode) - i
	x = math_Clamp((x - 0.85) / 0.15, 0, 1)   -- glisse sur les 15 derniers % de la mesure
	return a + (b - a) * Lisse(x)
end

-- Main droite : aller-retour (bas-haut) sur les cordes, au tempo du morceau.
local function Grattage(t, joue, tempo)
	if not joue then return 0 end
	local f = tempo or 2.2   -- allers-retours par seconde
	local x = math_sin(t * f * math.pi * 2)
	return x * math_abs(x) ^ 0.35   -- coup de poignet un peu sec
end

-- etat = { joue = bool, t = secondes depuis le debut du morceau, graine = entier }
function G.Poser(ent, cfg, etat)
	local sq = Squelette(ent)
	if not sq then return end
	local c = G.Cadre(ent, cfg)
	if not c then return end
	local P = cfg.mains
	local joue, t = etat.joue, etat.t or 0

	-- main droite (grattage)
	local g = Grattage(t, joue, etat.tempo)
	local R = P.droite
	local cibleD = PointG(c, cfg.rosace, R.decalage + R.course * g)
	Bras(ent, sq.R, cibleD, DirB(c, R.pole), DirG(c, R.doigts + R.doigtsCourse * g), DirG(c, R.dos), R.plis)

	-- main gauche (accords)
	local Lh = P.gauche
	local k = CaseGauche(etat.graine or 0, t, joue)
	local cibleG = PointG(c, Case(cfg, k), Lh.decalage)
	Bras(ent, sq.L, cibleG, DirB(c, Lh.pole), DirG(c, Lh.doigts), DirG(c, Lh.dos), Lh.plis)
end

-- -------------------------------------------------------------------------
-- Trompette
--   Au repos : tenue a deux mains devant la poitrine, prete a etre levee (son choix du 12/11), pavillon
--              incline vers le sol, hors du corps. Les mains gardent LA MEME prise qu'en jeu :
--              passer au jeu ne fait que lever la trompette aux levres.
--   En jeu   : embouchure sur la bouche, pavillon devant (suit un peu le regard) ; index, majeur et
--              annulaire droits sur les trois boutons, qui s'enfoncent au rythme de l'air.
--   Passage de l'un a l'autre lisse sur ~0,45 s (poids w, garde sur le joueur, local au client).
-- Reperes du modele (G.Config.lbdh_trompette) : -Y vers le pavillon, +Z vers le haut des pistons, +X a gauche.
-- -------------------------------------------------------------------------

local TR = {
	-- reglages en jeu sans recharger (unites de jeu / degres)
	cv_avant = CreateClientConVar("lbdh_trompette_levres_avant", "0.4", false, false, "Embouchure devant les levres"),
	cv_haut = CreateClientConVar("lbdh_trompette_levres_haut", "0", false, false, "Embouchure plus haut/bas"),
	cv_incl = CreateClientConVar("lbdh_trompette_inclinaison", "10", false, false, "Pavillon incline vers le sol (degres)"),

	-- Mains, dans le repere de la trompette (x gauche, y vers l'embouchure, z vers le haut des pistons).
	-- Reglages trouves par recherche automatique EN JEU, sur le squelette d'un clone du joueur (voir
	-- Desktop/Claude code/trompette/LISEZMOI-POSE.txt) : bouts de l'index, du majeur et de l'annulaire droits
	-- sur les boutons 1, 2, 3 (appui d'en haut), pouce droit sous la branche d'embouchure, auriculaire pose
	-- sur la branche ; main gauche paume contre le flanc gauche du bloc, doigts autour de la coulisse du
	-- 3e piston, pouce en haut ; aucune phalange dans le metal, aucune articulation retournee.
	-- Ne pas retoucher a la main sans revoir en jeu.
	droite = {
		poignet = Vector(-5.73, 1.04, 6.06),      -- os R_Hand, a droite des pistons, a hauteur des boutons
		doigts = Vector(2.34, 0.21, 1.89),
		dos = Vector(-1.42, 0.8, 1.54),           -- dos de la main vers le haut-droite
		pole = Vector(-0.25, -0.45, -1),          -- coude bas, un peu ecarte a droite (repere buste f, l, u)
		-- doigts arrondis, ecartes pour suivre les trois boutons (index 1, majeur 2, annulaire 3), auriculaire
		-- colle a l'annulaire ; aucune articulation retournee
		plis = { [0] = { 30.6, 16.3, -10 }, [1] = { 0, 6.8, 88.2 }, [2] = { 0.1, 31.5, 52 }, [3] = { 19.4, 0, 45 },
			[4] = { 24.4, 10, 45 }, ecarts = { 8.1, -6.3, -29.6, -30 } },
		enfonce = 14,                             -- flexion ajoutee au doigt qui enfonce son piston
	},
	gauche = {
		poignet = Vector(2.61, 0.95, 1.51),
		doigts = Vector(-1.34, -1.23, 0.77),
		dos = Vector(1.35, -0.63, -0.37),
		pole = Vector(-0.1, 0.45, -1),            -- coude bas, pas en aile
		plis = { [0] = { 41.8, 18.1, 0 }, oppo = 30.4, [1] = { 5, 63.2, 70 }, [2] = { 5, 63.2, 70 }, [3] = { 5, 63.2, 70 }, [4] = { 5, 63.2, 70 } },
	},
	-- repos : ou est le bloc des pistons dans le repere du buste (f devant, l gauche, u haut, depuis Spine2).
	-- Valeurs choisies le 12/11 en mesurant en jeu la penetration de ~370 points de la trompette dans les
	-- volumes de collision du corps (buste, bassin, cuisses, bras) : 0, avec de la marge pour les manteaux.
	-- Avant (pavillon tourne de 28 degres vers la gauche, bloc a 9 devant) l'embouchure rentrait dans le
	-- flanc droit et le ventre.
	repos = {
		centre = Vector(-0.35, 0.5, 4),           -- point de la trompette (milieu du bloc des pistons)
		place = Vector(16, -1.3, -3.3),           -- devant la poitrine, assez loin pour ne pas toucher le ventre
		descente = 55,                            -- pavillon vers le sol (degres)
		lacet = -5,                               -- presque droit devant (degres, positif = vers la gauche)
	},
	bouche = {},   -- position de la bouche dans le repere de Head1, par modele (mesuree hors rappel)
}
G.Trompette = TR

-- Bouche : attache « mouth » ramenee dans le repere de l'os Head1. Mesuree HORS du rappel d'os (dans le
-- rappel, GetAttachment rend la pose de l'image precedente) ; sans attache, 4,3 devant et 0,7 sous la tete.
function G.MesurerBouche(ply)
	local mdl = ply:GetModel()
	if not mdl or TR.bouche[mdl] ~= nil then return end
	local a = ply:LookupAttachment("mouth")
	local t = ply:LookupBone("ValveBiped.Bip01_Head1")
	if not (a and a > 0 and t) then TR.bouche[mdl] = false return end
	local att, mT = ply:GetAttachment(a), ply:GetBoneMatrix(t)
	if att and mT then TR.bouche[mdl] = mT:GetInverseTR() * att.Pos end
end

local function Bouche(ent, B)
	local t = ent:LookupBone("ValveBiped.Bip01_Head1")
	local mT = t and ent:GetBoneMatrix(t)
	if not mT then return nil end
	local loc = TR.bouche[ent:GetModel()]
	if loc then return mT * loc end
	return mT:GetTranslation() + B.F * 4.3 - B.U * 0.7
end

-- (av, g, h) orthonorme direct a partir d'une direction et d'un « haut » approche.
local function Orthonormer(av, h)
	av = Normal(av)
	if not av then return nil end
	h = Normal(h - av * h:Dot(av))
	if not h then return nil end
	return av, h:Cross(av), h   -- g = h x av
end

-- Point local de la trompette -> monde, pour un repere (av, g, h) ou le point local pL est en pM.
local function PointRepere(X, p, ech)
	local d = p - X.pL
	return X.pM + (X.g * d.x - X.av * d.y + X.h * d.z) * ech
end

-- Poids de jeu lisse (0 = repos, 1 = aux levres), garde par joueur. Le rappel d'os passe plusieurs fois
-- par image (ombres, reflets) : le temps vient de RealTime, pas du nombre d'appels.
local function Poids(ent, joue)
	local now = RealTime()
	local w, t = ent.LBDH_TrW or 0, ent.LBDH_TrT or now
	local dt = math_Clamp(now - t, 0, 0.1)
	w = math_Clamp(w + (joue and dt or -dt) / 0.45, 0, 1)
	ent.LBDH_TrW, ent.LBDH_TrT = w, now
	return w
end

local function Melange(a, b, w) return a + (b - a) * w end

-- La ligne embouchure -> pavillon du modele n'est pas son axe -Y (pavillon 2,3 plus a gauche) : on tourne
-- la trompette autour de h pour que CETTE ligne suive la direction voulue.
local function Redresser(cfg, av, g)
	local ligne = cfg.pavillon - cfg.embouchure
	local th = math_atan2(ligne.x, -ligne.y)
	return av * math_cos(th) - g * math_sin(th), g * math_cos(th) + av * math_sin(th)
end

-- Repere de la trompette (meme forme que G.Cadre : origine, angles, Point) au poids w.
local function CalculerCadre(ent, cfg, w)
	local sq = Squelette(ent)
	if not sq then return nil end
	local B = Buste(ent, sq)
	if not B then return nil end
	local ech = (cfg.echelle or 1) * (ent:GetModelScale() or 1)

	-- au repos : devant la poitrine
	local Rp = TR.repos
	local d, l = math.rad(Rp.descente), math.rad(Rp.lacet)
	local plan = B.F * math_cos(l) + B.L * math_sin(l)
	local av0, g0, h0 = Orthonormer(plan * math_cos(d) - B.U * math_sin(d), B.U)
	if not av0 then return nil end
	av0, g0 = Redresser(cfg, av0, g0)
	local p = Rp.place
	local X0 = { av = av0, g = g0, h = h0, pL = Rp.centre,
		pM = B.O + (B.F * p.x + B.L * p.y + B.U * p.z) * ech }

	-- aux levres : pavillon devant le buste, incline vers le sol, suit un peu le regard (tangage)
	local X = X0
	local bouche = w > 0 and Bouche(ent, B)
	if bouche then
		local tangage = math_Clamp(ent:EyeAngles().p, -45, 45) * 0.6
		local a = math.rad(TR.cv_incl:GetFloat() + tangage)
		local av1, g1, h1 = Orthonormer(B.F * math_cos(a) - B.U * math_sin(a), B.U)
		if av1 then
			av1, g1 = Redresser(cfg, av1, g1)
			local X1 = { av = av1, g = g1, h = h1, pL = cfg.embouchure,
				pM = bouche + av1 * TR.cv_avant:GetFloat() + h1 * TR.cv_haut:GetFloat() }
			if w >= 1 then
				X = X1
			else
				-- melange : l'embouchure va de sa place au repos aux levres, les axes tournent avec
				local s = w * w * (3 - 2 * w)
				local av, g, h = Orthonormer(Melange(X0.av, X1.av, s), Melange(X0.h, X1.h, s))
				if av then
					X = { av = av, g = g, h = h, pL = cfg.embouchure,
						pM = Melange(PointRepere(X0, cfg.embouchure, ech), X1.pM, s) }
				end
			end
		end
	end

	-- Les reperes de G.Config et de TR sont dans l'espace des SOMMETS du fichier (pavillon -Y, gauche +X) ;
	-- l'os unique du modele (blender_implicit) les tourne de 90 degres autour de Z : dans l'espace du modele
	-- tel que le moteur le dessine, (x, y, z) devient (-y, x, z) — pavillon +X, gauche +Y, haut +Z (mesure en
	-- jeu le 12/11 par GetBoneMatrix sur un ClientsideModel ; l'oublier couchait la trompette en travers).
	local function Moteur(q) return Vector(-q.y, q.x, q.z) end
	local M = Passage(Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1), X.av, X.g, X.h, Moteur(X.pL) * ech, X.pM)
	local c = { B = B, echelle = ech, matrice = M, origine = M:GetTranslation(), angles = M:GetAngles(), w = w }
	function c.Point(q) return M * (Moteur(q) * ech) end
	-- direction locale de la trompette (x gauche, y vers l'embouchure, z haut) -> monde
	function c.Dir(v) return X.g * v.x - X.av * v.y + X.h * v.z end
	return c
end

-- Pour le dessin : le repere calcule par le rappel d'os de cette image (avant les bras), sinon un calcul.
function G.CadreTrompette(ent, cfg)
	local c = ent.LBDH_TrCadre
	if c and ent.LBDH_TrImage == FrameNumber() then return c end
	return CalculerCadre(ent, cfg, ent.LBDH_TrW or 0)
end

-- Lequel des trois doigts enfonce son piston a l'instant t (motif qui tourne au tempo de l'air).
local MOTIF = { 1, 0, 2, 1, 3, 0, 2, 0, 1, 3, 1, 0 }
local function PistonsEnfonces(t, joue, tempo)
	if not joue then return 0, 0, 0 end
	local f = (tempo or 2) * 1.5
	local i = math_floor(t * f)
	local x = t * f - i
	local enf = MOTIF[i % #MOTIF + 1]
	local amp = math_sin(math_Clamp(x / 0.8, 0, 1) * math.pi)
	return enf == 1 and amp or 0, enf == 2 and amp or 0, enf == 3 and amp or 0
end

-- Copie des flexions avec un supplement par doigt (index 1, majeur 2, annulaire 3).
local function PlisAvec(base, extra)
	local t = {}
	for k, v in pairs(base) do
		if istable(v) then t[k] = table.Copy(v) else t[k] = v end
	end
	for f, a in pairs(extra) do
		if t[f] and a ~= 0 then t[f][1] = t[f][1] + a * 0.5; t[f][2] = t[f][2] + a end
	end
	return t
end

-- Les deux mains tiennent toujours la trompette, a la meme prise au repos et en jeu ; seuls les pistons
-- s'enfoncent pendant l'air (et seulement une fois la trompette aux levres).
function G.PoserTrompette(ent, cfg, etat)
	local sq = Squelette(ent)
	if not sq then return end
	local w = Poids(ent, etat.joue)
	local c = CalculerCadre(ent, cfg, w)
	if not c then return end
	ent.LBDH_TrCadre, ent.LBDH_TrImage = c, FrameNumber()
	local function DirB(v) return c.B.F * v.x + c.B.L * v.y + c.B.U * v.z end

	local D = TR.droite
	local plis = D.plis
	if etat.joue and w > 0.8 then
		local p1, p2, p3 = PistonsEnfonces(etat.t or 0, true, etat.tempo)
		plis = PlisAvec(D.plis, { [1] = p1 * D.enfonce, [2] = p2 * D.enfonce, [3] = p3 * D.enfonce })
	end
	Bras(ent, sq.R, c.Point(D.poignet), DirB(D.pole), c.Dir(D.doigts), c.Dir(D.dos), plis)

	local Lh = TR.gauche
	Bras(ent, sq.L, c.Point(Lh.poignet), DirB(Lh.pole), c.Dir(Lh.doigts), c.Dir(Lh.dos), Lh.plis)
end

-- -------------------------------------------------------------------------
-- Branchement sur les joueurs
-- -------------------------------------------------------------------------

-- Etat de jeu lu sur l'arme (variables reseau posees par le serveur).
function G.Etat(arme)
	local fin = arme:GetNW2Float("lbdh_guitare_fin", 0)
	local debut = arme:GetNW2Float("lbdh_guitare_debut", 0)
	local now = CurTime()
	local m = G.Morceaux and G.Morceaux[arme:GetNW2String("lbdh_guitare_air", "")]
	return { joue = now < fin, t = now - debut, graine = arme:EntIndex(), tempo = m and m.tempo }
end

local function Rappel(ply)
	if not G.Actif then return end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) then return end
	local cfg = G.Config and G.Config[arme:GetClass()]
	if not cfg then return end
	if cfg.poseur == "trompette" then G.PoserTrompette(ply, cfg, G.Etat(arme)) return end
	G.Poser(ply, cfg, G.Etat(arme))
end
G.Actif = true

-- Le rappel ne pointe que vers G.Rappel : un rechargement du fichier change la
-- logique sans empiler de rappels sur les joueurs.
G.Rappel = Rappel
function G.Accrocher(ply)
	if ply.LBDH_GuitareRappel then return end
	ply.LBDH_GuitareRappel = ply:AddCallback("BuildBonePositions", function(p)
		local ok, err = pcall(G.Rappel, p)
		if not ok and not G.ErreurVue then
			G.ErreurVue = true
			ErrorNoHalt("[lbdh_guitare] " .. tostring(err) .. "\n")
		end
	end)
end

-- Guitare dessinee dans le repere du buste (remplace SWEP:DrawWorldModel).
function G.DessinerArme(arme)
	local owner = arme:GetOwner()
	local cfg = G.Config and G.Config[arme:GetClass()]
	if not IsValid(owner) or not cfg then
		arme:DrawModel()   -- posee au sol
		return
	end
	G.Accrocher(owner)
	if cfg.poseur == "trompette" then G.MesurerBouche(owner) end

	local c
	if cfg.poseur == "trompette" then c = G.CadreTrompette(owner, cfg) else c = G.Cadre(owner, cfg) end
	if not c then
		arme:DrawModel()   -- squelette inattendu : dessin d'origine (dans la main)
		return
	end

	local mdl = arme.LBDH_GuitareModele
	if not IsValid(mdl) or mdl.LBDH_Source ~= cfg.modele then
		if IsValid(mdl) then mdl:Remove() end
		mdl = ClientsideModel(cfg.modele, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return end
		mdl:SetNoDraw(true)
		mdl:SetSkin(cfg.skin or 0)
		mdl.LBDH_Source = cfg.modele
		arme.LBDH_GuitareModele = mdl
	end
	if mdl.LBDH_Echelle ~= c.echelle then
		local s = Matrix()
		s:Scale(Vector(c.echelle, c.echelle, c.echelle))
		mdl:EnableMatrix("RenderMultiply", s)
		mdl.LBDH_Echelle = c.echelle
	end
	mdl:SetPos(c.origine)
	mdl:SetAngles(c.angles)
	mdl:SetupBones()
	mdl:DrawModel()
end

function G.RetirerModele(arme)
	local mdl = arme.LBDH_GuitareModele
	if IsValid(mdl) then mdl:Remove() end
	arme.LBDH_GuitareModele = nil
end

