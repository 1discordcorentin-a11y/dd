-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/vgui/cop_gui.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang

local UBS = UBS || {}

--| Destroy GUI

function UBS:DestroyCopGUI()
    if IsValid(UBS_GLOBAL.CopGUI) then
        UBS_GLOBAL.CopGUI:Remove()
    end

    UBS_GLOBAL.CopGUI = nil
end

--| Create GUI

function UBS:CreateCopGUI()
    if (UBS_GLOBAL.CopGUI || IsValid(UBS_GLOBAL.CopGUI)) then return end

    if !CONFIG.SafeBoxes then return end

    surface.PlaySound("ultimate_brinks_system/ubs_robberymusic.mp3")

    UBS_GLOBAL:InitFonts()

    surface.SetFont("UBS.Big")
    local text = string.upper(LANG["copRobberyNotif"])
    local tW, tH = surface.GetTextSize(text)

    local CopGUI = vgui.Create("DPanel")
    CopGUI:SetSize((tW+tH)+(ScrH()*.04), tH+(ScrH()*.02))
    CopGUI:SetPos((ScrW()*.5)-(CopGUI:GetWide()*.5), -CopGUI:GetTall())
    CopGUI:MoveTo((ScrW()*.5)-(CopGUI:GetWide()*.5), (ScrH()*.16)-(CopGUI:GetTall()*.5), .5, 0, .5)

    function CopGUI:Paint(w, h)
        surface.SetDrawColor(CONFIG.Colors[4])
        surface.DrawRect(0, 0, w, h)
        surface.DrawOutlinedRect(0, 0, w, h)

        surface.SetDrawColor(CONFIG.Colors[2])
        surface.DrawRect(0, 0, h, h)

        draw.SimpleText(text, "UBS.Big", (w*.5) + (h*.5), (h*.5), CONFIG.Colors[1], 1, 1)        
    end

    function CopGUI:OnRemove()
        UBS_GLOBAL.CopGUI = nil
    end

    UBS_GLOBAL.CopGUI = CopGUI

    local DMdl = vgui.Create("DModelPanel", CopGUI)
    DMdl:SetSize(CopGUI:GetTall(), CopGUI:GetTall())
    DMdl:SetModel("models/sterling/ubs_moneyband.mdl")
    DMdl:SetCursor("none")
    DMdl:SetAmbientLight(CONFIG.Colors[6])

    DMdl.Entity:SetPos(Vector(0, 0, 1))
    DMdl.Entity:SetAngles(Angle(0, 90, 20))

    local minB, maxB = DMdl.Entity:GetRenderBounds()
    DMdl:SetLookAt((maxB+minB)*.5)    
    DMdl:SetCamPos(minB:Distance(maxB) * Vector(.5, .5, .5))

    function DMdl:LayoutEntity() end

    timer.Simple(20, function()
        UBS:DestroyCopGUI()
    end)
end

--| _G

function UBS_GLOBAL:Cop_GUI(bCreate)
    if bCreate then
        return UBS:CreateCopGUI()
    end
    
    return UBS:DestroyCopGUI()
end
