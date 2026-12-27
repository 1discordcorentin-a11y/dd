-- oink.industries
-- lua source: lua/flex_lib/shared/version.lua
function FlexLib:CheckVersion(tblAddon)
    local intScriptID = tblAddon.script_id
    local strVersion = tblAddon.version
    local strAddon = tblAddon.addon

    local strMsg = "Obsolete version, it is advisable to update it to avoid any problems / security failures."
    local strTimer = "FlexLib:Version:Check:" .. intScriptID

    if ( strVersion == "{{ script_version_name }}" ) then return end

    http.Fetch(FlexLib.Urls.version:format(intScriptID), function(body)
        if ( string.StartWith(body, "<!DOCTYPE html>") ) then return end
        
        if ( body == nil ) then return end
        
        timer.Destroy(strTimer)

        if ( string.Trim(body) ~= string.Trim(strVersion) ) then
            FlexLib:Print("Error", strMsg, strAddon)

            timer.Create(strTimer, 3 * 60, 0, function()
                FlexLib:Print("Error", strMsg, strAddon)
            end)
        end
    end, function(err)
        FlexLib:Print("Error", err, strAddon)
    end)
end
