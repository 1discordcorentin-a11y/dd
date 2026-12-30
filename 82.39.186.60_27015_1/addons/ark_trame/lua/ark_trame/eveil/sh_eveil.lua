-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/eveil/sh_eveil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local E = ARK_MATATABI
E.EVEIL = E.EVEIL or {}
local V = E.EVEIL

V.DUREE = 25
V.RECHARGE = 90
V.BONUS_VITESSE = 0.15
V.BONUS_DEGATS = 0.15
-- aucune touche par defaut : le mode se lance depuis la barre de jutsus (sub-jutsu) ; un joueur peut en lier une
V.TOUCHE_DEFAUT = KEY_NONE
V.HAUT_RISE = 250
V.FONDU_ENTREE, V.FONDU_SORTIE = 0.35, 0.5
V.COULEUR = Color(70, 150, 255)

V.MDL_QUEUES = "models/slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_queues.mdl"
V.SEQ_QUEUES, V.DUREE_SEQ_QUEUES = "ondule", 4.0

V.SEQ_GARDE = "arkaia_matatabi_eveil_nut0"
V.GARDE_VITESSE_MAX = 25
V.GARDE_FONDU_ENTREE, V.GARDE_FONDU_SORTIE = 0.3, 0.2

V.SEQ_COURSE = "arkaia_matatabi_eveil_run1"
V.COURSE_VREF = 480
V.COURSE_CADENCE_MIN, V.COURSE_CADENCE_MAX = 0.45, 1.25
V.COURSE_ECART_LACET = 20   -- (plus lu depuis le 13/11/2026 : la course ne repart plus sur un changement de direction)
V.COURSE_FONDU = 0.15
-- POSTURES SANS A-COUPS (13/11/2026, « les deplacements ne sont pas fluides ») :
--   * hysteresis : on passe en course au-dessus de GARDE_VITESSE_MAX, on ne revient en garde que sous
--     GARDE_VITESSE_SORTIE (avant, un seul seuil : un pas lent basculait garde / course plusieurs fois par seconde) ;
--   * en l'air, la posture en cours tient POSTURE_AIR_MAX secondes (un saut la coupait, et le corps de remplacement
--     etait rendu puis repris, tete comprise) ;
--   * la course est orientee par le client, d'apres la vitesse qu'il voit (E.PROXY_LACET_VITESSE, cl_proxy_anim.lua),
--     au lieu d'etre renvoyee par le serveur a chaque ecart de 20 degres.
V.GARDE_VITESSE_SORTIE = 15
V.POSTURE_AIR_MAX = 1.0
E.PROXY_LACET_VITESSE = E.PROXY_LACET_VITESSE or {}
E.PROXY_LACET_VITESSE[V.SEQ_COURSE] = true

E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.PROXY_TENIR_FIN["arkaia_matatabi_eveil_awa00"] = 0.45

-- rendu du mode : manteau de chakra en particules (V.FX_MANTEAU) ; l'enveloppe maillee, sa trainee et la teinte du
-- corps restent dans le code mais sont coupees
V.ENV_ACTIVE = false
V.ENV_GONFLE = 1.05

V.ENV_MATERIAUX = {
    A = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_rim",
    B = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_fresnel",

    C = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_cube",
    E = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_plein",

    E2 = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_voile_add",
    V = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_voile_add",

    T = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_plein",
}

V.ENV_HALO = {}
V.ENV_CONTOUR = {
    E2 = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_contour",
    T = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env_contour",
}
V.ENV_GONFLE_CONTOUR = 1.14

V.ENV_CONTOUR_MODE = "perpendiculaire"
V.ENV_CONTOUR_EPAISSEUR = 2.2

V.ENV_CONTOUR_RAYONS = {
    { "finger", 0.7, true }, { "toe", 1.6, true }, { "foot", 2.2, true }, { "hand", 1.8, true }, { "head", 4.5, true },
    { "neck", 2.6, false }, { "clavicle", 3.2, false }, { "upperarm", 2.4, false }, { "forearm", 2.0, false },
    { "thigh", 3.6, false }, { "calf", 2.6, false }, { "spine", 7.0, false }, { "pelvis", 7.0, false },
}
V.ENV_CONTOUR_RAYON_DEFAUT = 3.0

