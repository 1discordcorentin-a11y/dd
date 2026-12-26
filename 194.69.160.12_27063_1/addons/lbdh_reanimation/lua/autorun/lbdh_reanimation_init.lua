-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/autorun/lbdh_reanimation_init.lua
-- ============================================================
-- LBDH - Réanimation
-- Un coup fatal met le soldat à terre au lieu de le tuer : il rampe,
-- ne peut plus se battre, et un médecin peut le réanimer en maintenant E.
-- Sans médecin dans le délai, il succombe (le tireur garde le crédit).
--
-- Repris du "revive system" de fushaa (MWIII revive), sans la base wOS
-- DynaBase (incompatible avec la base wOS de Military Stuff 1) : les
-- animations laststand_* vivent dans l'emplacement anim_extension_mod14
-- de Military Stuff 1, comme celles du clergé dans mod13.
-- ============================================================

if SERVER then
    AddCSLuaFile("lbdh_reanimation/sh_config.lua")
    AddCSLuaFile("lbdh_reanimation/sh_soins_donnees.lua")
    AddCSLuaFile("lbdh_reanimation/sh_core.lua")
    AddCSLuaFile("lbdh_reanimation/sh_synchro.lua")
    AddCSLuaFile("lbdh_reanimation/cl_hud.lua")
    AddCSLuaFile("lbdh_reanimation/cl_corps.lua")
    AddCSLuaFile("lbdh_reanimation/cl_soins.lua")

    include("lbdh_reanimation/sh_config.lua")
    include("lbdh_reanimation/sh_soins_donnees.lua")
    include("lbdh_reanimation/sh_core.lua")
    include("lbdh_reanimation/sh_synchro.lua")
    include("lbdh_reanimation/sv_core.lua")
else
    include("lbdh_reanimation/sh_config.lua")
    include("lbdh_reanimation/sh_soins_donnees.lua")
    include("lbdh_reanimation/sh_core.lua")
    include("lbdh_reanimation/sh_synchro.lua")
    include("lbdh_reanimation/cl_hud.lua")
    include("lbdh_reanimation/cl_corps.lua")
    include("lbdh_reanimation/cl_soins.lua")
end

print("[LBDH Réanimation] Addon chargé.")

