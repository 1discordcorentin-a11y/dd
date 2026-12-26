-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_reco_cachee/shared.lua
-- Cible cachée du repérage (casque, silhouette à demi cachée, jumelles) : posée par le STAND au début d'un
-- repérage, à un emplacement tiré au hasard dans son secteur, et retirée à la fin. Elle ne se pose pas à la main.
-- Dessinée chez le SEUL élève (NW2 « Eleve ») ; le staff la voit en transparence avec le pistolet physique ou
-- l'outil, ou en plein pendant l'« Aperçu des cachées » du stand. Elle ne bloque personne (COLLISION_GROUP_WORLD).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cible cachée (repérage)"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Cachee = true      -- lbdh_reco (Classify) l'ignore : pas de liseré qui la trahirait
ENT.LBDH_ENTR_ModeleDefaut = "models/items/w_eq_ger_helmet.mdl"

