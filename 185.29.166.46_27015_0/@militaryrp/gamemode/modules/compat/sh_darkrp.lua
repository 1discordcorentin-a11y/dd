-- oink.industries
-- lua source: @militaryrp/gamemode/modules/compat/sh_darkrp.lua


local MRP = ParadoxMRP
local PLAYER = FindMetaTable("Player")
local compat = {formatMoney = MRP.FormatMoney}
MRP.Compat = compat

local registry, commands, categories

local function publishJobs()
local jobs = Paradox.JobsByTeam
if registry == jobs then return end


if RPExtraTeams == nil or RPExtraTeams == registry then RPExtraTeams = jobs end

registry, commands, categories = jobs, {}, {jobs = {}}
local byName = {}

for _, job in SortedPairs(jobs) do
if job.command then commands[job.command] = job end
local group = byName[job.category]

if not group then
group = {name = job.category, color = job.color, members = {}}
byName[job.category] = group
categories.jobs[#categories.jobs + 1] = group
end

group.members[#group.members + 1] = job
end
end

hook.Add("CreateTeams", "ParadoxMRP:LegacyJobs", publishJobs, POST_HOOK)
hook.Add("Initialize", "ParadoxMRP:LegacyJobs", publishJobs, PRE_HOOK)
publishJobs()

function compat.getJobByCommand(command)
publishJobs()
local job = commands[command]

return job, job and job.team
end

function compat.getCategories()
publishJobs()

return categories
end

local function getJobTable(ply)
return Paradox.JobsByTeam[ply:Team()]
end

local function isArrested(ply)
return MRP.Detention.IsJailed(ply) or MRP.Detention.IsCuffed(ply)
end

local function getDarkRPVar(ply, key, fallback)
local char = IsValid(ply) and ply:GetChar()
if not char then return fallback end
if key == "Arrested" then return isArrested(ply) end
if key == "level" then return char:GetLevel() end
if key == "money" then
if CLIENT and ply ~= LocalPlayer() then return fallback end

return char:GetMoney()
end

if key == "rpname" then
if CLIENT and ply ~= LocalPlayer() then return MRP.Identity.GetDisplayName(ply, LocalPlayer()) end

return char:GetName()
end

local job = getJobTable(ply)
if job and key == "job" then return job:GetName() end
if job and key == "salary" then return MRP.Ranks.ComputeSalary(ply, job:GetSalary()) end

return fallback
end



function compat.walletIdentity(ply)
if not IsValid(ply) or not ply:IsPlayer() or (CLIENT and ply ~= LocalPlayer()) then return end
if SERVER then
if not ply:IsFullyAuthenticated() or ply:IsBot() then return end
if not ply.paradoxUserID or ply.paradoxUserID < 1 then return end
end

local char = ply:GetChar()
if not char or char.owner ~= ply or char.id ~= ply:GetCharID() or char.id <= 0 then return end

return char
end

function compat.walletCharacter(ply)
if SERVER and not Paradox.SQL:IsReady() then return end

return compat.walletIdentity(ply)
end

local function canAfford(ply, cost)
if not isnumber(cost) or cost < 0 or cost % 1 ~= 0 then return false end

local char = compat.walletCharacter(ply)
if SERVER and char and MRP.Logistics._sv.walletBusy(char.id) then return false end

return char ~= nil and char:GetMoney() >= cost
end

PLAYER.getJobTable = PLAYER.getJobTable or getJobTable
PLAYER.isArrested = PLAYER.isArrested or isArrested
PLAYER.getDarkRPVar = PLAYER.getDarkRPVar or getDarkRPVar
PLAYER.canAfford = PLAYER.canAfford or canAfford

local properties = Paradox.Properties
if not properties then return end

local ENTITY = FindMetaTable("Entity")

local function propertySession(definition)
local state = Paradox._internalState.properties

return state and state.sessions and state.sessions[definition.id]
end

local function property(door)
if not IsValid(door) or not door.isDoor or not door:isDoor() then return end

local definition = properties.Get(door)
if not definition or properties.Definitions[definition.id] ~= definition then return end
if not istable(definition.jobs) then return end

if SERVER and #definition.jobs == 0 then
local session = propertySession(definition)
if not session or not istable(session.keys) then return end
end

return definition
end
compat.doorProperty = property


local function isKeysOwnable(door)
return property(door) ~= nil
end

local function getKeysNonOwnable(door)
local definition = property(door)

return not definition or #definition.jobs > 0
end

local function getKeysTitle(door)
local definition = property(door)

return definition and definition.name
end

local function getKeysDoorTeams(door)
local definition = property(door)
if not definition or #definition.jobs == 0 then return end

local teams = {}
for _, id in ipairs(definition.jobs) do
local job = Paradox.Jobs[id]
if job then teams[job:GetTeam()] = true end
end

return teams
end

local function occupant(door)
local definition = property(door)
if not definition or #definition.jobs > 0 or not door.CPPIGetOwner then return end

local owner = door:CPPIGetOwner()
if not IsValid(owner) or not owner:IsPlayer() or not owner:GetChar() then return end

if SERVER then

local session = propertySession(definition)
if session.owner ~= owner or session.character ~= owner:GetCharID() then return end
end

return owner
end

local function getDoorOwner(door)
local owner = occupant(door)
if CLIENT and owner ~= LocalPlayer() then return end

return owner
end

local function isKeysOwned(door)
return occupant(door) ~= nil
end

local function isMasterOwner(door, ply)
return IsValid(ply) and getDoorOwner(door) == ply
end

ENTITY.isKeysOwnable = ENTITY.isKeysOwnable or isKeysOwnable
ENTITY.getKeysNonOwnable = ENTITY.getKeysNonOwnable or getKeysNonOwnable
ENTITY.getKeysTitle = ENTITY.getKeysTitle or getKeysTitle
ENTITY.getKeysDoorTeams = ENTITY.getKeysDoorTeams or getKeysDoorTeams
ENTITY.getDoorOwner = ENTITY.getDoorOwner or getDoorOwner
ENTITY.isKeysOwned = ENTITY.isKeysOwned or isKeysOwned
ENTITY.isMasterOwner = ENTITY.isMasterOwner or isMasterOwner

ENTITY.isKeysOwnedBy = ENTITY.isKeysOwnedBy or isMasterOwner

