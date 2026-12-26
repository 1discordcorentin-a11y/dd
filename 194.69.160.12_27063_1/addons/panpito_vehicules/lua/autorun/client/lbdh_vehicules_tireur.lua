-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/client/lbdh_vehicules_tireur.lua
-- Tireur debout des vehicules legers armes (Kubelwagen MG 34, Jeep Willys M1919) : pieds plantes derriere l'affut,
-- jambes droites ; quand la MG tourne, les hanches pivotent un peu sur les pieds, le dos se tord et se penche pour
-- garder les epaules derriere l'arme, la tete vise le long du canon, et les deux mains suivent les poignees par cinematique inverse a deux segments (meme technique que lbdh_guitare/cl_pose.lua). Tout est local au client qui regarde : rien sur le reseau.
-- Le siege (passager 1, posture idle_all_01) ne bouge pas : seul le dessin du joueur est deplace.

if SERVER then return end

LBDH_Tireur = LBDH_Tireur or {}
local T = LBDH_Tireur

local Vector, Matrix = Vector, Matrix
local math_sin, math_cos, math_sqrt, math_abs, math_atan2 = math.sin, math.cos, math.sqrt, math.abs, math.atan2
local math_Clamp, math_max, math_min = math.Clamp, math.max, math.min
local IsValid = IsValid
local LACHER = 3                 -- au-dela de l allonge + LACHER, la main lache la poignee (cf. Bras)
local PAUME_PRISE = 2.8          -- poignet -> creux de la paume, pour une main refermee sur une poignee d'arme

-- Points des poignees dans le repere de l'os mg_pitch (releves sur le maillage le 08/10 : x = -arriere, etc. ;
-- point P du repere vehicule a la pose 0 -> local = (P.y, -P.x, P.z)).
-- pieds : place des pieds (repere vehicule, x y) ; le siege du tireur est pose 6,2 u sous la surface (plancher de la
-- Willys z 35, banquette arriere de la Kubel z 31, releves sur le maillage) pour que les pieds soient DESSUS.
-- osYaw / osPitch : pivots des os mg_yaw / mg_pitch a la pose 0 (repere vehicule) : la poignee est calculee depuis les
-- pose parameters de la MG, pas depuis les os du vehicule (qui peuvent avoir une image de retard sur le joueur).
T.Config = {
	lbdh_kubel82_mg34 = {
		siege = 2,
		droite = Vector(0.3, 12.8, -3.5),     -- poignee pistolet
		gauche = Vector(2.5, 12.0, 0.5),      -- flanc gauche de la culasse
		pieds = Vector(-30, -2.6, 0),         -- au repos : sur la banquette, a gauche de la crosse (qui longe son flanc droit)
		boite = { -30, -14, -22, 22 },        -- ou il peut marcher (x min, x max, y min, y max) : banquette arriere jusqu'aux sieges avant
		plancher = { x0 = -30, y0 = -22, pas = 4, z = { { 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30 }, { 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31 }, { 32, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 32 }, { 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32 }, { 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32 } } },
		osYaw = Vector(-8.2, -12.6, 68.9), osPitch = Vector(-11.8, -12.6, 73.2),
	},
	lbdh_willys_cod_m1919 = {
		siege = 2,
		droite = Vector(0, 19.6, -1.0),       -- memes poignees que lbdh_willys_m1919 (meme MG, meme os mg_pitch)
		gauche = Vector(2.2, 15.0, 1.0),
		pieds = Vector(-54, 0.6, 0),          -- au repos : sur la banquette arriere de la CoD (dessus z 32)
		boite = { -62, -36, -16, 16 },        -- banquette, plancher arriere et espace entre les sieges avant
		plancher = { x0 = -62, y0 = -16, pas = 4, z = { { 32, 38, 38, 38, 38, 38, 38, 38, 32 }, { 30, 32, 32, 32, 32, 32, 32, 32, 30 }, { 30, 32, 32, 32, 32, 32, 32, 32, 30 }, { 30, 32, 32, 32, 32, 32, 32, 32, 30 }, { 26, 31, 31, 31, 31, 31, 31, 31, 26 }, { 30, 26, 26, 26, 26, 26, 26, 26, 30 }, { 26, 26, 26, 26, 26, 26, 26, 26, 26 }, { 26, 26, 26, 26, 26, 26, 26, 26, 26 } } },
		osYaw = Vector(-29.68, 0.59, 63.48), osPitch = Vector(-33.7, 0.62, 70.42),
	},
}

-- Valeur (degres) d'un pose parameter de la MG ; cote client GetPoseParameter rend une valeur ramenee a 0..1.
local function Pose(veh, nom)
	local id = veh:LookupPoseParameter(nom)
	if not id or id < 0 then return 0 end
	local mn, mx = veh:GetPoseParameterRange(id)
	return mn + veh:GetPoseParameter(nom) * (mx - mn)
end

-- Matrice monde de l'os mg_pitch : pivot de lacet, lacet (+ = gauche), pivot de hausse, hausse (+ = vers le haut),
-- puis le lacet de 90 que studiomdl donne a tous les os.
-- Panpito (26/10) : poseYaw/posePitch = noms des pose parameters du poste (w<k>_yaw/w<k>_pitch), psi = lacet de l'affut au
-- repos (MG arriere : 180) : la hausse tourne autour de la laterale du canon au repos, pas de celle du vehicule.
local function MatriceMG(veh, cfg)
	local m = Matrix()
	m:Translate(cfg.osYaw)
	m:Rotate(Angle(0, Pose(veh, cfg.poseYaw or "machinegun_yaw"), 0))
	m:Translate(cfg.osPitch - cfg.osYaw)
	if cfg.psi then m:Rotate(Angle(0, cfg.psi, 0)) end
	m:Rotate(Angle(-Pose(veh, cfg.posePitch or "machinegun_pitch"), 0, 0))
	if cfg.psi then m:Rotate(Angle(0, -cfg.psi, 0)) end
	m:Rotate(Angle(0, 90, 0))
	return veh:GetWorldTransformMatrix() * m
