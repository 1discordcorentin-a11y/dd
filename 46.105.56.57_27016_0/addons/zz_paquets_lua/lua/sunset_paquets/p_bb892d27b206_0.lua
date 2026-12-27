-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_bb892d27b206.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_darkrp.lua",[=[
local TFA_PocketBlock = {}
TFA_PocketBlock["tfa_ammo_357"] = true
TFA_PocketBlock["tfa_ammo_ar2"] = true
TFA_PocketBlock["tfa_ammo_buckshot"] = true
TFA_PocketBlock["tfa_ammo_c4"] = true
TFA_PocketBlock["tfa_ammo_frags"] = true
TFA_PocketBlock["tfa_ammo_ieds"] = true
TFA_PocketBlock["tfa_ammo_nervegas"] = true
TFA_PocketBlock["tfa_ammo_nuke"] = true
TFA_PocketBlock["tfa_ammo_pistol"] = true
TFA_PocketBlock["tfa_ammo_proxmines"] = true
TFA_PocketBlock["tfa_ammo_rockets"] = true
TFA_PocketBlock["tfa_ammo_smg"] = true
TFA_PocketBlock["tfa_ammo_smg1_grenade"] = true
TFA_PocketBlock["tfa_ammo_smg1_grenade_large"] = true
TFA_PocketBlock["tfa_ammo_sniper_rounds"] = true
TFA_PocketBlock["tfa_ammo_stickynades"] = true
TFA_PocketBlock["tfa_ammo_winchester"] = true

local function TFA_PockBlock(ply, wep) --Get it, because cockblock, hehe.....  so mature.
	if not IsValid(wep) then return end
	local class = wep:GetClass()
	if TFA_PocketBlock[class] then return false end
end

hook.Add("canPocket", "TFA_PockBlock", TFA_PockBlock)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_data.lua",[=[
-- This file is holding seamless translation of older versions of data to newer
-- versions of data

TFA.LatestDataVersion = 1

TFA.DataVersionMapping = {
	[0] = {
		{
			old_path = "DrawCrosshairIS",
			new_path = "DrawCrosshairIronSights",
		},

		{
			old_path = "FiresUnderwater",
			new_path = "Primary.FiresUnderwater",
		},

		{
			old_path = "PenetrationMaterials",
			new_path = "Primary.PenetrationMaterials",
		},

		{
			old_path = "MaxPenetrationCounter",
			new_path = "Primary.MaxSurfacePenetrationCount",
		},

		{
			old_path = "MaxPenetration",
			new_path = "Primary.MaxSurfacePenetrationCount",
		},

		{
			old_path = "IronRecoilMultiplier",
			new_path = "Primary.IronRecoilMultiplier",
		},

		{
			old_path = "MoveSpeed",
			new_path = "RegularMoveSpeedMultiplier",
		},

		{
			old_path = "IronSightsMoveSpeed",
			new_path = "AimingDownSightsSpeedMultiplier",
		},

		{
			old_path = "Shotgun",
			new_path = "LoopedReload",
		},

		{
			old_path = "ShellTime",
			new_path = "LoopedReloadInsertTime",
		},

		{
			old_path = "CrouchPos",
			new_path = "CrouchViewModelPosition",
		},

		{
			old_path = "CrouchAng",
			new_path = "CrouchViewModelAngle",
		},

		{
			old_path = "data.ironsights",
			new_path = "Secondary.IronSightsEnabled",
			upgrade = function(value) return value == 1 end,
			downgrade = function(value) return value and 1 or 0 end,
		},

		{
			old_path = "Secondary.IronFOV",
			new_path = "Secondary.OwnerFOV",
		},

		{
			old_path = "IronViewModelFOV",
			new_path = "Secondary.ViewModelFOV",
		},

		{
			old_path = "DoProceduralReload",
			new_path = "IsProceduralReloadBased",
		},

		{
			old_path = "ProceduralReloadEnabled",
			new_path = "IsProceduralReloadBased",
		},

		{
			old_path = "Akimbo",
			new_path = "IsAkimbo",
		},

		{
			old_path = "AkimboHUD",
			new_path = "EnableAkimboHUD",
		},

		{
			old_path = "IronInSound",
			new_path = "Secondary.IronSightsInSound",
		},

		{
			old_path = "IronOutSound",
			new_path = "Secondary.IronSightsOutSound",
		},

		{
			old_path = "DisableChambering",
			new_path = "Primary.DisableChambering",
		},

		{
			old_path = "DisplayFalloff",
			new_path = "Primary.DisplayFalloff",
		},

		{
			old_path = "SpreadBiasYaw",
			new_path = "Primary.SpreadBiasYaw",
		},

		{
			old_path = "SpreadBiasPitch",
			new_path = "Primary.SpreadBiasPitch",
		},

		{
			old_path = "VMPos",
			new_path = "ViewModelPosition",
		},

		{
			old_path = "VMAng",
			new_path = "ViewModelAngle",
		},

		{
			old_path = "VMPos_Additive",
			new_path = "AdditiveViewModelPosition",
		},

		{
			old_path = "RunSightsPos",
			new_path = "SprintViewModelPosition",
		},

		{
			old_path = "RunSightsAng",
			new_path = "SprintViewModelAngle",
		},

		{
			old_path = "IronSightsPos",
			new_path = "IronSightsPosition",
		},

		{
			old_path = "IronSightsAng",
			new_path = "IronSightsAngle",
		},

		{
			old_path = "Bodygroups_V",
			new_path = "ViewModelBodygroups",
		},

		{
			old_path = "Bodygroups_W",
			new_path = "WorldModelBodygroups",
		},

		{
			old_path = "CenteredPos",
			new_path = "CenteredViewModelPosition",
		},

		{
			old_path = "CenteredAng",
			new_path = "CenteredViewModelAngle",
		},

		{
			old_path = "Offset",
			new_path = "WorldModelOffset",
		},

		{
			old_path = "ProceduralHolsterPos",
			new_path = "ProceduralHolsterPosition",
		},

		{
			old_path = "ProceduralHolsterAng",
			new_path = "ProceduralHolsterAngle",
		},

		{
			old_path = "VElements",
			new_path = "ViewModelElements",
		},

		{
			old_path = "WElements",
			new_path = "WorldModelElements",
		},
	}
}

local function identity(...) return ... end

for version = 0, #TFA.DataVersionMapping do
	for i, data in ipairs(TFA.DataVersionMapping[version]) do
		if not isfunction(data.upgrade) then data.upgrade = identity end
		if not isfunction(data.downgrade) then data.downgrade = identity end
	end
end

TFA.PathParseCache = {}
TFA.PathParseCacheTR = {}
TFA.StatPathRemapCache = {}
TFA.PathParseCacheDirect = {}
TFA.PathParseChildren = {}

local PathParseCache = TFA.PathParseCache
local PathParseCacheTR = TFA.PathParseCacheTR
local PathParseCacheDirect = TFA.PathParseCacheDirect
local StatPathRemapCache = TFA.StatPathRemapCache
local PathParseChildren = TFA.PathParseChildren
local string_Explode = string.Explode
local ipairs = ipairs
local pairs = pairs
local string_sub = string.sub
local tonumber = tonumber
local table_Copy = table.Copy
local table_concat = table.concat
local istable = istable
local string_format = string.format

