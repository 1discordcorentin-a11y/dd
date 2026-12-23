-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_budget.lua
-- LD Intranet · budget site (shared) · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_BUDGET = "ld_intranet_budget"

-- ConVars replicates (jobs DarkRP / legacy lisent encore GetConVar)
-- Persistance = SQL ; ConVars = miroir runtime pour customCheck / loadout.
CreateConVar("Budget_Entretien", "10", FCVAR_REPLICATED)
CreateConVar("Budget_Scientifique", "35", FCVAR_REPLICATED)
CreateConVar("Budget_Securite", "35", FCVAR_REPLICATED)
CreateConVar("Budget_Administration", "20", FCVAR_REPLICATED)
CreateConVar("Budget_Global", "600000000", FCVAR_REPLICATED)

--[[
Repartition budget : id hub → ConVar legacy + libelle.
Ordre d'affichage stable.
]]
-- Ordre affichage : Admin, Recherche, Operations, Securite
LD_Intranet.BudgetParts = {
	{ id = "admin", convar = "Budget_Administration", label = "Administration", short = "Admin", default = 20 },
	{ id = "rech", convar = "Budget_Scientifique", label = "Recherche", short = "Rech.", default = 35 },
	{ id = "ops", convar = "Budget_Entretien", label = "Opérations", short = "Ops", default = 10 },
	{ id = "secu", convar = "Budget_Securite", label = "Sécurité", short = "Sécu", default = 35 },
}

-- Paliers affichés dans l'intranet, par département.
-- threshold est le pourcentage du budget global ; strict = true pour un seuil strictement supérieur.
-- Conditions d'accès issues de darkrp_customthings/jobs.lua ; activation des lasers dans ld_lasers.
LD_Intranet.ScannerBudgetThreshold = 35
LD_Intranet.BudgetTiers = {
	admin = {
		{ threshold = 10, label = "Accès au poste d’avocat" },
		{ threshold = 20, label = "Accès au poste de haut conseiller" },
	},
	rech = {
		{ threshold = LD_Intranet.ScannerBudgetThreshold, label = "Activation du scanner biométrique d’identité" },
		{ threshold = 55, label = "Restriction d’accès au rôle de Classe-D contrebandier" },
	},
	ops = {
		{ threshold = 5, label = "Accès au poste de concierge" },
		{ threshold = 10, label = "Accès au poste d’unité de désinfection" },
		{ threshold = 15, label = "Accès au poste de garde robotique" },
		{ threshold = 25, strict = true, label = "Activation des lasers dans les conduits de ventilation" },
	},
	secu = {
		{ threshold = 25, label = "Accès au poste d’agent anti-émeute" },
		{ threshold = 30, label = "Accès au poste de garde d’élite" },
	},
}

-- Effets progressifs appliqués au PlayerLoadout dans jobs.lua.
LD_Intranet.BudgetEffects = {
	secu = "À l’apparition, chaque point de budget ajoute 1 point d’armure aux surveillants stagiaires, gardes, gardes corrompus, agents anti-émeute, gardes robotiques et commandants pénitentiaires.",
}

--[[
Montant formate FR (espaces milliers) + " $".
@param n number
@return string
]]
function LD_Intranet.FormatMoney(n)
	n = math.floor(tonumber(n) or 0)
	local neg = n < 0
	if neg then n = -n end
	local s = tostring(n)
	local out = ""
	while #s > 3 do
		out = " " .. string.sub(s, -3) .. out
		s = string.sub(s, 1, -4)
	end
	out = s .. out
	if neg then out = "-" .. out end
	return out .. " $"
end

--[[
Pourcentage courant d'une part (0-100), via ConVar.
@param partId string  ops|rech|secu|admin
@return number
]]
function LD_Intranet.GetBudgetPct(partId)
	partId = tostring(partId or "")
	for _, p in ipairs(LD_Intranet.BudgetParts) do
		if p.id == partId then
			local cv = GetConVar(p.convar)
			if cv then return math.Clamp(cv:GetInt(), 0, 100) end
			return tonumber(p.default) or 0
		end
	end
	return 0
end

--[[
Dotation site (IC) — ConVar miroir.
@return number
]]
function LD_Intranet.GetBudgetGlobal()
	local cv = GetConVar("Budget_Global")
	if cv then return math.max(0, cv:GetInt()) end
	local cfg = LD_Intranet.Config or {}
	return math.floor(tonumber(cfg.BudgetGlobalPool) or 600000000)
end

--[[
Snapshot local des 4 parts + global (lecture ConVars).
@return table { global, parts = { [id]=pct }, list = BudgetParts enriched }
]]
function LD_Intranet.GetBudgetSnapshot()
	local global = LD_Intranet.GetBudgetGlobal()
	local parts = {}
	local list = {}
	for _, p in ipairs(LD_Intranet.BudgetParts) do
		local pct = LD_Intranet.GetBudgetPct(p.id)
		parts[p.id] = pct
		list[#list + 1] = {
			id = p.id,
			label = p.label,
			short = p.short,
			convar = p.convar,
			pct = pct,
			amount = math.floor(global * pct / 100),
			color = LD_Intranet.GetDeptColor and LD_Intranet.GetDeptColor(p.id) or Color(72, 148, 148),
		}
	end
	return { global = global, parts = parts, list = list }
end

--[[
Autorise la modification de la repartition budget selon le metier courant.
@param ply Player
@return boolean
]]
function LD_Intranet.CanManageBudget(ply)
	if not IsValid(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	local cmd = LD_Intranet.GetJobCommand and LD_Intranet.GetJobCommand(ply) or ""
	local allow = cfg.BudgetManageCommands
	return istable(allow) and allow[cmd] == true
end

--[[
Autorise le reset du cooldown depuis l'intranet aux gestionnaires avec droits staff.
@param ply Player
@return boolean
]]
function LD_Intranet.CanClearBudgetCooldown(ply)
	if not LD_Intranet.CanManageBudget(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	if ply.HasPermission and ply:HasPermission("LD_Intranet_Budget") then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.BudgetClearCdAdmins ~= false and ply:IsAdmin() then return true end
	return false
end

--[[
Normalise 4 pourcentages pour sommer exactement 100 (clamp 0-100).
@param a number
@param b number
@param c number
@param d number
@return number, number, number, number  ou nil si invalide
]]
function LD_Intranet.NormalizeBudgetPcts(a, b, c, d)
	a = math.floor(tonumber(a) or 0)
	b = math.floor(tonumber(b) or 0)
	c = math.floor(tonumber(c) or 0)
	d = math.floor(tonumber(d) or 0)
	if a < 0 or b < 0 or c < 0 or d < 0 then return nil end
	if a > 100 or b > 100 or c > 100 or d > 100 then return nil end
	if (a + b + c + d) ~= 100 then return nil end
	return a, b, c, d
end

