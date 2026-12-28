-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_dropped_item/cl_init.lua
include("shared.lua")

local RNDX = Argon.RNDX

local RARITY_COLORS = {
    [1] = Color(255, 255, 255),
    [2] = Color(224, 255, 47),
    [3] = Color(0, 187, 255),
    [4] = Color(255, 105, 200),
    [5] = Color(250, 255, 107),
}

local LABEL_OFFSET = Vector(0, 0, 10)
local WORLD_LABEL_OFFSET = Vector(0, 0, 22)

function ENT:DrawIcon(pos, ang, tItem)
    cam.Start3D2D(pos, Angle(0, 0, 0), 0.3)
        Argon:StencilMask(function()
            RNDX.DrawCircle(0, 0, RY(85), color_white)
        end, function()
            RNDX.DrawCircle(0, 0, RY(100), color_white)
        end, true)
    cam.End3D2D()

    cam.Start3D2D(pos + Vector(0, 0, 25), Angle(0, ang.y - 90, 90), 0.3)
        surface.SetMaterial(Argon:Material(tItem.icon))
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(-RY(32), -RY(32), RY(64), RY(64))
    cam.End3D2D()
end

function ENT:Draw()
    local pos = self:GetPos()
    if not IsValid(LocalPlayer()) then return end
    if LocalPlayer():GetPos():DistToSqr(pos) > 1000000 then return end

    local ang = LocalPlayer():EyeAngles()

    local sClass = self:GetItemClassname()
    local iCount = self:GetItemCount() or 1

    local tItem = Aeris.Items and Aeris.Items[sClass]
    if sClass == self.MoneyClass then
        tItem = { icon = "aeris/coin.png", name = "Pokédollars", rarity = 5 }
    end
    if not tItem or not tItem.icon then return end

    if tItem.world then
        self:DrawModel()
    else
        self:DrawIcon(pos, ang, tItem)
    end

    local cName = RARITY_COLORS[tItem.rarity] or color_white

    local vLabel = pos + (tItem.world and WORLD_LABEL_OFFSET or LABEL_OFFSET)

    cam.Start3D2D(vLabel, Angle(0, ang.y - 90, 90), 0.2)
        draw.SimpleText(tItem.name, Aeris:Font(40, "Bold"), 0, RY(-10), cName, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("x" .. tostring(iCount), Aeris:Font(30), 0, RY(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

