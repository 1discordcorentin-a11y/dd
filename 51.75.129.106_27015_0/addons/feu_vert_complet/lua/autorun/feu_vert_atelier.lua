-- oink.industries
-- lua source: addons/feu_vert_complet/lua/autorun/feu_vert_atelier.lua
FVA = FVA or {}

local function Charger( nom )
    local chemin = "feu_vert_atelier/" .. nom
    local prefixe = string.sub( nom, 1, 3 )
    if prefixe == "sh_" or prefixe == "cl_" then
        if SERVER then AddCSLuaFile( chemin ) end
    end
    if prefixe == "sh_" or ( prefixe == "sv_" and SERVER ) or ( prefixe == "cl_" and CLIENT ) then
        include( chemin )
    end
end

Charger( "sh_config.lua" )
Charger( "sh_commun.lua" )
Charger( "sv_atelier.lua" )
Charger( "sv_peinture.lua" )
Charger( "cl_logo.lua" )
Charger( "cl_menu.lua" )
Charger( "cl_couleur.lua" )
Charger( "sh_assistance.lua" )
Charger( "sh_mallette.lua" )
Charger( "sh_carrosserie.lua" )
Charger( "sh_entretien.lua" )
Charger( "cl_moteur3d.lua" )

