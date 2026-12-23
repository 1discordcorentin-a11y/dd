-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/net.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang

local VectorToHUD = {
    [1] = {
        Str = LANG["armoredVan"], Mat = Material("materials/ultimate_brinks_system/van_64p.png"), Hook = "UBS_VanToScreen"
    },
    [2] = {
        Str = string.upper(LANG["manager"]), Mat = Material("materials/ultimate_brinks_system/manager_64p.png"), Hook = "UBS_ManagerToScreen"
    },
    [3] = {
        Str = string.upper(LANG["safebox"]), Mat = Material("materials/ultimate_brinks_system/safebox_64p.png"), Hook = "UBS_SafeboxToScreen"
    }
}

local UBS = {
    ["data_to_config"] = function()
        local aCfg = net.ReadTable()
        if aCfg && istable(aCfg) then CONFIG.SafeBoxes = aCfg end
    end,

    ["vector_to_hud"] = function()
        local vPos = net.ReadVector()
        local iIndex = net.ReadInt(3)

        if (!isvector(vPos) || !isnumber(iIndex)) then return end

        if (iIndex==1) then
            UBS_GLOBAL.PlayerVanSpawned = true
        elseif (iIndex==2) then
            local str = net.ReadString()
            VectorToHUD[2].Str = string.upper(str)
        end

        if (vPos && isvector(vPos) && VectorToHUD[iIndex]) then
            UBS_GLOBAL:VectorToHUD(vPos, VectorToHUD[iIndex].Str, VectorToHUD[iIndex].Mat, VectorToHUD[iIndex].Hook)
        end
    end,

    ["store_vehicle"] = function()
        UBS_GLOBAL.PlayerVanSpawned = nil
        hook.Remove("HUDPaint", "UBS_VanToScreen")
    end,

    ["start_mission"] = function()
        local iKey = net.ReadInt(8)
        if (iKey && isnumber(iKey)) then UBS_GLOBAL:MissionStart(iKey) end
    end,

    ["stop_mission"] = function() UBS_GLOBAL:MissionStop() end,

    ["mission_success"] = function()
        local iMission = net.ReadInt(28)
        UBS_GLOBAL:TransferSuccess(iMission)
    end,

    ["van_robbery"] = function()
        local iState = net.ReadInt(3)
        UBS_GLOBAL:StartProgression(iState, CONFIG.RaidDelay)
    end,

    ["safe_robbery"] = function()
        local iState = net.ReadInt(3)
        UBS_GLOBAL:StartProgression(iState, CONFIG.SafeRaidDelay)
    end,

    ["briefcase_return"] = function()
        local iState = net.ReadInt(3)
        UBS_GLOBAL:StartProgression(iState, CONFIG.CopsReturnDelay)
    end,

    ["set_briefcase_cash"] = function()
        local eCase = net.ReadEntity()
        local iMoney = net.ReadInt(28)

        if IsValid(eCase) && (eCase:GetClass()=="ubs_briefcase") then eCase:SetStoredCash(iMoney) end
    end,

    ["set_safebox_cash"] = function()
        local eBox = net.ReadEntity()
        local aCases = net.ReadTable()

        if IsValid(eBox) && (eBox:GetClass()=="ubs_safebox") then eBox:SetStoredCash(aCases) end
    end,

    ["set_manager_name"] = function()
        local eManager = net.ReadEntity()
        local sName = net.ReadString()

        if IsValid(eManager) && (eManager:GetClass()=="ubs_manager_npc") then eManager.Text = sName end
    end,

    ["cops_robbery_notif"] = function() UBS_GLOBAL:Cop_GUI(true) end,
}

net.Receive("CashLogisticsSystem", function()
    local str = net.ReadString()
    if UBS[str] then UBS[str]() end
end)
