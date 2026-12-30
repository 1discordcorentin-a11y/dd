-- oink.industries
-- lua source: lua/autorun/sh_ark_sakura.lua
-- Pack Sakura : quatre objets, vente groupée uniquement.
if SERVER then AddCSLuaFile() end
local function registerSakura()
    if not ArkItemConfig then return end
    ArkItemConfig["ark_vetement_erable_01"] = {
        name = "Kimono Sakura", description = "Inclus dans le Pack Sakura.",
        model = "models/slayn/arkaia/arkaia_erable_01/arkaia_erable_01.mdl", skin = 0,
        equipable = "vetement", rarity = "epique", weight = 3,
        stackable = false, consommable = false, stats = {}, boutique = false, price = 0, webCollection = true,
    }
    if SERVER and ARK_ITEMS_SV and ARK_ITEMS_SV.Config then ARK_ITEMS_SV.Config["ark_vetement_erable_01"] = table.Copy(ArkItemConfig["ark_vetement_erable_01"]) end
    ArkItemConfig["ark_accessoire_erable_obj_01_01"] = {
        name = "Éventail Sakura", description = "Inclus dans le Pack Sakura.",
        model = "models/slayn/arkaia/arkaia_erable_obj_01_01/arkaia_erable_obj_01_01.mdl", skin = 0,
        equipable = "accessoire", rarity = "epique", weight = 0.2,
        stackable = false, consommable = false, stats = {}, boutique = false, price = 0, webCollection = true,
    }
    if SERVER and ARK_ITEMS_SV and ARK_ITEMS_SV.Config then ARK_ITEMS_SV.Config["ark_accessoire_erable_obj_01_01"] = table.Copy(ArkItemConfig["ark_accessoire_erable_obj_01_01"]) end
    ArkItemConfig["ark_accessoire_erable_obj_01_02"] = {
        name = "Poupée Sakura", description = "Inclus dans le Pack Sakura.",
        model = "models/slayn/arkaia/arkaia_erable_obj_01_02/arkaia_erable_obj_01_02.mdl", skin = 0,
        equipable = "accessoire", rarity = "epique", weight = 0.2,
        stackable = false, consommable = false, stats = {}, boutique = false, price = 0, webCollection = true,
    }
    if SERVER and ARK_ITEMS_SV and ARK_ITEMS_SV.Config then ARK_ITEMS_SV.Config["ark_accessoire_erable_obj_01_02"] = table.Copy(ArkItemConfig["ark_accessoire_erable_obj_01_02"]) end
    ArkItemConfig["ark_accessoire_erable_obj_01_03"] = {
        name = "Lanterne Sakura", description = "Inclus dans le Pack Sakura.",
        model = "models/slayn/arkaia/arkaia_erable_obj_01_03/arkaia_erable_obj_01_03.mdl", skin = 0,
        equipable = "accessoire", rarity = "epique", weight = 0.2,
        stackable = false, consommable = false, stats = {}, boutique = false, price = 0, webCollection = true,
    }
    if SERVER and ARK_ITEMS_SV and ARK_ITEMS_SV.Config then ARK_ITEMS_SV.Config["ark_accessoire_erable_obj_01_03"] = table.Copy(ArkItemConfig["ark_accessoire_erable_obj_01_03"]) end
    if ArkAccessories and ArkAccessories.Config then
        ArkAccessories.Config.tMaskOffsets = ArkAccessories.Config.tMaskOffsets or {}
        ArkAccessories.ModelToItemID = ArkAccessories.ModelToItemID or {}
        ArkAccessories.ItemIDToModel = ArkAccessories.ItemIDToModel or {}
        ArkAccessories.Config.tMaskOffsets["models/slayn/arkaia/arkaia_erable_obj_01_01/arkaia_erable_obj_01_01.mdl"] = {
            vecPos = Vector(0.650110, -6.352644, -0.000159), angAngle = Angle(0.000265, -89.128036, -90.003227),
            vecMatrix = Vector(0.722500, 0.722500, 0.722500), sBoneId = "ValveBiped.Bip01_Spine2",
        }
        ArkAccessories.ModelToItemID["models/slayn/arkaia/arkaia_erable_obj_01_01/arkaia_erable_obj_01_01.mdl"] = "ark_accessoire_erable_obj_01_01"
        ArkAccessories.ItemIDToModel["ark_accessoire_erable_obj_01_01"] = "models/slayn/arkaia/arkaia_erable_obj_01_01/arkaia_erable_obj_01_01.mdl"
        ArkAccessories.Config.tMaskOffsets["models/slayn/arkaia/arkaia_erable_obj_01_02/arkaia_erable_obj_01_02.mdl"] = {
            vecPos = Vector(5.802736, -2.075876, -1.962121), angAngle = Angle(89.909607, 33.157253, -82.798477),
            vecMatrix = Vector(0.408000, 0.408000, 0.408000), sBoneId = "ValveBiped.Bip01_R_Clavicle",
        }
        ArkAccessories.ModelToItemID["models/slayn/arkaia/arkaia_erable_obj_01_02/arkaia_erable_obj_01_02.mdl"] = "ark_accessoire_erable_obj_01_02"
        ArkAccessories.ItemIDToModel["ark_accessoire_erable_obj_01_02"] = "models/slayn/arkaia/arkaia_erable_obj_01_02/arkaia_erable_obj_01_02.mdl"
        ArkAccessories.Config.tMaskOffsets["models/slayn/arkaia/arkaia_erable_obj_01_03/arkaia_erable_obj_01_03.mdl"] = {
            vecPos = Vector(-3.399908, -2.144400, 5.063077), angAngle = Angle(-89.999023, -89.999290, 0.000000),
            vecMatrix = Vector(0.467500, 0.467500, 0.467500), sBoneId = "ValveBiped.Bip01_Pelvis",
        }
        ArkAccessories.ModelToItemID["models/slayn/arkaia/arkaia_erable_obj_01_03/arkaia_erable_obj_01_03.mdl"] = "ark_accessoire_erable_obj_01_03"
        ArkAccessories.ItemIDToModel["ark_accessoire_erable_obj_01_03"] = "models/slayn/arkaia/arkaia_erable_obj_01_03/arkaia_erable_obj_01_03.mdl"
    end
end
registerSakura()
hook.Add("InitPostEntity", "ARK_Sakura_Items", registerSakura)
timer.Simple(1, registerSakura)

