-- oink.industries
-- lua source: addons/scp_keycards/lua/scp_keycards/sh_core.lua
--[[-------------------------------------------------------------------------
	SCP Keycards - Shared helpers
---------------------------------------------------------------------------]]
SCPKC = SCPKC or {}

local Cfg = SCPKC.Config
-- NW pour le client (HUD). Autorité serveur = SCPKC.Registry[mapID]
local NW_CFG = "scpkc_cfg"
local NW_LEVEL = "scpkc_level"
local NW_TITLE = "scpkc_title"
local NW_ACCREDS = "scpkc_accreds"
local NW_HACKBLOCK = "scpkc_hackblock"

-- Serveur: mapCreationID → true (boutons protégés)
SCPKC.Registry = SCPKC.Registry or {}
-- mapCreationID → mapCreationID du bouton jumeau (autre côté, paire exacte)
SCPKC.TwinOf = SCPKC.TwinOf or {}
-- Porte mapID → bouton d'accès mapID (portes pilotées par un bouton lock)
SCPKC.DoorToAccess = SCPKC.DoorToAccess or {}
-- Lecteur mapID → ensemble de ses vantaux (y compris les passages à plusieurs lecteurs).
SCPKC.DoorLinksByReader = SCPKC.DoorLinksByReader or {}

local BUTTON_CLASSES = { "func_button", "func_rot_button" }
local NW_TWIN = "scpkc_twin"
local NW_DOOR_SRC = "scpkc_door_src"

function SCPKC.IsCompatibleClass(class)
	return Cfg.AvailableClasses[class] == true
end

function SCPKC.IsButtonClass(class)
	return class == "func_button" or class == "func_rot_button"
end

function SCPKC.IsDoorClass(class)
	local doors = Cfg.DoorClasses
	return doors and doors[class] == true
end

-- Côté client, les brushes (func_button…) apparaissent souvent comme ça
function SCPKC.IsClientBrushProxy(class)
	return class == "class C_BaseEntity" or class == "class C_BaseToggle"
end

function SCPKC.GetMapKey(ent)
	if not IsValid(ent) then return nil end
	local id = ent:MapCreationID()
	if not isnumber(id) or id < 0 then return nil end
	return id
end

-- Comme Guth: NWInt défaut -1 = libre / non configuré
function SCPKC.GetRawLevel(ent)
	if not IsValid(ent) then return -1 end
	return ent:GetNWInt(NW_LEVEL, -1)
end

function SCPKC.GetLevel(ent)
	if not IsValid(ent) then return -1 end
	if not SCPKC.IsConfigured(ent) then return -1 end
	return ent:GetNWInt(NW_LEVEL, 0)
end

function SCPKC.GetTitle(ent)
	if not IsValid(ent) then return "" end
	return ent:GetNWString(NW_TITLE, "")
end

function SCPKC.GetAccredsRaw(ent)
	if not IsValid(ent) then return "" end
	return ent:GetNWString(NW_ACCREDS, "")
end

function SCPKC.GetAccredsList(ent)
	local raw = SCPKC.GetAccredsRaw(ent)
	if raw == "" then return {} end
	return string.Explode(",", raw, false)
end

function SCPKC.GetAccredsSet(ent)
	local set = {}
	for _, id in ipairs(SCPKC.GetAccredsList(ent)) do
		if id ~= "" then set[id] = true end
	end
	return set
end

function SCPKC.IsHackBlocked(ent)
	if not IsValid(ent) then return false end
	return ent:GetNWBool(NW_HACKBLOCK, false)
end

-- Durée de piratage = temps LVL (+ override) + somme des hackTime d'accréds
function SCPKC.GetHackDuration(ent)
	if not IsValid(ent) or not SCPKC.IsConfigured(ent) then return 0 end
	local cfg = SCPKC.Config or {}
	local level = math.max(0, SCPKC.GetLevel(ent) or 0)
	local perLvl = tonumber(cfg.HackTimePerLevel) or 5
	local perAccFallback = tonumber(cfg.HackTimePerAccred) or 5
	local byLevel = cfg.HackTimeByLevel
	local duration = (istable(byLevel) and tonumber(byLevel[level])) or (perLvl * level)

	for _, id in ipairs(SCPKC.GetAccredsList(ent)) do
		if id ~= "" then
			local def = SCPKC.AccredById and SCPKC.AccredById[id]
			local add = def and tonumber(def.hackTime) or perAccFallback
			duration = duration + math.max(0, add)
		end
	end

	return duration
