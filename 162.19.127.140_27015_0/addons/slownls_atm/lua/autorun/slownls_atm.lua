-- oink.industries
-- lua source: addons/slownls_atm/lua/autorun/slownls_atm.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

SlownLS = SlownLS or {}
SlownLS.ATM = SlownLS.ATM or {}
 
function SlownLS.ATM:AddFile(strPath,boolInclude)
	local files, folders = file.Find(strPath.."*","LUA")
    
	for _,v in pairs(files or {}) do
		if boolInclude then
			include(strPath..v)
		else
			AddCSLuaFile(strPath..v)
		end
	end

	for _,v in pairs(folders or {}) do
		self:AddFile(strPath..v.."/",boolInclude)
	end
end

function SlownLS.ATM:Load()
	if SERVER then
		-- Load Shared Files
		self:AddFile("slownls_atm/shared/",true)
		self:AddFile("slownls_atm/shared/",false)

		-- Load Server Files
		self:AddFile("slownls_atm/server/",true)

		-- Load Client Files
		self:AddFile("slownls_atm/client/",false)

		-- Load Languages Files
		self:AddFile("slownls_atm/languages/",true)
		self:AddFile("slownls_atm/languages/",false)

		return
	end

	-- Load Shared Files
	self:AddFile("slownls_atm/shared/",true)

	-- Load Client Files
	self:AddFile("slownls_atm/client/",true)

	-- Load Languages Files
	self:AddFile("slownls_atm/languages/",true)
end

SlownLS.ATM:Load()

print('SlownLS ATM loaded!')
