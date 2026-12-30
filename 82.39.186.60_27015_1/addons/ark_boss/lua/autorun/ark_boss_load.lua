-- oink.industries
-- lua source: addons/ark_boss/lua/autorun/ark_boss_load.lua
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

--
-- Chargeur manifeste ark_boss — ordre explicite, pas de file.Find.
--
-- Un boss d'ours à un point fixe : il dort, se réveille quand on l'approche ou
-- qu'on le frappe, poursuit le joueur le plus proche, et retourne dormir à son
-- ancre quand il tombe à zéro.
--
-- Il est INSENSIBLE à tout contrôle (stun, ralentissement, projection) et
-- ENCAISSE tous les types de dégâts.
--
-- ⚠ Le modèle vient d'un item workshop séparé
--   (models/toshi_arkaia/bearboss/toshi_arkaia_bearboss.mdl).
--   Tant qu'il n'est pas monté sur le serveur, le boss apparaît en ERROR.

if SERVER then
    util.AddNetworkString("ARK_BossHitScreen")   -- S->C : impact recu
end

local FILES = {
    { path = "ark_boss/sh_boss_config.lua", realm = "shared" },
    { path = "ark_boss/sv_boss_spawn.lua",  realm = "server" },
    { path = "ark_boss/cl_boss_hud.lua",    realm = "client" },
}

local function LoadFile(f)
    local ok, err
    if f.realm == "shared" then
        if SERVER then AddCSLuaFile(f.path) end
        ok, err = pcall(include, f.path)
    elseif f.realm == "client" then
        if SERVER then
            AddCSLuaFile(f.path)
        else
            ok, err = pcall(include, f.path)
        end
    elseif f.realm == "server" and SERVER then
        ok, err = pcall(include, f.path)
    else
        return
    end

    if ok == false then
        print(string.format("[ARK_BOSS] ERREUR [%s] %s : %s", f.realm, f.path, tostring(err)))
    end
end

for _, f in ipairs(FILES) do LoadFile(f) end

-- Le boss n'est jamais permaproppable : il a sa propre ancre en config, et deux
-- systèmes de pose concurrents pour un même objet, c'est la recette des
-- doublons (leçon apprise sur les coffres).
if SERVER then
    hook.Add("Initialize", "ARK_BOSS_PermaPropsGuard", function()
        if not PermaProps or not PermaProps.BlacklistPrefixes then return end
        for _, p in ipairs(PermaProps.BlacklistPrefixes) do
            if p == "ark_boss_" then return end
        end
        table.insert(PermaProps.BlacklistPrefixes, "ark_boss_")
    end)
end

if SERVER then
    hook.Add("InitPostEntity", "ARK_BOSS_Precache", function()
        local C = ARK_BOSS and ARK_BOSS.CONFIG
        if not C then return end
        util.PrecacheModel(C.Model)
        for _, snd in pairs(C.Sounds) do
            if isstring(snd) then util.PrecacheSound(snd) end
        end
        for _, set in pairs(C.AttackSounds or {}) do
            if set.swing then util.PrecacheSound(set.swing) end
            if set.hit   then util.PrecacheSound(set.hit)   end
        end
    end)
end

