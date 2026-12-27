-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_armorer/cl_init.lua
include("shared.lua")

local colBg = Color(11, 20, 35, 220)
local colGold = Color(222, 197, 139)
local colText = Color(241, 240, 234)
local colMuted = Color(179, 181, 182)
local OFFSET_Z = 82
local MAX_DIST_SQR = 360 * 360
local drawAng = Angle(0, 0, 90)
local drawPos = Vector(0, 0, 0)

function ENT:Draw()
    self:DrawModel()

    local viewer = LocalPlayer()

    if not IsValid(viewer) then return end

    local pos = self:GetPos()

    if viewer:GetPos():DistToSqr(pos) > MAX_DIST_SQR then return end

    drawAng.y = EyeAngles().y - 90
    drawPos:Set(pos)
    drawPos.z = pos.z + OFFSET_Z

    local label = self:GetArmorerLabel()

    if label == "" then label = "ARMURERIE RÉGIMENTAIRE" end

    local fontTitle = Paradox.UI and Paradox.UI.GetFont("label14") or "DermaDefaultBold"
    local fontSub = Paradox.UI and Paradox.UI.GetFont("meta12") or "DermaDefault"

    cam.Start3D2D(drawPos, drawAng, 0.09)
        surface.SetDrawColor(colBg)
        surface.DrawRect(-145, -56, 290, 56)
        surface.SetDrawColor(colGold)
        surface.DrawRect(-145, -56, 290, 3)
        draw.SimpleText(label, fontTitle, 0, -40, colText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(
            "[E] Ouvrir l'armurerie & accessoires",
            fontSub,
            0,
            -16,
            colMuted,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )
    cam.End3D2D()
end

