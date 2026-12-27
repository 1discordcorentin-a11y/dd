-- oink.industries
-- lua source: @paradox/gamemode/librairies/npc/sh_init.lua
Paradox.NPC = Paradox.NPC or {}
local NPCs = Paradox.NPC
Paradox._internalState.npc = Paradox._internalState.npc or {sessions = {}}
NPCs.Config = NPCs.Config or {maxDistance = 180}
NPCs.Definitions, NPCs.LiveEntities = NPCs.Definitions or {}, NPCs.LiveEntities or {}
NPCs.Action = {Open = 0, Update = 1, SelectChoice = 2, Close = 3}
NPCs.AdminAction = {List = 0, Spawn = 1, Delete = 2}

local MAX_ID_LENGTH, definitionsLoaded = 64, false

Paradox:RegisterNetworkedVar("NPCDefID", Paradox.Types.STRING.write, Paradox.Types.STRING.read, true)

function NPCs.Register(id, def)
assert(isstring(id) and #id <= MAX_ID_LENGTH and id:match("^[a-zA-Z_][a-zA-Z0-9_]*$"), "Paradox NPC: invalid id")
assert(istable(def) and isstring(def.name) and def.name:find("%S"), "Paradox NPC: invalid name")
assert(isstring(def.model) and def.model:find("%S"), "Paradox NPC: invalid model")
assert(istable(def.nodes) and #def.nodes > 0, "Paradox NPC: nodes must be non-empty")

for i = 1, #def.nodes do
local node = def.nodes[i]
assert(istable(node) and (isstring(node.text) or isfunction(node.text)), "Paradox NPC: invalid node #" .. i)
end

def.id, NPCs.Definitions[id] = id, def

return def
end

function NPCs.GetDef(ent) return IsValid(ent) and NPCs.Definitions[ent:Paradox_GetVar("NPCDefID")] or nil end

local function getField(ent, key)
local def = NPCs.GetDef(ent)

return def and def[key] or ""
end

function NPCs.GetDisplayName(ent) return getField(ent, "name") end

function NPCs.GetRole(ent) return getField(ent, "role") end

function NPCs.GetTheme(ent) return getField(ent, "theme") end

function NPCs.GetMaxDistance(ent, def)
local resolved = def or NPCs.GetDef(ent)

return resolved and resolved.maxDistance or NPCs.Config.maxDistance
end

function NPCs.LoadDefinitions(directory)
local gm = GM or GAMEMODE

if not directory and (not gm or not isstring(gm.FolderName)) then return NPCs.Definitions end

local isDefault, seen = directory == nil, {}
directory = directory or gm.FolderName .. "/gamemode/npcs"

for _, filename in ipairs(file.Find(directory .. "/*.lua", "LUA", "nameasc") or {}) do
local path, prev = directory .. "/" .. filename, _G.NPC
_G.NPC = {}

if SERVER then AddCSLuaFile(path) end

include(path)

local def = _G.NPC
_G.NPC = prev
assert(istable(def) and not seen[def.id], "Paradox NPC (" .. path .. "): invalid or duplicate NPC")
seen[NPCs.Register(def.id, def).id] = true
end

if isDefault then definitionsLoaded = true end

return NPCs.Definitions
end

hook.Add("PostGamemodeLoaded", "Paradox.NPC.LoadDefinitions", function()
if not definitionsLoaded then NPCs.LoadDefinitions() end
end)

if CLIENT then
local HEAD_BONE, OBB_HEAD_INSET, FALLBACK_HEAD_Z = "ValveBiped.Bip01_Head1", 8, 64

function NPCs.GetHeadPos(ent, outVec)
outVec = outVec or Vector()
local model, pos = ent:GetModel(), ent:GetPos()

if ent.paradoxHeadModel ~= model then
ent.paradoxHeadModel, ent.paradoxHeadBone = model, ent:LookupBone(HEAD_BONE)
end

local bonePos = ent.paradoxHeadBone and ent.paradoxHeadBone >= 0 and ent:GetBonePosition(ent.paradoxHeadBone)

if bonePos and bonePos:DistToSqr(pos) > 1 then
outVec:Set(bonePos)

return outVec, true
end

local obbMax = ent:OBBMaxs()
local z = obbMax and obbMax.z > OBB_HEAD_INSET and (obbMax.z - OBB_HEAD_INSET) or FALLBACK_HEAD_Z
outVec:SetUnpacked(pos.x, pos.y, pos.z + z)

return outVec, false
end
end

