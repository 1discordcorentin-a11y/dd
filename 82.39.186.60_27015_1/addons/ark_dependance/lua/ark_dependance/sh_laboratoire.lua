-- oink.industries
-- lua source: addons/ark_dependance/lua/ark_dependance/sh_laboratoire.lua
ARK_LAB = ARK_LAB or {}
local L = ARK_LAB
-- Reglages de gameplay, sans recette chimique reelle.
L.Config = {
    DosePrice = 10000, BatchPrice = 1000, BatchYield = 3,
    SingleDoseInBag = true, StaffOnly = false, Range = 150,
    AbandonDelay = 3600, -- secondes apres la fin d'une etape : un autre personnage peut reprendre la machine
    PharmacistModel = "models/slayn/arkaia/arkaia_npc/arkaia_npc.mdl",
    Stages = {
        {name="Préparation", duration=45, model="models/zerochain/props_methlab/zmlab2_mixer.mdl"},
        {name="Stabilisation", duration=60, model="models/zerochain/props_methlab/zmlab2_frezzer.mdl"},
        {name="Conditionnement", duration=30, model="models/zerochain/props_methlab/zmlab2_filler.mdl"},
    },
}
L.Item = "ark_medicament_medical"
L.Classes = {ark_pharmacien=0, ark_laboratoire=1, ark_lab_stabilisateur=2, ark_lab_conditionneuse=3}

