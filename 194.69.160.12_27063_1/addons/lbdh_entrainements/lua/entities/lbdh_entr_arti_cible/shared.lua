-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti_cible/shared.lua
-- Décor d'une cible du tir d'artillerie (dépôt bâché, charrette, remorque, meule : modèles déjà sur le serveur).
-- Créé par la BATTERIE (lbdh_entr_arti_us / _all) sur le point de chute tiré au hasard, pour le temps d'un exercice
-- (ou d'un aperçu du staff), puis retiré. Il ne se pose pas à la main et n'est pas sauvegardé.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cible d'artillerie (exercice)"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Nature")
end

