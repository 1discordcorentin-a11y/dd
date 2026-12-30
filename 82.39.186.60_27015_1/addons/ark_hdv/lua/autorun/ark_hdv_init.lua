-- oink.industries
-- lua source: addons/ark_hdv/lua/autorun/ark_hdv_init.lua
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

ArkHDV = ArkHDV or {}

local HDVFiles = {
    { path = "ark_hdv/sh_hdv_config.lua",    realm = "shared" },
    { path = "ark_hdv/sv_hdv_sql.lua",       realm = "server" },
    { path = "ark_hdv/sv_hdv_core.lua",      realm = "server" },
    { path = "ark_hdv/sv_hdv_history.lua",   realm = "server" },
    { path = "ark_hdv/sv_hdv_gardes.lua",    realm = "server" },
    { path = "ark_hdv/sv_hdv_net.lua",       realm = "server" },
    { path = "ark_hdv/cl_hdv_net.lua",       realm = "client" },
    { path = "ark_hdv/cl_hdv_tooltip.lua",   realm = "client" },
    { path = "ark_hdv/cl_hdv_history.lua",   realm = "client" },
    { path = "ark_hdv/cl_hdv_panel.lua",     realm = "client" },
    { path = "ark_hdv/cl_hdv_ecran.lua",     realm = "client" },
}

for _, f in ipairs(HDVFiles) do
    if f.realm == "shared" then
        if SERVER then AddCSLuaFile(f.path) end
        include(f.path)
    elseif f.realm == "server" then
        if SERVER then include(f.path) end
    elseif f.realm == "client" then
        if SERVER then
            AddCSLuaFile(f.path)
        else
            include(f.path)
        end
    end
end

print("[ArkHDV] Module HDV charge (v2.0 — historique, favoris, stats, expiration).")

