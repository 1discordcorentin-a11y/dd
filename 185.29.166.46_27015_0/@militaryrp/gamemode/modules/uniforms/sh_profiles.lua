-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_profiles.lua


local A = ParadoxMRP.Uniforms.Accessories
A.Profiles = {}
local faces = {"african", "asian", "greek", "persian", "white_01", "white_02"}

local function register(stem, base)
for _, face in ipairs(faces) do
local labels = {}
for index, name in ipairs(base.hatLabels) do
labels[index] = string.gsub(name, "{face}", face)
end
A.Profiles["models/marnal/" .. stem .. face .. ".mdl"] = {
face = face, faction = base.faction, unit = base.unit, camos = base.camos,
neckFit = base.neckFit, pilot = base.pilot == true, hatGroup = base.hatGroup,
hatReplaceable = base.hatReplaceable ~= false, hatLabels = labels, balaclavaGroup = base.balaclavaGroup,
}
end
end

register("tenue_de/pilote_de/", {
faction = "allemagne", camos = 2, neckFit = 2, hatGroup = 3, pilot = true,
hatLabels = {
"build_{face}/pilot_helmet_down.smd", "build_{face}/pilot_helmet_up.smd",
"build_{face}/pilot_helmet.smd", "",
},
})
register("tenue_de/de_body_", {
faction = "allemagne", camos = 3, neckFit = 5, hatGroup = 5,
hatLabels = {"ksk_helmet2.smd", "ksk_helmet1.smd", "ksk_helmet3.smd", ""},
})
register("forces_speciales_fr/", {
faction = "france", unit = "1rpima", camos = 4, neckFit = 4, hatGroup = 14,
hatLabels = {"build_{face}/maritime_helmet.smd", "sfg_beret_1rpima.smd", "empty"},
})
register("tenue_trfr/officier/", {
faction = "france", camos = 1, neckFit = 1, hatGroup = 1,
hatLabels = {
"", "em_kepi_commandant.smd", "em_kepi_lieutenant_colonel.smd", "em_kepi_colonel.smd",
"em_kepi_sergent.smd", "em_kepi_sergent_chef.smd", "em_kepi_sergent_chef_bm2.smd",
"em_kepi_adjudant.smd", "em_kepi_adjudant_chef.smd", "em_kepi_major.smd", "em_kepi_aspirant.smd",
"em_kepi_sous_lieutenant.smd", "em_kepi_lieutenant.smd", "em_kepi_capitaine.smd",
"em_kepi_general_brigade.smd", "em_kepi_general_division.smd", "em_kepi_general_corps_armee.smd",
"em_kepi_general_armee.smd",
},
})

local function infantryLabels(camo)
return {
"", "french_army_beret_rima_lod1.smd", "french_army_beret_genie_lod1.smd",
"french_army_beret_501rcc_lod1.smd", "french_army_beret_legion_lod1.smd",
"french_army_beret_2rep_lod1.smd", "french_army_kepi_legion_lod1.smd",
"french_army_beret_rpima_lod1.smd", "french_army_beret_fm_lod1.smd",
"french_army_beret_cm_lod1.smd", "french_army_beret_ca_lod1.smd",
"french_army_beret_alat_lod1.smd", "french_army_beret_1rpima_lod1.smd",
"french_army_bob_" .. camo .. "_lod1.smd", "french_army_felin_" .. camo .. "_lod1.smd",
"french_army_felin_tan_lod1.smd", "beret_added_24ri.smd", "beret_added_train.smd",
"beret_added_artillerie.smd", "beret_added_cavalerie_or.smd", "beret_added_cavalerie_argent.smd",
"beret_added_materiel.smd", "beret_added_medical.smd", "bastion", "construction", "press_helmet",
"casque felin amf", "elno dh-586 amf",
}
end

