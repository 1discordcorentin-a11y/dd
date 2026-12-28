-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/client/scene.lua
local SCENE = Aeris.Evolution.Scene
local CFG = SCENE.Config

local CUT_MARGIN = 0.1
local WAIT_TIME = 1
local MIN_HEIGHT, MIN_RADIUS, MIN_BONES = 14, 10, 4
local BONE_MARGIN = 1.18
local SURFACE_SEARCH = 1500
local SWAY_SPEED = 12
local IDLE_NAMES = {"idle", "Idle", "idle_all_01", "stand"}
local ROAR_NAMES = {"ba02_roar01", "kw32_happyB01", "attack_FIST"}
local SWIM_NAMES = {"Idle_Swim", "Swim"}
local DEFAULT_COLOR = Color(120, 190, 255)
local TYPE_WHITENING, PALE = 0.15, 0.3

SCENE.List = SCENE.List or {}

local scenes = SCENE.List
local Clamp = math.Clamp

function SCENE.Smooth(low, high, value)
	local part = Clamp((value - low) / (high - low), 0, 1)

	return part * part * (3 - 2 * part)
end

local smooth = SCENE.Smooth

local function getColors(sId)
	local pokemon = Aeris.Config.Pokemons[sId]
	local types = pokemon and pokemon.type
	local first = Aeris.Config.PokemonTypes[istable(types) and types[1] or types]
	local second = istable(types) and Aeris.Config.PokemonTypes[types[2]] or nil
	local main = first and first.color1 or DEFAULT_COLOR
	local other = second and second.color1 or first and first.color2 or DEFAULT_COLOR

	local _, saturation = ColorToHSV(main)
	if saturation < PALE then main, other = other, main end

	return {main:Lerp(color_white, TYPE_WHITENING), Color(other.r, other.g, math.min(other.b, 255))}
end

local function findSequence(ent, names)
	for _, name in ipairs(names) do
		local sequence = ent:LookupSequence(name)
		if sequence >= 0 then return sequence end
	end
end

