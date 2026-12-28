-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/za_body.lua
Aeris.ZA.Corps = Aeris.ZA.Corps or {entities = {}, owners = {}, sheetSlots = setmetatable({}, {__mode = "k"})}

local Corps = Aeris.ZA.Corps
local Compo = Aeris.ZA.Compo
local PATH = Aeris.ZA.PATH
local HIDDEN = PATH .. "cache"
local SHUT_EYE = PATH .. "cil_base"
local SHEET_BY_MATERIAL = {
	peau_visage = "visage", peau_haut = "haut", peau_bas = "bas", frange = "frange", oeil_g = "oeil_g", oeil_d = "oeil_d"
}
local BROW_KEYS = {"a", "b", "c"}
local LASH_KEYS = {"a", "b", "c", "d"}
local BLINK_TIME = 0.16
local BLINK_MIN, BLINK_MAX = 2.2, 5.5
local EXPRESSION_SPEED = 7
local HAT_CUT = 1
local HEAD_SLOTS = {"coiffure", "chapeau", "lunettes", "boucles", "frange"}
local FOOT_GROUPS = "cd"
local SHADOW_SLOTS = {haut = true, bas = true, tenue = true, uniforme = true}
local SHAPED_SLOTS = {"lunettes", "boucles"}
local BODY_SLOTS = {"haut", "bas", "tenue", "chaussures", "jambes", "gants", "sac", "chapeau", "lunettes", "frange"}
local LASH_COLOR = Vector(0.09, 0.075, 0.08)
local ONE = Vector(1, 1, 1)
local SHAPE_DISTANCE_SQR = 1500 ^ 2

local function toVector(color)
	return Vector(color[1] / 255, color[2] / 255, color[3] / 255)
end

local function getOwner(ent)
	if ent.ZaColors then return ent end

	local parent = ent:GetParent()

	return IsValid(parent) and parent or ent
end

local function addProxy(name, key)
	matproxy.Add({
		name = name,
		init = function(self, _, values)
			self.Result = values.resultvar
		end,
		bind = function(self, material, ent)
			if not IsValid(ent) then return material:SetVector(self.Result, ONE) end

			local colors = getOwner(ent).ZaColors
			material:SetVector(self.Result, colors and colors[key] or ONE)
		end
	})
end

addProxy("ZaPeau", "peau")
addProxy("ZaCheveux", "cheveux")
addProxy("ZaSourcils", "sourcils")
addProxy("ZaCils", "cils")

local function getBaseTint(ent)
	if ent.ZaBaseModel == ent:GetModel() then return ent.ZaBaseTint end

	ent.ZaBaseModel = ent:GetModel()
	local color = Aeris.ZA.BASE_COLORS[string.sub(string.GetFileFromFilename(ent.ZaBaseModel), 1, 10)]
	ent.ZaBaseTint = color and toVector(color) or ONE

	return ent.ZaBaseTint
end

matproxy.Add({
	name = "ZaTeinte",
	init = function(self, _, values)
		self.Result = values.resultvar
	end,
	bind = function(self, material, ent)
		material:SetVector(self.Result, IsValid(ent) and (ent.ZaTint or getBaseTint(ent)) or ONE)
	end
})

local function getHiddenLegs(fiche)
	local items = Aeris.ZA.ITEM_BY_ID
	local body = items[fiche.objets.tenue or fiche.objets.bas]

	return body and body.hide or ""
end

function Corps.GetModel(fiche, slot)
	local id = fiche.objets[slot]
	if not id then return end
	if fiche.objets.tenue and (slot == "haut" or slot == "bas") then return end
	if Aeris.ZA.SLOTS[slot].body then id = (fiche.sexe == "f" and "p2_" or "p1_") .. id end

	return Aeris.ZA.MODELS .. id .. ".mdl", id
end

local function getParts(ent, fiche)
	local parts = {}
	for _, slot in ipairs(Aeris.ZA.SLOT_ORDER) do
		local model, id = Corps.GetModel(fiche, slot)
		if model then parts[slot] = {model = model, id = id} end
	end
	if not parts.chapeau then parts.frange = {model = Aeris.ZA.MODELS .. "p0_hdw9999_00.mdl", id = "p0_hdw9999_00"} end
	if ent.ZaIsHeadless then
		for _, slot in ipairs(HEAD_SLOTS) do parts[slot] = nil end
	end
	if ent.ZaIsRolling then parts.chaussures = nil end
	if ent.ZaOutfit then
		for _, slot in ipairs(BODY_SLOTS) do parts[slot] = nil end
		parts.uniforme = {model = ent.ZaOutfit, id = ""}
	end

	return parts
