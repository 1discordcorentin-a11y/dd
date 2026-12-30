-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken_partiel.lua
-- sh_ark_saiken_partiel.lua (25/11/2026) : charge le MODE PARTIEL de Saiken « manteau de bave » (fichiers a part : le kit valide n'est pas modifie). Banc local.
ARK_SAIKEN = ARK_SAIKEN or {}
ARK_SAIKEN.PARTIEL = ARK_SAIKEN.PARTIEL or { T_CAPE = 1.35, DUREE = 30 }
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_saiken/partiel/donnees_coque.lua")
    AddCSLuaFile("ark_saiken/partiel/cl_partiel.lua")
    include("ark_saiken/partiel/sv_partiel.lua")
else
    include("ark_saiken/partiel/cl_partiel.lua")
end