end

-- Protégé si registre OU NW (comme Guth lit NWInt LVL) — évite desync HUD/serveur
function SCPKC.IsConfigured(ent)
	if not IsValid(ent) then return false end
	local key = SCPKC.GetMapKey(ent)
	if SERVER and key ~= nil and SCPKC.Registry[key] == true then
		return true
	end
	-- Guth-style: le NW posé par Apply/Load fait foi (HUD et gate alignés)
	return ent:GetNWBool(NW_CFG, false) and ent:GetNWInt(NW_LEVEL, -1) >= 0
end

function SCPKC.EncodeAccreds(listOrSet)
	if not listOrSet then return "" end
	local out = {}
	if listOrSet[1] ~= nil then
		for _, id in ipairs(listOrSet) do
			if id and id ~= "" and SCPKC.AccredById[id] then
				out[#out + 1] = id
			end
		end
	else
		for id, on in pairs(listOrSet) do
			if on and SCPKC.AccredById[id] then
				out[#out + 1] = id
			end
		end
		table.sort(out)
	end
	return table.concat(out, ",")
end

function SCPKC.FormatAccreds(ent)
	local list = SCPKC.GetAccredsList(ent)
	if #list == 0 then return "" end
	local names = {}
	for _, id in ipairs(list) do
		local a = SCPKC.AccredById[id]
		names[#names + 1] = a and a.name or id
	end
	return table.concat(names, ", ")
end

-- Outputs capturés au load map (EntityKeyValue) — plus fiable que GetSaveTable seul
SCPKC.RawOutputs = SCPKC.RawOutputs or {} -- [ent] = { "target,input,...", ... }

local function absorbOutputString(targets, v)
	if not isstring(v) or v == "" then return end
	local sep = string.char(27)
	for chunk in string.gmatch(v, "[^" .. sep .. "]+") do
		local target = string.match(chunk, "^([^,]+)")
		if target and target ~= "" and target ~= "!self" and target ~= "!player" and target ~= "!activator" then
			targets[target] = true
		end
	end
end

-- Cibles des outputs Hammer (OnPressed → door_name,Open,...)
function SCPKC.GetOutputTargets(ent)
	local targets = {}
	if not IsValid(ent) then return targets end

	-- 1) Capture EntityKeyValue (map load)
	local raw = SCPKC.RawOutputs[ent]
	if raw then
		for i = 1, #raw do
			absorbOutputString(targets, raw[i])
		end
	end

	-- 2) GetSaveTable
	if ent.GetSaveTable then
		local ok, st = pcall(ent.GetSaveTable, ent)
		if ok and st then
			for k, v in pairs(st) do
				if isstring(k) and string.sub(k, 1, 2) == "On" then
					absorbOutputString(targets, v)
				end
			end
		end
	end

	-- 3) GetKeyValues (certaines ents)
	if ent.GetKeyValues then
		local ok, kv = pcall(ent.GetKeyValues, ent)
		if ok and istable(kv) then
			for k, v in pairs(kv) do
				if isstring(k) and string.sub(k, 1, 2) == "On" then
					absorbOutputString(targets, v)
				end
			end
		end
	end

	return targets
end

local function entName(ent)
	if not IsValid(ent) then return "" end
	if not isfunction(ent.GetName) then return "" end
	local ok, name = pcall(ent.GetName, ent)
	if not ok or not isstring(name) then return "" end
	return name
end

