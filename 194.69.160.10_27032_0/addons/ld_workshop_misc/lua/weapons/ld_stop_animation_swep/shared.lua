-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/ld_stop_animation_swep/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "ld_grab_animation_swep"
SWEP.PrintName = "Stop"
SWEP.Category = "Animations"
SWEP.Purpose = "Présenter la paume droite vers l'avant pour faire signe de s'arrêter"
SWEP.Instructions = "Clic pour lever ou baisser la main. La pose reste active en mouvement."
SWEP.Spawnable = true
SWEP.GrabPose = false

