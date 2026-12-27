-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/stat.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local tableCopy = table.Copy

function SWEP:GetStatRecursive(srctbl, stbl, ...)
	-- SUNSET PERF 28/10/2026 : l'original recopiait le chemin (table.Copy) a chaque
	-- appel puis le vidait avec table.remove, pour chaque stat lue hors cache
	-- (stats nil jamais mises en cache, Bodygroups...) : des tables jetees a chaque
	-- tick pour chaque joueur arme. Meme parcours, par index, sans copie.
	local n = #stbl

	for i = 1, n - 1 do
		local nxt = srctbl[stbl[i]]

		if nxt then
			srctbl = nxt
		else
			return true, ...
		end
	end

	local val = srctbl[stbl[n]]

	if val == nil then
		return true, ...
	end

	if istable(val) and val.functionTable then
		local currentStat, isFinal, nocache, nct
		nocache = false

		for i = 1, #val do
			local v = val[i]

			if isfunction(v) then
				if currentStat == nil then
					currentStat, isFinal, nct = v(self, ...)
				else
					currentStat, isFinal, nct = v(self, currentStat)
				end

				nocache = nocache or nct

				if isFinal then break end
			elseif v then
				currentStat = v
			end
		end

		if currentStat ~= nil then
			return false, currentStat, nocache
		end

		return true, ...
	end

	return false, val
end

SWEP.StatCache_Blacklist = {
	["ViewModelBoneMods"] = true,
	["WorldModelBoneMods"] = true,
	["MaterialTable"] = true,
	["MaterialTable_V"] = true,
	["MaterialTable_W"] = true,
	["ViewModelBodygroups"] = true,
	["Bodygroups_V"] = true,
	["WorldModelBodygroups"] = true,
	["Skin"] = true
}

SWEP.StatCache = {}
SWEP.StatCache2 = {}
SWEP.StatStringCache = {}

-- SUNSET PERF 22/12/2026 : lecture directe (voir « LECTURE DIRECTE » plus bas). Valeurs finales
-- par nom demande : L = GetStatL, 0 = GetStat ; Vides = stats absentes de l'arme (leur chemin).
SWEP.SunsetStatsL = {}
SWEP.SunsetStats0 = {}
SWEP.SunsetVidesL = {}
SWEP.SunsetVides0 = {}

SWEP.LastClearStatCache = 0
SWEP.ClearStatCacheWarnCount = 0
SWEP.ClearStatCacheWarned = false

local IdealCSCDeltaTime = engine.TickInterval() * 2

local LatestDataVersion = TFA.LatestDataVersion

-- la fonction « ne change rien » de tfa_data.lua, donnee pour un nom qui n'a pas d'autre version
local _, _, sansTraduction = TFA.GetStatPath("Primary.Damage", 0, 0)

function SWEP:ClearStatCache(vn)
	return self:ClearStatCacheVersioned(vn, 0)
end

function SWEP:ClearStatCacheL(vn)
	return self:ClearStatCacheVersioned(vn, LatestDataVersion)
end

local trigger_lut_rebuild = {
	FalloffMetricBased = true,
	Range = true,
	RangeFalloff = true,
}

