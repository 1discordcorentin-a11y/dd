-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_web.lua




if SERVER then
	AddCSLuaFile("kvn_tel/cl_web_1.lua")
	AddCSLuaFile("kvn_tel/cl_web_2.lua")
	AddCSLuaFile("kvn_tel/cl_web_3.lua")
	AddCSLuaFile("kvn_tel/cl_web_4.lua")
	AddCSLuaFile("kvn_tel/cl_web_5.lua")
	AddCSLuaFile("kvn_tel/cl_web_6.lua")
	AddCSLuaFile("kvn_tel/cl_web_7.lua")
	return
end

KvnTel = KvnTel or {}
KvnTel.Web = {}
KvnTel.WebAttendus = 7

include("kvn_tel/cl_web_1.lua")
include("kvn_tel/cl_web_2.lua")
include("kvn_tel/cl_web_3.lua")
include("kvn_tel/cl_web_4.lua")
include("kvn_tel/cl_web_5.lua")
include("kvn_tel/cl_web_6.lua")
include("kvn_tel/cl_web_7.lua")

function KvnTel.PageHTML()
	return table.concat(KvnTel.Web)
end

