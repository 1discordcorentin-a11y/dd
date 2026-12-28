-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/cl_decor.lua
local Quests = Aeris.Quests

local CHECK_INTERVAL = 1
local SHOW_DISTANCE = 5000
local GROUND_UP, GROUND_DOWN = Vector(0, 0, 60), Vector(0, 0, 160)

local decors = {}

local function findGround(vPos)
	local tTrace = util.TraceLine({
		start = vPos + GROUND_UP,
		endpos = vPos - GROUND_DOWN,
		mask = MASK_SOLID_BRUSHONLY,
	})

	return tTrace.Hit and tTrace.HitPos or vPos
end

local function clear(sId)
	for _, eModel in ipairs(decors[sId] or {}) do
		if IsValid(eModel) then eModel:Remove() end
	end
	decors[sId] = nil
end

local function build(sId, tDecor)
	local tModels = {}
	for iModel, vPos in ipairs(tDecor.GetPositions()) do
		local eModel = ClientsideModel(tDecor.model, RENDERGROUP_BOTH)
		if IsValid(eModel) == false then return end

		eModel:SetPos(findGround(vPos) - Vector(0, 0, tDecor.sink or 0))
		eModel:SetAngles(Angle(0, tDecor.GetYaw and tDecor.GetYaw(iModel) or 0, 0))
		eModel:SetModelScale(tDecor.scale or 1)
		eModel:SetNoDraw(true)
		tModels[iModel] = eModel
	end
	decors[sId] = tModels
end

function Quests:GetDecor(sId)
	return decors[sId]
end

timer.Create("aeris/quests/place-decor", CHECK_INTERVAL, 0, function()
	if IsValid(LocalPlayer()) == false then return end

	for sId, tKind in pairs(Quests.Kinds) do
		local tPlace = tKind.Decor and Quests:GetPlace(sId)
		if not tPlace then continue end

		local bNear = EyePos():DistToSqr(tPlace.pos) < SHOW_DISTANCE ^ 2
		local tModels = decors[sId]
		if tModels and (not bNear or IsValid(tModels[1]) == false) then
			clear(sId)
		elseif bNear and not tModels then
			build(sId, tKind.Decor)
		end
	end
end)

hook.Add("PostDrawOpaqueRenderables", "aeris/quests/draw-decor", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for sId, tModels in pairs(decors) do
		for iModel, eModel in ipairs(tModels) do
			if IsValid(eModel) then Quests.Kinds[sId].Decor.Draw(iModel, eModel) end
		end
	end
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/quests/draw-decor-glow", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for sId, tModels in pairs(decors) do
		for iModel, eModel in ipairs(tModels) do
			if IsValid(eModel) then Quests.Kinds[sId].Decor.DrawGlow(iModel, eModel) end
		end
	end
end)

