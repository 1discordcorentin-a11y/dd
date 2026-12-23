-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/shared/languages.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local TABLE = SlownLS.ATM

TABLE.Languages = TABLE.Languages or {}

function TABLE:AddLanguage(strName,tbl)
    self.Languages = self.Languages or {}

    self.Languages[strName] = tbl
end

function TABLE:GetLanguage(strName, ...)
    local strCurrent = self:GetConfig("Language")

    if ( not self.Languages[strCurrent] ) then 
        strCurrent = "en"
    end

    local str = self.Languages[strCurrent][strName] or "nil"

    return string.format(str, ...)
end
