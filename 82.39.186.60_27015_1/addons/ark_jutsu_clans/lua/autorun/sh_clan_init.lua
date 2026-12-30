-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sh_clan_init.lua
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
    originalPrint(("[CLANS] %s"):format(message))
end

concommand.Add("ark_debug_handlers", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    print("--- ARK_JUTSU_HANDLER KEYS ---")
    if ARK_JUTSU_HANDLER then
        for k, v in pairs(ARK_JUTSU_HANDLER) do
            print("- " .. k)
        end
    else
        print("ARK_JUTSU_HANDLER is nil!")
    end
    print("------------------------------")
end)

log("Initialisation de l'addon Clans...")

if SERVER then
    util.AddNetworkString("Ark_Shika_ThreadLink")
    util.AddNetworkString("Ark_Shika_ConfuseEffect")
    util.AddNetworkString("Ark_Puppet_Attack")
    util.AddNetworkString("Ark_UzumakiMorsureSoinFX")
end

local ClansFiles = {
    { path = "config/sh_clans_config.lua", realm = "shared" },
    { path = "config/sv_clans_config.lua", realm = "server" },
    { path = "ui/cl_jutsu_clan.lua", realm = "client" },
    { path = "ui/sv_jutsu_clan.lua", realm = "server" },
}

local function loadFile(f)
    local p, r = f.path, f.realm

    if r == "shared" then
        if SERVER then AddCSLuaFile(p) end
        include(p)

    elseif r == "client" then
        if SERVER then
            AddCSLuaFile(p)
        else
            include(p)
        end

    elseif r == "server" then
        if SERVER then include(p) end
    end

    log(("Chargé : [%s] %s"):format(r, p))
end

for i = 1, #ClansFiles do
    loadFile(ClansFiles[i])
end

log("Addon Clans initialisé avec succès.")