end
T.MatriceMG = MatriceMG

-- ---------------------------------------------------------------------------------------------------------------
-- Matrices (cf. lbdh_guitare/cl_pose.lua) : rotations en repere monde appliquees a gauche des matrices d'os.
-- ---------------------------------------------------------------------------------------------------------------

local function Colonnes(x, y, z, t)
	return Matrix({
		{ x.x, y.x, z.x, t.x },
		{ x.y, y.y, z.y, t.y },
		{ x.z, y.z, z.z, t.z },
		{ 0, 0, 0, 1 },
	})
end

local function Passage(a1, a2, a3, b1, b2, b3, p0, p1)
	local c1 = b1 * a1.x + b2 * a2.x + b3 * a3.x
	local c2 = b1 * a1.y + b2 * a2.y + b3 * a3.y
	local c3 = b1 * a1.z + b2 * a2.z + b3 * a3.z
	return Colonnes(c1, c2, c3, p1 - (c1 * p0.x + c2 * p0.y + c3 * p0.z))
end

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

-- ---------------------------------------------------------------------------------------------------------------
-- Squelette ValveBiped : indices et sous-arbres, une fois par modele.
-- ---------------------------------------------------------------------------------------------------------------

T.Squelettes = {}   -- vide a chaque chargement (le contenu du squelette peut changer)
local VB = "ValveBiped.Bip01_"
local TORSION = { { "_Forearm_twist1", 0.25 }, { "_Forearm_twist2", 0.5 }, { "_Forearm_twist3", 0.75 }, { "_Ulna", 0.5 }, { "_Wrist", 1 } }

local function Squelette(ent)
	local mdl = ent:GetModel()
	if not mdl then return nil end
	local sq = T.Squelettes[mdl]
	if sq ~= nil then return sq or nil end
	local n = ent:GetBoneCount()
	if not n or n <= 0 then return nil end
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
	sq = { tous = {}, bassin = Os("Pelvis"), colonne0 = Os("Spine"), colonne1 = Os("Spine1"), colonne2 = Os("Spine2"), cou = Os("Neck1"), colonne4 = Os("Spine4"), clavG = Os("L_Clavicle"), clavD = Os("R_Clavicle") }
	for i = 0, n - 1 do sq.tous[#sq.tous + 1] = i end
	for _, cote in ipairs({ "L", "R" }) do
		local b = { bras = Os(cote .. "_UpperArm"), avbras = Os(cote .. "_Forearm"), main = Os(cote .. "_Hand"), cuisse = Os(cote .. "_Thigh"), pied = Os(cote .. "_Foot") }
		if not (b.bras and b.avbras and b.main and b.cuisse and b.pied) then T.Squelettes[mdl] = false return nil end
		b.mollet = Os(cote .. "_Calf")      -- facultatif : genou des passagers assis (mains sur les cuisses)
		b.cote = cote
		b.sousBras, b.sousAvbras, b.sousMain, b.sousCuisse = SousArbre(b.bras), SousArbre(b.avbras), SousArbre(b.main), SousArbre(b.cuisse)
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
	if not (sq.bassin and sq.colonne0 and sq.colonne2 and sq.cou and sq.colonne1 and sq.colonne4 and sq.clavG and sq.clavD) then T.Squelettes[mdl] = false return nil end
	sq.sousColonne, sq.sousColonne2, sq.sousCou = SousArbre(sq.colonne0), SousArbre(sq.colonne2), SousArbre(sq.cou)
	T.Squelettes[mdl] = sq
	return sq
end

-- Repere du buste : F devant, L a gauche, U vers la tete.
local function Buste(ent, sq)
	local m1, m4, mg, md = ent:GetBoneMatrix(sq.colonne1), ent:GetBoneMatrix(sq.colonne4), ent:GetBoneMatrix(sq.clavG), ent:GetBoneMatrix(sq.clavD)
	if not (m1 and m4 and mg and md) then return nil end
	local U = Normal(m4:GetTranslation() - m1:GetTranslation())
	if not U then return nil end
	local L = mg:GetTranslation() - md:GetTranslation()
	L = Normal(L - U * L:Dot(U))
	if not L then return nil end
	return { F = L:Cross(U), L = L, U = U }
end

local POIGNET_MAX = math.rad(40)   -- mains au repos : flexion maximale du poignet pour suivre la cuisse
-- main dans le repere de l'avant-bras a la pose de reference (mesure le 27/10, meme valeur sur usarmy_ranger_m41_01 et
-- formal_nco_01) : roulis de 90 deg, poignet a peine plie
local MAIN_REPOS = { L = Angle(-6.108, 2.532, 90.137), R = Angle(6.108, 2.532, -89.664) }
local PRONATION_MAX = math.rad(110)   -- rotation de la main autour de l'avant-bras (paume vers la cuisse)

