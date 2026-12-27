-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_voter/cl_init.lua
include("shared.lua")

local NEAR, FAR = 300, 800

function ENT:Draw()
    self:DrawModel()
end

-- Name plate above the head, same look as the player plates: name + what E does, gold line (coins).
function ENT:DrawTranslucent()
    local alpha = JailBreak.Fade3D and JailBreak.Fade3D(EyePos():Distance(self:GetPos()), NEAR, FAR) or 1
    if alpha <= 0 then return end
    local name = string.upper(JailBreak.Vote.Name)
    local hint = "E ou /vote : +" .. JailBreak.Vote.Reward .. " coins"
    local pos = self:GetPos() + Vector(0, 0, 84)
    cam.Start3D2D(pos, JailBreak.Billboard and JailBreak.Billboard() or Angle(0, EyeAngles().y - 90, 90), 0.06)
        surface.SetFont("JB.3D.Name")
        local nw, nh = surface.GetTextSize(name)
        surface.SetFont("JB.3D.Label")
        local hw, hh = surface.GetTextSize(hint)
        local w = math.max(nw, hw) + 44
        local h = nh + hh + 18
        local scrim = JailBreak:ThemeColor("hud-scrim")
        local accent = JailBreak:ThemeColor("warning")
        local muted = JailBreak:ThemeColor("ink-muted")
        draw.RoundedBox(2, -w / 2, -h, w, h, Color(scrim.r, scrim.g, scrim.b, scrim.a * alpha))
        surface.SetDrawColor(accent.r, accent.g, accent.b, 255 * alpha)
        surface.DrawRect(-w / 2, -h, w, 5)
        draw.SimpleText(name, "JB.3D.Name", 0, -h + 8, Color(232, 237, 242, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(hint, "JB.3D.Label", 0, -h + 6 + nh, Color(muted.r, muted.g, muted.b, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    cam.End3D2D()
end