function SWEP:ClearStatCacheVersioned(vn, path_version)
	local self2 = GetTable(self)
	self2.ignore_stat_cache = true
	self2.SunsetStatsL, self2.SunsetStats0, self2.SunsetVidesL, self2.SunsetVides0 = {}, {}, {}, {}
	local getpath, getpath2

	if isstring(vn) then
		vn = TFA.RemapStatPath(vn, path_version, self2.TFADataVersion)
	end

	if not vn and not self2.ClearStatCacheWarned then
		local ct = CurTime()
		local delta = ct - self2.LastClearStatCache

		if delta < IdealCSCDeltaTime and debug.traceback():find("Think2") then
			self2.ClearStatCacheWarnCount = self2.ClearStatCacheWarnCount + 1

			if self2.ClearStatCacheWarnCount >= 5 then
				self2.ClearStatCacheWarned = true

				print(("[TFA Base] Weapon %s (%s) is abusing ClearStatCache function from Think2! This will lead to really bad performance issues, tell weapon's author to fix it ASAP!"):format(self2.PrintName, ENTITY.GetClass(self)))
			end
		elseif self2.ClearStatCacheWarnCount > 0 then
			self2.ClearStatCacheWarnCount = 0
		end

		self2.LastClearStatCache = ct
	end

	if vn then
		local list = TFA.GetStatPathChildren(vn, path_version, self2.TFADataVersion)

		for i = 1, #list do
			self2.StatCache[list[i]] = nil
			self2.StatCache2[list[i]] = nil
		end

		getpath2 = self2.GetStatPath(self, vn)
		getpath = getpath2[1]
	else
		table.Empty(self2.StatCache)
		table.Empty(self2.StatCache2)
	end

	if vn == "Primary" or not vn then
		table.Empty(self2.Primary)

		local temp = {}

		setmetatable(self2.Primary, {
			__index = function(self3, key)
				return self2.GetStatVersioned(self, "Primary." .. key, self2.TFADataVersion)
			end,

			__newindex = function() end
		})

		for k in pairs(self2.Primary_TFA) do
			if isstring(k) then
				temp[k] = self2.GetStatVersioned(self, "Primary." .. k, self2.TFADataVersion)
			end
		end

		setmetatable(self2.Primary, nil)

		for k, v in pairs(temp) do
			self2.Primary[k] = v
		end

		if self2.Primary_TFA.RangeFalloffLUT_IsConverted then
			self2.Primary_TFA.RangeFalloffLUT = nil
			self2.AutoDetectRange(self)
		end

		local getLUT = self2.GetStatL(self, "Primary.RangeFalloffLUT", nil, true)

		if getLUT then
			self2.Primary.RangeFalloffLUTBuilt = self2.BuildFalloffTable(self, getLUT)
		end

		if self2.Primary_TFA.RecoilLUT then
			if self2.Primary_TFA.RecoilLUT["in"] then
				self2.Primary_TFA.RecoilLUT["in"].points_p = {0}
				self2.Primary_TFA.RecoilLUT["in"].points_y = {0}

				for i, point in ipairs(self2.Primary_TFA.RecoilLUT["in"].points) do
					table.insert(self2.Primary_TFA.RecoilLUT["in"].points_p, point.p)
					table.insert(self2.Primary_TFA.RecoilLUT["in"].points_y, point.y)
				end
			end

			if self2.Primary_TFA.RecoilLUT["loop"] then
				self2.Primary_TFA.RecoilLUT["loop"].points_p = {}
				self2.Primary_TFA.RecoilLUT["loop"].points_y = {}

				for i, point in ipairs(self2.Primary_TFA.RecoilLUT["loop"].points) do
					table.insert(self2.Primary_TFA.RecoilLUT["loop"].points_p, point.p)
					table.insert(self2.Primary_TFA.RecoilLUT["loop"].points_y, point.y)
				end

				table.insert(self2.Primary_TFA.RecoilLUT["loop"].points_p, self2.Primary_TFA.RecoilLUT["loop"].points[1].p)
				table.insert(self2.Primary_TFA.RecoilLUT["loop"].points_y, self2.Primary_TFA.RecoilLUT["loop"].points[1].y)
			end

			if self2.Primary_TFA.RecoilLUT["out"] then
				self2.Primary_TFA.RecoilLUT["out"].points_p = {0}
				self2.Primary_TFA.RecoilLUT["out"].points_y = {0}

				for i, point in ipairs(self2.Primary_TFA.RecoilLUT["out"].points) do
					table.insert(self2.Primary_TFA.RecoilLUT["out"].points_p, point.p)
					table.insert(self2.Primary_TFA.RecoilLUT["out"].points_y, point.y)
				end

				table.insert(self2.Primary_TFA.RecoilLUT["out"].points_p, 0)
				table.insert(self2.Primary_TFA.RecoilLUT["out"].points_y, 0)
			end
		end
	elseif getpath == "Primary_TFA" and isstring(getpath2[2]) then
		if trigger_lut_rebuild[getpath2[2]] and self2.Primary_TFA.RangeFalloffLUT_IsConverted then
			self2.Primary_TFA.RangeFalloffLUT = nil
			self2.AutoDetectRange(self)
		end

		self2.Primary[getpath[2]] = self2.GetStatVersioned(self, vn, path_version)
	end

	if vn == "Secondary" or not vn then
		table.Empty(self2.Secondary)

		local temp = {}

		setmetatable(self2.Secondary, {
			__index = function(self3, key)
				return self2.GetStatVersioned(self, "Secondary." .. key, self2.TFADataVersion)
			end,

			__newindex = function() end
		})

		for k in pairs(self2.Secondary_TFA) do
			if isstring(k) then
				temp[k] = self2.GetStatVersioned(self, "Secondary." .. k, self2.TFADataVersion)
			end
		end

		setmetatable(self2.Secondary, nil)

		for k, v in pairs(temp) do
			self2.Secondary[k] = v
		end
	elseif getpath == "Secondary_TFA" and isstring(getpath2[2]) then
		self2.Secondary[getpath[2]] = self2.GetStatVersioned(self, vn, path_version)
	end

	if CLIENT then
		self2.RebuildModsRenderOrder(self)
	end

	self2.ignore_stat_cache = false
	hook.Run("TFA_ClearStatCache", self)
end

local ccv = GetConVar("cl_tfa_debug_cache")

