-- oink.industries
-- lua source: addons/ark_voix_du_monde/lua/autorun/sh_ark_vdm_init.lua
-- Arkaia — Voix du Monde : le visuel de l'annonce
--
--  CHARGE AVANT `autorun/client/cl_vdm_annonce.lua`, qui l'appelle : GMod lit
--  `autorun/` en entier avant `autorun/client/`. La globale `ArkVDM` existe
--  donc quand l'annonce arrive.

if SERVER then
    AddCSLuaFile("ark_vdm/cl_ark_vdm_fx.lua")
    AddCSLuaFile("ark_vdm/cl_ark_vdm_hud.lua")
    return
end

include("ark_vdm/cl_ark_vdm_fx.lua")
include("ark_vdm/cl_ark_vdm_hud.lua")

