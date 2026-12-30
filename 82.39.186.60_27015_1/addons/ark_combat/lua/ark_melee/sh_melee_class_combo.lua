-- oink.industries
-- lua source: addons/ark_combat/lua/ark_melee/sh_melee_class_combo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_MELEE_AUTO = ARK_MELEE_AUTO or {}

ARK_MELEE_AUTO.UNITS_PER_M = 40

local M = ARK_MELEE_AUTO.UNITS_PER_M

ARK_MELEE_AUTO.HALF_W = M
ARK_MELEE_AUTO.DEPTH = M * 2 + 24

ARK_MELEE_AUTO.BACK_EXTEND = 52

ARK_MELEE_AUTO.ORIGIN_FWD = math.floor(M * 0.45)

function ARK_MELEE_AUTO.GetOBB(ply)
	if not IsValid(ply) then return end

	-- poings du nouveau combat (ark_toshi, 21/11/2026) : pendant le geste, la zone suit le CORPS, qui suit la camera a
	-- vitesse bornee (Ark_Toshi.LacetPoings, reglage ROTATION_COUP) ; hors coup, ou sans ark_toshi : la visee, comme avant
	local lacet = Ark_Toshi and Ark_Toshi.LacetPoings and Ark_Toshi.LacetPoings(ply)
	local ang = Angle(0, lacet or ply:EyeAngles().y, 0)
	local fwd = ang:Forward()
	local origin = ply:GetPos() + Vector(0, 0, 40) + fwd * ARK_MELEE_AUTO.ORIGIN_FWD
	local lmins = Vector(-ARK_MELEE_AUTO.BACK_EXTEND, -ARK_MELEE_AUTO.HALF_W, -28)
	local lmaxs = Vector(ARK_MELEE_AUTO.DEPTH, ARK_MELEE_AUTO.HALF_W, 80)
	return origin, ang, lmins, lmaxs
end

function ARK_MELEE_AUTO.PointInside(ply, worldPos)
	local o, a, mn, mx = ARK_MELEE_AUTO.GetOBB(ply)
	if not o then return false end
	local lp = select(1, WorldToLocal(worldPos, angle_zero, o, a))
	return lp.x >= mn.x and lp.x <= mx.x and lp.y >= mn.y and lp.y <= mx.y and lp.z >= mn.z and lp.z <= mx.z
end

-- Ligne de vue des coups a mains nues (18/12/2026) : la boite et la sphere de frappe prenaient aussi un joueur derriere
-- une porte fermee ou un mur fin. Un mur, une porte ou un objet solide entre le frappeur et le centre de la cible arrete
-- le coup ; un joueur entre les deux ne l'arrete pas (MASK_SOLID_BRUSHONLY), ni la cible elle-meme (boss, invocation).
-- Depuis le centre du corps d'abord, a la hauteur de la zone de frappe ; puis depuis les yeux, pour qu'un coup donne
-- par-dessus un muret ou une caisse parte comme avant. Un depart dans le solide (frappeur coince) laisse passer, comme
-- avant. Seul le serveur choisit les cibles (sv_melee.lua) ; util.TraceLine existe aussi chez le client.
local LDV = { filter = {} }
function ARK_MELEE_AUTO.LigneDeVue(attacker, e)
	LDV.mask = MASK_SOLID_BRUSHONLY
	LDV.filter[1], LDV.filter[2] = attacker, e
	LDV.start, LDV.endpos = attacker:WorldSpaceCenter(), e:WorldSpaceCenter()
	local tr = util.TraceLine(LDV)
	if not tr.Hit or tr.StartSolid then return true end
	LDV.start = attacker:EyePos()
	return not util.TraceLine(LDV).Hit
end

