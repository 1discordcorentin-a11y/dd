-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/precache/client/cl_main.lua
local CFG = Aeris.Precache.Config

local SysTime = SysTime
local string_GetExtensionFromFilename = string.GetExtensionFromFilename

local SOUND_PREFIX_LEN = #"sound/" + 1
local MATERIAL_PREFIX_LEN = #"materials/" + 1

local PRECACHERS = {
	models = function(sPath)
		util.PrecacheModel(sPath)
	end,
	sounds = function(sPath)
		util.PrecacheSound(string.sub(sPath, SOUND_PREFIX_LEN))
	end,
	materials = function(sPath)
		Argon:Material(string.sub(sPath, MATERIAL_PREFIX_LEN))
	end,
	particles = function(sName)
		PrecacheParticleSystem(sName)
	end
}

Aeris.Precache.tQueue = Aeris.Precache.tQueue or {}

function Aeris.Precache:IsRunning()
	return self.State ~= nil and self.State.phase ~= "finished"
end

function Aeris.Precache:DeferAction(fnCallback)
	if not isfunction(fnCallback) or not self:IsRunning() then return false end

	table.insert(self.tQueue, fnCallback)

	return true
end

local function CollectParticles(tSeen, tItems)
	local tAttacks = Aeris.Fight and Aeris.Fight.Attacks
	if not tAttacks then return end

	for _, tAttack in pairs(tAttacks) do
		for sKey, xValue in pairs(tAttack) do
			local bParticle = isstring(xValue) and sKey ~= "ZaParticle" and string.find(sKey, "Particle", 1, true)
			if bParticle and not tSeen[xValue] then
				tSeen[xValue] = true
				table.insert(tItems, xValue)
			end
		end
	end
end

local function BuildCategories()
	local tCategories = {}

	for iIndex, tDef in ipairs(CFG.Categories) do
		local tCat = {
			id = tDef.id,
			name = tDef.name,
			weight = tDef.weight,
			icon = tDef.icon,
			extensions = tDef.extensions,
			items = {},
			seen = {},
			dirs = table.Copy(tDef.roots),
			loaded = 0
		}

		for _, sFile in ipairs(tDef.files) do
			if file.Exists(sFile, "GAME") then
				tCat.seen[sFile] = true
				table.insert(tCat.items, sFile)
			end
		end

		if tDef.id == "particles" then
			CollectParticles(tCat.seen, tCat.items)
		elseif tDef.id == "attacks" then
			tCat.items = table.GetKeys(Aeris.ZaFx.Names)
		end

		tCategories[iIndex] = tCat
	end

	return tCategories
end

local function ScanDirectory(tCat, sDir)
	local tFiles, tDirs = file.Find(sDir .. "/*", "GAME")

	for _, sFile in ipairs(tFiles or {}) do
		local sPath = sDir .. "/" .. sFile
		local sExt = string_GetExtensionFromFilename(sFile)
		if tCat.extensions[sExt] and not tCat.seen[sPath] then
			tCat.seen[sPath] = true
			table.insert(tCat.items, sPath)
		end
	end

	for _, sSub in ipairs(tDirs or {}) do
		local sPath = sDir .. "/" .. sSub
		if not CFG.SkippedDirs[sPath] then table.insert(tCat.dirs, sPath) end
	end
end

local function StepScan(tState, flDeadline)
	for _, tCat in ipairs(tState.categories) do
		while #tCat.dirs > 0 do
			if SysTime() > flDeadline then return false end

			ScanDirectory(tCat, table.remove(tCat.dirs))
		end
	end

	return true
end

local function StepItem(tState, tCat)
	tState.current = tCat.items[tCat.loaded + 1]
	PRECACHERS[tCat.id](tState.current)

	return tCat.loaded + 1
end

local function StepAttacks(tState, tCat, flDeadline)
	ZaPcf.StepPreload(flDeadline)

	local iDone, iTotal, sKey = ZaPcf.GetPreloadProgress()
	tState.current = Aeris.ZaFx.Names[sKey]

	return #tCat.items * iDone / iTotal
end

local function StepLoad(tState, flDeadline)
	local tCat = tState.categories[tState.catIndex]

	while tCat do
		local fnStep = tCat.id == "attacks" and StepAttacks or StepItem

		while tCat.loaded < #tCat.items do
			if SysTime() > flDeadline then return false end

			tCat.loaded = fnStep(tState, tCat, flDeadline)
		end

		tState.catIndex = tState.catIndex + 1
		tCat = tState.categories[tState.catIndex]
	end

	return true
end

local function StartLoading(tState)
	local iTotal = 0
	for _, tCat in ipairs(tState.categories) do
		tCat.seen = nil
		iTotal = iTotal + #tCat.items
	end

	tState.total = iTotal
	tState.phase = "load"
	tState.loadStart = SysTime()
end

local function Tick()
	local tState = Aeris.Precache.State
	if not tState then return end

	local flDeadline = SysTime() + (system.HasFocus() and CFG.FrameBudget or CFG.UnfocusedBudget)

	if tState.phase == "scan" and StepScan(tState, flDeadline) then
		StartLoading(tState)
	end

	if tState.phase == "load" and StepLoad(tState, flDeadline) then
		tState.phase = "done"
		tState.current = nil
		tState.duration = SysTime() - tState.loadStart
		hook.Remove("Think", "Aeris:Precache:Process")
		hook.Run("Aeris:Precache:Done", tState)
	end
end

function Aeris.Precache:GetProgress()
	local flDone, flTotal = 0, 0
	for _, tCat in ipairs(self.State.categories) do
		flDone = flDone + tCat.loaded * tCat.weight
		flTotal = flTotal + #tCat.items * tCat.weight
	end

	return flTotal > 0 and flDone / flTotal or 0
end

function Aeris.Precache:GetETA()
	local tState = self.State
	if not tState or tState.phase ~= "load" then return nil end

	local flDone = self:GetProgress()
	if flDone == 0 then return nil end

	return (SysTime() - tState.loadStart) * (1 - flDone) / flDone
end

function Aeris.Precache:Start()
	if self.State then return end

	self.State = {
		phase = "scan",
		categories = BuildCategories(),
		catIndex = 1,
		total = 0
	}

	hook.Add("Think", "Aeris:Precache:Process", Tick)
	self:OpenInterface()
end

function Aeris.Precache:Finish()
	if not self.State then return end

	self.State.phase = "finished"
	hook.Remove("Think", "Aeris:Precache:Process")

	local tQueue = self.tQueue
	self.tQueue = {}

	for _, fnCallback in ipairs(tQueue) do
		fnCallback()
	end

	hook.Run("Aeris:Precache:Finished")
end

hook.Add("InitPostEntity", "Aeris:Precache:Start", function()
	if not CFG.Enabled then return end

	Aeris.Precache:Start()
end)

