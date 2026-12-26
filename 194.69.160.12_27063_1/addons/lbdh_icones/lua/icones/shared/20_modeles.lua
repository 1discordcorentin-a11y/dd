-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/shared/20_modeles.lua
--[[ Modèles connus d'avance, pour les entités qui ne donnent leur modèle qu'au serveur (SetModel dans init.lua, ou
     modèle pris dans leur config). Le premier modèle présent chez le joueur sert ; false = glyphe, même si un
     modèle est trouvé (entité dessinée autrement que son modèle).
     Seule la config (Modèles imposés) passe avant ; les modèles relevés sur la carte par le serveur viennent après. ]]--

Icones.ModelesConnus = {
    -- Relevés dans le init.lua des addons du serveur
    boitedemunlimule = { "models/hts/ww2ns/props/eng/eng_supply_crate_01.mdl" },
    radio_allemand = { "models/fallout3/vintageradio01.mdl" },
    radio_anglais = { "models/fallout3/vintageradio01.mdl" },
    radio_francaise = { "models/fallout3/vintageradio01.mdl" },
    fas2_ammo_bandages = { "models/items/boxmrounds.mdl" },
    fas2_ammo_hemostats = { "models/items/boxmrounds.mdl" },
    fas2_ammo_medical = { "models/items/boxmrounds.mdl" },
    fas2_ammo_quikclots = { "models/items/boxmrounds.mdl" },
    limkits_armory = { "models/props_c17/lockers001a.mdl" },
    npc_parachute = { "models/ger/equipment/flak_tower_ger_switchboard/flak_tower_ger_switchboard.mdl" },
    rcd_paper = { "models/dimitri/kobralost/paper.mdl" },
    rcd_printer = { "models/dimitri/kobralost/printer.mdl" },
    rcd_showcase = { "models/dimitri/kobralost/stand.mdl" },
    gmod_sent_vehicle_fphysics_gaspump = { "models/props_wasteland/gaspump001a.mdl" },
    gmod_sent_vehicle_fphysics_gaspump_diesel = { "models/props_wasteland/gaspump001a.mdl" },
    gmod_sent_vehicle_fphysics_gaspump_electric = { "models/props_wasteland/gaspump001a.mdl" },
    ww2_strategy_table = { "models/hourofvictory/basedeskmap1.mdl" },

    -- Modèles par défaut de la config de leur addon
    courrier_boite_us = { "models/props/cs_militia/mailbox01.mdl" },
    courrier_boite_all = { "models/codww2/auto/wlf_exterior_mailbox_01.mdl" },
    courrier_carnet = { "models/props/cs_havana/bookcase_small.mdl" },
    ent_lbdh_cloche = { "models/props_church/sme_bell01.mdl", "models/props_c17/light_industrialbell01_on.mdl" },
    ent_lbdh_registre = { "models/codww2/auto/par_office_binder_book_02.mdl",
        "models/codww2/auto/par_office_binder_book_01.mdl", "models/props_lab/binderblue.mdl" },
    ent_lbdh_chaire = { "models/codww2/auto/dun_belongings_book_03_opened.mdl", "models/props_lab/bindergreen.mdl" },
    ent_lbdh_tombe = { "models/props_church/headstone02.mdl", "models/props_c17/gravestone003a.mdl" },
    ent_lbdh_cierge = false,  -- un fût redessiné en bougie blanche dans cl_init.lua
    construction_crate = { "models/props_supplies/german/acrate01.mdl", "models/hts/ww2ns/props/dun/dun_wood_crate_03.mdl" },
    construction_crate_small = { "models/props_supplies/german/r_crate_pak50mm_stacked.mdl" },
    construction_storage = { "models/props_junk/wood_pallet001a.mdl" },
    construction_node_bois = { "models/rp_construction/chantier/menu_stk_tasbuches.mdl",
        "models/props_forest/sawmill_logs.mdl", "models/props_junk/wood_pallet001a.mdl" },
    construction_node_sable = { "models/rp_construction/chantier/bet_tas_frais_gros.mdl",
        "models/rp_construction/chantier/bet_tas_frais_moyen.mdl", "models/props_junk/wood_crate002a.mdl" },
    construction_node_metal = { "models/rp_construction/chantier/fer_tas_chutes_30.mdl",
        "models/rp_construction/chantier/fer_fagot_200.mdl", "models/props_c17/oildrum001.mdl" },
    construction_node_pierre = { "models/props_wasteland/rockgranite03c.mdl",
        "models/props/cs_militia/militiarock01.mdl", "models/props_junk/rock001a.mdl" },
    lbdh_intendant = { "models/formal/infantry/nco/formal_nco_01.mdl" },
    limule_medical_box = { "models/weapons/tfa_codww2/usa_health_cache/w_usa_health_cache.mdl", "models/items/boxmrounds.mdl" },
}

