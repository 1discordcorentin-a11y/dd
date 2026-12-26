-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_reco_cible/shared.lua
-- Silhouette de stand (stand de tir) : se lève et se couche sur ordre du serveur. Plantée par le STAND
-- (lbdh_entr_stand_us / _all) quand on le pose : elle ne se pose pas à la main et n'est pas sauvegardée seule (le
-- stand garde ses silhouettes). Le staff peut la déplacer au pistolet physique ; [E] par le staff = modèle suivant
-- (silhouette, cibles rondes).
-- NW2 : Modele (index de LBDH_ENTR.Reco.ModelesCible), Levee, LeveeT, PosBase / AngBase (pose levée, pour l'animation).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Silhouette de stand"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.LBDH_ENTR_CibleTir = true
ENT.LBDH_ENTR_ModeleDefaut = "models/codww2/auto/hub_range_target_human_01.mdl"