--[[-------------------------------------------------------------------------
	Jumeaux STRICTS: uniquement si EXACTEMENT 2 boutons ciblent la même sortie.
	(évite de verrouiller toutes les portes qui partagent un relay)
---------------------------------------------------------------------------]]
function SCPKC.RebuildTwins()
	SCPKC.TwinOf = {}

	local byTarget = {}
	for _, class in ipairs(BUTTON_CLASSES) do
		for _, ent in ipairs(ents.FindByClass(class)) do
			if not IsValid(ent) then continue end
			local key = SCPKC.GetMapKey(ent)
			if not key then continue end
			for t in pairs(SCPKC.GetOutputTargets(ent)) do
				local bucket = byTarget[t]
				if not bucket then
					bucket = {}
					byTarget[t] = bucket
				end
				bucket[key] = ent
			end
		end
	end

	for _, bucket in pairs(byTarget) do
		local keys, entsByKey = {}, {}
		for key, ent in pairs(bucket) do
			keys[#keys + 1] = key
			entsByKey[key] = ent
		end
		if #keys == 2 then
			local a, b = keys[1], keys[2]
			-- Ne pas écraser une paire déjà trouvée par une autre cible
			if not SCPKC.TwinOf[a] and not SCPKC.TwinOf[b] then
				SCPKC.TwinOf[a] = b
				SCPKC.TwinOf[b] = a
			end
		end
	end

	-- Même targetname Hammer (exactement 2 boutons)
	local byName = {}
	for _, class in ipairs(BUTTON_CLASSES) do
		for _, ent in ipairs(ents.FindByClass(class)) do
			local name = entName(ent)
			if name == "" then continue end
			local key = SCPKC.GetMapKey(ent)
			if not key then continue end
			local bucket = byName[name]
			if not bucket then
				bucket = {}
				byName[name] = bucket
			end
			bucket[key] = true
		end
	end
	for _, bucket in pairs(byName) do
		local keys = {}
		for key in pairs(bucket) do
			keys[#keys + 1] = key
		end
		if #keys == 2 and not SCPKC.TwinOf[keys[1]] and not SCPKC.TwinOf[keys[2]] then
			SCPKC.TwinOf[keys[1]] = keys[2]
			SCPKC.TwinOf[keys[2]] = keys[1]
		end
	end
	if SERVER and SCPKC.InvalidateLockOverlay then SCPKC.InvalidateLockOverlay() end
end

function SCPKC.GetTwinEntity(ent)
	if not IsValid(ent) then return nil end
	local key = SCPKC.GetMapKey(ent)
	if not key then return nil end

	local twinKey = SCPKC.TwinOf[key]
	-- Client: TwinOf peut être vide → lire NW seulement si > 0 (0 = défaut NWInt suspect)
	if not twinKey and CLIENT then
		local nw = ent:GetNWInt(NW_TWIN, -1)
		if isnumber(nw) and nw > 0 then twinKey = nw end
	end
	if not twinKey or twinKey <= 0 then return nil end

	local twin = ents.GetMapCreatedEntity(twinKey)
	if IsValid(twin) and twin ~= ent then return twin end
	return nil
end

function SCPKC.FindLinkedEntities(ent)
	local out = {}
	local twin = SCPKC.GetTwinEntity(ent)
	if IsValid(twin) then out[1] = twin end
	return out
end

-- HUD / FX client: soi si configuré, jumeau, ou porte → bouton source (NW)
function SCPKC.GetAccessEntity(ent)
	if not IsValid(ent) then return nil end
	if SCPKC.IsConfigured(ent) then return ent end
	local twin = SCPKC.GetTwinEntity(ent)
	if IsValid(twin) and SCPKC.IsConfigured(twin) then return twin end
	-- Porte liée (NW posé par LinkDoorsForButton)
	local src = ent:GetNWInt(NW_DOOR_SRC, -1)
	if isnumber(src) and src > 0 then
		local btn = ents.GetMapCreatedEntity(src)
		if IsValid(btn) and SCPKC.IsConfigured(btn) then return btn end
	end
	return nil
end

--[[-------------------------------------------------------------------------
	Détection type Guth (find_configurable_entity_at_eye)
	Client: func_button → souvent "class C_BaseEntity" / "class C_BaseToggle"
	Une seule sphère (pas de ray-march) pour éviter freeze/crash.
---------------------------------------------------------------------------]]
function SCPKC.IsTargetCandidate(ent, allowBrushProxy)
	if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() then return false end
	if SCPKC.IsConfigured(ent) then return true end

	local class = ent:GetClass()
	if SCPKC.IsCompatibleClass(class) then return true end

	-- Guth liste C_BaseEntity / C_BaseToggle dans available_classes (client only)
	if allowBrushProxy and CLIENT and SCPKC.IsClientBrushProxy(class) then
		-- Uniquement brushes map (évite le bruit / props random)
		local id = ent.MapCreationID and ent:MapCreationID() or -1
		return isnumber(id) and id >= 0
	end

	return false
end

function SCPKC.FindTarget(ply, maxDist, ignoreDist)
	if not IsValid(ply) then return nil end
	maxDist = maxDist or Cfg.UseDistance or 140
	local radius = Cfg.DetectRadius or 18

	local eye = ply:EyePos()
	local tr = ply:GetEyeTrace()
	if not ignoreDist and tr.StartPos:DistToSqr(tr.HitPos) > maxDist * maxDist then
		return nil
	end

	local hitPos = tr.HitPos
	local best, bestScore = nil, math.huge

	local function consider(ent, allowProxy)
		if not SCPKC.IsTargetCandidate(ent, allowProxy) then return end

		local near = ent.NearestPoint and ent:NearestPoint(hitPos) or ent:GetPos()
		local score = near:DistToSqr(hitPos)

		-- Préférer une vraie classe serveur si à distance égale
		local class = ent:GetClass()
		if CLIENT and SCPKC.IsClientBrushProxy(class) then
			score = score + 4
		elseif not SCPKC.IsButtonClass(class) and not SCPKC.IsConfigured(ent) then
			score = score + 2
		end

		if score < bestScore then
			bestScore = score
			best = ent
		end
	end

	-- 1) Sphère Guth au HitPos — proxies brush autorisés (rayon limité)
	local sphere = ents.FindInSphere(hitPos, radius)
	for i = 1, #sphere do
		consider(sphere[i], true)
	end

	-- 2) Traces décalées (boutons fins / encastrés) — entité touchée seulement
	local ang = ply:EyeAngles()
	local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()
	local offs = {
		vector_origin,
		right * 6, right * -6, up * 6, up * -6,
		right * 5 + up * 5, right * -5 + up * 5,
	}
	for i = 1, #offs do
		local o = offs[i]
		local tr2 = util.TraceLine({
			start = eye + o,
			endpos = eye + o + fwd * maxDist,
			filter = ply,
		})
		consider(tr2.Entity, true)
	end

	-- 3) GetUseEntity (Guth DrawHUD)
	if isfunction(ply.GetUseEntity) then
		consider(ply:GetUseEntity(), true)
	end

	-- 4) Serveur: vrais func_button près du hit
	if SERVER then
		local maxD = (radius * 4) * (radius * 4)
		for _, class in ipairs({ "func_button", "func_rot_button" }) do
			for _, ent in ipairs(ents.FindByClass(class)) do
				if IsValid(ent) and ent:GetPos():DistToSqr(hitPos) <= maxD then
					consider(ent, false)
				end
			end
		end
	end

	return best