-- Bras : cible de la main (borne a 0,9 de l'allonge, cf. piege du « bras geant »), coude vers pole, main orientee.
local function Bras(ent, b, cible, pole, xMain, yMain, bas)
	local mU, mF, mH = ent:GetBoneMatrix(b.bras), ent:GetBoneMatrix(b.avbras), ent:GetBoneMatrix(b.main)
	if not (mU and mF and mH) then return end
	local pU, pF, pH = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
	local la, lb = pU:Distance(pF), pF:Distance(pH)
	if la < 0.5 or lb < 0.5 then return end
	-- poignee hors de portee : la main lache l'arme (bras laisse a l'animation) plutot que de s'etirer n'importe comment
	if pU:Distance(cible) > (la + lb) * 0.96 + LACHER then return false end
	local n = Normal(cible - pU)
	if not n then return end
	local d = math_Clamp(pU:Distance(cible), math_abs(la - lb) + 0.5, (la + lb) * 0.96)
	local m = Normal(pole - n * pole:Dot(n))
	if not m then return end
	local cosA = (la * la + d * d - lb * lb) / (2 * la * d)
	local sinA = math_sqrt(math_max(0, 1 - cosA * cosA))
	local pE = pU + n * (la * cosA) + m * (la * sinA)
	local pT = pU + n * d
	local u0 = Normal(pF - pU)
	local z0 = mU:GetUp()
	if not u0 then return end
	z0 = Normal(z0 - u0 * z0:Dot(u0))
	local u1, f1 = Normal(pE - pU), Normal(pT - pE)
	if not (z0 and u1 and f1) then return end
	local z1 = Normal(f1:Cross(u1)) or Normal(m:Cross(u1))
	if not z1 then return end
	Appliquer(ent, b.sousBras, Passage(u0, z0:Cross(u0), z0, u1, z1:Cross(u1), z1, pU, pU))
	mH = ent:GetBoneMatrix(b.main)
	local fc = Normal(mH:GetTranslation() - pE)
	if fc then Appliquer(ent, b.sousAvbras, Rotation(z1, AngleAutour(fc, f1, z1), pE)) end
	mH = ent:GetBoneMatrix(b.main)
	local xh, zh = Normal(mH:GetForward()), Normal(mH:GetUp())
	if bas then
		-- main au repos (passagers, 27/10 soir : « poignet trop long et deforme ») : la main ne fait que s'aligner sur
		-- l'avant-bras, un peu tombee vers le bas, par la plus petite rotation (roulis de l'animation garde, aucune
		-- vrille des os d'aide : c'est elle qui etirait le poignet)
		-- 27/10 nuit, vu en jeu : sur les banquettes hautes (cuisse baissee de 40 deg) l'avant-bras plonge et les doigts
		-- dans son axe traversaient la cuisse. La main suit la surface de la cuisse (bas = vers la cuisse), le poignet
		-- se relevant d'au plus POIGNET_MAX
		local X = f1
		local nb = Normal(bas)
		local tang = nb and Normal(f1 - nb * f1:Dot(nb))
		if tang then
			local ax = Normal(f1:Cross(tang))
			local a = math.acos(math_Clamp(f1:Dot(tang), -1, 1))
			X = ax and Normal(f1 * math_cos(math_min(a, POIGNET_MAX)) + ax:Cross(f1) * math_sin(math_min(a, POIGNET_MAX))) or tang
		end
		-- 27/10 nuit, vu en jeu sur un vrai joueur (modele de ceremonie) : garder l'orientation de la main de l'animation
		-- gardait aussi son roulis (pose AVANT : R_Hand roule de 50 deg) que les os d'aide du poignet ne suivent pas -> peau
		-- de l'avant-bras etiree hors de la manche. La main repart du repere de l'avant-bras + son decalage de repos
		-- (MAIN_REPOS, identique sur les modeles ValveBiped), puis se plie vers X : aucune torsion au poignet.
		local mF2 = ent:GetBoneMatrix(b.avbras)
		local Q = MAIN_REPOS[b.cote]
		if mF2 and Q then
			local R = Matrix(mF2)
			R:Rotate(Q)
			local hx, hy, hz = R:GetForward(), R:GetRight(), R:GetUp()
			local k = X and hx:Cross(X)
			if k and k:Length() > 1e-4 then
				local Rk = Rotation(Normal(k), math_atan2(k:Length(), hx:Dot(X)), Vector(0, 0, 0))
				hx, hy, hz = Rk * hx, Rk * hy, Rk * hz
			end
			local p = mH:GetTranslation()
			Appliquer(ent, b.sousMain, Passage(mH:GetForward(), mH:GetRight(), mH:GetUp(), hx, hy, hz, p, p))
			-- pronation : la main tourne autour de l'avant-bras jusqu'a avoir le dos (+Y) vers le haut, et la meme rotation
			-- est repartie sur les os de torsion (comme un vrai avant-bras : la peau suit, rien ne s'etire)
			local haut = nb and Normal(-nb - hx * (-nb):Dot(hx))
			if haut then
				local r = math_Clamp(AngleAutour(-hy, haut, hx), -PRONATION_MAX, PRONATION_MAX)
				Appliquer(ent, b.sousMain, Rotation(hx, r, p))
				for _, t in ipairs(b.torsion) do
					local mb = ent:GetBoneMatrix(t[1])
					if mb then Appliquer(ent, { t[1] }, Rotation(f1, r * t[2], mb:GetTranslation())) end
				end
			end
		end
		return true
	end
	local X = Normal(xMain)
	local Y = X and Normal(yMain - X * yMain:Dot(X))
	if xh and zh and X and Y then
		local avant = zh
		Appliquer(ent, b.sousMain, Passage(xh, zh:Cross(xh), zh, X, Y, X:Cross(Y), pT, pT))
		local tw = math_Clamp(AngleAutour(avant, ent:GetBoneMatrix(b.main):GetUp(), f1), -1.2, 1.2)
		for _, t in ipairs(b.torsion) do
			local mb = ent:GetBoneMatrix(t[1])
			if mb then Appliquer(ent, { t[1] }, Rotation(f1, tw * t[2], mb:GetTranslation())) end
		end
	end
	return true
end

-- Repartition du mouvement quand la MG tourne (pieds toujours au meme endroit) :
local HANCHES_MAX = math.rad(45)
local DOS_MAX = math.rad(80)     -- torsion du dos en plus des hanches, repartie sur Spine et Spine2
local PENCHE_MAX = math.rad(25)  -- inclinaison maximale du dos quand les poignees sont hors de portee
local TETE_MAX = math.rad(45)    -- la tete vise le long du canon
local CHEVILLE = 4.2             -- hauteur de l'os du pied (cheville) au-dessus de la semelle, idle_all_01
local PAS = 7                    -- les pieds restent poses tant que leur place voulue est a moins de PAS (unites)
local VITESSE_PAS = 90           -- vitesse d'un pas (unites par seconde)
-- Flexion des doigts (degres par phalange, autour de l'axe Z de chaque phalange ; 0 = pouce).
local PLIS_POIGNEE = { [0] = { 25, 30, 20 }, { 70, 75, 45 }, { 75, 80, 45 }, { 80, 80, 45 }, { 85, 80, 45 } }
local PLIS_DESSUS = { [0] = { 10, 15, 10 }, { 25, 30, 20 }, { 25, 30, 20 }, { 30, 30, 20 }, { 35, 30, 20 } }
local PLIS_REPOS = { [0] = { 5, 5, 5 }, { 10, 15, 10 }, { 12, 15, 10 }, { 14, 18, 10 }, { 16, 20, 12 } }   -- main posee a plat

-- droit : chaque phalange est d'abord remise dans l'axe de la precedente (doigts tendus), puis pliee de plis ; sans lui
-- les plis s'ajoutent a ceux de l'animation (sit_rollercoaster serre la barre du manege : mains en poing, 27/10)
local function Doigts(ent, b, plis, droit)
	for f = 0, 4 do
		local seg = b.doigts[f]
		local p = plis[f]
		if seg and p then
			local parent = b.main
			for s = 1, 3 do
				if seg[s] then
					local mb = ent:GetBoneMatrix(seg[s][1])
					local k = mb and Normal(mb:GetUp())
					if k then
						local a = -math.rad(p[s] or 0)
						if droit and (f > 0 or s > 1) then
							local mp = ent:GetBoneMatrix(parent)
							if mp then a = a + AngleAutour(mb:GetForward(), mp:GetForward(), k) end
						end
						if a ~= 0 then Appliquer(ent, seg[s][2], Rotation(k, a, mb:GetTranslation())) end
					end
					parent = seg[s][1]
				end
			end
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------
-- Pose du tireur
-- ---------------------------------------------------------------------------------------------------------------

-- Vehicule et config si le joueur est au poste de tir d'un vehicule connu.
local function Poste(ply)
	if not ply:InVehicle() then return nil end
	local pod = ply:GetVehicle()
	if not IsValid(pod) then return nil end
	local veh = pod:GetParent()
	if not IsValid(veh) or not veh.GetSpawn_List then return nil end
	local cfg = T.Config[veh:GetSpawn_List()]
	if not cfg then return nil end
	local index = pod:GetNWInt("pPodIndex", -1)
	if cfg.postes then
		cfg = cfg.postes[index]          -- Panpito : plusieurs postes de tir par vehicule
		if not cfg then return nil end
	elseif index ~= cfg.siege then
		return nil
	end
	return veh, cfg
end

-- Rotation (autour de p) qui amene la direction u sur la direction v, angle borne a amax.
local function Vers(u, v, p, amax, part)
	local k = Normal(u:Cross(v))
	if not k then return nil end
	local a = math_atan2(u:Cross(v):Length(), u:Dot(v)) * (part or 1)
	return Rotation(k, math_min(a, amax), p)
end

-- Place voulue des pieds (repere vehicule) : leur place au repos tournee avec la MG autour de l'affut, bornee a la boite.
local function PlaceVoulue(cfg, lacetDeg)
	local o = cfg.osYaw
	local d = Vector(cfg.pieds.x - o.x, cfg.pieds.y - o.y, 0)
	d:Rotate(Angle(0, lacetDeg - (cfg.psi or 0), 0))   -- pieds au repos donnes pour l'affut a son lacet de repos
	local b = cfg.boite
	return Vector(math_Clamp(o.x + d.x, b[1], b[2]), math_Clamp(o.y + d.y, b[3], b[4]), 0)
end

-- Hauteur du plancher sous (x, y), interpolee dans la carte cfg.plancher (relevee sur le maillage).
local function Plancher(cfg, x, y)
	local p = cfg.plancher
	local fx, fy = (x - p.x0) / p.pas, (y - p.y0) / p.pas
	local nx, ny = #p.z, #p.z[1]
	local i, j = math_Clamp(math.floor(fx), 0, nx - 2), math_Clamp(math.floor(fy), 0, ny - 2)
	local tx, ty = math_Clamp(fx - i, 0, 1), math_Clamp(fy - j, 0, 1)
	local z = p.z
	local a = z[i + 1][j + 1] * (1 - ty) + z[i + 1][j + 2] * ty
	local b = z[i + 2][j + 1] * (1 - ty) + z[i + 2][j + 2] * ty
	return a * (1 - tx) + b * tx
end

-- Pieds poses tant que la place voulue est a moins de PAS ; sinon un pas rapide vers elle (suivie pendant le pas).
local function Pieds(ply, cfg, voulu)
	local t = RealTime()
	local st = ply.LBDH_Pas
	if not st or st.cfg ~= cfg then
		st = { pos = voulu, cible = voulu, t = t, cfg = cfg }
		ply.LBDH_Pas = st
	end
	local enMarche = st.cible:Distance(st.pos) > 0.05
	if enMarche or st.pos:Distance(voulu) > PAS then st.cible = voulu end
	local dt = math_Clamp(t - st.t, 0, 0.1)
	st.t = t
	local ecart = st.cible - st.pos
	local l = ecart:Length()
	if l > 0.001 then st.pos = st.pos + ecart * math_min(1, VITESSE_PAS * dt / l) end
	return st.pos
end

function T.Poser(ply, veh, cfg)
	local sq = Squelette(ply)
	if not sq then return end
	-- Panpito (26/10, 3e version, son exigence) : le tireur reste IMMOBILE et plante a sa place, siege fixe, corps qui ne
	-- tourne plus avec l'arme (le secteur de tir est borne a +-30 deg au generateur pour que les mains restent sur les
	-- poignees). Poste « rigide » (canon, mortier, tourelle assise) : aucune pose ; poste « fige » (MG) : les bras seuls.
	if cfg.rigide then return end
	local mp = MatriceMG(veh, cfg)
	local up = veh:GetUp()
	local o = mp:GetTranslation()
	local fwd = Normal(mp * (cfg.avantLocal or Vector(0, -1, 0)) - o)
	local gauche = Normal(mp * (cfg.gaucheLocal or Vector(1, 0, 0)) - o)
	if not (fwd and gauche) then return end
	local haut = Normal(fwd:Cross(gauche)) or up
	local avant = Normal(veh:GetForward() - up * veh:GetForward():Dot(up))
	local fwdH = Normal(fwd - up * fwd:Dot(up)) or avant
	local cD, cG = mp * cfg.droite, mp * cfg.gauche
	local milieu = (cD + cG) * 0.5
	if not avant then return end
	local lacet = AngleAutour(avant, fwdH, up)   -- lacet de la MG par rapport a l'avant du vehicule

	-- Panpito (26/10) : corps fige (ni pas, ni torsion, ni penche, ni rotation), seuls les bras suivent les poignees, prise selon
	-- l'arme : « beches » (M2 : deux poignees verticales a l'arriere), « crosse » (MG34/42 : poignee-pistolet + main
	-- gauche a plat sur la crosse), « pistolet » (M1919 : poignee-pistolet + main gauche sur le dessus).
	if cfg.fige then
		local B = Buste(ply, sq)
		if not B then return end
		-- la cible de Bras est le POIGNET : la paume et les doigts depassaient de 3 u dans l'arme (« les mains sont dans
		-- l'arme », 26/10) -> poignet recule de la longueur de la paume, dans le sens des doigts
		local function Paume(c, x)
			local n = Normal(x)
			return n and (c - n * PAUME_PRISE) or c
		end
		if cfg.prise == "beches" then
			local xD, xG = fwd * 0.6 + gauche * 0.6 - haut * 0.2, fwd * 0.6 - gauche * 0.6 - haut * 0.2
			if Bras(ply, sq.R, Paume(cD, xD), -up * 0.8 - B.L * 0.6 - B.F * 0.2, xD, -gauche) then Doigts(ply, sq.R, PLIS_POIGNEE) end
			if Bras(ply, sq.L, Paume(cG, xG), -up * 0.8 + B.L * 0.6 - B.F * 0.2, xG, gauche) then Doigts(ply, sq.L, PLIS_POIGNEE) end
		else
			local xD, xG = fwd * 0.7 + gauche * 0.4 - haut * 0.3, fwd - gauche * 0.15
			if Bras(ply, sq.R, Paume(cD, xD), -up * 0.7 - B.L - B.F * 0.3, xD, -gauche) then Doigts(ply, sq.R, PLIS_POIGNEE) end
			if Bras(ply, sq.L, Paume(cG, xG), -up * 0.7 + B.L - B.F * 0.3, xG, haut) then Doigts(ply, sq.L, PLIS_DESSUS) end
		end
		return
	end

	-- 1) le tireur se deplace autour de l'affut pour rester derriere l'arme (son choix du 08/10 : pieds fixes = poignees
	-- hors de portee au-dela de ~30 degres), par PAS : pieds poses, puis un pas rapide quand ils sont trop loin de leur
	-- place. Les hanches font face aux poignees depuis la place des pieds.
	local mB = ply:GetBoneMatrix(sq.bassin)
	local B = Buste(ply, sq)
	if not (mB and B) then return end
	local origine = ply:GetPos()
	local piedsL = Pieds(ply, cfg, PlaceVoulue(cfg, math.deg(lacet)))
	local sol = Plancher(cfg, piedsL.x, piedsL.y)
	local nouveau = veh:LocalToWorld(Vector(piedsL.x, piedsL.y, sol))
	-- orientation lue sur les HANCHES (cuisse gauche - cuisse droite) : le buste peut deja etre tordu par la visee du joueur
	local mCG, mCD = ply:GetBoneMatrix(sq.L.cuisse), ply:GetBoneMatrix(sq.R.cuisse)
	if not (mCG and mCD) then return end
	local lH = mCG:GetTranslation() - mCD:GetTranslation()
	local face = Normal((lH - up * lH:Dot(up)):Cross(up))
	if not face then return end
	local versP = milieu - nouveau
	local hanches = Normal(versP - up * versP:Dot(up)) or fwdH
	local D = Matrix()
	D:SetTranslation(nouveau - origine)
	Appliquer(ply, sq.tous, Rotation(up, AngleAutour(face, hanches, up), nouveau) * D)

	-- 2) jambes droites, pieds joints : la ligne hanche -> cheville ramenee a la verticale (redresser la cuisse seule
	-- renvoyait le tibia en arriere, le genou etant un peu plie), puis chevilles recalees sur la place des pieds, a
	-- CHEVILLE au-dessus du plancher
	B = Buste(ply, sq)
	if not B then return end
	for _, cote in ipairs({ "L", "R" }) do
		local c = sq[cote]
		local mC, mP = ply:GetBoneMatrix(c.cuisse), ply:GetBoneMatrix(c.pied)
		if mC and mP then
			local hanche = mC:GetTranslation()
			local voulu = Normal(-up + (cote == "L" and -B.L or B.L) * 0.04)
			local R = voulu and Vers(mP:GetTranslation() - hanche, voulu, hanche, math.pi)
			if R then Appliquer(ply, c.sousCuisse, R) end
		end
	end
	local mPG, mPD = ply:GetBoneMatrix(sq.L.pied), ply:GetBoneMatrix(sq.R.pied)
	if mPG and mPD then
		local chevilles = (mPG:GetTranslation() + mPD:GetTranslation()) * 0.5
		local place = veh:LocalToWorld(Vector(piedsL.x, piedsL.y, sol + CHEVILLE))
		local T2 = Matrix()
		T2:SetTranslation(place - chevilles)
		Appliquer(ply, sq.tous, T2)
	end

	-- 3) torsion du dos jusqu'a faire face a l'arme (hanches + dos au plus HANCHES_MAX + DOS_MAX), mesuree sur le buste
	-- tel qu'il est : moitie en bas (Spine), moitie en haut (Spine2)
	B = Buste(ply, sq)
	local fB = B and Normal(B.F - up * B.F:Dot(up))
	if not fB then return end
	local psi = math.rad(cfg.psi or 0)
	local rel = lacet - psi
	rel = math_atan2(math_sin(rel), math_cos(rel))
	local voulu = psi + math_Clamp(rel, -(HANCHES_MAX + DOS_MAX), HANCHES_MAX + DOS_MAX)
	local reste = AngleAutour(fB, avant, up) + voulu
	for _, os in ipairs({ { sq.colonne0, sq.sousColonne }, { sq.colonne2, sq.sousColonne2 } }) do
		local m = ply:GetBoneMatrix(os[1])
		if m then Appliquer(ply, os[2], Rotation(up, reste * 0.5, m:GetTranslation())) end
	end

	-- 4) le dos ne se penche QUE si les poignees sont hors de portee confortable (80 % du bras), et seulement de ce qui
	-- manque, vers les poignees ; 60 % dans le bas du dos, 40 % dans le haut. (Viser une place fixe des epaules derriere
	-- l'arme pliait le tireur en deux : la MG est a hauteur de ceinture, vu le 08/10.)
	local mS, mG, mD = ply:GetBoneMatrix(sq.colonne0), ply:GetBoneMatrix(sq.L.bras), ply:GetBoneMatrix(sq.R.bras)
	local mAv = ply:GetBoneMatrix(sq.L.avbras)
	if mS and mG and mD and mAv then
		local c = mS:GetTranslation()
		local epaules = (mG:GetTranslation() + mD:GetTranslation()) * 0.5
		local bras = mG:GetTranslation():Distance(mAv:GetTranslation()) * 2
		-- ce qui manque a la main la plus loin de sa poignee (le milieu des poignees peut etre a portee alors que la
		-- poignee droite ne l'est pas : main droite a 3 u de la sienne, vu sur un vrai joueur le 08/10)
		local manque = math_max(mG:GetTranslation():Distance(cG), mD:GetTranslation():Distance(cD)) - bras * 0.8
		local r = (epaules - c):Length()
		local k = Normal((epaules - c):Cross(milieu - c))
		if manque > 0 and r > 1 and k then
			local a = math_min(math.asin(math_min(1, manque / r)), PENCHE_MAX)
			Appliquer(ply, sq.sousColonne, Rotation(k, a * 0.6, c))
			local m2 = ply:GetBoneMatrix(sq.colonne2)
			if m2 then Appliquer(ply, sq.sousColonne2, Rotation(k, a * 0.4, m2:GetTranslation())) end
		end
	end

	-- 5) la tete tourne (a l'horizontale seulement) vers la direction du canon
	B = Buste(ply, sq)
	if not B then return end
	local mN = ply:GetBoneMatrix(sq.cou)
	local fH = Normal(B.F - up * B.F:Dot(up))
	if mN and fH then
		local a = math_Clamp(AngleAutour(fH, fwdH, up), -TETE_MAX, TETE_MAX)
		Appliquer(ply, sq.sousCou, Rotation(up, a * 0.8, mN:GetTranslation()))
	end

	-- 6) bras : coudes vers le bas et l'exterieur, mains sur les poignees, doigts refermes
	-- main droite sur la poignee pistolet : doigts vers l'avant/gauche, dos de la main a droite
	if Bras(ply, sq.R, cD, -up * 0.7 - B.L - B.F * 0.3, fwd * 0.7 + gauche * 0.4 - haut * 0.3, -gauche) then Doigts(ply, sq.R, PLIS_POIGNEE) end
	-- main gauche sur le flanc gauche de la culasse : doigts vers l'avant, dos de la main a gauche (par-dessus,
	-- l'avant-bras passait devant le visage ; sur la crosse, le bras etait trop replie)
	if Bras(ply, sq.L, cG, -up * 0.7 + B.L - B.F * 0.3, fwd - haut * 0.2, gauche) then Doigts(ply, sq.L, PLIS_DESSUS) end
end

-- ---------------------------------------------------------------------------------------------------------------
-- Conducteur : mains sur le volant (le volant est fixe dans le modele). Volant releve sur le maillage le 08/10, repere
-- vehicule : centre, direction « haut » dans le plan du volant (vers 12 h), normale vers le conducteur, rayon de jante.
-- ---------------------------------------------------------------------------------------------------------------
T.Volants = {
	-- Dodge WC51 (13/10) : jante relevée sur le maillage (810 sommets, rayon 7,3), inclinée de 40°
	lbdh_dodge_wc51 = { centre = Vector(6.4, 12.06, 53.03), haut = Vector(0.764, 0, 0.646), normale = Vector(-0.646, 0, 0.764), rayon = 7.3 },
	-- Horch 901 (24/10, classe lbdh_horch_kfz12 gardée) : jante relevée sur le maillage (144 tris, rayon 7,1 à 8,4), inclinée de 25°
	lbdh_horch_kfz12 = { centre = Vector(12.16, 14.95, 46.41), haut = Vector(0.422, 0, 0.906), normale = Vector(-0.906, 0, 0.422), rayon = 8.0 },
	-- Willys CoD (15/10) : jante relevee sur le maillage de willys_cod.mdl (os steeringwheel, 520 sommets, rayon 6,5 a 8,1),
	-- inclinee de 30 degres ; meme volant sur les trois Willys CoD. Petit volant : poignet sur la jante (retrait 0,5), doigts
	-- surtout vers l'avant (pouce pose sur la jante), mains a 10 h 10 (72 degres) ; regle en jeu le 15/10
	lbdh_willys_cod_m1919 = { centre = Vector(-2.9, 14.66, 46.37), haut = Vector(0.498, 0, 0.867), normale = Vector(-0.867, 0, 0.498), rayon = 7.3, retrait = 0.5, avant = 0.75, mains = 72 },
	sim_fphys_jeep_uscod = { centre = Vector(-2.9, 14.66, 46.37), haut = Vector(0.498, 0, 0.867), normale = Vector(-0.867, 0, 0.498), rayon = 7.3, retrait = 0.5, avant = 0.75, mains = 72 },
	lbdh_willys_cod_medic = { centre = Vector(-2.9, 14.66, 46.37), haut = Vector(0.498, 0, 0.867), normale = Vector(-0.867, 0, 0.498), rayon = 7.3, retrait = 0.5, avant = 0.75, mains = 72 },
	lbdh_m15_cgmc = { centre = Vector(21.5, 16.5, 53.5), haut = Vector(0.664, 0, 0.747), normale = Vector(-0.747, 0, 0.664), rayon = 7.0 },
}
local MAINS_VOLANT = math.rad(60)   -- mains a 10 h et 2 h
local PAUME_RETRAIT = 3.2          -- poignet -> milieu de la paume (unites)
local PAUME_EPAISSEUR = 1.3        -- poignet en retrait de la jante, cote conducteur

-- Vehicule et volant si le joueur est au volant d'un vehicule connu.
local function Volant(ply)
	if not ply:InVehicle() then return nil end
	local pod = ply:GetVehicle()
	if not IsValid(pod) then return nil end
	local veh = pod:GetParent()
	if not IsValid(veh) or not veh.GetSpawn_List or not veh.GetDriverSeat then return nil end
	local v = T.Volants[veh:GetSpawn_List()]
	if not v or veh:GetDriverSeat() ~= pod then return nil end
	return veh, v
end

function T.PoserConducteur(ply, veh, v)
	local sq = Squelette(ply)
	if not sq then return end
	local B = Buste(ply, sq)
	if not B then return end
	local function Monde(d) return veh:LocalToWorld(d) - veh:GetPos() end
	local c = veh:LocalToWorld(v.centre)
	local haut, normale = Monde(v.haut), Monde(v.normale)
	-- volant anime (vehicules Panpito, 26/10) : le volant tourne de braquage degres au braquage maximal (pose vehicle_steer,
	-- autour de la normale tournee vers le conducteur) ; les mains suivent la jante
	if v.braquage and veh.sm_vSteer then
		local a = math.rad(-veh.sm_vSteer * v.braquage)      -- braquage positif = a droite = sens horaire vu du conducteur
		local n = Normal(normale)
		if n then haut = haut * math_cos(a) + n:Cross(haut) * math_sin(a) end
	end
	local lat = Normal(normale:Cross(haut)) or veh:GetRight() * -1   -- vers la gauche du conducteur
	-- reglages facultatifs par volant (Willys CoD, 15/10 : petit volant tres incline) : angle des mains depuis 12 h,
	-- retrait du poignet, part des doigts vers l'avant, rotation de la main autour de l'avant-bras (degres)
	local angleMains = v.mains and math.rad(v.mains) or MAINS_VOLANT
	local retrait = v.retrait or PAUME_RETRAIT
	local epaisseur = v.epaisseur or PAUME_EPAISSEUR
	local avant = v.avant or 0.35
	for _, cote in ipairs({ "L", "R" }) do
		local sgn = cote == "L" and 1 or -1
		local radial = haut * math_cos(angleMains) + lat * (sgn * math.sin(angleMains))
		-- prise reelle : dos de la main vers le conducteur, doigts qui passent par-dessus la jante vers l'exterieur, paume
		-- contre la jante, pouce vers l'interieur. L'os de la main est au POIGNET : il se place en retrait de la jante
		-- (vers le centre de PAUME_RETRAIT) et cote conducteur (PAUME_EPAISSEUR), pour que la paume tombe sur la jante.
		local doigts = Normal(radial * (1 - avant) - normale * avant) or radial
		local cible = c + radial * v.rayon - doigts * retrait + normale * epaisseur
		local dos = normale
		if v.tourne then
			-- rotation du dos de la main autour de la direction des doigts (sgn : meme sens visuel pour les deux mains)
			local a = math.rad(v.tourne) * sgn
			local perp = doigts:Cross(dos)
			dos = Normal(dos * math_cos(a) + perp * math.sin(a)) or dos
		end
		if Bras(ply, sq[cote], cible, -veh:GetUp() * 0.6 + B.L * (sgn * 0.8) - B.F * 0.2, doigts, dos) then
			Doigts(ply, sq[cote], PLIS_POIGNEE)
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------
-- Passagers assis (27/10, sa remarque : « les bras et les mains dans le vide », Opel Blitz, Willys...) : sit_rollercoaster
-- leve les bras vers la barre du manege et les angles de lbdh_vehicules_poses.lua ne les ramenaient pas partout. Les
-- mains sont posees a plat sur le dessus des cuisses, d'apres la place reelle des cuisses (quelle que soit la pose des
-- jambes), coudes le long du corps.
-- ---------------------------------------------------------------------------------------------------------------
local MAIN_CUISSE = 0.45   -- milieu de la paume a 45 % de la cuisse, de la hanche au genou (bras moins tendu)
local MAIN_DESSUS = 4.2    -- au-dessus de l'axe de la cuisse : rayon de la cuisse + demi-epaisseur de la main
local MAIN_DEHORS = 0.8    -- un peu vers l'exterieur de la cuisse

