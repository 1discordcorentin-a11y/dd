-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/ld_spawnpoint/shared/sh_config.lua
-- LD_SpawnPoint · config partagee
LD_SpawnPoint = LD_SpawnPoint or {}

LD_SpawnPoint.Config = LD_SpawnPoint.Config or {
	-- Distance max (unites) pour supprimer un spawn au clic droit outil
	RemoveRadius = 96,
	-- Distance HUD 3D des markers
	HudDrawDistance = 2048,
	-- Cooldown net C->S (secondes)
	NetCooldown = 0.35,
	-- Hauteur offset du wireframe / spawn (evite le sol)
	SpawnZOffset = 8,
	-- Modele wireframe de previsualisation (chemin GMod valide)
	PreviewModel = "models/player/gman_high.mdl",
	-- Rayon (unites) : autre joueur vivant = emplacement occupe
	ClearanceRadius = 48,
	-- Duree (s) de reservation apres attribution (anti pile-up multi-spawn)
	ReserveTime = 2.5,
	-- Hull joueur pour TraceHull (solide monde / props)
	HullMins = Vector(-16, -16, 0),
	HullMaxs = Vector(16, 16, 72),
	-- Decalages de secours si le point exact est bloque (unites)
	FallbackOffsets = {
		Vector(0, 0, 0),
		Vector(48, 0, 0),
		Vector(-48, 0, 0),
		Vector(0, 48, 0),
		Vector(0, -48, 0),
		Vector(48, 48, 0),
		Vector(-48, 48, 0),
		Vector(48, -48, 0),
		Vector(-48, -48, 0),
	},
}

--- Types de spawn (priorite croissante = plus prioritaire).
LD_SpawnPoint.KIND = {
	MAP = "map",
	DEFAULT = "default",
	CATEGORY = "category",
	JOB = "job",
}

--- Ordre de priorite a la selection (index 1 = plus prioritaire).
LD_SpawnPoint.PRIORITY = {
	LD_SpawnPoint.KIND.JOB,
	LD_SpawnPoint.KIND.CATEGORY,
	LD_SpawnPoint.KIND.DEFAULT,
	LD_SpawnPoint.KIND.MAP,
}

--- Libelles FR pour l'UI / outil.
LD_SpawnPoint.KindLabel = {
	job = "Metier",
	category = "Categorie",
	default = "Spawn monde",
	map = "Spawn carte",
}

--- Couleurs markers HUD (r,g,b) — pas de Color() en Paint client (tokens LDUI preferes).
LD_SpawnPoint.KindRGB = {
	job = { 194, 59, 59 },
	category = { 196, 168, 140 },
	default = { 120, 160, 200 },
	map = { 140, 140, 150 },
}

--- Verifie si le joueur peut gerer les spawns.
-- @param ply Player
-- @return boolean
function LD_SpawnPoint.CanManage(ply)
	if not IsValid(ply) then return false end
	if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
	if ply.HasPermission and ply:HasPermission("ld_spawnpoint_manage") then return true end
	return false
end

--- Retourne la commande DarkRP d'un teamId, ou nil.
-- @param teamId number
-- @return string|nil
function LD_SpawnPoint.GetJobCommand(teamId)
	if not teamId then return nil end
	if RPExtraTeams and RPExtraTeams[teamId] then
		local cmd = RPExtraTeams[teamId].command
		if isstring(cmd) and cmd ~= "" then return cmd end
	end
	return nil
end

--- Retourne le nom de categorie DarkRP d'un teamId, ou nil.
-- @param teamId number
-- @return string|nil
function LD_SpawnPoint.GetJobCategory(teamId)
	if not teamId then return nil end
	if RPExtraTeams and RPExtraTeams[teamId] then
		local cat = RPExtraTeams[teamId].category
		if isstring(cat) and cat ~= "" then return cat end
	end
	return nil
end

