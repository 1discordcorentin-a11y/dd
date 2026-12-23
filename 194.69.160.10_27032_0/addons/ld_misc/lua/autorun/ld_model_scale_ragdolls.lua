-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_model_scale_ragdolls.lua
if SERVER then
	AddCSLuaFile()
	return
end

LDModelScaleRagdolls = LDModelScaleRagdolls or {}
local tracked = LDModelScaleRagdolls

local lightDirections = {
	[BOX_FRONT] = Vector(1, 0, 0),
	[BOX_BACK] = Vector(-1, 0, 0),
	[BOX_RIGHT] = Vector(0, 1, 0),
	[BOX_LEFT] = Vector(0, -1, 0),
	[BOX_TOP] = Vector(0, 0, 1),
	[BOX_BOTTOM] = Vector(0, 0, -1)
}
local lightingOffset = Vector(0, 0, 2)

--- Échantillonne la lumière réelle autour du ragdoll pour le rendu manuel.
-- @param ent Entity
-- @param state table
-- @return Vector
local function updateLighting(ent, state)
	local origin = ent:GetLightingOriginEntity()
	local position = IsValid(origin) and origin:GetPos() or ent:GetPos() + lightingOffset
	if not state.lightColors or RealTime() >= (state.nextLightingUpdate or 0) then
		state.lightColors = state.lightColors or {}
		for face, normal in pairs(lightDirections) do
			state.lightColors[face] = render.ComputeLighting(position, normal)
		end
		state.nextLightingUpdate = RealTime() + 0.1
	end
	return position
end

--- Copie et redimensionne la pose sur un modèle animé acceptant ce callback.
-- @param visual Entity
-- @param boneCount number
local function scaleBones(visual, boneCount)
	if not visual.LDScaleBuildingForDraw then return end
	visual.LDScaleBuildingForDraw = nil
	local ent = visual.LDScaleSource
	if not IsValid(ent) then return end
	local scale = ent:GetNWFloat("LDModelScale", 1)
	local origin = ent:GetPos()
	local scaleVector = Vector(scale, scale, scale)
	for bone = 0, boneCount - 1 do
		local sourceMatrix = ent:GetBoneMatrix(bone)
		if sourceMatrix and visual:GetBoneName(bone) ~= "__INVALIDBONE__"
			and visual:BoneHasFlag(bone, BONE_USED_BY_ANYTHING) then
			local matrix = Matrix(sourceMatrix)
			matrix:SetTranslation(origin + (matrix:GetTranslation() - origin) * scale)
			matrix:Scale(scaleVector)
			visual:SetBoneMatrix(bone, matrix)
		end
	end
end

--- Affiche le substitut avec la pose et l'apparence du ragdoll physique.
-- @param ent Entity
local function drawScaledRagdoll(ent)
	local state = tracked[ent]
	local visual = state and state.visual
	if not IsValid(visual) then ent:DrawModel() return end

	ent:SetupBones()
	visual:SetPos(ent:GetPos())
	visual:SetAngles(ent:GetAngles())
	-- Les os sont déplacés manuellement : les limites de la pose par défaut
	-- ne correspondent plus au corps affiché.
	local mins, maxs = ent:GetRenderBounds()
	visual:SetRenderBounds(mins, maxs)
	visual:SetSkin(ent:GetSkin())
	visual:SetMaterial(ent:GetMaterial())
	-- La teinte est appliquée explicitement autour du DrawModel ci-dessous.
	visual:SetColor(color_white)
	visual:SetRenderMode(ent:GetRenderMode())
	for _, group in ipairs(ent:GetBodyGroups()) do
		visual:SetBodygroup(group.id, ent:GetBodygroup(group.id))
	end
	for index = 0, #ent:GetMaterials() - 1 do
		visual:SetSubMaterial(index, ent:GetSubMaterial(index))
	end
	for flex = 0, ent:GetFlexNum() - 1 do
		visual:SetFlexWeight(flex, ent:GetFlexWeight(flex))
	end
	visual:SetFlexScale(ent:GetFlexScale())
	visual:InvalidateBoneCache()
	visual.LDScaleBuildingForDraw = true
	visual:SetupBones()
	visual.LDScaleBuildingForDraw = nil
	-- Le calcul automatique dépend de la géométrie non déformée du substitut.
	-- Fournir le cube lumineux de la scène contourne ce calcul incorrect.
	local lightingPosition = updateLighting(ent, state)
	local previousR, previousG, previousB = render.GetColorModulation()
	local previousBlend = render.GetBlend()
	local tint = ent:GetColor()
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(lightingPosition)
	render.ResetModelLighting(0, 0, 0)
	for face, light in pairs(state.lightColors) do
		render.SetModelLighting(face, light.x, light.y, light.z)
	end
	render.SetColorModulation(tint.r / 255, tint.g / 255, tint.b / 255)
	render.SetBlend(tint.a / 255)
	visual:DrawModel()
	render.SetBlend(previousBlend)
	render.SetColorModulation(previousR, previousG, previousB)
	render.SuppressEngineLighting(false)
	render.ResetModelLighting(0, 0, 0)
	render.SetLightingOrigin(ent:GetPos())
