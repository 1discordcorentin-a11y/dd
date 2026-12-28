-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_npc_rival/cl_init.lua
include("shared.lua")

DEFINE_BASECLASS("ent_aeris_npc_base")

local ICON_SIZE = 16
local ICON_HEIGHT = 88
local BOB_HEIGHT, BOB_SPEED = 2, 2
local IDLE_SEQUENCE = "pose_standing_01"
local MAT_ICON = Material(Aeris.Rivals.Config.Icon, "smooth mips")

function ENT:Initialize()
	BaseClass.Initialize(self)
	self:MakeIdleSequence()
end

function ENT:MakeIdleSequence()
	self:ResetSequence(IDLE_SEQUENCE)
end

function ENT:Draw()
	if LocalPlayer():InPVP() then return self:DrawModel() end

	BaseClass.Draw(self)
	if self:IsInDialogWithLocal() then return end

	local iHeight = ICON_HEIGHT + math.sin(CurTime() * BOB_SPEED) * BOB_HEIGHT
	render.SetMaterial(MAT_ICON)
	render.DrawSprite(self:GetPos() + Vector(0, 0, iHeight), ICON_SIZE, ICON_SIZE, color_white)
end

