-- oink.industries
-- lua source: addons/ld_hub/lua/autorun/ld_hub_init.lua
-- LD Hub · F4 site network · depends ld_ui (LDUI) · .cursor/DESIGN.md
-- NOTE: ld_hub loads before ld_ui alphabetically — client files wait for LDUI.
LD_Hub = LD_Hub or {}

local root = "ld_hub"

local SHARED = {
	"shared/sh_config.lua",
	"shared/sh_registry.lua",
}

local CLIENT_FILES = {
	"client/cl_job_transition.lua",
	"client/cl_nav.lua",
	"client/cl_home.lua",
	"client/cl_rules.lua",
	"client/cl_news.lua",
	"client/cl_jobs.lua",
	"client/cl_entities.lua",
	"client/cl_warns.lua",
	"client/cl_shell.lua",
	"client/cl_builtin.lua",
}

for _, f in ipairs(SHARED) do
	local path = root .. "/" .. f
	if SERVER then AddCSLuaFile(path) end
	include(path)
end

if SERVER then
	-- Refuse l'affectation à Raven, y compris si DarkRP force le changement.
	-- @param ply Player Joueur affecté.
	-- @param targetTeam number Identifiant du métier demandé.
	-- @return boolean|nil, string|nil Refus et motif, ou nil pour laisser DarkRP continuer.
	hook.Add("playerCanChangeTeam", "LD_Hub.RestrictRaven", function(ply, targetTeam)
		if targetTeam == TEAM_RAVEN and not ply:IsSuperAdmin() then
			return false, "Le métier Raven est réservé aux superadmins."
		end
	end)

	util.AddNetworkString("LD_Hub.JobSpawnReady")
	-- Signale le spawn apres les hooks de placement des autres addons.
	hook.Add("PlayerSpawn", "LD_Hub.JobSpawnReady", function(ply)
		timer.Simple(0, function()
			if not IsValid(ply) then return end
			net.Start("LD_Hub.JobSpawnReady")
			net.WriteUInt(ply:Team(), 16)
			net.Send(ply)
		end)
	end)
	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile(root .. "/" .. f)
	end
end

if CLIENT then
	local function includeClients(forceRoutes)
		-- Le namespace peut exister avant le chargement du theme et des composants.
		if not _G.LDUI or not LDUI.C or not isfunction(LDUI.S)
			or not isfunction(LDUI.TabBar) or not isfunction(LDUI.Frame) then return false end
		if not LD_Hub._clientsLoaded then
			LD_Hub._clientsLoaded = true
			for _, f in ipairs(CLIENT_FILES) do
				include(root .. "/" .. f)
			end
		elseif forceRoutes then
			-- Re-apply route table (drops removed tabs like settings)
			include(root .. "/client/cl_builtin.lua")
		end
		LD_Hub.Unregister("settings")
		return true
	end

	local function loadClient()
		return includeClients(false)
	end

	if not loadClient() then
		hook.Add("Think", "LD_Hub.WaitLDUI", function()
			if loadClient() then
				hook.Remove("Think", "LD_Hub.WaitLDUI")
			end
		end)
	end

	hook.Add("InitPostEntity", "LD_Hub.RefreshRoutes", function()
		timer.Simple(0, function()
			includeClients(true)
		end)
	end)
end

