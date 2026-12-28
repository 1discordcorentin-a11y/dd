-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_chest/cl_init.lua
include("shared.lua")

local MATERIAL_GLOW = Material("sprites/light_glow02_add")
local GLOW_OFFSET = Vector(0, 0, 18)
local GLOW_SIZE = 130
local GLOW_PULSE = 0.15
local GLOW_DISTANCE_SQR = 2500 ^ 2
local COLOR_OUTLINE = Color(11, 20, 40, 220)
local OUTLINE_SIZE = 3
local NAME_OFFSET = -46

function ENT:Initialize()
    self:SetAutomaticFrameAdvance(true)
end

function ENT:Think()
    self:FrameAdvance()
    self:SetNextClientThink(CurTime())
    return true
end

function ENT:DrawGlow(iAlpha, cRarity)
    if EyePos():DistToSqr(self:GetPos()) > GLOW_DISTANCE_SQR then return end

    local flSize = GLOW_SIZE * (1 + GLOW_PULSE * math.sin(CurTime() * 2))
    render.SetMaterial(MATERIAL_GLOW)
    render.DrawSprite(self:GetPos() + GLOW_OFFSET, flSize, flSize, ColorAlpha(cRarity, iAlpha))
end

function ENT:Draw()
    self:DrawModel()
    if self:GetColor().a < 255 then return end

    local tRarity = Aeris.Chest.Config.Rarities[self:GetRarity()]
    local tStyle = Aeris.Inventory.Draw.GetRarity(tRarity.style)
    if tRarity.glow then
        self:DrawGlow(tRarity.glow, tStyle.color)
    end

    if LocalPlayer():GetPos():Distance(self:GetPos()) >= 200 then return end

    local sKey = (input.LookupBinding("+use") or "e"):upper()
    local pos = self:GetPos() + Vector(0, 0, 55)
    local ang = LocalPlayer():EyeAngles()

    cam.Start3D2D(pos, Angle(0, ang.y - 90, 90), 0.2)
        draw.SimpleTextOutlined(tRarity.name, Aeris:Font(52, "Bold"), 0, NAME_OFFSET, tStyle.color, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER, OUTLINE_SIZE, COLOR_OUTLINE)
        draw.SimpleText(sKey .. " pour ouvrir", Aeris:Font(40, "Bold"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

