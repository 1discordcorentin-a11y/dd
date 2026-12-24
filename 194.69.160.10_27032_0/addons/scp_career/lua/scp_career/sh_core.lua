-- oink.industries
-- lua source: addons/scp_career/lua/scp_career/sh_core.lua
local C = SCPC.Config

SCPC.NET = "SCPC"

-- Beta / test : ignore les deverrouillages carriere (replicated)
CreateConVar(
	"scpc_bypass_unlocks",
	"0",
	bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY),
	"Beta: allow all career jobs without unlock requirements"
)

local staffBypassGroups = {
	["Modérateur"] = true,
	senior = true,
	administrateur = true,
	responsable = true,
	superadmin = true,
}

--[[ Ignore les déverrouillages de carrière en mode bêta ou pour les grades staff autorisés.
	@param ply Player|nil (sans joueur, teste uniquement le mode bêta)
	@return boolean ]]
function SCPC.BypassUnlocks(ply)
	local cv = GetConVar("scpc_bypass_unlocks")
	if cv and cv:GetBool() then return true end
	return IsValid(ply) and staffBypassGroups[ply:GetUserGroup()] == true
end
-- Serveur -> client : 0 arbre, 1 données joueur, 2 temps, 3 ouvrir menu, 4 notification
-- Client -> serveur : 0 prêt, 1 débloquer, 2 sauvegarder l'arbre, 3 reset département

--[[ Niveaux : seuils cumulés en secondes, calculés une seule fois ]]
local thr = { 0 }
for l = 1, C.MaxLevel - 1 do
	thr[l + 1] = thr[l] + C.BaseMinutes * 60 * C.Growth ^ (l - 1)
end
SCPC.Thresholds = thr

function SCPC.LevelFromTime(t, from)
	local l = from or 1
	if thr[l] > t then l = 1 end
	while l < C.MaxLevel and t >= thr[l + 1] do l = l + 1 end
	return l
end

-- Temps (secondes) minimal pour atteindre un niveau donné
function SCPC.TimeForLevel(level)
	level = math.Clamp(math.floor(tonumber(level) or 1), 1, C.MaxLevel)
	return thr[level] or 0
end

--[[ Arbre
	Tree = {
		version = 2,
		depts  = { { id, name, color = {r,g,b}, pattern, start }, ... }       -- id = clé stable (rename ≠ perte)
		nodes  = { { id, dept, job, label, desc, x, y, cost, parents = {ids},
		             all, icon, shape, line, color = {r,g,b} | nil,
		             modelIdx, skin, bodygroups = {[id]=val} | nil  -- aperçu PM }, ... }
		nextId = n
	}
	L'index (lookups + couleurs) est séparé pour que l'arbre reste sérialisable.
	Progression joueur : dtime[dept.id] / level global depuis time total.
]]
local function ToColor(c) return Color(c[1], c[2], c[3]) end

function SCPC.BuildIndex(tree)
	local idx = { byId = {}, byJob = {}, byDept = {}, dept = {}, color = {}, ncolor = {} }
	for _, d in ipairs(tree.depts) do
		idx.dept[d.id] = d
		idx.byDept[d.id] = {}
		idx.color[d.id] = ToColor(d.color)
	end
	for _, n in ipairs(tree.nodes) do
		idx.byId[n.id] = n
		local list = idx.byDept[n.dept]
		if list then list[#list + 1] = n end
		local jobs = idx.byJob[n.job]
		if not jobs then jobs = {} idx.byJob[n.job] = jobs end
		jobs[#jobs + 1] = n
		idx.ncolor[n.id] = n.color and ToColor(n.color) or idx.color[n.dept] or color_white
	end
	return idx
end

function SCPC.SetTree(tree)
	SCPC.Tree = tree
	SCPC.Idx = SCPC.BuildIndex(tree)
end

SCPC.SetTree(SCPC.Tree or { version = 2, depts = {}, nodes = {}, nextId = 1 })

function SCPC.IsUnlocked(node, unl)
	return unl[node.id] == true or (node.cost <= 0 and #node.parents == 0)
end

-- Prérequis remplis ? (tous si node.all, sinon un seul suffit)
function SCPC.RequirementsMet(node, unl, idx)
	local parents = node.parents
	if #parents == 0 then return true end
	idx = idx or SCPC.Idx
	local any = false
	for _, pid in ipairs(parents) do
		local p = idx.byId[pid]
		if p and SCPC.IsUnlocked(p, unl) then
			any = true
			if not node.all then return true end
		elseif node.all then
			return false
		end
	end
	return any
end

--[[ Jobs DarkRP : un nœud peut viser un job par sa commande OU son nom exact ]]
local jobs
function SCPC.Job(key)
	if not jobs and RPExtraTeams and #RPExtraTeams > 0 then
		jobs = {}
		for i, j in ipairs(RPExtraTeams) do
			j.team = j.team or i
			jobs[j.name] = jobs[j.name] or j
			jobs[j.command] = j
		end
	end
	return jobs and jobs[key]
end

-- Nœuds associés à un job DarkRP (table job)
function SCPC.NodesForJob(job, idx)
	idx = idx or SCPC.Idx
	return idx.byJob[job.command] or idx.byJob[job.name]
end

--[[ Le joueur peut-il prendre ce job ? (jobs absents de l'arbre = libres)
	@param job table
	@param unl table
	@param ply Player|nil
	@return boolean ]]
function SCPC.JobAllowed(job, unl, ply)
	if SCPC.BypassUnlocks(ply) then return true end
	local nodes = SCPC.NodesForJob(job)
	if not nodes then return true end
	for _, n in ipairs(nodes) do
		if SCPC.IsUnlocked(n, unl) then return true end
	end
	return false
end

function SCPC.JobName(key)
	local j = SCPC.Job(key)
	return j and j.name or ("? " .. tostring(key))
end

function SCPC.NodeLabel(n)
	return (n.label and n.label ~= "") and n.label or SCPC.JobName(n.job)
end

function SCPC.FormatTime(s)
	s = math.max(0, math.floor(s))
	local h, m = math.floor(s / 3600), math.floor(s % 3600 / 60)
	if h > 0 then return string.format("%dh%02d", h, m) end
	return m .. " min"
end

