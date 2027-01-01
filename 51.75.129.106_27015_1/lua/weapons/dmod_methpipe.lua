-- oink.industries
-- lua source: lua/weapons/dmod_methpipe.lua
AddCSLuaFile()
SWEP.Category = "Smoke System"
SWEP.Base = "dmod_base"
SWEP.PrintName = "Meth Pipe"
SWEP.ViewModel = "models/legendofrobbo/c_pipe.mdl"
SWEP.WorldModel = "models/legendofrobbo/cigar/pipew.mdl"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrugType = 7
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
["setlit"] = 1.5,
["lightopen"] = .07,
["lightlight"] = .9,
["closelighter"] = 3.41,
["turnlighteroff"] = 3.11,
["stopsmoking"] = 4,
["exhalesmoke"] = 5,
["cough"] = 6,
["postexhale"] = 6
}
SWEP.litmodel = "models/legendofrobbo/cigar/pipew.mdl"
