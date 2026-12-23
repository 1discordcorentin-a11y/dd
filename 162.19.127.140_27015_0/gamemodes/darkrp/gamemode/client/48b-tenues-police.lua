-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/48b-tenues-police.lua








local GENDARMERIE = {
	["Chapeau"] = { 0, 1, 2, 3, 4 },
	["Gilet par Balle"] = { 0, 3 },
}
local GIGN_VERROUS = { ["Specials"] = true }

local GENDARMERIE_PSIG = {
	["Chapeau"] = { 0, 1, 2, 3, 4 },
	["Gilet par Balle"] = { 0, 2 },
}

local function equipe(nom) return isnumber(_G[nom]) and _G[nom] or nil end

local function regler()
	local ply = LocalPlayer()
	if not IsValid(ply) or not RPExtraTeams then return end
	local e = ply:Team()
	local job = RPExtraTeams[e]
	if not job then return end
	local m = string.lower(ply:GetModel() or "")
	if (e == equipe("TEAM_POLICE") or e == equipe("TEAM_COMMISSAIRE")) and string.find(m, "models/player/eliot/gendmod_", 1, true) then
		job.skins = {}
		job.bodygroups = GENDARMERIE
	elseif e == equipe("TEAM_PSIG") and string.find(m, "models/player/eliot/gendmod_", 1, true) then
		job.skins = {}
		job.bodygroups = GENDARMERIE_PSIG
	elseif (e == equipe("TEAM_GIPN") or e == equipe("TEAM_COLONEL_GIGN") or e == equipe("TEAM_PSIG"))
		and (m == "models/atuvi/nypd_swat_06.mdl" or string.find(m, "models/kaven/psig/", 1, true)) then

		local t = {}
		for _, bg in ipairs(ply:GetBodyGroups() or {}) do
			if isstring(bg.name) and not GIGN_VERROUS[bg.name] and istable(bg.submodels) and table.Count(bg.submodels) > 1 then
				local l = {}
				for k in pairs(bg.submodels) do l[#l + 1] = k end
				table.sort(l)
				t[bg.name] = l
			end
		end
		job.skins = nil
		job.bodygroups = t
	end
end


local function envelopper()
	local BM = BODYMAN
	if not (BM and isfunction(BM.RefreshAppearanceMenu)) or BM.KvnTenues then return end
	BM.KvnTenues = true
	local origine = BM.RefreshAppearanceMenu
	BM.RefreshAppearanceMenu = function(self, ...)
		regler()
		return origine(self, ...)
	end
end
envelopper()
hook.Add("InitPostEntity", "kaven_tenues_police", envelopper)

