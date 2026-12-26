-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_boite_all/shared.lua
--[[ ENTITÉ — Boîte aux lettres · Wehrmacht (modèle FIXE)

     Deux boîtes distinctes (US et ALL) plutôt qu'une seule avec une variable
     réseau « Cote » : les systèmes de prop persistant (permaprops) ne sauvegardent
     que la CLASSE de l'entité, pas ses variables réseau. Une classe par camp = le
     bon modèle est restauré à coup sûr, sans dépendre d'une netvar. ]]--

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Boîte aux lettres · Wehrmacht"
ENT.Author    = "Courrier Militaire"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category  = "LBDH"

ENT.RenderGroup = RENDERGROUP_BOTH

