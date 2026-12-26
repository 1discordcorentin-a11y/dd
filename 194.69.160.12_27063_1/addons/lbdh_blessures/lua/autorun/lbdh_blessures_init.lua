-- oink.industries
-- lua source: addons/lbdh_blessures/lua/autorun/lbdh_blessures_init.lua
-- ============================================================
-- LBDH - Système de blessures graves
-- Restriction d'armes selon les PV + hémorragie + agonie chronométrée
-- ============================================================

if SERVER then
    AddCSLuaFile("lbdh_blessures/sh_config.lua")
    AddCSLuaFile("lbdh_blessures/sh_classification.lua")
    AddCSLuaFile("lbdh_blessures/sh_agonie.lua")
    AddCSLuaFile("lbdh_blessures/cl_hud.lua")

    include("lbdh_blessures/sh_config.lua")
    include("lbdh_blessures/sh_classification.lua")
    include("lbdh_blessures/sh_agonie.lua")
    include("lbdh_blessures/sv_blessures.lua")
else
    include("lbdh_blessures/sh_config.lua")
    include("lbdh_blessures/sh_classification.lua")
    include("lbdh_blessures/sh_agonie.lua")
    include("lbdh_blessures/cl_hud.lua")
end

print("[LBDH Blessures] Addon chargé.")

