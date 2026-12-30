-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/cl_prechargement_liste.lua
-- Genere par natures_lab/outils/fs_lire.py : ne pas editer a la main.
-- Par technique V2 : matieres et modeles que le MOTEUR lisait encore sur le disque a son 1er lancer
-- (releve au banc : GMod lance avec -log_opened_files, 06/12), moins ceux de cl_prechauffe_liste.lua.
-- Charges seulement par le prechargement de connexion (N.Precharger, cl_prechauffe.lua).
-- pcf : systemes que la technique cree (releves au banc) : crees une fois, dessines derriere un plan de coupe,
-- puis detruits (au 1er lancer, la 1re creation et le 1er rendu coutaient 100 a 450 ms sans rien lire).
return {
    nv2_doton_firmament = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_doton_firmament_fx_aspi_entree", "arkaia_sh_floorjump", "arkaia_doton_firmament_fx_zk_hit__air_rasant", "arkaia_doton_firmament_fx_zk_hit__air_lames", "arkaia_doton_firmament_fx_end_tas", "arkaia_doton_firmament_fx_pre_poussiere"},
    },
    nv2_doton_garde = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_doton_garde_fx_anneaux_air_p20_c06", "arkaia_doton_garde_fx_anneaux_air_p00_c06", "arkaia_doton_garde_fx_anneaux_air_p20_c07", "arkaia_doton_zk_hit", "arkaia_doton_garde_fx_anneaux_air_p00_c07", "arkaia_doton_garde_fx_anneau_depart_c06", "arkaia_doton_garde_fx_anneaux_air_p20_c05"},
    },
    nv2_doton_hiden_prison = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_sh_floorjump"},
    },
    nv2_doton_machoires = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_doton_machoires_fx_mur_d", "arkaia_doton_machoires_fx_mur_g", "arkaia_doton_machoires_fx_p0_e2_cr", "arkaia_doton_machoires_fx_p0_e0_cr", "arkaia_doton_machoires_fx_m0g_0_sol", "arkaia_doton_machoires_fx_p0_ondes1", "arkaia_doton_machoires_fx_p1_e2_cr", "arkaia_doton_machoires_fx_m0g_1_sol", "arkaia_doton_machoires_fx_m0g_2_sol", "arkaia_doton_machoires_fx_p1_e3_cr", "arkaia_doton_machoires_fx_p0_ondes0", "arkaia_doton_machoires_fx_m0d_0_sol", "arkaia_doton_machoires_fx_m1d_1_sol", "arkaia_doton_machoires_fx_p0_e1_cr", "arkaia_doton_machoires_fx_p1_onde0", "arkaia_doton_machoires_fx_p1_e4_cr", "arkaia_doton_machoires_fx_p0_e3_cr", "arkaia_doton_machoires_fx_m1g_0_sol", "arkaia_doton_machoires_fx_m1g_1_sol", "arkaia_doton_machoires_fx_p0_onde0", "arkaia_doton_machoires_fx_p1_ondes1", "arkaia_doton_machoires_fx_p1_e1_cr", "arkaia_doton_machoires_fx_p0_onde1", "arkaia_doton_machoires_fx_p1_onde2", "arkaia_doton_machoires_fx_p0_ondes2", "arkaia_doton_machoires_fx_p1_e0_cr", "arkaia_doton_machoires_fx_m1d_2_sol", "arkaia_doton_machoires_fx_p0_e4_cr", "arkaia_doton_machoires_fx_p2_onde0", "arkaia_doton_machoires_fx_m2g_2_sol", "arkaia_doton_machoires_fx_m2d_0_sol", "arkaia_doton_machoires_fx_p1_ondes2", "arkaia_doton_machoires_fx_p1_onde1", "arkaia_doton_machoires_fx_m2g_1_sol", "arkaia_sh_floorjump", "arkaia_doton_machoires_fx_p2_ondes0", "arkaia_doton_machoires_fx_p0_onde2", "arkaia_doton_machoires_fx_m2d_2_sol", "arkaia_doton_machoires_fx_m2d_1_sol", "arkaia_doton_machoires_fx_m0d_2_sol", "arkaia_doton_machoires_fx_m1g_2_sol", "arkaia_doton_machoires_fx_m2g_0_sol", "arkaia_doton_machoires_fx_p2_e3_cr", "arkaia_doton_machoires_fx_p1_ondes0", "arkaia_doton_machoires_fx_p2_ondes1", "arkaia_doton_machoires_fx_p2_onde1", "arkaia_doton_machoires_fx_m1d_0_sol", "arkaia_doton_machoires_fx_p2_e4_cr", "arkaia_doton_machoires_fx_p2_onde2", "arkaia_doton_machoires_fx_p2_e0_cr", "arkaia_doton_machoires_fx_p2_ondes2", "arkaia_doton_machoires_fx_p2_e2_cr", "arkaia_doton_machoires_fx_p2_e1_cr", "arkaia_doton_machoires_fx_m0d_1_sol"},
    },
    nv2_doton_motte = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_doton_tombes_fx_pp_onde0", "arkaia_doton_tombes_fx_pp_onde_sol2", "arkaia_doton_tombes_fx_pp_fissure", "arkaia_doton_tombes_fx_pp_s_dalle0", "arkaia_doton_tombes_fx_pp_couronne", "arkaia_doton_tombes_fx_pp_s_eclat1", "arkaia_doton_tombes_fx_pp_trou", "arkaia_doton_tombes_fx_pp_onde_sol1", "arkaia_doton_tombes_fx_impact", "arkaia_doton_tombes_fx_pp_s_dalle1", "arkaia_doton_tombes_fx_touche", "arkaia_doton_tombes_fx_pp_s_dalle2", "arkaia_doton_tombes_fx_pp_onde3", "arkaia_doton_tombes_fx_vol", "arkaia_doton_tombes_fx_pp_s_dalle3", "arkaia_doton_tombes_fx_pp_onde1", "arkaia_doton_tombes_fx_pp_cratere", "arkaia_doton_tombes_fx_pp_s_eclat0", "arkaia_doton_tombes_fx_pp_s_dalle4", "arkaia_doton_tombes_fx_chute", "arkaia_doton_tombes_fx_pp_onde_sol0", "arkaia_doton_tombes_fx_pp_s_eclat4", "arkaia_doton_tombes_fx_pp_s_eclat2", "arkaia_doton_tombes_fx_pp_onde2", "arkaia_doton_tombes_fx_pp_s_eclat3"},
    },
    nv2_doton_pilon = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_doton_pilon_fx_c_dalles_a_g0", "arkaia_doton_pilon_fx_c_choc_g0", "arkaia_doton_pilon_fx_c_dalles_b_g0"},
    },
    nv2_futon_hiden_rasenshuriken = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_sh_floorjump"},
    },
    nv2_futon_point_rupture = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_sh_floorjump"},
    },
    nv2_futon_vide_total = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_sh_floorjump"},
    },
    nv2_katon_embrasement = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_ktzo_ns_katon_rang_s_final", "arkaia_ktzo_ns_katonrang_s_effect_final", "arkaia_ktzo_ns_katonrang_s_start_final"},
    },
    nv2_katon_endan = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_ktst_gkk_meche", "arkaia_ktst_gkk_imp_dragon", "arkaia_sh_floorjump", "arkaia_ktst_bal_boule"},
    },
    nv2_katon_fil_dragon = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_ktst_gkk_meche2", "arkaia_ktst_gkk_imp_dragon", "arkaia_sh_floorjump", "arkaia_mud_foot_2", "arkaia_ktst_gkk_front"},
    },
    nv2_katon_hiden_dragon = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_khhd_ns_katon_rang_s_plus__bigportal", "arkaia_khhd_vfx__gryfs__vfx__natures__katon__rang_s_plus__materials__m_decal_burn", "arkaia_khhd_ns_katon_rang_s_plus__trail", "arkaia_khhd_ns_katon_rang_s_plus__portal", "arkaia_khhd_ns_katon_rang_s_plus__floordamaged", "arkaia_khhd_ns_katon_rang_s_plus__dragonstart", "arkaia_khhd_ns_katon_rang_s_plus_", "arkaia_khhd_ns_katon_rang_s_plus__contour"},
    },
    nv2_katon_nuee_ardente = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_ktst_hss_nuage", "arkaia_ktst_hss_feu", "arkaia_mud_foot_2", "arkaia_sh_floorjump", "arkaia_ktst_hss_souffle", "arkaia_ktst_hss_boule"},
    },
    nv2_raiton_eclair = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_raiton_eclair_fx_sol", "arkaia_raiton_eclair_fx_impact", "arkaia_raiton_eclair_fx_flash", "arkaia_raiton_eclair_fx_decharge", "arkaia_raiton_eclair_fx_nuage_eclair", "arkaia_raiton_eclair_fx_impact_fort", "arkaia_raiton_eclair_fx_colonne_forte", "arkaia_raiton_eclair_fx_colonne", "arkaia_raiton_eclair_fx_colonne_fine", "arkaia_raiton_eclair_fx_colonne_ruban", "arkaia_raiton_eclair_fx_colonne_zz", "arkaia_raiton_eclair_fx_ombre", "arkaia_raiton_eclair_fx_orage"},
    },
    nv2_raiton_filet = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_mud_foot_2", "arkaia_raiton_filet_fx_corde_fin", "arkaia_raiton_filet_fx_corde", "arkaia_raiton_filet_fx_muzzle", "arkaia_raiton_filet_fx_lasso_fin", "arkaia_raiton_filet_fx_corde_courte", "arkaia_raiton_filet_fx_impact", "arkaia_raiton_filet_fx_lasso"},
    },
    nv2_raiton_kirin = {
        mat = {"slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_b", "slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_a"},
        mdl = {},
        pcf = {"arkaia_raiton_kirin7_orb_decharge", "arkaia_raiton_kirin7_orb_decharge_trait2", "arkaia_raiton_kirin7_are_eclair_arene", "arkaia_raiton_kirin7_orb_nuage_eclair", "arkaia_raiton_kirin7_orb_nuage", "arkaia_raiton_kirind28_braises", "arkaia_raiton_kirin7_a_eclairs_corps_g0", "arkaia_storm_raikage_impact_eclairs_sol", "arkaia_storm_raikage_impact_a_gerbe_g7", "arkaia_storm_raikage_impact_a_gerbe_g10", "arkaia_storm_raikage_impact_a_gerbe_g1", "arkaia_storm_raikage_impact_a_gerbe_g0", "arkaia_storm_raikage_impact_a_gerbe_g3", "arkaia_raiton_kirin7_orb_orage", "arkaia_raiton_kirin7_orb_ombre", "arkaia_storm_raikage_impact_a_gerbe_g9", "arkaia_storm_raikage_impact_a_gerbe_g2", "arkaia_storm_raikage_impact_a_gerbe_g8", "arkaia_storm_raikage_impact_a_gerbe_g11", "arkaia_sh_floorjump", "arkaia_storm_raikage_impact_gerbe", "arkaia_raiton_kirind28_choc", "arkaia_raiton_kirin7_impact", "arkaia_raiton_kirin7_orb_flash", "arkaia_raiton_kirin7v_scene", "arkaia_mud_foot_2"},
    },
    nv2_raiton_outil = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_raiton_outil_fx_impact", "arkaia_raiton_outil_fx_gerbe"},
    },
    nv2_raiton_tonnerre = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_storm_hagoromo_tonnerre_touche", "arkaia_sh_floorjump", "arkaia_storm_hagoromo_tonnerre_effet", "arkaia_mud_foot_2"},
    },
    nv2_suiton_bruine = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_storm_suiton_bruine_goutte", "arkaia_storm_suiton_bruine_touche", "arkaia_storm_suiton_bruine_sortie", "arkaia_storm_suiton_bruine_goutte_fx", "arkaia_storm_suiton_bruine_bulle_fx"},
    },
    nv2_suiton_hiden_dragon = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_shda_ns_water_jet_impact_large", "arkaia_rope_head", "arkaia_sh_floorjump", "arkaia_shda_ns_suiton_rang_s_plus_", "arkaia_shda_ns_suiton_rang_s_plus__trail", "arkaia_shda_ns_suiton_rang_s_plus__explosion", "arkaia_shda_ns_suiton_floor_s_plus_", "arkaia_shda_ns_suiton_rang_s_plus__start"},
    },
    nv2_suiton_megido = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_ermite_katsuyu_onde", "arkaia_kuchi_katsuyu_geante_k_acide_corps", "arkaia_kuchi_aoda_geant_s_poussiere", "arkaia_kuchi_katsuyu_geante_k_acide_impact", "arkaia_kuchi_katsuyu_geante_explosion", "arkaia_ermite_katsuyu_doton", "arkaia_kuchi_aoda_geant_s_morsure", "arkaia_ermite_aoda_doton_queue", "arkaia_kuchi_katsuyu_geante_k_acide_goutte", "arkaia_kuchi_aoda_geant_c_impact_sol", "arkaia_kuchi_katsuyu_geante_k_acide_flaque", "arkaia_ermite_katsuyu_doton_petit", "arkaia_kuchi_aoda_geant_s_impact", "arkaia_kuchi_katsuyu_geante_k_poussiere_sol", "arkaia_kuchi_katsuyu_geante_k_acide_paquet", "arkaia_ermite_aoda_onde"},
    },
    nv2_suiton_miroir = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_mud_foot_2"},
    },
    nv2_suiton_prison = {
        mat = {},
        mdl = {},
        pcf = {"arkaia_storm_suiton_prison_eclat", "arkaia_storm_suiton_prison_forme", "arkaia_storm_suiton_prison_touche", "arkaia_storm_suiton_bruine_sol", "arkaia_storm_suiton_prison_pousse", "arkaia_storm_suiton_prison_pousse_fx", "arkaia_storm_suiton_prison_gouttes"},
    },
}

