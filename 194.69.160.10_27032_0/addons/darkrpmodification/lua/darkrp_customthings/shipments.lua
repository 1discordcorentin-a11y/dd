-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/shipments.lua
﻿
-----------------------------------------------------
--[[---------------------------------------------------------------------------
DarkRP custom shipments and guns
---------------------------------------------------------------------------

This file contains your custom shipments and guns.
This file should also contain shipments and guns from DarkRP that you edited.

Note: If you want to edit a default DarkRP shipment, first disable it in darkrp_config/disabled_defaults.lua
	Once you've done that, copy and paste the shipment to this file and edit it.

The default shipments and guns can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
http://wiki.darkrp.com/index.php/DarkRP:CustomShipmentFields


Add shipments and guns under the following line:
---------------------------------------------------------------------------]]
---------------------------------------------------------------------------]]
---------------------------------------------------------------------------]]
---------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
DarkRP custom shipments and guns
---------------------------------------------------------------------------

This file contains your custom shipments and guns.
This file should also contain shipments and guns from DarkRP that you edited.

Note: If you want to edit a default DarkRP shipment, first disable it in darkrp_config/disabled_defaults.lua
	Once you've done that, copy and paste the shipment to this file and edit it.

The default shipments and guns can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
http://wiki.darkrp.com/index.php/DarkRP:CustomShipmentFields


Add shipments and guns under the following line:
---------------------------------------------------------------------------]]
--[[
DarkRP.createShipment("US M620", {
   model = "models/weapons/w_pigg_m3super90.mdl",
   entity = "mtfa_usm620",
   price = 2000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
	
   allowed = {TEAM_SCP662, TEAM_INSU}
})
]]--
DarkRP.createShipment("Grille de Ventilation", {
   model = "models/agency/electrical/ceilingvent01.mdl",
   entity = "grille",
   price = 0,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   
   allowed = {TEAM_SCP662,TEAM_TECH,TEAM_TECHS}
})
DarkRP.createShipment("Grille de Ventilation Grande", {
   model = "models/agency/electrical/ceilingvent01.mdl",
   entity = "grille2",
   price = 0,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   
   allowed = {TEAM_SCP662,TEAM_TECH,TEAM_TECHS}
})


