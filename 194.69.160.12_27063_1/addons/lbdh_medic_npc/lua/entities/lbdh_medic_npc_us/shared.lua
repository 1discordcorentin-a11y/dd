-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/entities/lbdh_medic_npc_us/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Poste de secours US"
ENT.Spawnable = true
ENT.AdminOnly = true   -- PNJ de base : seul le staff doit pouvoir le poser
ENT.Category = "LBDH NPC"

-- Modèle du PNJ : change-le si tu veux un autre modèle
ENT.Model = "models/combat/medic/nco/m41_s1_01.mdl"

-- Camp servi. La logique lit la CLASSE de l'entité (voir LBDH_MEDIC.Classes),
-- ce champ n'est là que pour la lisibilité.
ENT.Faction = "us"

function ENT:SetupDataTables()
    -- Disponible = aucun médecin joueur en service dans ce camp.
    self:NetworkVar("Bool", 0, "Dispo")
    self:NetworkVar("Int",  0, "Medecins")
end

