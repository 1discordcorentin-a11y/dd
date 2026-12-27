-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_pickup/cl_init.lua
include("shared.lua")

local SPIN = 45
local NEAR, FAR = 150, 400

function ENT:Draw()
    self:SetRenderAngles(Angle(0, (CurTime() * SPIN) % 360, 0))
    self:DrawModel()

    local alpha = JailBreak.Fade3D and JailBreak.Fade3D(EyePos():Distance(self:GetPos()), NEAR, FAR) or 1
    if alpha <= 0 then return end

    local info = self:KindInfo()
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 8)
    cam.Start3D2D(pos, JailBreak.Billboard and JailBreak.Billboard() or Angle(0, EyeAngles().y - 90, 90), 0.06)
        surface.SetFont("JB.3D.Label")
        local w, h = surface.GetTextSize(info.label)
        local scrim = JailBreak:ThemeColor("hud-scrim")
        local accent = JailBreak:ThemeColor(info.color)
        draw.RoundedBox(2, -w / 2 - 14, -h - 10, w + 28, h + 14, Color(scrim.r, scrim.g, scrim.b, scrim.a * alpha))
        surface.SetDrawColor(accent.r, accent.g, accent.b, 255 * alpha)
        surface.DrawRect(-w / 2 - 14, 0, w + 28, 4)
        draw.SimpleText(info.label, "JB.3D.Label", 0, -h / 2 - 3, Color(255, 255, 255, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

