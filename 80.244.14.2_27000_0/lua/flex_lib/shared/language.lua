-- oink.industries
-- lua source: lua/flex_lib/shared/language.lua
function FlexLib:SetLanguage(intScriptID, str)
    local tblAddon = self.Addons[intScriptID]
    local strAddon = tblAddon.addon
    local strPath = strAddon .. "/lang.txt"

    if ( file.Exists(strPath, "DATA") ) then
        tblAddon.language = util.JSONToTable(file.Read(strPath))
    end

    if ( CLIENT ) then return end

    local tblExplode = string.Explode(":", game.GetIPAddress())
    local boolTrack = true
    local strUrl = FlexLib.Urls.language:format(intScriptID, str)

    if ( not boolTrack ) then
        strUrl = FlexLib.Urls.language:format(intScriptID, str)
    end

    if ( debug.getinfo(http.Fetch).short_src ~= "lua/includes/modules/http.lua" ) then 
        FlexLib:Print("Error", "Http.Fetch is not available on this server.", strAddon)
        return 
    end

    http.Fetch(strUrl, function(body, intLength, tblHeader, intCode)
        if ( intCode ~= 200 ) then
            tblAddon.langInitialized = true
            FlexLib:Print("Error", "An error has occured with the language of the addon " .. intScriptID .. ", if you're having any issue type fl_language in your client console to download it manually", strAddon)

            if ( intCode == 404 ) then
                return FlexLib:Print("Error", "Language or addon not found (" .. intCode .. ")", strAddon)
            end

            FlexLib:Print("Error", "Cannot connect to flex-lib (" .. intCode .. ")", strAddon)
            return
        end

        if ( not body or not string.StartWith(body, "{") ) then return end
        
        body = util.JSONToTable(body)

        FlexLib:SaveLanguage(intScriptID, body)
    end, function(err)
        FlexLib:Print("Error", err, strAddon)
    end)
end

function FlexLib:SaveLanguage(strScriptID, tblLang)
    local tblAddon = self.Addons[strScriptID]

    if ( not tblAddon ) then return end

    local strPath = tblAddon.addon .. "/lang.txt"

    file.Write(strPath, util.TableToJSON(tblLang or {}, true))

    tblAddon.langInitialized = true
    tblAddon.language = tblLang
end

if ( SERVER ) then
    util.AddNetworkString("FlexLib:Language")

    function FlexLib:SendLanguage(strScriptID, pPlayer)
        local tblAddon = self.Addons[strScriptID]

        if ( !tblAddon ) then return end

        net.Start("FlexLib:Language")
        net.WriteString(strScriptID)
        net.WriteTable(tblAddon.language or {})

        if ( pPlayer ) then
            net.Send(pPlayer)
        else
            net.Broadcast()
        end
    end

    hook.Add("PlayerInitialSpawn", "FlexLib:Player:InitialSpawn", function(pPlayer)
        timer.Simple(1, function()
            if ( not IsValid(pPlayer) ) then return end

            for k,v in pairs(FlexLib.Addons or {}) do
                FlexLib:SendLanguage(k, pPlayer)
            end
        end)
    end)
    
    net.Receive("FlexLib:Language", function(_, pPlayer)
        if ( not pPlayer:IsSuperAdmin() ) then return end

        local strScriptID = net.ReadString()
        local tblLang = net.ReadTable()

        FlexLib:SaveLanguage(strScriptID, tblLang)

        FlexLib:SendLanguage(strScriptID)

        DarkRP.notify(pPlayer, 0, 5, "Language modified!")
    end)

    return
end

function FlexLib:DownloadLanguage(intScriptID, strLang)
    local strUrl = FlexLib.Urls.language:format(intScriptID, strLang)

    http.Fetch(strUrl, function(body, intLength, tblHeader, intCode)
        if ( intCode ~= 200 ) then
            FlexLib:Print("Error", "Cannot connect to flex-lib (" .. intCode .. ")", strAddon)
            return
        end

        if ( body == nil ) then return end

        if ( not string.StartWith(body, "{") ) then return end

        body = util.JSONToTable(body)

        net.Start("FlexLib:Language")
        net.WriteString(intScriptID)
        net.WriteTable(body)
        net.SendToServer()
    end, function(err)
        FlexLib:Print("Error", err, strAddon)
    end)
end

net.Receive("FlexLib:Language", function()
    local strAddon = net.ReadString()
    local tblLang = net.ReadTable()

    FlexLib:SaveLanguage(strAddon, tblLang)
end)
