-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_mines_champ/shared.lua
-- lbdh_entr_mines_champ : panneau du champ de mines d'exercice, posé par le staff (persistant par la base des
-- entraînements). La parcelle (largeur 8-20 m, profondeur 4-10 m) s'étend derrière le panneau.
-- LBDH_ENTR est lu au moment de servir (jamais en tête de fichier : l'entité peut se charger avant l'addon).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Champ de mines d'exercice"
ENT.Author = "LBDH"
ENT.Category = "LBDH Entraînements"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.LBDH_ENTR_Persistant = true
ENT.Modele = "models/codww2/auto/sign_mines_01.mdl"   -- LBDH PROPS PACK 3775318930

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Largeur")
    self:NetworkVar("Int", 1, "Profondeur")
    self:NetworkVar("Int", 2, "Niveau")
    self:NetworkVar("Entity", 0, "Eleve")
end

