-- oink.industries
-- lua source: addons/kvn_staff/lua/autorun/kvn_staff.lua








KvnStaff = KvnStaff or {}
KvnStaff.Version = "1.0.0"

if SERVER then



	resource.AddWorkshop("241187700")
	resource.AddWorkshop("241973005")
	AddCSLuaFile("kvn_staff/sh_staff.lua")
	AddCSLuaFile("kvn_staff/cl_staff.lua")
	include("kvn_staff/sh_staff.lua")
	include("kvn_staff/sv_staff.lua")
else
	include("kvn_staff/sh_staff.lua")
	include("kvn_staff/cl_staff.lua")
end

MsgC(Color(127, 232, 220), "[Kaven Staff] ", Color(230, 240, 238), "version " .. KvnStaff.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

