-- oink.industries
-- lua source: addons/ark_battle/lua/autorun/sh_ark_battle_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Jeu du soir à cartes : chargement. Le nom du jeu est dans ark_battle/sh_config.lua, les commandes du staff dans
-- sam/modules/ark_sam_battle.lua, l'outil de pose dans weapons/ark_battle_outil.lua.

local PARTAGES = { "sh_config", "sh_cartes" }
local CLIENTS = { "cl_commun", "cl_hud", "cl_offre", "cl_intro", "cl_pages", "cl_tab", "cl_fin", "cl_outil", "cl_aura" }
local SERVEURS = { "sv_plafonds", "sv_xp", "sv_offres", "sv_effets", "sv_participants", "sv_elimination", "sv_regles",
    "sv_points", "sv_reseau", "sv_moteur", "sv_panel", "sv_recompenses", "sv_horaire", "sv_robots", "sv_aura" }

local function Chemin(n) return "ark_battle/" .. n .. ".lua" end
local function Existe(n) return file.Exists(Chemin(n), "LUA") end

for _, n in ipairs(PARTAGES) do
    if SERVER then AddCSLuaFile(Chemin(n)) end
    include(Chemin(n))
end

for _, n in ipairs(CLIENTS) do
    if SERVER then
        if Existe(n) then AddCSLuaFile(Chemin(n)) end
    elseif Existe(n) then
        include(Chemin(n))
    end
end

if SERVER then
    for _, n in ipairs(SERVEURS) do if Existe(n) then include(Chemin(n)) end end
    for _, n in ipairs(file.Find("ark_battle/cartes/sv_*.lua", "LUA")) do include("ark_battle/cartes/" .. n) end
    if ARK_BATTLE.EnregistrerPanel then ARK_BATTLE.EnregistrerPanel() end      -- une fois les cartes connues
end