--- Libelle affichable pour un point (metier / categorie / type).
-- @param kind string
-- @param target string
-- @return string
function LD_SpawnPoint.FormatTarget(kind, target)
	target = tostring(target or "")
	if kind == LD_SpawnPoint.KIND.JOB then
		if RPExtraTeams then
			for _, job in pairs(RPExtraTeams) do
				if job.command == target then
					return job.name or target
				end
			end
		end
		return target ~= "" and target or "Metier inconnu"
	elseif kind == LD_SpawnPoint.KIND.CATEGORY then
		return target ~= "" and target or "Categorie"
	elseif kind == LD_SpawnPoint.KIND.DEFAULT then
		return "Spawn monde"
	elseif kind == LD_SpawnPoint.KIND.MAP then
		return "Spawn carte"
	end
	return target
end

--- Couleur RGB d'un spawn (job.color DarkRP, sinon KindRGB).
-- @param kind string
-- @param target string|nil
-- @return number r, number g, number b
function LD_SpawnPoint.GetTargetRGB(kind, target)
	target = tostring(target or "")
	if kind == LD_SpawnPoint.KIND.JOB and target ~= "" and RPExtraTeams then
		for _, job in pairs(RPExtraTeams) do
			if job.command == target then
				local col = job.color
				if istable(col) and col.r then
					return col.r, col.g, col.b
				end
				break
			end
		end
	elseif kind == LD_SpawnPoint.KIND.CATEGORY and target ~= "" then
		if DarkRP and DarkRP.getCategories then
			local cats = DarkRP.getCategories().jobs or {}
			for _, cat in pairs(cats) do
				if cat.name == target then
					local col = cat.color
					if istable(col) and col.r then
						return col.r, col.g, col.b
					end
					break
				end
			end
		end
		-- Fallback: couleur du 1er metier de la categorie
		if RPExtraTeams then
			for _, job in pairs(RPExtraTeams) do
				if job.category == target then
					local col = job.color
					if istable(col) and col.r then
						return col.r, col.g, col.b
					end
					break
				end
			end
		end
	end
	local rgb = LD_SpawnPoint.KindRGB[kind]
	if rgb then return rgb[1], rgb[2], rgb[3] end
	return 180, 180, 180
end

--- Compte les spawns caches pour un kind/target.
-- Client: ClientCache · Serveur: Cache
-- @param kind string
-- @param target string|nil
-- @return number
function LD_SpawnPoint.CountSpawns(kind, target)
	local list
	if CLIENT then
		list = LD_SpawnPoint.ClientCache
	else
		list = LD_SpawnPoint.Cache
	end
	if not list then return 0 end
	target = tostring(target or "")
	local n = 0
	for i = 1, #list do
		local pt = list[i]
		if pt.kind == kind and (target == "" or pt.target == target) then
			n = n + 1
		end
	end
	return n
end

--- Liste des metiers DarkRP {command, name, category}, triee par nom.
-- @return table[]
function LD_SpawnPoint.ListJobs()
	local out = {}
	if not RPExtraTeams then return out end
	for _, job in pairs(RPExtraTeams) do
		if isstring(job.command) and job.command ~= "" then
			out[#out + 1] = {
				command = job.command,
				name = job.name or job.command,
				category = (isstring(job.category) and job.category ~= "") and job.category or "Sans categorie",
			}
		end
	end
	table.sort(out, function(a, b) return tostring(a.name) < tostring(b.name) end)
	return out
end

