-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/autorun/lbdh_medic_npc_init.lua
-- ============================================================
-- LBDH - PNJ Poste de secours
--
-- Un PNJ médecin par camp (US / Allemand) qui soigne à l'appui
-- sur E, mais UNIQUEMENT tant qu'aucun médecin joueur n'est en
-- service dans ce camp. Dès qu'un medic prend son job, le PNJ
-- se ferme et les soins redeviennent du RP entre joueurs.
--
-- Entités à poser (menu Q -> LBDH NPC, staff uniquement) :
--   lbdh_medic_npc_us   -> base américaine
--   lbdh_medic_npc_all  -> base allemande
--
-- Le jeu des blessés PNJ (lits lbdh_blesse_lit_us / _all) a
-- déménagé le 07/11 dans lbdh_entrainements (module « soins »,
-- LimuleLib v3). LBDH_MEDIC.JobDe / FactionDe / EstMedecin
-- (sh_factions.lua) restent ici : il s'en sert.
-- ============================================================

if SERVER then
    AddCSLuaFile("lbdh_medic_npc/sh_config.lua")
    AddCSLuaFile("lbdh_medic_npc/sh_factions.lua")
    AddCSLuaFile("lbdh_medic_npc/cl_panneau.lua")

    include("lbdh_medic_npc/sh_config.lua")
    include("lbdh_medic_npc/sh_factions.lua")
    include("lbdh_medic_npc/sv_soins.lua")
else
    include("lbdh_medic_npc/sh_config.lua")
    include("lbdh_medic_npc/sh_factions.lua")
    include("lbdh_medic_npc/cl_panneau.lua")
end

print("[LBDH Medic NPC] Addon chargé.")

