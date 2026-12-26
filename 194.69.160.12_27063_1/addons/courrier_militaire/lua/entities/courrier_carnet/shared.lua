-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_carnet/shared.lua
--[[ ENTITÉ — Archives du courrier — partagé
     Prop UNIVERSEL (comme la boîte aux lettres) : chaque soldat qui appuie sur E
     y consulte SES propres archives — ses lettres classées, son journal, ses dossiers.

     NB : la classe reste « courrier_carnet » (nom historique). Seul l'affichage a
     été renommé en « Archives du courrier » ; renommer la classe casserait les
     entités déjà posées et les sauvegardes de position, sans rien changer pour
     les joueurs. ]]--

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Archives du courrier"
ENT.Author    = "Courrier Militaire"
ENT.Spawnable = true
ENT.AdminOnly = true          -- placé par les admins (menu Q > Entités > LBDH)
ENT.Category  = "LBDH"

ENT.RenderGroup = RENDERGROUP_BOTH

