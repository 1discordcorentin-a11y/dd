-- oink.industries
-- lua source: addons/argon-lib/lua/argon_lib/shared/settings.lua
Argon.Settings = Argon.Settings or {}
Argon.Settings.Modules = Argon.Settings.Modules or {}
Argon.Settings.Data = Argon.Settings.Data or {}

function Argon:RegisterModuleSettings(moduleName, settings)
    if not moduleName or not settings then
        error("RegisterModuleSettings: moduleName and settings are required!")
        return false
    end
    
    self.Settings.Modules[moduleName] = settings
    self.Settings.Data[moduleName] = self.Settings.Data[moduleName] or {}
    
    for _, setting in ipairs(settings) do
        if self.Settings.Data[moduleName][setting.id] == nil then
            self.Settings.Data[moduleName][setting.id] = setting.defaultValue
        end
    end
    
    return true
end

function Argon:GetModuleSettings(moduleName)
    return self.Settings.Modules[moduleName] or {}
end

function Argon:GetSetting(moduleName, settingID)
    if not self.Settings.Data[moduleName] then
        return nil
    end
    return self.Settings.Data[moduleName][settingID]
end

function Argon:SetSetting(moduleName, settingID, value)
    if not self.Settings.Data[moduleName] then
        self.Settings.Data[moduleName] = {}
    end
    self.Settings.Data[moduleName][settingID] = value
    hook.Run("Argon:Settings:Changed", moduleName, settingID, value)
end

function Argon:GetPrimaryColor()
    return self:GetSetting("Main", "primary_color") or Color(0, 200, 255, 255)
end

function Argon:IsModuleEnabled(moduleName)
    return self:GetSetting(moduleName, "enabled") ~= false
end

if CLIENT then
    local SETTINGS_FILE = "argon_lib/settings.json"
    
    function Argon:LoadSettings()
        if not file.Exists("argon_lib", "DATA") then
            file.CreateDir("argon_lib")
        end
        
        if file.Exists(SETTINGS_FILE, "DATA") then
            local jsonData = file.Read(SETTINGS_FILE, "DATA")
            if jsonData then
                local decoded = util.JSONToTable(jsonData)
                if decoded then
                    self.Settings.Data = decoded
                    return true
                end
            end
        end
        return false
    end
    
    function Argon:SaveSettings()
        if not file.Exists("argon_lib", "DATA") then
            file.CreateDir("argon_lib")
        end
        
        local jsonData = util.TableToJSON(self.Settings.Data)
        file.Write(SETTINGS_FILE, jsonData)
    end
    
    hook.Add("Initialize", "Argon:Settings:LoadOnStartup", function()
        Argon:LoadSettings()
    end)
    
    hook.Add("Argon:Settings:Changed", "Argon:Settings:AutoSave", function(moduleName, settingID, value)
        Argon:SaveSettings()
    end)
end

