-- oink.industries
-- lua source: @paradox/gamemode/librairies/team_system/sh_meta.lua
Paradox.JobMeta = Paradox.JobMeta or {}

local JOB = Paradox.JobMeta
JOB.__index = JOB

function JOB:GetID()
return self.id
end

function JOB:GetTeam()
return self.team
end

function JOB:GetName()
return self.name
end

function JOB:GetCategory()
return self.category
end

function JOB:GetModels()
return self.model
end

function JOB:GetColor()
return self.color or color_white
end

function JOB:GetCommand()
return self.command
end

function JOB:GetDescription()
return self.description or ""
end

function JOB:GetWeapons()
return self.weapons or {}
end

function JOB:GetSalary()
return self.salary or 0
end

function JOB:GetMaxPlayers()
return self.max
end

function JOB:GetHealth()
return self.health or 100
end

function JOB:GetArmor()
return self.armor or 0
end

function JOB:GetWalkSpeed()
return self.walkspeed
end

function JOB:GetRunSpeed()
return self.runspeed
end

