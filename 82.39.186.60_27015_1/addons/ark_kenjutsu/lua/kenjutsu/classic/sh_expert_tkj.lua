-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert_tkj.lua
-- ═══════════════════════════════════════════════════════════════
--  ENCHAINEMENT AERIEN (ken_expert_tkj) — ce que les deux cotes partagent
-- ═══════════════════════════════════════════════════════════════
--
-- Le rythme de la figure et les gestes tailles a sa mesure.
--
-- Chaque duree du Rythme se divise par `tempo` (valeur du niveau) : a 1.4,
-- une passe dure 0,37 s. Les gestes, eux, sont des clips fixes, montes une
-- fois des deux cotes : ils sont cales sur la cadence de reference
-- TempoGestes, celle du reglage de depart. Un autre tempo regle au panneau
-- change les trajets tout de suite ; chaque geste se relance a chaque passe
-- et garde sa cadence.
--
-- Charge APRES sh_expert.lua (X.Clip, X.Sequences).

local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert

X.TKJ = X.TKJ or {}
local T = X.TKJ

-- Marques d'elan et d'impact (cl_expert_tkj.lua, F.Marque) : 1 = pcf v6 de la
-- Percee s'il est publie, sinon des effets complets ; 0 = toujours ces derniers.
-- Secours de session : jamais archive (OPTIMISATION §8 bis).
if CreateConVar then
    CreateConVar("ark_ken_tkj_effets", "1", FCVAR_REPLICATED,
        "Enchainement aerien : 1 marques aux materiaux livres, 0 effets de remplacement", 0, 1)
end

T.Rythme = {
    charge = .36,         -- le lanceur rejoint la cible
    elan = .24,           -- le lancer, jusqu'au premier point du zigzag
    passe = .52,          -- chaque passe du zigzag, coupe au bout
    sommet = .34,         -- recentrage au-dessus du point de depart
    reprise = .5,         -- au sol, avant de rendre la main
    bouclePlongee = .4,   -- un cycle du geste de plongee du lanceur
    boucleChute = .45,    -- un cycle de la chute de la victime
}
T.TempoGestes = 1.4

--- Une portion de sequence experte jouee en `duree` secondes.
local function Variante(nom, suffixe, duree, debut, fin)
    local m = X.Sequences[suffixe]
    debut = debut or 0
    fin = fin or (m[1] - 1)
    local images = fin - debut
    return X.Clip(nom, suffixe, { frame_start = debut, frame_end = fin, frames = images,
        fps = images / duree, duration = duree })
end

local R, t = T.Rythme, T.TempoGestes
-- Le lanceur : l'envol couvre la charge et le lancer, une esquive aerienne
-- par passe (droite, gauche...), puis le sommet et la plongee.
Variante("expert_tkj_envol", "attack_attack_up", (R.charge + R.elan) / t)
Variante("expert_tkj_passe_d", "dodge_dodge_air_combat_r_90", R.passe / t)
Variante("expert_tkj_passe_g", "dodge_dodge_air_combat_l_90", R.passe / t)
Variante("expert_tkj_sommet", "attack_attack_air_to_floor_01_start", R.sommet / t)
Variante("expert_tkj_plongee", "attack_attack_air_to_floor_01_loop", R.bouclePlongee / t)
-- La victime : le coup encaisse en l'air rejoue de 12 a 82 % de la sequence
-- a chaque passe, puis la bascule du sommet et la chute.
local air = X.Sequences.hit_hit_air_f[1] - 1
Variante("expert_tkj_victime_air", "hit_hit_air_f", R.passe / t, math.floor(air * .12 + .5), math.floor(air * .82 + .5))
Variante("expert_tkj_victime_sommet", "hit_hit_air_large_to_floor_start", R.sommet / t)
Variante("expert_tkj_victime_chute", "hit_hit_air_large_to_floor_loop", R.boucleChute / t)

-- Les gestes deviennent des actions « arkaia_ken_classic_action_<nom> ».
if K.RegisterTechniqueClips then K.RegisterTechniqueClips() end