local function doDowngrade(path, migrations)
	for i, data in ipairs(migrations) do
		if data.new_path == path then
			return data.old_path, data.upgrade
		elseif path:StartWith(data.new_path) and path[#data.new_path + 1] == '.' then
			return data.old_path .. path:sub(#data.new_path + 1), data.upgrade
		end
	end

	return path
end

local function doUpgrade(path, migrations)
	for i, data in ipairs(migrations) do
		if data.old_path == path then
			return data.new_path, data.downgrade
		elseif path:StartWith(data.old_path) and path[#data.old_path + 1] == '.' then
			return data.new_path .. path:sub(#data.old_path + 1), data.downgrade
		end
	end

	return path
end

function TFA.RemapStatPath(path, path_version, structure_version)
	local cache_path = path

	if path_version == nil then path_version = 0 end
	if structure_version == nil then structure_version = 0 end

	-- version do not match
	if path_version ~= structure_version then
		cache_path = string_format("%d_%d_%s", path_version, structure_version, path)
	end

	local get_cache = StatPathRemapCache[cache_path]
	if get_cache ~= nil then return get_cache end

	if cache_path ~= path then
		-- downgrade path
		if path_version > structure_version then
			for version = path_version, structure_version, -1 do
				local mapping = TFA.DataVersionMapping[version]

				if istable(mapping) then
					path = doDowngrade(path, mapping)
				end
			end
		else -- upgrade path
			for version = path_version, structure_version do
				local mapping = TFA.DataVersionMapping[version]

				if istable(mapping) then
					path = doUpgrade(path, mapping)
				end
			end
		end
	end

	StatPathRemapCache[cache_path] = path
	return StatPathRemapCache[cache_path]
end

function TFA.GetStatPathChildren(path, path_version, structure_version)
	-- version do not match
	if path_version ~= structure_version then
		path = TFA.RemapStatPath(path, path_version, structure_version)
	end

	if not PathParseChildren[path] then
		TFA.GetStatPath(path, path_version, structure_version)
	end

	return PathParseChildren[path].list
end

local function concat_to(tab, to)
	local str = tab[1]

	for i = 2, to do
		str = str .. '.' .. tab[i]
	end

	return str
end

local function concat_from(tab, from)
	local str = tab[from]

	for i = from + 1, #tab do
		str = str .. '.' .. tab[i]
	end

	return str
end

-- SUNSET PERF 28/10/2026 : les armes du serveur sont en version de donnees 0 et
-- GetStatL demande la 1 : chaque lecture de stat (20 a 25 par joueur arme et par
-- tick) refaisait un string.format("%d_%d_%s") juste pour retrouver le cache. Memo
-- direct [traduit][version demandee][version arme][chemin] -> meme resultat.
local PathFast = { [false] = {}, [true] = {} }

local function PathFastStore(no_translate, path_version, structure_version, path, entry)
	local t1 = PathFast[no_translate and true or false]
	local t2 = t1[path_version]
	if not t2 then t2 = {} t1[path_version] = t2 end
	local t3 = t2[structure_version]
	if not t3 then t3 = {} t2[structure_version] = t3 end
	t3[path] = entry
end

function TFA.GetStatPath(path, path_version, structure_version, no_translate)
	local cache_path = path

	if path_version == nil then path_version = 0 end
	if structure_version == nil then structure_version = 0 end

	local fast = PathFast[no_translate and true or false][path_version]
	fast = fast and fast[structure_version]
	fast = fast and fast[path]
	if fast then return fast[1], fast[2], fast[3] end

	local path_orig = path

	-- version do not match
	if path_version ~= structure_version then
		cache_path = string_format("%d_%d_%s", path_version, structure_version, path)
	end

	local _PathParseCache = no_translate and PathParseCacheTR or PathParseCache
	local get_cache = _PathParseCache[cache_path]
	if get_cache ~= nil then
		PathFastStore(no_translate, path_version, structure_version, path_orig, get_cache)
		return get_cache[1], get_cache[2], get_cache[3]
	end

	local fn, fnGet

	if cache_path ~= path then
		-- downgrade
		if path_version > structure_version then
			for version = path_version, structure_version, -1 do
				local mapping = TFA.DataVersionMapping[version]

				if istable(mapping) then
					path, fnGet = doDowngrade(path, mapping)

					if fnGet and fnGet ~= identity then
						if not fn then
							fn = fnGet
						else
							local _fn = fn
							function fn(...) return fnGet(_fn(...)) end
						end
					end
				end
			end
		else -- upgrade
			for version = path_version, structure_version do
				local mapping = TFA.DataVersionMapping[version]

				if istable(mapping) then
					path, fnGet = doUpgrade(path, mapping)

					if fnGet and fnGet ~= identity then
						if not fn then
							fn = fnGet
						else
							local _fn = fn
							function fn(...) return fnGet(_fn(...)) end
						end
					end
				end
			end
		end
	end

	get_cache = string_Explode(".", path, false)

	do
		local children = PathParseChildren[get_cache[1]]

		if not children then
			children = {
				list = {get_cache[1]},
				children = {}
			}

			PathParseChildren[get_cache[1]] = children
		end

		local childrens = {children}

		for i = 2, #get_cache do
			local obj = get_cache[i]
			local path2 = concat_to(get_cache, i)

			for i3 = 1, #childrens do
				local list = childrens[i3].list
				local hit = false

				for i2 = 1, #list do
					if list[i2] == path2 then
						hit = true
						break
					end
				end

				if not hit then
					table.insert(list, path2)
				end
			end

			if not children.children[obj] then
				children.children[obj] = {
					list = {path2},
					children = {}
				}
			end

			if not PathParseChildren[path2] then
				PathParseChildren[path2] = {
					list = {path2},
					children = {}
				}
			end

			children = children.children[obj]
			table.insert(childrens, children)
			table.insert(childrens, PathParseChildren[path2])
		end
	end

	if not no_translate then
		if get_cache[1] == "Primary" then
			get_cache[1] = "Primary_TFA"
		elseif get_cache[1] == "Secondary" then
			get_cache[1] = "Secondary_TFA"
		end
	end

	for k, v in ipairs(get_cache) do
		get_cache[k] = tonumber(v) or v
	end

	local entry = {get_cache, path, fn or identity}
	_PathParseCache[cache_path] = entry
	PathFastStore(no_translate, path_version, structure_version, path_orig, entry)
	return get_cache, path, fn or identity
end

function TFA.GetStatPathRaw(path)
	local get_cache = PathParseCacheDirect[path]
	if get_cache ~= nil then return get_cache end

	local t_stbl = string_Explode(".", path, false)

	for k, v in ipairs(t_stbl) do
		t_stbl[k] = tonumber(v) or v
	end

	PathParseCacheDirect[path] = t_stbl
	return t_stbl
end

local GetStatPathRaw = TFA.GetStatPathRaw

do
	local function get(self, path)
		local value = self[path[1]]

		for i = 2, #path do
			if not istable(value) then return end
			value = value[path[i]]
		end

		return value
	end

	local function set(self, path, val)
		if #path == 1 then
			if self[path[1]] == nil then
				self[path[1]] = val
			end

			return
		end

		local value = self[path[1]]

		if value == nil then
			self[path[1]] = {}
			value = self[path[1]]
		end

		for i = 2, #path - 1 do
			if not istable(value) then return end
			if value[path[i]] == nil then value[path[i]] = {} end
			value = value[path[i]]
		end

		if istable(value) and value[path[#path]] == nil then
			value[path[#path]] = val
		elseif not istable(value) then
			print('[TFA Base] unable to fill gap for older version in meta structure of ' .. table_concat(path, '.'))
		end
	end

	function TFA.FillMissingMetaValues(SWEP)
		for version = TFA.LatestDataVersion, 0, -1 do
			local mapping = TFA.DataVersionMapping[version]

			if istable(mapping) then
				for i, data in ipairs(mapping) do
					local getVal = get(SWEP, GetStatPathRaw(data.new_path))

					if getVal ~= nil then
						set(SWEP, GetStatPathRaw(data.old_path), data.downgrade(getVal))
					end
				end
			end
		end
	end
end

if CLIENT then
	concommand.Add("cl_tfa_data_translatestat", function(ply, cmd, args, argStr)
		if #args <= 0 then
			print("Usage: " .. cmd .. " <stat name>")

			return
		end

		for _, arg in ipairs(args) do
			if string.StartsWith(arg, "SWEP.") or string.StartsWith(arg, "self.") then
				arg = string.sub(arg, 6)
			end

			local _, path, _ = TFA.GetStatPath(arg, 0, TFA.LatestDataVersion)
			if path then
				print("SWEP." .. arg .. " => SWEP." .. path .. " (at data version " .. TFA.LatestDataVersion .. ")")
			else
				print("Unable to lookup updated stat path for " .. arg)
			end
		end
	end)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_effects.lua",[=[
TFA.Effects = TFA.Effects or {}
local Effects = TFA.Effects

Effects.Overrides = Effects.Overrides or {}
local Overrides = Effects.Overrides

function Effects.AddOverride(target, override)
	assert(type(target) == "string", "No target effect name or not a string")
	assert(type(override) == "string", "No override effect name or not a string")

	Overrides[target] = override
end

function Effects.GetOverride(target)
	if Overrides[target] then
		return Overrides[target]
	end

	return target
end

local util_Effect = util.Effect

function Effects.Create(effectName, effectData, allowOverride, ignorePredictionOrRecipientFilter)
	effectName = Effects.GetOverride(effectName)

	util_Effect(effectName, effectData, allowOverride, ignorePredictionOrRecipientFilter)
end

if SERVER then
	AddCSLuaFile("tfa/muzzleflash_base.lua")
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_envcheck.lua",[=[
local EmptyFunc = function() end

local debugInfoTbl = debug.getinfo(EmptyFunc)

local cv_do_check = CreateConVar("sv_tfa_envcheck", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Enable environment sanity checks and warnings?")

local function checkEnv(plyIn)
	if not cv_do_check:GetBool() then return end

	local function printFunc(msg, ...)
		msg = "[TFA Base] " .. msg

		if chat and chat.AddText then
			return chat.AddText(msg, ...)
		end

		return print(msg, ...)
	end

	if game.SinglePlayer() then
		if CLIENT then
			local found = false
			for _, wepDefTable in ipairs(weapons.GetList()) do
				if wepDefTable.Spawnable and weapons.IsBasedOn(wepDefTable.ClassName, "tfa_gun_base") then
					found = true

					break
				end
			end

			if not found then
				printFunc("Thank you for installing our weapons base! It appears that you have installed only the base itself, which does not include any weapons by default. Please install some weapons/packs that utilize TFA Base for full experience!")
			end
		end

		local shortsrc = debugInfoTbl.short_src

		if shortsrc:StartWith("addons") then -- legacy/unpacked addon
			local addonRootFolder = shortsrc:GetPathFromFilename():Replace("lua/tfa/modules/", "")

			if not file.Exists(addonRootFolder .. ".git", "GAME") then -- assume unpacked version by missing .git folder, which is ignored by gmad.exe
				printFunc("You are using unpacked version of TFA Base.\nWe only provide support for Steam Workshop version.")
			end
		end
	else
		local activeGamemode = engine.ActiveGamemode()
		local isRP = activeGamemode:find("rp")
				or activeGamemode:find("roleplay")
				or activeGamemode:find("serious")

		if isRP and (SERVER or (IsValid(plyIn) and (plyIn:IsAdmin() or plyIn:IsSuperAdmin()))) then
			print("You are running the base on DarkRP or DarkRP-derived gamemode. We can't guarantee that it will work correctly with any possible addons the server might have installed (especially the paid ones), so we don't provide support for RP gamemodes/servers. If you've encountered a conflict error with another addon, it's most likely that addon's fault. DO NOT CONTACT US ABOUT THAT!")
		end
	end

	timer.Simple(0, function()
		if not TFA.BASE_LOAD_COMPLETE or not TFA.SWEP_LOAD_COMPLETE then
			printFunc("Some of the base's modules have failed to load. You are probably going over Lua files limit. Try disabling some addons until you stop getting this error.")
		end
	end)
end

if CLIENT then
	hook.Add("HUDPaint", "TFA_CheckEnv", function()
		local ply = LocalPlayer()

		if not IsValid(ply) then return end

		hook.Remove("HUDPaint", "TFA_CheckEnv")

		checkEnv(ply)
	end)
else
	resource.AddWorkshop("2840031720")

	hook.Add("InitPostEntity", "TFA_CheckEnv", checkEnv)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_functions.lua",[=[
local gas_cl_enabled = GetConVar("cl_tfa_fx_gasblur")
local oldshell_cl_enabled = GetConVar("cl_tfa_legacy_shells")

local ScrW, ScrH = ScrW, ScrH

local BindToKeyTBL = {
	["ctrl"] = KEY_LCONTROL,
	["rctrl"] = KEY_LCONTROL,
	["alt"] = KEY_LALT,
	["ralt"] = KEY_RALT,
	["space"] = KEY_SPACE,
	["caps"] = KEY_CAPSLOCK,
	["capslock"] = KEY_CAPSLOCK,
	["tab"] = KEY_TAB,
	["back"] = KEY_BACKSPACE,
	["backspace"] = KEY_BACKSPACE,
	[0] = KEY_0,
	[1] = KEY_1,
	[2] = KEY_2,
	[3] = KEY_3,
	[4] = KEY_4,
	[5] = KEY_5,
	[6] = KEY_6,
	[7] = KEY_7,
	[8] = KEY_8,
	[9] = KEY_9
}

local alphabet = "abcdefghijklmnopqrstuvwxyz"

for i = 1, string.len(alphabet) do
	local sstr = string.sub( alphabet, i, i )
	BindToKeyTBL[ sstr ] =  string.byte( sstr ) - 86
end


local SoundChars = {
	["*"] = "STREAM",--Streams from the disc and rapidly flushed; good on memory, useful for music or one-off sounds
	["#"] = "DRYMIX",--Skip DSP, affected by music volume rather than sound volume
	["@"] = "OMNI",--Play the sound audible everywhere, like a radio voiceover or surface.PlaySound
	[">"] = "DOPPLER",--Left channel for heading towards the listener, Right channel for heading away
	["<"] = "DIRECTIONAL",--Left channel = front facing, Right channel = read facing
	["^"] = "DISTVARIANT",--Left channel = close, Right channel = far
	["("] = "SPATIALSTEREO_LOOP",--Position a stereo sound in 3D space; broken
	[")"] = "SPATIALSTEREO",--Same as above but actually useful
	["}"] = "FASTPITCH",--Low quality pitch shift
	["$"] = "CRITICAL",--Keep it around in memory
	["!"] = "SENTENCE",--NPC dialogue
	["?"] = "USERVOX"--Fake VOIP data; not that useful
}
local DefaultSoundChar = ")"

local SoundChannels = {
	["shoot"] = CHAN_WEAPON,
	["shootwrap"] = CHAN_STATIC,
	["misc"] = CHAN_AUTO
}


--Scope

local cv_rt

function TFA.RTQuality()
	if not cv_rt then
		cv_rt = GetConVar("cl_tfa_3dscope_quality")
	end

	return math.Clamp(cv_rt:GetInt(), cv_rt:GetMin(), cv_rt:GetMax())
end

--Sensitivity

local ss, fov_og, resrat, fov_cv

fov_cv = GetConVar("fov_desired")
function TFA.CalculateSensitivtyScale( fov_target, fov_src, screenscale )
	if not LocalPlayer():IsValid() then return 1 end
	resrat = ScrW() / ScrH()
	fov_og = fov_src or TFADUSKFOV or fov_cv:GetFloat()
	ss = screenscale or 1
	return math.Clamp(math.atan( resrat * math.tan(math.rad( fov_target / 2  ) ) ) / math.atan( resrat * math.tan( math.rad( fov_og / 2) ) ) / ss, 0, 1)
end

--Ammo

local AmmoTypesByName = {}
local AmmoTypesAdded = {}

function TFA.AddAmmo(id, name)
	if not AmmoTypesAdded[id] then
		AmmoTypesAdded[id] = true

		game.AddAmmoType({
			name = id
		})
	end

	if name and language then
		language.Add(id .. "_ammo", name)
	end

	if name then
		AmmoTypesByName[name] = AmmoTypesByName[name] or id

		return AmmoTypesByName[name]
	end

	return id
end

--Particles

function TFA.ParticleTracer( name,startPos,endPos,doWhiz,ent,att)
	if type(ent) ~= "number" and IsValid(ent) and ent.EntIndex then
		ent = ent:EntIndex()
	end
	if ent then
		att = att or -1
		return util.ParticleTracerEx(name,startPos,endPos,doWhiz,ent,att)
	else
		return util.ParticleTracerEx(name,startPos,endPos,doWhiz,0,-1)
	end
end

--Binds

function TFA.BindToKey( bind, default )
	return BindToKeyTBL[ string.lower( bind ) ] or default or KEY_C
end

--Sounds

function TFA.PatchSound( path, kind )
	local pathv
	local c = string.sub(path,1,1)

	if SoundChars[c] then
		pathv = string.sub( path, 2, string.len(path) )
	else
		pathv = path
	end

	local kindstr = kind
	if not kindstr then
		kindstr = DefaultSoundChar
	end
	if string.len(kindstr) > 1 then
		local found = false
		for k,v in pairs( SoundChars ) do
			if v == kind then
				kindstr = k
				found = true
				break
			end
		end
		if not found then
			kindstr = DefaultSoundChar
		end
	end

	return kindstr .. pathv
end

function TFA.AddSound( name, channel, volume, level, pitch, wave, char )
	char = char or ""

	local SoundData = {
		name = name,
		channel = channel or CHAN_AUTO,
		volume = volume or 1,
		level = level or 75,
		pitch = pitch or 100
	}

	if char ~= "" then
		if type(wave) == "string" then
			wave = TFA.PatchSound(wave, char)
		elseif type(wave) == "table" then
			local patchWave = table.Copy(wave)

			for k, v in pairs(patchWave) do
				patchWave[k] = TFA.PatchSound(v, char)
			end

			wave = patchWave
		end
	end

	SoundData.sound = wave

	sound.Add(SoundData)
end

function TFA.AddFireSound( id, path, wrap, kindv )
	kindv = kindv or ")"

	TFA.AddSound(id, wrap and SoundChannels.shootwrap or SoundChannels.shoot, 1, 120, {97, 103}, path, kindv)
end

function TFA.AddWeaponSound( id, path, kindv )
	kindv = kindv or ")"

	TFA.AddSound(id, SoundChannels.misc, 1, 80, {97, 103}, path, kindv)
end

--Frametime

--CVar Mediators
function TFA.GetGasEnabled()
	local enabled = false

	if gas_cl_enabled then
		enabled = gas_cl_enabled:GetBool()
	end

	return enabled
end

function TFA.GetLegacyShellsEnabled()
	local enabled = false

	if oldshell_cl_enabled then
		enabled = oldshell_cl_enabled:GetBool()
	end

	return enabled
end

local ejectionsmoke_cl_enabled = GetConVar("cl_tfa_fx_ejectionsmoke")
local muzzlesmoke_cl_enabled = GetConVar("cl_tfa_fx_muzzlesmoke")

function TFA.GetMZSmokeEnabled()
	local enabled = false

	if muzzlesmoke_cl_enabled then
		enabled = muzzlesmoke_cl_enabled:GetBool()
	end

	return enabled
end

function TFA.GetEJSmokeEnabled()
	local enabled = false

	if ejectionsmoke_cl_enabled then
		enabled = ejectionsmoke_cl_enabled:GetBool()
	end

	return enabled
end

local muzzleflashsmoke_cl_enabled = GetConVar("cl_tfa_fx_muzzleflashsmoke")

function TFA.GetMZFSmokeEnabled()
	local enabled = false

	if muzzleflashsmoke_cl_enabled then
		enabled = muzzleflashsmoke_cl_enabled:GetBool()
	end

	return enabled
end

local ricofx_cl_enabled = GetConVar("cl_tfa_fx_impact_ricochet_enabled")

function TFA.GetRicochetEnabled()
	local enabled = false

	if ricofx_cl_enabled then
		enabled = ricofx_cl_enabled:GetBool()
	end

	return enabled
end

--Local function for detecting TFA Base weapons.
function TFA.PlayerCarryingTFAWeapon(ply)
	if not ply then
		if CLIENT then
			if LocalPlayer():IsValid() then
				ply = LocalPlayer()
			else
				return false, nil, nil
			end
		elseif game.SinglePlayer() then
			ply = Entity(1)
		else
			return false, nil, nil
		end
	end

	if not (IsValid(ply) and ply:IsPlayer() and ply:Alive()) then return end
	local wep = ply:GetActiveWeapon()

	if IsValid(wep) then
		if (wep.IsTFAWeapon) then return true, ply, wep end

		return false, ply, wep
	end

	return false, ply, nil
end

local sv_cheats = GetConVar("sv_cheats")
local host_timescale = GetConVar("host_timescale")

function TFA.FrameTime()
	return engine.TickInterval() * game.GetTimeScale() * (sv_cheats:GetBool() and host_timescale:GetFloat() or 1)
end

local buffer = {}

function TFA.tbezier(t, values, amount)
	assert(isnumber(t), 't is not a number')
	assert(t >= 0 and t <= 1, '0 <= t <= 1!')
	assert(#values >= 2, 'at least two values must be provided')
	amount = amount or #values
	local a, b = values[1], values[2]

	-- linear
	if amount == 2 then
		return a + (b - a) * t
	-- square
	elseif amount == 3 then
		return (1 - t) * (1 - t) * a + 2 * t * (1 - t) * b + t * t * values[3]
	-- cube
	elseif amount == 4 then
		return (1 - t) * (1 - t) * (1 - t) * a + 3 * t * (1 - t) * (1 - t) * b + 3 * t * t * (1 - t) * values[3] + t * t * t * values[4]
	end

	for point = 1, amount do
		local point1 = values[point]
		local point2 = values[point + 1]
		if not point2 then break end
		buffer[point] = point1 + (point2 - point1) * t
	end

	return TFA.tbezier(t, buffer, amount - 1)
end

if DLib and math.tbezier and isfunction(math.tbezier) then
	TFA.tbezier = math.tbezier
end

function TFA.Quintic(t)
	return t * t * t * (t * (t * 6 - 15) + 10)
end

function TFA.Cosine(t)
	return (1 - math.cos(t * math.pi)) / 2
end

function TFA.Sinusine(t)
	return (1 - math.sin(t * math.pi)) / 2
end

function TFA.Cubic(t)
	return -2 * t * t * t + 3 * t * t
end

function TFA.UnfoldBaseClass(tableInput, tableOutput)
	if tableOutput == nil then tableOutput = tableInput end
	if not istable(tableInput) or not istable(tableOutput) then return tableOutput end

	if tableInput ~= tableOutput then
		for k, v in pairs(tableInput) do
			if tableOutput[k] == nil then
				tableOutput[k] = v
			end
		end
	end

	if istable(tableInput.BaseClass) then
		TFA.UnfoldBaseClass(tableInput.BaseClass, tableOutput)
	end

	return tableOutput
end

if CLIENT then
	local cvar_scale = GetConVar("cl_tfa_hud_scale")
	local sscache = {}

	function TFA.ScaleH(num)
		if not sscache[num] then
			sscache[num] = num * (ScrH() / 1080) * cvar_scale:GetFloat()
		end

		return sscache[num]
	end

	local function EmptyCache()
		sscache = {}
	end

	cvars.AddChangeCallback("cl_tfa_hud_scale", EmptyCache, "TFA_ClearSScaleCache")
	hook.Add("OnScreenSizeChanged", "_TFA_DropSScaleCache", EmptyCache)

	local color_black = Color(0, 0, 0, 255)
	function TFA.DrawTextShadowed(text, font, x, y, color, shadowlength, shadowcolor)
		shadowlength = shadowlength or 2
		shadowcolor = shadowcolor or ColorAlpha(color_black, color.a)

		surface.SetFont(font)

		surface.SetTextPos(x + shadowlength, y + shadowlength)
		surface.SetTextColor(shadowcolor.r, shadowcolor.g, shadowcolor.b, shadowcolor.a)
		surface.DrawText(text)

		surface.SetTextPos(x, y)
		surface.SetTextColor(color.r, color.g, color.b, color.a)
		surface.DrawText(text)
	end

	local band = bit.band
	function TFA.ShouldSkipVMDraw(ent, wep, flags)
		if not flags then return false end

		if band(flags, STUDIO_SSAODEPTHTEXTURE) == STUDIO_SSAODEPTHTEXTURE or band(flags, STUDIO_SHADOWDEPTHTEXTURE) == STUDIO_SHADOWDEPTHTEXTURE then
			return true
		end

		return false
	end
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_hooks.lua",[=[
local TFA = TFA

TFA.INSPECTION_IMPULSE = 148
TFA.BASH_IMPULSE = 149
TFA.CYCLE_FIREMODE_IMPULSE = 150
TFA.CYCLE_SAFETY_IMPULSE = 151

TFA.INSPECTION_IMPULSE_STRING = "148"
TFA.BASH_IMPULSE_STRING = "149"
TFA.CYCLE_FIREMODE_IMPULSE_STRING = "150"
TFA.CYCLE_SAFETY_IMPULSE_STRING = "151"

local sp = game.SinglePlayer()
local CurTime = CurTime

local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")

--[[
Hook: PlayerPostThink
Function: Weapon Logic
Used For: Main weapon "think" logic
]]
--
if CLIENT and sp then
	local engine_TickCount = engine.TickCount

	hook.Add("PlayerPostThink", "PlayerTickTFA", function(plyv)
		local wepv = PLAYER.GetActiveWeapon(plyv)
		if not IsValid(wepv) then return end
		local wep2 = ENTITY.GetTable(wepv)

		if wep2.IsTFAWeapon then
			local ply2 = PLAYER.GetTable(plyv)

			local tickCount = engine_TickCount()
			wep2.PlayerThink(wepv, plyv, ply2.last_tfa_think == tickCount)
			ply2.last_tfa_think = tickCount
		end
	end)
end

-- SUNSET PERF 22/12/2026 : le hook FinishMove "PlayerTickTFA" est plus bas, avec "TFAFinishMove" : les deux se suivaient a
-- chaque commande de chaque joueur, un seul hook fait maintenant les deux.

--[[
Hook: Think
Function: Weapon Logic for NPC
User For: Calling SWEP:Think for NPCs manually
]]
--
if SERVER then
	hook.Add("Think", "NPCTickTFA", function()
		hook.Run("TFA_NPCWeaponThink")
	end)
end

--[[
Hook: Tick
Function: Inspection mouse support
Used For: Enables and disables screen clicker
]]
--
if CLIENT then
	local tfablurintensity
	local its_old = 0
	local ScreenClicker = false
	local cl_tfa_inspect_hide = GetConVar("cl_tfa_inspect_hide")
	local cl_drawhud = GetConVar("cl_drawhud")

	hook.Add("Tick", "TFAInspectionScreenClicker", function()
		tfablurintensity = 0

		local ply = LocalPlayer()

		if ply:IsValid() then
			local w = ply:GetActiveWeapon()

			if w:IsValid() then
				local w2 = ENTITY.GetTable(w)

				if w2.IsTFAWeapon and w2.GetCustomizing(w) then
					tfablurintensity = 1
				end
			end
		end

		if tfablurintensity == its_old then return end

		if tfablurintensity > its_old and not ScreenClicker and not cl_tfa_inspect_hide:GetBool() and cl_drawhud:GetBool() then
			gui.EnableScreenClicker(true)
			ScreenClicker = true
		elseif tfablurintensity < its_old and ScreenClicker then
			gui.EnableScreenClicker(false)
			ScreenClicker = false
		end

		its_old = tfablurintensity
	end)

	local engine_TickCount = engine.TickCount
	local tickInterval = engine.TickInterval()
	local FrameTime = FrameTime
	local math_Clamp = math.Clamp

	TFA.TickDeltaLastTick = TFA.TickDeltaLastTick or engine_TickCount() - 1
	TFA.TickDelta = 0

	hook.Add("Think", "TFABase_PlayerThinkCL", function()
		TFA.TickDelta = math_Clamp(TFA.TickDelta + FrameTime() / tickInterval, 0, 1)

		local tcount = engine_TickCount()
		if TFA.TickDeltaLastTick ~= tcount then
			TFA.TickDeltaLastTick = tcount
			TFA.TickDelta = 0
		end

		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local weapon = PLAYER.GetActiveWeapon(ply)
		if not IsValid(weapon) then return end

		local wep2 = ENTITY.GetTable(weapon)

		if wep2.IsTFAWeapon and wep2.PlayerThinkCL then
			wep2.PlayerThinkCL(weapon, ply)
		end
	end)
end

if CLIENT and sp then
	local lastSDLP

	local function SyncSDLP()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local SDLP = ply:ShouldDrawLocalPlayer()
		if lastSDLP == nil or lastSDLP ~= SDLP then
			net.Start("tfaSDLP", true)
			net.WriteBool(SDLP)
			net.SendToServer()

			lastSDLP = SDLP
		end
	end

	hook.Add("Think", "TFABase_ShouldDrawLocalPlayer", SyncSDLP)
end

--[[
Hook: AllowPlayerPickup
Function: Prop holding
Used For: Records last held object
]]
--
hook.Add("AllowPlayerPickup", "TFAPickupDisable", function(plyv, ent)
	plyv:SetNW2Entity("LastHeldEntity", ent)
end)

--[[
Hook: PlayerBindPress
Function: Intercept Keybinds
Used For:  Alternate attack, inspection, shotgun interrupts, and more
]]
--
local cv_cm = GetConVar("sv_tfa_cmenu")
local cv_cm_key = GetConVar("sv_tfa_cmenu_key")
local keyv

local function GetInspectionKey()
	if cv_cm_key and cv_cm_key:GetInt() >= 0 then
		keyv = cv_cm_key:GetInt()
	else
		keyv = TFA.BindToKey(input.LookupBinding("+menu_context", true) or "c", KEY_C)
	end

	return keyv
end

local function TFAContextBlock()
	local plyv = LocalPlayer()

	if not plyv:IsValid() or GetViewEntity() ~= plyv then return end

	if plyv:InVehicle() and not plyv:GetAllowWeaponsInVehicle() then return end

	local wepv = plyv:GetActiveWeapon()
	if not IsValid(wepv) then return end

	if plyv:GetInfoNum("cl_tfa_keys_customize", 0) > 0 then return end

	if GetInspectionKey() == TFA.BindToKey(input.LookupBinding("+menu_context", true) or "c", KEY_C) and wepv.ToggleInspect and cv_cm:GetBool() and not plyv:KeyDown(IN_USE) then return false end
end

hook.Add("ContextMenuOpen", "TFAContextBlock", TFAContextBlock)

if CLIENT then
	local kd_old = false

	local cl_tfa_keys_customize

	-- SUNSET PERF 22/12/2026 : tourne a chaque image chez tout le monde. Rien a surveiller sans arme TFA en main (le serveur
	-- ignorait deja l'impulsion) ; la touche choisie (recherche dans toutes les touches du joueur) est relue une fois par
	-- seconde ; le champ de texte actif n'est cherche que touche enfoncee.
	local touche, toucheRelire = KEY_C, 0

	local function TFAKPThink()
		local plyv = LocalPlayer()
		if not plyv:IsValid() then return end
		local wepv = PLAYER.GetActiveWeapon(plyv)
		if not IsValid(wepv) then return end

		if not ENTITY.GetTable(wepv).IsTFAWeapon then
			kd_old = true -- touche deja enfoncee en sortant l'arme : pas d'inspection, comme avant
			return
		end

		if not cl_tfa_keys_customize then
			cl_tfa_keys_customize = GetConVar("cl_tfa_keys_customize")
		end

		if cl_tfa_keys_customize:GetBool() then return end

		local t = RealTime()

		if t >= toucheRelire then
			touche = GetInspectionKey()
			toucheRelire = t + 1
		end

		local kd = input.IsKeyDown(touche)

		if kd and IsValid(vgui.GetKeyboardFocus()) then
			kd = false
		end

		if kd ~= kd_old and kd and cv_cm:GetBool() and not plyv:KeyDown(IN_USE) then
			RunConsoleCommand("impulse", tostring(TFA.INSPECTION_IMPULSE))
		end

		kd_old = kd
	end

	hook.Add("Think", "TFAInspectionMenu", TFAKPThink)
end

local cv_lr = GetConVar("sv_tfa_reloads_legacy")
local reload_threshold = 0.3

local sv_cheats = GetConVar("sv_cheats")
local host_timescale = GetConVar("host_timescale")

local band = bit.band
local bxor = bit.bxor
local bor = bit.bor
local GetTimeScale = game.GetTimeScale
local IN_ATTACK2 = IN_ATTACK2
local IN_RELOAD = IN_RELOAD

-- SUNSET PERF 29/10/2026 : capture du 28/10 : DownButtons et LastPressedButtons (variables
-- reseau de l'arme, envoyees a tous les joueurs qui la voient) changeaient a chaque touche de
-- deplacement (avant, gauche, saut...) : 2 a 7 mises a jour/s par classe d'arme. On n'y garde
-- que les touches que les armes lisent (SWEP:KeyDown / SWEP:KeyPressed et ce hook) : USE,
-- RELOAD, ATTACK, ATTACK2, SPEED, DUCK. Une arme qui lirait une autre touche doit l'ajouter ici.
local TFA_TOUCHES_LUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_USE, IN_SPEED, IN_DUCK)

-- SUNSET PERF 22/12/2026 : meme suite d'actions, fonctions de l'arme appelees depuis sa table (wep2), et sorties rapides :
-- sans impulsion ni touche qui change, il ne reste que le calcul des mouvements et trois lectures.
local function FinishMove(ply, cmovedata, wepv, wep2)
	if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

	wep2.TFAFinishMove(wepv, ply, cmovedata:GetVelocity(), cmovedata)

	local impulse = cmovedata:GetImpulseCommand()
	-- SUNSET PERF 29/10/2026 : l'impulsion n'est lue qu'une fois (3 appels C avant, meme valeur)
	local BashImpulse = impulse == TFA.BASH_IMPULSE

	if impulse ~= 0 then
		if impulse == TFA.INSPECTION_IMPULSE then
			wepv:ToggleInspect()
		elseif impulse == TFA.CYCLE_FIREMODE_IMPULSE and wepv:GetStatus() == TFA.Enum.STATUS_IDLE and wepv:GetStatL("SelectiveFire") then
			wepv:CycleFireMode()
		elseif impulse == TFA.CYCLE_SAFETY_IMPULSE and wepv:GetStatus() == TFA.Enum.STATUS_IDLE then
			wepv:CycleSafety()
		elseif impulse == 100 and (wepv:GetStatL("FlashlightAttachmentName") ~= nil or wepv:GetStatL("FlashlightAttachment", 0) > 0) then
			wepv:ToggleFlashlight()
		end
	end

	-- le NW2 du joueur n'est compare que si l'impulsion change (il n'est ecrit qu'ici)
	local ply2 = ENTITY.GetTable(ply)

	if ply2.SunsetZoomTFA ~= BashImpulse then
		ply2.SunsetZoomTFA = BashImpulse
		ply:TFA_SetZoomKeyDown(BashImpulse) -- this may or may not work
	end

	local SetBashImpulse = wep2.SetBashImpulse

	if SetBashImpulse and (not wep2.GetBashImpulse or wep2.GetBashImpulse(wepv) ~= BashImpulse) then
		SetBashImpulse(wepv, BashImpulse)
	end

	local lastButtons = wep2.GetDownButtons(wepv)
	local buttons = band(cmovedata:GetButtons(), TFA_TOUCHES_LUES)
	local changed = bxor(lastButtons, buttons)
	local pressed = band(changed, buttons)
	local depressed = band(changed, lastButtons)

	-- SUNSET PERF 29/10/2026 : ecrites seulement si elles changent (entiers : une ecriture
	-- identique ne change rien, ni valeur ni reseau)
	if changed ~= 0 then
		wep2.SetDownButtons(wepv, buttons)
	end

	if wep2.GetLastPressedButtons(wepv) ~= pressed then
		wep2.SetLastPressedButtons(wepv, pressed)
	end

	-- SUNSET PERF 29/10/2026 : CurTime et l'echelle de temps (3 appels C) ne servent que si le
	-- clic droit ou la touche de rechargement est en jeu dans cette commande ; et la visee
	-- (GetStatL + IsSafety, 2 GetStatL) n'est testee que si le clic droit change ou que la
	-- visee est active, seuls cas ou ce bloc agit. Fonctions sans effet : memes resultats.
	local a2changed = band(changed, IN_ATTACK2) ~= 0
	local recharge = band(bor(buttons, depressed), IN_RELOAD) ~= 0
	local time, scale_dividier

	if a2changed or recharge then
		time = CurTime()
		scale_dividier = GetTimeScale() * (sv_cheats:GetBool() and host_timescale:GetFloat() or 1)
	end

	-- SUNSET PERF 28/10/2026 : les 4 reglages de visee du joueur (GetInfoNum) etaient
	-- relus a chaque commande de chaque joueur arme ; ils ne servent que quand le clic
	-- droit change d'etat ou que la visee est active. Lus seulement la (memes valeurs).
	if a2changed then
		if wep2.GetStatL(wepv, "Secondary.IronSightsEnabled", false) and not wep2.IsSafety(wepv) then
			local cl_tfa_ironsights_toggle = (ply:GetInfoNum("cl_tfa_ironsights_toggle", 0) or 0) >= 1
			local cl_tfa_ironsights_responsive = (ply:GetInfoNum("cl_tfa_ironsights_responsive", 0) or 0) >= 1
			local cl_tfa_ironsights_responsive_timer = ply:GetInfoNum("cl_tfa_ironsights_responsive_timer", 0.175) or 0.175
			local deltaPress = (time - wepv:GetLastIronSightsPressed()) / scale_dividier

			-- pressing for first time
			if not wepv:GetIronSightsRaw() and band(pressed, IN_ATTACK2) == IN_ATTACK2 then
				wepv:SetIronSightsRaw(true)
				wepv:SetLastIronSightsPressed(time)
			elseif wepv:GetIronSightsRaw() and
				((cl_tfa_ironsights_toggle or cl_tfa_ironsights_responsive) and band(pressed, IN_ATTACK2) == IN_ATTACK2 or
				not cl_tfa_ironsights_toggle and not cl_tfa_ironsights_responsive and band(depressed, IN_ATTACK2) == IN_ATTACK2)
			then
				-- get out of iron sights
				wepv:SetIronSightsRaw(false)
				wepv:SetLastIronSightsPressed(-1)
			elseif wepv:GetIronSightsRaw() and cl_tfa_ironsights_responsive and band(depressed, IN_ATTACK2) == IN_ATTACK2 and deltaPress > cl_tfa_ironsights_responsive_timer then
				-- we depressed IN_ATTACK2 with it were being held down
				wepv:SetIronSightsRaw(false)
				wepv:SetLastIronSightsPressed(-1)
			end
		end
	elseif wep2.GetIronSightsRaw(wepv) and (wep2.GetSprinting(wepv) or not TFA.Enum.IronStatus[wep2.GetStatus(wepv)]) then
		-- SUNSET PERF 22/12/2026 : pendant qu'on vise, l'etat de l'arme est teste avant les reglages (tous sans effet)
		if wep2.GetStatL(wepv, "Secondary.IronSightsEnabled", false) and not wep2.IsSafety(wepv) and (ply:GetInfoNum("cl_tfa_ironsights_resight", 0) or 0) < 1 then
			wep2.SetIronSightsRaw(wepv, false)
			wep2.SetLastIronSightsPressed(wepv, -1)
		end
	end

	if recharge then
		if
			band(depressed, IN_RELOAD) == IN_RELOAD and
			not cv_lr:GetBool()
			and band(buttons, IN_USE) == 0
			and time <= (wepv:GetLastReloadPressed() + reload_threshold * scale_dividier)
		then
			wepv:SetLastReloadPressed(-1)
			wepv:Reload(true)
		elseif band(pressed, IN_RELOAD) == IN_RELOAD then
			wepv:SetLastReloadPressed(time)
		elseif band(buttons, IN_RELOAD) ~= 0 and band(buttons, IN_USE) == 0 and time > (wepv:GetLastReloadPressed() + reload_threshold * scale_dividier) then
			wepv:CheckAmmo()
		end
	end

	if BashImpulse then
		if wepv.AltAttack then
			wepv:AltAttack()
		end
	end
end

if SERVER or not sp then
	local IsFirstTimePredicted = IsFirstTimePredicted

	hook.Add("FinishMove", "PlayerTickTFA", function(plyv, cmovedata)
		local wepv = PLAYER.GetActiveWeapon(plyv)
		if not ENTITY.IsValid(wepv) then return end
		local wep2 = ENTITY.GetTable(wepv)
		if not wep2.IsTFAWeapon then return end

		wep2.PlayerThink(wepv, plyv, not IsFirstTimePredicted())

		-- l'arme vient peut-etre d'etre rangee : la suite concerne l'arme maintenant en main
		local wepv2 = PLAYER.GetActiveWeapon(plyv)

		if wepv2 ~= wepv then
			if not ENTITY.IsValid(wepv2) then return end
			wep2 = ENTITY.GetTable(wepv2)
			if not wep2.IsTFAWeapon then return end
		end

		FinishMove(plyv, cmovedata, wepv2, wep2)
	end)

	hook.Remove("FinishMove", "TFAFinishMove") -- fait par le hook ci-dessus (envoi a chaud : l'ancien est retire)
else
	hook.Add("FinishMove", "TFAFinishMove", function(plyv, cmovedata)
		local wepv = PLAYER.GetActiveWeapon(plyv)
		if not ENTITY.IsValid(wepv) then return end
		local wep2 = ENTITY.GetTable(wepv)

		if wep2.IsTFAWeapon then
			FinishMove(plyv, cmovedata, wepv, wep2)
		end
	end)
end

local function TFABashZoom(plyv, cusercmd)
	-- [OPTIM] Sur serveur dedie, sans la touche zoom enfoncee cette fonction ne
	-- fait rien (la branche cl_tfa_keys_bash n'agit qu'en client/solo). Sortie
	-- immediate : evite InVehicle + GetInfoNum a chaque commande de chaque joueur
	-- (~1500 appels/s a 71 joueurs, 0.56 ms/tick mesures).
	-- SUNSET PERF 22/12/2026 : chez le joueur aussi (la touche dediee, tfa_bash_hack, est le seul autre cas ou elle agit)
	if not cusercmd:KeyDown(IN_ZOOM) and not ((sp or CLIENT) and ENTITY.GetTable(plyv).tfa_bash_hack) then return end

	if plyv:InVehicle() and not plyv:GetAllowWeaponsInVehicle() then return end

	if plyv:GetInfoNum("cl_tfa_keys_bash", 0) ~= 0 then
		if (sp or CLIENT) and plyv.tfa_bash_hack then
			cusercmd:SetImpulse(TFA.BASH_IMPULSE)
		end

		return
	end

	local zoom = cusercmd:KeyDown(IN_ZOOM)

	if zoom then
		local wepv = plyv:GetActiveWeapon()

		if IsValid(wepv) and wepv.IsTFAWeapon and wepv.AltAttack then
			cusercmd:RemoveKey(IN_ZOOM)
			cusercmd:SetImpulse(TFA.BASH_IMPULSE)
		end
	end
end

hook.Add("StartCommand", "TFABashZoom", TFABashZoom)

--[[
Hook: PlayerSpawn
Function: Extinguishes players, zoom cleanup
Used For:  Fixes incendiary bullets post-respawn
]]
--
hook.Add("PlayerSpawn", "TFAExtinguishQOL", function(plyv)
	if IsValid(plyv) and plyv:IsOnFire() then
		plyv:Extinguish()
	end
end)

local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")

--[[
Hook: SetupMove
Function: Modify movement speed
Used For:  Weapon slowdown, ironsights slowdown
]]
--
-- SUNSET PERF 22/12/2026 : ce hook fait aussi le travail de "tfa_checkforplayerwalking" (juste apres lui avant), et seulement
-- pour les joueurs qui ont une arme TFA en main : la marche et le numero de commande ne servent qu'a leur arme. La vitesse
-- n'est reecrite que si l'arme ralentit vraiment (multiplier par 1 ne changeait rien : 6 appels au moteur).
-- Notes d'origine sur la marche :
-- SUNSET PERF 29/10/2026 : capture du 28/10 (82 joueurs) : le NW2 TFA_IsWalking faisait 35,6
-- mises a jour/s recues par chaque joueur. Il n'est lu que par SWEP:TFAFinishMove (calc.lua),
-- dans la meme commande, chez le serveur et chez le joueur lui-meme (prediction, ce hook tourne
-- aussi chez lui) : jamais pour les autres joueurs. Simple champ Lua, plus rien sur le reseau.
-- TFA_NumCommande : numero de la commande en cours (chaque passage, prediction rejouee comprise),
-- sert a calc.lua (sunset_vitesse) a savoir si TFAFinishMove a deja tourne dans cette commande.
hook.Add("SetupMove", "tfa_setupmove", function(plyv, movedata, commanddata)
	local wepv = PLAYER.GetActiveWeapon(plyv)
	if not ENTITY.IsValid(wepv) then return end

	local wep2 = ENTITY.GetTable(wepv)
	if not wep2.IsTFAWeapon then return end

	if sv_tfa_weapon_weight:GetBool() then
		local speedmult = Lerp(wep2.GetIronSightsProgress(wepv), wep2.GetStatL(wepv, "RegularMoveSpeedMultiplier", 1), wep2.GetStatL(wepv, "AimingDownSightsSpeedMultiplier", 1))

		if speedmult ~= 1 then
			movedata:SetMaxClientSpeed(movedata:GetMaxClientSpeed() * speedmult)
			commanddata:SetForwardMove(commanddata:GetForwardMove() * speedmult)
			commanddata:SetSideMove(commanddata:GetSideMove() * speedmult)
		end
	end

	local ply2 = ENTITY.GetTable(plyv)
	ply2.TFA_IsWalking = movedata:GetForwardSpeed() ~= 0 or movedata:GetSideSpeed() ~= 0
	ply2.TFA_NumCommande = (ply2.TFA_NumCommande or 0) + 1
end)

hook.Remove("SetupMove", "tfa_checkforplayerwalking") -- envoi a chaud : l'ancien est retire

--[[
Hook: InitPostEntity
Function: Patches or removes other hooks that breaking or changing behavior of our weapons in a negative way
Used For: Fixing our stuff
]]
--

local function FixInvalidPMHook()
	if not CLIENT then return end

	local hookTable = hook.GetTable()

	if hookTable["PostDrawViewModel"] and hookTable["PostDrawViewModel"]["Set player hand skin"] then
		local targetFunc = hookTable["PostDrawViewModel"]["Set player hand skin"]
		if not targetFunc then return end

		local cv_shouldfix = GetConVar("cl_tfa_fix_pmhands_hook") or CreateClientConVar("cl_tfa_fix_pmhands_hook", "1", true, false, "Fix hands skin hook for CaptainBigButt's (and others) playermodels (Change requires map restart)")

		if not cv_shouldfix:GetBool() then return end

		print("[TFA Base] The playermodels you have installed breaks the automatic rig parenting for Insurgency and CS:GO weapons. The fix is applied but it's more of a band-aid, the solution would be to either fix this properly on author's side or to uninstall the addon.")

		if CLIENT and debug and debug.getinfo then
			local funcPath = debug.getinfo(targetFunc).short_src

			print("Type whereis " .. funcPath .. " in console to see the conflicting addon.")
		end

		hook.Remove("PostDrawViewModel", "Set player hand skin")
		hook.Add("PreDrawPlayerHands", "Set player hand skin BUT FIXED", function(hands, vm, ply, weapon, flags)
			if hands:SkinCount() == ply:SkinCount() then
				hands:SetSkin(ply:GetSkin())
			end
		end)
	end
end

local function PatchSiminovSniperHook()
	if not CLIENT then return end -- that hook is clientside only

	local hookTable = hook.GetTable()

	if hookTable["CreateMove"] and hookTable["CreateMove"]["SniperCreateMove"] then
		local SniperCreateMove = hookTable["CreateMove"]["SniperCreateMove"] -- getting the original function
		if not SniperCreateMove then return end

		local cv_shouldfix = GetConVar("cl_tfa_fix_siminov_scopes") or CreateClientConVar("cl_tfa_fix_siminov_scopes", "1", true, false, "Patch Siminov's sniper overlay hook with weapon base check (Change requires map restart)")

		if not cv_shouldfix:GetBool() then return end

		local PatchedSniperCreateMove = function(cmd) -- wrapping their function with our check
			local ply = LocalPlayer()

			if IsValid(ply) and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon().IsTFAWeapon then
				return
			end

			SniperCreateMove(cmd)
		end

		hook.Remove("CreateMove", "SniperCreateMove") -- removing original hook
		hook.Add("CreateMove", "SniperCreateMove_PatchedByTFABase", PatchedSniperCreateMove) -- creating new hook with wrap
	end
end

hook.Add("InitPostEntity", "tfa_unfuckeverything", function()
	FixInvalidPMHook()
	PatchSiminovSniperHook()
end)

--[[
Hook: PlayerSwitchFlashlight
Function: Flashlight toggle
Used For: Switching flashlight on weapon and blocking HEV flashlight
]]
--
hook.Add("PlayerSwitchFlashlight", "tfa_toggleflashlight", function(plyv, toEnable)
	if CLIENT then return end -- this is serverside hook GO AWAY
	-- fuck you source
	-- where is fucking prediction??!??!?!?/

	if not IsValid(plyv) or not toEnable then return end -- allow disabling HEV flashlight

	local wepv = plyv:GetActiveWeapon()

	if IsValid(wepv) and wepv.IsTFAWeapon and (wepv:GetStatL("FlashlightAttachmentName") ~= nil or wepv:GetStatL("FlashlightAttachment", 0) > 0) then
		-- wepv:ToggleFlashlight()

		return false
	end
end)

--[[
Hook: PreDrawOpaqueRenderables
Function: Calls SWEP:PreDrawOpaqueRenderables()
Used For: whatever draw stuff you need lol
]]
--
-- SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : 0,211 ms et 103 Ko/s par image.
-- Appele 2 fois par image : player.GetAll() creait a chaque fois une table de 65 joueurs.
-- player.Iterator() parcourt la meme liste, dans le meme ordre, sans la recreer. IsValid(v) : la liste
-- en cache peut garder un joueur qui vient de partir jusqu'a sa mise a jour (GetAll ne le rendrait pas).
-- SUNSET PERF 29/10/2026 (serie 8) : capture client du 28/10 23h47 (74 joueurs) : encore 0,137 ms par
-- image, toujours 2 appels par image (n = 2 x le nombre d'images). Le tour des joueurs (4 a 5 appels C
-- chacun) est fait au 1er appel de l'image ; le 2e appel de la meme image reprend la liste des armes
-- trouvees (aucune en pratique : aucune arme du serveur n'a PreDrawOpaqueRenderables). Memes armes,
-- meme ordre, memes appels ; IsValid revu juste avant chaque appel, comme avant.
-- SUNSET PERF 21/12/2026 : capture client du 21/12 a 21h32 (114 joueurs) : encore 0,207 ms par image
-- pour chercher des armes qui n'existent pas. Le hook n'est pose que si une arme enregistree a sa
-- propre fonction PreDrawOpaqueRenderables (verifie une fois toutes les armes chargees, puis a chaque
-- arme rechargee en jeu).
if CLIENT then
	local function pdor()
		for _, v in player.Iterator() do
			if IsValid(v) then
				local wepv = v:GetActiveWeapon()

				if IsValid(wepv) and wepv.IsTFAWeapon and wepv.PreDrawOpaqueRenderables then
					wepv:PreDrawOpaqueRenderables()
				end
			end
		end
	end

	local function pdor_poser()
		for _, tArme in ipairs(weapons.GetList()) do
			if tArme.PreDrawOpaqueRenderables then
				hook.Add("PreDrawOpaqueRenderables", "tfaweaponspredrawopaque", pdor)
				return
			end
		end

		hook.Remove("PreDrawOpaqueRenderables", "tfaweaponspredrawopaque")
	end

	hook.Add("InitPostEntity", "tfaweaponspredrawopaque", pdor_poser)

	hook.Add("PreRegisterSWEP", "tfaweaponspredrawopaque", function(tArme)
		if tArme.PreDrawOpaqueRenderables then
			hook.Add("PreDrawOpaqueRenderables", "tfaweaponspredrawopaque", pdor)
		end
	end)

	if GAMEMODE then pdor_poser() end -- lua refresh en jeu
end

--[[
Hook: PreDrawViewModel
Function: Calculating viewmodel offsets
Used For: Viewmodel sway, offset and flip
]]
--
if CLIENT then
	local IsGameUIVisible = gui and gui.IsGameUIVisible

	local ShouldSkipVMDraw = TFA.ShouldSkipVMDraw

	local FrameTime = FrameTime
	local FrameNumber = FrameNumber
	local lastframe = FrameNumber() - 1
	hook.Add("PreDrawViewModel", "TFACalculateViewmodel", function(vm, plyv, wepv, flags)
		if lastframe == FrameNumber() then return end
		if not IsValid(wepv) or not wepv.IsTFAWeapon then return end
		if ShouldSkipVMDraw(vm, wepv, flags) then return end

		lastframe = FrameNumber()

		local wep2 = wepv:GetTable()

		if sp and IsGameUIVisible and IsGameUIVisible() then return end

		wep2.UpdateEngineBob(wepv)

		local delta = FrameTime()

		wep2.SunsetSway(wepv, delta)
		wep2.CalculateViewModelOffset(wepv, delta)
		wep2.CalculateViewModelFlip(wepv)

		wep2.UpdateProjectedTextures(wepv, true)
	end)
end

--[[
Hook: EntityTakeDamage
Function: Applies physics damage to Combine Turrets
Used For: Knocking up Combine Turrets with TFA Base weapons
]]
--
hook.Add("EntityTakeDamage", "TFA_TurretPhysics", function(entv, dmg)
	if entv:GetClass() == "npc_turret_floor" then
		entv:TakePhysicsDamage(dmg)
	end
end)

--[[
Hook: HUDPaint
Function: Calls another hook
Used For: Hook that notifies when player is fully loaded.
]]
--
hook.Add("HUDPaint", "TFA_TRIGGERCLIENTLOAD", function()
	if LocalPlayer():IsValid() then
		hook.Remove("HUDPaint", "TFA_TRIGGERCLIENTLOAD")

		hook.Run("TFA_ClientLoad")
	end
end)

--[[
Hook: InitPostEntity
Function: Wraps SWEP:Think functions
Used For: Patching old, broken weapons that override SWEP:Think without calling baseclass
]]
--
local PatchClassBlacklisted = {
	tfa_gun_base = true,
	tfa_melee_base = true,
	tfa_bash_base = true,
	tfa_bow_base = true,
	tfa_knife_base = true,
	tfa_nade_base = true,
	tfa_sword_advanced_base = true,
	tfa_cssnade_base = true,
	tfa_shotty_base = true,
	tfa_akimbo_base = true,
	tfa_3dbash_base = true,
	tfa_3dscoped_base = true,
	tfa_scoped_base = true,
}

local cv_shouldpatchthink = GetConVar("sv_tfa_backcompat_patchswepthink") or CreateConVar("sv_tfa_backcompat_patchswepthink", "1", CLIENT and {FCVAR_REPLICATED} or {FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Enable patching of old weapons that override SWEP:Think function to work with newer version of the base?\n\tDISABLING THIS IS NOT RECOMMENDED AND MAY LEAD TO NON-FUNCTIONING WEAPONS!")

hook.Add("InitPostEntity", "TFA_PatchThinkOverride", function()
	if not cv_shouldpatchthink:GetBool() then return end
	if not debug or not debug.getinfo then return end

	for _, wepRefTable in ipairs(weapons.GetList()) do
		local class = wepRefTable.ClassName

		if PatchClassBlacklisted[class] or not weapons.IsBasedOn(class, "tfa_gun_base") then
			goto THINK1FOUND
		end

		local wepRealTbl = weapons.GetStored(class)

		if wepRealTbl.Think then
			local info = debug.getinfo(wepRealTbl.Think, "S")
			if not info or not info.linedefined or not info.lastlinedefined then goto THINK1FOUND end

			local src = info.short_src

			if src:StartWith("addons/") then
				src = src:gsub("^addons/[^%0:/]+/", "")
			end

			local luafile = file.Read(src:sub(5), "LUA")
			if not luafile or luafile == "" then goto THINK1FOUND end

			local lua = luafile:gsub("\r\n","\n"):gsub("\r","\n"):Split("\n")

			for i = info.linedefined, info.lastlinedefined do
				local line = lua[i]

				if not line or line:find("BaseClass%s*.%s*Think%s*%(") then
					goto THINK1FOUND
				end
			end

			print(("[TFA Base] Weapon %s (%s) is overriding SWEP:Think() function without calling baseclass!"):format(wepRefTable.ClassName, info.short_src))

			local BaseClass = baseclass.Get(wepRealTbl.Base)

			wepRealTbl.ThinkFuncUnwrapped = wepRealTbl.ThinkFuncUnwrapped or wepRealTbl.Think
			function wepRealTbl:Think(...)
				self:ThinkFuncUnwrapped(...)

				return BaseClass.Think(self, ...)
			end
		end

		::THINK1FOUND::
	end
end)]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_keybinds.lua",[=[
TFA._KeyBindTable = TFA._KeyBindTable or {}
local KeyBindTable = TFA._KeyBindTable

local cv_prefix = "cl_tfa_keys_"

local sp = game.SinglePlayer()

if sp then -- THANK YOU GARRY FOR HIGH QUALITY PREDICTION IN SINGLEPLAYER
	if SERVER then
		util.AddNetworkString("TFA_KB_State")
		util.AddNetworkString("TFA_KB_Think")
	end

	if CLIENT then
		net.Receive("TFA_KB_State", function()
			local ply = LocalPlayer()

			local bind = net.ReadString()
			local state = net.ReadBool()

			local data = KeyBindTable[bind]

			if data and data.state ~= state then
				data.state = state

				if state then
					data.onpress(ply)
				else
					data.onrelease(ply)
				end
			end
		end)

		net.Receive("TFA_KB_Think", function()
			local ply = LocalPlayer()

			local bind = net.ReadString()

			local data = KeyBindTable[bind]

			if data and data.think and data.state then
				data.think(ply)
			end
		end)
	end
end

local function empty()
end

function TFA.RegisterKeyBind(data_in)
	assert(type(data_in) == "table", "Data must be a table!")
	assert(data_in.bind and type(data_in.bind) == "string", "Invalid bind name!")
	-- assert(not TFA._KeyBindTable[data.bind], "Keybind already registered!")

	local data = table.Copy(data_in)

	if not data.onpress then
		data.onpress = empty
	elseif type(data.onpress) ~= "function" then
		error("data.onpress - function expected, got " .. type(data.onpress))
	end

	if not data.onrelease then
		data.onrelease = empty
	elseif type(data.onrelease) ~= "function" then
		error("data.onrelease - function expected, got " .. type(data.onrelease))
	end

	data.state = false

	if CLIENT and GetConVar(cv_prefix .. data.bind) == nil then
		CreateClientConVar(cv_prefix .. data.bind, 0, true, true, data.desc)
	end

	-- SUNSET PERF 21/12/2026 : cote serveur, l'etat "touche enfoncee" etait commun a tous les joueurs : tant qu'un joueur
	-- tenait sa touche, celle des autres etait ignoree. Il est maintenant garde par joueur. Et une touche dont l'action est
	-- vide cote serveur (accessoires, mode de tir) n'y ecoute plus les boutons. Le coup de crosse (bash) ne se lit que chez le
	-- joueur (tfa_hooks.lua, TFABashZoom) : meme chose.
	local cv_nom = cv_prefix .. data.bind
	if SERVER and not sp then
		hook.Remove("PlayerPostThink", "TFA_KB_Think_" .. data.bind)
		if data.bind == "bash" or (data.onpress == empty and data.onrelease == empty and not data.think) then
			hook.Remove("PlayerButtonDown", "TFA_KB_KeyDown_" .. data.bind)
			hook.Remove("PlayerButtonUp", "TFA_KB_KeyUp_" .. data.bind)
			KeyBindTable[data.bind] = data
			return
		end

		local tEnfonce = setmetatable({}, { __mode = "k" })
		hook.Add("PlayerButtonDown", "TFA_KB_KeyDown_" .. data.bind, function(ply, button)
			if tEnfonce[ply] then return end
			local cv_key = ply:GetInfoNum(cv_nom, 0)
			if cv_key > 0 and cv_key == button then
				tEnfonce[ply] = button
				data.onpress(ply)
			end
		end)
		hook.Add("PlayerButtonUp", "TFA_KB_KeyUp_" .. data.bind, function(ply, button)
			if tEnfonce[ply] ~= button then return end
			tEnfonce[ply] = nil
			data.onrelease(ply)
		end)
		if type(data.think) == "function" then
			hook.Add("PlayerPostThink", "TFA_KB_Think_" .. data.bind, function(ply)
				if tEnfonce[ply] then data.think(ply) end
			end)
		end

		KeyBindTable[data.bind] = data
		return
	end

	hook.Add("PlayerButtonDown", "TFA_KB_KeyDown_" .. data.bind, function(ply, button)
		if not IsFirstTimePredicted() then return end
		local cv_key = ply:GetInfoNum(cv_prefix .. data.bind, 0)

		if cv_key > 0 and cv_key == button and not data.state then
			data.state = true
			data.onpress(ply)

			if sp and SERVER then
				net.Start("TFA_KB_State", true)
				net.WriteString(data.bind)
				net.WriteBool(data.state)
				net.Send(ply)
			end
		end
	end)

	hook.Add("PlayerButtonUp", "TFA_KB_KeyUp_" .. data.bind, function(ply, button)
		if not data.state or not IsFirstTimePredicted() then return end
		local cv_key = ply:GetInfoNum(cv_prefix .. data.bind, 0)

		if cv_key > 0 and cv_key == button and data.state then
			data.state = false
			data.onrelease(ply)

			if sp and SERVER then
				net.Start("TFA_KB_State", true)
				net.WriteString(data.bind)
				net.WriteBool(data.state)
				net.Send(ply)
			end
		end
	end)

	hook.Remove("PlayerPostThink", "TFA_KB_Think_" .. data.bind)

	if data.think and type(data.think) == "function" then
		hook.Add("PlayerPostThink", "TFA_KB_Think_" .. data.bind, function(ply)
			if data.state then
				data.think(ply)

				if sp and SERVER then
					net.Start("TFA_KB_Think", true)
					net.WriteString(data.bind)
					net.Send(ply)
				end
			end
		end)
	end

	KeyBindTable[data.bind] = data
end

if CLIENT then -- Populate spawnmenu settings with registered keybinds
	local function tfaOptionKeys(panel)
		panel:Help("#tfa.keybinds.help.bind")
		panel:Help("#tfa.keybinds.help.bound")
		panel:Help("#tfa.keybinds.help.unbind")
		panel:Help("")

		for _, data in pairs(KeyBindTable) do
			local cv = GetConVar(cv_prefix .. data.bind)

			if cv then
				panel:Help("#tfa.keybind." .. data.bind)

				local binder = vgui.Create("DBinder")

				binder:SetValue(cv:GetInt())

				function binder:OnChange(newcode)
					cv:SetInt(newcode)
				end

				panel:AddItem(binder)
				panel:Help("")
			end
		end
	end

	hook.Add("PopulateToolMenu", "TFA_AddKeyBinds", function()
		spawnmenu.AddToolMenuOption("Utilities", "TFA SWEP Base Settings", "TFASwepBaseKeybinds", "#tfa.smsettings.keybinds", "", "", tfaOptionKeys)
	end)
end

-- Default keybinds
TFA.RegisterKeyBind({
	bind = "bash",

	onpress = function(plyv)
		if not plyv:IsValid() then return end

		plyv.tfa_bash_hack = true
	end,

	onrelease = function(plyv)
		if not plyv:IsValid() then return end

		plyv.tfa_bash_hack = false
	end
})

TFA.RegisterKeyBind({
	bind = "customize",
	onpress = CLIENT and function(plyv)
		if not plyv:IsValid() then return end

		RunConsoleCommand("impulse", TFA.INSPECTION_IMPULSE_STRING)
	end
})

TFA.RegisterKeyBind({
	bind = "inspect",
	onpress = function(plyv)
		local wepv = plyv:GetActiveWeapon()

		if (IsValid(wepv) and wepv.GetStat) and (wepv:GetActivityEnabled(ACT_VM_FIDGET) or wepv.InspectionActions) and wepv:GetStatus() == TFA.Enum.STATUS_IDLE then
			local _, tanim, ttype = wepv:ChooseInspectAnim()
			wepv:ScheduleStatus(TFA.Enum.STATUS_FIDGET, wepv:GetActivityLength(tanim, false, ttype))
		end
	end
})

TFA.RegisterKeyBind({
	bind = "firemode",
	onpress = CLIENT and function(plyv)
		local wepv = plyv:GetActiveWeapon()

		if IsValid(wepv) and wepv.GetStat then
			if wepv:GetStatL("SelectiveFire") and not wepv:GetOwner():KeyDown(IN_SPEED) then
				RunConsoleCommand("impulse", TFA.CYCLE_FIREMODE_IMPULSE_STRING)
			elseif wepv:GetOwner():KeyDown(IN_SPEED) then
				RunConsoleCommand("impulse", TFA.CYCLE_SAFETY_IMPULSE_STRING)
			end
		end
	end
})

TFA.RegisterKeyBind({
	bind = "silencer",
	onpress = function(plyv)
		local wepv = plyv:GetActiveWeapon()

		if (IsValid(wepv) and wepv.GetStat) and wepv:GetStatRawL("CanBeSilenced") and TFA.Enum.ReadyStatus[wepv:GetStatus()] then
			local _, tanim, ttype = wepv:ChooseSilenceAnim(not wepv:GetSilenced())
			wepv:ScheduleStatus(TFA.Enum.STATUS_SILENCER_TOGGLE, wepv:GetActivityLength(tanim, true, ttype))
		end
	end
})

-- EXAMPLE KEYBIND:
--[[
	TFA.RegisterKeyBind({
		bind = "whatever", -- bind id, cvar is cl_tfa_keys_whatever
		onpress = function(ply) end, -- function called on key press
		onrelease = function(ply) end, -- function called on key release
		think = function(ply) end, -- called from PlayerPostThink when key is held down
	})
]]
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_keyvalues.lua",[=[
local CHAR_STRING = {
	["\""] = true,
	["'"] = true
}

local CHAR_TABLE_OPEN = {
	["{"] = true,
	["["] = true
}

local CHAR_TABLE_CLOSE = {
	["}"] = true,
	["]"] = true
}

local CHAR_WHITESPACE = {
	[" "] = true,
	["\t"] = true,
	["\r"] = true,
	["\n"] = true
}

local CHAR_NEWLINE = {
	["\r"] = true,
	["\n"] = true
}

local CHAR_COMMENT = {
	["/"] = true,
	["-"] = true
}

local KEY_CASE = true
local ORDERED = false

local buffer = ""
local tbl = {}
local tbl_focus
local tbl_tmp
local value, lastvalue
local ignore_next_pop
local escape
local stringtype
local is_comment = false
local f

local strsub = string.sub
local strlow = string.lower

local fread = file.Read

local function strchar( strv, ind )
	return strsub( strv, ind, ind)
end

local function ResetValues()
	lastvalue = nil
	value = nil
end

local function FlushBuffer(write)
	if buffer ~= "" or stringtype then
		lastvalue = value
		if lastvalue and not KEY_CASE then
			lastvalue = strlow(lastvalue)
		end
		value = buffer
		buffer = ""

		if tbl_focus and (write == nil or write) and lastvalue and value then
			if ORDERED then
				tbl_focus[ #tbl_focus + 1 ] = { ["key"] = lastvalue, ["value"] = value }
			else
				tbl_focus[lastvalue] = value
			end
			ResetValues()
		end
	end
end

local function PushTable()
	FlushBuffer(true)
	if value and not KEY_CASE then
		value = strlow(value)
	end
	if value and value ~= "" then
		if ORDERED then
			tbl_focus[ #tbl_focus + 1 ] = { ["key"] = value, ["value"] = {} }
			tbl_focus[ #tbl_focus ].value.__par = tbl_focus
			tbl_focus = tbl_focus[ #tbl_focus ].value
		else
			tbl_focus[value] = istable(tbl_focus[value]) and tbl_focus[value] or {}
			tbl_focus[value].__par = tbl_focus
			tbl_focus = tbl_focus[value]
		end
		ignore_next_pop = false
	else
		ignore_next_pop = true
	end

	ResetValues()
end

local function PopTable()
	if not ignore_next_pop then
		FlushBuffer(true)

		if tbl_focus.__par then
			tbl_tmp = tbl_focus.__par
			tbl_focus.__par = nil
			tbl_focus = tbl_tmp
		end
	end

	ignore_next_pop = false
	ResetValues()
end

function TFA.ParseKeyValues(fn, path, use_escape, keep_key_case, invalid_escape_addslash, ordered )
	if use_escape == nil then
		use_escape = true
	end
	if keep_key_case == nil then
		keep_key_case = true
	end
	KEY_CASE = keep_key_case
	if invalid_escape_addslash == nil then
		invalid_escape_addslash = true
	end
	if ordered then
		ORDERED = true
	else
		ORDERED = false
	end
	tbl = {}
	tbl_focus = tbl
	tbl_tmp = nil
	value = nil
	lastvalue = nil
	escape = false
	is_comment = false
	stringtype = nil
	f = fread(fn, path)
	if not f then return tbl end
	for i = 1, #f do
		local char = strchar(f,i)

		if not char then
			FlushBuffer()
			break
		end

		if is_comment then
			if CHAR_NEWLINE[char] then
				is_comment = false
			end
		elseif escape then
			if char == "t" then
				buffer = buffer .. "\t"
			elseif char == "n" then
				buffer = buffer .. "\n"
			elseif char == "r" then
				buffer = buffer
			else
				if invalid_escape_addslash then
					buffer = buffer .. "\\"
				end
				buffer = buffer .. char
			end

			escape = false
		elseif char == "\\" and use_escape then
			escape = true
		elseif CHAR_STRING[char] then
			if not stringtype then
				FlushBuffer()
				stringtype = char
			elseif stringtype == char then
				FlushBuffer()
				stringtype = nil
			elseif stringtype then
				buffer = buffer .. char
			end
		elseif stringtype then
			buffer = buffer .. char
		elseif CHAR_COMMENT[char] then
			if CHAR_COMMENT[ strchar(f,i + 1,i + 1 ) ] then
				is_comment = true
			else
				buffer = buffer .. char
			end
		elseif CHAR_WHITESPACE[char] then
			if buffer ~= "" then
				FlushBuffer()
			end
		elseif CHAR_TABLE_OPEN[char] then
			PushTable()
		elseif CHAR_TABLE_CLOSE[char] then
			PopTable()
		else
			buffer = buffer .. char
		end
	end
	return tbl
end]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_matproxies.lua",[=[
local nvec = Vector()

local function SetPlayerColors(ply)
	if not IsValid(ply) then return end

	local _SetNWVector = ply.SetNW2Vector or ply.SetNWVector

	nvec.x = ply:GetInfoNum("cl_tfa_laser_color_r", 255)
	nvec.y = ply:GetInfoNum("cl_tfa_laser_color_g", 0)
	nvec.z = ply:GetInfoNum("cl_tfa_laser_color_b", 0)
	_SetNWVector(ply, "TFALaserColor", nvec)

	nvec.x = ply:GetInfoNum("cl_tfa_reticule_color_r", 255)
	nvec.y = ply:GetInfoNum("cl_tfa_reticule_color_g", 0)
	nvec.z = ply:GetInfoNum("cl_tfa_reticule_color_b", 0)
	_SetNWVector(ply, "TFAReticuleColor", nvec)
end

hook.Add("PlayerSpawn", "TFANetworkColors_Spawn", SetPlayerColors)
concommand.Add("sv_tfa_apply_player_colors", SetPlayerColors)

if not matproxy then return end

matproxy.Add({
	name = "PlayerWeaponColorStatic",
	init = function(self, mat, values)
		self.ResultTo = values.resultvar
	end,
	bind = function(self, mat, ent)
		if (not IsValid(ent)) then return end
		local owner = ent:GetOwner()
		if (not IsValid(owner) or not owner:IsPlayer()) then return end
		local col = owner:GetWeaponColor()
		if (not isvector(col)) then return end
		mat:SetVector(self.ResultTo, col * 1)
	end
})

local cvec = Vector()

matproxy.Add({
	name = "TFALaserColor",
	init = function(self, mat, values)
		self.ResultTo = values.resultvar
	end,
	bind = function(self, mat, ent)
		local owner

		if (IsValid(ent)) then
			owner = ent:GetOwner()

			if not IsValid(owner) then
				owner = ent:GetParent()
			end

			if IsValid(owner) and owner:IsWeapon() then
				owner = owner:GetOwner() or owner:GetOwner()
			end

			if not (IsValid(owner) and owner:IsPlayer()) then
				owner = GetViewEntity()
			end
		else
			owner = GetViewEntity()
		end

		if (not IsValid(owner) or not owner:IsPlayer()) then return end
		local c

		if owner.GetNW2Vector then
			c = owner:GetNW2Vector("TFALaserColor") or cvec
		else
			c = owner:GetNWVector("TFALaserColor") or cvec
		end

		cvec.x = math.sqrt(c.r / 255) --sqrt for gamma
		cvec.y = math.sqrt(c.g / 255)
		cvec.z = math.sqrt(c.b / 255)
		mat:SetVector(self.ResultTo, cvec)
	end
})

local cvec_r = Vector()

matproxy.Add({
	name = "TFAReticuleColor",
	init = function(self, mat, values)
		self.ResultTo = values.resultvar
	end,
	bind = function(self, mat, ent)
		local owner

		if (IsValid(ent)) then
			owner = ent:GetOwner()

			if not IsValid(owner) then
				owner = ent:GetParent()
			end

			if IsValid(owner) and owner:IsWeapon() then
				owner = owner:GetOwner() or owner:GetOwner()
			end

			if not (IsValid(owner) and owner:IsPlayer()) then
				owner = GetViewEntity()
			end
		else
			owner = GetViewEntity()
		end

		if (not IsValid(owner) or not owner:IsPlayer()) then return end
		local c

		if owner.GetNW2Vector then
			c = owner:GetNW2Vector("TFAReticuleColor") or cvec_r
		else
			c = owner:GetNWVector("TFAReticuleColor") or cvec_r
		end

		cvec_r.x = c.r / 255
		cvec_r.y = c.g / 255
		cvec_r.z = c.b / 255
		mat:SetVector(self.ResultTo, cvec_r)
	end
})

matproxy.Add({
	name = "TFA_RTScope",
	init = function(self, mat, values)
		self.RTMaterial = Material("!tfa_rtmaterial")
	end,
	bind = function(self, mat, ent)
		if not self.RTMaterial then
			self.RTMaterial = Material("!tfa_rtmaterial")
		end

		mat:SetTexture("$basetexture", self.RTMaterial:GetTexture("$basetexture"))
	end
})

local Lerp = Lerp
local RealFrameTime = RealFrameTime

local vector_one = Vector(1, 1, 1)

matproxy.Add({
	name = "TFA_CubemapTint",
	init = function(self, mat, values)
		self.ResultVar = values.resultvar or "$envmaptint"
		self.MultVar = values.multiplier
	end,
	bind = function(self, mat, ent)
		local tint = vector_one

		if IsValid(ent) then
			local mult = self.MultVar and mat:GetVector(self.MultVar) or vector_one

			tint = Lerp(RealFrameTime() * 10, mat:GetVector(self.ResultVar), mult * render.GetLightColor(ent:GetPos()))
		end

		mat:SetVector(self.ResultVar, tint)
	end
})

-- VMT Example:
--[[
	$envmapmultiplier	"[1 1 1]" // Lighting will be multiplied by this value

	Proxies
	{
		TFA_CubemapTint
		{
			resultvar	$envmaptint // Write final output to $envmaptint
			multiplier	$envmapmultiplier // Use our value for default envmap tint
		}
	}
]]
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_melee_autorun.lua",[=[
local vector_origin = Vector()

local timed_blocking_cv = GetConVar("sv_tfa_melee_blocking_timed")
local angle_mult_cv = GetConVar("sv_tfa_melee_blocking_anglemult")
local deflect_cv = GetConVar("sv_tfa_melee_blocking_deflection")
local stun_cv = GetConVar("sv_tfa_melee_blocking_stun_enabled")
local stuntime_cv = GetConVar("sv_tfa_melee_blocking_stun_time")

local bul = {
	HullSize = 5,
	Num = 1,
	Tracer = 1,
	AmmoType = "",
	TracerName = "Tracer",
	Spread = Vector(0.05,0.05,0),
	Distance = 56756
}

local function CanDeflect()
	return true
end

local function DeflectBullet( ent, dmginfo, olddmg )
	if dmginfo:IsDamageType( DMG_BULLET ) and CanDeflect() and ent.FireBullets then
		bul.Src = ent:GetShootPos()
		bul.Dir = ent:EyeAngles():Forward()
		bul.Damage = olddmg
		bul.Force = olddmg / 10
		local atk = dmginfo:GetAttacker()
		if IsValid( atk ) and atk.TFALastTracer then
			bul.Tracer = atk.TFALastTracer
		end
		ent:FireBullets( bul, false )
		dmginfo:ScaleDamage(0)
	end
end

local stuntime = 0.65

local function StunNPC( npc, ply )
	if stun_cv and not stun_cv:GetBool() then return end
	if ( not IsValid( npc ) ) or ( not npc:IsNPC() ) then
		return
	end
	if npc.ClearSchedule then
		npc:ClearSchedule()
	end
	if npc.SetEnemy then
		npc:SetEnemy(nil)
	end
	if npc.AddEntityRelationship and IsValid(ply) then
		local oldrel = npc.GetRelationship and npc:GetRelationship(ply) or D_HT
		npc:AddEntityRelationship( ply, D_NU, 99)
		stuntime = stuntime_cv:GetFloat()
		timer.Simple( stuntime , function()
			if IsValid(npc) and npc:IsNPC() and IsValid(ply) then
				npc:AddEntityRelationship( ply, oldrel, 99)
			end
		end)
	end
	if npc.ClearEnemyMemory then
		npc:ClearEnemyMemory()
	end
end

local function BlockDamageNew( ent, dmginfo )
	if not ent:IsPlayer() then return end
	if dmginfo:IsDamageType( DMG_DROWNRECOVER ) or dmginfo:IsDamageType(DMG_DIRECT) then return end
	local wep
	wep = ent:GetActiveWeapon()

	if (wep.IsTFAWeapon and wep.BlockDamageTypes and wep:GetStatus() == TFA.Enum.STATUS_BLOCKING) then
		local canblock = false
		for _,v in ipairs(wep.BlockDamageTypes) do
			if dmginfo:IsDamageType(v) then canblock = true end
		end

		local retVal = hook.Run("TFA_MeleeCanBlockDamage", wep, ent, dmginfo, canblock)
		if retVal ~= nil then
			canblock = retVal
		end

		if canblock then
			local damageinflictor, blockthreshold
			damageinflictor = dmginfo:GetInflictor()

			if (not IsValid(damageinflictor)) then
				damageinflictor = dmginfo:GetAttacker()
			end

			blockthreshold = ( wep.BlockCone or 135 ) / 2
			if angle_mult_cv then
				blockthreshold = blockthreshold * angle_mult_cv:GetFloat()
			end
			if ( IsValid(damageinflictor) and ( math.abs(math.AngleDifference( ent:EyeAngles().y, ( damageinflictor:GetPos() - ent:GetPos() ):Angle().y )) <= blockthreshold)) then
				local fac = math.Clamp( ( CurTime() - wep:GetBlockStart() - wep.BlockTimeWindow ) / wep.BlockTimeFade, 0, 1)
				local dmgscale
				if ( not timed_blocking_cv ) or timed_blocking_cv:GetBool() then
					dmgscale = Lerp(fac, wep.BlockDamageMaximum, wep.BlockDamageMinimum)
				else
					dmgscale = wep.BlockDamageMaximum
				end
				local olddmg = dmginfo:GetDamage()
				dmgscale = math.min( dmgscale, wep.BlockDamageCap / dmginfo:GetDamage() )
				--print(fac)
				dmginfo:ScaleDamage(dmgscale)
				dmginfo:SetDamagePosition(vector_origin)
				dmginfo:SetDamageType( bit.bor( dmginfo:GetDamageType(), DMG_DROWNRECOVER ) )
				wep:EmitSound(wep.BlockSound or "")

				if wep.ChooseBlockAnimation then
					wep:ChooseBlockAnimation()
				end

				if deflect_cv and deflect_cv:GetInt() == 2 then
					DeflectBullet( ent, dmginfo, olddmg )
				end

				if dmginfo:GetDamage() < 1 then
					if deflect_cv and deflect_cv:GetInt() == 1 and wep.BlockCanDeflect then
						DeflectBullet( ent, dmginfo, olddmg )
					end
					StunNPC( dmginfo:GetAttacker(), ent )
					return true
				end
				return
			end
		end
	end
end


hook.Add("EntityFireBullets","TFA_Melee_LogTracer",function(ent,bulv) --Record tracer for blocking
	ent.TFALastTracer = bulv.TracerName or ""
end)

local npc_dmg_scale_cv = GetConVar("sv_tfa_melee_damage_npc")
local ply_dmg_scale_cv = GetConVar("sv_tfa_melee_damage_ply")

hook.Add("EntityTakeDamage", "TFA_Melee_Scaling", function( ent, dmginfo )
	local wep = dmginfo:GetInflictor()
	if not IsValid(wep) then return end

	if wep:IsPlayer() then wep = wep:GetActiveWeapon() end
	if not IsValid(wep) or not wep:IsWeapon() or not wep.IsTFAWeapon or not wep.IsMelee then return end

	if ent:IsNPC() then
		dmginfo:ScaleDamage( npc_dmg_scale_cv:GetFloat() )
	elseif ent:IsPlayer() then
		dmginfo:ScaleDamage( ply_dmg_scale_cv:GetFloat() )
	end
end) --Cancel
hook.Add("EntityTakeDamage", "aaa_TFA_Melee_Block", function( ent, dmginfo )
	return BlockDamageNew( ent, dmginfo )
end) --Cancel
hook.Add("ScalePlayerDamage", "aaa_TFA_Melee_Block", function( ent, _, dmginfo ) --Cancel
	return BlockDamageNew( ent, dmginfo )
end)

game.AddAmmoType({
	name = "TFMSwordHitGenericSlash",
	dmgtype = DMG_SLASH,
	tracer = TRACER_NONE
})

local function TFMPlayerSpawn(ply)
	ply:SetNW2Vector("TFM_SwordPosition", Vector(1, 1, 1))
	ply:SetNW2Vector("TFM_SwordNormal", Vector(1, 1, 1))
	ply:SetNW2Bool("TFM_IsSprinting", false)
	ply:SetNW2Bool("TFM_IsBlocking", false)
	ply:SetNW2Bool("TFM_IsSwinging", false)
	ply:SetNW2Float("TFM_SwingStart", CurTime())
end

hook.Add("PlayerSpawn", "TFM_PlayerSpawn", TFMPlayerSpawn)

hook.Add("EntityTakeDamage", "TFM_Block", function(ent, dmginfo) --Legacy
	if ent:IsPlayer() then
		local wep
		wep = ent:GetActiveWeapon()

		if (wep.IsTFAWeapon and wep.BlockAngle) and (dmginfo:IsDamageType(DMG_SLASH) or dmginfo:IsDamageType(DMG_CLUB) or (wep.NinjaMode and wep.NinjaMode == true and (dmginfo:IsDamageType(DMG_CRUSH) or dmginfo:IsDamageType(DMG_BULLET)))) and wep:GetIronSights() then
			local damageinflictor, blockthreshold
			damageinflictor = dmginfo:GetInflictor()

			if (not IsValid(damageinflictor)) then
				damageinflictor = dmginfo:GetAttacker()
			end

			blockthreshold = wep.BlockAngle / 2 or 90

			if (IsValid(damageinflictor) and (math.abs((ent:GetAimVector():Angle() - (damageinflictor:GetPos() - ent:GetPos()):Angle()).y) <= blockthreshold)) or (math.abs((ent:GetAimVector():Angle() - (dmginfo:GetDamagePosition() - ent:GetPos()):Angle()).y) <= blockthreshold) then
				local fac = math.Clamp((CurTime() - wep:GetBlockStart() - wep.BlockWindow) / wep.BlockFadeTime, 0, 1)
				local dmgscale
				if ( not timed_blocking_cv ) or timed_blocking_cv:GetBool() then
					dmgscale = Lerp(fac, wep.BlockMaximum, wep.BlockMinimum)
				else
					dmgscale = wep.BlockMaximum
				end
				--print(fac)
				dmginfo:ScaleDamage(dmgscale)
				dmginfo:SetDamagePosition(vector_origin)
				wep:EmitSound(wep.Primary.Sound_Impact_Metal)

				if wep.BlockAnim then
					wep:BlockAnim()
				end
			end
		end
	end
end)
--Getting the position and angle of an attachment and sending it back to the server is wayyy too laggy.  Must be pre-coded.
--[[
if SERVER then
	util.AddNetworkString( "TFM_SAPacket" )
	net.Receive("TFM_SAPacket", function()
		local ply;
		ply = net.ReadEntity()
		local pos;
		pos = net.ReadVector()
		local norm;
		norm = net.ReadNormal()
		if IsValid(ply) then
			if pos and norm then
				ply:SetNW2Vector("TFM_SwordPosition",pos)
				ply:SetNW2Vector("TFM_SwordNormal",norm)
			end
		end
	end)
end
]]
--]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_meta.lua",[=[
local WEAPON = FindMetaTable("Weapon")

if WEAPON then
	function WEAPON:IsTFA() -- please do not use, just check for IsTFAWeapon directly
		return self.IsTFAWeapon
	end
else
	print("[TFA Base] Can't find weapon metatable!")
end

local PLAYER = FindMetaTable("Player")

if PLAYER then
	function PLAYER:TFA_ZoomKeyDown()
		if not IsValid(self) then return false end

		return self:GetNW2Bool("TFA_ZoomKeyDown", false)
	end

	function PLAYER:TFA_SetZoomKeyDown(isdown)
		if not IsValid(self) then return end

		-- SUNSET PERF 29/10/2026 : ecrit a chaque commande de chaque joueur arme (~87/s, 100 %
		-- meme valeur au profileur du 29/10) : ecrit seulement si la valeur actuelle differe
		-- (GetNW2Var rend nil tant qu'elle n'existe pas : elle est creee comme avant). Exact des
		-- deux cotes (comparaison a la valeur actuelle).
		if self:GetNW2Var("TFA_ZoomKeyDown") == isdown then return end

		self:SetNW2Bool("TFA_ZoomKeyDown", isdown)
	end
else
	print("[TFA Base] Can't find player metatable!")
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_netcode.lua",[=[
if SERVER then
	--Pool netstrings
	util.AddNetworkString("tfaSoundEvent")
	util.AddNetworkString("tfaSoundEventStop")
	util.AddNetworkString("tfa_base_muzzle_mp")
	util.AddNetworkString("tfaShotgunInterrupt")
	util.AddNetworkString("tfaRequestFidget")
	util.AddNetworkString("tfaSDLP")
	util.AddNetworkString("tfaArrowFollow")
	util.AddNetworkString("tfaTracerSP")
	util.AddNetworkString("tfaBaseShellSV")
	--util.AddNetworkString("tfaAltAttack")

	util.AddNetworkString("tfaHitmarker")
	util.AddNetworkString("tfaHitmarker3D")
	util.AddNetworkString("tfa_friendly_encounter")

	do
		local old_state = false

		timer.Create("tfa_friendly_encounter", 2, 0, function()
			local new_state = game.GetGlobalState("friendly_encounter") == GLOBAL_ON

			if old_state ~= new_state then
				net.Start("tfa_friendly_encounter")
				net.WriteBool(new_state)
				net.Broadcast()

				old_state = new_state
			end
		end)

		hook.Add("PlayerAuthed", "tfa_friendly_encounter", function()
			old_state = false
		end)
	end

	--Enable CKey Inspection

	net.Receive("tfaRequestFidget",function(length,client)
		local wep = client:GetActiveWeapon()
		if IsValid(wep) and wep.CheckAmmo then wep:CheckAmmo() end
	end)

	--Enable shotgun interruption
	net.Receive("tfaShotgunInterrupt", function(length, client)
		if IsValid(client) and client:IsPlayer() and client:Alive() then
			local ply = client
			local wep = ply:GetActiveWeapon()

			if IsValid(wep) and wep.ShotgunInterrupt then
				wep:ShotgunInterrupt()
			end
		end
	end)

	if game.SinglePlayer() then
		net.Receive("tfaSDLP",function(length,client)
			local bool = net.ReadBool()
			client.TFASDLP = bool
		end)
	end

	--Enable alternate attacks
	--[[
	net.Receive("tfaAltAttack", function(length, client)
		if IsValid(client) and client:IsPlayer() and client:Alive() then
			local ply = client
			wep = ply:GetActiveWeapon()

			if IsValid(wep) and wep.AltAttack then
				wep:AltAttack()
			end
		end
	end)
	]]--
else
	TFA.FriendlyEncounter = false

	net.Receive("tfa_friendly_encounter", function()
		TFA.FriendlyEncounter = net.ReadBool()
	end)

	--Arrow can follow entities clientside too
	net.Receive("tfaArrowFollow",function()
		local ent = net.ReadEntity()
		ent.targent = net.ReadEntity()
		ent.targbone = net.ReadInt( 8 )
		ent.posoff = net.ReadVector(  )
		ent.angoff = net.ReadAngle(  )
		ent:TargetEnt( false )
	end)

	--Receive sound events on client
	net.Receive("tfaSoundEvent", function(length, ply)
		local wep = net.ReadEntity()
		local snd = net.ReadString()
		local shouldPause = net.ReadBool()

		if IsValid(wep) and snd and snd ~= "" then
			wep:EmitSound(snd, nil, nil, nil, nil, shouldPause and SND_SHOULDPAUSE or SND_NOFLAGS)
		end
	end)

	net.Receive("tfaSoundEventStop", function(length, ply)
		local wep = net.ReadEntity()
		local snd = net.ReadString()

		if IsValid(wep) and snd and snd ~= "" then
			wep:StopSound(snd)
		end
	end)

	--Receive muzzleflashes on client
	net.Receive("tfa_base_muzzle_mp", function(length, ply)
		local wep = net.ReadEntity()
		if not IsValid(wep) or not wep.ShootEffectsCustom then return end

		-- SUNSET PERF 22/12/2026 : tir d'un autre joueur, derriere soi ou derriere un mur : rien a dessiner. Sinon la distance
		-- apparente regle le nombre de sprites (tfa/modules/cl_tfa_particles_lua.lua)
		local tireur = wep:GetOwner()

		if IsValid(tireur) and tireur ~= LocalPlayer() then
			local visible, loin = TFA.Particles.TirVisible(tireur)
			if not visible then return end

			wep.SunsetTirLoin = loin
			wep:ShootEffectsCustom(true)
			wep.SunsetTirLoin = nil
		else
			wep:ShootEffectsCustom(true)
		end
	end)

	net.Receive("tfaBaseShellSV", function(length, ply)
		local wep = net.ReadEntity()

		if IsValid(wep) and wep.MakeShellBridge then
			wep:MakeShellBridge()
		end
	end)

	net.Receive( "tfaTracerSP", function( length, ply )
		local part = net.ReadString()
		local startPos = net.ReadVector()
		local endPos = net.ReadVector()
		local woosh = net.ReadBool()
		local vent = net.ReadEntity()
		local att = net.ReadInt( 8 )
		if IsValid( vent ) then
			local aP = vent:GetAttachment( att or 1 )
			if aP then
				startPos = aP.Pos
			end
		end
		TFA.ParticleTracer( part, startPos, endPos, woosh, vent, att )
	end)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_npc_teamcolor.lua",[=[
local ENTMETA = FindMetaTable("Entity")
local PLYMETA = FindMetaTable("Player")
local NPCMETA = FindMetaTable("NPC")

local IsValid = ENTMETA.IsValid

local Alive = PLYMETA.Alive
local GetActiveWeapon = PLYMETA.GetActiveWeapon
local GetAimVector = PLYMETA.GetAimVector
local GetShootPos = PLYMETA.GetShootPos

local Disposition = NPCMETA.Disposition

local util_TraceLine = util.TraceLine
local MASK_SHOT = MASK_SHOT

if SERVER then
	util.AddNetworkString("TFA_NPC_DISP")

	-- [OPTIM] L'original tracait une ligne PLEINE MAP par joueur A CHAQUE TICK
	-- (juste pour la couleur du viseur sur les NPC) : ~0.23 ms/tick a 62 joueurs.
	-- Throttle a 4x/s par joueur : imperceptible (couleur du viseur mise a jour
	-- en 0.25s max), cout divise par ~5. Caches en clefs faibles (pas de fuite).
	local NPCDispCacheSV = setmetatable({}, { __mode = "k" })
	local trNPCOut = {}
	local trNPC = { mask = MASK_SHOT, output = trNPCOut }

	-- SUNSET PERF 29/10/2026 : capture du 28/10 (85 joueurs) : ce hook PlayerPostThink coutait
	-- encore 0,177 ms/tick, appele a chaque commande de chaque joueur juste pour tester son
	-- minuteur. Remplace par un hook Tick qui prend un joueur sur 4 a chaque tick (16 ticks/s) :
	-- chaque joueur est toujours trace toutes les 0,25 s, et les traces restent etalees.
	local TRANCHES = math.max(1, math.Round(0.25 / engine.TickInterval()))
	local tranche = 0

	-- SUNSET PERF 29/10/2026 (2) : capture du 29/10 02h38 (46 joueurs) : encore 0,12 ms/tick,
	-- presque tout dans le trace pleine map (MASK_SHOT) ci-dessous. Il ne sert que s'il touche
	-- un PNJ (35 sur rp_rockford, presque tous des PNJ de boutique). Avant de tracer : le trait
	-- passe-t-il dans la sphere englobante, tres agrandie, d'au moins un PNJ ? Sinon il ne peut
	-- en toucher aucun, et l'original ne faisait alors rien (ni message ni cache). Positions des
	-- PNJ relues a chaque tick ou un trace est demande, et apres chaque creation / suppression
	-- de PNJ : meme resultat que l'original.
	-- (pas ENTMETA.IsNPC : celui d'Entity rend toujours faux, c'est la metatable NPC qui
	-- rend vrai -> appel par methode)
	local WorldSpaceCenter, BoundingRadius = ENTMETA.WorldSpaceCenter, ENTMETA.BoundingRadius
	local function IsNPC(e) return e:IsNPC() end
	local engine_TickCount = engine.TickCount
	local LONGUEUR = 0xffff

	TFA.SunsetPNJ = TFA.SunsetPNJ or setmetatable({}, { __mode = "k" }) -- [pnj] = true
	local tPNJ = TFA.SunsetPNJ
	for _, e in ipairs(ents.GetAll()) do
		if IsNPC(e) then tPNJ[e] = true end -- lua refresh
	end
	local tX, tY, tZ, tR2, nPNJ = {}, {}, {}, {}, 0
	local iTickPNJ = -1

	hook.Add("OnEntityCreated", "TFA_NPCDispositionSync", function(ent)
		if IsNPC(ent) then
			tPNJ[ent] = true
			iTickPNJ = -1
		end
	end)
	hook.Add("EntityRemoved", "TFA_NPCDispositionSync", function(ent)
		if tPNJ[ent] then
			tPNJ[ent] = nil
			iTickPNJ = -1
		end
	end)

	-- SUNSET PERF 29/10/2026 : controle continu du 29/10 au soir : 25 Ko/s de dechets, un Vector
	-- (WorldSpaceCenter) par PNJ a chaque tick. Positions relues tous les RELECTURE ticks
	-- seulement (et toujours apres une creation / suppression de PNJ) ; la sphere est agrandie de
	-- MARGE unites, plus que le chemin d'un PNJ qui court pendant ce temps (~300 u/s) : un trait
	-- qui pourrait toucher un PNJ passe toujours le test, le trace reste celui de l'original.
	-- 21/12/2026 : marge 256 -> 96 (un PNJ qui court fait 75 u en 4 ticks) : beaucoup moins de traces pour rien.
	local RELECTURE, MARGE = 4, 96
	local function majPNJ()
		local iTick = engine_TickCount()
		if iTickPNJ ~= -1 and iTick >= iTickPNJ and iTick - iTickPNJ < RELECTURE then return end
		iTickPNJ = iTick
		nPNJ = 0
		for e in pairs(tPNJ) do
			if IsValid(e) then
				local c = WorldSpaceCenter(e)
				local r = BoundingRadius(e) * 2 + 32 + MARGE
				nPNJ = nPNJ + 1
				tX[nPNJ], tY[nPNJ], tZ[nPNJ], tR2[nPNJ] = c.x, c.y, c.z, r * r
			end
		end
	end

	-- Le segment s -> s + d * LONGUEUR passe-t-il dans la sphere d'un PNJ ?
	local function versUnPNJ(sx, sy, sz, dx, dy, dz)
		majPNJ()
		local dd = dx * dx + dy * dy + dz * dz
		if dd <= 0 then return true end
		for i = 1, nPNJ do
			local vx, vy, vz = tX[i] - sx, tY[i] - sy, tZ[i] - sz
			local t = (vx * dx + vy * dy + vz * dz) / dd
			if t < 0 then t = 0 elseif t > LONGUEUR then t = LONGUEUR end
			local ex, ey, ez = vx - dx * t, vy - dy * t, vz - dz * t
			if ex * ex + ey * ey + ez * ez <= tR2[i] then return true end
		end
		return false
	end

	local function PlayerPostThink(ply)
		if not Alive(ply) then return end

		local wep = GetActiveWeapon(ply)
		if not IsValid(wep) or not wep.IsTFAWeapon then return end

		if not NPCDispCacheSV[ply] then
			NPCDispCacheSV[ply] = setmetatable({}, { __mode = "k" })
		end

		-- SUNSET PERF 28/10/2026 : table de trace et de resultat reutilisees, fin du
		-- trait calculee sur place (avant : 2 tables et 2 Vector de plus par trace)
		local vStart = GetShootPos(ply)
		local vEnd = GetAimVector(ply)
		if not versUnPNJ(vStart.x, vStart.y, vStart.z, vEnd.x, vEnd.y, vEnd.z) then return end
		vEnd:Mul(0xffff)
		vEnd:Add(vStart)
		trNPC.start, trNPC.endpos, trNPC.filter = vStart, vEnd, ply
		util_TraceLine(trNPC)
		local targent = trNPCOut.Entity
		trNPC.filter = nil

		if IsValid(targent) and type(targent) == "NPC" then
			local disp = Disposition(targent, ply)

			if not NPCDispCacheSV[ply][targent] or NPCDispCacheSV[ply][targent] ~= disp then
				NPCDispCacheSV[ply][targent] = disp

				net.Start("TFA_NPC_DISP")
				net.WriteEntity(targent)
				net.WriteUInt(disp, 3)
				net.Send(ply)
			end
		end
	end

	local function NPCDispositionTick()
		tranche = tranche % TRANCHES + 1

		local _, plys = player.Iterator()

		for i = tranche, #plys, TRANCHES do
			local ply = plys[i]

			-- la liste en cache peut garder un joueur qui vient de partir
			if IsValid(ply) then
				PlayerPostThink(ply)
			end
		end
	end

	hook.Remove("PlayerPostThink", "TFA_NPCDispositionSync")
	hook.Add("Tick", "TFA_NPCDispositionSync", NPCDispositionTick)
else
	local NPCDispCacheSV = {}
	net.Receive("TFA_NPC_DISP", function()
		local ent = net.ReadEntity()
		local disp = net.ReadUInt(3)

		NPCDispCacheSV[ent] = disp
	end)

	function TFA.GetNPCDisposition(ent)
		return NPCDispCacheSV[ent]
	end
end]=])

