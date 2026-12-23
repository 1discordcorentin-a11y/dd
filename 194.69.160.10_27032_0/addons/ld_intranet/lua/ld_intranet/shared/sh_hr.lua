-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_hr.lua
-- LD Intranet · RH / fiches personnel IC (shared)
-- Warns staff OOC : hors scope (autre outil). Ici = dossiers RP uniquement.
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_HR = "ld_intranet_hr"

-- Entrees de dossier (IC)
LD_Intranet.HrKinds = {
	{ id = "note", label = "Commentaire", tone = "muted" },
	{ id = "report", label = "Signalement", tone = "warn" },
	{ id = "commend", label = "Felicitations", tone = "ok" },
	{ id = "reprimand", label = "Remarque disciplinaire", tone = "danger" },
	-- Legacy (lecture seule) — anciennement "warn" style staff
	{ id = "warn", label = "Avertissement (archive)", tone = "warn", legacy = true },
}

--[[
Info kind RH.
@param id string
@return table|nil
]]
function LD_Intranet.GetHrKind(id)
	id = string.lower(tostring(id or ""))
	for _, k in ipairs(LD_Intranet.HrKinds or {}) do
		if k.id == id then return k end
	end
	return nil
end

function LD_Intranet.GetHrKindLabel(id)
	local k = LD_Intranet.GetHrKind(id)
	return (k and k.label) or tostring(id or "—")
end

--[[
Gestion complete des fiches (synthese, blame / felicitations).
]]
function LD_Intranet.CanManageHr(ply)
	if not LD_Intranet.IsModuleEnabled("hr") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.HrManageStems, cfg.HrManageAdmins)
end

-- Autorise la lecture du dossier complet pour un métier administratif (ply Player).
function LD_Intranet.CanReadHrFile(ply)
	if not LD_Intranet.IsModuleEnabled("hr") then return false end
	local _, category = LD_Intranet.GetJobMeta(ply)
	return category == "Administratif"
end

-- Autorise les commentaires et signalements IC (ply Player).
function LD_Intranet.CanReportHr(ply)
	if not LD_Intranet.IsModuleEnabled("hr") then return false end
	if LD_Intranet.CanManageHr(ply) then return true end
	local cfg = LD_Intranet.Config or {}
	local stems = cfg.HrReportStems or cfg.HrWarnStems
	return LD_Intranet.AllowStems(ply, stems, false)
end

-- Autorise l'ouverture de l'onglet RH (ply Player).
function LD_Intranet.CanAccessHr(ply)
	return LD_Intranet.CanReadHrFile(ply) or LD_Intranet.CanReportHr(ply)
end

-- Compat anciens appels
LD_Intranet.CanWarnHr = LD_Intranet.CanReportHr

--[[
True si le kind peut etre cree (pas legacy).
]]
function LD_Intranet.IsHrCreatableKind(id)
	local k = LD_Intranet.GetHrKind(id)
	return k ~= nil and not k.legacy
end

--[[
Normalise une liste de commandes job (uniques, non vides).
@param list table|nil
@return table
]]
function LD_Intranet.NormalizeHrStems(list)
	local out, seen = {}, {}
	for _, s in ipairs(istable(list) and list or {}) do
		s = string.Trim(tostring(s or ""))
		if s ~= "" and not seen[s] then
			seen[s] = true
			out[#out + 1] = s
		end
	end
	table.sort(out, function(a, b)
		return string.lower(a) < string.lower(b)
	end)
	return out
end