end

-- Serveur: si le client envoie un proxy brush, retrouver le vrai bouton
function SCPKC.ResolveButtonEntity(ent, radius)
	if not IsValid(ent) then return nil end
	if SCPKC.IsButtonClass(ent:GetClass()) then return ent end
	if SCPKC.IsConfigured(ent) then return ent end

	radius = radius or 64
	local origin = ent:GetPos()
	if ent.WorldSpaceCenter then origin = ent:WorldSpaceCenter() end

	local best, bestDist = nil, radius * radius
	for _, class in ipairs({ "func_button", "func_rot_button" }) do
		for _, other in ipairs(ents.FindByClass(class)) do
			if not IsValid(other) then continue end
			local d = other:GetPos():DistToSqr(origin)
			if d <= bestDist then
				bestDist = d
				best = other
			end
		end
	end
	return best
end

--[[-------------------------------------------------------------------------
	Resolve clearance — logique Guth (GuthSCPLVL) + accréds LockDown
	returns: granted (bool|nil), reason, weapon
	nil = entité libre (ne pas bloquer)
---------------------------------------------------------------------------]]
local GUTH_WEAPON_MODULES = {
	guthscp_096 = "guthscp096",
	guthscp_106 = "guthscp106",
	guthscp_173 = "guthscp173",
	scp049 = "revscp049",
	revscp999 = "revscp999",
}

-- Lit le niveau actuel d'un SWEP (Entity) ; retourne number ou nil sans clearance.
-- Les configs Guth font foi : Think/Deploy ne synchronisent pas tous les SWEPs.
function SCPKC.GetWeaponLevel(wep)
	if not IsValid(wep) then return nil end
	if wep:GetClass() == "weapon_ld_scp079" then
		return LD_SCP079 and LD_SCP079.GetAccessLevel(wep:GetOwner())
	end
	local meta = wep.SCPKC
	if meta and (meta.Cosmetic or meta.Hacker) then return nil end
	if meta and meta.Omni then return Cfg.MaxLevel or 6 end

	local moduleID = GUTH_WEAPON_MODULES[wep:GetClass()]
	local guth = rawget(_G, "guthscp")
	local config = moduleID and guth and guth.configs and guth.configs[moduleID]
	if config and isnumber(config.keycard_level) then return config.keycard_level end
	if isnumber(wep.GuthSCPLVL) then return wep.GuthSCPLVL end
	if meta and isnumber(meta.Level) then return meta.Level end
	return nil
end

