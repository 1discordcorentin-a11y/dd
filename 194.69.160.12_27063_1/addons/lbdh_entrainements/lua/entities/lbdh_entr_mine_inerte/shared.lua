-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_mine_inerte/shared.lua
-- lbdh_entr_mine_inerte : mine d'exercice INERTE (aucun explosif, aucun dégât), ou leurre déterré. Créée par le
-- serveur seulement quand l'objet est trouvé (sonde) : tant qu'une mine est enterrée, elle n'existe pas comme
-- entité, donc aucun client ne peut la voir ni la lister. Pas persistante (le jeu la crée et la retire).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mine d'exercice (inerte)"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Etat")      -- LBDH_ENTR.Mines.ETAT
    self:NetworkVar("Int", 1, "Sorte")     -- indice dans Mines.Types (ou Mines.Leurres pour un leurre)
    self:NetworkVar("Int", 2, "Numero")    -- numéro de la mine dans l'exercice
    self:NetworkVar("Entity", 0, "Eleve")
end