local function getBodyBones(ent)
	local bones, known = {}, {}
	for box = 0, ent:GetHitBoxCount(0) - 1 do
		local bone = ent:GetHitBoxBone(box, 0)
		if bone and not known[bone] then
			known[bone] = true
			bones[#bones + 1] = bone
		end
	end
	if #bones >= MIN_BONES then return bones end

	bones = {}
	for bone = 0, ent:GetBoneCount() - 1 do
		bones[#bones + 1] = bone
	end

	return bones
end

local function measure(ent, bones)
	local height, radius, count, middle = 0, 0, 0, Vector()
	local origin = ent:GetPos()
	ent:SetupBones()
	for _, bone in ipairs(bones) do
		local matrix = ent:GetBoneMatrix(bone)
		if not matrix then continue end

		local offset = matrix:GetTranslation() - origin
		height, radius = math.max(height, offset.z), math.max(radius, offset:Length2D())
		middle:Add(offset)
		count = count + 1
	end
	middle:Div(math.max(count, 1))

	return {
		height = math.max(height * BONE_MARGIN, MIN_HEIGHT),
		radius = math.max(radius * BONE_MARGIN, MIN_RADIUS),
		middle = middle,
	}
end

function SCENE.Measure(ent)
	return measure(ent, getBodyBones(ent))
end

local function getReach(size)
	return math.max(size.radius, size.height * 0.5)
end

local function createForm(sId, sSkin, pos, yaw, isFloating)
	local pokemon = Aeris.Config.Pokemons[sId]
	local ent = pokemon and ClientsideModel(Aeris.Shiny:GetModel(sId, sSkin), RENDERGROUP_OTHER)
	if not IsValid(ent) then return end

	ent:SetNoDraw(true)
	ent:SetPos(pos)
	ent:SetAngles(Angle(0, yaw, 0))
	if sSkin ~= "" then Aeris.Shiny:Apply(ent, sSkin) end

	local idle = findSequence(ent, isFloating and SWIM_NAMES or IDLE_NAMES) or findSequence(ent, IDLE_NAMES) or 0
	ent:ResetSequence(idle)

	local bones = getBodyBones(ent)

	return {
		ent = ent, id = sId, bones = bones, size = measure(ent, bones),
		idle = idle, sequence = idle, started = CurTime(),
	}
end

local function removeForms(scene)
	for _, form in ipairs({scene.old, scene.new}) do
		if IsValid(form.ent) then form.ent:Remove() end
	end
end

function SCENE:IsDrawing(ply)
	local scene = scenes[ply]

	return scene ~= nil and scene.released ~= true
end

function SCENE:IsSwitching(ply)
	return self:IsDrawing(ply) and scenes[ply].cfg == self.Switch
end

local function stopRise(scene)
	if not scene.hasRise or not IsValid(scene.ply) then return end

	scene.hasRise = false
	scene.ply:StopSound(scene.cfg.Sounds.Rise)
end

local function removeScene(scene)
	stopRise(scene)
	removeForms(scene)
	scenes[scene.ply] = nil
	SCENE:ReleaseCamera(scene)
end

local function findSurface(ply, pos)
	if ply:WaterLevel() == 0 then return end

	local surface = util.TraceLine({start = pos + Vector(0, 0, SURFACE_SEARCH), endpos = pos, mask = MASK_WATER})

	return surface.Hit and surface.StartSolid == false and surface.HitPos.z or nil
end

local function startScene(ply, start, cfg, sFrom, sTo, sFromSkin)
	if scenes[ply] then removeScene(scenes[ply]) end

	local pos, yaw = ply:GetPos(), ply:EyeAngles().y
	local isFloating = SCENE.IsFloating(ply)
	local old = createForm(sFrom, sFromSkin, pos, yaw, isFloating)
	local new = createForm(sTo, "", pos, yaw, isFloating)
	if not old or not new then
		removeForms({old = old or {}, new = new or {}})
		return
	end

	local scene = {
		ply = ply, cfg = cfg, start = start, pos = pos, yaw = yaw, old = old, new = new, isFloating = isFloating,
		colors = getColors(sTo), oldReach = getReach(old.size), newReach = getReach(new.size),
		skin = "", surface = findSurface(ply, pos), sway = Vector(), ribbons = {}, due = {},
		received = CurTime(), hasRise = true,
	}
	scenes[ply] = scene
	SCENE:PrepareEffects(scene)
	ply:EmitSound(cfg.Sounds.Rise, cfg.SoundLevel)
	if ply == LocalPlayer() and cfg == CFG then SCENE:TakeCamera(scene) end
end

net.Receive("Aeris.Evolution:Scene", function()
	local ply = net.ReadEntity()
	local start = net.ReadFloat()
	local sFrom, sTo, sFromSkin = net.ReadString(), net.ReadString(), net.ReadString()
	local cfg = net.ReadBool() and SCENE.Switch or CFG
	if not IsValid(ply) or not ply:IsPlayer() then return end

	startScene(ply, start, cfg, sFrom, sTo, sFromSkin)
end)

local function getForm(scene, part)
	local first, index = 0, 0
	local swaps = scene.cfg.Swaps
	for i, swap in ipairs(swaps) do
		if part < swap then break end
		first, index = swap, i
	end
	local last = swaps[index + 1] or 1
	local inside = Clamp((part - first) / (last - first), 0, 1)
	local form = index % 2 == 1 and scene.new or scene.old
	local swell = math.sin(math.pi * inside)
	if index == 0 then swell = math.cos(math.pi * 0.5 * inside) end
	if index == #swaps then swell = math.sin(math.pi * 0.5 * inside) end

	return form, swell * Lerp(part, 1, 0.75), index
end

function SCENE:GetState(scene, now)
	local cfg, age = scene.cfg, now - scene.start
	local part = Clamp((age - cfg.Morph) / (cfg.Burst - cfg.Morph), 0, 1)
	local form, swell, swaps = getForm(scene, part)
	local oldSize, newSize = scene.old.size, scene.new.size
	local blend = Lerp(part, 0.5, 1)
	local middle = oldSize.height ^ (1 - blend) * newSize.height ^ blend
	local height = Lerp(swell, middle, form.size.height)

	return {
		age = age,
		form = form,
		swaps = swaps,
		morph = part,
		scale = height / form.size.height,
		height = height,
		radius = form.size.radius * height / form.size.height,
		reach = Lerp(smooth(cfg.Morph - 0.4, cfg.Burst, age), scene.oldReach, scene.newReach),
		coat = age < cfg.Burst and smooth(cfg.Coat, cfg.Coat + cfg.Fill, age)
			or 1 - smooth(cfg.Burst + 0.12, cfg.Burst + 0.12 + cfg.Peel, age),
		power = smooth(0, cfg.Morph, age) * (1 - smooth(cfg.Burst, cfg.Burst + 0.35, age)),
		after = math.max(age - cfg.Burst, 0),
		isBurst = age >= cfg.Burst,
		fade = 1 - smooth(cfg.Duration - 0.9, cfg.Duration + cfg.Tail - 0.2, age),
	}
end

local function animate(form, now)
	local ent = form.ent
	local length = ent:SequenceDuration(form.sequence)
	local cycle = (now - form.started) / math.max(length, 0.1)
	if form.sequence ~= form.idle and cycle >= 1 then
		form.sequence, form.started, cycle = form.idle, now, 0
		ent:ResetSequence(form.idle)
	end
	ent:SetCycle(cycle % 1)
end

local function roar(scene, now)
	local form = scene.new
	local sequence = findSequence(form.ent, ROAR_NAMES)
	if not sequence or scene.isFloating then return end

	form.sequence, form.started = sequence, now
	form.ent:ResetSequence(sequence)
end

local function follow(scene, now)
	local ply = scene.ply
	local sSkin = ply:GetNWString("AerisShinyFolder", "")
	if sSkin ~= scene.skin and ply:GetCharacterID() == scene.new.id then
		local sModel = Aeris.Shiny:GetModel(scene.new.id, sSkin)
		local hasNewModel = sModel ~= Aeris.Shiny:GetModel(scene.new.id, scene.skin)
		local form = hasNewModel and createForm(scene.new.id, sSkin, scene.pos, scene.yaw, scene.isFloating)
		if form then
			scene.new.ent:Remove()
			scene.new = form
		end
		scene.skin = sSkin
		Aeris.Shiny:Apply(scene.new.ent, sSkin)
	end
	scene.pos = ply:GetPos() + Vector(0, 0, Aeris.Waves.GetLift(ply))
	for _, form in ipairs({scene.old, scene.new}) do
		form.ent:SetPos(scene.pos)
		animate(form, now)
	end
end

local function trackMotion(scene)
	local move = measure(scene.new.ent, scene.new.bones).middle - scene.new.size.middle
	scene.sway = LerpVector(math.min(FrameTime() * SWAY_SPEED, 1), scene.sway, move)
end

local function burst(scene)
	scene.hasBurst = true
	stopRise(scene)
	scene.ply:EmitSound(scene.cfg.Sounds.Burst, scene.cfg.SoundLevel)
	SCENE:BurstEffects(scene)
end

local function isGone(scene)
	local ply = scene.ply
	if not ply:Alive() or ply:GetNWBool("AerisInPokeball", false) then return true end

	return ply:GetCharacterID() ~= scene.new.id and CurTime() - scene.received > WAIT_TIME
end

local function release(scene, now)
	if scene.released then return end

	scene.released = true
	if now - scene.start < scene.cfg.Burst then scene.start = now - scene.cfg.Burst end
	SCENE:ReleaseCamera(scene)
end

local function isCut(scene, now)
	local isActive = SCENE:IsActive(scene.ply)
	scene.wasActive = scene.wasActive or isActive

	return isActive == false and (scene.wasActive or now - scene.received > WAIT_TIME)
end

local function updateScene(scene, now)
	if not IsValid(scene.ply) or isGone(scene) then return removeScene(scene) end
	local cfg = scene.cfg
	if now - scene.start > cfg.Duration + cfg.Tail then return removeScene(scene) end
	if now - scene.start < cfg.Duration - CUT_MARGIN and isCut(scene, now) then release(scene, now) end
	if now - scene.start >= cfg.Duration then release(scene, now) end

	if not scene.released then follow(scene, now) end
	local state = SCENE:GetState(scene, now)
	if state.isBurst and not scene.hasBurst then burst(scene) end
	if state.isBurst and not scene.released then trackMotion(scene) end
	if state.after > cfg.CryDelay and not scene.hasRoared then
		scene.hasRoared = true
		if cfg == CFG then roar(scene, now) end
		Aeris.Cry.Play(scene.ply, scene.new.id)
	end
	SCENE:UpdateEffects(scene, state, now)
end

hook.Add("Think", "aeris/evolution/update-scenes", function()
	if next(scenes) == nil then return SCENE:StopEffects() end

	local now, eye, order = CurTime(), EyePos(), {}
	for _, scene in pairs(scenes) do
		scene.distance = scene.pos:Distance(eye)
		order[#order + 1] = scene
	end
	table.sort(order, function(first, second) return first.distance < second.distance end)
	for rank, scene in ipairs(order) do
		scene.isDetailed = rank <= CFG.DetailedScenes and scene.distance < CFG.DetailDistance + scene.newReach * 4
		updateScene(scene, now)
	end
end)

hook.Add("PrePlayerDraw", "aeris/evolution/hide-player", function(ply)
	if next(scenes) == nil then return end
	if SCENE:IsDrawing(ply) or SCENE:IsInTheWay(ply) then return true end
end)

