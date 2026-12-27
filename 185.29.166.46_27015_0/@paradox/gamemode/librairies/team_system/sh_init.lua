-- oink.industries
-- lua source: @paradox/gamemode/librairies/team_system/sh_init.lua
GM.TeamBased = true

Paradox.Jobs = Paradox.Jobs or {}
Paradox.JobsByTeam = Paradox.JobsByTeam or {}
Paradox.JobsByCapacity = Paradox.JobsByCapacity or {}

function Paradox.LoadJobs(directory)
directory = directory or (GM or GAMEMODE).FolderName .. "/gamemode/jobs"
local files = file.Find(directory .. "/*.lua", "LUA", "nameasc") or {}

local jobs, byTeam, byCapacity = {}, {}, {}
for _, filename in ipairs(files) do
local path = directory .. "/" .. filename
local previousJob = JOB
JOB = {}
include(path)
if SERVER then AddCSLuaFile(path) end
local job = JOB
JOB = previousJob

local prefix = "Paradox jobs (" .. path .. "): "
assert(istable(job), prefix .. "JOB must be a table")
assert(isstring(job.id) and #job.id <= 64 and job.id:match("^[a-zA-Z_][a-zA-Z0-9_]*$"),
prefix .. "id must be a stable Lua identifier (max 64 characters)")
assert(isnumber(job.team), prefix .. "team must be a number")
assert(isstring(job.name) and job.name:find("%S"), prefix .. "name must not be empty")
assert(isstring(job.category) and job.category:find("%S"), prefix .. "category must not be empty")
assert(istable(job.model) and #job.model > 0, prefix .. "model must be a non-empty list")
assert(job.color == nil or IsColor(job.color), prefix .. "color must be a Color")
assert(not jobs[job.id], "Paradox jobs (" .. path .. "): duplicate job id " .. job.id)
assert(not byTeam[job.team], "Paradox jobs (" .. path .. "): duplicate team " .. job.team)

setmetatable(job, Paradox.JobMeta)
jobs[job.id], byTeam[job.team] = job, job
byCapacity[#byCapacity + 1] = job
team.SetUp(job.team, job.name, job.color, true)
_G[job.id] = job.team
end

table.sort(byCapacity, function(left, right)
local a = left.max and left.max > 0 and left.max or math.huge
local b = right.max and right.max > 0 and right.max or math.huge
if a == b then return left:GetID() < right:GetID() end
return a > b
end)
Paradox.Jobs, Paradox.JobsByTeam, Paradox.JobsByCapacity = jobs, byTeam, byCapacity
return jobs
end

function GM:CreateTeams()
Paradox.LoadJobs()
end

function GM:PlayerCanJoinTeam(ply, teamId)
local job = Paradox.JobsByTeam[teamId]
if not job or not team.Joinable(teamId) or ply:InVehicle() then return false end
if ply:Team() == teamId then return true end
local max = job:GetMaxPlayers()
if max and max > 0 and team.NumPlayers(teamId) >= max then return false end

if ply.LastTeamSwitch and RealTime() - ply.LastTeamSwitch < (self.SecondsBetweenTeamSwitches or 10) then
return false
end

return true
end

