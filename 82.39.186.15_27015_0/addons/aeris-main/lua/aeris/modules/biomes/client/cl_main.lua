-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_main.lua
local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config

local REFRESH_DELAY = 0.5
local MAX_SPAWN = 12
local SOUND_SPEED = 9000
local INDOOR_VOLUME = 0.4
local NIGHT_SHADE = 0.22

local cvEnabled = CreateClientConVar("aeris_biomes", "1", true, false, "Vie des biomes (0 ou 1)", 0, 1)

local emitter, scene, wanted
local nextRefresh = 0
local position, velocity = Vector(), Vector()

Biomes.Scenes = Biomes.Scenes or {}
Biomes.Fade = 0
Biomes.Shade = 1
Biomes.Night = 0
Biomes.WindX, Biomes.WindY = 0, 0
Biomes.IsBusy = false
Biomes.Glow = CreateMaterial("aeris_biomes_glow", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_glow_04",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1,
})
Biomes.Paint = CreateMaterial("aeris_biomes_paint", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1,
})

local function pickScene(state)
	if cvEnabled:GetBool() == false or not state.eye then return end
	if state.eye.z < CONFIG.LowestZ or AerisArenes.FloorAt(state.eye) == 3 then return end
	if AerisArenes.ZoneAt(state.eye) then return end

	return Biomes.Scenes[state.biome]
end

local function refresh(state)
	local ply = LocalPlayer()
	wanted = pickScene(state)
	Biomes.IsBusy = ply:InPVP() or Aeris.Duel:IsFighting(ply)
	Biomes.IsOutdoor = state.outdoor > 0.5
	Biomes.Night = 1 - state.daylight
	Biomes.Shade = Lerp(state.daylight, NIGHT_SHADE, 1) * (1 - state.dark * 0.4)
	local yaw = state.windVector:Angle().y
	Biomes.WindX, Biomes.WindY = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	if scene and scene.Refresh then scene.Refresh(state.eye) end
end

local function clear()
	if scene and scene.Stop then scene.Stop() end
	if IsValid(emitter) then emitter:Finish() end
	emitter, scene = nil, nil
end

local function updateScene()
	local step = RealFrameTime() / CONFIG.FadeTime
	if wanted and wanted == scene then
		Biomes.Fade = math.min(Biomes.Fade + step, 1)

		return
	end

	Biomes.Fade = Biomes.Fade - step
	if scene and Biomes.Fade > 0 then return end

	if scene then clear() end
	Biomes.Fade = 0
	scene = wanted
end

function Biomes.Spawn(material, x, y, z, life, startAlpha, endAlpha, startSize, endSize)
	if emitter:GetNumActiveParticles() >= CONFIG.MaxParticles then return end

	position:SetUnpacked(x, y, z)
	local particle = emitter:Add(material, position)
	if not particle then return end

	particle:SetDieTime(life)
	particle:SetStartAlpha(startAlpha)
	particle:SetEndAlpha(endAlpha)
	particle:SetStartSize(startSize)
	particle:SetEndSize(endSize)

	return particle
end

function Biomes.Push(particle, x, y, z, gravity)
	velocity:SetUnpacked(x, y, z)
	particle:SetVelocity(velocity)
	if not gravity then return end

	velocity:SetUnpacked(0, 0, -gravity)
	particle:SetGravity(velocity)
end

function Biomes.Count(rate)
	return math.min(math.floor(rate * Biomes.Fade * FrameTime() + math.random()), MAX_SPAWN)
end

function Biomes.PickColumn()
	local columns = Aeris.Weather.State.columns

	return columns[math.random(math.max(#columns, 1))]
end

function Biomes.PlaySound(path, pos, level, pitch, volume)
	volume = volume * Aeris.Ambiance.MapVolume() * Lerp(Aeris.Weather.State.outdoor, INDOOR_VOLUME, 1)
	if volume <= 0 then return end

	timer.Simple(pos:Distance(EyePos()) / SOUND_SPEED, function()
		sound.Play(path, pos, level, pitch, volume)
	end)
end

function Biomes.DrawSky()
	if scene and scene.DrawSky then scene.DrawSky() end
end

if not Biomes.Map then return end

hook.Add("Think", "aeris/biomes/update-scene", function()
	local state = Aeris.Weather.State
	if RealTime() >= nextRefresh and IsValid(LocalPlayer()) then
		nextRefresh = RealTime() + REFRESH_DELAY
		refresh(state)
	end
	if scene ~= wanted or Biomes.Fade < 1 then updateScene() end
	if not scene or not scene.Update or not state.eye then return end

	if not IsValid(emitter) then emitter = ParticleEmitter(state.eye) end
	emitter:SetPos(state.eye)
	scene.Update(state.eye)
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/biomes/draw-scene", function(isDepth, isSkybox, isSkybox3D)
	if not scene or not scene.Draw or isDepth or isSkybox or isSkybox3D then return end

	scene.Draw(EyePos())
end)

