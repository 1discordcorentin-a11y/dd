-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_blesse_lit_all.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lbdh_blesse_lit"
ENT.PrintName = "Lit de blessé allemand"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category = "LBDH Entraînements"
ENT.LBDH_ENTR_Persistant = true

-- Brancard allemand (toile verte et couvertures roulées, COD WW2), posé à même le sol.
ENT.Couchage = "models/codww2/auto/flak_tower_flak_ger_stretcher_01.mdl"
ENT.CouchageZ = 0
ENT.HauteurBlesse = 8

