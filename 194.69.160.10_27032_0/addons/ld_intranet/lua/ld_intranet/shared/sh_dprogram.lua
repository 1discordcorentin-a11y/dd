-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_dprogram.lua
-- LD Intranet · programme penitencier (shared)
-- Emploi du temps collectif cyclique + exceptions individuelles (medical, etc.)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_DPROGRAM = "ld_intranet_dprogram"
LD_Intranet.NET_DPROGRAM_BOARD = "ld_intranet_dprogram_board"

-- Blocs collectifs (emploi du temps site)
LD_Intranet.DProgramCycleKinds = {
	{ id = "rollcall", label = "Appel", color = { r = 148, g = 112, b = 212 } },
	{ id = "shower", label = "Douche", color = { r = 56, g = 148, b = 212 } },
	{ id = "cantine", label = "Cantine", color = { r = 212, g = 140, b = 48 } },
	{ id = "free", label = "Temps libre", color = { r = 63, g = 158, b = 110 } },
	{ id = "chore", label = "Corvée", color = { r = 200, g = 96, b = 72 } },
	{ id = "lockup", label = "Cellules", color = { r = 140, g = 148, b = 160 } },
}

-- Exceptions individuelles (hors cycle)
LD_Intranet.DProgramExceptionKinds = {
	{ id = "medical", label = "Visite médicale", color = { r = 72, g = 148, b = 148 } },
	{ id = "detention", label = "Isolement", color = { r = 194, g = 59, b = 59 } },
	-- experience : auto (staffing/live), pas d'ajout manuel
	{ id = "experience", label = "Expérience", color = { r = 52, g = 118, b = 210 }, auto = true },
	{ id = "transfer", label = "Transfert", color = { r = 200, g = 96, b = 148 } },
	{ id = "other", label = "Autre", color = { r = 140, g = 148, b = 160 } },
}

-- Compat anciens appels
LD_Intranet.DProgramKinds = LD_Intranet.DProgramExceptionKinds
LD_Intranet.DProgramSlots = {}

function LD_Intranet.CanManageDProgram(ply)
	if not LD_Intranet.IsModuleEnabled("dprogram") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.DProgramManageStems, cfg.DProgramManageAdmins)
end

function LD_Intranet.CanAssignDChore(ply)
	if not LD_Intranet.IsModuleEnabled("dprogram") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.DProgramChoreStems, cfg.DProgramManageAdmins)
end

function LD_Intranet.IsDProgramClassD(ply)
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.JobMatches and LD_Intranet.JobMatches(ply, cfg.DProgramClassDStems)
end

--[[
Jour serveur YYYYMMDD.
@return string
]]
function LD_Intranet.DProgramToday()
	return os.date("%Y%m%d", os.time())
end

--[[
Duree d'une boucle cycle (minutes reelles).
@return number
]]
function LD_Intranet.DProgramCyclePeriod()
	local cfg = LD_Intranet.Config or {}
	return math.Clamp(math.floor(tonumber(cfg.DProgramCyclePeriodMin) or 120), 30, 720)
end

--[[
Duree max d'un bloc d'action (minutes).
@return number
]]
function LD_Intranet.DProgramBlockMax()
	local cfg = LD_Intranet.Config or {}
	return math.Clamp(math.floor(tonumber(cfg.DProgramBlockMaxMin) or 20), 1, 60)
end

--[[
Minute dans la boucle courante [0, period).
Basee sur le temps serveur, pas l'horloge civile 24h.
@param ts number|nil
@return number
]]
function LD_Intranet.DProgramCycleMinute(ts)
	ts = tonumber(ts) or os.time()
	local period = LD_Intranet.DProgramCyclePeriod()
	local periodSec = period * 60
	return math.floor((ts % periodSec) / 60)
end

-- Compat anciens appels
function LD_Intranet.DProgramMinuteOfDay(ts)
	return LD_Intranet.DProgramCycleMinute(ts)
end

--[[
@param min number offset dans le cycle
@param period number|nil
@return string  ex. "+12m"
]]
function LD_Intranet.DProgramFormatMin(min, period)
	period = period or LD_Intranet.DProgramCyclePeriod()
	min = math.floor(tonumber(min) or 0)
	if period > 0 then min = min % period end
	return string.format("+%dm", min)
end

--[[
True si minute dans [start, end) (gere wrap en fin de cycle).
@param nowMin number
@param startMin number
@param endMin number
@param period number|nil
@return boolean
]]
function LD_Intranet.DProgramInWindow(nowMin, startMin, endMin, period)
	period = period or LD_Intranet.DProgramCyclePeriod()
	nowMin = math.floor(tonumber(nowMin) or 0) % period
	startMin = math.floor(tonumber(startMin) or 0) % period
	endMin = math.floor(tonumber(endMin) or 0)
	if endMin > period then endMin = period end
	if endMin == startMin then return true end
	if endMin > startMin then
		return nowMin >= startMin and nowMin < endMin
	end
	-- Wrap fin de cycle → debut
	return nowMin >= startMin or nowMin < endMin
end

local function findKind(list, id)
	id = string.lower(string.Trim(tostring(id or "")))
	for _, k in ipairs(list or {}) do
		if k.id == id then return k end
	end
	return nil
end

function LD_Intranet.GetDProgramCycleKind(id)
	return findKind(LD_Intranet.DProgramCycleKinds, id)
end

function LD_Intranet.GetDProgramExceptionKind(id)
	return findKind(LD_Intranet.DProgramExceptionKinds, id)
end

function LD_Intranet.IsDProgramCycleKind(id)
	return LD_Intranet.GetDProgramCycleKind(id) ~= nil
end

function LD_Intranet.IsDProgramExceptionKind(id)
	return LD_Intranet.GetDProgramExceptionKind(id) ~= nil
end

--[[
@param kindId string
@param isException boolean|nil
@return Color
]]
function LD_Intranet.GetDProgramKindColor(kindId, isException)
	local info = isException and LD_Intranet.GetDProgramExceptionKind(kindId)
		or LD_Intranet.GetDProgramCycleKind(kindId)
	if not info then
		info = LD_Intranet.GetDProgramExceptionKind(kindId) or LD_Intranet.GetDProgramCycleKind(kindId)
	end
	local c = info and info.color
	if istable(c) then
		return Color(
			math.Clamp(math.floor(tonumber(c.r) or 140), 0, 255),
			math.Clamp(math.floor(tonumber(c.g) or 148), 0, 255),
			math.Clamp(math.floor(tonumber(c.b) or 160), 0, 255)
		)
	end
	return Color(140, 148, 160)
end

function LD_Intranet.GetDProgramKindLabel(kindId, isException)
	local info = isException and LD_Intranet.GetDProgramExceptionKind(kindId)
		or LD_Intranet.GetDProgramCycleKind(kindId)
	if not info then
		info = LD_Intranet.GetDProgramExceptionKind(kindId) or LD_Intranet.GetDProgramCycleKind(kindId)
	end
	return (info and info.label) or tostring(kindId or "—")
end

