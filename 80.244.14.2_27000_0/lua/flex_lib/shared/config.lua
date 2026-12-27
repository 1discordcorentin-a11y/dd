-- oink.industries
-- lua source: lua/flex_lib/shared/config.lua
local TABLE = {}

TABLE.Config = {}

function TABLE:SetConfig(tblConfig)
    self.Config = self.Config or {}
    
    table.Merge(self.Config, tblConfig)
end

function TABLE:GetConfig(...)
    local config = self.Config

    for k,v in ipairs({...}) do
        config = config[v] or nil
    end

    return config
end

return TABLE
