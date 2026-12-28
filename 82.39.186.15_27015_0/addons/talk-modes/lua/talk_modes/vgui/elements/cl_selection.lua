-- oink.industries
-- lua source: addons/talk-modes/lua/talk_modes/vgui/elements/cl_selection.lua
local circles = include("talk_modes/vgui/libs/cl_circles.lua")
local THEME = TalkModes.Client.ActiveTheme

local PANEL = {}
AccessorFunc(PANEL, "mode_mat", "Material")
AccessorFunc(PANEL, "mode", "Mode")
local tblTalkModes = {
    [1] = {
        strMode = "Whisper",
        matImage = Material("aeris/hud/volume1.png"),
        matImageActive = Material("aeris/hud/volume1.png"),
    },
    [2] = {
        strMode = "Talk",
        matImage = Material("aeris/hud/volume2.png"),
        matImageActive = Material("aeris/hud/volume2.png"),
    },  
    [3] = {
        strMode = "Yell",
        matImage = Material("aeris/hud/volume3.png"),
        matImageActive = Material("aeris/hud/volume3.png"),
    }
}

function PANEL:Init()
    self:SetSize(RY(32), RY(32))
    self:Dock(LEFT)
    self:DockMargin(RY(6), RY(6), 0, RY(6))
end

local disabledColor = Color(255, 255, 255, 100)
local enabledColor = Color(255, 255, 255, 255)

function PANEL:Paint(intW, intH)
    surface.SetDrawColor(LocalPlayer():GetTalkMode() == self:GetMode() and enabledColor or disabledColor)
    surface.SetMaterial(self:GetMaterial())
    surface.DrawTexturedRect(0, 0, intW, intH)
end
vgui.Register("TalkModes.SpeakMode", PANEL, "EditablePanel")

local PANEL = {}
function PANEL:Init()
    self:SetSize(3 * RY(32) + 4 * RY(6), RY(32) + RY(12))
    --for _, val in ipairs(tblTalkModes) do
    --    self.pMode = self:Add("TalkModes.SpeakMode")
    --    self.pMode:SetMaterial(val.matImage)
    --    self.pMode:SetMode(val.strMode)
    --end
end

-- function PANEL:Paint(intW, intH) 
    -- draw.RoundedBox(8, 0, 0, intW, intH, THEME["Background"])
-- end

vgui.Register("TalkModes.PlayerMenu", PANEL, "EditablePanel")

