-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_blesse_lit/shared.lua
-- ============================================================
-- LBDH - Lit du poste de secours (base), entraînement « soins »
-- Un lit reçoit un blessé PNJ à la fois (lbdh_entrainements/server/soins/).
-- Poser la version du camp : lbdh_blesse_lit_us / lbdh_blesse_lit_all (menu Q > LBDH Entraînements),
-- puis !entr_sauver pour le garder d'une carte à l'autre.
-- Déplacé de lbdh_medic_npc le 07/11 (même nom de classe).
-- ============================================================

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Lit de blessé"
ENT.Author = "LBDH"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.Category = "LBDH Entraînements"
ENT.RenderGroup = RENDERGROUP_BOTH

-- Sauvegardé par lbdh_entr_sauver / !entr_sauver et reposé au démarrage de la carte (lbdh_entrainements).
ENT.LBDH_ENTR_Persistant = true

-- Modèle par défaut (lit vide : il n'est pas dessiné).
ENT.ModeleVide = "models/player/group03/male_07.mdl"

-- Boîte de collision, assez basse pour l'enjamber.
ENT.Mins = Vector(-38, -38, 0)
ENT.Maxs = Vector(38, 38, 14)

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Occupe")
    -- 0 attend des soins, 1 en soins, 2 évacué, 3 mort
    self:NetworkVar("Int", 0, "Etat")
    self:NetworkVar("String", 0, "NomBlesse")
    self:NetworkVar("Entity", 0, "Medecin")
end

