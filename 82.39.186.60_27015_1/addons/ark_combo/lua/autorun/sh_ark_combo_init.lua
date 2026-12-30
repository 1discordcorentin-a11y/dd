-- oink.industries
-- lua source: addons/ark_combo/lua/autorun/sh_ark_combo_init.lua
-- Arkaia — Enchaineur d'animations de combat
-- Lit les combos produits par le banc de montage et les rejoue sur le joueur.
-- Animation uniquement : aucun dégât, aucune logique de combat.

-- Rechargement manuel local : ne pas garder les états de l'ancien lecteur.
if ARK_COMBO and ARK_COMBO.Stop then
    for _, ply in ipairs(player.GetAll()) do ARK_COMBO.Stop(ply) end
end

if SERVER then
    AddCSLuaFile("ark_combo/sh_ark_combo_data.lua")
    AddCSLuaFile("ark_combo/sh_ark_combo.lua")
    AddCSLuaFile("ark_combo/cl_ark_combo.lua")
    AddCSLuaFile("ark_combo/cl_ark_combo_blend.lua")
    AddCSLuaFile("ark_combo/sh_ark_combo_m1.lua")
    AddCSLuaFile("ark_combo/sh_ark_combo_kenjutsu.lua")
    AddCSLuaFile("ark_combo/cl_ark_combo_presentation.lua")
    AddCSLuaFile("ark_combo/cl_ark_combo_guard.lua")
    AddCSLuaFile("ark_combo/cl_ark_combo_camera.lua")
end

include("ark_combo/sh_ark_combo_data.lua")
include("ark_combo/sh_ark_combo.lua")
include("ark_combo/sh_ark_combo_m1.lua")
include("ark_combo/sh_ark_combo_kenjutsu.lua")

if SERVER then
    include("ark_combo/sv_ark_combo.lua")
    include("ark_combo/sv_ark_combo_hits.lua")
else
    include("ark_combo/cl_ark_combo_blend.lua")
    include("ark_combo/cl_ark_combo.lua")
    include("ark_combo/cl_ark_combo_presentation.lua")
    include("ark_combo/cl_ark_combo_guard.lua")
    include("ark_combo/cl_ark_combo_camera.lua")
end

print("[ark_combo] lecteur fluide charge : " .. (SERVER and "serveur" or "client"))