end

local function setGroup(ent, name, value)
	local group = ent:FindBodygroupByName(name)
	if group >= 0 then ent:SetBodygroup(group, value) end
end

local function applyGroups(ent, part, slot, fiche)
	if slot == "coiffure" then setGroup(part, "coupe", (fiche.objets.chapeau or ent.ZaOutfit) and HAT_CUT or 0) end
	if slot == "chapeau" or slot == "frange" then setGroup(part, "frange", fiche.frange) end
	if slot ~= "jambes" then return end

	local hidden = getHiddenLegs(fiche) .. (ent.ZaIsRolling and FOOT_GROUPS or "")
	for _, key in ipairs({"a", "b", "c", "d"}) do setGroup(part, key, string.find(hidden, key, 1, true) and 1 or 0) end
end

local function isShown(ply)
	if ply:GetNoDraw() or not ply:Alive() then return false end
	if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") then return false end

	return ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer()
end

local function drawPart(part, flags)
	local owner = Corps.owners[part]
	if IsValid(owner) and isShown(owner) then part:DrawModel(flags) end
end

local function getTint(slot, id, fiche)
	local color = fiche.teintes[slot] or Aeris.ZA.BASE_COLORS[string.sub(id, 1, 10)]

	return color and toVector(color) or ONE
end

local function attachPart(ent, part)
	part:SetParent(ent)
	part:SetLocalPos(vector_origin)
	part:SetLocalAngles(angle_zero)
	part:AddEffects(EF_BONEMERGE)
end

local function createPart(ent, model, slot)
	local part = ClientsideModel(model, RENDERGROUP_OPAQUE)
	attachPart(ent, part)
	part:DrawShadow(ent:IsPlayer() and SHADOW_SLOTS[slot] == true)
	part:SetNoDraw(not ent:IsPlayer())
	if ent:IsPlayer() then part.RenderOverride = drawPart end
	Corps.owners[part] = ent

	return part
end

local function removePart(ent, slot)
	local part = ent.ZaParts[slot]
	ent.ZaParts[slot] = nil
	Corps.owners[part or false] = nil
	if IsValid(part) then part:Remove() end
end

local function syncParts(ent, fiche)
	local wanted = getParts(ent, fiche)
	for slot, part in pairs(ent.ZaParts) do
		if not IsValid(part) or not wanted[slot] or wanted[slot].model ~= part.ZaModel then removePart(ent, slot) end
	end
	for slot, info in pairs(wanted) do
		local part = ent.ZaParts[slot]
		if not part then
			part = createPart(ent, info.model, slot)
			part.ZaModel = info.model
			ent.ZaParts[slot] = part
		end
		applyGroups(ent, part, slot, fiche)
		part.ZaTint = getTint(slot, info.id, fiche)
	end
end

local function getFlexes(ent)
	local model = ent:GetModel()
	if ent.ZaFlexModel == model then return ent.ZaFlexes end

	local flexes = {}
	for i = 0, ent:GetFlexNum() - 1 do flexes[ent:GetFlexName(i)] = i end
	ent.ZaFlexModel, ent.ZaFlexes = model, flexes

	return flexes
end

local function applyShape(ent, flexes, fiche)
	for _, shape in ipairs(Aeris.ZA.SHAPES) do
		local weight = fiche.formes[shape.key] or 0
		local plus, minus = flexes[shape.key .. "_plus"], flexes[shape.key .. "_moins"]
		if plus then ent:SetFlexWeight(plus, math.max(weight, 0)) end
		if minus then ent:SetFlexWeight(minus, math.max(-weight, 0)) end
	end
end

local function getBaseName(path)
	return string.match(path, "([^/\\]+)$")
end

