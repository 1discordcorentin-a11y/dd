-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/client/marnal_model_preload.lua
-- The game reads a weapon model from the disk the first time it has to show it: up to 150 ms, often in the middle
-- of a fight. The first play of a sound also stops the game, up to 20 ms. Read them all while the player joins instead,
-- piece by piece: the character screen of the game mode calls MarnalPreload.Work each frame and shows MarnalPreload.Progress.
-- What is not read by the end of that screen is read later, one piece at a time, while the player picks a character, is
-- dead or in the game menu.
-- cl_marnal_model_preload 0 leaves the weapon models and sounds out from the next map on.
MarnalPreload = {
	Held = false, -- true while a loading screen does the work itself
	Nations = {}, -- weapon nations to read first, such as {fr = true}
	TextureSize = 0 -- estimated graphics memory taken by the models read here, in bytes
}

local LATER_INTERVAL = 0.1
local SIDES = {fr = true, ru = true}
local TIMER_NAME = "MarnalPreloadWeaponModels"
local sources, tasks, position = {}, {}, 1
local listed = false

-- list(addTask) runs in a coroutine: it can yield to stay short. The sources run in the order of their names, and one
-- added after the start of the work still gets its turn.
function MarnalPreload.Add(name, list)
	sources[name] = list
	listed = false
end

