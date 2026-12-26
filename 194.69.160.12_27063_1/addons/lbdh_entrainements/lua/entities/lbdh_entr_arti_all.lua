-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti_all.lua
AddCSLuaFile()

-- Tir d'artillerie allemand : Granatwerfer à côté de la table, observateur qui annonce en mètres (« 100 weit, 50 links »).
ENT.Type = "anim"
ENT.Base = "lbdh_entr_arti"
ENT.PrintName = "Tir d'artillerie allemand"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category = "LBDH Entraînements"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Persistant = true
ENT.LBDH_ENTR_EstBatterie = true
ENT.LBDH_ENTR_Camp = "german"

