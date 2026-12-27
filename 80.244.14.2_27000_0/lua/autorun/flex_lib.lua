-- oink.industries
-- lua source: lua/autorun/flex_lib.lua
FlexLib = FlexLib or {}
FlexLib.path = "flex_lib/"

function FlexLib:AddFile(strPath, boolInclude)	
	local files, folders = file.Find(strPath .. "*","LUA")

	for _,v in pairs(files or {}) do
		if ( boolInclude ) then
			include(strPath .. v)
		else
			AddCSLuaFile(strPath .. v)
		end
	end

	for _,v in pairs(folders or {}) do
		if ( v == "migrations" ) then continue end
		
		self:AddFile(strPath .. v .. "/", boolInclude)
	end
end

function FlexLib:Load()
	if ( SERVER ) then
		-- Load Shared Files
		self:AddFile(self.path .. "shared/", true)
		self:AddFile(self.path .. "shared/", false)

		-- Load Server Files
		self:AddFile(self.path .. "server/", true)

		-- Load Client Files
		self:AddFile(self.path .. "client/", false)
		return
	end

	-- Load Shared Files
	self:AddFile(self.path .. "shared/", true)

	-- Load Client Files
	self:AddFile(self.path .. "client/", true)
end

FlexLib:Load()
