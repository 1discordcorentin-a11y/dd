-- oink.industries
-- lua source: addons/ark_voice/lua/autorun/ark_voiceinit.lua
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

local originalPrint = _G.print
local function log(message)
    originalPrint(string.format("[ARK - VOICE] %s", message))
end

log("Initialisation...")

local VoiceFiles = {
    {path = "ark_voice/sv_voice.lua", realm = "server"},
    {path = "ark_voice/cl_voice.lua", realm = "client"},
    {path = "ark_voice/cl_voice_binds.lua", realm = "client"},

}

local function loadFile(file)

    if not file.path or not file.realm then
        log(string.format("Fichier invalide dans la liste, ignoré : path ou realm manquant."))
        return
    end

    if file.realm == "shared" then
        include(file.path)
        if SERVER then AddCSLuaFile(file.path) end
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        elseif CLIENT then
            include(file.path)
        end
    elseif file.realm == "server" and SERVER then
        include(file.path)
    end
    log(string.format("Chargé : [%s] %s", file.realm, file.path))
end

for _, file in ipairs(VoiceFiles) do
    loadFile(file)
end

log("Addon VOICE initialisé.")

