-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/bar.lua
durak = durak or {}

durak.BarH = 60

function durak.Bar()
    local w, h = ScrW(), durak.BarH
    return 0, ScrH() - h, w, h
end

hook.Add("HUDPaint", "durak_bar", function()
    if not IsValid(durak.MyTable()) then return end

    local x, y, w, h = durak.Bar()
    surface.SetDrawColor(0, 0, 0, 140)
    surface.DrawRect(x, y, w, h)
end)

