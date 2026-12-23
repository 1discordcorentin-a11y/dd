-- oink.industries
-- lua source: addons/zeros_oilrush/lua/autorun/zrush_load.lua
include( "zrush/sh/zrush_tableregi.lua" )
AddCSLuaFile( "zrush/sh/zrush_tableregi.lua" )
print("[    ZRUSH - Initialize:    ] ".."zrush_tableregi.lua")

include( "zrush/sh/zrush_config.lua" )
AddCSLuaFile( "zrush/sh/zrush_config.lua" )
print("[    ZRUSH - Initialize:    ] ".."zrush_config.lua")

local IgnoreFileTable = {
	["zrush_config.lua"] = true,
	["zrush_tableregi.lua"] = true,
}


local function zrush_LoadAllFiles( fdir )

	local files,dirs = file.Find( fdir.."*", "LUA" )

	for _,file in ipairs( files ) do
		if string.match( file, ".lua" ) then

			if(IgnoreFileTable[file])then

			else
				print("[    ZRUSH - Initialize:    ] "..file)
				if SERVER then AddCSLuaFile( fdir..file ) end
				include( fdir..file )
			end
		end
	end

	for _,dir in ipairs( dirs ) do
		zrush_LoadAllFiles( fdir..dir.."/" )

	end

end
zrush_LoadAllFiles( "zrush_languages/" )
zrush_LoadAllFiles( "zrush/" )

