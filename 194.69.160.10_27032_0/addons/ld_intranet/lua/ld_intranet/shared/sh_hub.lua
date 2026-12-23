-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_hub.lua
-- LD Intranet · hub departement (shared) · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_HUB = "ld_intranet_hub"
LD_Intranet.NET_AGENDA = "ld_intranet_agenda"
LD_Intranet.NET_ALERT_CTRL = "ld_intranet_alert_ctrl"

local floor = math.floor

--[[
True si id departement connu.
@param id string
@return boolean
]]
function LD_Intranet.IsDept(id)
	return isstring(id) and LD_Intranet.Departments[id] ~= nil
end

--[[
@param id string?
@return table dept info
]]
function LD_Intranet.GetDept(id)
	if LD_Intranet.IsDept(id) then
		return LD_Intranet.Departments[id]
	end
	return {
		id = tostring(id or "?"),
		title = tostring(id or "?"),
		short = tostring(id or "?"),
		blurb = "",
		color = Color(72, 148, 148),
	}
end

--[[
Couleur accent d'un departement (agenda).
@param id string?
@return Color
]]
function LD_Intranet.GetDeptColor(id)
	local d = LD_Intranet.GetDept(id)
	local c = d and d.color
	if istable(c) and c.r ~= nil then
		return Color(tonumber(c.r) or 72, tonumber(c.g) or 148, tonumber(c.b) or 148)
	end
	local fallback = {
		admin = Color(194, 59, 59),
		secu = Color(52, 118, 210),
		rech = Color(72, 148, 148),
		ops = Color(212, 160, 23),
		meta = Color(168, 120, 196),
	}
	return fallback[tostring(id or "")] or Color(72, 148, 148)
end

--[[
Ordre des depts pour agenda (filtres / formulaire).
@return table ids
]]
function LD_Intranet.GetAgendaDeptOrder()
	local order = LD_Intranet.AgendaDeptOrder
	if istable(order) and #order > 0 then return order end
	return LD_Intranet.DeptOrder or {}
end

--[[
Libelle jour FR pour un timestamp unix (heure reelle machine).
@param ts number
@return string
]]
function LD_Intranet.FormatAgendaDay(ts)
	ts = tonumber(ts) or 0
	local key = os.date("%Y-%m-%d", ts)
	local today = os.date("%Y-%m-%d", os.time())
	if key == today then return "Aujourd'hui" end
	local tomorrow = os.date("%Y-%m-%d", os.time() + 86400)
	if key == tomorrow then return "Demain" end
	local yesterday = os.date("%Y-%m-%d", os.time() - 86400)
	if key == yesterday then return "Hier" end
	local names = {
		[0] = "Dimanche", [1] = "Lundi", [2] = "Mardi", [3] = "Mercredi",
		[4] = "Jeudi", [5] = "Vendredi", [6] = "Samedi",
	}
	local w = tonumber(os.date("%w", ts)) or 0
	return (names[w] or "") .. " " .. os.date("%d/%m", ts)
end

--[[
Heure HH:MM.
@param ts number
@return string
]]
function LD_Intranet.FormatAgendaTime(ts)
	return os.date("%H:%M", tonumber(ts) or 0)
end

--[[
Date + heure courte.
@param ts number
@return string
]]
function LD_Intranet.FormatAgendaStamp(ts)
	return os.date("%d/%m/%Y %H:%M", tonumber(ts) or 0)
end

--[[
Parse "JJ/MM/AAAA" + "HH:MM" → unix (heure locale machine) ou nil.
@param dateStr string
@param timeStr string
@return number|nil
]]
function LD_Intranet.ParseAgendaDateTime(dateStr, timeStr)
	dateStr = string.Trim(tostring(dateStr or ""))
	timeStr = string.Trim(tostring(timeStr or ""))
	local d, m, y = string.match(dateStr, "^(%d%d?)/(%d%d?)/(%d%d%d%d)$")
	if not d then return nil end
	local hh, mm = string.match(timeStr, "^(%d%d?):(%d%d)$")
	if not hh then
		hh, mm = "0", "0"
	end
	d, m, y = tonumber(d), tonumber(m), tonumber(y)
	hh, mm = tonumber(hh), tonumber(mm)
	if not d or not m or not y or not hh or not mm then return nil end
	if m < 1 or m > 12 or d < 1 or d > 31 or hh > 23 or mm > 59 then return nil end
	return os.time({
		year = y,
		month = m,
		day = d,
		hour = hh,
		min = mm,
		sec = 0,
	})
end

--[[
Commande DarkRP du job courant (ou "").
@param ply Player
@return string
]]
function LD_Intranet.GetJobCommand(ply)
	if not IsValid(ply) then return "" end
	local t = ply:Team()
	if RPExtraTeams and RPExtraTeams[t] and RPExtraTeams[t].command then
		return tostring(RPExtraTeams[t].command)
	end
	return ""
end

--[[
Autorise la creation d'evenements agenda (clients + serveur).
@param ply Player
@return boolean
]]
function LD_Intranet.CanCreateAgenda(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.AgendaCreateAdmins and ply:IsAdmin() then return true end
	local cmd = LD_Intranet.GetJobCommand(ply)
	local allow = cfg.AgendaCreateCommands
	return istable(allow) and allow[cmd] == true
end

--[[
Autorise la suppression par l'auteur ou les gestionnaires de l'agenda.
@param ply Player
@param ev table evenement
@return boolean
]]
function LD_Intranet.CanDeleteAgenda(ply, ev)
	if not IsValid(ply) or not istable(ev) then return false end
	local author = tostring(ev.createdBy or "")
	if author ~= "" and (author == ply:SteamID64() or author == ply:SteamID()) then return true end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.AgendaCreateAdmins and ply:IsAdmin() then return true end
	return ev.source == "player" and LD_Intranet.CanCreateAgenda(ply)
end

-- Autorise l'édition d'un événement joueur (ev table) par l'Administrateur ou l'IA (ply Player).
function LD_Intranet.CanEditAgenda(ply, ev)
	if not istable(ev) or ev.source ~= "player" then return false end
	local job = LD_Intranet.GetJobCommand(ply)
	return job == "administrateur" or job == "ia"
end

--[[
Autorise la gestion des alarmes selon le grade SAM ou le métier DarkRP courant.
@param ply Player
@return boolean
]]
function LD_Intranet.CanManageAlerts(ply)
	if not IsValid(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	local groups = cfg.AlertManageGroups
	if istable(groups) and groups[ply:GetUserGroup()] == true then return true end
	local cmd = TEAM_IA ~= nil and ply:Team() == TEAM_IA and "ia" or LD_Intranet.GetJobCommand(ply)
	local allow = cfg.AlertManageCommands
	return istable(allow) and allow[cmd] == true
end

