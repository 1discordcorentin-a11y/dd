-- oink.industries
-- lua source: addons/ld_papers/lua/ld_papers/shared/sh_config.lua
-- LD_Papers · config (DarkRP job.command — stems: exact ou stem_*)
LD_Papers = LD_Papers or {}

LD_Papers.Config = LD_Papers.Config or {
	-- Jobs allowed to create site Actualites
	NewsCreatorJobs = {
		-- "chefcom",
	},
	-- Jobs allowed to approve Actualites (1-step review)
	NewsApproverJobs = {
		-- "directeur",
	},
	-- Jobs allowed to create experience reports (stems)
	ReportCreatorJobs = {
		"sci",
		"superviseur",
		"assistant",
	},
	-- First validation step (peer)
	ReportPeerJobs = {
		"sci",
	},
	-- Seconde validation : superviseur, adjoints et chefs de division.
	ReportSupervisorJobs = {
		"superviseur",
		"sci_bio_08", "sci_bio_09",
		"sci_chm_08", "sci_chm_09",
		"sci_num_08", "sci_num_09",
		"sci_phy_08", "sci_phy_09",
		"sci_eng_08", "sci_eng_09",
		"sci_soc_08", "sci_soc_09",
	},
}

--[[
True si command matche stem (exact ou stem_*).
@param cmd string
@param stem string
@return boolean
]]
local function stemMatch(cmd, stem)
	cmd = string.lower(string.Trim(tostring(cmd or "")))
	stem = string.lower(string.Trim(tostring(stem or "")))
	if cmd == "" or stem == "" then return false end
	if cmd == stem then return true end
	return string.sub(cmd, 1, #stem + 1) == (stem .. "_")
end

--[[
HasJobCommand(ply, list) — matches DarkRP job.command (exact ou prefix stem_).
]]
function LD_Papers.HasJobCommand(ply, list)
	if not IsValid(ply) or not istable(list) then return false end
	if LD_Docs and LD_Docs.IsEditor and LD_Docs.IsEditor(ply) then return true end
	local jt = ply.getJobTable and ply:getJobTable()
	local cmd = jt and tostring(jt.command or "") or ""
	if cmd == "" then return false end
	for _, c in ipairs(list) do
		if stemMatch(cmd, c) then return true end
	end
	return false
end