-- Returns the weapons that the player can carry, those of their side first, then the weapons of the other side.
-- Before the first character is made, the player can carry them all.
function MarnalPreload.GetWeapons()
	local own, neutral, enemy = {}, {}, {}
	local hasSide = next(MarnalPreload.Nations) ~= nil
	local registry = MARNAL_WEAPONS and MARNAL_WEAPONS.Registry or {}
	local assignments = MARNAL_WEAPONS and MARNAL_WEAPONS.Config and MARNAL_WEAPONS.Config.Assignments or {}

	for _, weapon in ipairs(weapons.GetList()) do
		local class = weapon.ClassName

		if weapon.Spawnable and weapons.IsBasedOn(class, "tfa_gun_base") then
			local nation = assignments[class] or registry[class] and registry[class].nation or ""
			local list = neutral

			if MarnalPreload.Nations[nation] then
				list = own
			elseif hasSide and SIDES[nation] then
				list = enemy
			end

			list[#list + 1] = weapon
		end
	end

	return table.Add(own, neutral), enemy
end

local function addTask(task)
	tasks[#tasks + 1] = task
end

-- Each source has its own coroutine: one that breaks stops there, and the next one goes on.
local current, lister

local function listNext()
	if not lister then
		local names = table.GetKeys(sources)
		table.sort(names)
		current = names[1]

		if not current then return false end

		lister = coroutine.create(sources[current])
		sources[current] = nil
	end

	local ok, err = coroutine.resume(lister, addTask)
	if not ok then ErrorNoHalt("[MarnalPreload] ", current, ": ", err, "\n") end
	if coroutine.status(lister) == "dead" then lister = nil end

	return true
end

-- Does one piece of the work. Returns false once everything is read.
local function step()
	if not listed then
		listed = not listNext()

		return true
	end

	local task = tasks[position]
	if not task then return false end

	position = position + 1
	ProtectedCall(task) -- one broken file does not stop the others

	return true
end

-- Works for that many seconds at most, plus the end of the piece in progress. Returns false once everything is read.
function MarnalPreload.Work(seconds)
	local limit = SysTime() + seconds

	repeat
		if not step() then return false end
	until SysTime() >= limit

	return true
end

function MarnalPreload.Progress()
	return listed and math.min(1, (position - 1) / math.max(1, #tasks)) or 0
end

-- a short stop goes unnoticed then
local function isIdle(ply)
	return not ply:Alive() or gui.IsGameUIVisible() or ply.InChar and not ply:InChar()
end

timer.Create(TIMER_NAME, LATER_INTERVAL, 0, function()
	if MarnalPreload.Held or not IsValid(LocalPlayer()) or not isIdle(LocalPlayer()) then return end

	if not step() then
		timer.Remove(TIMER_NAME)
	end
end)

if jit.arch ~= "x64" then return end -- a 32-bit game could run out of memory

local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local MAX_SOUND_SIZE = 50 * 1024 * 1024 -- the game forgets the oldest sounds when it holds too many
local MAX_TEXTURE_SIZE = 150 * 1024 * 1024 -- the game never frees them before the next map, and some graphics cards hold 4 GB in all
local BYTES_PER_PIXEL = 4 / 3 -- DXT5 image and its smaller copies
local TEXTURE_KEYS = {"$basetexture", "$bumpmap", "$phongexponenttexture", "$envmapmask", "$selfillummask", "$detail"}
local CASINGS = {"models/tfa/pistolshell.mdl", "models/tfa/rifleshell.mdl", "models/tfa/shotgunshell.mdl"} -- of the tfa_shell effect
-- images of the muzzle flashes, sparks, smokes and lasers: the first shot of the game waited for them
local EFFECT_IMAGES = {
	"effects/muzzleflashx_nemole", "effects/muzzleflashx_nemole_w", "effects/scotchmuzzleflash1", "effects/scotchmuzzleflash4", "effects/scotchmuzzleflashw",
	"effects/yellowflare", "effects/select_ring", "particles/smokey", "particle/particle_smokegrenade", "sprites/heatwave",
	MarnalPackChemins.Material("cable/smoke"), MarnalPackChemins.Material("effects/tfalaserdot")
}
local enabled = CreateClientConVar("cl_marnal_model_preload", "1", true, false, "Read the weapon models and sounds before the first fight", 0, 1)

local known, soundSize, knownTextures = {}, 0, {}

-- Five groups: what the other players show, their attachments, the sounds, the view models, their attachments.
local function listFiles(list)
	local groups = {{}, {}, {}, {}, {}}

	local function addModel(group, path)
		if not isstring(path) then return end

		path = string.lower(MarnalPackChemins.Model(path))

		if known[path] then return end

		known[path] = true

		local exists = file.Exists(path, "GAME")

		coroutine.yield() -- looking through all the packs takes up to 1 ms

		if exists then
			group[#group + 1] = {model = path}
		end
	end

	-- lasers and lights that no weapon can carry any more (marnal_set_aside.lua)
	local function isSetAside(name)
		return MarnalSetAside.Attachments.ins2_ub_laser and isstring(name)
			and (string.StartWith(name, "laser") or string.StartWith(name, "flashlight"))
	end

	local function addElements(group, elements)
		if not istable(elements) then return end

		for name, element in pairs(elements) do
			if istable(element) and not isSetAside(name) then
				addModel(group, element.model)
			end
		end
	end

	-- A sound script holds one file, or several to pick from.
	local function addSound(group, name)
		local script = isstring(name) and sound.GetProperties(name)
		local waves = script and script.sound or name

		for _, wave in ipairs(istable(waves) and waves or {waves}) do
			local path = isstring(wave) and string.lower(string.gsub(wave, "^[%*#@><%^%)%(}%$!%?]+", ""))

			if path and not known[path] and string.find(path, "%.%a+$") then
				known[path] = true

				local size = file.Size("sound/" .. path, "GAME") or 0

				coroutine.yield()

				if size > 0 and soundSize + size <= MAX_SOUND_SIZE then
					soundSize = soundSize + size
					group[#group + 1] = {sound = wave}
				end
			end
		end
	end

	local function addShotSounds(group, shot)
		if not istable(shot) then return end

		for key, value in pairs(shot) do
			if isstring(key) and string.find(key, "Sound", 1, true) then
				addSound(group, value)
			end
		end
	end

	for _, path in ipairs(CASINGS) do
		addModel(groups[2], path)
	end

	for _, weapon in ipairs(list) do
		local class = weapon

		while class do
			addModel(groups[1], class.WorldModel)
			addElements(groups[2], class.WorldModelElements)
			addElements(groups[2], class.WElements)
			addModel(groups[2], class.LuaShellModel)
			addShotSounds(groups[3], class.Primary)
			addShotSounds(groups[3], class.Secondary)
			addModel(groups[4], class.ViewModel)
			addElements(groups[5], class.ViewModelElements)
			addElements(groups[5], class.VElements)
			class = class.Base ~= class.ClassName and weapons.GetStored(class.Base)
		end
	end

	return groups
end

local function countTextures(model)
	for _, name in ipairs(model:GetMaterials()) do
		local material = Material(name)

		for _, key in ipairs(TEXTURE_KEYS) do
			local texture = material:GetTexture(key)

			if texture and not texture:IsErrorTexture() and not knownTextures[texture:GetName()] then
				knownTextures[texture:GetName()] = true
				MarnalPreload.TextureSize = MarnalPreload.TextureSize + texture:Width() * texture:Height() * BYTES_PER_PIXEL
			end
		end
	end
end

local function loadFile(entry)
	if entry.sound then
		local patch = CreateSound(LocalPlayer(), entry.sound)
		patch:PlayEx(0, 100)
		patch:Stop()

		return
	end

	if MarnalPreload.TextureSize >= MAX_TEXTURE_SIZE then return end

	local model = ClientsideModel(entry.model, RENDERGROUP_OTHER)

	if IsValid(model) then
		countTextures(model)
		model:Remove()
	end
end

-- a particle too small and too short to be seen makes the game read its image
local function loadEffectImages()
	local emitter = ParticleEmitter(vector_origin)
	if not emitter then return end

	for _, path in ipairs(EFFECT_IMAGES) do
		local particle = emitter:Add(path, vector_origin)

		if particle then
			particle:SetDieTime(0.01)
			particle:SetStartSize(0)
			particle:SetEndSize(0)
			particle:SetStartAlpha(0)
			particle:SetEndAlpha(0)
		end
	end

	emitter:Finish()
end

MarnalPreload.Add("weapon models", function(add)
	if not enabled:GetBool() then return end

	add(loadEffectImages)

	local ownWeapons, enemyWeapons = MarnalPreload.GetWeapons()
	local own, enemy = listFiles(ownWeapons), listFiles(enemyWeapons)

	-- The view models of the other side stay out: the player only sees them after picking up such a weapon.
	for _, group in ipairs({own[1], own[2], own[3], own[4], enemy[1], enemy[2], enemy[3], own[5]}) do
		for _, entry in ipairs(group) do
			add(function() loadFile(entry) end)
		end
	end
end)

