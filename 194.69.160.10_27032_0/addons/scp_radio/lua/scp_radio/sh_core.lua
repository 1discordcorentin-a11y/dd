-- oink.industries
-- lua source: addons/scp_radio/lua/scp_radio/sh_core.lua
SCPR.NET = "SCPR"
-- Serveur -> client : 0 configuration, 1 ouvrir l'éditeur, 2 retour touche (son)
-- Client -> serveur : 0 prêt, 1 enregistrer la configuration, 2 action touche (0 mic / 1 mute / 2 canal)
-- Opcode 3 : réglage d'une fréquence entière en MHz, confirmé uniquement au demandeur.

SCPR.FrequencyMin = 1
SCPR.FrequencyMax = 999
SCPR.FrequencyBits = 10
SCPR.ConfiguredChannelMax = 255

--[[ Configuration
	Cfg = { nextId, channels = { { id, name, color = {r,g,b}, all, jobs = { commande ou nom de job, ... } }, ... } }
]]
local access = {} -- [team] = { canaux accessibles }, vidé à chaque changement de config

function SCPR.SetConfig(cfg)
	SCPR.Cfg = cfg
	SCPR.ById = {}
	for _, ch in ipairs(cfg.channels) do
		ch.col = Color(ch.color[1], ch.color[2], ch.color[3])
		ch.jobset = {}
		for _, j in ipairs(ch.jobs) do ch.jobset[j] = true end
		SCPR.ById[ch.id] = ch
	end
	access = {}
end

SCPR.SetConfig(SCPR.Cfg or { nextId = 1, channels = {} })

function SCPR.HasRadio(ply)
	if not IsValid(ply) then return false end
	local cls = SCPR.Config.WeaponClass or "weapon_scpradio"
	return ply:HasWeapon(cls)
end

-- Canaux accessibles pour un joueur (mis en cache par job)
local EMPTY = {}
function SCPR.Channels(ply)
	local t = ply:Team()
	local list = access[t]
	if list then return list end

	local job = RPExtraTeams and RPExtraTeams[t]
	local cmd, name = job and job.command, job and job.name or team.GetName(t)
	list = {}
	for _, ch in ipairs(SCPR.Cfg.channels) do
		if ch.all or (cmd and ch.jobset[cmd]) or (name and ch.jobset[name]) then list[#list + 1] = ch end
	end
	if #list == 0 then list = EMPTY end
	access[t] = list
	return list
end

