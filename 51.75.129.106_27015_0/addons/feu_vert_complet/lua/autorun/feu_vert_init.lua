-- oink.industries
-- lua source: addons/feu_vert_complet/lua/autorun/feu_vert_init.lua
AddCSLuaFile()

FeuVert = FeuVert or {}

list.Set( "GlideCategories", "FEU_VERT", {
    name = "Feu Vert",
    icon = "glide/icons/truck.png"
} )

AddCSLuaFile( "feu_vert/sh_aide.lua" )
include( "feu_vert/sh_aide.lua" )
AddCSLuaFile( "feu_vert/sh_menu.lua" )
include( "feu_vert/sh_menu.lua" )

if SERVER then
    include( "feu_vert/sv_config.lua" )
    include( "feu_vert/sv_commun.lua" )
    include( "feu_vert/sv_outils.lua" )
    include( "feu_vert/sv_treuil.lua" )
    include( "feu_vert/sv_reparation.lua" )
end

