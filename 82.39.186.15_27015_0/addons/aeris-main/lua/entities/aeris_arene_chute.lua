-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_chute.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Chute d'eau (épreuve Eau)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

local CONFIG = include("aeris_arenes/eau/sh_epreuve.lua")
local PLACEHOLDER_MODEL = "models/hunter/plates/plate.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Flowing")
	self:NetworkVar("Int", 0, "FallIndex")
end

local function fallBox(fall)
	local rect, margin = fall.rect, CONFIG.FALL_MARGIN
	local pos = fall.pos
	local mins = Vector(rect[1] - margin - pos.x, rect[3] - margin - pos.y, 0)
	local maxs = Vector(rect[2] + margin - pos.x, rect[4] + margin - pos.y, fall.top - pos.z)

	return mins, maxs
end

function ENT:SetupBox()
	local fall = CONFIG.FALLS[self:GetFallIndex()]
	if not fall then return end

	local mins, maxs = fallBox(fall)
	self:SetCollisionBounds(mins, maxs)
	if CLIENT then self:SetRenderBounds(mins, maxs) end
	self.fall = fall
end

function ENT:Initialize()
	self:SetModel(PLACEHOLDER_MODEL)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetupBox()
	self:DrawShadow(false)
end

if SERVER then
	function ENT:SetFlowingState(flowing)
		self:SetFlowing(flowing)
		self:SetNotSolid(flowing == false)
	end

	return
end

local MAT_WATER = Material("pokemon/hulbury_eau/chute")
local SEGMENTS = 16
local LAYERS = {0.92, 0.62}
local TEXTURE_HEIGHT = 420
local TEXTURE_WIDTH_REPEAT = 2
local SCROLL_SPEED = 0.9
local POUR_TIME = 0.6
local SPLASH_INTERVAL = 0.12
local SPLASH_DISTANCE = 2500
local SPLASH_SCALE_MIN, SPLASH_SCALE_MAX = 5, 9
local SOUND_FILES = {
	"sound/pokemon/hulbury_eau/chute_1.ogg",
	"sound/pokemon/hulbury_eau/chute_2.ogg",
	"sound/pokemon/hulbury_eau/chute_3.ogg",
}
local SOUND_GAIN = 0.9
local SOUND_FADE_MIN, SOUND_FADE_MAX = 200, 1600
local SOUND_FADE_RATE = 2
local scrollMatrix = Matrix()

local function volumeSetting()
	local convar = GetConVar("hulbury_eau_volume")

	return convar and convar:GetFloat() or 0.7
end

hook.Add("PreDrawTranslucentRenderables", "aeris/arenes/eau/scroll-water", function(depth, skybox)
	if depth or skybox then return end

	scrollMatrix:SetTranslation(Vector(0, -(RealTime() * SCROLL_SPEED) % 1, 0))
	MAT_WATER:SetMatrix("$basetexturetransform", scrollMatrix)
end)

local function addCylinder(center, radius, bottom, top)
	local step = 2 * math.pi / SEGMENTS
	local height = top - bottom
	local vTop, vBottom = 0, height / TEXTURE_HEIGHT
	for i = 0, SEGMENTS - 1 do
		local a0, a1 = i * step, (i + 1) * step
		local p0 = center + Vector(math.cos(a0) * radius, math.sin(a0) * radius, 0)
		local p1 = center + Vector(math.cos(a1) * radius, math.sin(a1) * radius, 0)
		local u0, u1 = i / SEGMENTS * TEXTURE_WIDTH_REPEAT, (i + 1) / SEGMENTS * TEXTURE_WIDTH_REPEAT
		local quad = {
			{p0 + Vector(0, 0, top - center.z), u0, vTop},
			{p1 + Vector(0, 0, top - center.z), u1, vTop},
			{p1 + Vector(0, 0, bottom - center.z), u1, vBottom},
			{p0 + Vector(0, 0, top - center.z), u0, vTop},
			{p1 + Vector(0, 0, bottom - center.z), u1, vBottom},
			{p0 + Vector(0, 0, bottom - center.z), u0, vBottom},
		}
		for _, vertex in ipairs(quad) do
			mesh.Position(vertex[1])
			mesh.TexCoord(0, vertex[2], vertex[3])
			mesh.Color(255, 255, 255, 255)
			mesh.AdvanceVertex()
		end
	end
