-- oink.industries
-- lua source: addons/ark_luge/lua/autorun/sh_ark_luge_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Course de luge du festival : chargement. Réglages dans ark_luge/sh_config.lua, tracés dans ark_luge/sh_trace.lua,
-- conduite dans ark_luge/sh_glisse.lua, commandes du staff dans sam/modules/ark_sam_luge.lua.

local PARTAGES = { "sh_config", "sh_trace", "sh_pistes", "sh_glisse", "sh_kart", "sh_patins" }
local CLIENTS = { "cl_commun", "cl_course", "cl_luge", "cl_camera", "cl_hud", "cl_comptoir", "cl_mj", "cl_decor", "cl_podium", "cl_patins", "cl_kart" }
local SERVEURS = { "sv_argent", "sv_etat", "sv_kart", "sv_course", "sv_regles", "sv_suivi", "sv_reseau", "sv_stand", "sv_robots", "sv_patins", "sv_auto" }

local function Chemin(n) return "ark_luge/" .. n .. ".lua" end

for _, n in ipairs(PARTAGES) do
    if SERVER then AddCSLuaFile(Chemin(n)) end
    include(Chemin(n))
end
for _, n in ipairs(CLIENTS) do
    if SERVER then AddCSLuaFile(Chemin(n)) else include(Chemin(n)) end
end
if SERVER then
    for _, n in ipairs(SERVEURS) do include(Chemin(n)) end
end

