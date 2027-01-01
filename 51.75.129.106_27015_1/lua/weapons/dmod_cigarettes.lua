-- oink.industries
-- lua source: lua/weapons/dmod_cigarettes.lua
AddCSLuaFile()
SWEP.Category = "Smoke System"
SWEP.Base = "dmod_base"
SWEP.PrintName = "Cigarettes"
SWEP.ViewModel = "models/customhq/v_cig.mdl"
SWEP.WorldModel = "models/customhq/cig_w.mdl"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrugType = 6
SWEP.Anims = {
["drawwep"] = ACT_VM_DRAW,
["cigs"] = ACT_VM_SECONDARYATTACK,
["light"] = ACT_VM_RELOAD,
["drag"] = ACT_VM_PRIMARYATTACK,
["stopsmoking"] = ACT_VM_PRIMARYATTACK_1
}
SWEP.waitTime = {
["cigsbox"] = 3.3,
["cigs"] = 3.2,
["light"] = 6,
["setlit"] = 1.5,
["lightopen"] = .7,
["lightlight"] = 1.24,
["closelighter"] = 4.08,
["turnlighteroff"] = 3.9,
["stopsmoking"] = 4,
["exhalesmoke"] = 5,
["cough"] = 6,
["postexhale"] = 6.8
}
SWEP.litmodel = "models/customhq/ciglit_w.mdl"
