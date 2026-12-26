-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_stand/shared.lua
-- Stand de tir (base) : UNE entité à poser, c'est tout. Le staff la pose en regardant dans l'axe du tir ; elle plante
-- seule ses silhouettes dans le terrain dégagé derrière elle et relève où cacher les cibles du repérage
-- (lbdh_entrainements/server/reco/15_couloir.lua). [E] = choisir l'exercice (stand de tir, repérage, épreuve).
-- Poser la version du camp : lbdh_entr_stand_us (yards, pouces, matériel allemand à repérer) ou lbdh_entr_stand_all
-- (mètres, centimètres, matériel américain à repérer). Menu Q > Entités > LBDH Entraînements.
-- Gardée d'une carte à l'autre par la base, sans commande : poser, déplacer ou retirer un stand sauvegarde tout seul.
-- NW2 : Occupant (nom de l'élève), Pas (centre du pas de tir, au sol), NCibles, Proche, Loin (m), NSecteur.
-- LBDH_ENTR est lu au moment de servir (jamais en tête de fichier : l'entité peut charger avant l'addon).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Stand de tir"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Persistant = true
ENT.LBDH_ENTR_EstStand = true
ENT.LBDH_ENTR_AnnonceSeule = true     -- le stand dit lui-même ce qu'il a monté (pas de 2e notification de sauvegarde)
ENT.LBDH_ENTR_Camp = "us"
ENT.LBDH_ENTR_Modele = "models/codww2/auto/sign_range_01.mdl"

