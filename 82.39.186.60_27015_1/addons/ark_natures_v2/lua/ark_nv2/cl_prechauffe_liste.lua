-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/cl_prechauffe_liste.lua
-- Genere par natures_lab/outils/prechauffe_par_technique.py (passages du banc), complete le 05/12 par
-- prechauffe_completer.py (releve des matieres UTILISEES par technique) : ne pas editer a la main.
-- Par technique V2 : matieres (de la plus lourde a la plus legere) et modeles charges a son premier lancer.
return {
    nv2_doton_firmament = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/onde/onde_f1", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_firmament.mdl", "models/slayn/arkaia/arkaia_doton/firmament_fx/m_fx_ecrase_0.mdl", "models/slayn/arkaia/arkaia_doton/firmament_fx/m_fx_ecrase_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl"},
    },
    nv2_doton_garde = {
        mat = {"slayn/arkaia/arkaia_doton/rt/roche_rt", "slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl"},
    },
    nv2_doton_hiden_prison = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/rt/dome_lisse", "slayn/arkaia/arkaia_doton/onde/onde_f1", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/ark_mudras/lancers_zk.mdl", "models/ark_mudras/mudras_zk.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl"},
    },
    nv2_doton_machoires = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_machoires.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl"},
    },
    nv2_doton_motte = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_tombes.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_tombes_bloc.mdl"},
    },
    nv2_doton_pilon = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_poussiere_b", "slayn/arkaia/arkaia_doton/rt/rt_poussiere", "slayn/arkaia/arkaia_doton/rt/rt_fissures", "slayn/arkaia/arkaia_doton/rt/motte_rt", "slayn/arkaia/arkaia_doton/rt/rt_sol", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_pilon.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_motte.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_pilon.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl"},
    },
    nv2_futon_balles_vide = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_vent", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_voile", "slayn/arkaia/arkaia_futon/yu/fv_halo"},
        mdl = {"models/ark_mudras/lancers_zk.mdl"},
    },
    nv2_futon_hiden_rasenshuriken = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_st_etoile", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_sillon", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_st_rasen2", "slayn/arkaia/arkaia_futon/yu/yu_st_rasen", "slayn/arkaia/arkaia_futon/yu/yu_st_dome2", "slayn/arkaia/arkaia_futon/yu/yu_st_air", "slayn/arkaia/arkaia_futon/yu/yu_spirale_b", "slayn/arkaia/arkaia_futon/yu/yu_gaz", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_halo", "slayn/arkaia/arkaia_futon/yu/fv_voile"},
        mdl = {"models/slayn/arkaia/arkaia_futon/anims/arkaia_futon_rs.mdl"},
    },
    nv2_futon_javelot = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_fissure", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_vent", "slayn/arkaia/arkaia_futon/yu/yu_spirale", "slayn/arkaia/arkaia_futon/yu/yu_gaz", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_voile", "slayn/arkaia/arkaia_futon/yu/fv_halo"},
        mdl = {},
    },
    nv2_futon_levitation = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_voile", "slayn/arkaia/arkaia_futon/yu/fv_halo"},
        mdl = {},
    },
    nv2_futon_point_rupture = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_spirale_r", "slayn/arkaia/arkaia_futon/yu/yu_sillon", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_spirale", "slayn/arkaia/arkaia_futon/yu/fv_ondes", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_halo", "slayn/arkaia/arkaia_futon/yu/fv_voile"},
        mdl = {},
    },
    nv2_futon_vide_total = {
        mat = {"slayn/arkaia/arkaia_futon/yu/yu_reflet", "slayn/arkaia/arkaia_futon/yu/yu_lustre_n", "slayn/arkaia/arkaia_futon/yu/yu_lustre", "slayn/arkaia/arkaia_futon/yu/yu_spirale_r", "slayn/arkaia/arkaia_futon/yu/yu_brin", "slayn/arkaia/arkaia_futon/yu/yu_ruban", "slayn/arkaia/arkaia_futon/yu/yu_spirale", "slayn/arkaia/arkaia_futon/yu/fv_ondes", "slayn/arkaia/arkaia_futon/yu/yu_lueur", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_futon/yu/fv_halo", "slayn/arkaia/arkaia_futon/yu/fv_voile"},
        mdl = {},
    },
    -- 12/12 (Destruction supreme) : ajoute a la main d'apres le kit (il charge deja ses deux matieres au chargement du client)
    nv2_katon_destruction = {
        mat = {"slayn/arkaia/arkaia_katon_s/feu", "slayn/arkaia/arkaia_katon_s/lueur"},
        mdl = {},
    },
    nv2_katon_embrasement = {
        mat = {"ark_kt_zo/k3/s_final/fo009", "ark_kt_zo/k3/s_final/fo007", "ark_kt_zo/k3/s_final/fo006", "ark_kt_zo/k3/s_final/fo005", "ark_kt_zo/k3/s_final/fo004", "ark_kt_zo/k3/s_final/fo003", "ark_kt_zo/k3/s_final/fo002", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {},
    },
    nv2_katon_endan = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {},
    },
    nv2_katon_fil_dragon = {
        mat = {"slayn/arkaia/arkaia_katon/storm/fil/pointe_tourbillon", "slayn/arkaia/arkaia_katon/storm/fil/pointe_feu", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_katon/storm/fil/pointe_coeur", "slayn/arkaia/arkaia_katon/kt/kt_blanc"},
        mdl = {},
    },
    nv2_katon_hiden_dragon = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/ark_kh_hd/dragons/sk_wep_eff_d28dragon.mdl"},
    },
    nv2_katon_nuee_ardente = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {},
    },
    nv2_raiton_eclair = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/ark_nt/ark_nt_mudras.mdl"},
    },
    nv2_raiton_filet = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_filet.mdl"},
    },
    nv2_raiton_kirin = {
        mat = {"slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_bleu3", "slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_bleu2", "slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_bleu1", "slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_bleu0", "slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_raiton/kirin_ss/dragon_d28.mdl"},
    },
    nv2_raiton_outil = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {"models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_outil.mdl"},
    },
    nv2_raiton_tonnerre = {
        mat = {"slayn/arkaia/arkaia_doton/rt/rt_ombre"},
        mdl = {},
    },
    nv2_suiton_bruine = {
        mat = {"slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k24_pinceau_b", "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k24_pinceau_a", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_flaque", "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k16_ruban", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_ronds", "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k24_reflet3d", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k24_voile", "slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d_k24_halo"},
        mdl = {"models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl", "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl", "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_sphere.mdl"},
    },
    nv2_suiton_hiden_dragon = {
        mat = {"ark_sh_da/dragons/volutes_b", "ark_sh_da/dragons/volutes_a", "ark_sh_da/gouttes/goutte_pc8", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "ark_sh_da/dragons/voile", "ark_sh_da/dragons/halo"},
        mdl = {"models/ark_mudras/mudras_zk.mdl", "models/ark_sh_da/dragons/sk_wep_eff_d28dragon.mdl"},
    },
    nv2_suiton_megido = {
        mat = {"slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_pc8_pinceau_b", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_pc8_pinceau_a", "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_ecume_filets", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_reflet3d", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_pc8_voile", "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_pc8_halo"},
        mdl = {"models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl"},
    },
    nv2_suiton_miroir = {
        mat = {"slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_pc8_pinceau_b", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_pc8_pinceau_a", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_gerbe_net", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_couronne_net", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_couronne_halo", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_filets", "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_nuage", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_pc8_voile", "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_pc8_halo"},
        mdl = {},
    },
    nv2_suiton_prison = {
        mat = {"slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_pinceau_b", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_pinceau_a", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_flaque", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_ruban", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_ronds", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_reflet3d", "slayn/arkaia/arkaia_doton/rt/rt_ombre", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_voile", "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_halo"},
        mdl = {"models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl", "models/slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_sphere.mdl"},
    },
    -- 12/12 (Requins en orbite) : ajoute a la main d'apres le kit, a regenerer au prochain passage du banc
    nv2_suiton_requin = {
        mat = {"slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_anneau", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_flaque", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_corps", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_eau", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_ombre", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_ecume", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_fonce", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_goutte", "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_lisere"},
        mdl = {"models/slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_requin.mdl", "models/slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_impact.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl"},
    },
}