end

function ENT:BuildMesh()
	local fall = self.fall
	local rect = fall.rect
	local halfWidth = math.min(rect[2] - rect[1], rect[4] - rect[3]) * 0.5
	local center = Vector((rect[1] + rect[2]) * 0.5, (rect[3] + rect[4]) * 0.5, fall.pos.z)
	self.center, self.radius = center, halfWidth
	self.waterMesh = Mesh()
	mesh.Begin(self.waterMesh, MATERIAL_TRIANGLES, SEGMENTS * 2 * #LAYERS)
	for _, layer in ipairs(LAYERS) do addCylinder(center, halfWidth * layer, fall.pos.z, fall.top) end
	mesh.End()
end

function ENT:StartSound()
	local file = SOUND_FILES[(self:GetFallIndex() - 1) % #SOUND_FILES + 1]
	self.soundVolume = 0
	sound.PlayFile(file, "3d noplay noblock", function(channel)
		if not IsValid(channel) then return end
		if not IsValid(self) then
			channel:Stop()

			return
		end

		channel:SetPos(self.center + Vector(0, 0, (self.fall.top - self.fall.pos.z) * 0.3))
		channel:Set3DFadeDistance(SOUND_FADE_MIN, SOUND_FADE_MAX)
		channel:EnableLooping(true)
		channel:SetVolume(0)
		channel:Play()
		self.channel = channel
	end)
end

function ENT:Think()
	if not self.fall then self:SetupBox() end
	if not self.fall then return end

	if not self.waterMesh then
		self:BuildMesh()
		self:StartSound()
	end

	local flowing = self:GetFlowing()
	if flowing ~= self.lastFlowing then
		self.changedAt = self.lastFlowing == nil and 0 or CurTime()
		self.lastFlowing = flowing
	end

	if IsValid(self.channel) then
		local target = flowing and volumeSetting() * SOUND_GAIN or 0
		self.soundVolume = math.Approach(self.soundVolume, target, FrameTime() * SOUND_FADE_RATE)
		self.channel:SetVolume(self.soundVolume)
	end
	self:Splash()
end

function ENT:PourProgress()
	return math.Clamp((CurTime() - (self.changedAt or 0)) / POUR_TIME, 0, 1)
end

function ENT:Splash()
	if not self:GetFlowing() or self:PourProgress() < 1 then return end
	if CurTime() < (self.nextSplash or 0) then return end
	if LocalPlayer():GetPos():DistToSqr(self.center) > SPLASH_DISTANCE * SPLASH_DISTANCE then return end

	self.nextSplash = CurTime() + SPLASH_INTERVAL
	local angle = math.Rand(0, 2 * math.pi)
	local distance = math.Rand(0.2, 0.9) * self.radius
	local data = EffectData()
	data:SetOrigin(self.center + Vector(math.cos(angle) * distance, math.sin(angle) * distance, 2))
	data:SetScale(math.Rand(SPLASH_SCALE_MIN, SPLASH_SCALE_MAX))
	util.Effect("watersplash", data)
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
	if not self.waterMesh then return end

	local progress = self:PourProgress()
	local flowing = self:GetFlowing()
	if not flowing and progress >= 1 then return end

	local fall = self.fall
	local front = fall.top - (fall.top - fall.pos.z) * progress
	local normal = flowing and Vector(0, 0, 1) or Vector(0, 0, -1)
	local distance = flowing and front or -front
	local clipping = progress < 1
	local oldClipping
	if clipping then
		oldClipping = render.EnableClipping(true)
		render.PushCustomClipPlane(normal, distance)
	end
	render.SetMaterial(MAT_WATER)
	self.waterMesh:Draw()
	if clipping then
		render.PopCustomClipPlane()
		render.EnableClipping(oldClipping)
	end
end

function ENT:OnRemove()
	if IsValid(self.channel) then self.channel:Stop() end
	if self.waterMesh then self.waterMesh:Destroy() end
end

