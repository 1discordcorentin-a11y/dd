-- oink.industries
-- lua source: lua/melon_commander/client/cvars.lua
MelonCommander.ClientConVars = MelonCommander.ClientConVars or {}

MelonCommander.ClientConVars["TurretMode"] = CreateClientConVar("melon_commander_turret_mode", "0", false, true, "Place units as turrets", 0, 1)
MelonCommander.ClientConVars["Pathfinding"] = CreateClientConVar("melon_commander_pathfinding", "0", false, true, "Make units traverse terrain using pathfinding across navgraph", 0, 1)

function MelonCommander.GetClientConVar(name)
  return MelonCommander.ClientConVars[name]
end
