-- oink.industries
-- lua source: @systeme_scorpion/config/sh_config.lua
MarnalScorpion = MarnalScorpion or {}
MarnalScorpion.Config = {


Factions = {
west = {
Name = "France / Bundeswehr",
DarkRPCategories = {"Armée de Terre - France", "Bundeswehr", "Bundeswher"},
VehicleCategories = {"Véhicules français", "Véhicules allemands"},
LVSTeams = {2},
},
east = {
Name = "Russie / Corée du Nord",
DarkRPCategories = {"Russie", "Corée du Nord"},
VehicleCategories = {"Véhicules russes", "Véhicules nord-coréens"},
LVSTeams = {1},
},
},


SandboxLVSFallback = true,
RangeMeters = 1000,
UpdateInterval = 0.5,
MaxContacts = 48,
LaserLifetime = 8,
LaserRangeMeters = 1500,
LaserRefreshInterval = 0.2,
MaxDesignationsPerObserver = 8,

DesignatorWeapons = {

},
Receivers = {marnal_mrp_sw_marder1a5 = true, marnal_mrp_sw_marder1a5_fr = true, marnal_mrp_sw_marder1a5_ru = true, marnal_mrp_sw_marder1a5_kp = true},
TabletReceivers = {marnal_mrp_sw_caesar = true, marnal_mrp_sw_caesar_de = true, marnal_mrp_sw_caesar_ru = true, marnal_mrp_sw_caesar_kp = true},
NonArmoredClasses = {marnal_mrp_sw_sarmat2 = true, marnal_mrp_sw_anmpq53 = true, marnal_mrp_sw_phalanx = true},

ArmoredClasses = {
marnal_mrp_lvs_wheeldrive_upd_vbl = true, marnal_mrp_lvs_wheeldrive_upd_vab127 = true,
marnal_mrp_lvs_wheeldrive_upd_vabm = true, marnal_mrp_lvs_wheeldrive_upd_vbci = true,
marnal_mrp_lvs_wheeldrive_upd_vbmr = true, marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed = true,
fr_vbmr_griffon_arme = true, fr_vbmr_griffon_transport = true,
marnal_mrp_brdm_rp_dobruja_digger = true, marnal_mrp_sw_k4386 = true, marnal_mrp_sw_k4386_armed = true,
marnal_mrp_sw_crab = true, marnal_mrp_sw_jaguar = true,
},
}

