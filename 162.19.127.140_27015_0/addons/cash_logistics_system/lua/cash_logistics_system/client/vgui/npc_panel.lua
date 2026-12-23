-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/vgui/npc_panel.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang

local UBS = {}
UBS.MaxKey = table.Count(CONFIG["Mission"])
UBS.SelectedMission = 0

UBS.NPCGUI_buttons = {
    [1] = {
        text = (UBS_GLOBAL.PlayerVanSpawned && LANG["storeVan"]) || LANG["retrieveVan"], 
        icon = Material("materials/ultimate_brinks_system/van_64p.png"),
        y = .62,
        func = function(b)
            net.Start("CashLogisticsSystem")
                net.WriteString("retrieve_van")
            net.SendToServer()

            timer.Simple(.1, function()
                if UBS_GLOBAL.PlayerVanSpawned then
                    b:SetText(LANG["storeVan"])
                else
                    b:SetText(LANG["retrieveVan"])
                end
            end)
        end
    },
    [2] = {
        text = LANG["acceptMission"],
        icon = Material("materials/ultimate_brinks_system/accept_64p.png"),
        y = .79,
        func = function(b)
            net.Start("CashLogisticsSystem")
                net.WriteString("request_mission")
                net.WriteInt(UBS.SelectedMission, 8)                
            net.SendToServer()

            if (!b || !IsValid(b)) then return end
            
            timer.Simple(.1, function()
                if UBS_GLOBAL.ClientInMission then
                    b:SetText(LANG["cancelMission"])
                    b:SetButtonIcon(Material("materials/ultimate_brinks_system/cancel_64p.png"))
                else
                    b:SetText(LANG["acceptMission"])
                    b:SetButtonIcon(UBS.NPCGUI_buttons[2]["icon"])
                end
            end)
        end
    },
}

-- Rebuild mission

function UBS:RebuildMission(panel, key)
    if (!panel || !IsValid(panel)) then return end
    if (!key || !isnumber(key)) then return end
    if !CONFIG["Mission"][key] then return end

    if !IsValid(panel.Mission) then
        panel.Mission = vgui.Create("UBS_Mission", panel)
        panel.Mission:SetSize((panel:GetWide()*.9), (panel:GetTall()*.31))
        panel.Mission:SetPos((panel:GetWide()*.5) - (panel.Mission:GetWide()*.5), (panel:GetTall()*.15))
    end

    panel.Mission:MissionName(CONFIG["Mission"][key].name)
    panel.Mission:MissionTransfer(CONFIG["Mission"][key].transfer)
    panel.Mission:MissionDelay(CONFIG["Mission"][key].time)
    panel.Mission:MissionDistance(LocalPlayer():GetPos():Distance(CONFIG["Mission"][key].pos))
end

-- Switch mission

function UBS:SwitchMission(panel, nextBool)
    if (!panel || !IsValid(panel)) then return end

    UBS.SelectedMission = (UBS.SelectedMission || 0)

    if nextBool then
        if (UBS.SelectedMission+1) > UBS.MaxKey then
            UBS.SelectedMission = 1
        else
            UBS.SelectedMission = (UBS.SelectedMission+1)
        end
    else
        if (UBS.SelectedMission-1) < 1 then
            UBS.SelectedMission = UBS.MaxKey
        else
            UBS.SelectedMission = (UBS.SelectedMission-1)
        end 
    end
    
    UBS:RebuildMission(panel, UBS.SelectedMission)
end

function UBS:NPC_CreateGUI(ent)
    if (!ent || !IsValid(ent)) then return end
    if IsValid(ent.GUI) then return end

    if !CONFIG.Mission then return end
    if table.IsEmpty(CONFIG.Mission) then return end

    ent.GUI = vgui.Create("DPanel")
    ent.GUI:SetSize(456, 412)
    ent.GUI:SetPaintedManually(true)
    
    local barW = (ent.GUI:GetWide()/UBS.MaxKey)
    local barX = (-barW)

    function ent.GUI:Paint(w, h)
        barX = Lerp(RealFrameTime()*10, barX, (barW * (UBS.SelectedMission)) - barW)

        surface.SetDrawColor(CONFIG.Colors[4])
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(CONFIG.Colors[2])
        surface.DrawRect(0, 0, w, (h*.12))

        surface.SetDrawColor(CONFIG.Colors[3])
        surface.DrawRect(barX, (h*.12)-2 , barW, 2)

        draw.SimpleText(LANG["npcGuiTitle"], "UBS.32", (h*.05), (h*.06), CONFIG.Colors[1], 0, 1)
        draw.SimpleText("["..UBS.SelectedMission.."/"..UBS.MaxKey.."]", "UBS.18", w-(h*.05), (h*.06), CONFIG.Colors[3], 2, 1)
    end

    UBS:SwitchMission(ent.GUI, true)

    for i = 1, 2 do
        local bSelect = vgui.Create("UBS_Button", ent.GUI)
        bSelect:SetSize((ent.GUI:GetWide()*.25), (ent.GUI:GetTall()*.1))
        bSelect:SetPos((ent.GUI:GetWide()*.475) - bSelect:GetWide(), (ent.GUI:GetTall()*.49))
        bSelect:SetText("")
        bSelect:SetFont("UBS.32")
        bSelect:SetHoverAlpha(0)
        bSelect.BgColor = CONFIG.Colors[2]
        bSelect:SetButtonIcon(Material("materials/ultimate_brinks_system/rightArrow_64p.png"))
        bSelect:SetLerp(true)
        bSelect.BgColor = ColorAlpha(CONFIG.Colors[2], 200)

        if (i == 2) then
            bSelect:SetPos((ent.GUI:GetWide()*.525), (ent.GUI:GetTall()*.49))
            bSelect:SetText("")
        else
            bSelect:SetInvertedIcon(true)
        end

        function bSelect:DoClick()
            self:ClickAnim()

            if (i==1) then
                return UBS:SwitchMission(ent.GUI, false)
            end

            return UBS:SwitchMission(ent.GUI, true)
        end
    end

    for k, v in pairs(UBS.NPCGUI_buttons) do
        local b = vgui.Create("UBS_Button", ent.GUI)
        b:SetSize((ent.GUI:GetWide()*.9), (ent.GUI:GetTall()*.15))
        b:SetPos((ent.GUI:GetWide()*.5) - (b:GetWide()*.5), (ent.GUI:GetTall()*v["y"]))
        b:SetText(v["text"])

        if v["icon"] then b:SetButtonIcon(v["icon"]) end

        if (k==2) && UBS_GLOBAL.ClientInMission then
            b:SetText(LANG["cancelMission"])
        end

        function b:DoClick()
            self:ClickAnim()

            v.func(self)
        end
    end
end

function UBS_GLOBAL:NPC_GUI(ent) return UBS:NPC_CreateGUI(ent) end
