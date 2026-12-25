-- oink.industries
-- lua source: lua/autorun/glide_goblin_category.lua
AddCSLuaFile()
AddCSLuaFile( "greengoblin_v2/glider.lua" )

if CLIENT then
    list.Set( "GlideCategories", "GoblinGlider", {
        name = "Goblin Glider",
        icon = "glide/icons/helicopter.png"
    } )
end

