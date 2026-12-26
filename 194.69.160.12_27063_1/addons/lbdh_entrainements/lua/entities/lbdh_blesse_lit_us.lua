-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_blesse_lit_us.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lbdh_blesse_lit"
ENT.PrintName = "Lit de blessé US"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category = "LBDH Entraînements"
ENT.LBDH_ENTR_Persistant = true

-- Brancard US posé sur deux tréteaux de bois (Hürtgen, WW2NS).
ENT.Couchage = "models/hts/ww2ns/props/hur/hur_stretcher_legs_01.mdl"
ENT.CouchageZ = 3
ENT.HauteurBlesse = 19

