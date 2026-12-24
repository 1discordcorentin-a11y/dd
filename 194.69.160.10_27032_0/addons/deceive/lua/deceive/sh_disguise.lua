-- oink.industries
-- lua source: addons/deceive/lua/deceive/sh_disguise.lua

local PLAYER = FindMetaTable("Player")

deceive.PLAYER = deceive.PLAYER or {}
if deceive.Config then
	if deceive.Config.FakeName then
		deceive.PLAYER.Name = deceive.PLAYER.Name or PLAYER.Name
	end
	if deceive.Config.FakeJob then
		deceive.PLAYER.Team = deceive.PLAYER.Team or PLAYER.Team
		if DarkRP then
			deceive.PLAYER.getJobTable = deceive.PLAYER.getJobTable or PLAYER.getJobTable
			deceive.PLAYER.getDarkRPVar = deceive.PLAYER.getDarkRPVar or PLAYER.getDarkRPVar
		end
	end
	if deceive.Config.FakeModelColor then
		deceive.PLAYER.GetPlayerColor = deceive.PLAYER.GetPlayerColor or PLAYER.GetPlayerColor
	end
end

local manualOverride = {
	getDarkRPVar = true,
	getJobTable = true,
	Team = true
}
local ignoreLPlayer = {
	GetPlayerColor = true
}

-- Renvoie la fiche du métier réel pour un joueur valide, si elle existe.
function deceive.GetRealJob(ply)
	local getTeam = deceive.PLAYER.Team or PLAYER.Team
	return RPExtraTeams and RPExtraTeams[getTeam(ply)]
end

-- Indique si une fiche de métier est autorisée par la liste configurée.
function deceive.IsJobAllowed(job, allowedJobs)
	return job ~= nil and (not allowedJobs or table.HasValue(allowedJobs, job.name))
end

-- Indique si la classe d'entité (chaîne) donne accès au catalogue d'uniformes.
function deceive.SupportsUniforms(class)
	return class == "swep_disguise_briefcase" or class == "sent_disguise_drawer"
		or class == "sent_disguise_crate" or class == "bodyman_closet"
end

-- Vérifie la distance entre un joueur et une armoire ou un kit valides.
function deceive.IsInDisguiseRange(ply, source)
	local class = source:GetClass()
	if class == "bodyman_closet" then
		local eyes = ply:EyePos()
		local trace = ply:GetEyeTrace()
		local point = trace.Entity == source and trace.HitPos or source:NearestPoint(eyes)
		return eyes:DistToSqr(point) <= 128 * 128
	end

	if class == "sent_disguise_drawer" or class == "sent_disguise_crate" then
		local eyes = ply:EyePos()
		return eyes:DistToSqr(source:NearestPoint(eyes)) < 95 * 95
	end

	return ply:GetPos():DistToSqr(source:GetPos()) < 95 * 95
end

-- Renvoie la fiche et le modèle par défaut d'un uniforme autorisé (teamID : nombre).
function deceive.GetUniform(teamID)
	local job = RPExtraTeams and RPExtraTeams[teamID]
	local allowed = deceive.Config.NoDisguiseIntoJobs
	if not allowed or not deceive.Config.FakeModel or not deceive.IsJobAllowed(job, allowed) then return end

	local model = istable(job.model) and job.model[1] or job.model
	if isstring(model) and model ~= "" then return job, model end
end

-- Applique les variantes par défaut de la fiche (ent : joueur ou modèle d'aperçu, job : table).
function deceive.ApplyUniformAppearance(ent, job)
	ent:SetSkin(istable(job.skins) and job.skins[1] or 0)
	for _, group in ipairs(ent:GetBodyGroups()) do
		local choices = job.bodygroups and job.bodygroups[group.name]
		ent:SetBodygroup(group.id, istable(choices) and choices[1] or 0)
	end
end

for k, v in next, deceive.PLAYER do
	if not manualOverride[k] then
		PLAYER[k] = function(self, ignore)
            if IsValid(self.Disguised) and not ignore then
				return deceive.PLAYER[k](self.Disguised, true)
			end
			return deceive.PLAYER[k](self)
		end
	end
end

if deceive.Config and deceive.Config.FakeName then
	PLAYER.GetName = PLAYER.Name
	PLAYER.Nick = PLAYER.Name
end

if DarkRP and deceive.Config and deceive.Config.FakeJob then
	local whitelist = {
		job = true
	}
	function PLAYER:getDarkRPVar(varName, ignore)
		if CLIENT and varName == "job" and not ignore and self.Deceive_UniformTeam then
			local uniform = RPExtraTeams[self.Deceive_UniformTeam]
			if uniform then return uniform.name end
		end
		if whitelist[varName] and IsValid(self.Disguised) and not ignore then
			local val = varName == "job" and RPExtraTeams[self.Disguised_Team].name or deceive.PLAYER.getDarkRPVar(self.Disguised, varName)
			return val
		end
		return deceive.PLAYER.getDarkRPVar(self, varName)
	end
	function PLAYER:getJobTable(ignore)
		local actualJobTable = deceive.PLAYER.getJobTable(self)
		if SERVER then return actualJobTable end

		if IsValid(self.Disguised) and not ignore then
			local val = table.Copy(RPExtraTeams[self.Disguised_Team])
			local realJob = deceive.GetRealJob(self)
			val.weapons = realJob and realJob.weapons or {}
			return val
		end

		return actualJobTable
	end
	function PLAYER:Team(ignore)
		if self.Disguised_Team then
			if CLIENT then
				return self.Disguised_Team
			elseif SERVER then
				return deceive.PLAYER.Team(self), self.Disguised_Team
				-- We abuse the fact that functions can implicitly provide more than 1 argument to a function call as return values
				-- example: team.GetColor usually only takes one argument, so people only provide one.
				-- When you do team.GetColor(ply:Team()), if the player is disguised, it actually supplies two values...
				-- I overwrite team.GetColor to use that 2nd value if provided.
				-- Unless people decide to assign the team to a value before using it with that function... Let's hope they don't.
			end
		else
			return deceive.PLAYER.Team(self)
		end
	end
end

