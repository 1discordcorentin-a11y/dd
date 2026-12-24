-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/ld_spawnpoint/shared/sh_net.lua
-- LD_SpawnPoint · noms reseau
LD_SpawnPoint = LD_SpawnPoint or {}

LD_SpawnPoint.NET = {
	Sync = "LD_SPM_Sync",
	Add = "LD_SPM_Add",
	Remove = "LD_SPM_Remove",
	Duplicate = "LD_SPM_Duplicate",
	Teleport = "LD_SPM_Teleport",
	Request = "LD_SPM_Request",
	Notify = "LD_SPM_Notify",
}

--- Serialise un point pour le net (serveur -> client).
-- @param pt table {id, kind, target, pos, ang}
function LD_SpawnPoint.WritePoint(pt)
	net.WriteUInt(pt.id or 0, 32)
	net.WriteString(pt.kind or "")
	net.WriteString(pt.target or "")
	net.WriteVector(pt.pos or vector_origin)
	net.WriteAngle(pt.ang or angle_zero)
end

--- Deserialise un point (client).
-- @return table
function LD_SpawnPoint.ReadPoint()
	return {
		id = net.ReadUInt(32),
		kind = net.ReadString(),
		target = net.ReadString(),
		pos = net.ReadVector(),
		ang = net.ReadAngle(),
	}
end