-- Vehicule si le joueur est passager (pas conducteur) d'un vehicule dont la place a une pose assise connue.
local function Passager(ply)
	if not ply:InVehicle() then return nil end
	local pod = ply:GetVehicle()
	if not IsValid(pod) then return nil end
	local veh = pod:GetParent()
	if not IsValid(veh) or not veh.GetSpawn_List then return nil end
	if veh.GetDriverSeat and veh:GetDriverSeat() == pod then return nil end
	local P = LBDH_PosesVehicules
	local cl = P and P.Classes and P.Classes[veh:GetSpawn_List()]
	if not cl or not cl[pod:GetNWInt("pPodIndex", -1)] then return nil end
	return veh
end

T.Inclines = T.Inclines or {}   -- classe -> { [pPodIndex] = degres } : buste incline vers l'arriere (siege du M45, 27/10)

function T.PoserPassager(ply, veh)
	local sq = Squelette(ply)
	if not sq or not sq.L.mollet or not sq.R.mollet then return end
	local B = Buste(ply, sq)
	if not B then return end
	local inc = T.Inclines[veh:GetSpawn_List()]
	inc = inc and inc[ply:GetVehicle():GetNWInt("pPodIndex", -1)]
	if inc then
		-- tout le buste bascule en arriere autour du bas du dos (rotation autour de la gauche du buste : -angle = vers
		-- l'arriere), la tete se redresse de 60 % pour regarder devant
		local m0, mc = ply:GetBoneMatrix(sq.colonne0), ply:GetBoneMatrix(sq.cou)
		if m0 and mc then
			local a = math.rad(inc)
			Appliquer(ply, sq.sousColonne, Rotation(B.L, -a, m0:GetTranslation()))
			mc = ply:GetBoneMatrix(sq.cou)
			if mc then Appliquer(ply, sq.sousCou, Rotation(B.L, a * 0.6, mc:GetTranslation())) end
			B = Buste(ply, sq) or B
		end
	end
	for _, cote in ipairs({ "L", "R" }) do
		local b = sq[cote]
		local mC, mM = ply:GetBoneMatrix(b.cuisse), ply:GetBoneMatrix(b.mollet)
		local hanche, genou = mC and mC:GetTranslation(), mM and mM:GetTranslation()
		local t = hanche and genou and Normal(genou - hanche)
		if t then
			local sgn = cote == "L" and 1 or -1
			local dessus = Normal(B.U - t * B.U:Dot(t)) or B.U
			local dehors = Normal(B.L * sgn - t * (B.L * sgn):Dot(t) - dessus * (B.L * sgn):Dot(dessus)) or B.L * sgn
			local paume = hanche + (genou - hanche) * MAIN_CUISSE + dessus * MAIN_DESSUS + dehors * MAIN_DEHORS
			-- 27/10 soir (sa capture : « mains mal faites et buggees ») : imposer des doigts le long de la cuisse cassait le
			-- poignet et depassait la torsion d'avant-bras permise (69 deg). Main dans l'axe de l'avant-bras, dos vers le
			-- haut, doigts a peine plies ; le poignet se place en retrait de la paume dans la direction epaule -> paume
			local mE = ply:GetBoneMatrix(b.bras)
			local axe = mE and Normal(paume - mE:GetTranslation()) or t
			if Bras(ply, b, paume - axe * PAUME_RETRAIT, -B.F * 0.6 + B.L * (sgn * 0.6) - B.U * 0.3, nil, nil, -dessus) then
				Doigts(ply, b, PLIS_REPOS, true)
			end
		end
	end
end

function T.Tourner(ply, veh, cfg)
	if not cfg.osYaw then return end
	local a = Pose(veh, cfg.poseYaw or "machinegun_yaw")
	if math_abs(a) < 0.01 then return end
	local sq = Squelette(ply)
	if not sq then return end
	Appliquer(ply, sq.tous, Rotation(veh:GetUp(), math.rad(a), veh:LocalToWorld(cfg.osYaw)))
end

local function Rappel(ply)
	local veh, cfg = Poste(ply)
	if veh and not cfg.rigide then
		-- poste fige a tour complet (04/11, anneaux .50 et affuts AA) : tout le corps tourne d'abord avec l'arme autour du
		-- pivot de lacet, puis les bras vont aux poignees comme d'habitude
		if cfg.tourne then T.Tourner(ply, veh, cfg) end
		T.Poser(ply, veh, cfg)
		return
	end
	-- poste rigide (canon, tourelle assise, servants montes sur l'affut) : le siege simfphys ne bouge pas, le corps entier
	-- tourne avec l'affut autour de son pivot (27/10 nuit, sa remarque : « en tireur sur le Flak 37 mon perso reste fige alors
	-- que le socle bouge ») ; mains sur les cuisses ensuite comme un passager
	if veh and cfg.rigide then T.Tourner(ply, veh, cfg) end
	local vv, vol = Volant(ply)
	if vv then
		T.PoserConducteur(ply, vv, vol)
		return
	end
	local vp = Passager(ply)
	if vp then T.PoserPassager(ply, vp) end
end
T.Rappel = Rappel

function T.Accrocher(ply)
	if ply.LBDH_TireurRappel then return end
	ply.LBDH_TireurRappel = ply:AddCallback("BuildBonePositions", function(p)
		local ok, err = pcall(T.Rappel, p)
		if not ok and not T.ErreurVue then
			T.ErreurVue = true
			ErrorNoHalt("[lbdh_vehicules_tireur] " .. tostring(err) .. "\n")
		end
	end)
end

-- Visee du joueur neutralisee au poste de tir : aim_yaw tordait le buste jusqu'a 90 degres vers la camera (vu sur un
-- vrai joueur le 08/10), avant notre pose. Juste avant le dessin, donc apres la mise a jour de l'animation.
local VISEE = { "aim_yaw", "aim_pitch", "head_yaw", "head_pitch" }
hook.Add("PrePlayerDraw", "lbdh_vehicules_tireur", function(ply)
	if not Poste(ply) then return end
	for _, n in ipairs(VISEE) do ply:SetPoseParameter(n, 0) end
	ply:InvalidateBoneCache()
end)

-- accroche le rappel aux joueurs qui entrent dans un vehicule (une verification par seconde)
timer.Create("lbdh_vehicules_tireur", 1, 0, function()
	for _, p in ipairs(player.GetAll()) do
		if p:InVehicle() then T.Accrocher(p) end
	end
end)

-- Au poste de tir, le corps de 1re personne de content_pr_lbdh (cl_first_person_body : ply.Body, pose assise au siege)
-- se dessinait en double devant la camera de visee (vu 26/10 sur la Kubelwagen MG et la Jeep) : coupe tant que le
-- joueur local est a un poste connu ; le vrai modele, lui, est pose par T.Poser.
hook.Add("ShouldDisableLegs", "lbdh_vehicules_tireur", function()
	local lp = LocalPlayer()
	if IsValid(lp) and Poste(lp) then return true end
end)