function SCPKC.ResolveAccess(ply, ent)
	if not IsValid(ply) or not IsValid(ent) then return nil end
	if not SCPKC.IsConfigured(ent) then return nil end

	local entLevel = SCPKC.GetLevel(ent)
	local accredSet = SCPKC.GetAccredsSet(ent)
	local hasAccreds = next(accredSet) ~= nil
	local active = ply:GetActiveWeapon()
	local selectedOnly = Cfg.UseSelectedOnly ~= false

	if selectedOnly and not IsValid(active) then
		return false, "no_weapon", NULL
	end

	local plyLevel = -1
	local weapon = NULL
	local matchedAccred = false
	local isOmni = false

	local function consider(wep)
		if not IsValid(wep) then return end
		local meta = wep.SCPKC
		if meta and meta.Omni then
			isOmni = true
			weapon = wep
		end
		if meta and meta.Accred and accredSet[meta.Accred] then
			matchedAccred = true
			weapon = wep
		end
		local lvl = SCPKC.GetWeaponLevel(wep)
		if lvl ~= nil and lvl > plyLevel then
			plyLevel = lvl
			weapon = wep
		end
	end

	-- Miroir Guth: arme en main. Attention: GuthSCPLVL/Level 0 est valide (pas falsy).
	local function isKeycardWeapon(wep)
		if not IsValid(wep) then return false end
		if isnumber(SCPKC.GetWeaponLevel(wep)) then return true end
		local meta = wep.SCPKC
		if not meta or meta.Cosmetic or meta.Hacker then return false end
		if meta.Omni or meta.Accred ~= nil then return true end
		return isnumber(meta.Level)
	end

	if selectedOnly then
		if isKeycardWeapon(active) then
			consider(active)
		end
	else
		for _, wep in ipairs(ply:GetWeapons()) do
			consider(wep)
		end
	end

	-- Omni passe tout
	if isOmni then
		return true, "ok_omni", weapon
	end

	-- Accréd matchante OU clearance LVL suffisante
	if matchedAccred then
		return true, "ok_accred", weapon
	end

	if plyLevel == -1 then
		-- Carte accréd en main (mode sélection) mais pas celle demandée
		if hasAccreds and IsValid(active) and active.SCPKC and active.SCPKC.Accred then
			return false, "accred", weapon
		end
		return false, "no_card", weapon
	end

	if plyLevel < entLevel then
		return false, "level", weapon
	end
	return true, "ok", weapon
end

