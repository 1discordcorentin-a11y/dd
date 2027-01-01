-- oink.industries
-- lua source: addons/lp_prometheus/lua/prometheus/customjobs.lua
local function validString(Value, MaxLength, Pattern)
	if !isstring(Value) || Value == "" || #Value > MaxLength || string.find(Value, "[%z\1-\8\11\12\14-\31\127]") then
		return false
	end
	if Pattern && !string.match(Value, Pattern) then
		return false
	end
	return true
end

local function validAssetList(Values, Legacy)
	if !istable(Values) || (!Legacy && #Values > 128) then return false end
	for _, Value in ipairs(Values) do
		if !validString(Value, 255) then return false end
	end
	return true
end

function Prometheus.ValidateCustomJobDefinition(Definition)
	if !istable(Definition) || tonumber(Definition.schema) != 2 || Definition.disabled then
		return false, "format de métier personnalisé non pris en charge"
	end
	if !validString(Definition.job_key, 64, "^customjob_%d+$") then return false, "clé de métier incorrecte" end
	if !validString(Definition.team_global, 96, "^TEAM_[A-Z0-9_]+$") then return false, "identifiant d’équipe incorrect" end
	local Legacy = Definition.legacy == true
	if !validString(Definition.name, Legacy && 65535 || 64) then return false, "nom de métier incorrect" end
	if !validString(Definition.description, Legacy && 65535 || 1024) then return false, "description incorrecte" end
	if !validString(Definition.command, Legacy && 65535 || 64, "^[A-Za-z0-9+]+$") then return false, "commande incorrecte" end
	if !validAssetList(Definition.models, Legacy) || !validAssetList(Definition.weapons, Legacy) then return false, "liste de ressources incorrecte" end

	if !istable(Definition.color) || #Definition.color != 3 then return false, "couleur incorrecte" end
	for _, Component in ipairs(Definition.color) do
		if !isnumber(Component) || Component < 0 || Component > 255 || Component != math.floor(Component) then
			return false, "couleur incorrecte"
		end
	end

	if !isnumber(Definition.max) || Definition.max < 1 || Definition.max > 128 || Definition.max != math.floor(Definition.max) then
		return false, "nombre maximal de joueurs incorrect"
	end
	if !isnumber(Definition.salary) || Definition.salary < 0 || Definition.salary > 1000000000 || Definition.salary != math.floor(Definition.salary) then
		return false, "salaire incorrect"
	end
	if !isbool(Definition.has_license) then return false, "paramètre de licence incorrect" end
	if !istable(Definition.allowed_steamids) || #Definition.allowed_steamids < 1 || #Definition.allowed_steamids > 128 then
		return false, "liste d’accès incorrecte"
	end
	for _, SteamID in ipairs(Definition.allowed_steamids) do
		if !validString(SteamID, 24, "^STEAM_[0-5]:[01]:%d+$") then return false, "identifiant Steam incorrect" end
	end

	return true
end

local function removePlaceholders()
	for Number, Job in pairs(RPExtraTeams || {}) do
		if Job == "Temp value for Prometheus" then
			RPExtraTeams[Number] = nil
		end
	end
end

function Prometheus.CreateCustomJob(Definition, DesiredTeam)
	if !DarkRP || !DarkRP.createJob then return nil, "DarkRP est indisponible" end
	local Valid, Error = Prometheus.ValidateCustomJobDefinition(Definition)
	if !Valid then return nil, Error end

	if DesiredTeam then
		while #RPExtraTeams + 1 < DesiredTeam do
			table.insert(RPExtraTeams, "Temp value for Prometheus")
		end
	end

	local Allowed = {}
	for _, SteamID in ipairs(Definition.allowed_steamids) do
		Allowed[SteamID] = true
	end

	-- DarkRP raises an error for an invalid job (a duplicate command, for
	-- example). Catch it so one bad job does not stop the delivery batch.
	local Created, Team = pcall(DarkRP.createJob, Definition.name, {
		color = Color(Definition.color[1], Definition.color[2], Definition.color[3], 255),
		model = table.Copy(Definition.models),
		description = Definition.description,
		weapons = table.Copy(Definition.weapons),
		command = Definition.command,
		max = Definition.max,
		salary = Definition.salary,
		admin = 0,
		vote = false,
		hasLicense = Definition.has_license,
		customCheck = function(Player) return IsValid(Player) && Allowed[Player:SteamID()] == true end,
		CustomCheckFailMsg = "Ce métier est réservé aux titulaires du pack correspondant. Vous n’y avez pas accès.",
		category = "Métiers de la boutique"
	})

	removePlaceholders()
	if !Created then return nil, "DarkRP a refusé le métier : " .. tostring(Team) end
	if !isnumber(Team) then return nil, "DarkRP n’a renvoyé aucun numéro d’équipe" end
	if DesiredTeam && Team != DesiredTeam then
		DarkRP.removeJob(Team)
		return nil, "le numéro d’équipe du métier ne correspond pas à celui du serveur"
	end

	_G[Definition.team_global] = Team
	return Team
end

function Prometheus.RemoveCustomJob(Definition, Team)
	if !istable(Definition) || !isnumber(Team) then return false end
	if SERVER then
		for _, Player in ipairs(team.GetPlayers(Team)) do
			Player:changeTeam(GAMEMODE.DefaultTeam, true)
		end
	end
	if DarkRP && DarkRP.removeJob then
		DarkRP.removeJob(Team)
	end
	if _G[Definition.team_global] == Team then
		_G[Definition.team_global] = nil
	end
	return true
end

