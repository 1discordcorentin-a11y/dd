-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_healer_machine/cl_init.lua
include("shared.lua")

local HIDDEN = "engine/occlusionproxy"
local GLOW_INDEX = 1
local GLOW_NAME = "aeris_healer_glow"
local GLOW_TEXTURE = "models/aeris/import/pokemon_center_healing_machine_t1_b_pokemon_center_mat_machine_emi"
local MATERIAL_COUNT = 8
local DRAWER_INDEXES = {[6] = true, [7] = true}
local BODY_CLIP = 15
local DRAWER_CLIP = 8.85

local matGlow = CreateMaterial(GLOW_NAME, "UnlitGeneric", {
	["$basetexture"] = GLOW_TEXTURE,
	["$model"] = "1",
})

function ENT:CreateDrawer()
	local eDrawer = ClientsideModel(self:GetModel(), RENDERGROUP_OPAQUE)
	if not IsValid(eDrawer) then return end

	eDrawer:SetNoDraw(true)
	for iIndex = 0, MATERIAL_COUNT - 1 do
		if not DRAWER_INDEXES[iIndex] then eDrawer:SetSubMaterial(iIndex, HIDDEN) end
	end
	eDrawer:SetSubMaterial(GLOW_INDEX, "!" .. GLOW_NAME)

	return eDrawer
end

function ENT:SetHealing(bHealing)
	if self.bHealing == bHealing then return end

	self.bHealing = bHealing
	self.flDrawer = 0
	self.flGlow = 0

	for iIndex in pairs(DRAWER_INDEXES) do
		self:SetSubMaterial(iIndex, bHealing and HIDDEN or nil)
	end
	self:SetSubMaterial(GLOW_INDEX, bHealing and "!" .. GLOW_NAME or nil)

	if bHealing then
		self.eDrawer = self:CreateDrawer()
	else
		SafeRemoveEntity(self.eDrawer)
	end
end

function ENT:GetSlotPos(iSlot)
	local tConfig = Aeris.Healer.Config
	local vecSlot = tConfig.Slots[iSlot] - Vector(tConfig.DrawerTravel * (self.flDrawer or 0), 0, 0)

	return self:LocalToWorld(vecSlot)
end

local function DrawClipped(eModel, vecNormal, flDistance)
	local bClipping = render.EnableClipping(true)
	render.PushCustomClipPlane(vecNormal, flDistance)
	eModel:DrawModel()
	render.PopCustomClipPlane()
	render.EnableClipping(bClipping)
end

function ENT:Draw()
	if not self.bHealing then
		self:DrawModel()
		return
	end

	local flLight = 0.55 + self.flGlow * 1.6
	matGlow:SetVector("$color2", Vector(flLight, flLight, flLight))

	local vecForward = self:GetForward()
	if IsValid(self.eDrawer) then
		local vecDrawer = self:LocalToWorld(Vector(-Aeris.Healer.Config.DrawerTravel * self.flDrawer, 0, 0))
		self.eDrawer:SetPos(vecDrawer)
		self.eDrawer:SetAngles(self:GetAngles())
		DrawClipped(self.eDrawer, vecForward, vecForward:Dot(vecDrawer) + DRAWER_CLIP)
	end

	DrawClipped(self, -vecForward, -vecForward:Dot(self:GetPos()) - BODY_CLIP)
end

function ENT:OnRemove()
	SafeRemoveEntity(self.eDrawer)
end

