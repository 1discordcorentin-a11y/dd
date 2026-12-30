-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/camera.lua
hook.Add("CalcView", "durak_view", function(ply, pos, angles, fov)
    local tbl = ply:GetNWEntity("DurakTable", NULL)
    if not IsValid(tbl) then return end

    local seatAng = ply:GetNWAngle("DurakAngle", tbl:GetAngles())

    local view = {}
    view.origin = tbl:GetPos() + Vector(0, 0, 75)
    view.angles = Angle(90, seatAng.y, 0)
    view.fov = fov
    view.drawviewer = true

    return view
end)

