-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/vgui/transfer_success.lua
local COLORS = UBS_GLOBAL.Cfg.Colors
local UBS = UBS || {}

--| Destroy GUI

function UBS:DestroySuccessGUI()
    if IsValid(UBS.SuccessGUI) then
        UBS.SuccessGUI:AlphaTo(0, .5, 0, function()
            if IsValid(UBS.SuccessGUI) then
                UBS.SuccessGUI:Remove()
                UBS.SuccessGUI = nil
            end
        end)
    end
end

--| Create GUI

function UBS:CreateSuccessGUI(int)
    if (UBS.SuccessGUI || IsValid(UBS.SuccessGUI)) then return end
    if (!int || !isnumber(int)) then return end

    local textA = UBS_GLOBAL.Lang["missionSuccess"]
    local textB = "+"..DarkRP.formatMoney(int)

    surface.PlaySound("ultimate_brinks_system/ubs_success.mp3")

    UBS_GLOBAL:InitFonts()

    surface.SetFont("UBS.Big")
    local text = string.upper(UBS_GLOBAL.Lang["missionSuccess"])
    local tW, tH = surface.GetTextSize(text)

    UBS.SuccessGUI = vgui.Create("DPanel")
    UBS.SuccessGUI:SetSize(ScrW(), ScrH())
    UBS.SuccessGUI:SetAlpha(0)
    UBS.SuccessGUI:AlphaTo(255, .5, 0)

    function UBS.SuccessGUI:Paint(w, h)
        draw.SimpleText(textA, "UBS.Subtitle", (w*.5), (h*.5), COLORS[1], 1, 4)
        draw.SimpleText(textB, "UBS.Subtitle", (w*.5), (h*.5), COLORS[7], 1, 3)
    end

    function UBS.SuccessGUI:OnRemove()
        UBS.SuccessGUI = nil
    end

    timer.Simple(5, function()
        UBS:DestroySuccessGUI()
    end)
end

--| _G

function UBS_GLOBAL:TransferSuccess(int)
    return UBS:CreateSuccessGUI(int)
end
