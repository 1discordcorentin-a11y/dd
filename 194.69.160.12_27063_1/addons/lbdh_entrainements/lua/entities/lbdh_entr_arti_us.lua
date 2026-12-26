-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti_us.lua
AddCSLuaFile()

-- Tir d'artillerie américain : mortier US à côté de la table, observateur qui annonce en yards (« 50 left, 200 short »).
ENT.Type = "anim"
ENT.Base = "lbdh_entr_arti"
ENT.PrintName = "Tir d'artillerie US"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category = "LBDH Entraînements"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Persistant = true
ENT.LBDH_ENTR_EstBatterie = true
ENT.LBDH_ENTR_Camp = "us"

