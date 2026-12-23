-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/autorun/ckautoload.lua
include( "ckevlar/sh/ckevlarconfig.lua" )
AddCSLuaFile( "ckevlar/sh/ckevlarconfig.lua" )

local function ckLoadFiles( fdir )

	local files,dirs = file.Find( fdir.."*", "LUA" )

	for _,file in ipairs( files ) do
		if string.match( file, ".lua" ) then

			if SERVER then AddCSLuaFile( fdir..file ) end
			include( fdir..file )

		end
	end

	for _,dir in ipairs( dirs ) do
		ckLoadFiles( fdir..dir.."/" )

	end

end
ckLoadFiles( "ckevlar/" )