function SWEP:GetStatPath(stat, path_version)
	return TFA.GetStatPath(stat, path_version or 0, self.TFADataVersion)
end

-- SUNSET PERF 29/10/2026 : voir GetStatVersioned
local base_GetStatPath = SWEP.GetStatPath

function SWEP:RemapStatPath(stat, path_version)
	return TFA.RemapStatPath(stat, path_version or 0, self.TFADataVersion)
end

function SWEP:GetStatPathRaw(stat)
	return TFA.GetStatPathRaw(stat)
end

function SWEP:GetStatRaw(stat, path_version)
	local path = TFA.GetStatPath(stat, path_version or 0, self.TFADataVersion, not IsValid(self))
	local value = self[path[1]]

	for i = 2, #path do
		if not istable(value) then return end
		value = value[path[i]]
	end

	return value
end

function SWEP:GetStatRawL(stat)
	return self:GetStatRaw(stat, LatestDataVersion)
end

function SWEP:SetStatRaw(stat, path_version, _value)
	local path = TFA.GetStatPath(stat, path_version or 0, self.TFADataVersion, not IsValid(self))

	if #path == 1 then
		self[path[1]] = _value
		return self
	end

	local value = self[path[1]]

	for i = 2, #path - 1 do
		if not istable(value) then return self end
		value = value[path[i]]
	end

	if istable(value) then
		value[path[#path]] = _value
	end

	return self
end

function SWEP:SetStatRawL(stat, _value)
	return self:SetStatRaw(stat, LatestDataVersion, _value)
end

-- SUNSET PERF 29/10/2026 : GetStatL tourne ~300 fois par tick sur le serveur (toutes armes). Chaque
-- appel passait deux fois par le __index Lua de l'entite (self:GetStatVersioned, puis
-- self.TFADataVersion dans GetStatPath : fonction Lua + recherches dans les meta Weapon et Entity
-- + GetTable). Meme fonction prise directement dans la table de l'arme (c'est la que __index la
-- trouvait), et quand l'arme garde le GetStatPath de la base, son corps est appele tel quel avec
-- la meme TFADataVersion : memes chemins, memes valeurs.
-- La table de l'arme est lue par ENTITY.GetTable(self) : c'est la fonction que self:GetTable()
-- trouve (la meta Weapon n'a pas de GetTable, __index passe a la meta Entity), cherchee au moment
-- de l'appel comme avant, sans passer par le __index Lua.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable
local istable = istable

--[[ LECTURE DIRECTE (SUNSET PERF 22/12/2026)
	Une stat deja en cache repassait a chaque lecture par la traduction de son nom, deux caches et
	hook.Run("TFA_GetStat") : 2 a 3 us, ~15 fois par tick et par arme tenue, ~110 fois par image chez le
	tireur, ~130 fois par balle. La valeur FINALE est maintenant gardee par nom demande, dans l'arme.

	Memes valeurs qu'avant :
	- seules les valeurs deja prises dans StatCache y entrent (jamais une stat de la liste noire, ni une
	  valeur « nocache », ni une lecture faite pendant ClearStatCache) ;
	- tout est jete a chaque ClearStatCache, complet ou partiel ;
	- une stat absente de l'arme est relue dans la table de l'arme a chaque fois, comme avant ;
	- les stats qu'un hook TFA_GetStat peut changer passent toujours par le hook. Chaque hook declare les
	  siennes dans SUNSET_TFA_STATS_HOOK[id du hook] = { [nom de stat] = quelque chose }.
	  Un hook TFA_GetStat non declare coupe toute la lecture directe (verifie chaque minute).
]]
SUNSET_TFA_STATS_HOOK = SUNSET_TFA_STATS_HOOK or {}

local lectureDirecte = false -- vrai quand tous les hooks TFA_GetStat sont declares
local surveillees = {} -- [nom de stat, version de l'arme] = true : passe par le hook

local function ViderLecturesDirectes()
	for _, wep in ents.Iterator() do
		local t = wep:IsWeapon() and GetTable(wep)

		if t and t.SunsetStatsL then
			t.SunsetStatsL, t.SunsetStats0, t.SunsetVidesL, t.SunsetVides0 = {}, {}, {}, {}
		end
	end
end

local function VerifierHooks()
	local connus, stats, change = true, {}, false

	for id in pairs(hook.GetTable()["TFA_GetStat"] or {}) do
		local siennes = SUNSET_TFA_STATS_HOOK[id]

		if siennes then
			for stat in pairs(siennes) do
				stats[stat] = true
				if not surveillees[stat] then change = true end
			end
		else
			connus = false
			if lectureDirecte then print("[TFA] hook TFA_GetStat non declare : " .. tostring(id) .. ". Lecture directe des stats coupee.") end
		end
	end

	for stat in pairs(surveillees) do
		if not stats[stat] then change = true end
	end

	if connus == lectureDirecte and not change then return end
	lectureDirecte = connus
	surveillees = stats
	ViderLecturesDirectes()
end

hook.Add("InitPostEntity", "SunsetTFA_LectureDirecte", VerifierHooks)
timer.Create("SunsetTFA_LectureDirecte", 60, 0, VerifierHooks)
timer.Simple(1, VerifierHooks)

local function Vide(chemin, self2)
	local src, n = self2, #chemin

	for i = 1, n - 1 do
		src = src[chemin[i]]
		if not src then return true end
	end

	return src[chemin[n]] == nil
end

function SWEP:GetStat(stat, default, dontMergeTables)
	local self2 = GetTable(self)
	local valeur = self2.SunsetStats0[stat]
	if valeur ~= nil then return valeur end

	local chemin = self2.SunsetVides0[stat]

	if chemin and Vide(chemin, self2) then
		if istable(default) then return tableCopy(default) end
		return default
	end

	return self2.GetStatVersioned(self, stat, 0, default, dontMergeTables)
end

function SWEP:GetStatL(stat, default, dontMergeTables)
	local self2 = GetTable(self)
	local valeur = self2.SunsetStatsL[stat]
	if valeur ~= nil then return valeur end

	local chemin = self2.SunsetVidesL[stat]

	if chemin and Vide(chemin, self2) then
		if istable(default) then return tableCopy(default) end
		return default
	end

	return self2.GetStatVersioned(self, stat, LatestDataVersion, default, dontMergeTables)
end

function SWEP:GetStatVersioned(stat, path_version, default, dontMergeTables)
	local self2 = ENTITY.GetTable(self)
	local statPath, currentVersionStat, translate

	if self2.GetStatPath == base_GetStatPath then
		statPath, currentVersionStat, translate = TFA.GetStatPath(stat, path_version or 0, self2.TFADataVersion)
	else
		statPath, currentVersionStat, translate = self2.GetStatPath(self, stat, path_version)
	end

	if self2.StatCache2[currentVersionStat] ~= nil then
		local finalReturn

		if self2.StatCache[currentVersionStat] ~= nil then
			finalReturn = self2.StatCache[currentVersionStat]

			if lectureDirecte and not surveillees[currentVersionStat] then
				finalReturn = translate(finalReturn)

				if path_version == LatestDataVersion then
					self2.SunsetStatsL[stat] = finalReturn
				elseif path_version == 0 then
					self2.SunsetStats0[stat] = finalReturn
				end

				return finalReturn
			end
		else
			local isDefault, retval = self2.GetStatRecursive(self, self2, statPath)

			if retval ~= nil then
				if not isDefault then
					self2.StatCache[currentVersionStat] = retval
				end

				finalReturn = retval
			else
				finalReturn = istable(default) and tableCopy(default) or default

				if translate == sansTraduction and lectureDirecte and not surveillees[currentVersionStat] then
					if path_version == LatestDataVersion then
						self2.SunsetVidesL[stat] = statPath
					elseif path_version == 0 then
						self2.SunsetVides0[stat] = statPath
					end
				end
			end
		end

		local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, finalReturn)
		if getstat ~= nil then return translate(getstat) end

		return translate(finalReturn)
	end

	-- SUNSET PERF 22/12/2026 : une arme posee au sol garde les stats de ses accessoires (avant : la reponse dependait de l'arme
	-- d'un autre joueur, OwnerIsValid etait partagee)
	if not ENTITY.IsValid(self) then
		local finalReturn = default

		local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, finalReturn)
		if getstat ~= nil then return translate(getstat) end

		return translate(finalReturn)
	end

	local isDefault, statSelf = self2.GetStatRecursive(self, self2, statPath, istable(default) and tableCopy(default) or default)
	local isDefaultAtt, statAttachment, noCache = self2.GetStatRecursive(self, self2.AttachmentTableCache, statPath, istable(statSelf) and tableCopy(statSelf) or statSelf)
	local shouldCache = not noCache and
		not (self2.StatCache_Blacklist_Real or self2.StatCache_Blacklist)[currentVersionStat] and
		not (self2.StatCache_Blacklist_Real or self2.StatCache_Blacklist)[statPath[1]] and
		not (ccv and ccv:GetBool())

	if istable(statAttachment) and istable(statSelf) and not dontMergeTables then
		statSelf = table.Merge(tableCopy(statSelf), statAttachment)
	else
		statSelf = statAttachment
	end

	if shouldCache and not self2.ignore_stat_cache then
		if not isDefault or not isDefaultAtt then
			self2.StatCache[currentVersionStat] = statSelf
		end

		self2.StatCache2[currentVersionStat] = true
	end

	local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, statSelf)
	if getstat ~= nil then return translate(getstat) end

	return translate(statSelf)
end