register("tenue_trfr/fr_alpin_", {
faction = "france", camos = 4, neckFit = 6, hatGroup = 3, hatLabels = infantryLabels("ce"),
})
register("tenue_trfr/infanterie/fr_ce_", {
faction = "france", camos = 4, neckFit = 7, hatGroup = 3, hatLabels = infantryLabels("ce"),
})
register("tenue_trfr/infanterie/fr_da_", {
faction = "france", camos = 4, neckFit = 8, hatGroup = 3, hatLabels = infantryLabels("da"),
})
register("tenue_trfr/fr_pilot_", {
faction = "france", camos = 1, neckFit = 9, hatGroup = 5, pilot = true,
hatLabels = {
"pilot_helmet_down.smd", "pilot_helmet_up.smd", "pilot_helmet.smd", "", "casque felin amf", "elno dh-586 amf",
},
})
register("tenue_trfr/fr_tank_", {
faction = "france", camos = 1, neckFit = 10, hatGroup = 7,
hatLabels = {"tankcrew_helmet.smd", "", "casque felin amf", "elno dh-586 amf"},
})
register("gendarmerie/gp/gp_", {
faction = "france", camos = 1, neckFit = 0, hatGroup = 3,
hatLabels = {"", "gp_kepi.smd", "gp_calot.smd", "french_army_felin_ce_lod1.smd", "french_army_felin_tan_lod1.smd"},
})
register("gign/gign_body_", {
faction = "france", camos = 1, neckFit = 11, hatGroup = 2, balaclavaGroup = 1,
hatLabels = {
"", "patrol_cap.smd", "swat_fleece.smd", "swat_helmet.smd",
"kepi_gendarmerie.smd", "kepi_lieut.smd", "kepi_col.smd", "kepi_com.smd",
},
})


A.Profiles["models/slayxi/sunset/gendarmerie/gign/gend_gign_male_sunset_02.mdl"] = {
faction = "france", camos = 1, neckFit = 16, pilot = false, hatGroup = 1, hatReplaceable = false,
slots = {hood = true}, combined = {head = 0, hat = 1, scarf = 2, gas = 3},
hatLabels = {
"", "casque_1.smd", "casque_2.smd", "casque_3.smd", "casque_4.smd", "casque_5.smd", "casque_6.smd",
"casque_7.smd",
},
skinFaces = {
{face = "white_01", first = 0, count = 34}, {face = "white_02", first = 34, count = 36},
{face = "greek", first = 70, count = 22}, {face = "persian", first = 92, count = 20},
{face = "asian", first = 112, count = 16}, {face = "african", first = 128, count = 10},
},
}
register("tenue_ru/ru_press/ru_body_", {
faction = "russie", camos = 3, neckFit = 3, hatGroup = 14, hatReplaceable = false,
hatLabels = {"press_helmet_down"},
})

local russianHats = {
"hat_01.smd", "hat_02.smd", "hat_03.smd", "hat_04.smd", "hat_05.smd", "",
"altyn_down", "altyn_up", "titan_down", "bastion_down", "construction_down",
"kiver_down", "kiver_up", "maska_down", "maska_up", "tsh_down",
}
register("tenue_ru/ru_body_", {
faction = "russie", camos = 3, neckFit = 12, hatGroup = 14, hatLabels = russianHats,
})
register("tenue_ru/ru_neige_", {
faction = "russie", camos = 3, neckFit = 13, hatGroup = 14, hatLabels = russianHats,
})
register("tenue_ru/ru_sable_", {
faction = "russie", camos = 3, neckFit = 14, hatGroup = 14, hatLabels = russianHats,
})


register("tenue_ru/gromsko/ru_strzyga_", {
faction = "russie", camos = 1, neckFit = 12, hatGroup = 4, hatReplaceable = false,
hatLabels = {"casque.smd", "", "casque_filet.smd"},
})
for _, face in ipairs(faces) do
A.Profiles["models/marnal/tenue_ru/gromsko/ru_strzyga_" .. face .. ".mdl"].slots = {hood = true}
end