V.TEINTE = Color(140, 185, 255)
V.ENV_VOILE_ACTIF = true
V.ENV_VOILE_MODE = "perpendiculaire"
V.ENV_VOILE_EPAISSEUR = 1.0
V.ENV_TRAINEE = {}
V.TEINTE_ACTIVE = false
V.ENV_TRAINEE_VITESSE = 140
V.FX_TRAINEE = "arkaia_matatabi_eveil_trainee"
game.AddParticles("particles/arkaia_matatabi_eveil_trainee.pcf")
PrecacheParticleSystem(V.FX_TRAINEE)
V.ENV_VARIANTE = V.ENV_VARIANTE or "E2"
V.NW_ENV_VAR = "ArkMatatabi_EnvVar"
function V.EnvVariante(ply)
    local v = IsValid(ply) and ply:GetNW2String(V.NW_ENV_VAR, "") or ""
    if V.ENV_MATERIAUX[v] then return v end
    return V.ENV_VARIANTE
end

V.CV_ENVELOPPE = CreateConVar("ark_matatabi_eveil_enveloppe", "0", { FCVAR_REPLICATED },
    "Enveloppe du mode eveil partiel : 0 = v5k, 1 = A fidele, 2 = B lueur, 3 = C flammeches, 4 = Naruto 1:1", 0, 4)
function V.Enveloppe6()
    local cv = V.CV_ENVELOPPE
    if not cv then return 0 end
    return math.Clamp(cv:GetInt(), 0, 4)
end

V.MDL_NARUTO = "models/slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_naruto_coque.mdl"

V.NARUTO_ALPHA = { face = 0.2, dos = 0.5 }
local M6 = "slayn/arkaia/arkaia_matatabi/eveil/arkaia_matatabi_eveil_env6_"

V.ENV6_COQUES = { { ep = 1.3, mat = M6 .. "c1" }, { ep = 2.6, mat = M6 .. "c2" }, { ep = 4.8, mat = M6 .. "c3" } }
V.ENV6_VOILE_EP = 1.7
V.ENV6 = {
    [1] = { voile = M6 .. "voile10" },
    [2] = { voile = M6 .. "voile20", halo = { couleur = Color(0, 66, 128), flou = 8, passes = 2 } },
    [3] = { voile = M6 .. "voile10", flammeches = true },
}
V.FX_FLAMMECHES = "arkaia_matatabi_eveil_env_flammeches"
game.AddParticles("particles/arkaia_matatabi_eveil_env_flammeches.pcf")
PrecacheParticleSystem(V.FX_FLAMMECHES)

V.ACTIVATION_COLONNE = false
V.ACTIVATION_POSTFX = false
V.NW_FIN = "ArkMatatabi_EveilFin"
V.NW_DEBUT = "ArkMatatabi_EveilDebut"
V.NW_PORTEUR = "ArkMatatabi_Porteur"
V.NW_CHARGE = "IsChargingChakra"
V.NW_CHARGE_TEST = "ArkMatatabi_ChargeTest"

function V.Actif(ply)
    return IsValid(ply) and ply:GetNW2Float(V.NW_FIN, 0) > CurTime()
end

function V.EstPorteur(ply)
    return IsValid(ply) and ply:GetNW2Bool(V.NW_PORTEUR, false)
end

function V.EnRecharge(ply)
    return IsValid(ply) and (ply:GetNWBool(V.NW_CHARGE, false) or ply:GetNW2Bool(V.NW_CHARGE_TEST, false))
end

V.CHAINES = {

    neutre = { "PL_ANM_ATK09", "PL_ANM_ATK10", "PL_ANM_ATK09", "PL_ANM_ATK10" },
}

local IMPACT = "arkaia_matatabi_griffe_impact"

