-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/client/character.lua
local Escape = Aeris.Escape
local Character = Escape.Character or {}
Escape.Character = Character

local DISC = Escape.Config.Disc
local Corps = Aeris.ZA.Corps

local FOV = 30
local VIEW_SIZE = 900
local VIEW_UNITS = 98
local FEET = 262
local YAW = 163
local TRAINER_SCALE = 1.03
local POKEMON_HEIGHT, POKEMON_WIDTH = 60, 62
local GREETING, IDLE = "za_btl_win", "za_idle"
local GREETING_END = 0.98
local AMBIENT = Vector(0.46, 0.48, 0.54)
local LIGHTS = {
	{type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.62, 0.6, 0.56), dir = Vector(1, -0.7, -0.7):GetNormalized()},
	{type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.26, 0.36, 0.52), dir = Vector(0.4, 1, -0.1):GetNormalized()},
	{type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.5, 0.62, 0.8), dir = Vector(-1, 0, -0.4):GetNormalized()}
}

local CAMERA_DISTANCE = VIEW_UNITS / 2 / math.tan(math.rad(FOV / 2))
local CAMERA = Vector(-CAMERA_DISTANCE, 0, FEET * VIEW_UNITS / VIEW_SIZE)

local function getTrainerDraft(ply)
	if ply:HasCustomTrainerModel() then return end

	return ply:GetTrainerDraft()
end

local function createTrainer(tSheet, tDraft)
	local eModel = Corps.CreatePreview(tSheet, vector_origin, Angle(0, YAW, 0))
	eModel:SetModelScale(tSheet.taille * TRAINER_SCALE)
	Aeris.CharacterCreator.BodyParts:ApplyDraft(eModel, tDraft)
	Corps.SetAnimation(eModel, GREETING)

	return eModel
end

local function copyLook(eModel, ply)
	eModel:SetSkin(ply:GetSkin())
	for _, tGroup in ipairs(ply:GetBodyGroups()) do
		eModel:SetBodygroup(tGroup.id, ply:GetBodygroup(tGroup.id))
	end
	for i = 0, #ply:GetMaterials() - 1 do
		eModel:SetSubMaterial(i, ply:GetSubMaterial(i))
	end
end

local function createFromPlayer(ply)
	local eModel = ClientsideModel(ply:GetModel(), RENDERGROUP_OPAQUE)
	if not IsValid(eModel) then return end

	local vMins, vMaxs = eModel:GetRenderBounds()
	local vSize = vMaxs - vMins
	local flScale = math.min(POKEMON_HEIGHT / vSize.z, POKEMON_WIDTH / math.max(vSize.x, vSize.y))
	eModel:SetModelScale(flScale)
	eModel:SetPos(Vector(0, 0, math.max(0, -vMins.z * flScale)))
	eModel:SetAngles(Angle(0, YAW, 0))
	copyLook(eModel, ply)
	Aeris.ModelView:SetupEntitySequence(eModel)

	return eModel
end

function Character:Remove()
	local eModel = self.eModel
	self.eModel, self.xLook = nil, nil
	if not IsValid(eModel) then return end

	Corps.Clear(eModel)
	eModel:Remove()
end

function Character:Refresh()
	local ply = LocalPlayer()
	if not ply:GetCharacterType() then return self:Remove() end

	local tDraft = getTrainerDraft(ply)
	local tSheet = tDraft and Aeris.CharacterCreator:GetSheet(tDraft)
	local xLook = tSheet or ply:GetModel()
	if self.xLook == xLook and IsValid(self.eModel) then return end

	self:Remove()
	self.xLook = xLook
	self.eModel = tSheet and createTrainer(tSheet, tDraft) or createFromPlayer(ply)
	if IsValid(self.eModel) then self.eModel:SetNoDraw(true) end
end

local function animate(eModel)
	eModel:FrameAdvance(RealFrameTime())
	if eModel.ZaAnimation == GREETING and eModel:GetCycle() >= GREETING_END then Corps.SetAnimation(eModel, IDLE) end
end

function Character:Draw(flAlpha)
	local eModel = self.eModel
	if not IsValid(eModel) then return end

	animate(eModel)

	local iSize = Escape.U(VIEW_SIZE)
	local iX, iY = Escape.X(DISC.x) - iSize / 2, Escape.Y(DISC.y) - iSize / 2
	cam.Start3D(CAMERA, angle_zero, FOV, iX, iY, iSize, iSize, 5, 1024)
		render.ClearDepth()
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(eModel:GetPos())
		render.ResetModelLighting(AMBIENT.x, AMBIENT.y, AMBIENT.z)
		render.SetLocalModelLights(LIGHTS)
		render.SetBlend(flAlpha)
		Aeris.CharacterCreator.BodyParts:DrawPreviewAssembly(eModel)
		render.SetBlend(1)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

