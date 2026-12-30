-- oink.industries
-- lua source: addons/ark_minato/lua/autorun/sh_ark_aa_init.lua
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

ARK_AA = ARK_AA or {}

ARK_AA.SYSTEMES_PRECACHE = ARK_AA.SYSTEMES_PRECACHE or {}
function ARK_AA.PrecacheSysteme(s)
    if SERVER or not isstring(s) or s == "" or ARK_AA.SYSTEMES_PRECACHE[s] then return end
    ARK_AA.SYSTEMES_PRECACHE[s] = true
    if ARK_AA.PrecachePret then PrecacheParticleSystem(s) end
end
if CLIENT then
    hook.Add("InitPostEntity", "ArkAA_Precache", function()
        ARK_AA.PrecachePret = true
        for s in pairs(ARK_AA.SYSTEMES_PRECACHE) do PrecacheParticleSystem(s) end
    end)
end

local function Partage(f)
    if SERVER then AddCSLuaFile(f) end
    include(f)
end

Partage("ark_aa/sh_ark_aa_config.lua")
Partage("ark_aa/sh_ark_aa_durees_ref.lua")
Partage("ark_aa/sh_ark_aa_anim.lua")
Partage("ark_aa/sh_ark_aa_mouvement.lua")
Partage("ark_aa/sh_ark_aa_minato_config.lua")

if SERVER then
    AddCSLuaFile("ark_aa/cl_ark_aa_fx.lua")
else
    include("ark_aa/cl_ark_aa_fx.lua")
end

if SERVER then

    include("ark_aa/sh_ark_aa_donnees.lua")
    include("ark_aa/sh_ark_aa_minato.lua")
    include("ark_aa/sv_ark_aa.lua")
end