V.FX_HIT_D, V.FX_HIT_G = "arkaia_matatabi_eveil_hit_d", "arkaia_matatabi_eveil_hit_g"
game.AddParticles("particles/arkaia_matatabi_eveil_hit.pcf")
PrecacheParticleSystem(V.FX_HIT_D)
PrecacheParticleSystem(V.FX_HIT_G)
local COLONNE = "arkaia_matatabi_souris_chakra"
V.FX_IMPACT, V.FX_COLONNE = IMPACT, COLONNE

E.Definir("eveil_m1", {
    nom = "Mode éveil : combo",
    sans_arme = true,
    fin_arme = true,
    dossier_sons = "eveil",
    systemes = { IMPACT, "arkaia_matatabi_eveil_hit_d", "arkaia_matatabi_eveil_hit_g" },
    sons = { "s_hit_s.wav" },
    modeles = { "models/slayn/arkaia/arkaia_matatabi/anims/arkaia_matatabi_eveil.mdl" },
    duree_max = 30,
    niveaux = { [1] = { chakra = 0, recharge = 0 } },
    Lancer = function(c) if E.EveilM1Lancer then E.EveilM1Lancer(c) else c:Fin("serveur") end end,
    Action = function(c, quoi) if E.EveilM1Action then E.EveilM1Action(c, quoi) end end,
    Nettoyer = function(c) c.vitesse = nil end,
})

E.Definir("eveil_activation", {
    nom = "Mode éveil : activation",
    sans_arme = true,
    dossier_sons = "eveil",
    systemes = { COLONNE },
    sons = { "s_goheki_m700.wav", "s_chakura_use_m700.wav", "s_goukakyu_m700.wav", "s_feule_eveil.wav" },
    gel = true,
    ignore_cc = false,
    duree_max = 4,
    niveaux = { [1] = { chakra = 0, recharge = 0 } },
    Lancer = function(c) if E.EveilActivationLancer then E.EveilActivationLancer(c) else c:Fin("serveur") end end,
})

-- manteau de chakra du mode partiel : meme construction que la lueur arkaia_aura_demon_2 (particles/arkaia_demon_2.pcf), en bleu
V.FX_MANTEAU = "arkaia_matatabi_manteau"
-- recharge de chakra du porteur : l'aura commune assombrie, posee par le serveur (ark_combat, sv_mode_combat.lua)
V.FX_RECHARGE = "arkaia_matatabi_recharge"
game.AddParticles("particles/arkaia_matatabi_manteau.pcf")
game.AddParticles("particles/arkaia_matatabi_recharge.pcf")
if CLIENT then
    local function PrecacherManteau() PrecacheParticleSystem(V.FX_MANTEAU) PrecacheParticleSystem(V.FX_RECHARGE) end
    hook.Add("InitPostEntity", "ArkTrame_Manteau", PrecacherManteau)
    if IsValid(LocalPlayer()) then PrecacherManteau() end
end

V.FX_CORPS = "arkaia_matatabi_eveil_corps"
V.FX_AURA = "arkaia_matatabi_eveil_aura"
V.SON_AURA = "s_charge_lp.wav"
game.AddParticles("particles/arkaia_matatabi_eveil.pcf")
PrecacheParticleSystem(V.FX_CORPS)
PrecacheParticleSystem(V.FX_AURA)

V.AURA_VARIANTE = V.AURA_VARIANTE or "A"
V.NW_AURA_VAR = "ArkMatatabi_AuraVar"
game.AddParticles("particles/arkaia_matatabi_aura.pcf")
PrecacheParticleSystem("arkaia_matatabi_aura_a")
PrecacheParticleSystem("arkaia_matatabi_aura_b")
function V.AuraVariante(ply)
    local v = IsValid(ply) and ply:GetNW2String(V.NW_AURA_VAR, "") or ""
    if v == "A" or v == "B" then return v end
    return V.AURA_VARIANTE
end
function V.AuraSysteme(ply)
    return V.AuraVariante(ply) == "B" and "arkaia_matatabi_aura_b" or "arkaia_matatabi_aura_a"
end

if SERVER then
    util.PrecacheModel(V.MDL_QUEUES)
    util.PrecacheModel(V.MDL_NARUTO)
end

