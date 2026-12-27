-- oink.industries
-- lua source: lua/flex_lib/shared/util.lua
FlexLib.Urls = {
    ["language"] = "https://raw.githubusercontent.com/Flex-Lib/languages/main/%s/%s.json",
    ["version"] = "https://flex-lib.com/api/addons/%s/version"
}

FlexLib.Addons = FlexLib.Addons or {}

function FlexLib:Print(strType, strMessage, strCategory)
    if strType == "Error" then
        -- ErrorNoHalt("[Flex-Lib] - [Error" .. ( (strCategory and " - " .. strCategory) or "" ) .. "] : " .. strMessage .. "\n")
    else
        print("[Flex-Lib] - [" .. ( strCategory or strType ) .. "] : " .. strMessage)
    end
end

function FlexLib:LoadAddon(tblAddon)
	if ( SERVER ) then
		self:AddFile(tblAddon.addon .. "/shared/", true)
		self:AddFile(tblAddon.addon .. "/shared/", false)

		self:AddFile(tblAddon.addon .. "/server/", true)

		self:AddFile(tblAddon.addon .. "/client/", false)
	else        
        self:AddFile(tblAddon.addon .. "/shared/", true)

        self:AddFile(tblAddon.addon .. "/client/", true)
    end

    FlexLib:Print("Info", "Addon loaded!", tblAddon.addon)

    hook.Run("FlexLib:Addon:Loaded", tblAddon)
end

function FlexLib:Compress(tbl)
	local strJSON = util.TableToJSON(tbl or {})
	local strCompressed = util.Compress(strJSON or "")
	
    return strCompressed, strCompressed:len()
end

function FlexLib:Decompress(strData)
	local strJSON = util.Decompress(strData)
	local tblResult = util.JSONToTable(strJSON or "")

	return tblResult
end

