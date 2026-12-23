-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/shared/util.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local TABLE = SlownLS.ATM

function TABLE:GetConfig(strName)
    return self.Config[strName]
end

function TABLE:GetColor(strName)
    return self.Config.Colors[strName] or color_white
end
