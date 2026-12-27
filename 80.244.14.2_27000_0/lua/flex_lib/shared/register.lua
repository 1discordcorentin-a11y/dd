-- oink.industries
-- lua source: lua/flex_lib/shared/register.lua
local TABLE = {}

function TABLE:Init(strAddon, strVersion, intScriptID)
    self.script_id = intScriptID
    self.version = strVersion
    self.addon = strAddon
    self.language = {}

    self:LoadModules()

    if ( not file.IsDir(strAddon, "DATA") ) then
        file.CreateDir(strAddon)
    end
end

function TABLE:LoadModules()
    local tblModules = {
        lang = include(FlexLib.path .. "shared/language.lua"),
        config = include(FlexLib.path .. "shared/config.lua")
    }

    for k,v in pairs(tblModules) do
        if ( v.Init ) then
            v:Init(self)
        end

        if ( v.name ) then
            self[v.name] = v
            continue 
        end

        table.Merge(self, v)
    end   
    
    if ( CLIENT ) then return end
    
    self:CheckVersion() 
end

function TABLE:CheckVersion()
    return FlexLib:CheckVersion(self)
end

function TABLE:ORM(strName)
    return FlexLib:ORM(strName, self)
end

function TABLE:SetLang(str)
    if ( not self.langInitialized ) then
        local strTimer = "FlexLib:Register:" .. self.addon

        timer.Create(strTimer, 5, 0, function()
            if ( self.langInitialized ) then
                timer.Destroy(strTimer)
                return
            end

            FlexLib:SetLanguage(self.script_id, str)
        end)
    else
        return FlexLib:SetLanguage(self.script_id, str)
    end
end

function TABLE:GetLang(str)
    local tblExplode = string.Explode(".", str)
    local tbl = self.language

    if ( not tbl[tblExplode[1]] ) then return str end

    for k,v in ipairs(tblExplode or {}) do
        tbl = tbl[v] or str
    end

    return tbl or str
end

function TABLE:NetStart(str, ...)
    return FlexLib:NetStart(self.addon .. ":" .. str, ...)
end

function TABLE:NetReceive(str, ...)
    return FlexLib:NetReceive(self.addon .. ":" .. str, ...)
end

function TABLE:Load()
    FlexLib:LoadAddon(self)
    
    return self
end

function FlexLib:Register(strAddon, strVersion, intScriptID)
    local tblAddon = table.Copy(TABLE)

    tblAddon:Init(strAddon, strVersion, intScriptID)

    self.Addons[intScriptID] = tblAddon

    return tblAddon
end
