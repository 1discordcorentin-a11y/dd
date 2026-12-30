-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/sh_proxy.lua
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

local E = ARK_MINATO

E.NET_ETAT    = "ArkMin_Etat"
E.NET_REPRISE = "ArkMin_Reprise"

E.PROXY_MODELE = "models/slayn/arkaia/arkaia_minato/anims/arkaia_minato_anims.mdl"
E.PROXY_FONDU_ENTREE = 0.12
E.PROXY_FONDU_SORTIE = 0.2

E.ANIMS_PROXY = {
    ["arkaia_minato_flyingraijin"] = { duree = 0.7179, boucle = false },
    ["arkaia_minato_flyingraijin_air"] = { duree = 0.5641, boucle = false },
    ["arkaia_minato_flyingraijinlv2_start"] = { duree = 0.9487, boucle = false },
    ["arkaia_minato_flyingraijinlv2_air_start"] = { duree = 0.7179, boucle = false },
    ["arkaia_minato_flyingraijinlv2_hit"] = { duree = 0.7000, boucle = false },
    ["arkaia_minato_flyingraijinlv2_end"] = { duree = 0.9667, boucle = false },
    ["arkaia_minato_flyingraijinlv2_lostend"] = { duree = 3.9333, boucle = false },
    ["arkaia_minato_flyingraijinlv2_air_lostend"] = { duree = 0.5000, boucle = false },
    ["arkaia_m_beaten_kunai"] = { duree = 0.4666, boucle = false },
    ["arkaia_m_beaten_stagger_belly"] = { duree = 2.0000, boucle = false },
    ["arkaia_m_beaten_aerial_stagger_belly"] = { duree = 2.0000, boucle = false },
    ["arkaia_m_beaten_downhit"] = { duree = 0.5000, boucle = false },
    ["arkaia_m_beaten_downtofloor"] = { duree = 1.0000, boucle = false },
    ["arkaia_m_beaten_aerial_large_front_conect_tofall"] = { duree = 0.6667, boucle = false },
    ["arkaia_m_beaten_blasted"] = { duree = 1.4889, boucle = false },
    ["arkaia_m_beaten_left"] = { duree = 0.9333, boucle = false },
    ["arkaia_m_beaten_right"] = { duree = 0.9000, boucle = false },
    ["arkaia_m_beaten_upfront_head"] = { duree = 0.7333, boucle = false },
    ["arkaia_m_attack_aerial_hand_punch"] = { duree = 0.8667, boucle = false },
    ["arkaia_m_throw_d61subweapon"] = { duree = 0.9000, boucle = false },
    ["arkaia_m_throw_aerial_d61subweapon"] = { duree = 0.9333, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_start"] = { duree = 1.6666, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_dashstart"] = { duree = 0.1667, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_attack"] = { duree = 2.3333, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_lostend"] = { duree = 3.3333, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_aerial_start"] = { duree = 1.6666, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_aerial_dashstart"] = { duree = 0.1667, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_aerial_attack"] = { duree = 2.3333, boucle = false },
    ["arkaia_m_ni_def_ninjutsu_d61nj1_aerial_lostend"] = { duree = 0.5000, boucle = false },
    ["arkaia_m_ni_sht_ninjutsu_dlcnj02_start"] = { duree = 1.1667, boucle = false },
    ["arkaia_m_ni_sht_ninjutsu_dlcnj02_loop"] = { duree = 1.0000, boucle = true },
    ["arkaia_m_ni_sht_ninjutsu_dlcnj02_end"] = { duree = 0.7333, boucle = false },
    ["arkaia_m_ni_sht_ninjutsu_aerial_dlcnj02_start"] = { duree = 1.1667, boucle = false },
    ["arkaia_m_ni_sht_ninjutsu_aerial_dlcnj02_end"] = { duree = 0.7333, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_rasensenkocbs_start"] = { duree = 2.4667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_rasensenkocbs_loop"] = { duree = 0.7000, boucle = true },
    ["arkaia_m_ni_atk_ninjutsu_rasensenkocbs_end"] = { duree = 1.1667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_rasensenkocbs_start"] = { duree = 2.4667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_rasensenkocbs_end"] = { duree = 0.5000, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_charge"] = { duree = 0.6000, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_finish"] = { duree = 1.8667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_handseal"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_lostend"] = { duree = 0.1667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_shadowclone_dash"] = { duree = 0.5333, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_aerial_d61nj3_start"] = { duree = 5.0000, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack01"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack02"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack03"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack04"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack05"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_attack06"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_charge"] = { duree = 0.6000, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_finish"] = { duree = 2.4333, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_handseal"] = { duree = 0.2667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_lostend"] = { duree = 0.1667, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_shadowclone_dash"] = { duree = 0.3333, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_shadowclone_teleport"] = { duree = 1.0000, boucle = false },
    ["arkaia_m_ni_atk_ninjutsu_d61nj3_start"] = { duree = 5.3333, boucle = false },
    ["arkaia_minato_esq_dsb0"] = { duree = 1.3000, boucle = false },
    ["arkaia_minato_esq_dsf0"] = { duree = 1.3000, boucle = false },
    ["arkaia_minato_esq_dsl0"] = { duree = 1.3000, boucle = false },
    ["arkaia_minato_esq_dsr0"] = { duree = 1.3000, boucle = false },
    ["arkaia_minato_csk_itmcg"] = { duree = 0.7667, boucle = false },
    ["arkaia_minato_csk_itmca"] = { duree = 0.9000, boucle = false },
    ["arkaia_minato_csk_itmcgd"] = { duree = 0.7667, boucle = false },
    ["arkaia_minato_csk_itmcad"] = { duree = 0.9000, boucle = false },
    ["arkaia_minato_cmb06"] = { duree = 2.9667, boucle = false },
    ["arkaia_minato_cmb06d"] = { duree = 1.6333, boucle = false },
    ["arkaia_minato_skl1_s1"] = { duree = 0.0333, boucle = false },
    ["arkaia_minato_skl1_l1"] = { duree = 0.4333, boucle = true },
    ["arkaia_minato_skl1_atk1"] = { duree = 1.9667, boucle = false },
    ["arkaia_minato_skl1_e1"] = { duree = 0.7000, boucle = false },
    ["arkaia_minato_skl1_n1"] = { duree = 1.4333, boucle = false },
    ["arkaia_minato_skl1_dmg1"] = { duree = 1.0333, boucle = false },
    ["arkaia_minato_skl1_dmg3"] = { duree = 1.6000, boucle = false },
    ["arkaia_minato_rengan_s2"] = { duree = 0.0667, boucle = false },
    ["arkaia_minato_rengan_l2"] = { duree = 0.4333, boucle = false },
    ["arkaia_minato_rengan_n2"] = { duree = 0.6667, boucle = false },
    ["arkaia_minato_rengan_atk2"] = { duree = 1.9667, boucle = false },
    ["arkaia_minato_rengan_dmg2"] = { duree = 1.0333, boucle = false },
    ["arkaia_minato_skl2_s"] = { duree = 0.7000, boucle = false },
    ["arkaia_minato_skl2_l"] = { duree = 0.7000, boucle = false },
    ["arkaia_minato_skl2_n"] = { duree = 0.9333, boucle = false },
    ["arkaia_minato_hola0"] = { duree = 1.1667, boucle = false },
    ["arkaia_minato_hola1"] = { duree = 3.1333, boucle = false },
    ["arkaia_minato_hold0"] = { duree = 3.1333, boucle = false },
    ["arkaia_minato_spl1_s"] = { duree = 1.8333, boucle = false },
    ["arkaia_minato_spl1_atk"] = { duree = 6.3000, boucle = false },
    ["arkaia_minato_spl1_atk_e"] = { duree = 0.9667, boucle = false },
    ["arkaia_minato_spl1_dmg"] = { duree = 6.3000, boucle = false },
}

E.KUNAI_MODELE = "models/slayn/arkaia/arkaia_minato/kunai/arkaia_minato_kunai.mdl"

E.ECHELLE_CORPS = 72 / (179.9 * 0.525)

if SERVER then
    util.AddNetworkString(E.NET_ETAT)
    util.AddNetworkString(E.NET_REPRISE)
    util.PrecacheModel(E.PROXY_MODELE)
    util.PrecacheModel(E.KUNAI_MODELE)
end

