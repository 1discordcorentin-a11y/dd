-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti/shared.lua
-- Tir d'artillerie (base) : UNE entité à poser, c'est tout. Le staff la pose en regardant vers le champ de tir ; la
-- table d'instruction apparaît là, sa pièce (le mortier du camp) à sa droite, tournée dans l'axe, et les points de
-- chute possibles sont relevés devant elle (lbdh_entrainements/server/artillerie/). [E] = choisir le niveau.
-- Poser la version du camp : lbdh_entr_arti_us (mortier américain, observateur en yards) ou lbdh_entr_arti_all
-- (mortier allemand, observateur en mètres). Menu Q > Entités > LBDH Entraînements.
-- Gardée d'une carte à l'autre par la base, sans commande. Rien d'autre à poser : ni pièce, ni cible.
-- NW2 : Piece (nom de la pièce), NPoints (points de chute possibles), Proche, Loin (m).
-- LBDH_ENTR est lu au moment de servir (jamais en tête de fichier : l'entité peut charger avant l'addon).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Tir d'artillerie"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Persistant = true
ENT.LBDH_ENTR_EstBatterie = true
ENT.LBDH_ENTR_AnnonceSeule = true     -- la batterie dit elle-même ce qu'elle a monté
ENT.LBDH_ENTR_Camp = "us"