DarkRP.createShipment("Keycard niveau 1", {
   model = "models/vinrax/props/keycard.mdl",
   entity = "weapon_keycard_level1",
   price = 20000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
	
   allowed = {TEAM_SCP662,TEAM_CLASSEDC}
})
DarkRP.createShipment("Bouteille", {
   model = "models/weapons/hl2meleepack/w_bottle.mdl",
   entity = "weapon_hl2bottle",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
	
   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Poele", {
   model = "models/weapons/hl2meleepack/w_pan.mdl",
   entity = "weapon_hl2pan",
   price = 1500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
	
   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Casserole", {
   model = "models/weapons/hl2meleepack/w_pot.mdl",
   entity = "weapon_hl2pot",
   price = 1500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
	
   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Lunette de vision nocturne", {
   model = "models/mishka/models/nvg.mdl",
   entity = "nvg_ld_drop",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,

   noship = false,
   allowed = {TEAM_SCP662}
})
DarkRP.createShipment("Gilet léger", {
   model = "models/combine_vests/prisonvest.mdl",
   entity = "light kevlar armor",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,

   noship = false,
   allowed = {TEAM_SCP662}
})
DarkRP.createShipment("Gilet Medium", {
   model = "models/combine_vests/bluevest.mdl",
   entity = "medium kevlar armor",
   price = 2000,
   amount = 1,
   separate = false,
   pricesep = 0,

   noship = false,
   allowed = {TEAM_SCP662}
})
DarkRP.createShipment("Flash", {
   model = "models/Items/grenadeAmmo.mdl",
   entity = "cw_flash_grenade",
   price = 5000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   
   allowed = {TEAM_SCP662}
})
DarkRP.createShipment("Munition SMG", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_smg1",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Munition Magnum", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_357",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Munition Pistolet", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_pistol",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Munition Fusil", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_ar2",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Munition Fusil à Pompe", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_buckshot",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
DarkRP.createShipment("Munition Sniper", {
   model = "models/Items/BoxSRounds.mdl",
   entity = "arccw_ammo_sniper",
   price = 800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED}
})
--[[
DarkRP.createShipment("Caisse Munition", {
   model = "models/Items/ammocrate_ar2.mdl",
   entity = "cw_ammo_crate_small",
   price = 3000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662}
})
]]--
DarkRP.createShipment("Munition Lourd", {
   model = "models/Items/BoxMRounds.mdl",
   entity = "m9k_ammo_ar2",
   price = 2500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662}
})
-- Ajoute aux équipes autorisées les chercheurs du grade minimum demandé.
local function withScientificBuyers(minGrade, ...)
   local allowed = { ... }
   for teamId, job in pairs(RPExtraTeams) do
      local grade = tonumber((job.command or ""):match("^sci_%a+_0([1-9])$"))
      if job.category == "Scientifique" and grade and grade >= minGrade then
         allowed[#allowed + 1] = teamId
      end
   end
   return allowed
end

DarkRP.createShipment("Caméra (en expérience uniquement)", {
   model = "models/dav0r/camera.mdl",
   entity = "prop_sh_camera",
   price = 200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(1, TEAM_SCP662,TEAM_ASSISTANT,TEAM_SUPERVISEUR,TEAM_CLASSED,TEAM_CLASSEDC)
})
DarkRP.createShipment("Ecran", {
   model = "models/props_phx/rt_screen.mdl",
   entity = "prop_sh_tv",
   price = 200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(1, TEAM_SCP662,TEAM_ASSISTANT,TEAM_SUPERVISEUR)
})
DarkRP.createShipment("Amnésique Classe B", {
   model = "models/weapons/syringe/w_syringe.mdl",
   entity = "amnesique_classe_b",
   price = 200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(1, TEAM_SCP662,TEAM_ASSISTANT,TEAM_SUPERVISEUR)
})


DarkRP.createShipment("Amnésique Classe C", {
   model = "models/weapons/syringe/w_syringe.mdl",
   entity = "amnesique_classe_c",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(1, TEAM_SCP662,TEAM_SUPERVISEUR)
})
DarkRP.createShipment("Amnésique Classe D", {
   model = "models/weapons/syringe/w_syringe.mdl",
   entity = "amnesique_classe_d",
   price = 3000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(1, TEAM_SCP662,TEAM_SUPERVISEUR)
})
DarkRP.createShipment("Amnésique Classe E", {
   model = "models/weapons/syringe/w_syringe.mdl",
   entity = "amnesique_classe_e",
   price = 6000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = withScientificBuyers(5, TEAM_SCP662,TEAM_SUPERVISEUR)
})
DarkRP.createShipment("Amnésique Classe F EXPERIMENTAL", {
   model = "models/weapons/syringe/w_syringe.mdl",
   entity = "amnesique_classe_f",
   price = 10000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

   allowed = {TEAM_SCP662,TEAM_SUPERVISEUR}
})

DarkRP.createShipment("ACE 22", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_ace.mdl",
   entity = "arccw_go_ace",
   price = 4000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("AKM", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_ak47.mdl",
   entity = "arccw_go_ak47",
   price = 4500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("AR-15", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_ar15.mdl",
   entity = "arccw_go_ar15",
   price = 3500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("AUG", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_aug.mdl",
   entity = "arccw_go_aug",
   price = 4700,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("AWP", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_awp.mdl",
   entity = "arccw_go_awp",
   price = 6500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("FN FAL", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_fnfal.mdl",
   entity = "arccw_go_fnfal",
   price = 4600,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false, 
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Famas", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_famas.mdl",
   entity = "arccw_go_famas",
   price = 4000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("G3", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_g3.mdl",
   entity = "arccw_go_g3",
   price = 4700,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Galil AR", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_galil_ar.mdl",
   entity = "arccw_go_galil_ar",
   price = 8000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M16A2", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_m16a2.mdl",
   entity = "arccw_go_m16a2",
   price = 4800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M4", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_m4.mdl",
   entity = "arccw_go_m4",
   price = 7000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })

DarkRP.createShipment("SCAR", {
   model = "models/weapons/arccw/fml/w_scar_sd.mdl",
   entity = "arccw_go_scar",
   price = 7500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })

DarkRP.createShipment("SG556", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_sg556.mdl",
   entity = "arccw_go_sg556",
   price = 7300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("SSG08", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_ssg08.mdl",
   entity = "arccw_go_ssg08",
   price = 6000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MAC 10", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_mac10.mdl",
   entity = "arccw_go_mac10",
   price = 3000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MP5", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_mp5.mdl",
   entity = "arccw_go_mp5",
   price = 3900,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MP7", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_mp7.mdl",
   entity = "arccw_go_mp7",
   price = 3800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MP9", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_mp9.mdl",
   entity = "arccw_go_mp9",
   price = 3500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,   
allowed = {TEAM_SCP662} })
DarkRP.createShipment("P90", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_p90.mdl",
   entity = "arccw_go_p90",
   price = 4400,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false, 
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Bizon", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_bizon.mdl",
   entity = "arccw_go_bizon",
   price = 3400,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("UMP", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_go_ump.mdl",
   entity = "arccw_go_ump",
   price = 4100,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Midnight Wolf", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_midnightwolf_acr.mdl",
   entity = "arccw_midnightwolf_acr",
   price = 5000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("XM8", {
   model = "models/weapons/arccw/fml/fas1/w_midnights_gso_xm8.mdl",
   entity = "midnights_gso_xm8",
   price = 5100,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("G36 MW19", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_g36mw19.mdl",
   entity = "arccw_g36mw19",
   price = 5300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MAPAPS", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_eq_mapaps.mdl",
   entity = "arccw_eq_mapaps",
   price = 5000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Deagle 50", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_tfre_piders_deagle50.mdl",
   entity = "arccw_tfre_piders_deagle50",
   price = 1200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,  
allowed = {TEAM_SCP662} })
DarkRP.createShipment("SMG 0818", {
   model = "models/weapons/arccw/fml/fas1/w_arccw_ww1_smg0818.mdl",
   entity = "arccw_ww1_smg0818",
   price = 20000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M1014", {
   model = "models/weapons/w_shot_xm1014.mdl",
   entity = "arccw_go_m1014",
   price = 3000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M249", {
   model = "models/weapons/w_mach_m249para.mdl",
   entity = "arccw_go_m249para",
   price = 4000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Model 870", {
   model = "models/weapons/arccw/fml/fas1/w_m870.mdl",
   entity = "arccw_go_870",
   price = 1500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M3 Super 90", {
   model = "models/weapons/w_shot_m3super90.mdl",
   entity = "arccw_go_nova",
   price = 2000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Deagle", {
   model = "models/weapons/w_pist_deagle.mdl",
   entity = "aarccw_go_deagle",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Five Seven", {
   model = "models/weapons/w_pist_fiveseven.mdl",
   entity = "arccw_go_fiveseven",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Glock 17", {
   model = "models/weapons/w_pist_glock18.mdl",
   entity = "arccw_go_glock",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Model 327 R8", {
   model = "models/weapons/w_pistol.mdl",
   entity = "arccw_go_r8",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("P2000", {
   model = "models/weapons/w_pist_elite_single.mdl",
   entity = "arccw_go_p2000",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("P250", {
   model = "models/weapons/w_pist_p228.mdl",
   entity = "arccw_go_p250",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("USP-45", {
   model = "models/weapons/w_pist_usp.mdl",
   entity = "arccw_go_usp",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Grenade Flash", {
   model = "models/weapons/w_arccw_go_nade_flash.mdl",
   entity = "arccw_go_usp",
   price = 8000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Grenade Smoke", {
   model = "models/weapons/w_arccw_go_nade_smoke.mdl",
   entity = "arccw_go_usp",
   price = 8000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })


--[[

DarkRP.createShipment("AK 117", {
   model = "models/loyalists/codol/ak104/ak104_wm.mdl",
   entity = "cw_codol_dlc2_ak104",
   price = 4000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("AN 94", {
   model = "models/loyalists/codol/an94/an94_wm.mdl",
   entity = "cw_codol_dlc2_an94",
   price = 4300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M16", {
   model = "models/loyalists/codol/m16/m16_wm.mdl",
   entity = "cw_codol_dlc2_m16",
   price = 4250,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("TYPE 95", {
   model = "models/loyalists/codol/type95/type95_wm.mdl",
   entity = "cw_codol_dlc2_type95",
   price = 3600,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M4LMG", {
   model = "models/loyalists/codol/ariar/ariar_wm.mdl",
   entity = "cw_codol_dlc0_ariar",
   price = 5000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M2000", {
   model = "models/loyalists/codol/cheytac/cheytac_wm.mdl",
   entity = "cw_codol_dlc0_cheytac",
   price = 9000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("L86", {
   model = "models/loyalists/codol/l86/l86_wm.mdl",
   entity = "cw_codol_dlc0_l86",
   price = 4400,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M4A1", {
   model = "models/loyalists/codol/m4/m4_wm.mdl",
   entity = "cw_codol_dlc0_m4",
   price = 4100,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("Kriss Vector", {
   model = "models/loyalists/codol/vector/vector_wm.mdl",
   entity = "cw_codol_dlc0_vector",
   price = 2300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("L1115", {
   model = "models/loyalists/codol/l115/l115_wm.mdl",
   entity = "cw_codol_dlc1_l115",
   price = 6000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M14 EBR", {
   model = "models/loyalists/codol/m21ebr/m21ebr_wm.mdl",
   entity = "cw_codol_dlc1_m21ebr",
   price = 6300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("TYPE 85 E", {
   model = "models/loyalists/codol/rsrt3/rsrt3_wm.mdl",
   entity = "cw_codol_dlc1_rsrt3",
   price = 4050,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("WA2000", {
   model = "models/loyalists/codol/wa2000/wa2000_wm.mdl",
   entity = "cw_codol_dlc1_wa2000",
   price = 7200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MP9", {
   model = "models/weapons/therambotnic09/w_cw2_mp9.mdl",
   entity = "cw_tr09_mp9",
   price = 2200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("SCAR-H", {
   model = "models/cw2/rifles/w_scarh.mdl",
   entity = "cw_scarh",
   price = 4150,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,

allowed = {TEAM_SCP662} })
DarkRP.createShipment("G36C", {
   model = "models/weapons/cw20_g36c.mdl",
   entity = "cw_g36c",
   price = 3900,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("L85A2", {
   model = "models/weapons/w_cw20_l85a2.mdl",
   entity = "cw_l85a2",
   price = 3950,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M1911", {
   model = "models/weapons/cw_pist_m1911.mdl",
   entity = "cw_m1911",
   price = 1200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M249", {
   model = "models/weapons/cw2_0_mach_para.mdl",
   entity = "cw_m249_official",
   price = 5500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("M3SUPER90", {
   model = "models/weapons/w_cstm_m3super90.mdl",
   entity = "cw_m3super90",
   price = 7500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MAC11.", {
   model = "models/weapons/w_cst_mac11.mdl",
   entity = "cw_mac11",
   price = 2010,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("SPAS-12", {
   model = "models/cw2/weapons/w_franchi_spas12.mdl",
   entity = "cwc_spas12",
   price = 6500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("SuperShorty", {
   model = "models/weapons/cw2_super_shorty.mdl",
   entity = "cw_shorty",
   price = 4800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("VSS", {
   model = "models/cw2/rifles/w_vss.mdl",
   entity = "cw_vss",
   price = 4700,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("GROZA", {
   model = "models/weapons/w_bf4_groza4.mdl",
   entity = "cw_weapon_bf4_groza4",
   price = 4750,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })

DarkRP.createShipment("WINCHESTER", {
   model = "models/weapons/w_bf4_maresleg.mdl",
   entity = "cw_weapon_bf4_maresleg",
   price = 5500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("QBS09", {
   model = "models/weapons/w_bf4_qbs09.mdl",
   entity = "cw_weapon_bf4_qbs09",
   price = 8600,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MSBS", {
   model = "models/weapons/w_gho_msbs.mdl",
   entity = "cw_ghosts_msbs",
   price = 4450,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("B23R", {
   model = "models/weapons/w_bo2_b23r.mdl",
   entity = "cw_b23r",
   price = 2600,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("CZ75-AUTO.", {
   model = "models/weapons/w_cz75a.mdl",
   entity = "cw_cz75_auto",
   price = 1300,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("COLT.357", {
   model = "models/weapons/w_pist_357.mdl",
   entity = "cw_colt_phyton_357",
   price = 2650,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("GLOCK-18", {
   model = "models/weapons/w_pist_codol_glock18.mdl",
   entity = "cw_codol_glock",
   price = 2800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("CZ75B-SP01", {
   model = "models/weapons/w_pist_cz75bsp01.mdl",
   entity = "cw_cz75_sp01",
   price = 1100,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("BSE", {
   model = "models/weapons/w_pist_m92_samurai_edge.mdl",
   entity = "cw_berreta_samurai_edge",
   price = 2450,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("QSZ92", {
   model = "models/weapons/w_pist_qsz.mdl",
   entity = "cw_qsz92",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("627", {
   model = "models/weapons/w_pist_sw_628.mdl",
   entity = "cw_s&w_627",
   price = 2800,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("CALICO.", {
   model = "models/weapons/tfa_l4d2/w_calico.mdl",
   entity = "cw_l4d2_calico",
   price = 3200,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("TEC-9.", {
   model = "models/weapons/w_bfh_tec9.mdl",
   entity = "cw_weapon_bfh_tec9",
   price = 2900,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })
DarkRP.createShipment("MP970", {
   model = "models/weapons/w_f3ar_mp970.mdl",
   entity = "cw_mp970",
   price = 3450,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662} })

]]--

DarkRP.createShipment("Outil / Pied de biche", {
   model = "models/weapons/w_crowbar.mdl",
   entity = "weapon_crowbar",
   price = 1500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })


DarkRP.createShipment("Pistolet artisanal", {
   model = "models/weapons/arccw/slogkot/c_altor.mdl", 
   entity = "arccw_slog_altor",
   price = 2700,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED} })


DarkRP.createShipment("CZ-75", {
   model = "models/weapons/arccw_go/v_pist_cz75.mdl", --models/weapons/w_bf4_cz75.mdl
   entity = "arccw_go_cz75",
   price = 4700,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED} })

DarkRP.createShipment("Tec-9", {
   model = "models/weapons/arccw_go/v_pist_tec9.mdl", --models/weapons/arccw_go/v_pist_tec9.mdl
   entity = "arccw_go_tec9",
   price = 6500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED} })

DarkRP.createShipment("M-10 ", {
   model = "models/weapons/arccw_go/v_smg_mac10.mdl",
   entity = "arccw_go_mac10",
   price = 9400,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })

DarkRP.createShipment("PP Bizon", {
   model = "models/weapons/arccw_go/v_smg_bizon.mdl",
   entity = "arccw_go_bizon",
   price = 12000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED} })


DarkRP.createShipment("SMG 08/18", {
   model = "models/weapons/arccw/w_arccw_smg0818.mdl",
   entity = "arccw_ww1_smg0818",
   price = 15500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })

DarkRP.createShipment("Couteau", {
   model = "models/weapons/arccw_go/atts/bayonet.mdl",
   entity = "arccw_go_melee_knife",
   price = 2500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC,TEAM_CLASSED} })


DarkRP.createShipment("AKM.", {
   model = "models/weapons/arccw_go/v_rif_ak47.mdl",
   entity = "arccw_go_ak47",
   price = 19500,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })

DarkRP.createShipment("Galil", {
   model = "models/weapons/arccw_go/v_rif_galil_ar.mdl",
   entity = "arccw_go_galil_ar",
   price = 16050,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })


DarkRP.createShipment("G3", {
   model = "models/weapons/arccw_go/v_rif_g3.mdl",
   entity = "arccw_go_g3",
   price = 22000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })

DarkRP.createShipment("SSG 08", {
   model = "models/weapons/arccw_go/v_snip_ssg08.mdl",
   entity = "arccw_go_ssg08",
   price = 50000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
allowed = {TEAM_SCP662,TEAM_CLASSEDC} })
DarkRP.createShipment("Tourrelle 7.62mm", {
   model = "models/reach/weapons/turret/hmg_fix.mdl",
   entity = "turret_bullets",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   allowed = {TEAM_SCP662,TEAM_UITS,TEAM_LTNFIM}
})

DarkRP.createShipment("Tourelle 14mm", {
   model = "models/turret/mg_turret.mdl",
   entity = "turret_bullets2",
   price = 2000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   allowed = {TEAM_SCP662,TEAM_UITS}
})

DarkRP.createShipment("Cage SCP173", {
   model = "models/scp173box/scp173containmentbox.mdl",
   entity = "scp173cell",
   price = 100,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   allowed = {TEAM_RFIM}
})


---


DarkRP.createShipment("Clorox", {
   model = "models/foodnhouseholditems/clorox.mdl",
   entity = "clorox",
   price = 1000,
   amount = 1,
   separate = false,
   pricesep = 0,
   noship = false,
   allowed = {TEAM_INSU,TEAM_CLASSEDC}
})


