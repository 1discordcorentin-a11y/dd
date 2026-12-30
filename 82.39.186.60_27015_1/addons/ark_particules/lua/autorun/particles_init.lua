-- oink.industries
-- lua source: addons/ark_particules/lua/autorun/particles_init.lua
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

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_particules/sh_catalogue.lua")
end

local BuildParticleCatalog = include("ark_particules/sh_catalogue.lua")

ArkParticles_LoadedPCFs = ArkParticles_LoadedPCFs or {}
ArkParticles_CachedNames = ArkParticles_CachedNames or {}

local function LoadAllPCFFiles()
    local files, _ = file.Find("particles/*.pcf", "GAME")
    local newCount = 0
    for _, pcf in ipairs(files) do
        if not ArkParticles_LoadedPCFs[pcf] then
            game.AddParticles("particles/" .. pcf)
            ArkParticles_LoadedPCFs[pcf] = true
            newCount = newCount + 1
        end
    end
    if newCount == 0 then
        print("[Ark Particules] Aucun nouveau PCF à charger.")
    else
        print("[Ark Particules] " .. newCount .. " nouveau(x) PCF chargé(s).")
    end
end

function PrecacheAllParticles()
    PrecachedParticles = BuildParticleCatalog()

    local newCount = 0
    for _, name in ipairs(PrecachedParticles) do
        if not ArkParticles_CachedNames[name] then
            PrecacheParticleSystem(name)
            ArkParticles_CachedNames[name] = true
            newCount = newCount + 1
        end
    end
    if newCount == 0 then
        print("[Ark Particules] Aucune nouvelle particule à pré-cacher.")
    else
        print("[Ark Particules] " .. newCount .. " nouvelle(s) particule(s) pré-cachée(s).")
    end
end

if SERVER then
    LoadAllPCFFiles()
    PrecacheAllParticles()
end

if CLIENT then
    LoadAllPCFFiles()
    PrecacheAllParticles()
end

if SERVER then
    local spawnedParticles = {}

    concommand.Add("particle", function(ply, cmd, args)
        -- Commande de test du staff. Ouverte a tous, elle laissait tout joueur
        -- poser a volonte des emetteurs continus (des nuages de fumee qui ne
        -- s'eteignent jamais seuls) : une entite reseau par appel, et de quoi
        -- faire chuter les FPS de toute une zone.
        if not IsValid(ply) or not ply:IsAdmin() then return end
        local name = args[1]
        if not name then
            ply:ChatPrint("[Ark Particules] Utilisation : particle <nom>")
            return
        end
        if not table.HasValue(PrecachedParticles, name) then
            ply:ChatPrint("[Ark Particules] Particule inconnue : " .. name)
            return
        end

        local pos = ply:GetEyeTrace().HitPos
        local ent = ents.Create("info_particle_system")
        if not IsValid(ent) then return end

        ent:SetKeyValue("effect_name", name)
        ent:SetPos(pos)
        ent:Spawn()
        ent:Activate()
        ent:Fire("Start")

        table.insert(spawnedParticles, ent)

        ply:ChatPrint("[Ark Particules] Spawn de " .. name)
        print("[Ark Particules] " .. ply:Nick() .. " a spawné " .. name .. " à", pos)
    end)

    concommand.Add("particle_clean", function(ply)
        -- Meme porte que `particle` : ouverte a tous, elle laissait n'importe
        -- quel joueur effacer le decor pose par le staff pour un evenement.
        -- La console du serveur garde l'acces.
        if IsValid(ply) and not ply:IsAdmin() then return end
        local count = 0
        for _, ent in ipairs(spawnedParticles) do
            if IsValid(ent) then
                ent:Remove()
                count = count + 1
            end
        end
        spawnedParticles = {}
        if IsValid(ply) then
            ply:ChatPrint("[Ark Particules] " .. count .. " effets supprimés.")
        end
        print("[Ark Particules] Cleanup :", count, "particules supprimées.")
    end)
end

