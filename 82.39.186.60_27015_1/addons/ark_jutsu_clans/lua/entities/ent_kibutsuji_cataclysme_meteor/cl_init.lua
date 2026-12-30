-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_kibutsuji_cataclysme_meteor/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local HOOK_PRE = "KibutsujiCataclysmeMeteor_PreDrawSmooth"
local HOOK_POST = "KibutsujiCataclysmeMeteor_PostDrawSmooth"
if KibutsujiMeteorSmoothHooks then
    hook.Remove("PreDrawOpaqueRenderables", HOOK_PRE)
    hook.Remove("PostDrawOpaqueRenderables", HOOK_POST)
    hook.Remove("PreDrawTranslucentRenderables", HOOK_PRE .. "_Tr")
    hook.Remove("PostDrawTranslucentRenderables", HOOK_POST .. "_Tr")
    KibutsujiMeteorSmoothHooks = false
end

