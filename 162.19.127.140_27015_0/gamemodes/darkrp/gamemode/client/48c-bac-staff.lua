-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/48c-bac-staff.lua



KAVEN.BACStaff = KAVEN.BACStaff or {}
local B = KAVEN.BACStaff
B.Ids = B.Ids or {}

net.Receive("kaven_bac_staff", function()
	for k in pairs(B.Ids) do B.Ids[k] = nil end
	for _ = 1, net.ReadUInt(8) do B.Ids[net.ReadUInt(32)] = true end
end)


function B.EstBAC(ply)
	return IsValid(ply) and B.Ids[ply:UserID()] == true
end