function ARK_MELEE_AUTO.GetTargetsInSquare(attacker)
	local t = {}
	if not IsValid(attacker) then return t end
	local o, a = ARK_MELEE_AUTO.GetOBB(attacker)
	if not o then return t end
	local rad = ARK_MELEE_AUTO.DEPTH + ARK_MELEE_AUTO.BACK_EXTEND + ARK_MELEE_AUTO.HALF_W + 56
	-- Joueurs ET entites frappables (boss, invocations) : les combos de classe
	-- ne voyaient que les joueurs, donc aucun M1/M2 ne touchait un boss.
	for _, e in ipairs(ents.FindInSphere(o, rad)) do
		if IsValid(e) and e ~= attacker and (e:IsPlayer() or e.ArkDamageableSummon and not (e.ArkEpargneMaitre and e:GetOwner() == attacker))
			and (not e.Alive or e:Alive()) then
			local p = e:WorldSpaceCenter()
			if ARK_MELEE_AUTO.PointInside(attacker, p) and ARK_MELEE_AUTO.LigneDeVue(attacker, e) then
				t[#t + 1] = e
			end
		end
	end
	return t
end

function ARK_MELEE_AUTO.GetTargetsAround(attacker, radius)
	local t = {}
	if not IsValid(attacker) or not radius or radius <= 0 then return t end
	local pos = attacker:WorldSpaceCenter()
	for _, e in ipairs(ents.FindInSphere(pos, radius)) do
		if IsValid(e) and e ~= attacker and (e:IsPlayer() or e.ArkDamageableSummon and not (e.ArkEpargneMaitre and e:GetOwner() == attacker))
			and (not e.Alive or e:Alive()) and ARK_MELEE_AUTO.LigneDeVue(attacker, e) then
			t[#t + 1] = e
		end
	end
	return t
end

ARK_MELEE_CLASS_COMBO = ARK_MELEE_CLASS_COMBO or {}

ARK_MELEE_CLASS_COMBO.combattant = {
	{ anim = "arkaia_auto_attack_combattant1", dmgAt = { 0.17 }, nextAt = 0.30 },
	{ anim = "arkaia_auto_attack_combattant2", dmgAt = { 0.17, 0.50 }, nextAt = 0.65 },
	{ anim = "arkaia_auto_attack_combattant3", dmgAt = { 0.17 }, nextAt = 0.30 },
	{ anim = "arkaia_auto_attack_combattant4", dmgAt = { 0.17 }, nextAt = 0.50 },
	{ anim = "arkaia_auto_attack_combattant5", dmgAt = { 0.15 }, nextAt = 0.35 },
	{
		anim = "arkaia_auto_attack_combattant6",
		dmgAt = { 0.17, 0.39, 0.48, 0.62 },
		nextAt = nil,
		animCap = 1.80,
	},
}

ARK_MELEE_CLASS_COMBO.medecin = {
	{ anim = "arkaia_auto_attack_medecin1", dmgAt = { 0.14 }, nextAt = 0.30 },
	{ anim = "arkaia_auto_attack_medecin2", dmgAt = { 0.22 }, nextAt = 0.50 },
	{ anim = "arkaia_auto_attack_medecin3", dmgAt = { 0.13, 0.35 }, nextAt = 0.75 },
	{ anim = "arkaia_auto_attack_medecin4", dmgAt = { 0.15 }, nextAt = 0.50 },
	{ anim = "arkaia_auto_attack_medecin5", dmgAt = { 0.23 }, nextAt = 0.36 },
	{ anim = "arkaia_auto_attack_medecin6", dmgAt = { 0.26 }, nextAt = 0.60 },
	{
		anim = "arkaia_auto_attack_medecin7",
		dmgAt = { 0.10, 0.40 },
		dmgPush = { false, true },
		nextAt = nil,
		animCap = 2.60,
	},
}

ARK_MELEE_CLASS_COMBO.eclaireur = {
	{ anim = "arkaia_auto_attack_mirage1", dmgAt = { 0.08 }, nextAt = 0.30 },
	{ anim = "arkaia_auto_attack_mirage2", dmgAt = { 0.17 }, nextAt = 0.45 },
	{ anim = "arkaia_auto_attack_mirage3", dmgAt = { 0.20 }, nextAt = 0.50 },
	{ anim = "arkaia_auto_attack_mirage4", dmgAt = { 0.17 }, nextAt = 0.45 },
	{
		anim = "arkaia_auto_attack_mirage5",
		dmgAt = { 0.40 },
		nextAt = nil,
		animCap = 2.00,
	},
}

ARK_MELEE_CLASS_COMBO.defenseur = {
	{ anim = "arkaia_m_attack_chakraknuckleb_cmb02", dmgAt = { 0.46 }, nextAt = 0.80 },
	{ anim = "arkaia_m_attack_chakraknucklea_cmb02", dmgAt = { 0.45, 0.97 }, nextAt = 1.60 },
	{
		anim = "arkaia_m_attack_chakraknuckleb_cmb01",
		dmgAt = { 0.70 },
		dmgPush = { true },
		dmgPushFlat = { true },
		nextAt = nil,
		animCap = 2.20,
	},
}

ARK_MELEE_CLASS_COMBO.maitre_chakra = {
	{ anim = "arkaia_m_attack_ssp_t_kunai_cmb_01", dmgAt = { 0.19 }, nextAt = 0.37 },
	{ anim = "arkaia_m_attack_ssp_t_kunai_cmb_02", dmgAt = { 0.27 }, nextAt = 0.50 },
	{ anim = "arkaia_m_attack_ssp_t_kunai_cmb_03", dmgAt = { 0.20 }, nextAt = 0.45 },
	{
		anim = "arkaia_m_attack_ssp_t_kunai_cmb_04",
		dmgAt = { 0.96 },
		hitZone = "sphere_self",
		maitreChakraHit4Impact = true,
		nextAt = 1.2,
	},
	{
		anim = "arkaia_m_attack_ssp_t_kunai_cmb_05",
		chakraAt = { 0.25 },
		chakraRegenPct = 0.10,
		chakraFxDur = 1.0,
		nextAt = nil,
		animCap = 2.10,
	},
}

-- ── LES ENCHAINEMENTS A MAINS NUES ─────────────────────────────────────────
--
--  Un enchainement par classe, comme il y a une garde par classe. Tables au
--  niveau du fichier : elles sont lues a chaque coup porte, pas construites.
--  Partagees (21/11/2026) : le serveur les joue (sv_melee.lua), le joueur local
--  les lit pour predire son coup aux poings du nouveau combat (ark_toshi).
ARK_MELEE_COMBOS = {
	medecin    = { "ark_m1_medecin_1", "ark_m1_medecin_2", "ark_m1_medecin_3",
	               "ark_m1_medecin_4", "ark_m1_medecin_5", "ark_m1_medecin_6",
	               "ark_m1_medecin_7" },
	defenseur  = { "ark_m1_defenseur_1", "ark_m1_defenseur_2", "ark_m1_defenseur_3",
	               "ark_m1_defenseur_4", "ark_m1_defenseur_5", "ark_m1_defenseur_6" },
	combattant = { "ark_m1_combattant_1", "ark_m1_combattant_2", "ark_m1_combattant_3",
	               "ark_m1_combattant_4", "ark_m1_combattant_5", "ark_m1_combattant_6" },
	eclaireur  = { "ark_m1_eclaireur_1", "ark_m1_eclaireur_2", "ark_m1_eclaireur_3",
	               "ark_m1_eclaireur_4", "ark_m1_eclaireur_5" },
}

-- Sans classe : les six coups historiques.
ARK_MELEE_COMBO_DEFAUT = {
	"ark_melee_left",
	"ark_melee_lowkick_up",
	"ark_melee_right",
	"ark_melee_hook_head",
	"ark_melee_uppercut_gloves",
	"ark_melee_elbow_90",
}

-- ── LE COMBO DU JUKEN PARFAIT (Hyuga) ──────────────────────────────────────
--
--  Un seul geste de huit coups (sv_melee.lua, ARK_Melee_RunJukenParfaitCombo) :
--  un clic le lance, un clic entre deux coups retient le suivant. Partage
--  (22/11/2026) : le serveur le joue, le joueur local le lit pour predire le
--  combo dans le nouveau combat (ark_toshi, cl_ark_toshi_poings.lua).
ARK_MELEE_JUKEN = {
	repos = "arkaia_hyuga_idle",
	geste = "arkaia_naruto_juk_attacks_combo7",
	-- heure de chaque coup dans le geste (s, a la vitesse 1)
	coups = { 0.56, 0.99, 1.35, 1.60, 1.95, 2.45, 3.01, 3.90 },
	-- fin du combo : la plus tardive de (geste + marge) et (dernier coup + queue)
	marge = 0.18,
	queue = 0.78,
	-- duree du geste quand le modele ne la donne pas (s)
	dureeDefaut = 4.6,
	-- delai avant le combo suivant : combo fini, combo coupe (aucun clic avant un coup)
	repriseFin = 0.06,
	repriseCoupe = 0.18,
}

