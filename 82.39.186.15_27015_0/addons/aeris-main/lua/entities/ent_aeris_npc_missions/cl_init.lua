-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_npc_missions/cl_init.lua
include("shared.lua")

DEFINE_BASECLASS("ent_aeris_npc_base")

local ICON_SIZE = 14
local ICON_HEIGHT = 88
local BOB_HEIGHT, BOB_SPEED = 2, 2
local MAT_ICON = Material(Aeris.Missions.Config.Blip, "smooth mips")

function ENT:Draw()
	BaseClass.Draw(self)
	if self:IsInDialogWithLocal() or not Aeris.Missions:NeedsRanger() then return end

	local iHeight = ICON_HEIGHT + math.sin(CurTime() * BOB_SPEED) * BOB_HEIGHT
	render.SetMaterial(MAT_ICON)
	render.DrawSprite(self:GetPos() + Vector(0, 0, iHeight), ICON_SIZE, ICON_SIZE, color_white)
end

