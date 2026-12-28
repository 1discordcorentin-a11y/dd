-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_menottes/cl_init.lua
include("shared.lua")

local TAU = math.pi * 2
local RING_SEGMENTS = 24
local TUBE_SEGMENTS = 8
local HAND_ATTACHMENT = "anim_attachment_RH"
local HAND_BONE = "ValveBiped.Bip01_R_Hand"
local HAND_FALLBACK = Vector(4, -12, 32)
local HAND_DROP = Vector(0, 0, -2)

local LIGHT_DIRECTION = Vector(-0.5, 0.4, 0.75):GetNormalized()
local LIGHT_MIN, LIGHT_GAIN = 0.35, 2
local COLOR_METAL = Vector(176, 190, 210)
local COLOR_LOCK = Vector(92, 106, 130)

local RINGS = {
	{pos = Vector(0, 0, -2.8), yaw = 0, radius = 2.6, tube = 0.45, color = COLOR_METAL},
	{pos = Vector(0, 0, -5.9), yaw = 90, radius = 0.6, tube = 0.18, color = COLOR_LOCK},
	{pos = Vector(0, 0, -6.8), yaw = 0, radius = 0.6, tube = 0.18, color = COLOR_LOCK},
	{pos = Vector(0, 0, -7.7), yaw = 90, radius = 0.6, tube = 0.18, color = COLOR_LOCK},
	{pos = Vector(0, 0, -10.8), yaw = 35, radius = 2.6, tube = 0.45, color = COLOR_METAL},
}

local MAT_METAL = CreateMaterial("aeris_menottes_metal", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1,
})

local MAT_ROPE = Material("cable/cable2")
local ROPE_WIDTH = 1
local ROPE_TARGET_HEIGHT = 38

local mCuffs

local function getRingVertex(tRing, iRing, iTube)
	local flRing, flTube = iRing / RING_SEGMENTS * TAU, iTube / TUBE_SEGMENTS * TAU
	local vOut = Vector(0, math.cos(flRing), math.sin(flRing))
	local vNormal = vOut * math.cos(flTube) + Vector(math.sin(flTube), 0, 0)
	local vPos = vOut * tRing.radius + vNormal * tRing.tube
	local aTurn = Angle(0, tRing.yaw, 0)
	vNormal:Rotate(aTurn)
	vPos:Rotate(aTurn)

	local vColor = tRing.color * (0.7 + 0.3 * vNormal:Dot(LIGHT_DIRECTION))

	return {pos = vPos + tRing.pos, normal = vNormal, u = 0, v = 0, color = Color(vColor.x, vColor.y, vColor.z)}
end

local function addRing(tVertices, tRing)
	for iRing = 0, RING_SEGMENTS - 1 do
		for iTube = 0, TUBE_SEGMENTS - 1 do
			local tA, tB = getRingVertex(tRing, iRing, iTube), getRingVertex(tRing, iRing + 1, iTube)
			local tC, tD = getRingVertex(tRing, iRing + 1, iTube + 1), getRingVertex(tRing, iRing, iTube + 1)

			table.Add(tVertices, {tA, tB, tC, tA, tC, tD})
		end
	end
end

local function getCuffsMesh()
	if mCuffs then return mCuffs end

	local tVertices = {}
	for _, tRing in ipairs(RINGS) do
		addRing(tVertices, tRing)
	end

	mCuffs = Mesh(MAT_METAL)
	mCuffs:BuildFromTriangles(tVertices)

	return mCuffs
end

local function getHandPos(pOwner)
	local iAttachment = pOwner:LookupAttachment(HAND_ATTACHMENT)
	local tAttachment = iAttachment > 0 and pOwner:GetAttachment(iAttachment)
	if tAttachment then return tAttachment.Pos end

	local iBone = pOwner:LookupBone(HAND_BONE)
	local mBone = iBone and pOwner:GetBoneMatrix(iBone)
	if mBone then return mBone:GetTranslation() end

	return pOwner:LocalToWorld(HAND_FALLBACK)
end

local function getLight(vPos)
	local vLight = render.GetLightColor(vPos) * LIGHT_GAIN

	return Vector(
		math.Clamp(vLight.x, LIGHT_MIN, 1),
		math.Clamp(vLight.y, LIGHT_MIN, 1),
		math.Clamp(vLight.z, LIGHT_MIN, 1)
	)
end

function SWEP:DrawWorldModel()
	local pOwner = self:GetOwner()
	if not IsValid(pOwner) or pOwner:GetNoDraw() then return end

	local vPos = getHandPos(pOwner)
	local mWorld = Matrix()
	mWorld:SetTranslation(vPos + HAND_DROP)
	mWorld:SetAngles(Angle(0, pOwner:EyeAngles().y, 0))

	MAT_METAL:SetVector("$color", getLight(vPos))
	render.SetMaterial(MAT_METAL)
	cam.PushModelMatrix(mWorld)
		getCuffsMesh():Draw()
	cam.PopModelMatrix()

	local pDragged = pOwner:GetNWEntity("Aeris:Dragging")
	if not IsValid(pDragged) then return end

	render.SetMaterial(MAT_ROPE)
	render.DrawBeam(vPos, pDragged:GetPos() + Vector(0, 0, ROPE_TARGET_HEIGHT), ROPE_WIDTH, 0, 1, color_white)
end

local function getHints(pOwner)
	local sReload = (input.LookupBinding("+reload") or "R"):upper()

	return {
		{key = "Clic gauche", text = "Menotter"},
		{key = "Clic droit", text = "Libérer"},
		{key = sReload, text = IsValid(pOwner:GetNWEntity("Aeris:Dragging")) and "Lâcher" or "Traîner"},
	}
end

function SWEP:DrawHUD()
	Aeris.HUD.DrawKeyHints(getHints(self:GetOwner()))
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

