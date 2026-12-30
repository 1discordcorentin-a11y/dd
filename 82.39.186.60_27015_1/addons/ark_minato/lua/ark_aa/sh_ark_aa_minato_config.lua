-- oink.industries
-- lua source: addons/ark_minato/lua/ark_aa/sh_ark_aa_minato_config.lua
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

ARK_AA = ARK_AA or {}
local C = ARK_AA.Config

ARK_AA.MODELE_MINATO = "models/slayn/arkaia/arkaia_hirai/anims/arkaia_hirai_minato_m1.mdl"
if not table.HasValue(C.MODELES_ANIM, ARK_AA.MODELE_MINATO) then
    table.insert(C.MODELES_ANIM, 1, ARK_AA.MODELE_MINATO)
end

ARK_AA.MODELE_MINATO_POSES = "models/slayn/arkaia/arkaia_hirai/anims/arkaia_hirai_minato_poses.mdl"
if not table.HasValue(C.MODELES_ANIM, ARK_AA.MODELE_MINATO_POSES) then
    table.insert(C.MODELES_ANIM, 2, ARK_AA.MODELE_MINATO_POSES)
end

ARK_AA.DureeSeqMinato = {
    ["arkaia_hirai_minato_m1_2fou_cmb00"] = 0.9333, ["arkaia_hirai_minato_m1_2fou_cmb01"] = 1.3667, ["arkaia_hirai_minato_m1_2fou_cmb02"] = 1.2333,
    ["arkaia_hirai_minato_m1_2fou_cmb03"] = 1.4000, ["arkaia_hirai_minato_m1_2fou_cmb04"] = 1.9667, ["arkaia_hirai_minato_m1_2fou_cmb05"] = 1.1000,
    ["arkaia_hirai_minato_m1_2fou_cmb12"] = 1.5333, ["arkaia_hirai_minato_m1_2fou_cmb06"] = 2.0667, ["arkaia_hirai_minato_m1_2fou_cmb07"] = 1.2333,
    ["arkaia_hirai_minato_m1_2fou_cmb08"] = 1.7667, ["arkaia_hirai_minato_m1_2fou_cmb09"] = 1.9333, ["arkaia_hirai_minato_m1_2fou_cmb09_n"] = 1.5667,
    ["arkaia_hirai_minato_m1_2fou_cmb13"] = 1.2333, ["arkaia_hirai_minato_m1_2fou_cmb14"] = 1.3333, ["arkaia_hirai_minato_m1_2fou_cmb15"] = 0.9667,
    ["arkaia_hirai_minato_m1_2fou_cmb16"] = 1.5000, ["arkaia_hirai_minato_m1_2fou_cma00"] = 0.8667, ["arkaia_hirai_minato_m1_2fou_cma01"] = 1.1000,
    ["arkaia_hirai_minato_m1_2fou_cma02"] = 0.9667, ["arkaia_hirai_minato_m1_3mnt_cma03s"] = 0.4000, ["arkaia_hirai_minato_m1_3mnt_cma03l"] = 0.2333,
    ["arkaia_hirai_minato_m1_3mnt_cma03e"] = 0.9000,

    ["arkaia_hirai_minato_m1_2fou_cmb00d"] = 0.9333, ["arkaia_hirai_minato_m1_2fou_cmb01d"] = 1.3667, ["arkaia_hirai_minato_m1_2fou_cmb04d"] = 1.9667,
    ["arkaia_hirai_minato_m1_2fou_cmb05d"] = 1.1000, ["arkaia_hirai_minato_m1_2fou_cmb03d"] = 1.4000, ["arkaia_hirai_minato_m1_2fou_cmb12d"] = 1.5333,
}

C.MINATO_SENKO_CP1 = 1
C.MINATO_SENKO = {arkaia_minato_senko_depart = true, arkaia_minato_senko_arrivee = true}
local PCF_SENKO = "particles/arkaia_minato_senko.pcf"
if file.Exists(PCF_SENKO, "GAME") then
    game.AddParticles(PCF_SENKO)
    ARK_AA.PrecacheSysteme("arkaia_minato_senko_arrivee")
    ARK_AA.PrecacheSysteme("arkaia_minato_senko_depart")
    C.FX_PCF.MINATO_Depart = {pcf = PCF_SENKO, systeme = "arkaia_minato_senko_depart"}
    C.FX_PCF_DISPO["arkaia_minato_senko_depart"] = true
    C.FX_PCF.MINATO_Arrivee = {pcf = PCF_SENKO, systeme = "arkaia_minato_senko_arrivee"}
    C.FX_PCF_DISPO["arkaia_minato_senko_arrivee"] = true
else
    C.FX_PCF.MINATO_Arrivee = C.FX_PCF.ARK_Disparition_Final
    C.FX_PCF.MINATO_Depart = C.FX_PCF.ARK_Disparition_Final
end

ARK_MINATO = ARK_MINATO or {}
local A_ = "slayn/arkaia/"
ARK_MINATO.SONS_FRAPPE = ARK_MINATO.SONS_FRAPPE or {
    leger = { A_ .. "arkaia_taijutsu/hit_1.mp3", A_ .. "arkaia_taijutsu/hit_2.mp3", A_ .. "arkaia_taijutsu/hit_3.mp3",
              A_ .. "arkaia_taijutsu/hit1.wav", A_ .. "arkaia_taijutsu/hit2.wav", A_ .. "arkaia_taijutsu/tai_hit1.wav",
              A_ .. "arkaia_ab_battle/hitse_blow_1.wav" },
    moyen = { A_ .. "arkaia_taijutsu/hit_4.mp3", A_ .. "arkaia_taijutsu/hit_5.mp3", A_ .. "arkaia_taijutsu/hit3.wav",
              A_ .. "arkaia_taijutsu/hit4.wav", A_ .. "arkaia_taijutsu/tai_hit2.wav", A_ .. "arkaia_ab_battle/hitse_blow_2.wav",
              A_ .. "arkaia_ab_battle/hitse_impact_a.wav", A_ .. "arkaia_ab_battle/hitse_impact_b.wav", A_ .. "arkaia_battle/taijutsu2.wav" },
    lourd = { A_ .. "arkaia_taijutsu/hit_6.mp3", A_ .. "arkaia_taijutsu/hit5.wav", A_ .. "arkaia_taijutsu/hit6.wav",
              A_ .. "arkaia_taijutsu/tai_hit3.wav", A_ .. "arkaia_ab_battle/hitse_blow_3.wav", A_ .. "arkaia_ab_battle/hitse_blow_finish.wav",
              A_ .. "arkaia_ab_battle/hitse_impact_c.wav", A_ .. "arkaia_battle/taijutsuimpact2.wav", A_ .. "arkaia_combat/impact3.mp3",
              A_ .. "arkaia_combat/impact4.mp3" },
    chute = { A_ .. "arkaia_ab_battle/downse_blow.wav", A_ .. "arkaia_ab_battle/downse_heavy.wav",
              A_ .. "arkaia_ab_battle/hitse_itigeki_finish.wav" },
}

