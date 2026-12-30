-- oink.industries
-- lua source: addons/ark_missions/lua/autorun/ark_missions_init.lua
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

print("[ARK MISSIONS] Initialisation du système de missions...")

local function LoadFile(path)
    -- Sur le client, un fichier ajouté en cours de session peut ne pas encore
    -- avoir été téléchargé (AddCSLuaFile ne pousse PAS aux joueurs déjà connectés).
    -- include() planterait et casserait toute la chaîne de chargement des missions.
    -- On saute proprement (récupéré à la reconnexion) au lieu de tout casser.
    if CLIENT and not file.Exists(path, "LUA") then
        print("[ark_missions] fichier client pas encore telecharge (reconnexion requise) : " .. tostring(path))
        return
    end

    local ok, err = pcall(include, path)
    if not ok then
        ErrorNoHaltWithStack("[ark_missions] echec include " .. tostring(path) .. " : " .. tostring(err))
    end
end

local function Ark_AddCSLuaFile(file)
    if SERVER then
        AddCSLuaFile(file)
    end
end

local sharedFiles = {
    "ark_missions/sh_mission_config.lua",
    "ark_missions/sh_mission_utils.lua",
    "ark_missions/sh_mission_balance.lua",
    "ark_missions/sh_mission_reperes.lua",
    "ark_missions/sh_mission_secteurs.lua",
    "ark_missions/sh_mission_especes.lua"
}

local serverFiles = {
    "ark_missions/sv_mission_database.lua",
    "ark_missions/sv_mission_core.lua",
    "ark_missions/sv_mission_objectives.lua",
    "ark_missions/sv_mission_flag_capture.lua",
    "ark_missions/sv_mission_net.lua",
    "ark_missions/sv_mission_reperes.lua",
    "ark_missions/sv_mission_jeux.lua",
    "ark_missions/sv_mission_recits.lua",
    "ark_missions/sv_mission_terrain.lua"
}

-- cl_mission_race_hud.lua retire : un HUDPaint a chaque image pour la course
-- contre la montre, mission supprimee depuis longtemps.
local clientFiles = {
    "ark_missions/cl_mission_utils.lua",
    "ark_missions/cl_mission_net.lua",
    "ark_missions/cl_mission_board.lua",
    "ark_missions/cl_mission_tracker.lua",
    "ark_missions/cl_mission_scroll.lua",
    "ark_missions/cl_mission_menu.lua",
    "ark_missions/cl_mission_terrain.lua",
    "ark_missions/cl_mission_reperes.lua",
    "ark_missions/cl_mission_jeux.lua",
    "ark_missions/cl_mission_jeu_apprivoiser.lua"
}

for _, file in ipairs(sharedFiles) do
    Ark_AddCSLuaFile(file)
    LoadFile(file)
end

if SERVER then
    for _, file in ipairs(serverFiles) do
        LoadFile(file)
    end
end

if SERVER then
    for _, file in ipairs(clientFiles) do
        Ark_AddCSLuaFile(file)
    end
elseif CLIENT then
    for _, file in ipairs(clientFiles) do
        LoadFile(file)
    end
end

if SERVER then
    print("[ARK MISSIONS] ✓ Système de missions chargé côté serveur")
    print("[ARK MISSIONS] ✓ " .. table.Count(ARK_MISSIONS.Config or {}) .. " missions configurées")
elseif CLIENT then
    print("[ARK MISSIONS] ✓ Système de missions chargé côté client")
end

