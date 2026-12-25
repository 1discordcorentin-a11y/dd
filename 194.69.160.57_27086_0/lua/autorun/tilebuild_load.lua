-- oink.industries
-- lua source: lua/autorun/tilebuild_load.lua
-- Tile Build Enchanted - module loader
-- Defines the shared TileBuild table and loads the snap/render modules.
-- Splitting the snapping, vertex and rendering logic out of the stool keeps the
-- toolgun file focused on the tool flow while the grid system lives on its own.

TileBuild = TileBuild or {}

-- Try to bootstrap NikNaks early so brush-vertex snapping can detect it
-- even when addon load order is unfriendly.
if NikNaks == nil and file.Exists( "includes/modules/niknaks.lua", "LUA" ) then
	include( "includes/modules/niknaks.lua" )
end

if SERVER then

	AddCSLuaFile( "tilebuild/sh_snap.lua" )
	AddCSLuaFile( "tilebuild/cl_render.lua" )

end

include( "tilebuild/sh_snap.lua" )

if CLIENT then

	include( "tilebuild/cl_render.lua" )

end

