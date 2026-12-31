-- oink.industries
-- lua source: lua/weapons/dmod_bluntpineapple.lua
AddCSLuaFile()
SWEP.Category = "Smoke System"
SWEP.Base = "dmod_base"
SWEP.PrintName = "Blunt - Pineapple Express"
SWEP.ViewModel = "models/legendofrobbo/c_blunt.mdl"
SWEP.WorldModel = "models/legendofrobbo/cigar/cigar.mdl"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrugType = 5
SWEP.Anims = {
["drawwep"] = ACT_VM_DRAW,
["cigs"] = nil,
["light"] = ACT_VM_PRIMARYATTACK,
["drag"] = ACT_VM_PRIMARYATTACK_1,
["stopsmoking"] = ACT_VM_PRIMARYATTACK_2
}
SWEP.waitTime = {
["cigsbox"] = nil,
["cigs"] = nil,
["light"] = 4,
["setlit"] = 1.2,
["lightopen"] = .07,
["lightlight"] = .9,
["closelighter"] = 1.8,
["turnlighteroff"] = 1.68,
["stopsmoking"] = 4,
["exhalesmoke"] = 5,
["cough"] = 6,
["postexhale"] = 6
}
SWEP.litmodel = "models/legendofrobbo/cigar/cigar_burn.mdl"