end

--- Supprime le substitut et restaure le rendu précédent.
-- @param ent Entity
-- @param state table
local function removeVisual(ent, state)
	if IsValid(state.visual) then state.visual:Remove() end
	state.visual = nil
	if not IsValid(ent) then return end
	if ent.RenderOverride == state.override then
		ent.RenderOverride = state.previousOverride
	end
	if state.mins then ent:SetRenderBounds(state.mins, state.maxs) end
	state.override = nil
	state.mins = nil
	state.maxs = nil
end

--- Suit un ragdoll et retire l'ancien callback incompatible avec le moteur.
-- @param ent Entity
local function registerRagdoll(ent)
	if not IsValid(ent) or ent:GetClass() ~= "prop_ragdoll" then return end
	if ent.LDModelScaleCallback then
		ent:RemoveCallback("BuildBonePositions", ent.LDModelScaleCallback)
		ent.LDModelScaleCallback = nil
	end
	tracked[ent] = tracked[ent] or {}
end

hook.Remove("OnEntityCreated", "LDModelScale.RegisterRagdoll")
hook.Add("NetworkEntityCreated", "LDModelScale.RegisterRagdoll", registerRagdoll)

--- Synchronise le rendu, même lorsque le ragdoll physique est immobile.
hook.Add("Think", "LDModelScale.UpdateRagdolls", function()
	for ent, state in pairs(tracked) do
		if not IsValid(ent) then
			removeVisual(ent, state)
			tracked[ent] = nil
		else
			local scale = ent:GetNWFloat("LDModelScale", 1)
			if scale == 1 then
				if state.override then removeVisual(ent, state) end
			else
				if IsValid(state.visual) and state.visual:GetModel() ~= ent:GetModel() then
					removeVisual(ent, state)
				end
				if not IsValid(state.visual) then
					local visual = ClientsideModel(ent:GetModel(), RENDERGROUP_BOTH)
					if IsValid(visual) then
						visual:SetNoDraw(true)
						-- L'ombre moteur du substitut utiliserait sa pose non physique.
						visual:DrawShadow(false)
						visual.LDScaleSource = ent
						visual:AddCallback("BuildBonePositions", scaleBones)
						state.visual = visual
						state.previousOverride = ent.RenderOverride
						state.override = drawScaledRagdoll
						state.mins, state.maxs = ent:GetRenderBounds()
						ent.RenderOverride = state.override
					end
				end
				if state.mins then
					ent:SetRenderBounds(state.mins * scale, state.maxs * scale)
				end
			end
		end
	end
end)

-- Nettoyage des substituts lors d'un rechargement Lua.
for ent, state in pairs(tracked) do
	removeVisual(ent, state)
end
for _, ent in ipairs(ents.FindByClass("prop_ragdoll")) do
	registerRagdoll(ent)
end