local function applySheets(ent, fiche, slot)
	local list = {ent}
	for _, part in pairs(ent.ZaParts) do list[#list + 1] = part end

	for _, piece in ipairs(list) do
		for index, path in ipairs(piece:GetMaterials()) do
			local name = getBaseName(path)
			local kind = SHEET_BY_MATERIAL[name] or string.EndsWith(name, "_cheveux") and "cheveux"
			if kind and ent.ZaIsShut and string.StartsWith(kind, "oeil_") then
				piece:SetSubMaterial(index - 1, SHUT_EYE)
			elseif kind then
				piece:SetSubMaterial(index - 1, slot and Compo.Paint(slot, kind, fiche).name or nil)
			end
		end
	end
end

local function applyHairs(ent, fiche)
	local shown = {["cil_" .. LASH_KEYS[fiche.cils]] = true, ["sourcil_" .. BROW_KEYS[fiche.sourcils]] = true}
	for index, path in ipairs(ent:GetMaterials()) do
		local name = getBaseName(path)
		local isOption = string.find(name, "^sourcil_") or string.find(name, "^cil_%a$")
		ent:SetSubMaterial(index - 1, isOption and not shown[name] and HIDDEN or "")
	end
end

function Corps.Apply(ent, fiche)
	ent.ZaParts = ent.ZaParts or {}
	ent.ZaSheet = fiche
	ent.ZaColors = {
		peau = toVector(fiche.peau),
		cheveux = toVector(fiche.cheveux),
		sourcils = toVector(fiche.sourcils_couleur),
		cils = LASH_COLOR
	}
	ent.AerisSkinColor = Color(fiche.peau[1], fiche.peau[2], fiche.peau[3])
	Corps.entities[ent] = true
	syncParts(ent, fiche)
	applyHairs(ent, fiche)
	applySheets(ent, fiche, ent.ZaSlot)
end

function Corps.SetSlot(ent, slot)
	if ent:IsPlayer() then Corps.sheetSlots[ent.ZaSheet] = slot end
	if ent.ZaSlot == slot then return end

	ent.ZaSlot = slot
	applySheets(ent, ent.ZaSheet, slot)
end

local PIECE_MARGIN = 1.35
local pieceBounds = {}

function Corps.GetPieceBounds(model)
	if not string.StartsWith(model, Aeris.ZA.MODELS) then return end
	if pieceBounds[model] then return unpack(pieceBounds[model]) end

	local mins, maxs = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	for _, piece in ipairs(util.GetModelMeshes(model) or {}) do
		for _, vertex in ipairs(piece.triangles) do
			local pos = vertex.pos
			mins:SetUnpacked(math.min(mins.x, pos.x), math.min(mins.y, pos.y), math.min(mins.z, pos.z))
			maxs:SetUnpacked(math.max(maxs.x, pos.x), math.max(maxs.y, pos.y), math.max(maxs.z, pos.z))
		end
	end
	if mins.x > maxs.x then return end

	local size = maxs - mins
	pieceBounds[model] = {(mins + maxs) / 2, math.max(size.x, size.y, size.z) * PIECE_MARGIN}

	return unpack(pieceBounds[model])
end

function Corps.Repaint()
	for _, sheets in pairs(Compo.slots) do
		for _, sheet in pairs(sheets) do sheet.token = nil end
	end
	for ent in pairs(Corps.entities) do
		if IsValid(ent) and ent.ZaSlot then applySheets(ent, ent.ZaSheet, ent.ZaSlot) end
	end
end
hook.Add("OnScreenSizeChanged", "aeris/charactercreator/za-repaint", Corps.Repaint)

function Corps.Clear(ent)
	Corps.entities[ent] = nil
	for slot in pairs(ent.ZaParts or {}) do removePart(ent, slot) end
	ent.ZaParts, ent.ZaSheet, ent.ZaColors, ent.ZaSlot, ent.ZaFlexModel = nil, nil, nil, nil, nil
	ent.ZaOutfit, ent.ZaIsRolling, ent.AerisSkinColor, ent.ZaIsShut = nil, nil, nil, nil
	if not IsValid(ent) then return end

	ent:SetSubMaterial()
end

function Corps.CreatePreview(fiche, pos, ang)
	local ent = ClientsideModel(Aeris.ZA.Sheet.GetHeadModel(fiche), RENDERGROUP_OPAQUE)
	ent:SetPos(pos)
	ent:SetAngles(ang)
	ent:SetModelScale(fiche.taille)
	Corps.SetAnimation(ent, "za_idle")

	return ent
end

function Corps.UpdatePreview(ent, fiche)
	local model = Aeris.ZA.Sheet.GetHeadModel(fiche)
	if ent:GetModel() ~= model then
		local cycle, name = ent:GetCycle(), ent.ZaAnimation
		ent:SetModel(model)
		Corps.SetAnimation(ent, name)
		ent:SetCycle(cycle)
	end
	ent:SetModelScale(fiche.taille)
	Corps.Apply(ent, fiche)
end

function Corps.SetAnimation(ent, name)
	local sequence = ent:LookupSequence(name)
	if sequence < 0 then return end

	ent.ZaAnimation = name
	ent:ResetSequence(sequence)
	ent:SetCycle(0)
	ent:SetPlaybackRate(1)
	ent:SetPoseParameter("move_x", 1)
	ent:SetPoseParameter("move_y", 0)
end

local function getBlink(ent, now)
	if not ent.ZaBlink or now > ent.ZaBlink + BLINK_TIME then
		ent.ZaBlink = now + math.Rand(ent.ZaBlink and BLINK_MIN or 0, BLINK_MAX)
	end
	local progress = (now - ent.ZaBlink) / BLINK_TIME
	if progress < 0 then return 0 end

	return math.sin(math.Clamp(progress, 0, 1) * math.pi)
end

local CLOSED_EYES = {sourire = true, rire = true, triste = true}

function Corps.Animate(ent, now, delta)
	local flexes = getFlexes(ent)
	applyShape(ent, flexes, ent.ZaSheet)
	for _, slot in ipairs(SHAPED_SLOTS) do
		local part = ent.ZaParts[slot]
		if IsValid(part) then applyShape(part, getFlexes(part), ent.ZaSheet) end
	end
	local weights = ent.ZaExpressionWeights or {}
	ent.ZaExpressionWeights = weights
	local closed = 0
	for _, expression in ipairs(Aeris.ZA.EXPRESSIONS) do
		local key = expression.key
		local goal = ent.ZaExpression == key and 1 or 0
		weights[key] = math.Approach(weights[key] or 0, goal, delta * EXPRESSION_SPEED)
		if CLOSED_EYES[key] then closed = math.max(closed, weights[key]) end
		if key ~= "cligne" and flexes[key] then ent:SetFlexWeight(flexes[key], weights[key]) end
	end
	if flexes.cligne then
		ent:SetFlexWeight(flexes.cligne, math.max(weights.cligne, getBlink(ent, now) * (1 - closed)))
	end
	if closed > 0 and flexes.yeux_taille_plus then
		local size = math.max(ent.ZaSheet.formes.yeux_taille or 0, 0)
		ent:SetFlexWeight(flexes.yeux_taille_plus, size * (1 - closed))
	end
	local isShut = math.max(closed, weights.cligne) == 1
	if isShut == (ent.ZaIsShut == true) then return end

	ent.ZaIsShut = isShut
	applySheets(ent, ent.ZaSheet, ent.ZaSlot)
end

local hadFocus = true

local function repaintOnFocus()
	local hasFocus = system.HasFocus()
	if hasFocus and not hadFocus then Corps.Repaint() end
	hadFocus = hasFocus
end

local function isTooFar(ent, eye)
	return ent:IsPlayer() and (ent:IsDormant() or ent:GetPos():DistToSqr(eye) > SHAPE_DISTANCE_SQR)
end

hook.Add("Think", "aeris/charactercreator/za-faces", function()
	repaintOnFocus()
	local now, delta, eye = CurTime(), FrameTime(), EyePos()
	for ent in pairs(Corps.entities) do
		if not IsValid(ent) then
			for slot in pairs(ent.ZaParts or {}) do removePart(ent, slot) end
			Corps.entities[ent] = nil
		elseif not isTooFar(ent, eye) then
			Corps.Animate(ent, now, delta)
		end
	end
	for part, owner in pairs(Corps.owners) do
		if not IsValid(owner) then
			Corps.owners[part] = nil
			if IsValid(part) then part:Remove() end
		elseif IsValid(part) and part:GetParent() ~= owner then
			attachPart(owner, part)
		end
	end
end)

