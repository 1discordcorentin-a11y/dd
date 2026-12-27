-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_gps.lua
local PANEL = {}
local direction = Material("akulla/aradio/direction.png", "smooth")
local grid = Material("akulla/aradio/grid.png", "noclamp")
local blue = aradio.Colors.Blue
local white = aradio.Colors.Text

// Keep the zoom value, even if he close the panel
local scale = aradio.Config.GPSZoom or 0.145

function PANEL:Init()
    self:ToggleBack(true)
end

local clrBg = aradio.Colors.Bg
local gpsLine = Color(255, 255, 255, 10)
function PANEL:Paint(w, h)
    surface.SetDrawColor(clrBg)
    surface.DrawRect(0, 0, w, h)

    local lp = LocalPlayer()

    // why? idk but don't make errors
    if !lp.aradioChannelID then return end

    surface.SetDrawColor(gpsLine)

    surface.SetMaterial(grid)
    surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, w/(100*scale), h/(100*scale))

    surface.SetDrawColor(color_white)

    surface.SetMaterial(direction)
    surface.DrawTexturedRectRotated(w/2, h/2, 30, 30, lp:GetAngles().y + 180)

    for k, v in ipairs(aradio.Channels[lp.aradioChannelID].members) do
        if v == lp or !IsValid(v) or v:IsDormant() then continue end

        local x, y = (lp:GetPos() - v:GetPos()):Unpack()
        y = -y

        surface.SetFont("aradio_SVG_15")

        surface.SetTextColor(v:IsSpeaking() and blue or white)
        surface.SetTextPos(w/2 + x*scale - 7, h/2 + y*scale - 7)
        surface.DrawText("d")

        if v.aradio_lastgunshot and v.aradio_lastgunshot + 1 > CurTime() then
            surface.SetTextColor(255, 0, 0, (v.aradio_lastgunshot - CurTime())*255)
            surface.SetTextPos(w/2 + x*scale - 7, h/2 + y*scale - 7)
            surface.DrawText("d")
        end
    end
end

vgui.Register("aradioGPS", PANEL, "aradioSkeleton")