--- Metiers regroupes par categorie (categories triees, jobs tries).
-- @return table[] { name=string, jobs=table[] }
function LD_SpawnPoint.ListJobsByCategory()
	local byCat = {}
	for _, j in ipairs(LD_SpawnPoint.ListJobs()) do
		local cat = j.category
		local bucket = byCat[cat]
		if not bucket then
			bucket = { name = cat, jobs = {} }
			byCat[cat] = bucket
		end
		bucket.jobs[#bucket.jobs + 1] = j
	end

	local order = LD_SpawnPoint.ListCategories()
	local seen = {}
	local out = {}
	for _, catName in ipairs(order) do
		if byCat[catName] then
			out[#out + 1] = byCat[catName]
			seen[catName] = true
		end
	end
	-- Categories absentes de DarkRP.getCategories (ex: Sans categorie)
	local extras = {}
	for catName, bucket in pairs(byCat) do
		if not seen[catName] then
			extras[#extras + 1] = bucket
		end
	end
	table.sort(extras, function(a, b) return a.name < b.name end)
	for i = 1, #extras do
		out[#out + 1] = extras[i]
	end
	return out
end

--- Liste des categories DarkRP (noms), triee.
-- @return string[]
function LD_SpawnPoint.ListCategories()
	local seen, out = {}, {}
	if DarkRP and DarkRP.getCategories then
		local cats = DarkRP.getCategories().jobs or {}
		for _, cat in pairs(cats) do
			local name = cat.name
			if isstring(name) and name ~= "" and not seen[name] then
				seen[name] = true
				out[#out + 1] = name
			end
		end
	elseif RPExtraTeams then
		for _, job in pairs(RPExtraTeams) do
			local name = job.category
			if isstring(name) and name ~= "" and not seen[name] then
				seen[name] = true
				out[#out + 1] = name
			end
		end
	end
	table.sort(out)
	return out
end

if CLIENT then
	-- Etat local immediat (RunConsoleCommand est asynchrone d'1 frame → HUD stale)
	LD_SpawnPoint._SelKind = LD_SpawnPoint._SelKind or "job"
	LD_SpawnPoint._SelTarget = LD_SpawnPoint._SelTarget or ""

	--- Lit la selection outil (source HUD / menu / preview).
	-- @return string kind, string target
	function LD_SpawnPoint.GetToolSelection()
		return LD_SpawnPoint._SelKind or "job", LD_SpawnPoint._SelTarget or ""
	end

	--- Ecrit la selection outil — sync immediate HUD + convars outil.
	-- @param kind string
	-- @param target string|nil
	function LD_SpawnPoint.SetToolSelection(kind, target)
		kind = kind or "job"
		if kind == "job" or kind == "category" then
			target = tostring(target or "")
		else
			target = ""
		end

		LD_SpawnPoint._SelKind = kind
		LD_SpawnPoint._SelTarget = target

		local cvK = GetConVar("ld_spawnpoint_kind")
		local cvT = GetConVar("ld_spawnpoint_target")
		-- Evite de re-rentrer via les callbacks cvars
		LD_SpawnPoint._SelLock = true
		if cvK and cvK:GetString() ~= kind then cvK:SetString(kind) end
		if cvT and cvT:GetString() ~= target then cvT:SetString(target) end
		LD_SpawnPoint._SelLock = false
	end

	-- Panneau Q (ComboBox liee aux convars) → maj etat local + HUD
	cvars.AddChangeCallback("ld_spawnpoint_kind", function(_, _, val)
		if LD_SpawnPoint._SelLock then return end
		LD_SpawnPoint._SelKind = val ~= "" and val or "job"
		if LD_SpawnPoint._SelKind ~= "job" and LD_SpawnPoint._SelKind ~= "category" then
			LD_SpawnPoint._SelTarget = ""
		end
	end, "LD_SpawnPoint.Kind")

	cvars.AddChangeCallback("ld_spawnpoint_target", function(_, _, val)
		if LD_SpawnPoint._SelLock then return end
		LD_SpawnPoint._SelTarget = val or ""
	end, "LD_SpawnPoint.Target")

	-- Init depuis convars une fois l'outil enregistre
	hook.Add("InitPostEntity", "LD_SpawnPoint.SelInit", function()
		local cvK = GetConVar("ld_spawnpoint_kind")
		local cvT = GetConVar("ld_spawnpoint_target")
		if cvK then LD_SpawnPoint._SelKind = cvK:GetString() end
		if cvT then LD_SpawnPoint._SelTarget = cvT:GetString() end
	end)
end

