-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_posture.lua
-- LD Intranet · posture site (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_POSTURE = "ld_intranet_posture"

-- Colonnes hub Alertes (ordre d'affichage)
LD_Intranet.PostureZones = {
	{ id = "penitencier", label = "Pénitencier", blurb = "Secteur des classes D" },
	{ id = "lcz", label = "LCZ", blurb = "Zone de confinement leger" },
	{ id = "ez", label = "EZ", blurb = "Zone d'entree du site" },
	{ id = "hcz", label = "HCZ", blurb = "Zone de confinement lourd" },
	{ id = "rech", label = "Dpt. Recherche", blurb = "Laboratoires et essais" },
	{ id = "surface", label = "Surface", blurb = "Exterieur et acces site" },
}

-- Jaune = jaune franc ; Orange = orange franc
LD_Intranet.PostureLevels = {
	{ id = "green", label = "Vert", tone = "ok", desc = "Situation nominale" },
	{ id = "yellow", label = "Jaune", tone = "warn", desc = "Vigilance accrue" },
	{ id = "orange", label = "Orange", tone = "elevated", desc = "Incident en cours" },
	{ id = "red", label = "Rouge", tone = "danger", desc = "Confinement critique" },
}

--[[
True si job categorie Staff DarkRP.
@param ply Player
@return boolean
]]
function LD_Intranet.IsStaffCategoryJob(ply)
	if not IsValid(ply) then return false end
	local t = ply:Team()
	if RPExtraTeams and RPExtraTeams[t] and tostring(RPExtraTeams[t].category or "") == "Staff" then
		return true
	end
	return false
end

--[[
Managers globaux (toutes zones) : staff OOC/categorie, administrateur, IA, CS, CMD IT.
@param ply Player
@return boolean
]]
function LD_Intranet.CanManagePostureGlobal(ply)
	if not LD_Intranet.IsModuleEnabled("posture") then return false end
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.PostureManageAdmins and ply:IsAdmin() then return true end
	if LD_Intranet.IsStaffCategoryJob(ply) then return true end
	return LD_Intranet.AllowStems(ply, cfg.PostureGlobalStems, false)
end

--[[
Droit de modifier une zone precise.
@param ply Player
@param zoneId string
@return boolean
]]
function LD_Intranet.CanManagePostureZone(ply, zoneId)
	if not LD_Intranet.IsModuleEnabled("posture") then return false end
	if not IsValid(ply) then return false end
	zoneId = string.lower(tostring(zoneId or ""))
	if LD_Intranet.CanManagePostureGlobal(ply) then return true end
	local cfg = LD_Intranet.Config or {}
	if zoneId == "penitencier" then
		return LD_Intranet.AllowStems(ply, cfg.PosturePenitencierStems, false)
	end
	if zoneId == "rech" then
		return LD_Intranet.AllowStems(ply, cfg.PostureResearchStems, false)
	end
	return false
end

--[[
True si le joueur peut gerer au moins une zone.
@param ply Player
@return boolean
]]
function LD_Intranet.CanManagePosture(ply)
	if LD_Intranet.CanManagePostureGlobal(ply) then return true end
	if not IsValid(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	if LD_Intranet.AllowStems(ply, cfg.PosturePenitencierStems, false) then return true end
	if LD_Intranet.AllowStems(ply, cfg.PostureResearchStems, false) then return true end
	return false
end

--[[
@param zoneId string
@return table|nil
]]
function LD_Intranet.GetPostureZoneInfo(zoneId)
	zoneId = string.lower(tostring(zoneId or ""))
	for _, z in ipairs(LD_Intranet.PostureZones or {}) do
		if z.id == zoneId then return z end
	end
	return nil
end

--[[
@param levelId string
@return string label, string tone, string desc
]]
function LD_Intranet.GetPostureLevelInfo(levelId)
	levelId = string.lower(tostring(levelId or "green"))
	for _, l in ipairs(LD_Intranet.PostureLevels) do
		if l.id == levelId then
			return l.label, l.tone, l.desc or ""
		end
	end
	return levelId, "dim", ""
end

--[[
Couleurs distinctes : jaune franc vs orange franc.
@param levelId string
@return Color
]]
function LD_Intranet.GetPostureLevelColor(levelId)
	levelId = string.lower(tostring(levelId or "green"))
	local map = {
		green = Color(63, 158, 110),
		yellow = Color(230, 200, 40), -- jaune franc
		orange = Color(230, 110, 30), -- orange franc
		red = Color(194, 59, 59),
	}
	return map[levelId] or Color(140, 148, 160)
end