if SERVER then
	local function addDoorTarget(list, ent)
		if not IsValid(ent) or not SCPKC.IsDoorClass(ent:GetClass()) then return end
		local id = SCPKC.GetMapKey(ent)
		if id then list[id] = ent end
	end

	local function doorCenter(ent)
		if ent.WorldSpaceCenter then return ent:WorldSpaceCenter() end
		return ent:LocalToWorld(ent:OBBCenter())
	end

	-- Une même recherche réutilise les portes d'une classe et leur centre calculé.
	-- @param scan table
	-- @param class string
	-- @return table
	local function classDoors(scan, class)
		local list = scan[class]
		if list then return list end
		list = {}
		for _, door in ipairs(ents.FindByClass(class)) do
			if IsValid(door) then list[#list + 1] = { door = door, center = doorCenter(door) } end
		end
		scan[class] = list
		return list
	end

	local PAIR_SUFFIXES = {
		{"_left", "_right"}, {"_right", "_left"},
		{"_l", "_r"}, {"_r", "_l"},
		{"_a", "_b"}, {"_b", "_a"},
		{"_1", "_2"}, {"_2", "_1"},
		{"left", "right"}, {"right", "left"},
		{"-left", "-right"}, {"-right", "-left"},
	}

	local function partnerNameCandidates(name)
		if not isstring(name) or name == "" then return {} end
		local out, seen = {}, {}
		local function push(n)
			if n and n ~= "" and n ~= name and not seen[n] then
				seen[n] = true
				out[#out + 1] = n
			end
		end
		local lower = string.lower(name)
		for _, pair in ipairs(PAIR_SUFFIXES) do
			local a, b = pair[1], pair[2]
			if string.sub(lower, -#a) == a then
				push(string.sub(name, 1, #name - #a) .. b)
			end
		end
		return out
	end

	-- Complète les doubles portes SCP (même nom / outputs / proximité / left-right)
	local function expandDoorPartners(doors, scan)
		local queue = {}
		for id, door in pairs(doors) do
			queue[#queue + 1] = door
		end

		local i = 1
		while i <= #queue do
			local door = queue[i]
			i = i + 1
			if not IsValid(door) then continue end

			local function take(ent)
				if not IsValid(ent) or ent == door then return end
				if not SCPKC.IsDoorClass(ent:GetClass()) then return end
				local id = SCPKC.GetMapKey(ent)
				if not id or doors[id] then return end
				doors[id] = ent
				queue[#queue + 1] = ent
			end

			-- 1) Même targetname → groupe de mouvement Source
			local name = entName(door)
			if name ~= "" and ents.FindByName then
				for _, other in ipairs(ents.FindByName(name)) do
					take(other)
				end
				-- 2) Noms jumeaux left/right
				for _, alt in ipairs(partnerNameCandidates(name)) do
					for _, other in ipairs(ents.FindByName(alt)) do
						take(other)
					end
				end
			end

			-- 3) Outputs de la porte (OnOpen → autre battant)
			for targetName in pairs(SCPKC.GetOutputTargets(door)) do
				if ents.FindByName then
					for _, other in ipairs(ents.FindByName(targetName)) do
						take(other)
					end
				end
			end

			-- 4) slavename / chain target (save table)
			if door.GetSaveTable then
				local ok, st = pcall(door.GetSaveTable, door)
				if ok and st then
					for _, key in ipairs({ "slavename", "m_SlaveName", "chainTarget", "m_chainTarget", "damagefilter" }) do
						local v = st[key]
						if isstring(v) and v ~= "" and ents.FindByName then
							for _, other in ipairs(ents.FindByName(v)) do
								take(other)
							end
						end
					end
				end
			end

			-- 5) Proximité immédiate (double porte côte à côte)
			local origin = doorCenter(door)
			local maxD = 96 * 96
			local class = door:GetClass()
			for _, candidate in ipairs(classDoors(scan, class)) do
				if candidate.door ~= door and candidate.center:DistToSqr(origin) <= maxD then
					take(candidate.door)
				end
			end
		end
	end

	-- Portes via outputs (+ relays 2 hops) ; fallback proximité ; toujours expand pair
	function SCPKC.CollectLinkedDoors(button, scan)
		local doors = {}
		if not IsValid(button) then return doors end
		scan = scan or {}

		local function absorbTargets(fromEnt, hopsLeft)
			for name in pairs(SCPKC.GetOutputTargets(fromEnt)) do
				if not ents.FindByName then continue end
				for _, ent in ipairs(ents.FindByName(name)) do
					if not IsValid(ent) then continue end
					local class = ent:GetClass()
					if SCPKC.IsDoorClass(class) then
						addDoorTarget(doors, ent)
					elseif hopsLeft > 0 and (class == "logic_relay" or class == "logic_branch"
						or class == "logic_case" or class == "logic_timer" or class == "math_counter") then
						absorbTargets(ent, hopsLeft - 1)
					end
				end
			end
		end

		absorbTargets(button, 2)

		-- Fallback: portes proches (maps où GetSaveTable/outputs sont vides)
		if next(doors) == nil then
			local origin = doorCenter(button)
			local maxD = 160 * 160
			local found = {}
			for class in pairs(Cfg.DoorClasses or {}) do
				for _, candidate in ipairs(classDoors(scan, class)) do
					local d = candidate.center:DistToSqr(origin)
					if d <= maxD then
						found[#found + 1] = { door = candidate.door, d = d }
					end
				end
			end
			table.sort(found, function(a, b) return a.d < b.d end)
			for i = 1, math.min(2, #found) do
				addDoorTarget(doors, found[i].door)
			end
			if next(doors) ~= nil then
				print(("[SCPKC] Proximity-linked %d door(s) to mapID=%s"):format(
					table.Count(doors), tostring(SCPKC.GetMapKey(button))))
			end
		end

		-- Toujours chercher le 2e battant
		expandDoorPartners(doors, scan)

		return doors
	end

	-- Lien logique bouton → portes (HUD / PlayerUse). Jamais de Lock moteur.
	function SCPKC.UnlinkDoorsForButton(button)
		local btnID = SCPKC.GetMapKey(button)
		if not btnID then return end
		SCPKC.DoorLinksByReader[btnID] = nil
		for doorID, srcID in pairs(SCPKC.DoorToAccess) do
			if srcID == btnID then
				SCPKC.DoorToAccess[doorID] = nil
				local door = ents.GetMapCreatedEntity(doorID)
				if IsValid(door) then
					door:SetNWInt(NW_DOOR_SRC, -1)
				end
			end
		end
		if SCPKC.InvalidateLockOverlay then SCPKC.InvalidateLockOverlay() end
	end

	function SCPKC.LinkDoorsForButton(button)
		if not IsValid(button) or not SCPKC.IsButtonClass(button:GetClass()) then return 0 end
		local btnID = SCPKC.GetMapKey(button)
		if not btnID or not SCPKC.Registry[btnID] then return 0 end

		SCPKC.UnlinkDoorsForButton(button)
		local doors = SCPKC.CollectLinkedDoors(button)
		SCPKC.DoorLinksByReader[btnID] = doors
		local n = 0
		for doorID, door in pairs(doors) do
			SCPKC.DoorToAccess[doorID] = btnID
			door:SetNWInt(NW_DOOR_SRC, btnID)
			n = n + 1
		end
		return n
	end

	function SCPKC.RebuildDoorLinks()
		SCPKC.DoorToAccess = {}
		SCPKC.DoorLinksByReader = {}
		for mapID in pairs(SCPKC.Registry) do
			local ent = ents.GetMapCreatedEntity(mapID)
			if IsValid(ent) and SCPKC.IsButtonClass(ent:GetClass()) then
				SCPKC.LinkDoorsForButton(ent)
			end
		end
		if SCPKC.InvalidateLockOverlay then SCPKC.InvalidateLockOverlay() end
	end

	-- Capture outputs Hammer pendant le spawn map
	hook.Add("EntityKeyValue", "SCPKC.CaptureOutputs", function(ent, key, value)
		if not isstring(key) or string.sub(key, 1, 2) ~= "On" then return end
		if not isstring(value) or value == "" then return end
		local list = SCPKC.RawOutputs[ent]
		if not list then
			list = {}
			SCPKC.RawOutputs[ent] = list
		end
		list[#list + 1] = value
	end)

	-- Entité dont on vérifie l'accès (bouton, jumeau, ou porte → bouton source)
	-- Utilise Registry ET NW (sinon lua_refresh / DoorToAccess vide = porte libre)
	function SCPKC.GetGateAccessEntity(ent)
		if not IsValid(ent) then return nil end
		if SCPKC.IsConfigured(ent) then return ent end

		local twin = SCPKC.GetTwinEntity(ent)
		if IsValid(twin) and SCPKC.IsConfigured(twin) then return twin end

		local id = SCPKC.GetMapKey(ent)
		local srcID = id and SCPKC.DoorToAccess[id] or nil
		if not srcID then
			local nw = ent:GetNWInt(NW_DOOR_SRC, -1)
			if isnumber(nw) and nw > 0 then srcID = nw end
		end
		if srcID then
			local src = ents.GetMapCreatedEntity(srcID)
			if IsValid(src) and SCPKC.IsConfigured(src) then
				return src
			end
		end
		return nil
	end

	function SCPKC.SetConfigured(ent, on)
		if not IsValid(ent) then return end
		local key = SCPKC.GetMapKey(ent)
		if key ~= nil then
			if on then
				SCPKC.Registry[key] = true
			else
				SCPKC.Registry[key] = nil
			end
		end
		ent:SetNWBool(NW_CFG, on and true or false)
		if SCPKC.InvalidateLockOverlay then SCPKC.InvalidateLockOverlay() end
	end

	function SCPKC.SetLevel(ent, level)
		if not IsValid(ent) then return end
		ent:SetNWInt(NW_LEVEL, tonumber(level) or 0)
		ent:SetNWInt("guthscpkeycard:level", tonumber(level) or 0)
	end

	function SCPKC.SetTitle(ent, title)
		if not IsValid(ent) then return end
		ent:SetNWString(NW_TITLE, title or "")
		ent:SetNWString("guthscpkeycard:title", title or "")
	end

	function SCPKC.SetAccreds(ent, listOrSet)
		if not IsValid(ent) then return end
		ent:SetNWString(NW_ACCREDS, SCPKC.EncodeAccreds(listOrSet))
	end

	function SCPKC.SetHackBlocked(ent, blocked)
		if not IsValid(ent) then return end
		ent:SetNWBool(NW_HACKBLOCK, blocked and true or false)
	end

	local function writeEntity(ent, level, title, accreds, hackBlock, configured)
		if configured then
			SCPKC.SetLevel(ent, math.Clamp(tonumber(level) or 0, 0, Cfg.MaxLevel))
		else
			-- Guth: -1 = libre
			ent:SetNWInt(NW_LEVEL, -1)
			ent:SetNWInt("guthscpkeycard:level", -1)
		end
		SCPKC.SetTitle(ent, title or "")
		SCPKC.SetAccreds(ent, accreds or {})
		SCPKC.SetHackBlocked(ent, hackBlock and true or false)
		SCPKC.SetConfigured(ent, configured and true or false)
		local twinKey = SCPKC.TwinOf[SCPKC.GetMapKey(ent) or -1]
		ent:SetNWInt(NW_TWIN, twinKey or -1)
	end

	function SCPKC.ClearEntity(ent, noPropagate)
		if not IsValid(ent) then return end
		local twin = (not noPropagate) and SCPKC.GetTwinEntity(ent) or nil
		SCPKC.UnlinkDoorsForButton(ent)
		writeEntity(ent, -1, "", {}, false, false)
		ent:SetNWInt(NW_TWIN, -1)
		if IsValid(twin) then
			SCPKC.UnlinkDoorsForButton(twin)
			writeEntity(twin, -1, "", {}, false, false)
			twin:SetNWInt(NW_TWIN, -1)
		end
	end

	-- Applique aussi au jumeau STRICT + lie les portes (lien logique / HUD)
	function SCPKC.ApplyEntity(ent, level, title, accreds, hackBlock, noPropagate)
		if not IsValid(ent) then return end
		if not next(SCPKC.TwinOf) then
			SCPKC.RebuildTwins()
		end
		writeEntity(ent, level, title, accreds, hackBlock, true)
		if SCPKC.IsButtonClass(ent:GetClass()) then
			local linked = SCPKC.LinkDoorsForButton(ent)
			if linked > 0 then
				print(("[SCPKC] Linked %d door(s) to mapID=%d"):format(linked, ent:MapCreationID()))
			end
		end
		if noPropagate then return end
		if not SCPKC.IsButtonClass(ent:GetClass()) then return end
		local twin = SCPKC.GetTwinEntity(ent)
		if IsValid(twin) and SCPKC.IsButtonClass(twin:GetClass()) then
			writeEntity(twin, level, title, accreds, hackBlock, true)
			local n = SCPKC.LinkDoorsForButton(twin)
			print(("[SCPKC] Applied + twin mapID=%d (doors=%d)"):format(twin:MapCreationID(), n))
		end
	end

	function SCPKC.WipeAllAccess()
		-- Purge éventuels Lock laissés par d'anciennes versions de l'addon
		for doorID in pairs(SCPKC.DoorToAccess) do
			local door = ents.GetMapCreatedEntity(doorID)
			if IsValid(door) then
				door:SetNWInt(NW_DOOR_SRC, -1)
				door:Fire("Unlock", "", 0)
			end
		end
		SCPKC.DoorToAccess = {}
		SCPKC.DoorLinksByReader = {}

		for class in pairs(Cfg.AvailableClasses) do
			for _, ent in ipairs(ents.FindByClass(class)) do
				if not IsValid(ent) then continue end
				if ent:GetNWBool(NW_CFG, false) or ent:GetNWInt(NW_LEVEL, -1) >= 0 or ent:GetNWInt(NW_TWIN, -1) >= 0 then
					ent:SetNWBool(NW_CFG, false)
					ent:SetNWInt(NW_LEVEL, -1)
					ent:SetNWInt("guthscpkeycard:level", -1)
					ent:SetNWString(NW_TITLE, "")
					ent:SetNWString("guthscpkeycard:title", "")
					ent:SetNWString(NW_ACCREDS, "")
					ent:SetNWBool(NW_HACKBLOCK, false)
					ent:SetNWInt(NW_TWIN, -1)
					ent:SetNWInt(NW_DOOR_SRC, -1)
				end
			end
		end
		for mapID in pairs(SCPKC.Registry) do
			local ent = ents.GetMapCreatedEntity(mapID)
			if IsValid(ent) then
				ent:SetNWBool(NW_CFG, false)
				ent:SetNWInt(NW_LEVEL, -1)
				ent:SetNWInt("guthscpkeycard:level", -1)
				ent:SetNWString(NW_TITLE, "")
				ent:SetNWString("guthscpkeycard:title", "")
				ent:SetNWString(NW_ACCREDS, "")
				ent:SetNWBool(NW_HACKBLOCK, false)
				ent:SetNWInt(NW_TWIN, -1)
			end
		end
		SCPKC.Registry = {}
		if SCPKC.InvalidateLockOverlay then SCPKC.InvalidateLockOverlay() end
	end
end

