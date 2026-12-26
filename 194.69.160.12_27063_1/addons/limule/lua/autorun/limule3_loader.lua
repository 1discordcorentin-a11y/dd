-- oink.industries
-- lua source: addons/limule/lua/autorun/limule3_loader.lua
-- Limule : seul autorun de la lib. Tout le reste passe par core/sh_loader.

AddCSLuaFile("limule/core/sh_loader.lua")
include("limule/core/sh_loader.lua")

Limule.Boot()

