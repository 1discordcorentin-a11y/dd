-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/overheadme/client/cl_hooks.lua
net.Receive("Aeris.OverheadMe:Message", function()
    local pPlayer = net.ReadEntity()
    local sText = net.ReadString()
    pPlayer.OverheadMe = "*"..sText.."*"
    pPlayer.OverheadMeTime = CurTime() + 5
end)

hook.Add("PostPlayerDraw", "Aeris.OverheadMe:DrawMessage", function(pPlayer)
    if not IsValid(pPlayer) then return end
    if not pPlayer.OverheadMe then return end
    if pPlayer.OverheadMeTime and CurTime() > pPlayer.OverheadMeTime then
        pPlayer.OverheadMe = nil
        pPlayer.OverheadMeTime = nil
        return
    end

    local vPos = pPlayer:GetPos() + Vector(0, 0, pPlayer:OBBMaxs().z + 10)
    local vAngles = LocalPlayer():GetAngles()

    cam.Start3D2D(vPos, Angle(0, vAngles.y-90, 90), 0.1)
        draw.SimpleTextOutlined(pPlayer.OverheadMe, Aeris:Font(70, "SemiBold", 3), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined(pPlayer.OverheadMe, Aeris:Font(70, "SemiBold"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Aeris:Color(0,0,0,100))
    cam.End3D2D()
end)
