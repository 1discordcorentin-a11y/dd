-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_336f96448f4e.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/libraries/client/cl_wasiedimgur.lua",[=[
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}
WasiedImgur.Waiting = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

-- SUNSET 22/12/2026 : un échec ne bloque plus la file, il est retenté plus tard
local iRetryDelay = 15 -- Secondes avant de redemander une image qui n'est pas arrivée
local iMaxTries = 4 -- Essais avant d'oublier ceux qui l'attendent
local iMaxWaiting = 16 -- Rappels gardés par image (certains menus la redemandent à chaque image)

-- Get the filename based on a imgur link
function WasiedImgur:GetFilenameFromLink(sLink)
    return string.match(sLink, "i%.imgur%.com/(.+)$")
end

-- Download an imgur image and return the material containing the image
-- Warning: This must be a link with this format: i.imgur.com/XXX.XXX
function WasiedImgur:DownloadFromImgur(sImageLink, fcSuccess, fcError)

    if not string.match(sImageLink, "^https?://i%.imgur%.com/[%w%p]+%.%a%a%a%a?$") then
        return fcError(("Invalid imgur link format: '%s'"):format(sImageLink))
    end

    -- SUNSET 22/12/2026 : l'image est déjà sur le disque, inutile de la redemander à imgur
    -- (une image par tick, comme si elle venait d'arriver)
    local sOnDisk = "wasied_imgur/"..self:GetFilenameFromLink(sImageLink)
    if file.Exists(sOnDisk, "DATA") then

        -- Début et fin d'une image PNG ou JPEG : sinon (fichier coupé), on la redemande
        local sRaw = file.Read(sOnDisk, "DATA") or ""
        if (sRaw:sub(1, 4) == "\137PNG" and sRaw:sub(-8, -5) == "IEND") or (sRaw:sub(1, 2) == "\255\216" and sRaw:sub(-2) == "\255\217") then

            timer.Simple(0, function()
                if isfunction(fcSuccess) then fcSuccess(Material("../data/"..sOnDisk)) end
            end)
            return

        end

    end

    http.Fetch(sImageLink, function(sData, _, _, iCode)

        -- Une page d'erreur n'est pas une image
        if iCode ~= 200 then
            if isfunction(fcError) then
                fcError(("Unable to download image '%s' from HTTP. Code: %s"):format(sImageLink, tostring(iCode)))
            end
            return
        end

        if not file.IsDir("wasied_imgur", "DATA") then
            file.CreateDir("wasied_imgur")
        end

        local sFilename = "wasied_imgur/"..self:GetFilenameFromLink(sImageLink)
        file.Write(sFilename, sData)

        if isfunction(fcSuccess) then
        
            local mMaterial = Material(("../data/%s"):format(sFilename))
            fcSuccess(mMaterial)
        
        end

        -- SUNSET 16/12/2026 : le fichier reste sur le disque. Quand le jeu recharge ses textures
        -- (alt-tab en plein écran, 2e jeu lancé...), il relit l'image depuis ce fichier. Il était effacé
        -- ici : le logo et l'étoile VIP devenaient des carrés de couleur jusqu'au redémarrage du jeu.

    end, function(sError)

        if isfunction(fcError) then
            fcError(("Unable to download image '%s' from HTTP. Error: %s"):format(sImageLink, sError))
        end

    end)

end

-- Remove an image from the queue and start the next one if there's any
local function LeaveQueue(sLink)

    for i, tData in ipairs(WasiedImgur.DownloadQueue) do
        if tData.sLink == sLink then
            table.remove(WasiedImgur.DownloadQueue, i)
            break
        end
    end

    if WasiedImgur.DownloadQueue[1] then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

end

-- Insert an image to the download queue
local function JoinQueue(sLink, iTry)

    WasiedImgur.Downloading[sLink] = true

    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)

                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                local tWaiting = WasiedImgur.Waiting[sLink]
                WasiedImgur.Waiting[sLink] = nil
                WasiedImgur.Downloading[sLink] = nil

                LeaveQueue(sLink)

                for _, fcCallback in ipairs(tWaiting or {}) do
                    ProtectedCall(function() fcCallback(mMaterial) end)
                end

            end, function(sError)

                print("WasiedImgur Error: ", sError)
                LeaveQueue(sLink)

                -- Downloading reste vrai pendant l'attente : personne ne relance l'image entre-temps
                timer.Simple(iRetryDelay, function()

                    WasiedImgur.Downloading[sLink] = nil

                    if WasiedImgur.Waiting[sLink] and iTry < iMaxTries then
                        JoinQueue(sLink, iTry + 1)
                    else
                        WasiedImgur.Waiting[sLink] = nil
                    end

                end)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

end

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if isfunction(fcHasCallback) then

        local tWaiting = WasiedImgur.Waiting[sLink] or {}
        WasiedImgur.Waiting[sLink] = tWaiting

        if #tWaiting < iMaxWaiting then
            tWaiting[#tWaiting + 1] = fcHasCallback
        end

    end

    if WasiedImgur.Downloading[sLink] then return end
    JoinQueue(sLink, 1)

end

-- Create the timer that will clear the cache
timer.Create("WasiedImgur:ClearCache", 5, 0, function()
    ProtectedCall(function()
    
        local iCur = CurTime()

        for sLink, iExpireAt in pairs(WasiedImgur.CacheExpire) do
            
            if iExpireAt < iCur then
                WasiedImgur.Cache[sLink] = nil
                WasiedImgur.CacheExpire[sLink] = nil
            end
        
        end
    
    end)
end)]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/libraries/shared/localnwvars.lua",[=[
-- LocalNWVar - Allowing you to use NWVars but local to a player
-- You can use this library for variables you want to network only to a single player (hunger, stamina...)
-- Made by Wasied :)
LocalNWVars = LocalNWVars or {}
LocalNWVars.tTypes = LocalNWVars.tTypes or {}
LocalNWVars.tValues = LocalNWVars.tValues or {}

local PLAYER = FindMetaTable("Player")

-- Callbacks depending on the type of the var we want to send
-- Don't hesitate to issue/PR to add new types :)
local tCallbacks = {
    ["string"] = {
        fcWrite = function(s) net.WriteString(s) end,
        fcRead = function() return net.ReadString() end
    },
    ["number"] = {
        fcWrite = function(i) net.WriteInt(i, 32) end, -- since we don't know what the value will be, use 32 bits by default
        fcRead = function() return net.ReadInt(32) end
    },
    ["boolean"] = {
        fcWrite = function(b) net.WriteBool(b) end,
        fcRead = function() return net.ReadBool() end
    },
    ["table"] = { -- Please don't use it until you REALLY need it. Networked tables = bad.
        fcWrite = function(t) net.WriteTable(t) end,
        fcRead = function() return net.ReadTable() end
    }
}

--[[ SERVER-SIDE ]]--
if SERVER then

    -- Network register
    util.AddNetworkString("LocalNWVar:RegisterType")
    util.AddNetworkString("LocalNWVar:Update")

    -- Free the per-player tables when a player leaves, otherwise they leak forever
    hook.Add("PlayerDisconnected", "LocalNWVars:Cleanup", function(pPlayer)
        LocalNWVars.tTypes[pPlayer] = nil
        LocalNWVars.tValues[pPlayer] = nil
    end)

    -- Set the value of a variable
    function PLAYER:SetLocalNWVar(sVarName, xValue)

        if not isstring(sVarName) or xValue == nil then return end
        if not IsValid(self) then return end

        local sType = type(xValue)

        if not tCallbacks[sType] or not isfunction(tCallbacks[sType].fcWrite) then 
            return false, Error(("[LocalNWVar] %s is not an valid LocalNWVar type"):format(sType))
        end

        LocalNWVars.tTypes[self] = LocalNWVars.tTypes[self] or {}
        LocalNWVars.tValues[self] = LocalNWVars.tValues[self] or {}

        -- Tell to the client that the network callback has changed for this var
        if LocalNWVars.tTypes[self][sVarName] ~= sType then

            net.Start("LocalNWVar:RegisterType")
                net.WriteString(sVarName)
                net.WriteString(sType)
            net.Send(self)
        
        end

        -- Update the var with the good network callback
        net.Start("LocalNWVar:Update")
            net.WriteString(sVarName)
            tCallbacks[sType].fcWrite(xValue)
        net.Send(self)
        
        -- Register the type to avoid registering every time the value has changed
        LocalNWVars.tTypes[self][sVarName] = sType
        LocalNWVars.tValues[self][sVarName] = xValue
        hook.Run("OnLocalNWVarChanged", self, sVarName, xValue)

    end

--[[ CLIENT-SIDE ]]--
else

    -- Update types cache when a var has changed its type
    net.Receive("LocalNWVar:RegisterType", function()
        LocalNWVars.tTypes[net.ReadString()] = net.ReadString()
    end)

    -- Receive the new value for a var and update it
    net.Receive("LocalNWVar:Update", function()

        local sVarName = net.ReadString()
        if not isstring(LocalNWVars.tTypes[sVarName]) then return end

        local sType = LocalNWVars.tTypes[sVarName]
        local tNetCallback = tCallbacks[sType]

        if not istable(tNetCallback) then
            return false, Error(("[LocalNWVar] %s is not an valid LocalNWVar type"):format(sType))
        end

        if not isfunction(tNetCallback.fcRead) then return end

        local xValue = tNetCallback.fcRead()
        if xValue == nil then
            return false, Error(("[LocalNWVar] An unknown error has occured while reading a %s"):format(sType))
        end

        LocalNWVars.tValues[sVarName] = xValue
        hook.Run("OnLocalNWVarChanged", sVarName, xValue)

    end)

end

--[[ SHARED-SIDE ]]--

-- Get the value from a variable name
function PLAYER:GetLocalNWVar(sVarName, xFallback)

    if not isstring(sVarName) then return xFallback end

    local tValues = LocalNWVars.tValues
    if SERVER then tValues = tValues[self] end

    if tValues and tValues[sVarName] ~= nil then
        return tValues[sVarName]
    end

    return xFallback

end]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/sh_constants.lua",[=[
Sunset.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true,
	["SemiBold"] = true,
	["Regular"] = true
}

Sunset.Constants["mMaterials"] = {

	["blurscreen"] = Material("pp/blurscreen"),
	["lockpick"] = Material("slp/lock.png", "alphatest smooth"),
    ["refresh"] = Material("icon16/arrow_refresh.png")

}

Sunset.Constants["tDoorsClasses"] = {

	["func_door_rotating"] = true,
    ["func_door"] = true,
    ["prop_door_rotating"] = true

}

Sunset.Constants["cColors"] = {

	["white"] = color_white,
	["white_bg1"] = color_white,
	
    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

    ["green_bg1"] = Color(46, 204, 113),
    ["green_bg2"] = Color(39, 174, 96),
    ["green_bg3"] = Color(76, 209, 55),
    ["green_bg4"] = Color(42, 189, 105),

    ["red_bg1"] = Color(234, 32, 39, 255),
    ["red_bg2"] = Color(232, 65, 24, 255),
    ["red_bg3"] = Color(231, 76, 60, 255),
    ["red_bg4"] = Color(235, 47, 6, 255),
    ["red_bg5"] = Color(232, 65, 24, 130),
    ["red_bg6"] = Color(155, 31, 31),
    ["red_bg7"] = Color(216, 39, 39),

    ["gray_bg1"] = Color(151, 151, 151),
    
    ["orange_bg1"] = Color(248, 86, 3),
	["orange_bg2"] = Color(211, 84, 0),

    ["yellow_bg1"] = Color(255, 215, 0),
    ["gray_bg1"] = Color(155, 148, 148),

	["black_bg1"] = Color(25, 25, 25),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(60, 60, 60),
	["black_bg4"] = Color(75, 75, 75),
    ["black_bg5"] = Color(50, 50, 50),
    ["black_bg6"] = Color(23, 24, 32),

	["health_bg"] = Color(66, 150, 55, 10),
	["health"] = Color(66, 150, 55, 220),
	["armor_bg"] = Color(22, 113, 173, 10),
	["armor"] = Color(22, 113, 173, 220),
	["hunger_bg"] = Color(219, 207, 30, 20),
	["hunger"] = Color(219, 207, 30, 220),

	["top1"] = Color(255, 215, 0),
    ["top2"] = Color(192, 192, 192),
    ["top3"] = Color(97, 78, 26)

}

-- Query allowed types
Sunset.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}

-- HUD Disable Elements
Sunset.Constants["sHUDElements"] = {
	
	["DarkRP_EntityDisplay"] = true,
    ["DarkRP_HUD"] = true,
	["DarkRP_LocalPlayerHUD"] = true,
	["DarkRP_Hungermod"] = true,
	["DarkRP_Agenda"] = true,
	["DarkRP_LockdownHUD"] = true,
	["DarkRP_ArrestedHUD"] = true,
	["CHudAmmo"] = true,
	["CHudHealth"] = true,
	["CHudBattery"] = true,
	["CHudSuitPower"] = true,
	["CHudSecondaryAmmo"] = true,
	--["CHudWeapon"] = true,
	["CHudDamageIndicator"] = true,
	--["CHudWeaponSelection"] = true,
	["DarkRP_ChatReceivers"] = true

}]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/shared/sh_functions.lua",[=[
-- Get a const from the table Sunset.Constants
function Sunset:GetConst(sCategoryName, sValueName)
    return (Sunset.Constants[sCategoryName] or {})[sValueName]
end

-- Get a Material from the table Sunset.Constants
function Sunset:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return self.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table Sunset.Constants
function Sunset:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return self.Constants["cColors"][sColorName]

end

local tMeters = {
    
    [5] = function(iDistance)
        return "0."..string.sub(iDistance, 0, 1).."m"
    end,
    [6] = function(iDistance)
        return string.sub(iDistance, 0, 1).."m"
    end,
    [7] = function(iDistance)
        return string.sub(iDistance, 0, 2).."m"
    end,
    [8] = function(iDistance)
        return string.sub(iDistance, 0, 3).."m"
    end,
    [9] = function(iDistance)
        return string.sub(iDistance, 0, 1).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [10] = function(iDistance)
        return string.sub(iDistance, 0, 2).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [11] = function(iDistance)
        return string.sub(iDistance, 0, 3).."."..string.sub(iDistance, 3, 4).."km"
    end,
    [12] = function(iDistance)
        return string.sub(iDistance, 0, 4).."."..string.sub(iDistance, 3, 4).."km"
    end
    
}

-- Convert meters to km
function Sunset:ConvertMeters(iDistance)

    if not isnumber(iDistance) then return end

    iDistance = math.floor(iDistance)
    local sDistance = tostring(iDistance)

    if not tMeters[string.len(sDistance)] then return "0m" end
    if not isfunction(tMeters[string.len(sDistance)]) then return "0m" end
    
    return tMeters[string.len(sDistance)](iDistance)

end

-- Write and send an image to a net
function Sunset:SendNetImage(sNetName, sTotalData, pTarget)

    if not isstring(sNetName) then error("sNetName must be a string") return end
    if not isstring(sTotalData) then error("sTotalData must be a string") return end

    if self.bSendingImage then return end
    self.bSendingImage = true

    -- Divide in 32kb packets
    local tDivideData = {}
    local i = 1
    while i <= #sTotalData do
        tDivideData[#tDivideData + 1] = string.sub(sTotalData, i, i + 32000 - 1)
        i = i + 32000
    end

    for iIndex, sData in ipairs(tDivideData) do

        timer.Simple(iIndex, function()

            net.Start(sNetName)
                net.WriteUInt(iIndex, 4)
                net.WriteUInt(#tDivideData, 4)
                net.WriteUInt(#sData, 32)
                net.WriteData(sData)

            if SERVER then
                net.WriteEntity(pTarget)
                net.Send(pTarget)
            else
                net.WriteEntity(pTarget)
                net.SendToServer()
            end

            if iIndex == #tDivideData then
                self.bSendingImage = nil
            end

        end)

    end

end

-- Read an image from a net
function Sunset:ReadNetImage(sFilename, fcCallback)

    if not isstring(sFilename) then error("sFilename must be a string") return end
    if not isfunction(fcCallback) then error("fcCallback must be a string") return end

    local iIndex = net.ReadUInt(4)
    local iTotal = net.ReadUInt(4)
    local iSize = net.ReadUInt(32)

    -- Chunks are at most 32000 bytes (see SendNetImage); reject anything larger to avoid abuse
    if iSize > 65536 then return end

    local sData = net.ReadData(iSize)
    local pTarget = net.ReadEntity()

    if iIndex == 1 and file.Exists(sFilename, "DATA") then
        file.Delete(sFilename)
    end

    file.Append(sFilename, sData)
    print(("[Sunset] Receiving image (%i%%)"):format(math.Round(iIndex / iTotal * 100)))

    if isfunction(fcCallback) and iIndex == iTotal then
        fcCallback(sFilename, file.Read(sFilename, "DATA"), pTarget)
    end

    return iTotal, iIndex

end

-- Get the rest days before the next reset
function Sunset:GetRestDays(iDate, sDate)

    local sMonth = os.date("%m", iDate)
    local sYear = os.date("%Y", iDate)

    local iDaysMonth = os.time{year=sYear, month=sMonth+1, day=sDate}
    local iActualDay = os.time()
    local iDiff = os.difftime(iDaysMonth, iActualDay)

    if iDiff < 0 then
        iDiff = 0
    end

    local iRest = math.floor(iDiff / (24 * 60 * 60))
    return iRest

end

-- Convert seconds in to time string
function Sunset:SecondsToTime(iSeconds)

    if not isnumber(iSeconds) then return end

    local iDays = math.floor(iSeconds / 86400)
    local iHours = math.floor(iSeconds / 3600)
    local iMinutes = math.floor((iSeconds % 3600) / 60)
    local iRemainSeconds = iSeconds % 60

    if iHours > 0 then
        return string.format("%02d:%02d:%02d", iHours, iMinutes, iRemainSeconds)
    end

    if iDays > 0 then
        return string.format("%02d:%02d:%02d:%02d", iDays, iHours, iMinutes, iRemainSeconds)
    end

    return string.format("%02d:%02d", iMinutes, iRemainSeconds)

end

-- Check if the ENT is a door or not
function Sunset:IsEntDoor(eEnt)

    if not IsValid(eEnt) then return end
    return Sunset:GetConst("tDoorsClasses", eEnt:GetClass())

end

-- Set the first letter of a string to uppercase
function Sunset:FirstToUpper(sString)

    if not isstring(sString) then return end
    return sString:sub(1,1):upper()..sString:sub(2)

end

-- Send a table to the client
function Sunset:SendTableCompressed(tTable)

    if not istable(tTable) then return end

    local sTable = util.Compress(util.TableToJSON(tTable))
    net.WriteUInt(#sTable, 32)
    net.WriteData(sTable, #sTable)

end

-- Receive a table from a net
function Sunset:ReceiveTableCompressed()

    local iSize = net.ReadUInt(32)
    local sData = net.ReadData(iSize)

    -- Cap the decompressed size to prevent a decompression-bomb DoS from a malicious sender
    local sJSON = util.Decompress(sData, 64 * 1024 * 1024)
    if not isstring(sJSON) then return end

    return util.JSONToTable(sJSON)

end

function Sunset:FormatMoney(iMoney)

    assert(isnumber(iMoney), "iMoney must be a number")

    local sMoney = tostring(math.Round(iMoney))
    local sFinal = ""

    for i = 1, #sMoney do

        local iPos = #sMoney - i + 1
        local iChar = tonumber(sMoney[iPos])

        if iChar then
            sFinal = iChar..sFinal
        end

        if i % 3 == 0 and i ~= #sMoney then
            sFinal = ","..sFinal
        end

    end

    return sFinal.."€"

end

function Sunset:FormatCoins(iCoins)

    assert(isnumber(iCoins), "iCoins must be a number")

    local sMoney = tostring(math.Round(iCoins))
    local sFinal = ""

    for i = 1, #sMoney do

        local iPos = #sMoney - i + 1
        local iChar = tonumber(sMoney[iPos])

        if iChar then
            sFinal = iChar..sFinal
        end

        if i % 3 == 0 and i ~= #sMoney then
            sFinal = ","..sFinal
        end

    end

    return sFinal

end

local tJobNameCache
local iJobCacheCount
function Sunset:FindJobByName(sJobName)

    if not isstring(sJobName) then return end
    if not istable(RPExtraTeams) then return false end

    -- (Re)build the name -> {index, team} map lazily; rebuild only if the job count changed
    if not tJobNameCache or iJobCacheCount ~= #RPExtraTeams then
        tJobNameCache = {}
        iJobCacheCount = #RPExtraTeams
        for i, t in ipairs(RPExtraTeams) do
            tJobNameCache[t.name] = tJobNameCache[t.name] or { i, t } -- keep the first match, like the original loop
        end
    end

    local tEntry = tJobNameCache[sJobName]
    if tEntry then return tEntry[1], tEntry[2] end

    return false

end

local PLAYER = FindMetaTable("Player")

PLAYER.fcOldNick = PLAYER.fcOldNick or PLAYER.Nick
function PLAYER:Nick()
	return (DarkRP and self:getDarkRPVar("rpname") or self.fcOldNick(self))
end

PLAYER.fcOldName = PLAYER.fcOldName or PLAYER.Name
function PLAYER:Name()
	return (DarkRP and self:getDarkRPVar("rpname") or self.fcOldName(self))
end]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/client/cl_hooks.lua",[=[
-- Avertissement en haut de l'écran quand le staff est AFK en staffmod.
-- Cartouche bleu nuit + titre orange en majuscules, comme le reste du HUD Sunset.
local cWarnBg = Color(19, 21, 29, 235)
-- Haut de la zone libre sous la barre d'infos du HUD (elle grandit quand une
-- annonce s'ouvre). HUD caché : bas habituel de la barre (14 + 34 x 1,5).
local function HUDTop()
    if SHUD and SHUD.iInfosBottom and RealTime() - (SHUD.fInfosBottomT or 0) < 0.5 then
        return SHUD.iInfosBottom
    end
    return Sunset:RY(65)
end

function SAdmin:DrawAdminModAFKWarning()

    local fTitle = Sunset:CreateFont("Bold", 30)
    local fSub = Sunset:CreateFont("Medium", 24)

    local sTitle = "ATTENTION : NE RESTEZ PAS AFK EN STAFFMOD"
    local iAFK = math.max(0, CurTime() - LocalPlayer():GetAdminModAFKSince())
    local sSub = ("AFK depuis %s, vos suncoins staff sont gelés. Bougez pour reprendre."):format(Sunset:SecondsToTime(math.floor(iAFK)))

    surface.SetFont(fTitle)
    local iTitleW, iTitleH = surface.GetTextSize(sTitle)
    surface.SetFont(fSub)
    local iSubW, iSubH = surface.GetTextSize(sSub)

    local iPadX, iPadY, iGap = Sunset:RX(28), Sunset:RY(12), Sunset:RY(4)
    local iW = math.max(iTitleW, iSubW) + iPadX * 2
    local iH = iTitleH + iSubH + iGap + iPadY * 2
    local x, y = (Sunset.ScrW - iW) / 2, HUDTop() + Sunset:RY(72)

    draw.RoundedBox(8, x, y, iW, iH, cWarnBg)

    -- Le titre pulse doucement pour attirer l'oeil sans clignoter
    local cOrange = Sunset:GetColor("orange_bg1")
    local iAlpha = 175 + 80 * math.abs(math.sin(CurTime() * 2))
    draw.SimpleText(sTitle, fTitle, Sunset.ScrW / 2, y + iPadY, Color(cOrange.r, cOrange.g, cOrange.b, iAlpha), 1, 0)
    draw.SimpleText(sSub, fSub, Sunset.ScrW / 2, y + iPadY + iTitleH + iGap, Sunset:GetColor("white"), 1, 0)

end

-- Hook à part : l'avertissement s'affiche même si le HUD du staffmod est
-- désactivé dans la config (le hook principal sort tôt dans ce cas).
hook.Add("HUDPaint", "SAdmin:HUDPaint:AFKWarning", function()
    if not LocalPlayer():IsAdminModAFK() then return end
    SAdmin:DrawAdminModAFKWarning()
end)

-- Noms, ID et vie des joueurs proches à travers les murs (wallhack du staff).
-- Sorti du hook le 14/12/2026 : un superadmin peut aussi l'allumer hors
-- staffmod depuis le F7 (SAdmin.GlobalVars.bShowNamesHS, coupé par défaut).
local function DrawStaffNames()

    local tDistanceConfig = SAdmin.Config.DistanceConfig["PlayerHUD"]

    -- SUNSET PERF 22/12/2026 : distance testée d'abord, une seule lecture de chaque position
    local pMoi = LocalPlayer()
    local vMoi = pMoi:GetPos()
    local fName = Sunset:CreateFont("Bold", 30)

    -- Draw the player's name
    for _, p in player.Iterator() do
        
        if not IsValid(p) then continue end
        if p == pMoi then continue end

        local iDist = p:GetPos():DistToSqr(vMoi)
        if iDist > tDistanceConfig.showHUD then continue end

        local bCanSeeId = (iDist < tDistanceConfig.showId)

        local vecPos = p:GetShootPos()
        vecPos.z = vecPos.z + 10
        vecPos = vecPos:ToScreen()

        if not vecPos.visible then continue end
        local x, y = vecPos.x + 10, vecPos.y

        local sName = bCanSeeId and ("[%i] %s"):format(p:UserID(), p:Nick()) or p:Nick()
        -- SUNSET PERF 24/09/2026 : SimpleTextOutlined = 10 dessins par texte (x2 avec "NEW")
        -- pour chaque joueur a 4500 u. Ombre portee en 2 dessins, meme lisibilite.
        draw.SimpleText(sName, fName, x + 1, y - 39, color_black, 1, 1)
        local iTextW = draw.SimpleText(sName, fName, x, y - 40, Sunset:GetColor("white"), 1, 1)

        -- Indicateur "NEW" à droite du pseudo : joueurs récents (< NewPlayerTime
        -- de jeu), et TOUJOURS sur les bots pour pouvoir tester sans vrais joueurs.
        -- Temps de jeu lu depuis SAM (sam_get_play_time, networké à tous les clients).
        if SAdmin.Config.EnableNewPlayerTag then
            local bIsNew = p:IsBot()
            if not bIsNew and isfunction(p.sam_get_play_time) then
                bIsNew = p:sam_get_play_time() < SAdmin.Config.NewPlayerTime
            end

            if bIsNew then
                -- SUNSET PERF 24/09/2026 : ombre en 2 dessins au lieu du contour (10 dessins).
                draw.SimpleText("NEW", fName, x + iTextW / 2 + Sunset:RX(8) + 1, y - 39, color_black, 0, 1)
                draw.SimpleText("NEW", fName, x + iTextW / 2 + Sunset:RX(8), y - 40, Sunset:GetColor("blue_bg5"), 0, 1)
            end
        end

        local iNameW = iTextW - 30
        iNameW = math.Clamp(iNameW, 0, 75)

        draw.RoundedBox(0, x - iNameW / 2 - 2, y - 20, iNameW + 4, 10, Sunset:GetColor("black_bg1"))
        draw.RoundedBox(0, x - iNameW / 2, y - 18, iNameW, 6, Sunset:GetColor("gray_bg1"))
        draw.RoundedBox(0, x - iNameW / 2, y - 18, (math.Clamp(p:Health(), 0, 100) / 100) * iNameW, 6, Sunset:GetColor("white"))

    end

end

-- Show the AdminMod HUD
hook.Add("HUDPaint", "SAdmin:HUDPaint", function()
        
    if not LocalPlayer():IsInAdminMod() then
        -- Superadmin hors staffmod : seulement les noms, s'il les a allumés dans le F7
        if SAdmin.GlobalVars.bShowNamesHS and SAdmin.Config.EnableWallhackHUD and LocalPlayer():IsAdminMenuFree() then
            DrawStaffNames()
        end
        return
    end
    if not SAdmin.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if not SAdmin.Config.EnableAdminModHUD then return end
    local x, y = SAdmin.Config.HUDPosition["x"], SAdmin.Config.HUDPosition["y"]

    WasiedImgur:GetMaterial(SAdmin.Config.ImgurIcons["sadmin_adminmod"], function(mIcon)

        surface.SetDrawColor(Sunset:GetColor("green_bg2"))
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(Sunset:RX(x), Sunset:RY(y), Sunset:RX(48), Sunset:RY(48), 0)

    end)

    -- SUNSET PERF 24/09/2026 : l'ombre BSHADOWS (copie plein ecran + flou 2 passes + 4 quads
    -- plein ecran A CHAQUE image) est remplacee par un texte decale, comme dans le HUD.
    if not SF5Menu.GlobalVars.bFPSActive then
        draw.SimpleText("STAFFMOD ACTIF", Sunset:CreateFont("Bold", 30), Sunset:RX(x + 40) + 1, Sunset:RY(y) + 2, color_black, 0, 1)
    end
    draw.SimpleText("STAFFMOD ACTIF", Sunset:CreateFont("Bold", 30), Sunset:RX(x + 40), Sunset:RY(y), Sunset:GetColor("white"), 0, 1)

    local bAFK = LocalPlayer():IsAdminModAFK()

    local sOsHour = os.date("%H", os.time())
    if not SAdmin.Config.HoursDontWork[sOsHour] then

        -- Compte à rebours tenu par le serveur (cf. SAdmin:CreateTimerCoins) :
        -- il se fige pendant l'AFK et recule des minutes d'inactivité
        local iLeft = math.max(0, SAdmin.Config.TimeBetweenGive - LocalPlayer():GetNWInt("SAdmin:CoinSecs", 0))

        local sCoins = bAFK and "Suncoins staff gelés : vous êtes AFK"
            or ("Prochains %i suncoins dans %s"):format(SAdmin.Config.AmountWinSuncoins, Sunset:SecondsToTime(iLeft))

        -- Sous la barre du HUD (le compteur de tickets n'est plus affiché)
        local iTop = HUDTop()
        draw.SimpleText(sCoins, Sunset:CreateFont("Medium", 30), Sunset.ScrW / 2, iTop + Sunset:RY(22), Sunset:GetColor(bAFK and "orange_bg1" or "white"), 1, 1)
        draw.SimpleText(("Solde actuel : %s suncoins"):format(Sunset:FormatCoins(LocalPlayer():GetSunCoins())), Sunset:CreateFont("Bold", 30), Sunset.ScrW / 2, iTop + Sunset:RY(50), Sunset:GetColor("white"), 1, 1)

    end

    if SAdmin.Config.EnableWallhackHUD and SAdmin.GlobalVars.bShowNames then
        DrawStaffNames()
    end

end)

-- Remove the sound of foot if the player is in a house
hook.Add("PlayerFootstep", "SAdmin:PlayerFootStep", function(pPlayer)

    if IsValid(LocalPlayer()) and pPlayer == LocalPlayer() then return end

    if IsValid(pPlayer) and pPlayer:IsInAdminMod() then
        return true -- Disable default sound of footstep
    end

end)

-- Remove the PhysgunBeam if the player is on adminmod
hook.Add("DrawPhysgunBeam", "SAdmin:DrawPhysgunBeam", function(pPlayer, pWeapon, bEnabled, pTarget, vHitPos, nBoneIndex, vOffset)

    if IsValid(LocalPlayer()) and pPlayer == LocalPlayer() then return end

    if IsValid(pPlayer) and pPlayer:IsInAdminMod() then
        return false -- Disable default PhysgunBeam
    end

end)]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/client/cl_interfaces.lua",[=[
--[[---------------------------------------------------------------------------
    Menu staff (F7) : les pages (refonte du 12/12/2026, maquette « version A »)

    Administration : chiffres (connectés, staff en ligne, reports en attente),
    interrupteur du mode staff, Personnel, Reports, Joueurs, Véhicules, Staff
    en service. Les pages s'empilent (vFrame:OpenPage) : Effacer revient à la
    page d'avant, sur la ligne d'où on venait.

    Panneau à droite du menu : le report choisi (page Reports et page d'un
    report) ou la fiche du joueur (page d'un joueur), sans rien ouvrir.
    F7 ferme le menu ; rouvert dans les 5 minutes, il revient sur la même page
    et la même ligne. Un encadré en haut à droite de l'écran annonce chaque
    nouveau report au staff en service, même menu fermé.

    Points d'entrée gardés (appelés par cl_network.lua) :
      SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)
      SAdmin:ShowReportMenu(bIsAdmin, vFrame)     après la clôture d'un report
      SAdmin:ShowTicketMenu(bIsAdmin, vFrame, i)  après la prise d'un report
      SAdmin:OnTicketsUpdated(tOld)               nouvelle liste de reports
      SAdmin:OpenTicketMenu()                     fenêtre « Ouvrir un ticket »
---------------------------------------------------------------------------]]

SAdmin = SAdmin or {}
SAdmin.GlobalVars = SAdmin.GlobalVars or {}

-- Couleurs du composant (lues au dessin : il peut être chargé après ce fichier)
local function Col() return Sunset.GTAColors end

local tFonts = {}
local function Font(sWeight, iSize)
    local k = sWeight .. iSize
    if not tFonts[k] then tFonts[k] = Sunset:CreateFont(sWeight, iSize) or "DermaDefault" end
    return tFonts[k]
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "SAdmin:Polices", function() tFonts = {} end)

local function Upper(s)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(s) end
    return string.upper(s)
end

local cRedFull   = Color(229, 57, 76)
local cRedL      = Color(255, 93, 108, 46)
local cRedDark   = Color(159, 18, 57)
local cGreenL    = Color(46, 230, 168, 40)
local cGreenDark = Color(6, 95, 70)
local cOkBg      = Color(209, 250, 229)
local cGoldL     = Color(255, 177, 85, 46)
local cIdSel     = Color(194, 65, 12)
local cJailBg    = Color(253, 227, 214)
local cJailFg    = Color(154, 52, 18)
local cBanBg     = Color(252, 217, 221)
local cToastLine = Color(255, 93, 108, 115)
local cSoft      = Color(201, 205, 230)
local cKeyDark   = Color(10, 13, 28, 110)
local cCardBg    = Color(255, 255, 255, 12)

-- ---------------------------------------------------------------------------
-- Petits outils
-- ---------------------------------------------------------------------------
local function Initials(s)
    local t = {}
    for sWord in string.gmatch(s or "", "%S+") do
        local bOk, iCode = pcall(utf8.codepoint, sWord, 1)
        t[#t + 1] = (bOk and iCode) and utf8.char(iCode) or string.sub(sWord, 1, 1)
        if #t == 2 then break end
    end
    return Upper(table.concat(t))
end

local function Meters(fUnits)
    local m = fUnits * 0.01905
    if m < 1000 then return ("%i m"):format(math.Round(m)) end
    return ("%.1f km"):format(m / 1000)
end

-- 45 -> « < 1 min », 260 -> « 4 min », 4320 -> « 1 h 12 »
local function Ago(iSec)
    iSec = math.max(0, math.floor(tonumber(iSec) or 0))
    if iSec < 60 then return "< 1 min" end
    local m = math.floor(iSec / 60)
    if m < 60 then return m .. " min" end
    return ("%i h %02i"):format(math.floor(m / 60), m % 60)
end

-- Début du dernier caractère (UTF-8). utf8.offset de GMod plante quand le
-- texte finit par un accent (« initial position is a continuation byte »).
local function LastCharStart(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return i
end

-- Coupe un texte trop long avec « ... »
local function Fit(s, sFont, iMax)
    s = tostring(s or "")
    surface.SetFont(sFont)
    if surface.GetTextSize(s) <= iMax then return s end
    while s ~= "" and surface.GetTextSize(s .. "...") > iMax do
        s = string.sub(s, 1, LastCharStart(s) - 1)
    end
    return s .. "..."
end

-- Coupe un texte en lignes (au plus iMaxLines), résultat gardé en cache
local tWrap, iWrap = {}, 0
local function Wrap(sText, sFont, iWidth, iMaxLines)
    local k = sFont .. "|" .. iWidth .. "|" .. (iMaxLines or 0) .. "|" .. sText
    local t = tWrap[k]
    if t then return t end
    if iWrap > 100 then tWrap, iWrap = {}, 0 end
    surface.SetFont(sFont)
    t = {}
    local sLine = ""
    for sWord in string.gmatch(sText, "%S+") do
        local sTry = (sLine == "") and sWord or (sLine .. " " .. sWord)
        if surface.GetTextSize(sTry) > iWidth and sLine ~= "" then
            t[#t + 1] = sLine
            sLine = sWord
        else
            sLine = sTry
        end
    end
    if sLine ~= "" then t[#t + 1] = sLine end
    if iMaxLines and #t > iMaxLines then
        local sLast = t[iMaxLines] .. " " .. t[iMaxLines + 1]
        for i = #t, iMaxLines, -1 do t[i] = nil end
        t[iMaxLines] = Fit(sLast .. "...", sFont, iWidth)
    end
    for i, s in ipairs(t) do t[i] = Fit(s, sFont, iWidth) end
    tWrap[k] = t
    iWrap = iWrap + 1
    return t
end

local function Line(y, w)
    surface.SetDrawColor(Col().Line)
    surface.DrawRect(0, y, w, 1)
end

-- Pastille alignée à gauche (celle du composant s'aligne à droite)
local function PillLeft(sText, x, cy, cBg, cFg)
    local sFont = Font("Bold", 13)
    surface.SetFont(sFont)
    local pw = surface.GetTextSize(sText) + Sunset:RX(16)
    Sunset.GTAPill(sText, x + pw, cy, cBg, cFg, sFont)
    return pw
end

-- Touche dessinée dans un panneau (« Entrée »)
local function KeyBox(sKey, xRight, cy, cLine, cTxt)
    local sFont = Font("Bold", 13)
    surface.SetFont(sFont)
    local w, h = surface.GetTextSize(sKey) + Sunset:RX(10), Sunset:RY(22)
    surface.SetDrawColor(cLine)
    surface.DrawOutlinedRect(xRight - w, math.floor(cy - h / 2), w, h, 1)
    draw.SimpleText(sKey, sFont, xRight - w / 2, cy, cTxt, 1, 1)
    return w
end

local function IsStaff(p) return SAdmin.Config.AdminRanks[p:GetUserGroup()] and true or false end

local function PlayTime(p)
    return isfunction(p.sam_get_play_time) and p:sam_get_play_time() or 0
end

local function IsNew(p)
    if not SAdmin.Config.EnableNewPlayerTag then return false end
    if p:IsBot() then return true end
    return isfunction(p.sam_get_play_time) and PlayTime(p) < (SAdmin.Config.NewPlayerTime or 0)
end

local function SessionTime(p)
    if isfunction(p.sam_get_session_time) then return Ago(p:sam_get_session_time()) end
    return ""
end

local function TotalTime(p)
    if not isfunction(p.sam_get_play_time) then return "—" end
    local iSec = PlayTime(p)
    if iSec < 3600 then return Ago(iSec) end
    return math.floor(iSec / 3600) .. " h"
end

local function JobOf(p)
    local sJob = p.getDarkRPVar and p:getDarkRPVar("job") or nil
    if not sJob or sJob == "" then sJob = team.GetName(p:Team()) or "?" end
    return sJob, team.GetColor(p:Team()) or Col().Muted
end

local function MoneyOf(p)
    local m = p.getDarkRPVar and p:getDarkRPVar("money") or nil
    if not m then return "—" end
    return Sunset:FormatMoney(m)
end

local function GradeName(p)
    local sGroup = p:GetUserGroup() or "user"
    local t = SF5Menu and SF5Menu.Config and SF5Menu.Config.GradeNames
    if t and t[sGroup] then return t[sGroup] end
    return (sGroup:gsub("^%l", string.upper))
end

-- Le joueur est-il en salle admin ? (ancienne zone, ou une des salles du tribunal)
local function InAdminRoom(p)
    if p:IsInAdminZone() then return true end
    if SAdmin.SalleDePos and SAdmin.ListeSallesEnt then
        return SAdmin:SalleDePos(p:GetPos()) ~= nil
    end
    return false
end

local function Distance(p)
    return Meters(p:GetPos():Distance(LocalPlayer():GetPos()))
end

-- ---------------------------------------------------------------------------
-- Envois au serveur
-- ---------------------------------------------------------------------------
local function SendAdmin(iAction, pTarget)
    net.Start("SAdmin:ActionsAdmin")
        net.WriteUInt(iAction, 8)
        if pTarget ~= nil then net.WriteEntity(pTarget) end
    net.SendToServer()
end

local function SendReport(iAction, iIndex)
    net.Start("SAdmin:ActionsReport")
        net.WriteUInt(iAction, 8)
        net.WriteUInt(iIndex, 16)
    net.SendToServer()
end

local function Sam(...)
    RunConsoleCommand("sam", ...)
end

-- ---------------------------------------------------------------------------
-- Reports : on les suit par leur numéro unique (iTicketId), pas par leur
-- place dans la liste, qui change dès qu'un report est clôturé
-- ---------------------------------------------------------------------------
local function FindTicket(iUid)
    for i, t in ipairs(SAdmin:GetTicketsList()) do
        if t.iTicketId == iUid then return t, i end
    end
end

local function TicketVictim(t)
    local p = t and t.sVictimId and player.GetBySteamID64(t.sVictimId)
    return IsValid(p) and p or nil
end

-- Nombre de reports en attente et heure du plus ancien
local function Pending()
    local n, iOldest = 0, nil
    for _, t in ipairs(SAdmin:GetTicketsList()) do
        if not t.bTaken then
            n = n + 1
            if not iOldest or (t.iTime or 0) < iOldest then iOldest = t.iTime end
        end
    end
    return n, iOldest
end

local function TakerName(t)
    return IsValid(t.pAdmin) and t.pAdmin:Nick() or "un autre staff"
end

-- ---------------------------------------------------------------------------
-- Casier (sunseteasy_log) : demandé une fois, gardé une minute
-- ---------------------------------------------------------------------------
local tCasier = {}

local function CasierAvailable()
    return SunsetLog and SunsetLog.RequestPlayerCasier and true or false
end

local function GetCasier(sid64)
    if not sid64 or not CasierAvailable() then return nil end
    local c = tCasier[sid64]
    if not c then
        c = {}
        tCasier[sid64] = c
    end
    local fNow = CurTime()
    local bOld = not c.tData or fNow - (c.fGot or 0) > 60
    -- Le serveur ignore une demande trop rapprochée : on redemande au bout de 2 s
    if bOld and fNow - (c.fAsked or -99) > 2 then
        c.fAsked = fNow
        SunsetLog.RequestPlayerCasier(sid64, function(data)
            data = data or {}
            c.tData = { jails = data.jails or {}, bans = data.bans or {} }
            c.fGot = CurTime()
        end)
    end
    return c.tData
end

-- « 08/12/2026 à 14:03 » -> nombre qui se trie
local function DateKey(s)
    local d, m, y, hh, mm = string.match(tostring(s or ""), "(%d+)/(%d+)/(%d+)%D+(%d+):(%d+)")
    if not d then return 0 end
    return ((((tonumber(y) * 100 + tonumber(m)) * 100 + tonumber(d)) * 100 + tonumber(hh)) * 100 + tonumber(mm))
end

local function ShortDate(s)
    return string.match(tostring(s or ""), "^(%d+/%d+)") or tostring(s or "—")
end

local function Plural(n, sOne, sMany)
    return n .. " " .. (n > 1 and sMany or sOne)
end

-- ---------------------------------------------------------------------------
-- « Fait » en vert sur la ligne qui vient de servir
-- ---------------------------------------------------------------------------
local tDone = {}

local function Done(vRow, vFrame, sText)
    local k = IsValid(vRow) and vRow.tRow and vRow.tRow.key
    if k then tDone[k] = CurTime() + 3 end
    if IsValid(vFrame) then vFrame:Flash(sText or "Fait.", true) end
end

local function DonePill(vRow)
    local k = vRow.tRow and vRow.tRow.key
    if k and (tDone[k] or 0) > CurTime() then return "Fait" end
end
local function DonePillBg(vRow) return (vRow.iAlpha or 0) > 127 and cOkBg or cGreenL end
local function DonePillFg(vRow) return (vRow.iAlpha or 0) > 127 and cGreenDark or Col().Green end

-- Bouton d'action : pastille « Fait » après usage
local function Act(t)
    if not t.sPill then
        t.sPill, t.cPill, t.cPillTxt = DonePill, DonePillBg, DonePillFg
    end
    return t
end

-- Ligne qui ouvre une sous-page
local function PageRow(vFrame, t, sId, fcBuild)
    t.bChevron = true
    t.fcAction = function(_, v) v:OpenPage(sId, fcBuild) end
    return vFrame:AddRow(t)
end

-- Page d'un joueur : si le joueur part, on revient à la page d'avant
local function BackIfGone(p)
    return function(v)
        if IsValid(p) then return end
        v:Back()
        if IsValid(v) then v:Flash("Le joueur s'est déconnecté.", false) end
    end
end

-- ---------------------------------------------------------------------------
-- Petite case pour taper (recherche, raison d'un kick ou d'un ban)
-- ---------------------------------------------------------------------------
local function OpenTextBox(vFrame, sTitle, sPlaceholder, sDefault, fcChange, fcDone)

    if IsValid(SAdmin.vTextBox) then SAdmin.vTextBox:Remove() end
    local C = Col()

    local v = vgui.Create("EditablePanel")
    v:SetSize(Sunset:RX(340), Sunset:RY(100))
    v:SetPos(vFrame:GetX() + vFrame:GetWide() + Sunset:RX(14), vFrame:GetY() + Sunset:RY(40))
    v:MakePopup()
    v.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Block)
        surface.SetDrawColor(C.Acc2)
        surface.DrawRect(0, 0, w, math.max(2, Sunset:RY(2)))
        draw.SimpleText(Upper(sTitle), Font("Bold", 13), Sunset:RX(14), Sunset:RY(17), C.Muted, 0, 1)
        draw.SimpleText("Entrée pour valider", Font("Medium", 14), w - Sunset:RX(14), h - Sunset:RY(14), C.Muted, 2, 1)
    end
    -- Fermée avec le menu, ou par Échap (le menu du jeu s'ouvre)
    v.Think = function(pnl)
        if not IsValid(vFrame) or vFrame.bClosing or gui.IsGameUIVisible() then pnl:Remove() end
    end
    SAdmin.vTextBox = v

    local e = vgui.Create("DTextEntry", v)
    e:SetPos(Sunset:RX(14), Sunset:RY(30))
    e:SetSize(Sunset:RX(312), Sunset:RY(40))
    e:SetFont(Font("Medium", 18))
    e:SetText(sDefault or "")
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(pnl, w, h)
        draw.RoundedBox(4, 0, 0, w, h, C.Row)
        pnl:DrawTextEntryText(C.Txt, C.Acc2, C.Txt)
        if pnl:GetText() == "" then
            draw.SimpleText(sPlaceholder or "", pnl:GetFont(), Sunset:RX(4), h / 2, C.Muted, 0, 1)
        end
    end
    e.OnValueChange = function(pnl, s)
        if fcChange then fcChange(string.Trim(s or "")) end
    end
    e.OnEnter = function(pnl)
        local s = string.Trim(pnl:GetText() or "")
        v:Remove()
        if fcDone then fcDone(s) end
    end
    e:RequestFocus()
    e:SetCaretPos(utf8.len(sDefault or "") or #(sDefault or ""))

    return v

end

-- ---------------------------------------------------------------------------
-- Dessins partagés : un joueur (rond + nom), la fiche, un report
-- ---------------------------------------------------------------------------
local function PaintWho(p, x, y, w, sSub)
    local C = Col()
    local r = Sunset:RY(20)
    local cy = y + Sunset:RY(14) + r
    -- Photo Steam dans un liseré (initiales si le joueur n'est plus là)
    draw.RoundedBox(r, x, cy - r, r * 2, r * 2, C.Blue)
    local iIn = Sunset:RY(2)
    if not (p and Sunset.GTAAvatar and Sunset.GTAAvatar(p, x + iIn, cy - r + iIn, r * 2 - iIn * 2)) then
        draw.SimpleText(p and Initials(p:Nick()) or "?", Font("Bold", 15), x + r, cy, C.TxtSel, 1, 1)
    end
    local tx = x + r * 2 + Sunset:RX(12)
    local iMax = w - tx - Sunset:RX(16)
    draw.SimpleText(Fit(p and p:Nick() or "Joueur déconnecté", Font("Bold", 16), iMax), Font("Bold", 16), tx, cy - Sunset:RY(9), C.Txt, 0, 1)
    draw.SimpleText(Fit(sSub or "", Font("Medium", 14), iMax), Font("Medium", 14), tx, cy + Sunset:RY(10), C.Muted, 0, 1)
    return r * 2 + Sunset:RY(28)
end

local function PaintTicketSide(iUid, w, bList)

    local C = Col()
    local pad = Sunset:RX(16)
    local t = FindTicket(iUid)
    if not t then
        draw.SimpleText("Ce report n'existe plus.", Font("Medium", 15), pad, Sunset:RY(24), C.Muted, 0, 1)
        return Sunset:RY(48)
    end

    -- Bandeau
    local iTop = Sunset:RY(40)
    draw.RoundedBox(0, 0, 0, w, iTop, C.Bar)
    draw.SimpleText("REPORT #" .. iUid, Font("Bold", 15), pad, iTop / 2, C.Txt, 0, 1)
    local sAge = Ago(os.time() - (t.iTime or os.time()))
    if t.bTaken then
        draw.SimpleText("Pris · " .. sAge, Font("Medium", 14), w - pad, iTop / 2, C.Green, 2, 1)
    else
        draw.SimpleText("En attente · " .. sAge, Font("Medium", 14), w - pad, iTop / 2, C.Red, 2, 1)
    end
    local y = iTop

    -- Auteur
    local p = TicketVictim(t)
    local sSub = "Déconnecté"
    if p then
        sSub = ("ID %i · %s · à %s"):format(p:UserID(), (JobOf(p)), Distance(p))
    end
    y = y + PaintWho(p, pad, y, w, sSub)
    Line(y, w)

    -- Message
    y = y + Sunset:RY(12)
    draw.SimpleText("MESSAGE", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)
    y = y + Sunset:RY(20)
    for _, s in ipairs(Wrap(tostring(t.sReason or ""), Font("Medium", 15), w - pad * 2, 8)) do
        draw.SimpleText(s, Font("Medium", 15), pad, y, C.Txt, 0, 0)
        y = y + Sunset:RY(19)
    end
    if t.bTaken then
        y = y + Sunset:RY(6)
        draw.SimpleText(Fit("Pris en charge par " .. TakerName(t), Font("Medium", 14), w - pad * 2), Font("Medium", 14), pad, y, C.Green, 0, 0)
        y = y + Sunset:RY(18)
    end
    y = y + Sunset:RY(12)

    if not bList then return y + Sunset:RY(4) end

    -- Ce que font les touches sur cette ligne
    Line(y, w)
    y = y + Sunset:RY(12)
    draw.SimpleText("ACTIONS RAPIDES", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)
    y = y + Sunset:RY(20)
    for _, s in ipairs(Wrap("Flèche droite : TP, revive, soin, salle admin, copier ses infos, gérer le joueur.", Font("Medium", 14), w - pad * 2, 3)) do
        draw.SimpleText(s, Font("Medium", 14), pad, y, cSoft, 0, 0)
        y = y + Sunset:RY(18)
    end
    y = y + Sunset:RY(10)

    local bh = Sunset:RY(40)
    local cy = y + bh / 2
    if not t.bTaken then
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Acc2)
        draw.SimpleText("Prendre en charge", Font("Bold", 15), pad + Sunset:RX(14), cy, C.TxtSel, 0, 1)
        KeyBox("Entrée", w - pad - Sunset:RX(10), cy, cKeyDark, C.TxtSel)
    elseif t.pAdmin == LocalPlayer() then
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Green)
        draw.SimpleText("Ouvrir mon report", Font("Bold", 15), pad + Sunset:RX(14), cy, C.TxtSel, 0, 1)
        KeyBox("Entrée", w - pad - Sunset:RX(10), cy, cKeyDark, C.TxtSel)
    else
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, C.Off)
        draw.SimpleText(Fit("Pris par " .. TakerName(t), Font("Bold", 15), w - pad * 4), Font("Bold", 15), pad + Sunset:RX(14), cy, C.Muted, 0, 1)
    end

    return y + bh + pad

end

local function PaintPlayerCard(p, w)

    local C = Col()
    if not IsValid(p) then return Sunset:RY(10) end
    local pad = Sunset:RX(16)

    -- Tête : rond, nom, SteamID
    local iTop = Sunset:RY(68)
    draw.RoundedBox(0, 0, 0, w, iTop, C.Bar)
    PaintWho(p, pad, 0, w, p:SteamID())
    local y = iTop

    -- 4 cases : métier, argent, session, temps total
    local tCells = {
        { "Métier", (JobOf(p)), C.Txt },
        { "Argent", MoneyOf(p), C.Green },
        { "Session", SessionTime(p), C.Txt },
        { "Temps total", TotalTime(p), C.Txt },
    }
    local cw, ch = math.floor(w / 2), Sunset:RY(48)
    for i, c in ipairs(tCells) do
        local cx = ((i - 1) % 2) * cw
        local cy = y + math.floor((i - 1) / 2) * ch
        draw.SimpleText(Upper(c[1]), Font("Bold", 13), cx + pad, cy + Sunset:RY(15), C.Muted, 0, 1)
        draw.SimpleText(Fit(c[2], Font("Medium", 15), cw - pad - Sunset:RX(8)), Font("Medium", 15), cx + pad, cy + Sunset:RY(33), c[3], 0, 1)
    end
    surface.SetDrawColor(C.Line)
    surface.DrawRect(cw, y, 1, ch * 2)
    surface.DrawRect(0, y + ch, w, 1)
    y = y + ch * 2
    Line(y, w)

    -- Dernières sanctions
    y = y + Sunset:RY(12)
    draw.SimpleText("DERNIÈRES SANCTIONS", Font("Bold", 13), pad, y + Sunset:RY(6), C.Muted, 0, 1)

    if not CasierAvailable() then
        draw.SimpleText("Casier indisponible", Font("Medium", 14), pad, y + Sunset:RY(30), C.Muted, 0, 1)
        return y + Sunset:RY(30) + pad
    end

    local tData = GetCasier(p:SteamID64())
    if not tData then
        draw.SimpleText("Chargement du casier...", Font("Medium", 14), pad, y + Sunset:RY(30), C.Muted, 0, 1)
        return y + Sunset:RY(30) + pad
    end

    local nJ, nB = #tData.jails, #tData.bans
    draw.SimpleText(Plural(nJ, "jail", "jails") .. " · " .. Plural(nB, "ban", "bans"), Font("Medium", 14), w - pad, y + Sunset:RY(6), C.Muted, 2, 1)
    y = y + Sunset:RY(20)

    -- Les 3 plus récentes, jails et bans mélangés
    local tAll = {}
    for i = 1, math.min(nJ, 3) do tAll[#tAll + 1] = { e = tData.jails[i], bJail = true } end
    for i = 1, math.min(nB, 3) do tAll[#tAll + 1] = { e = tData.bans[i], bJail = false } end
    table.sort(tAll, function(a, b) return DateKey(a.e.date) > DateKey(b.e.date) end)

    if #tAll == 0 then
        draw.SimpleText("Aucune sanction", Font("Medium", 14), pad, y + Sunset:RY(10), C.Green, 0, 1)
        return y + Sunset:RY(20) + pad
    end

    for i = 1, math.min(#tAll, 3) do
        local s = tAll[i]
        local bh = Sunset:RY(44)
        draw.RoundedBox(Sunset:RY(6), pad, y, w - pad * 2, bh, cCardBg)
        local x = pad + Sunset:RX(10)
        local cy = y + Sunset:RY(14)
        local pw = PillLeft(s.bJail and "JAIL" or "BAN", x, cy, s.bJail and cGoldL or cRedL, s.bJail and C.Acc1 or C.Red)
        draw.SimpleText(Fit(s.e.reason ~= "" and s.e.reason or "Sans raison", Font("Medium", 14), w - pad * 2 - pw - Sunset:RX(30)), Font("Medium", 14), x + pw + Sunset:RX(8), cy, C.Txt, 0, 1)
        local sInfo = ("%s · %s · %s"):format(ShortDate(s.e.date), tostring(s.e.admin or "?"), tostring((s.bJail and s.e.dur or s.e.len) or ""))
        draw.SimpleText(Fit(sInfo, Font("Medium", 14), w - pad * 2 - Sunset:RX(20)), Font("Medium", 14), x, y + Sunset:RY(32), C.Muted, 0, 1)
        y = y + bh + Sunset:RY(6)
    end

    return y + pad - Sunset:RY(6)

end

-- ---------------------------------------------------------------------------
-- Pages
-- ---------------------------------------------------------------------------
local BuildMain, BuildPersonnel, BuildReports, BuildTicket, BuildPlayers
local BuildPlayer, BuildVehicles, BuildStaffList, BuildCasier, BuildCasierList
local BuildKick, BuildBan

local function OpenPlayer(vFrame, p)
    if not IsValid(p) then return vFrame:Flash("Ce joueur s'est déconnecté.", false) end
    vFrame:OpenPage("joueur" .. p:UserID(), function(v) BuildPlayer(v, p) end)
end

local function OpenTicket(vFrame, iUid)
    vFrame:OpenPage("report" .. iUid, function(v) BuildTicket(v, iUid) end)
end

-- Entrée sur un report de la liste : le prendre, ou ouvrir le sien
local function TakeOrOpen(vFrame, iUid)
    local t, i = FindTicket(iUid)
    if not t then
        vFrame:Flash("Ce report n'existe plus.", false)
        return vFrame:RefreshPage()
    end
    if t.bTaken then
        if t.pAdmin == LocalPlayer() then return OpenTicket(vFrame, iUid) end
        return vFrame:Flash(("Ce report est déjà pris par %s."):format(TakerName(t)), false)
    end
    -- Le serveur répond en ouvrant le report (sans téléportation : « Salle admin » ou « S'y téléporter » ensuite)
    SendReport(1, i)
    vFrame:Flash("Prise en charge du report #" .. iUid .. "...", true)
end

-- Téléportations sur un joueur (page d'un joueur et page d'un report)
local function AddTeleportRows(vFrame, p)

    local C = Col()
    local sid = p:SteamID()

    if SAdmin.fMyTP and CurTime() - SAdmin.fMyTP < 900 then
        vFrame:AddRow(Act({
            key = "retour", sLabel = "Revenir à ma position", sIcon = "arrowl", cIcon = C.Acc1,
            sDesc = "Te ramène là où tu étais avant ta dernière téléportation.",
            fcAction = function(vRow, v)
                Sam("return")
                SAdmin.fMyTP = nil
                v:RefreshPage()
                v:Flash("Tu es revenu à ta position.", true)
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "goto", sLabel = "S'y téléporter",
        sDesc = "Tu apparais à côté du joueur. « Revenir à ma position » te ramène ensuite là où tu étais.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("goto", sid)
            SAdmin.fMyTP = CurTime()
            v:RefreshPage()
            Done(v:GetSelectedRow(), v, ("Tu es sur %s. « Revenir à ma position » te ramène là où tu étais."):format(p:Nick()))
        end,
    }))

    vFrame:AddRow(Act({
        key = "bring", sLabel = "Téléporter sur moi",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("bring", sid)
            p.fSAdminBrought = CurTime()
            v:RefreshPage()
            Done(v:GetSelectedRow(), v, ("%s est sur toi. « Le renvoyer à sa position » le ramène où il était."):format(p:Nick()))
        end,
    }))

    if p.fSAdminBrought and CurTime() - p.fSAdminBrought < 900 then
        vFrame:AddRow(Act({
            key = "renvoyer", sLabel = "Le renvoyer à sa position", sIcon = "arrowl", cIcon = C.Acc1,
            sDesc = "Ramène le joueur là où il était avant que tu le téléportes.",
            fcAction = function(vRow, v)
                if not IsValid(p) then return end
                Sam("return", sid)
                p.fSAdminBrought = nil
                v:RefreshPage()
                v:Flash(("%s est revenu à sa position."):format(p:Nick()), true)
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "salle", sLabel = "Salle admin",
        sHint = function() return (IsValid(p) and InAdminRoom(p)) and "Il y est : le sortir" or "Aller-retour" end,
        sDesc = "Envoie le joueur en salle admin et t'y emmène, derrière le pupitre. Une 2e fois, il revient là où il était, et toi aussi s'il n'y a plus personne dans la salle.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            local bIci = InAdminRoom(LocalPlayer())
            SendAdmin(9, p)
            Done(vRow, v, "Demande envoyée.")
            -- Emmené dans la salle : « Revenir à ma position » te ramène là où tu étais avant
            timer.Simple(0.8, function()
                if bIci or not InAdminRoom(LocalPlayer()) then return end
                SAdmin.fMyTP = CurTime()
                if IsValid(v) then v:RefreshPage() end
            end)
        end,
    }))

    vFrame:AddRow(Act({
        key = "vehicule", sLabel = "Se TP sur son véhicule",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(8, p)
            SAdmin.fMyTP = CurTime()
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow(Act({
        key = "centre", sLabel = "TP au centre-ville",
        sDesc = "Envoie le joueur au centre-ville (et le fait réapparaître s'il est mort).",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(7, p)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

end

-- Soins et infos (page d'un joueur et page d'un report)
local function AddCareRows(vFrame, p)

    vFrame:AddRow(Act({
        key = "revive", sLabel = "Revive",
        sDesc = "Fait réapparaître le joueur là où il est.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            SendAdmin(6, p)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow(Act({
        key = "soin", sLabel = "Soigner",
        sDesc = "Remet le joueur à 100 points de vie.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            Sam("sethp", p:SteamID(), 100)
            Done(vRow, v, ("%s est soigné."):format(p:Nick()))
        end,
    }))

    vFrame:AddRow(Act({
        key = "copier", sLabel = "Copier ses informations",
        sDesc = "Pseudo Steam, nom RP, SteamID et SteamID64, à coller dans un ticket ou sur Discord.",
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            local sNick, sid, sid64 = p:Nick(), p:SteamID(), p:SteamID64()
            steamworks.RequestPlayerInfo(sid64, function(sSteamName)
                SetClipboardText(("Pseudo: %s - NomRP: %s - SteamID: %s - SteamID64: %s"):format(sSteamName or "?", sNick, sid, sid64))
            end)
            Done(vRow, v, ("Informations de %s copiées."):format(sNick))
        end,
    }))

end

-- ---------------------------------------------------------------------------
-- Administration (page d'accueil)
-- ---------------------------------------------------------------------------
BuildMain = function(vFrame)

    local C = Col()
    local bAdmin = vFrame.bIsAdmin
    -- Superadmin : tout le menu, même hors staffmod (14/12/2026)
    local bLibre = not bAdmin and LocalPlayer():IsAdminMenuFree()
    vFrame:SetPath({ "Administration" })

    -- Les chiffres, une seule fois en haut
    vFrame:AddBlock(Sunset:RY(58), function(pnl, w, h)
        local C2 = Col()
        local n = Pending()
        local tCols = {
            { "Connectés", player.GetCount(), C2.Txt },
            { "Staff en ligne", SAdmin:GetAdminsPlayers(), C2.Green },
            { "En attente", n, n > 0 and C2.Red or C2.Txt },
        }
        local cw = w / 3
        for i, c in ipairs(tCols) do
            local x = (i - 1) * cw
            if i > 1 then
                surface.SetDrawColor(C2.Line)
                surface.DrawRect(x, Sunset:RY(10), 1, h - Sunset:RY(20))
            end
            draw.SimpleText(Upper(c[1]), Font("Bold", 13), x + Sunset:RX(14), Sunset:RY(18), C2.Muted, 0, 1)
            draw.SimpleText(tostring(c[2]), Font("Bold", 18), x + Sunset:RX(14), Sunset:RY(39), c[3], 0, 1)
        end
    end)

    vFrame:AddRow({
        key = "mode", sType = "toggle", sLabel = "Mode staff", sIcon = "shield",
        cIcon = bAdmin and C.Green or nil, cOn = C.Green,
        sPill = bAdmin and "ACTIF" or nil, cPill = cGreenL, cPillTxt = function(vRow) return (vRow.iAlpha or 0) > 127 and cGreenDark or Col().Green end,
        sHint = bLibre and "Hors service" or nil,
        sDesc = bAdmin and "Couper le mode staff : tu redeviens un joueur comme les autres."
            or (bLibre and "Superadmin : tout le menu marche sans le mode staff. Active-le pour être en service (tenue staff, invincible, invisible en noclip, Suncoins staff).")
            or "Active le mode staff pour voir les reports et gérer les joueurs.",
        fcGet = function() return vFrame.bIsAdmin end,
        fcSet = function()
            if (SAdmin.fNextToggle or 0) > CurTime() then return end
            SAdmin.fNextToggle = CurTime() + 1
            SendAdmin(1)
        end,
    })

    if not bAdmin and not bLibre then return end

    vFrame:AddSeparator("Gestion")

    PageRow(vFrame, {
        key = "perso", sLabel = "Personnel", sIcon = "zap", sHint = "Noclip, noms, soin",
        sDesc = "Noclip, noms au-dessus des joueurs, te soigner, changer de couleur, revenir à ta position.",
    }, "perso", BuildPersonnel)

    PageRow(vFrame, {
        key = "reports", sLabel = "Reports", sIcon = "alert",
        sPill = function()
            local n = Pending()
            if n > 0 then return n .. " en attente" end
        end,
        cPill = cRedFull, cPillTxt = Col().White,
        sHint = function()
            if Pending() > 0 then return end
            local n = #SAdmin:GetTicketsList()
            return n > 0 and (n .. " en cours") or "Aucun"
        end,
        sDesc = function()
            local n, iOldest = Pending()
            if n == 0 then return "Aucun report n'attend de staff." end
            return ("%s %s un staff. Le plus ancien attend depuis %s."):format(Plural(n, "report", "reports"), n > 1 and "attendent" or "attend", Ago(os.time() - (iOldest or os.time())))
        end,
    }, "reports", BuildReports)

    PageRow(vFrame, {
        key = "joueurs", sLabel = "Joueurs", sIcon = "users",
        sHint = function() return tostring(player.GetCount()) end,
        sDesc = "Chercher un joueur par nom ou ID, le téléporter, le soigner, voir son casier.",
    }, "joueurs", BuildPlayers)

    PageRow(vFrame, {
        key = "vehicules", sLabel = "Véhicules", sIcon = "car", sHint = "Supprimer, réparer",
        sDesc = "Supprimer ou réparer le véhicule dans lequel tu es assis.",
    }, "vehicules", BuildVehicles)

    PageRow(vFrame, {
        key = "staff", sLabel = "Staff en service", sIcon = "crown",
        sHint = function() return tostring(SAdmin:GetAdminModPlayers()) end,
        sDesc = "Les membres du staff en service et hors service.",
    }, "staff", BuildStaffList)

end

-- ---------------------------------------------------------------------------
-- Personnel
-- ---------------------------------------------------------------------------
BuildPersonnel = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Personnel" })

    -- Superadmin hors staffmod (14/12/2026) : noms à part, coupés par défaut
    -- (sinon il les verrait tout le temps en jouant), pas de couleur staff
    local function HorsService() return not LocalPlayer():IsInAdminMod() end
    local GV = SAdmin.GlobalVars

    vFrame:AddRow({
        key = "noclip", sType = "toggle", sLabel = "Noclip",
        sDesc = function()
            if HorsService() then return "Voler et traverser les murs. Hors staffmod, les joueurs te voient voler." end
            return "Voler et traverser les murs."
        end,
        fcGet = function() return LocalPlayer():GetMoveType() == MOVETYPE_NOCLIP end,
        fcSet = function() SendAdmin(2) end,
    })

    vFrame:AddRow({
        key = "noms", sType = "toggle", sLabel = "Noms au-dessus des joueurs",
        sDesc = function()
            if HorsService() then return "Nom, ID et vie des joueurs proches, même à travers les murs. Hors staffmod, ce réglage est à part et coupé à chaque connexion." end
            return "Nom, ID et vie des joueurs proches, même à travers les murs."
        end,
        fcGet = function()
            if HorsService() then return GV.bShowNamesHS and true or false end
            return GV.bShowNames and true or false
        end,
        fcSet = function(b)
            if HorsService() then GV.bShowNamesHS = b else GV.bShowNames = b end
        end,
    })

    vFrame:AddRow(Act({
        key = "mesoigner", sLabel = "Me soigner",
        sDesc = "Te remet à 100 points de vie.",
        fcAction = function(vRow, v)
            Sam("sethp", LocalPlayer():SteamID(), 100)
            Done(vRow, v, "Tu es soigné.")
        end,
    }))

    if not HorsService() then
        vFrame:AddRow(Act({
            key = "couleur", sLabel = "Changer de couleur",
            sDesc = "Passe à la couleur suivante pour ton personnage en mode staff.",
            fcAction = function(vRow, v)
                SendAdmin(5)
                Done(vRow, v, "Couleur suivante.")
            end,
        }))
    end

    vFrame:AddRow(Act({
        key = "retourperso", sLabel = "Revenir à ma dernière position", sIcon = "arrowl", cIcon = C.Acc1,
        sDesc = "Après une téléportation (sur un joueur, sur un véhicule), te ramène là où tu étais.",
        fcAction = function(vRow, v)
            Sam("return")
            SAdmin.fMyTP = nil
            Done(vRow, v, "Tu es revenu à ta position.")
        end,
    }))

end

-- ---------------------------------------------------------------------------
-- Reports
-- ---------------------------------------------------------------------------
local function PaintTicketRow(iUid, vRow, w, h, bSel)

    local C = Col()
    local t = FindTicket(iUid)
    if not t then return end
    local cy = h / 2
    local x = Sunset:RX(14)

    -- Où il en est : « EN ATTENTE » en rouge, ou le staff qui l'a pris en vert
    local bWait = not t.bTaken
    local pw, ph = Sunset:RX(96), Sunset:RY(22)
    draw.RoundedBox(Sunset:RY(4), x, math.floor(cy - ph / 2), pw, ph, bWait and cRedFull or (bSel and cOkBg or cGreenL))
    local sStatus = bWait and "EN ATTENTE" or Upper(TakerName(t))
    draw.SimpleText(Fit(sStatus, Font("Bold", 13), pw - Sunset:RX(10)), Font("Bold", 13), x + pw / 2, cy, bWait and C.White or (bSel and cGreenDark or C.Green), 1, 1)
    x = x + pw + Sunset:RX(12)

    draw.SimpleText("#" .. iUid, Font("Bold", 15), x, cy, bSel and cIdSel or C.Acc1, 0, 1)
    surface.SetFont(Font("Bold", 15))
    x = x + math.max(surface.GetTextSize("#" .. iUid), Sunset:RX(36)) + Sunset:RX(10)

    -- Depuis combien de temps, à droite
    local xRight = w - Sunset:RX(14)
    local sAge = Ago(os.time() - (t.iTime or os.time()))
    surface.SetFont(Font("Medium", 14))
    local aw = surface.GetTextSize(sAge)
    draw.SimpleText(sAge, Font("Medium", 14), xRight, cy, bSel and C.MutedSel or C.Muted, 2, 1)
    xRight = xRight - aw - Sunset:RX(12)

    local p = TicketVictim(t)
    draw.SimpleText(Fit(p and p:Nick() or "Joueur déconnecté", Font("Medium", 18), xRight - x), Font("Medium", 18), x, cy - Sunset:RY(1), bSel and C.TxtSel or (p and C.Txt or C.Muted), 0, 1)

end

BuildReports = function(vFrame)

    vFrame:SetPath({ "Admin", "Reports" })

    vFrame:AddRow({
        key = "cacher", sType = "toggle", sLabel = "Cacher les reports pris en charge",
        fcGet = function() return SAdmin.GlobalVars.bHideTakenTickets and true or false end,
        fcSet = function(b, _, v)
            SAdmin.GlobalVars.bHideTakenTickets = b
            v:RefreshPage()
        end,
    })

    -- Le plus ancien en haut (ordre d'arrivée)
    local tList = {}
    for _, t in ipairs(SAdmin:GetTicketsList()) do
        if not (SAdmin.GlobalVars.bHideTakenTickets and t.bTaken) then tList[#tList + 1] = t end
    end

    vFrame:AddSeparator(#tList == 0 and "Aucun report" or Plural(#tList, "report", "reports"))

    for _, t in ipairs(tList) do
        local iUid = t.iTicketId
        vFrame:AddRow({
            key = "t" .. iUid, iTall = Sunset:RY(44),
            fcPaint = function(vRow, w, h, bSel) PaintTicketRow(iUid, vRow, w, h, bSel) end,
            fcSide = function(w, h) return PaintTicketSide(iUid, w, true) end,
            sEnterLabel = function()
                local t2 = FindTicket(iUid)
                if not t2 then return "Valider" end
                if not t2.bTaken then return "Prendre" end
                return t2.pAdmin == LocalPlayer() and "Ouvrir" or "Valider"
            end,
            sRightLabel = "Actions",
            sDesc = function()
                local t2 = FindTicket(iUid)
                if t2 and t2.bTaken and t2.pAdmin ~= LocalPlayer() then
                    return ("Pris par %s : tu peux voir ses actions avec la flèche droite."):format(TakerName(t2))
                end
                return "Le plus ancien est en haut. Entrée pour le prendre, flèche droite pour ses actions."
            end,
            fcAction = function(vRow, v) TakeOrOpen(v, iUid) end,
            fcRight = function(vRow, v) OpenTicket(v, iUid) end,
        })
    end

end

BuildTicket = function(vFrame, iUid)

    local C = Col()
    local t = FindTicket(iUid)
    local p = TicketVictim(t)
    vFrame:SetPath({ "Reports", "#" .. iUid .. (p and (" " .. p:Nick()) or "") })
    vFrame.fcSide = function(w, h) return PaintTicketSide(iUid, w, false) end

    -- Report clôturé (par toi ou un autre) : retour à la liste
    vFrame.fcPageThink = function(v)
        if FindTicket(iUid) then return end
        v:Back()
        if IsValid(v) then v:Flash("Le report #" .. iUid .. " est clôturé.", true) end
    end

    if not t then return end

    if not t.bTaken then
        vFrame:AddRow({
            key = "prendre", sLabel = "Prendre en charge ce report", cColor = C.Acc1,
            sDesc = "Le report passe à ton nom. Ensuite, « Salle admin » vous emmène tous les deux en salle admin.",
            fcAction = function(vRow, v)
                local _, i = FindTicket(iUid)
                if i then SendReport(1, i) end
            end,
        })
    elseif t.pAdmin == LocalPlayer() then
        vFrame:AddRow({
            key = "cloturer", sLabel = "Clôturer ce report", cColor = C.Green, bConfirm = true,
            sConfirm = "Appuie encore sur Entrée pour clôturer le report.",
            sDesc = "À faire une fois le problème réglé : le joueur est prévenu.",
            fcAction = function(vRow, v)
                local _, i = FindTicket(iUid)
                if i then SendReport(2, i) end
            end,
        })
    else
        vFrame:AddRow({ key = "pris", sType = "info", sLabel = "Pris en charge par", fcValue = TakerName(t), cValue = C.Green })
    end

    if not p then
        vFrame:AddRow({ key = "parti", sType = "info", sLabel = "L'auteur s'est déconnecté", cColor = C.Muted })
        return
    end

    vFrame:AddSeparator("Actions rapides")
    AddTeleportRows(vFrame, p)
    AddCareRows(vFrame, p)

    vFrame:AddSeparator("Plus")
    vFrame:AddRow({
        key = "gerer", sLabel = "Gérer le joueur", bChevron = true,
        sDesc = "Spectate, kick, ban et casier de " .. p:Nick() .. ".",
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })

end

-- ---------------------------------------------------------------------------
-- Joueurs
-- ---------------------------------------------------------------------------
local function MatchPlayer(p, q)
    if q == "" then return true end
    local ql = string.lower(q)
    if string.find(string.lower(p:Nick()), ql, 1, true) then return true end
    if string.sub(tostring(p:UserID()), 1, #q) == q then return true end
    if string.find(string.lower(p:SteamID()), ql, 1, true) then return true end
    return p:SteamID64() == q
end

local function PaintPlayerRow(p, w, h, bSel)

    local C = Col()
    local cy = h / 2
    if not IsValid(p) then
        draw.SimpleText("Joueur déconnecté", Font("Medium", 18), Sunset:RX(14), cy, C.Muted, 0, 1)
        return
    end

    local x = Sunset:RX(14)
    draw.SimpleText("#" .. p:UserID(), Font("Bold", 15), x, cy, bSel and cIdSel or C.Acc1, 0, 1)
    x = x + Sunset:RX(48)

    -- À droite : temps de session, pastilles
    local xRight = w - Sunset:RX(14)
    local sTime = SessionTime(p)
    if sTime ~= "" then
        surface.SetFont(Font("Medium", 14))
        local tw = surface.GetTextSize(sTime)
        draw.SimpleText(sTime, Font("Medium", 14), xRight, cy, bSel and C.MutedSel or C.Muted, 2, 1)
        xRight = xRight - tw - Sunset:RX(10)
    end
    if IsNew(p) then
        xRight = xRight - Sunset.GTAPill("NOUVEAU", xRight, cy, cGoldL, bSel and cIdSel or C.Acc1) - Sunset:RX(6)
    end
    if IsStaff(p) then
        xRight = xRight - Sunset.GTAPill(p:IsInAdminMod() and "STAFF" or "STAFF HS", xRight, cy, cRedL, bSel and cRedDark or C.Red) - Sunset:RX(6)
    end

    -- Nom, puis métier (avec sa couleur) et distance
    local iMax = xRight - x - Sunset:RX(4)
    draw.SimpleText(Fit(p:Nick(), Font("Medium", 18), iMax), Font("Medium", 18), x, cy - Sunset:RY(9), bSel and C.TxtSel or C.Txt, 0, 1)
    local sJob, cJob = JobOf(p)
    local r = Sunset:RY(4)
    local sy = cy + Sunset:RY(11)
    draw.RoundedBox(r, x, sy - r, r * 2, r * 2, cJob)
    local sSub = sJob
    if bSel and p ~= LocalPlayer() then sSub = sSub .. " · à " .. Distance(p) end
    draw.SimpleText(Fit(sSub, Font("Medium", 14), iMax - r * 2 - Sunset:RX(6)), Font("Medium", 14), x + r * 2 + Sunset:RX(6), sy, bSel and C.MutedSel or C.Muted, 0, 1)

end

local function AddPlayerRow(vFrame, p)
    return vFrame:AddRow({
        key = "p" .. p:UserID(), iTall = Sunset:RY(46),
        fcPaint = function(vRow, w, h, bSel) PaintPlayerRow(p, w, h, bSel) end,
        fcDisabled = function() return not IsValid(p) end,
        sDesc = function()
            if not IsValid(p) then return "Ce joueur s'est déconnecté." end
            return ("Entrée pour gérer %s."):format(p:Nick())
        end,
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })
end

BuildPlayers = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Joueurs" })
    local sQuery = SAdmin.sSearch or ""

    vFrame:AddRow({
        key = "chercher",
        sLabel = function()
            local q = SAdmin.sSearch or ""
            return q == "" and "Rechercher un joueur" or ("Recherche : " .. q)
        end,
        sIcon = "msg", cIcon = C.Acc1, sHint = "Nom ou ID", sEnterLabel = "Taper",
        sDesc = "Entrée ouvre une case pour taper un nom, un ID ou un SteamID. La liste se met à jour pendant que tu tapes.",
        fcAction = function(vRow, v)
            OpenTextBox(v, "Rechercher un joueur", "Nom, ID ou SteamID", SAdmin.sSearch,
                function(s)
                    SAdmin.sSearch = s
                    if IsValid(v) then v:RefreshPage() end
                end,
                function(s)
                    SAdmin.sSearch = s
                    if not IsValid(v) then return end
                    v:RefreshPage()
                    -- Entrée : on se place sur le premier joueur trouvé
                    if v.sFirstPlayerKey then v:SelectByKey(v.sFirstPlayerKey) end
                end)
        end,
    })

    if sQuery ~= "" then
        vFrame:AddRow({
            key = "effacer", sLabel = "Effacer la recherche",
            fcAction = function(vRow, v)
                SAdmin.sSearch = ""
                v:RefreshPage()
            end,
        })
    end

    vFrame:AddRow({
        key = "pres", sType = "toggle", sLabel = "Près de moi seulement",
        sDesc = "Seulement les joueurs à moins de " .. Meters(math.sqrt(SAdmin.Config.DistanceConfig["AdminMenu"]["playerzone"])) .. " de toi.",
        fcGet = function() return SAdmin.GlobalVars.bGetPlayersZone and true or false end,
        fcSet = function(b, _, v)
            SAdmin.GlobalVars.bGetPlayersZone = b
            v:RefreshPage()
        end,
    })

    vFrame:AddRow({
        key = "tri", sType = "choice", sLabel = "Trier par",
        tChoices = { { "ID", 1 }, { "Distance", 2 }, { "Nouveaux d'abord", 3 } },
        fcGet = function() return SAdmin.GlobalVars.iSortPlayers or 1 end,
        fcSet = function(i, _, v)
            SAdmin.GlobalVars.iSortPlayers = i
            v:RefreshPage()
        end,
    })

    -- Filtre et tri
    local vMe = LocalPlayer():GetPos()
    local fNear = SAdmin.Config.DistanceConfig["AdminMenu"]["playerzone"]
    local tList = {}
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and MatchPlayer(p, sQuery)
            and not (SAdmin.GlobalVars.bGetPlayersZone and p:GetPos():DistToSqr(vMe) > fNear) then
            tList[#tList + 1] = p
        end
    end

    local iSort = SAdmin.GlobalVars.iSortPlayers or 1
    if iSort == 2 then
        local tDist = {}
        for _, p in ipairs(tList) do tDist[p] = p:GetPos():DistToSqr(vMe) end
        table.sort(tList, function(a, b) return tDist[a] < tDist[b] end)
    elseif iSort == 3 then
        local tTime = {}
        for _, p in ipairs(tList) do tTime[p] = PlayTime(p) end
        table.sort(tList, function(a, b) return tTime[a] < tTime[b] end)
    else
        table.sort(tList, function(a, b) return a:UserID() < b:UserID() end)
    end

    local bFilter = sQuery ~= "" or SAdmin.GlobalVars.bGetPlayersZone
    vFrame:AddSeparator(bFilter and Plural(#tList, "joueur trouvé", "joueurs trouvés") or Plural(#tList, "joueur", "joueurs"))

    vFrame.sFirstPlayerKey = tList[1] and ("p" .. tList[1]:UserID()) or nil
    for _, p in ipairs(tList) do AddPlayerRow(vFrame, p) end

    if #tList == 0 then
        vFrame:AddRow({ key = "aucun", sType = "info", sLabel = "Aucun joueur ne correspond.", cColor = C.Muted })
    end

    -- Arrivées et départs : la liste se recharge seule
    local iCount = player.GetCount()
    vFrame.fcPageThink = function(v)
        if player.GetCount() ~= iCount then
            iCount = player.GetCount()
            v:RefreshPage()
        end
    end

end

-- ---------------------------------------------------------------------------
-- Un joueur
-- ---------------------------------------------------------------------------
BuildPlayer = function(vFrame, p)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end

    vFrame:SetPath({ "Joueurs", p:Nick() .. " #" .. p:UserID() })
    vFrame.fcSide = function(w, h) return PaintPlayerCard(p, w) end

    vFrame:AddSeparator("Téléportation")
    AddTeleportRows(vFrame, p)

    vFrame:AddSeparator("Modération")

    vFrame:AddRow({
        key = "spectate", sLabel = "Spectate",
        sDesc = "Regarder le joueur sans être vu.",
        fcAction = function(vRow, v)
            if IsValid(p) then RunConsoleCommand("fspectate", p:SteamID()) end
        end,
    })

    PageRow(vFrame, {
        key = "kick", sLabel = "Kick",
        sDesc = "Expulser le joueur du serveur, avec une raison.",
    }, "kick", (function()
        local tForm = { sReason = "" }
        return function(v) BuildKick(v, p, tForm) end
    end)())

    PageRow(vFrame, {
        key = "ban", sLabel = "Bannir", cColor = C.Red,
        sDesc = "Bannir le joueur : tu choisis la durée et la raison.",
    }, "ban", (function()
        local tForm = { sReason = "", sLen = "1d" }
        return function(v) BuildBan(v, p, tForm) end
    end)())

    local sid64, sNick = p:SteamID64(), p:Nick()
    PageRow(vFrame, {
        key = "casier", sLabel = "Casier admin",
        fcPills = function()
            local tData = GetCasier(sid64)
            if not tData then return end
            return {
                { Plural(#tData.jails, "jail", "jails"), cJailBg, cJailFg },
                { Plural(#tData.bans, "ban", "bans"), cBanBg, cRedDark },
            }
        end,
        sHint = function()
            if not CasierAvailable() then return "Indisponible" end
            if not GetCasier(sid64) then return "Chargement..." end
        end,
        sDesc = "Tous ses jails et bans, avec la raison, le staff et la durée.",
    }, "casier", function(v) BuildCasier(v, sid64, sNick) end)

    vFrame:AddSeparator("Personnage")
    AddCareRows(vFrame, p)

    if LocalPlayer():IsSuperAdmin() then
        vFrame:AddRow({
            key = "inventaire", sLabel = "Voir les inventaires",
            sDesc = "Ouvre le menu admin d'ItemStore.",
            fcAction = function() RunConsoleCommand("itemstore_admin") end,
        })
    end

end

-- Raison à taper (kick et ban)
local function ReasonRow(vFrame, tForm, sDesc)
    vFrame:AddRow({
        key = "raison",
        sLabel = function() return tForm.sReason == "" and "Raison : à écrire" or ("Raison : " .. tForm.sReason) end,
        cColor = function() return tForm.sReason == "" and Col().Acc1 or nil end,
        sEnterLabel = "Taper", sDesc = sDesc,
        fcAction = function(vRow, v)
            OpenTextBox(v, "Raison", "Ce qui s'est passé", tForm.sReason, nil, function(s)
                tForm.sReason = s
                if IsValid(v) then
                    v:RefreshPage()
                    v:MoveSelection(1)
                end
            end)
        end,
    })
end

BuildKick = function(vFrame, p, tForm)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end
    vFrame:SetPath({ p:Nick(), "Kick" })

    ReasonRow(vFrame, tForm, "Entrée ouvre une case pour écrire la raison. Le joueur la voit en étant expulsé.")

    vFrame:AddRow({
        key = "go", sLabel = "Expulser " .. p:Nick(), cColor = C.Red, bConfirm = true,
        sConfirm = "Appuie encore sur Entrée pour expulser " .. p:Nick() .. ".",
        fcDisabled = function() return tForm.sReason == "" end,
        sDesc = function() return tForm.sReason == "" and "Écris d'abord une raison." or "Expulse le joueur du serveur. Il peut revenir tout de suite." end,
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            RunConsoleCommand("sam", "kick", p:SteamID64(), tForm.sReason)
            v:Back()
            v:Flash("Kick envoyé.", true)
        end,
    })

end

BuildBan = function(vFrame, p, tForm)

    local C = Col()
    vFrame.fcPageThink = BackIfGone(p)
    if not IsValid(p) then return end
    vFrame:SetPath({ p:Nick(), "Bannir" })

    local tLengths = {
        { "1 heure", "1h" }, { "6 heures", "6h" }, { "1 jour", "1d" }, { "3 jours", "3d" },
        { "1 semaine", "1w" }, { "1 mois", "1mo" }, { "Définitif", "0" },
    }
    local function LengthName()
        for _, c in ipairs(tLengths) do if c[2] == tForm.sLen then return c[1] end end
        return tForm.sLen
    end

    vFrame:AddRow({
        key = "duree", sType = "choice", sLabel = "Durée", tChoices = tLengths,
        sDesc = "Choisis la durée avec les flèches gauche et droite.",
        fcGet = function() return tForm.sLen end,
        fcSet = function(s) tForm.sLen = s end,
    })

    ReasonRow(vFrame, tForm, "Entrée ouvre une case pour écrire la raison. Elle est gardée dans son casier.")

    vFrame:AddRow({
        key = "go", sLabel = "Bannir " .. p:Nick(), cColor = C.Red, bConfirm = true,
        sConfirm = function() return ("Appuie encore sur Entrée pour bannir %s (%s)."):format(IsValid(p) and p:Nick() or "le joueur", string.lower(LengthName())) end,
        fcDisabled = function() return tForm.sReason == "" end,
        sDesc = function()
            if tForm.sReason == "" then return "Écris d'abord une raison." end
            return ("Bannit le joueur pour : %s."):format(string.lower(LengthName()))
        end,
        fcAction = function(vRow, v)
            if not IsValid(p) then return end
            RunConsoleCommand("sam", "ban", p:SteamID64(), tForm.sLen, tForm.sReason)
            v:Back()
            v:Flash("Ban envoyé.", true)
        end,
    })

end

-- ---------------------------------------------------------------------------
-- Casier admin
-- ---------------------------------------------------------------------------
BuildCasier = function(vFrame, sid64, sNick)

    local C = Col()
    vFrame:SetPath({ sNick, "Casier" })

    if not CasierAvailable() then
        vFrame:AddRow({ key = "indispo", sType = "info", sLabel = "Casier indisponible (sunseteasy_log absent)", cColor = C.Muted })
        return
    end

    local tData = GetCasier(sid64)
    if not tData then
        vFrame:AddRow({ key = "charge", sType = "info", sLabel = "Chargement du casier...", cColor = C.Muted })
        vFrame.fcPageThink = function(v)
            if GetCasier(sid64) then v:RefreshPage() end
        end
        return
    end

    PageRow(vFrame, {
        key = "jails", sLabel = "Jails", sPill = Plural(#tData.jails, "jail", "jails"), cPill = cJailBg, cPillTxt = cJailFg,
        sDesc = "La liste de ses jails, du plus récent au plus ancien.",
    }, "jails", function(v) BuildCasierList(v, sid64, sNick, true) end)

    PageRow(vFrame, {
        key = "bans", sLabel = "Bans", sPill = Plural(#tData.bans, "ban", "bans"), cPill = cBanBg, cPillTxt = cRedDark,
        sDesc = "La liste de ses bans, du plus récent au plus ancien.",
    }, "bans", function(v) BuildCasierList(v, sid64, sNick, false) end)

end

BuildCasierList = function(vFrame, sid64, sNick, bJail)

    local C = Col()
    local tData = GetCasier(sid64) or { jails = {}, bans = {} }
    local tList = (bJail and tData.jails or tData.bans) or {}
    vFrame:SetPath({ sNick, bJail and "Jails" or "Bans" })

    if #tList == 0 then
        vFrame:AddSeparator(bJail and "Aucun jail" or "Aucun ban")
        vFrame:AddRow({ key = "vide", sType = "info", sLabel = "Rien dans le casier", cColor = C.Green })
        return
    end

    vFrame:AddSeparator(bJail and Plural(#tList, "jail", "jails") or Plural(#tList, "ban", "bans"))

    for i, e in ipairs(tList) do
        local sReason = (e.reason and e.reason ~= "") and e.reason or "Sans raison"
        vFrame:AddRow({
            key = i, sType = "info", sLabel = sReason,
            sSub = ("%s · %s"):format(tostring(e.date or "—"), tostring(e.admin or "?")),
            fcValue = tostring((bJail and e.dur or e.len) or ""), cValue = C.Red,
            sDesc = "Raison : " .. sReason,
        })
    end

end

-- ---------------------------------------------------------------------------
-- Véhicules
-- ---------------------------------------------------------------------------
BuildVehicles = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Véhicules" })
    local function NoVehicle() return not LocalPlayer():InVehicle() end

    vFrame:AddRow(Act({
        key = "reparer", sLabel = "Réparer le véhicule",
        fcDisabled = NoVehicle,
        sDesc = function() return NoVehicle() and "Monte dans un véhicule pour le réparer." or "Remet à neuf le véhicule dans lequel tu es assis." end,
        fcAction = function(vRow, v)
            SendAdmin(4)
            Done(vRow, v, "Demande envoyée.")
        end,
    }))

    vFrame:AddRow({
        key = "supprimer", sLabel = "Supprimer le véhicule", cColor = C.Red, bConfirm = true,
        sConfirm = "Appuie encore sur Entrée pour supprimer ce véhicule.",
        fcDisabled = NoVehicle,
        sDesc = function() return NoVehicle() and "Monte dans un véhicule pour le supprimer." or "Supprime le véhicule dans lequel tu es assis." end,
        fcAction = function(vRow, v)
            SendAdmin(3)
            v:Flash("Demande envoyée.", true)
        end,
    })

end

-- ---------------------------------------------------------------------------
-- Staff en service
-- ---------------------------------------------------------------------------
local function AddStaffRow(vFrame, p)
    vFrame:AddRow({
        key = "s" .. p:UserID(), bChevron = true,
        sLabel = function() return IsValid(p) and p:Nick() or "Déconnecté" end,
        sSub = function() return IsValid(p) and GradeName(p) or "" end,
        sPill = function() return IsValid(p) and p:IsAdminModAFK() and "AFK" or nil end,
        cPill = cGoldL, cPillTxt = Col().Acc1,
        sHint = function() return (IsValid(p) and p ~= LocalPlayer()) and Distance(p) or nil end,
        fcDisabled = function() return not IsValid(p) end,
        fcAction = function(vRow, v) OpenPlayer(v, p) end,
    })
end

BuildStaffList = function(vFrame)

    local C = Col()
    vFrame:SetPath({ "Admin", "Staff en service" })

    local tOn, tOff = {}, {}
    for _, p in ipairs(SAdmin:GetAdminsPlayersList()) do
        if p:IsInAdminMod() then tOn[#tOn + 1] = p else tOff[#tOff + 1] = p end
    end

    vFrame:AddSeparator(("En service (%i)"):format(#tOn))
    for _, p in ipairs(tOn) do AddStaffRow(vFrame, p) end
    if #tOn == 0 then
        vFrame:AddRow({ key = "personne", sType = "info", sLabel = "Personne en service", cColor = C.Muted })
    end

    if #tOff > 0 then
        vFrame:AddSeparator(("Hors service (%i)"):format(#tOff))
        for _, p in ipairs(tOff) do AddStaffRow(vFrame, p) end
    end

    -- Un staff entre ou sort de service : la liste se recharge
    local iOn, iAll, fNext = #tOn, #tOn + #tOff, 0
    vFrame.fcPageThink = function(v)
        if CurTime() < fNext then return end
        fNext = CurTime() + 1
        local nOn, nAll = SAdmin:GetAdminModPlayers(), SAdmin:GetAdminsPlayers()
        if nOn ~= iOn or nAll ~= iAll then v:RefreshPage() end
    end

end

-- ---------------------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------------------

-- Gardé à la fermeture pour rouvrir au même endroit (pages du staff en service,
-- ou d'un superadmin, qui a tout le menu même hors staffmod)
local function SaveState(vFrame)
    if not vFrame.bIsAdmin and not LocalPlayer():IsAdminMenuFree() then
        SAdmin.tMenuState = nil
        return
    end
    local t = vFrame:GetState()
    if t then t.fTime = CurTime() end
    SAdmin.tMenuState = t
end

function SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)

    -- F7 sur le menu staff déjà ouvert : il se ferme (comme F6 pour le menu joueur)
    local vOld = Sunset.vGTAMenu
    if not bNoAnim and IsValid(vOld) and vOld.bStaffMenu then
        return vOld:CustomRemove()
    end

    -- L'ancien menu est retiré à la création du nouveau (et garde sa page)
    local vFrame = vgui.Create("Sunset:GTAMenu")
    vFrame.bStaffMenu = true
    vFrame.bIsAdmin = bIsAdmin and true or false
    vFrame:SetSize(Sunset:RX(480), Sunset:RY(400))
    vFrame:SetPos(Sunset:RX(50), Sunset:RY(50))
    if not bNoAnim then vFrame:ActiveOpenAnim(true, 0.3) end
    vFrame:ActiveCloseAnim(true)
    vFrame:SetCloseKey("F7")
    vFrame:SetChip("Staff", Col().Red)
    vFrame.fcOnRemove = SaveState

    -- Rouvert dans les 5 minutes : même page, même ligne
    local t = SAdmin.tMenuState
    if (vFrame.bIsAdmin or LocalPlayer():IsAdminMenuFree()) and t and t.tPage and (bNoAnim or CurTime() - (t.fTime or 0) < 300) then
        vFrame:SetState(t)
    else
        vFrame:SetPage("main", BuildMain)
    end

    Sunset.vGTAMenu = vFrame
    return vFrame

end

-- Menu staff ouvert : on repart de l'accueil, ligne « Reports »
local function GoReports(vFrame)
    local tFlash = vFrame.tFlash
    vFrame.bIsAdmin = LocalPlayer():IsInAdminMod()   -- un superadmin peut le faire hors staffmod
    vFrame.tStack = {}
    vFrame:SetPage("main", BuildMain)
    vFrame:SelectByKey("reports")
    vFrame:OpenPage("reports", BuildReports)
    vFrame.tFlash = tFlash
end

-- Après la clôture d'un report
function SAdmin:ShowReportMenu(bIsAdmin, vFrame)
    if not IsValid(vFrame) or not vFrame.bStaffMenu then return end
    GoReports(vFrame)
end

-- Après la prise d'un report (iIndex = sa place dans la liste du serveur)
function SAdmin:ShowTicketMenu(bIsAdmin, vFrame, iIndex)
    if not IsValid(vFrame) or not vFrame.bStaffMenu then return end
    local t = SAdmin:GetTicketsList()[iIndex]
    if not t then return end
    GoReports(vFrame)
    vFrame:SelectByKey("t" .. t.iTicketId)
    OpenTicket(vFrame, t.iTicketId)
end

-- ---------------------------------------------------------------------------
-- Nouvelle liste de reports : alerte et mise à jour du menu
-- ---------------------------------------------------------------------------
local tToast

function SAdmin:OnTicketsUpdated(tOld)

    -- Alerte pour les reports qu'on ne connaissait pas (pas à la 1re liste reçue)
    if SAdmin.bTicketsSynced then
        local tKnown = {}
        for _, t in ipairs(tOld or {}) do tKnown[t.iTicketId] = true end
        for _, t in ipairs(self:GetTicketsList()) do
            if not tKnown[t.iTicketId] and not t.bTaken then
                tToast = { iUid = t.iTicketId, sVictimId = t.sVictimId, sReason = tostring(t.sReason or ""), fStart = CurTime() }
            end
        end
    end
    SAdmin.bTicketsSynced = true

    -- Accueil, liste des reports ou page d'un report : on recharge (même ligne)
    local v = Sunset.vGTAMenu
    if IsValid(v) and v.bStaffMenu and v.tCurPage then
        local sId = v.tCurPage.sId
        if sId == "main" or string.sub(sId, 1, 6) == "report" then v:RefreshPage() end
    end

end

-- Encadré en haut à droite de l'écran (staff en service), 8 secondes
hook.Add("HUDPaint", "SAdmin:AlerteReport", function()

    if not tToast then return end
    local fAge = CurTime() - tToast.fStart
    if fAge > 8 then
        tToast = nil
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsInAdminMod() then return end
    local C = Col()
    if not C then return end

    surface.SetAlphaMultiplier(math.Clamp(math.min(fAge * 4, (8 - fAge) * 2), 0, 1))

    local w = Sunset:RX(360)
    local x, y = ScrW() - w - Sunset:RX(16), Sunset:RY(120)
    local pad, ic = Sunset:RX(14), Sunset:RY(34)
    local tx = x + pad * 2 + ic

    local p = player.GetBySteamID64(tToast.sVictimId)
    local sWho = IsValid(p) and p:Nick() or "Un joueur"
    local tLines = Wrap(sWho .. " : « " .. tToast.sReason .. " »", Font("Medium", 14), w - (tx - x) - pad, 2)
    local h = Sunset:RY(44) + #tLines * Sunset:RY(17) + Sunset:RY(24)

    draw.RoundedBox(0, x, y, w, h, C.Block)
    surface.SetDrawColor(cToastLine)
    surface.DrawOutlinedRect(x, y, w, h, 1)

    draw.RoundedBox(Sunset:RY(6), x + pad, y + pad, ic, ic, cRedL)
    if SunsetUI and SunsetUI.IconMat and SunsetUI.IconMat("alert") then
        SunsetUI.DrawIconC("alert", x + pad + ic / 2, y + pad + ic / 2, Sunset:RY(18), C.Red)
    end

    draw.SimpleText("Nouveau report #" .. tToast.iUid, Font("Bold", 15), tx, y + Sunset:RY(24), C.Txt, 0, 1)
    local ly = y + Sunset:RY(44)
    for _, s in ipairs(tLines) do
        draw.SimpleText(s, Font("Medium", 14), tx, ly, cSoft, 0, 1)
        ly = ly + Sunset:RY(17)
    end
    draw.SimpleText("F7 puis Reports pour le prendre", Font("Medium", 14), tx, ly + Sunset:RY(4), C.Muted, 0, 1)

    surface.SetAlphaMultiplier(1)

end)

-- ---------------------------------------------------------------------------
-- Fenêtre « Ouvrir un ticket » (joueurs : /report sans texte)
-- ---------------------------------------------------------------------------
function SAdmin:OpenTicketMenu()

    -- Même style que les menus F6 / F7 (Sunset:GTAPrompt, dans cl_gtamenu.lua).
    -- Ouverte par F6 › « Ouvrir un ticket » et par /report tout seul dans le chat.
    if not Sunset.GTAPrompt then return end

    Sunset:GTAPrompt({
        sTitle       = "Ouvrir un ticket",
        sQuestion    = "Explique ton problème en une phrase",
        sHelp        = "Un joueur, un bug, une question : un staff te répond.",
        sPlaceholder = "Ex. : on m'a tué sans raison au garage",
        sInfo        = "Un seul ticket à la fois. Tu seras prévenu quand un staff le prendra en charge.",
        sEmpty       = "Écris d'abord ton problème, puis appuie sur Entrée.",
        iMaxLen      = 100,
        fcDone = function(sText)
            -- Envoyé comme « /report message » dans le chat (le serveur crée le ticket).
            -- RunConsoleCommand : un « ; » dans le message ne lance pas d'autre commande.
            sText = string.gsub(sText, '"', "'")
            -- Le chat coupe vers 126 octets (accents = 2 octets) : on garde de la marge
            while #sText > 116 do sText = string.sub(sText, 1, LastCharStart(sText) - 1) end
            RunConsoleCommand("say", "/report " .. sText)
        end,
    })

end
]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/client/cl_network.lua",[=[
-- F7 (ou mode staff changé) : ouvre le menu staff, ou le ferme s'il est déjà
-- ouvert (cf. SAdmin:OpenAdminMenu)
net.Receive("SAdmin:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local bIsAdmin = net.ReadBool()
        local bNoAnim = (net.ReadBool() or false)

        SAdmin:OpenAdminMenu(bIsAdmin, bNoAnim)

    elseif iAction == 2 then
        SAdmin:OpenTicketMenu()
    end

end)

-- Liste des reports (envoyée au staff à chaque report créé, pris ou clôturé)
SAdmin.tTickets = SAdmin.tTickets or {}
net.Receive("SAdmin:SyncInfos", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local tOld = SAdmin.tTickets
        local tTickets = net.ReadTable()
        SAdmin.tTickets = (tTickets or {})
        SAdmin:OnTicketsUpdated(tOld)

    elseif iAction == 2 then
        SAdmin:ShowReportMenu(true, Sunset.vGTAMenu)
    elseif iAction == 3 then
        SAdmin:ShowTicketMenu(true, Sunset.vGTAMenu, net.ReadUInt(16))
    end

end)
]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/client/cl_salles.lua",[=[
--[[
    Lumière des salles admin. Sous le terrain, la map n'a aucune lumière (ambiance ~0 dans la BSP) :
    sans ça, la salle, les joueurs et l'arme en main seraient noirs. On impose donc une lumière
    (SAdmin.Config.SalleLumiere) à la salle elle-même (entités/sunset_salle_admin.lua) et, quand la
    caméra est dans une salle, à tous les modèles dessinés (joueurs, armes, mains).
]]

local iProfondeur = 0
local eSalleVue                     -- salle qui contient la caméra, recalculée à chaque image
local COTES = { BOX_FRONT, BOX_BACK, BOX_RIGHT, BOX_LEFT }

local function Lampes(eSalle)
    -- SUNSET PERF 22/12/2026 : clé (4 objets et chaînes) recalculée 1 fois par seconde au lieu de chaque dessin
    local fNow = CurTime()
    if eSalle.SAdminLampes and fNow < (eSalle.SAdminLampesT or 0) then return eSalle.SAdminLampes end
    eSalle.SAdminLampesT = fNow + 1

    local c = SAdmin.Config.SalleLumiere
    local cle = tostring(eSalle:GetPos()) .. tostring(eSalle:GetAngles())
    if eSalle.SAdminLampesCle ~= cle then
        local t = {}
        for k, l in ipairs(c.Lampes or {}) do
            t[k] = {
                type = MATERIAL_LIGHT_POINT,
                color = l.couleur,
                pos = SAdmin:SalleVersMonde(eSalle, l.pos.x, l.pos.y, SAdmin.SalleGeo.Sol + l.pos.z),
                fiftyPercentDistance = l.demi,
                zeroPercentDistance = l.zero,
            }
        end
        eSalle.SAdminLampes, eSalle.SAdminLampesCle = t, cle
    end
    return eSalle.SAdminLampes
end

local function Appliquer(eSalle)
    local c = SAdmin.Config.SalleLumiere
    render.SuppressEngineLighting(true)
    render.SetModelLighting(BOX_TOP, c.Haut.x, c.Haut.y, c.Haut.z)
    render.SetModelLighting(BOX_BOTTOM, c.Bas.x, c.Bas.y, c.Bas.z)
    for _, b in ipairs(COTES) do
        render.SetModelLighting(b, c.Cotes.x, c.Cotes.y, c.Cotes.z)
    end
    render.SetLocalModelLights(Lampes(eSalle))
end

function SAdmin:SalleEclairer(eSalle)
    iProfondeur = iProfondeur + 1
    Appliquer(eSalle)
end

function SAdmin:SalleFinir()
    iProfondeur = iProfondeur - 1
    if iProfondeur > 0 then
        if IsValid(eSalleVue) then Appliquer(eSalleVue) end    -- on revient à la lumière de la salle vue
        return
    end
    iProfondeur = 0
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

local tPasse = {}

-- Sécurité : rien ne reste allumé d'une image à l'autre (ex. un autre addon a sauté un Post*)
hook.Add("PreRender", "SAdmin:Salles", function()
    tPasse.opaque, tPasse.translucide, tPasse.vm, tPasse.mains = nil, nil, nil, nil
    if iProfondeur > 0 then
        iProfondeur = 1
        SAdmin:SalleFinir()
    end
end)
local function Debut(sPasse, bSkybox, b3DSky)
    if bSkybox or b3DSky then return end
    local _, e = SAdmin:SalleDePos(EyePos())
    eSalleVue = e
    if e then
        SAdmin:SalleEclairer(e)
        tPasse[sPasse] = true
    end
end
local function Fin(sPasse)
    if tPasse[sPasse] then
        tPasse[sPasse] = nil
        SAdmin:SalleFinir()
    end
end

hook.Add("PreDrawOpaqueRenderables", "SAdmin:Salles", function(_, bSkybox, b3DSky) Debut("opaque", bSkybox, b3DSky) end)
hook.Add("PostDrawOpaqueRenderables", "SAdmin:Salles", function() Fin("opaque") end)
hook.Add("PreDrawTranslucentRenderables", "SAdmin:Salles", function(_, bSkybox, b3DSky) Debut("translucide", bSkybox, b3DSky) end)
hook.Add("PostDrawTranslucentRenderables", "SAdmin:Salles", function() Fin("translucide") end)

-- Un autre addon peut avoir remis la lumière du moteur : on la réimpose avant chaque joueur
hook.Add("PrePlayerDraw", "SAdmin:Salles", function()
    if iProfondeur > 0 and IsValid(eSalleVue) then Appliquer(eSalleVue) end
end)

-- Pas de neige ni de feuilles des saisons dans une salle (sunseteasy_saisons : SunsetSaisons:Dehors)
hook.Add("SunsetSaisons.Abrite", "SAdmin:Salles", function(vPos)
    if SAdmin:SalleDePos(vPos) then return true end
end)

-- Arme en main et mains (dessinées après la scène)
hook.Add("PreDrawViewModel", "SAdmin:Salles", function()
    if IsValid(eSalleVue) then SAdmin:SalleEclairer(eSalleVue); tPasse.vm = true end
end)
hook.Add("PostDrawViewModel", "SAdmin:Salles", function() Fin("vm") end)
hook.Add("PreDrawPlayerHands", "SAdmin:Salles", function()
    if IsValid(eSalleVue) then SAdmin:SalleEclairer(eSalleVue); tPasse.mains = true end
end)
hook.Add("PostDrawPlayerHands", "SAdmin:Salles", function() Fin("mains") end)
]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/sh_config.lua",[=[
SAdmin = SAdmin or {}
SAdmin.Config = SAdmin.Config or {}
 
-- Admin ranks configuration
SAdmin.Config.AdminRanks = {

    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true

}

-- Touch to open the admin menu
SAdmin.Config.OpenAdminMenuKey = KEY_F7

-- Distance configuration
SAdmin.Config.DistanceConfig = {

    ["PlayerHUD"] = {
        ["showId"] = 4500 ^ 2,
        ["showHUD"] = 4500 ^ 2
    },
    ["AdminMenu"] = {
        ["playerzone"] = 1500 ^ 2
    }

}

-- Colors available for the staffs in mod
SAdmin.Config.ColorsStaffs = {

    [1] = Color(255, 229, 0),
    [2] = Color(255, 0, 0),
    [3] = Color(0, 119, 255),
    [4] = Color(0, 255, 0),
    [5] = Color(255, 0, 255),
    [6] = Color(0, 255, 255),
    [7] = Color(255, 255, 0),
    [8] = Color(255, 255, 255),
    [9] = Color(0, 0, 0)

}

-- Position of the admin mod HUD
SAdmin.Config.HUDPosition = {
    ["x"] = 1600,
    ["y"] = 960
}

-- Enable/Disable the collision between the admins and the players
SAdmin.Config.DisableCollisionPlayers = true

-- Enable/Disable the logs System (with bLogs)
SAdmin.Config.EnableLogsSystem = true

-- Enable/Disable the admin mod HUD
SAdmin.Config.EnableAdminModHUD = true

-- Enable the Wallhack HUD for the admin mod
SAdmin.Config.EnableWallhackHUD = true

-- Affiche un indicateur "NEW" à côté des pseudos des joueurs récents
-- (dans le wallhack HUD du staffmod)
SAdmin.Config.EnableNewPlayerTag = true

-- En dessous de ce temps de jeu TOTAL (en secondes), un joueur est marqué "NEW".
-- Le temps de jeu est lu depuis SAM (sam_get_play_time). Les bots sont
-- TOUJOURS marqués "NEW" (pratique pour tester sans vrais joueurs).
SAdmin.Config.NewPlayerTime = 24 * 60 * 60 -- 24 heures

-- Admin model set when the player is in the admin mod
SAdmin.Config.AdminModel = "models/player/anon/anon.mdl"

-- Position of the City center
SAdmin.Config.PosCityCenter = Vector(-4618.170898, -6289.580078, 72.031250)

-- Position of the admin zone
-- (ne sert plus que si les salles admin ci-dessous ne peuvent pas apparaître, ex. modèle absent)
SAdmin.Config.PosAdminZone = Vector(-800.504578, -3552.378906, 896.031250)

-- Salles admin (tribunal, models/props/sunset/salle_admin_v2.mdl), posées toutes seules au démarrage
-- et après un nettoyage de la map. Sous le terrain de rp_rockford_v2b, sur le sol en brush à z = -512 :
-- volume vérifié sur la BSP (aucun mur, clip, trigger ni displacement dans la salle, terrain au moins
-- 54 u au-dessus du sommet du dôme de ciel). Centres à ~1400 u l'un de l'autre : la voix (550 u) ne passe pas d'une
-- salle à l'autre, et sv_salles.lua coupe en plus la voix entre une salle et le reste de la map.
-- pos = origine du modèle (le centre de la salle est à +0.8 / +0.4, son sol 187.5 u plus bas).
SAdmin.Config.SallesAdmin = {
    { pos = Vector(2609.23, -1590.38, -309.5), ang = Angle(0, 0, 0) },
    { pos = Vector(1969.23, -2838.38, -309.5), ang = Angle(0, 0, 0) },
    { pos = Vector(1201.23, -1654.38, -309.5), ang = Angle(0, 0, 0) },
}

-- Lumière des salles : la map n'éclaire pas sous le terrain (noir complet), l'éclairage est donc
-- imposé côté client à la salle, aux joueurs et à l'arme en main quand on est dedans.
SAdmin.Config.SalleLumiere = {
    Haut = Vector(0.46, 0.48, 0.53),    -- lumière qui vient du plafond (valeurs linéaires, 1 = très fort)
    Cotes = Vector(0.27, 0.28, 0.32),
    Bas = Vector(0.13, 0.14, 0.17),
    -- lampes : x vers l'estrade du juge, z au-dessus du sol de la salle
    Lampes = {
        { pos = Vector(0, 0, 250), couleur = Vector(0.55, 0.58, 0.65), demi = 320, zero = 700 },
        { pos = Vector(285, 0, 190), couleur = Vector(0.35, 0.38, 0.45), demi = 220, zero = 450 },
    },
}

-- Enable/Disable the change of the player's model color
SAdmin.Config.ChangeModelColor = true

-- Hours who the coins system doesn't work
SAdmin.Config.HoursDontWork = {
    ["02"] = true,
    ["03"] = true,
    ["04"] = true,
    ["05"] = true,
    ["06"] = true,
    ["07"] = true,
    ["08"] = true,
    ["09"] = true,
    ["10"] = true,
    ["11"] = true,
    ["12"] = true
}

-- Amount of suncoins a administrator can win in staffmod
SAdmin.Config.AmountWinSuncoins = 10

-- Tickets de JOUEURS (différents) à prendre en charge pendant la période
-- pour toucher AmountWinSuncoins. En dessous : rien, le compteur repart à zéro.
SAdmin.Config.TicketsForCoins = 5

-- Time between every souncoins give to a administrator
-- (temps de service RÉEL : ni AFK, ni zone /afk, ni heures HoursDontWork)
SAdmin.Config.TimeBetweenGive = 60 * 60

-- AFK cumulé toléré sur une même période de TimeBetweenGive (en secondes).
-- Au-delà, la période en cours est perdue et le compteur repart de zéro.
-- Les minutes d'inactivité AVANT la détection AFK (AdminModAFKDelay) comptent
-- comme de l'AFK. 0 = aucune tolérance.
SAdmin.Config.MaxAFKPerPeriod = 10 * 60

-- Command to open a new report
SAdmin.Config.ReportCommand = {
    ["/report"] = true,
    ["/ticket"] = true,
    ["///"] = true
}

-- Limit of reports per time
SAdmin.Config.ReportLimit = 1

-- Used icons in the addon
SAdmin.Config.ImgurIcons = {
    ["sadmin_adminmod"] = "https://i.imgur.com/Nta6OYC.png"
}

--[[ ------------------------------------------------------------------------
    Blocage des pouvoirs administratifs HORS staffmod

    Tant qu'un membre du staff n'est pas en service (F7), il redevient un
    joueur normal : plus aucune commande SAM, plus de noclip, plus de physgun
    sur les joueurs, plus d'armes admin. Le but est d'empêcher l'utilisation
    des permissions pendant le RP.
------------------------------------------------------------------------- ]]

-- Active (ou non) tout le système de blocage
SAdmin.Config.EnableBlockPowersOutsideAdminMod = true

-- Durée minimale (en secondes) à passer en staffmod avant de pouvoir le
-- quitter : évite de se mettre en service le temps d'une action puis d'en
-- ressortir aussitôt. 0 pour désactiver. Les superadmins n'y sont pas soumis.
SAdmin.Config.MinAdminModDuration = 5 * 60

-- AFK en staffmod : au bout de ce temps sans aucune action (touche, souris,
-- chat), le staff passe AFK : suncoins staff gelés, avertissement à l'écran,
-- et son temps d'AFK (compté à partir de ce moment) part sur Discord dès
-- qu'il reprend, quitte le service ou se déconnecte. 0 pour désactiver.
SAdmin.Config.AdminModAFKDelay = 5 * 60

-- Rangs non soumis à la détection d'AFK (vide = tout le monde en staffmod)
SAdmin.Config.AdminModAFKExemptRanks = {}

-- Rangs qui ne sont JAMAIS bloqués. Les superadmins sont de toute façon
-- toujours dispensés (héritage des rangs SAM compris) : pour eux rien ne change.
SAdmin.Config.AdminModExemptRanks = {
    ["superadmin"] = true
}

-- Rangs bloqués EN PLUS des rangs staff de SAdmin.Config.AdminRanks.
-- À n'utiliser que pour un rang qui a des permissions admin SANS pouvoir
-- passer en staffmod : il perdra ces permissions en permanence.
SAdmin.Config.AdminModBlockedRanks = {}

-- Coupe aussi IsAdmin() hors staffmod. C'est ce qui bloque les pouvoirs des
-- addons qui ne passent PAS par les permissions SAM (noclip du gamemode,
-- armes admin d'autres addons, etc.).
-- À repasser en false si un addon se comporte mal pour le staff hors service.
SAdmin.Config.BlockIsAdminOutsideAdminMod = true

-- Commandes SAM laissées disponibles hors staffmod, même si elles sont
-- réservées au staff. Exemple : ["menu"] = true
-- (les commandes ouvertes à tous les joueurs ne sont jamais bloquées)
SAdmin.Config.CommandsAllowedOutsideAdminMod = {}

-- Permissions SAM laissées disponibles hors staffmod. Par défaut on laisse
-- passer ce qui sert à ÊTRE PRÉVENU : le staff doit pouvoir voir qu'on
-- l'appelle avant de se mettre en service.
SAdmin.Config.PermissionsAllowedOutsideAdminMod = {
    ["see_admin_chat"] = true,
    ["command_notify"] = true
}

-- Permissions bloquées hors staffmod EN PLUS de celles trouvées
-- automatiquement (toute permission SAM dont le rang minimum n'est pas
-- "user" est considérée comme un pouvoir de staff).
SAdmin.Config.PermissionsBlockedOutsideAdminMod = {}

-- Privilèges FAdmin (et privilèges CAMI auxquels FAdmin répond) laissés
-- disponibles hors staffmod. Même logique que plus haut : on garde ce qui
-- sert à être prévenu, pas ce qui sert à agir.
SAdmin.Config.FAdminPrivilegesAllowedOutsideAdminMod = {
    ["AdminChat"] = true,
    ["SeeAdmins"] = true,
    ["Message"] = true,
    ["MOTDPage"] = true,
    ["FAdminCredits"] = true
}

-- Privilèges bloqués SANS notification ni log. Certains addons vérifient un
-- privilège en boucle (FPP teste chaque prop touché) : inutile de spammer.
-- Tous les privilèges "FPP_*" sont déjà silencieux automatiquement.
SAdmin.Config.SilentPrivilegesOutsideAdminMod = {}

--[[ ------------------------------------------------------------------------
    Droits accordés au staff EN SERVICE

    Le staffmod est la seule source de vérité : en service, un rang de
    SAdmin.Config.AdminRanks a ces droits, quelle que soit la façon dont SAM,
    FAdmin ou gProtect sont configurés pour ce rang. Sans ça, chaque nouveau
    rang créé devait être déclaré à la main dans TROIS systèmes -- c'est
    exactement ce qui était arrivé aux rangs intermédiaires (seuls "modo" et
    "admin" pouvaient porter les props et les voitures des joueurs).
------------------------------------------------------------------------- ]]

-- Privilèges CAMI accordés en service (vérifications sans cible uniquement :
-- avec une cible, FAdmin doit garder son contrôle d'immunité).
SAdmin.Config.PrivilegesGrantedInService = {
    ["FPP_TouchOtherPlayersProps"] = true
}

-- En service, gProtect laisse le staff prendre au physgun les props des
-- joueurs et les véhicules, même si son rang n'est pas dans les listes du
-- tableau de bord gProtect. Ses protections anti-abus valables pour tout le
-- monde (prop déjà tenu par quelqu'un, entités bloquées) restent appliquées.
SAdmin.Config.GrantGProtectPhysgunInService = true

-- DON'T TOUCH THIS --
-- DON'T TOUCH THIS --
-- DON'T TOUCH THIS --

SAdmin.GlobalVars = SAdmin.GlobalVars or {}
SAdmin.GlobalVars.bShowNames = SAdmin.GlobalVars.bShowNames or true
SAdmin.GlobalVars.bGetPlayersZone = SAdmin.GlobalVars.bGetPlayersZone or false
SAdmin.GlobalVars.bHideTakenTickets = SAdmin.GlobalVars.bHideTakenTickets or false]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/sh_salles.lua",[=[
--[[
    Salles admin (tribunal) : géométrie commune au serveur et au client.

    Repère « salle » : origine au centre de la salle, x vers l'estrade du juge, y à gauche, z dans le
    repère du modèle (sol à -187.5, tapis central à -185.5, estrade à -171.5, plafond à 128.5).
    Mesures tirées du modèle (_outils/salle_admin) : centre (0.775, 0.385), pan « avant » à 11.071°.
]]

SAdmin = SAdmin or {}
SAdmin.SalleGeo = {
    Classe = "sunset_salle_admin",
    Modele = "models/props/sunset/salle_admin_v2.mdl",
    CX = 0.77468, CY = 0.38479,       -- centre de la salle dans le repère du modèle
    Avant = 11.0713,                  -- angle du pan avant (estrade) dans le repère du modèle
    Sol = -187.5,
    RayonInterieur = 362,             -- les murs sont à 360-365 du centre
    ZMin = -205, ZMax = 195,
}

local G = SAdmin.SalleGeo
local cos, sin, rad = math.cos, math.sin, math.rad
local cA, sA = cos(rad(G.Avant)), sin(rad(G.Avant))

-- Repère salle -> monde
function SAdmin:SalleVersMonde(eSalle, x, y, z)
    return eSalle:LocalToWorld(Vector(G.CX + x * cA - y * sA, G.CY + x * sA + y * cA, z))
end

-- Monde -> repère salle (x, y, z)
function SAdmin:MondeVersSalle(eSalle, vPos)
    local l = eSalle:WorldToLocal(vPos)
    local dx, dy = l.x - G.CX, l.y - G.CY
    return dx * cA + dy * sA, -dx * sA + dy * cA, l.z
end

-- Angle de vue tourné vers l'estrade du juge
function SAdmin:SalleAngleJuge(eSalle)
    return Angle(0, eSalle:GetAngles().y + G.Avant, 0)
end

-- La position est-elle à l'intérieur de cette salle ?
function SAdmin:DansSalle(eSalle, vPos)
    local x, y, z = self:MondeVersSalle(eSalle, vPos)
    return z > G.ZMin and z < G.ZMax and x * x + y * y < G.RayonInterieur * G.RayonInterieur
end

-- Liste des salles : serveur = SAdmin.Salles (dans l'ordre de la config) ; client = entités connues
local tCacheClient, fCacheClient = {}, 0
function SAdmin:ListeSallesEnt()
    if SERVER then
        local t = {}
        for i, s in ipairs(self.Salles or {}) do
            if IsValid(s.ent) then t[i] = s.ent end
        end
        return t
    end
    if CurTime() > fCacheClient then
        tCacheClient, fCacheClient = ents.FindByClass(G.Classe), CurTime() + 1
    end
    return tCacheClient
end

-- Zone safe : les salles admin comptent comme une zone « Disable Weapons » du script de zone
-- (opti_gms_zone/lua/customzones/sh_zones.lua : armes bloquées, aucun dégât, badge SAFEZONE),
-- toujours active, même pendant la purge. La boucle des zones passe sur tous les joueurs 4 fois par
-- seconde : même test que DansSalle, mais sans créer de Vector (les salles ne sont tournées
-- qu'autour de la verticale). Centre de chaque salle relu une fois par seconde.
local R2 = G.RayonInterieur * G.RayonInterieur
local function DansXYZ(e, px, py, pz)
    local t, tE = CurTime(), e:GetTable()
    if not tE.SAdminCentreT or tE.SAdminCentreT < t then
        local c = SAdmin:SalleVersMonde(e, 0, 0, 0)
        tE.SAdminCx, tE.SAdminCy, tE.SAdminCz, tE.SAdminCentreT = c.x, c.y, c.z, t + 1
    end
    local dz = pz - tE.SAdminCz
    if dz <= G.ZMin or dz >= G.ZMax then return false end
    local dx, dy = px - tE.SAdminCx, py - tE.SAdminCy
    return dx * dx + dy * dy < R2
end

-- Salle qui contient cette position : index (serveur) ou entité (client), puis l'entité
-- SUNSET PERF 22/12/2026 : DansXYZ au lieu de DansSalle (un Vector par salle à chaque appel,
-- 2 fois par image côté joueur, 114 joueurs par seconde côté serveur). Même résultat.
function SAdmin:SalleDePos(vPos)
    local px, py, pz = vPos.x, vPos.y, vPos.z
    if SERVER then
        for i, s in ipairs(self.Salles or {}) do
            local e = s.ent
            if IsValid(e) and DansXYZ(e, px, py, pz) then return i, e end
        end
        return
    end
    for i, e in pairs(self:ListeSallesEnt()) do
        if IsValid(e) and DansXYZ(e, px, py, pz) then return i, e end
    end
end

function SAdmin:ZoneSafeXYZ(px, py, pz)
    if SERVER then
        local tSalles = self.Salles
        if not tSalles then return false end
        for _, s in pairs(tSalles) do
            local e = s.ent
            if IsValid(e) and DansXYZ(e, px, py, pz) then return true end
        end
        return false
    end
    for _, e in pairs(self:ListeSallesEnt()) do
        if IsValid(e) and DansXYZ(e, px, py, pz) then return true end
    end
    return false
end
]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/shared/sh_functions.lua",[=[
-- Get the amount of administrators online
function SAdmin:GetAdminsPlayers()

    local iReturn = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] then iReturn = iReturn + 1 end

    end

    return iReturn

end

-- Get the administrators online
function SAdmin:GetAdminsPlayersList()

    local tReturn = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] then table.insert(tReturn, p) end

    end

    return tReturn

end

-- Get the amount of administrators in the adminmod
function SAdmin:GetAdminModPlayers()

    local iReturn = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] and p:IsInAdminMod() then iReturn = iReturn + 1 end

    end

    return iReturn

end

-- Get the administrators in the adminmod
function SAdmin:GetAdminModPlayersList()

    local tReturn = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SAdmin.Config.AdminRanks[p:GetUserGroup()] and p:IsInAdminMod() then table.insert(tReturn, p) end

    end

    return tReturn

end

-- Get the list of tickets
function SAdmin:GetTicketsList()
    return SAdmin.tTickets or {}
end

-- Get a ticket by its id
function SAdmin:GetTicket(iTicketId)
    return SAdmin.tTickets[iTicketId] or {}
end

-- Get the current amount of tickets available
function SAdmin:GetTicketsCount()
    return #SAdmin.tTickets or 0
end

-- Find the vehicle from a player
function SAdmin:FindValidVehicle(pPlayer)

    assert(IsValid(pPlayer), "pPlayer is not valid !")

    for i, e in ipairs(ents.GetAll()) do
        
        if not IsValid(e) or not e:IsVehicle() then continue end

        if RCD and e.RCDOwner == pPlayer then return e end
        if e:GetOwner() == pPlayer then return e end
        if e:CPPIGetOwner() == pPlayer then return e end
 
    end

    return false

end]=])
A("addons/opti_sunset_adminsys/lua/","sunset_adminsys/shared/sh_meta.lua",[=[
local PLAYER = FindMetaTable("Player")

-- Get the statut of the adminmod of a player
function PLAYER:IsInAdminMod()
    return self:GetNWBool("SAdmin:AdminMod", false)
end

-- Menu F7 complet même HORS staffmod (14/12/2026) : les superadmins (héritage
-- des rangs SAM compris) et les rangs de SAdmin.Config.AdminModExemptRanks,
-- les mêmes qui gardent leurs pouvoirs hors staffmod (server/sv_restrictions.lua).
function PLAYER:IsAdminMenuFree()
    local tExempt = SAdmin and SAdmin.Config and SAdmin.Config.AdminModExemptRanks
    if tExempt and tExempt[self:GetUserGroup()] then return true end
    return self:IsSuperAdmin() and true or false
end

-- Peut utiliser les actions du menu F7 : en staffmod, ou dispensé
function PLAYER:CanUseAdminMenu()
    return self:IsInAdminMod() or self:IsAdminMenuFree()
end

-- Get the statut if the player is in the admin zone
function PLAYER:IsInAdminZone()
    return self:GetNWBool("SAdmin:AdminZone", false)
end

-- AFK en staffmod (détecté par server/sv_afk.lua)
function PLAYER:IsAdminModAFK()
    return self:GetNWBool("SAdmin:AdminModAFK", false)
end

-- CurTime() du passage en AFK (CurTime est synchronisé client/serveur)
function PLAYER:GetAdminModAFKSince()
    return self:GetNWFloat("SAdmin:AdminModAFKSince", 0)
end]=])
A("addons/opti_sunset_afk_v2/lua/","main/clientside/hooks.lua",[=[
-- ============================================================
-- HOOKS CLIENT - sunset_afk_v2
-- ============================================================
-- Le hook PlayerSay côté client est volontairement désactivé :
-- la commande /afk est gérée serveur-side dans serverside/hooks.lua
-- (PlayerSay), qui déclenche le ConfirmMenu via le net message
-- "sunsetAFK_onPlayerRequestGoAFK".
-- ============================================================
]=])
A("addons/opti_sunset_afk_v2/lua/","main/clientside/network.lua",[=[
-- Cache locales
local sunsetAFK = sunsetAFK

net.Receive("sunsetAFK_onSetPlayerAsAFK", function()
    -- Temps restant (en secondes) avant le prochain gain argent / Suncoin
    local moneyRemaining = net.ReadFloat()
    local sunRemaining = net.ReadFloat()
    sunsetAFK.ui.createBody(moneyRemaining, sunRemaining)
end)

net.Receive("sunsetAFK_onSetPlayerAsNotAFK", function()
    sunsetAFK.ui.closeBody()
end)

net.Receive("sunsetAFK_onGeneration", function()
    local generatedSunCoin = net.ReadBool()
    local body = sunsetAFK.ui.body
    if not IsValid(body) then return end

    if body.moneyFrame and body.moneyFrame.onGeneration then
        body.moneyFrame.onGeneration()
    end
    if generatedSunCoin and body.sunCoinFrame and body.sunCoinFrame.onGeneration then
        body.sunCoinFrame.onGeneration()
    end
end)

net.Receive("sunsetAFK_onPlayerRequestGoAFK", function()
    sunsetAFK:GenerateConfirmMenu(
        "Êtes-vous sûr de vouloir passer en mode AFK ?",
        "En passant en mode AFK, vous pourriez gagner des\nSuncoins Boutique F1 et de l'argent.",
        function() RunConsoleCommand("sunsetAFK_goAFK") end
    )
end)
]=])
A("addons/opti_sunset_afk_v2/lua/","main/clientside/ui/body.lua",[=[
--[[
    UI CLIENT - sunset_afk_v2 (écran AFK DHTML)

    Écran plein écran affiché tant que le joueur est en zone AFK, dans le style
    des autres menus Sunset (F4 / échap) : tout le visuel est rendu en
    HTML/CSS/JS dans un panel DHTML plein écran opaque.

    Le cookie clicker a été retiré : l'écran ne fait plus qu'afficher les gains
    passifs (argent + Suncoins) avec compte à rebours jusqu'au prochain gain.

    Communication :
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture, puis
        QueueJavascript (SunsetAFK.onMoney / onSun / close) sur événements
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)
]]

local config = sunsetAFK.config
local sunsetAFK = sunsetAFK

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
    ["money"] = "garrysmod/save_load1.wav",
    ["sun"]   = "garrysmod/save_load2.wav",
}

-- ============================================================================
-- TEMPLATE HTML
-- ============================================================================

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#070a18; --bg1:#0f1326;
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --gold:#ffc24b; --red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
button{font-family:inherit}

/* ---------- Fond (dégradés radiaux, pas de blur : rasterizer CEF) ---------- */
#bg{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden}
#bg .glowSun{position:absolute;left:50%;bottom:-40rem;width:120rem;height:62rem;margin-left:-60rem;background:radial-gradient(ellipse at 50% 100%,rgba(255,122,72,.30),rgba(255,77,109,.10) 45%,transparent 70%)}
#bg .glowVio{position:absolute;right:-20rem;top:-18rem;width:60rem;height:44rem;background:radial-gradient(ellipse,rgba(120,80,255,.13),transparent 65%)}
.star{position:absolute;border-radius:50%;background:#fff;animation:tw ease-in-out infinite}
@keyframes tw{0%,100%{opacity:.12}50%{opacity:.65}}
body.night #bg{display:none}

#stage{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;opacity:0;animation:fadeIn .45s ease .05s forwards}
@keyframes fadeIn{to{opacity:1}}
body.closing #stage{transition:opacity .22s ease;opacity:0}

/* ---------- Barre du haut ---------- */
#top{display:flex;align-items:center;gap:.9rem;padding:1.5rem 2.2rem}
#brand{display:flex;align-items:center;gap:.95rem}
/* Logo serveur (SF4.Config.LogoImgur) : PNG carré avec de grandes marges
   transparentes haut/bas -> conteneur au ratio du contenu réel (~3.2:1),
   object-fit:cover coupe le vide (même traitement que le menu échap).
   Fallback si le logo ne charge pas : tuile dégradé + icône soleil. */
#brand .logo{width:9.5rem;height:3rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover;display:block}
#brand .logo.noimg{width:3.1rem;height:3.1rem;border-radius:.95rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#brand .logo svg{display:none;width:1.6rem;height:1.6rem;color:#fff}
#brand .logo.noimg svg{display:block}
#brand .logo.noimg img{display:none}
#brand h1{font-size:1.15rem;font-weight:800;letter-spacing:.01em}
#brand p{font-size:.76rem;color:var(--muted);font-weight:600}
#top .sp{flex:1}
.iconBtn{width:2.8rem;height:2.8rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1.15rem;height:1.15rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2);background:rgba(255,255,255,.12)}
.iconBtn.off{color:var(--red);border-color:rgba(255,93,108,.35)}
#quitBtn{display:flex;align-items:center;gap:.6rem;padding:.8rem 1.35rem;border-radius:.8rem;border:1px solid rgba(255,93,108,.4);background:rgba(255,93,108,.12);color:var(--red);font-weight:800;font-size:.9rem;cursor:pointer;transition:all .15s ease;flex-shrink:0}
#quitBtn svg{width:1rem;height:1rem}
#quitBtn:hover{background:var(--red);border-color:var(--red);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,93,108,.35)}
#quitBtn:active{transform:scale(.97)}

/* ---------- Zone centrale ---------- */
#mid{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2.2rem;padding:0 2rem;min-height:0}
#hero{text-align:center}
/* pas de filter:drop-shadow sur le texte-dégradé : rasterizer CEF fragile */
#hero h2{font-size:3.4rem;font-weight:800;letter-spacing:.14em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#hero .sub{margin-top:.5rem;font-size:.95rem;font-weight:600;color:var(--muted)}
#elapsed{display:inline-flex;align-items:center;gap:.55rem;margin-top:1rem;padding:.5rem 1.05rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke);font-size:.8rem;font-weight:700;color:var(--muted)}
#elapsed svg{width:.95rem;height:.95rem;color:var(--acc1)}
#elapsed b{color:var(--txt);font-weight:800}

/* ---------- Cartes de gains ---------- */
#cards{display:flex;gap:1.6rem}
.card{position:relative;width:25rem;border-radius:1.2rem;background:linear-gradient(165deg,#141a36 0%,#0d1024 100%);border:1px solid var(--stroke);padding:1.5rem 1.6rem;overflow:hidden}
.card:before{content:'';position:absolute;left:0;top:0;right:0;height:3px;background:var(--ca)}
.card.money{--ca:linear-gradient(90deg,#2ee6a8,#19b884);--cc:#2ee6a8;--csoft:rgba(46,230,168,.12);--cline:rgba(46,230,168,.3)}
.card.sun{--ca:linear-gradient(90deg,#ffc24b,#ff9d2b);--cc:#ffc24b;--csoft:rgba(255,194,75,.12);--cline:rgba(255,194,75,.3)}
.card .head{display:flex;align-items:center;gap:.8rem}
.card .cIco{width:2.6rem;height:2.6rem;border-radius:.75rem;background:var(--csoft);border:1px solid var(--cline);color:var(--cc);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.card .cIco svg{width:1.25rem;height:1.25rem}
.card .cName{flex:1;font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted)}
.card .rate{padding:.32rem .7rem;border-radius:2rem;background:var(--csoft);border:1px solid var(--cline);color:var(--cc);font-size:.68rem;font-weight:800;white-space:nowrap}
.card .val{margin-top:1.05rem;font-size:2.5rem;font-weight:800;color:var(--txt);line-height:1.1}
.card .val.pop{animation:pop .45s cubic-bezier(.2,.85,.3,1.4)}
@keyframes pop{0%{transform:scale(1)}35%{transform:scale(1.12);color:var(--cc)}100%{transform:scale(1)}}
.card .valSub{font-size:.78rem;font-weight:600;color:var(--muted2);margin-top:.15rem}
.card .track{margin-top:1.15rem;height:.55rem;border-radius:.3rem;background:rgba(255,255,255,.07);overflow:hidden}
.card .fill{height:100%;width:0%;border-radius:.3rem;background:var(--ca);transition:width .3s linear}
.card .fill.snap{transition:none}
.card .foot{display:flex;align-items:center;justify-content:space-between;margin-top:.6rem;font-size:.74rem;font-weight:700}
.card .foot .lbl{color:var(--muted2)}
.card .foot .cd{color:var(--cc);font-variant-numeric:tabular-nums}
.gain{position:absolute;right:1.4rem;top:4.2rem;font-size:1.05rem;font-weight:800;color:var(--cc);pointer-events:none;animation:gainUp 1.5s ease forwards;text-shadow:0 .15rem .6rem rgba(0,0,0,.5)}
@keyframes gainUp{0%{opacity:0;transform:translateY(.6rem)}15%{opacity:1}100%{opacity:0;transform:translateY(-2.6rem)}}

/* ---------- Pied de page ---------- */
#foot{text-align:center;padding:1.5rem 2rem 1.8rem}
#foot p{font-size:.8rem;font-weight:600;color:var(--muted2)}
#foot p b{color:var(--acc1);font-weight:800}

/* ---------- Mode nuit (écran noir, GPU au repos) ---------- */
#night{position:absolute;left:0;top:0;right:0;bottom:0;background:#000;z-index:100;display:none;flex-direction:column;align-items:center;justify-content:center;gap:.9rem;cursor:pointer}
body.night #night{display:flex}
#night .nTitle{font-size:1.25rem;font-weight:800;color:#fff}
#night .nSub{font-size:.85rem;font-weight:600;color:#9aa0c3}
#night.quiet .nTitle,#night.quiet .nSub{display:none}
</style>
</head>
<body>
<div id="bg"><div class="glowSun"></div><div class="glowVio"></div></div>

<div id="stage">
    <header id="top">
        <div id="brand">
            <div class="logo" id="brandLogo"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/></svg></div>
            <div><h1>Zone AFK</h1><p id="brandSub"></p></div>
        </div>
        <div class="sp"></div>
        <button class="iconBtn" id="soundBtn" title="Son"></button>
        <button class="iconBtn" id="nightBtn" title="Mode nuit"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg></button>
        <button id="quitBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg><span>Quitter la zone AFK</span></button>
    </header>

    <main id="mid">
        <div id="hero">
            <h2>ZONE AFK</h2>
            <div class="sub" id="heroSub"></div>
            <div id="elapsed"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><span>En AFK depuis&nbsp;<b id="elapsedVal">00:00</b></span></div>
        </div>

        <div id="cards">
            <div class="card money">
                <div class="head">
                    <div class="cIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="1" y="4" width="22" height="16" rx="2"/><circle cx="12" cy="12" r="3"/><line x1="5" y1="12" x2="5" y2="12"/><line x1="19" y1="12" x2="19" y2="12"/></svg></div>
                    <div class="cName">Argent</div>
                    <div class="rate" id="moneyRate"></div>
                </div>
                <div class="val" id="moneyVal">0 €</div>
                <div class="valSub">gagnés cette session</div>
                <div class="track"><div class="fill" id="moneyFill"></div></div>
                <div class="foot"><span class="lbl">Prochain gain</span><span class="cd" id="moneyCd">--:--</span></div>
            </div>

            <div class="card sun">
                <div class="head">
                    <div class="cIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></div>
                    <div class="cName">Suncoins</div>
                    <div class="rate" id="sunRate"></div>
                </div>
                <div class="val" id="sunVal">0</div>
                <div class="valSub">gagnés cette session</div>
                <div class="track"><div class="fill" id="sunFill"></div></div>
                <div class="foot"><span class="lbl">Prochain gain</span><span class="cd" id="sunCd">--:--</span></div>
            </div>
        </div>
    </main>

    <footer id="foot"><p id="footTxt"></p></footer>
</div>

<div id="night">
    <div class="nTitle" id="nightHint"></div>
    <div class="nSub" id="nightCd"></div>
</div>

<script>
var DATA = __PAYLOAD__;

var ICONS = {
    soundOn:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"/></svg>',
    soundOff:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>'
};

var state = {
    closing: false,
    night: false,
    sound: true,
    money: 0,
    sun: 0,
    openAt: Date.now(),
    moneyDeadline: Date.now() + (DATA.moneyRemaining || DATA.moneySeconds || 60) * 1000,
    sunDeadline: Date.now() + (DATA.sunRemaining || DATA.sunSeconds || 600) * 1000
};

function snd(k){ if(!state.sound) return; try{gmod.PlaySound(k);}catch(e){} }
function fmt(n){ return String(Math.floor(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' '); }
function pad(n){ return (n<10?'0':'')+n; }
function mmss(ms){
    var s=Math.max(0,Math.ceil(ms/1000));
    var h=Math.floor(s/3600); s-=h*3600;
    var m=Math.floor(s/60);   s-=m*60;
    return (h>0? h+':'+pad(m):m<10?'0'+m:m)+':'+pad(s);
}

/* ---------- Fond étoilé (généré une fois, purement décoratif) ---------- */
(function(){
    var bg=document.getElementById('bg');
    for(var i=0;i<26;i++){
        var st=document.createElement('div');
        st.className='star';
        var sz=(1+Math.random()*2.2);
        st.style.width=sz+'px'; st.style.height=sz+'px';
        st.style.left=(Math.random()*100)+'%';
        st.style.top=(Math.random()*55)+'%';
        st.style.animationDuration=(2.2+Math.random()*3)+'s';
        st.style.animationDelay=(Math.random()*3)+'s';
        bg.appendChild(st);
    }
})();

/* ---------- Compteurs / barres (4 Hz, pas besoin de rAF) ---------- */
function setBar(fillId, cdId, deadline, total){
    var remaining=deadline-Date.now();
    if(remaining<0) remaining=0;
    var pct=100*(1-remaining/(total*1000));
    if(pct<0)pct=0; if(pct>100)pct=100;
    document.getElementById(fillId).style.width=pct+'%';
    document.getElementById(cdId).textContent=mmss(remaining);
}
function tick(){
    if(state.closing) return;
    setBar('moneyFill','moneyCd',state.moneyDeadline,DATA.moneySeconds||60);
    setBar('sunFill','sunCd',state.sunDeadline,DATA.sunSeconds||600);
    document.getElementById('elapsedVal').textContent=mmss(Date.now()-state.openAt);
}
setInterval(tick,250);

function renderTotals(){
    document.getElementById('moneyVal').textContent=fmt(state.money)+' €';
    document.getElementById('sunVal').textContent=fmt(state.sun);
}
function popValue(sel){
    var el=document.getElementById(sel);
    el.classList.remove('pop');
    void el.offsetWidth; /* re-déclenche l'animation */
    el.classList.add('pop');
}
function spawnGain(cardSel,text){
    var card=document.querySelector(cardSel);
    var g=document.createElement('div');
    g.className='gain'; g.textContent=text;
    card.appendChild(g);
    setTimeout(function(){ if(g.parentNode) g.parentNode.removeChild(g); },1600);
}
/* Remet la barre à 0 sans jouer la transition de largeur à l'envers */
function resetBar(fillId){
    var f=document.getElementById(fillId);
    f.classList.add('snap'); f.style.width='0%';
    void f.offsetWidth;
    f.classList.remove('snap');
}

/* ---------- API appelée depuis le Lua ---------- */
window.SunsetAFK = {
    onMoney: function(){
        state.money += (DATA.moneyPerGen||0);
        state.moneyDeadline = Date.now() + (DATA.moneySeconds||60)*1000;
        renderTotals(); popValue('moneyVal'); resetBar('moneyFill');
        spawnGain('.card.money','+'+fmt(DATA.moneyPerGen||0)+' €');
        snd('money'); tick();
    },
    onSun: function(){
        state.sun += (DATA.sunPerGen||0);
        state.sunDeadline = Date.now() + (DATA.sunSeconds||600)*1000;
        renderTotals(); popValue('sunVal'); resetBar('sunFill');
        spawnGain('.card.sun','+'+fmt(DATA.sunPerGen||0)+' Suncoin'+((DATA.sunPerGen||0)>1?'s':''));
        snd('sun'); tick();
    },
    close: function(){
        if(state.closing) return;
        state.closing=true;
        document.body.classList.add('closing');
    }
};

/* ---------- Mode nuit ---------- */
var nightTimer=null;
function enterNight(){
    if(state.night) return;
    state.night=true;
    document.body.classList.add('night');
    var night=document.getElementById('night');
    night.classList.remove('quiet');
    var left=30;
    var cd=document.getElementById('nightCd');
    cd.textContent='Ce message disparaît dans : '+left+'s';
    clearInterval(nightTimer);
    nightTimer=setInterval(function(){
        left--;
        if(left<=0){ clearInterval(nightTimer); night.classList.add('quiet'); return; }
        cd.textContent='Ce message disparaît dans : '+left+'s';
    },1000);
}
function exitNight(){
    if(!state.night) return;
    state.night=false;
    clearInterval(nightTimer);
    document.body.classList.remove('night');
}
document.addEventListener('keydown',function(){ if(state.night) exitNight(); });
document.getElementById('night').addEventListener('mousedown',exitNight);

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandSub').textContent=DATA.welcome||'';

    var lg=document.getElementById('brandLogo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('heroSub').textContent=DATA.motivation||'';
    document.getElementById('footTxt').innerHTML='Tu gagnes <b>'+fmt(DATA.moneyPerGen||0)+' €</b> par minute et <b>'+fmt(DATA.sunPerGen||1)+' Suncoin</b> toutes les '+Math.round((DATA.sunSeconds||600)/60)+' minutes tant que tu restes ici.';
    document.getElementById('moneyRate').textContent=fmt(DATA.moneyPerGen||0)+' € / min';
    document.getElementById('sunRate').textContent=fmt(DATA.sunPerGen||1)+' Suncoin / '+Math.round((DATA.sunSeconds||600)/60)+' min';
    document.getElementById('nightHint').textContent=DATA.nightHint||'Appuie sur n’importe quelle touche pour quitter le mode nuit.';

    var sb=document.getElementById('soundBtn');
    function refreshSound(){
        sb.innerHTML=state.sound?ICONS.soundOn:ICONS.soundOff;
        sb.classList.toggle('off',!state.sound);
    }
    sb.onclick=function(){ state.sound=!state.sound; refreshSound(); snd('click'); };
    refreshSound();

    document.getElementById('nightBtn').onclick=function(){ snd('click'); enterNight(); };
    document.getElementById('quitBtn').onclick=function(){ snd('click'); try{gmod.Leave();}catch(e){} };
    document.getElementById('quitBtn').onmouseenter=function(){ snd('hover'); };

    renderTotals(); tick();
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

local function BuildPayload(moneyRemaining, sunRemaining)
    return {
        -- Logo serveur récupéré du menu F4 ; fallback JS (tuile soleil) si
        -- l'addon F4 n'est pas chargé ou si l'image ne charge pas.
        logo = SF4 and SF4.Config and SF4.Config.LogoImgur or nil,
        welcome = config.welcomeText,
        motivation = config.motivationText,
        nightHint = config.nightModeOffText,
        moneyPerGen = config.moneyGeneratedPerGeneration,
        moneySeconds = config.secondsPerMoneyGeneration,
        sunPerGen = config.sunCoinGeneratedPerGeneration,
        sunSeconds = config.secondsPerSunCoinGeneration,
        moneyRemaining = moneyRemaining or config.secondsPerMoneyGeneration,
        sunRemaining = sunRemaining or config.secondsPerSunCoinGeneration,
    }
end

-- Même payload pour la version Lua (body_lua.lua)
sunsetAFK.ui.BuildPayload = BuildPayload

-- ============================================================================
-- CRÉATION / FERMETURE
-- ============================================================================

function sunsetAFK.ui.createBody(moneyRemaining, sunRemaining)

    -- Clients 32 bits (ou sunset_ui_lua 1) : écran en Lua pur, sans Chromium
    -- (body_lua.lua). Le HTML ci-dessus reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and sunsetAFK.ui.createBodyLua then
        return sunsetAFK.ui.createBodyLua(moneyRemaining, sunRemaining)
    end

    if IsValid(sunsetAFK.ui.body) then sunsetAFK.ui.body:Remove() end

    local frame = vgui.Create("DPanel")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame.Paint = function() end

    local vHTML = vgui.Create("DHTML", frame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    frame.vHTML = vHTML

    -- Bridge JS -> Lua
    vHTML:AddFunction("gmod", "Leave", function()
        RunConsoleCommand("sunsetAFK_returnFromAFK")
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Page prête : focus clavier au CEF (mode nuit = sortie sur touche)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(moneyRemaining, sunRemaining)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : fix connu pour que la frappe clavier
    -- atteigne réellement le CEF (nécessaire pour sortir du mode nuit)
    vHTML:MakePopup()

    -- API conservée pour clientside/network.lua (événements de génération)
    frame.moneyFrame = {
        onGeneration = function()
            if IsValid(vHTML) then
                vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.onMoney();")
            end
        end
    }
    frame.sunCoinFrame = {
        onGeneration = function()
            if IsValid(vHTML) then
                vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.onSun();")
            end
        end
    }

    sunsetAFK.ui.body = frame

end

-- Fermeture douce : fondu JS puis suppression du panel
function sunsetAFK.ui.closeBody()

    local frame = sunsetAFK.ui.body
    if not IsValid(frame) then return end

    -- Écran en Lua pur (clients 32 bits) : fondu géré par body_lua.lua
    if frame.bSunsetLua and sunsetAFK.ui.closeBodyLua then
        return sunsetAFK.ui.closeBodyLua(frame)
    end

    if frame.bClosing then return end
    frame.bClosing = true

    if IsValid(frame.vHTML) then
        frame.vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.close();")
    end

    timer.Simple(0.28, function()
        if IsValid(frame) then frame:Remove() end
    end)

end
]=])
A("addons/opti_sunset_afk_v2/lua/","main/clientside/ui/body_lua.lua",[=[
--[[
    UI CLIENT - sunset_afk_v2 (écran AFK, version Lua pure pour clients 32 bits)

    Même écran que body.lua (DHTML), dessiné en VGUI + surface avec le kit
    SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua) : en 32 bits, un
    Chromium plein écran ouvert pendant des heures fait déborder la mémoire.

    Routage : sunsetAFK.ui.createBody / closeBody (body.lua) basculent ici
    quand SunsetUI.UseLua() est vrai. Données : sunsetAFK.ui.BuildPayload
    (le même payload que le HTML). API gardée pour clientside/network.lua :
    frame.moneyFrame.onGeneration / frame.sunCoinFrame.onGeneration.

    L'écran reste ouvert toute la session AFK, il est donc fait pour coûter
    peu : rien n'est alloué dans les Paint (couleurs pré-calculées, textes
    reconstruits une fois par seconde, stencil sans fonction anonyme), pas de
    flou, une seule lueur en dégradé et 26 étoiles qui scintillent.
    Mode nuit : écran noir, le reste n'est plus dessiné du tout.

    Le bouton "SunsetAFK.Button" est défini dans currencyFrame_lua.lua.
]]

local sunsetAFK = sunsetAFK
local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas
local mOpaqueBottom = Material("vgui/gradient-d") -- opaque en bas -> transparent en haut

-- Sons UI (même liste blanche que body.lua)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
    ["money"] = "garrysmod/save_load1.wav",
    ["sun"]   = "garrysmod/save_load2.wav",
}

-- Palette du CSS, translucides pré-mélangées sur le fond #070a18 (opaques)
local cBg       = Color(7, 10, 24)          -- --bg0
local cGlowSun  = Color(255, 96, 92, 26)    -- lueur chaude en bas (.glowSun)
local cBtnBg    = Color(27, 30, 42)         -- --card2
local cBtnBgH   = Color(37, 39, 52)         -- rgba(255,255,255,.12)
local cBtnLine  = Color(29, 32, 45)         -- --stroke
local cBtnLineH = Color(52, 54, 65)         -- --stroke2
local cOffLine  = Color(94, 39, 54)         -- rgba(255,93,108,.35)
local cQuitBg   = Color(37, 20, 34)         -- rgba(255,93,108,.12)
local cQuitLine = Color(106, 43, 58)        -- rgba(255,93,108,.4)
local cPillBg   = Color(17, 20, 33)         -- --card
local cTrack    = Color(33, 37, 59)         -- rgba(255,255,255,.07) sur la carte
local cNightSub = Color(154, 160, 195)      -- #9aa0c3

-- Thèmes des cartes (--cc, dégradé --ca, --csoft / --cline sur la carte)
local tThemes = {
    money = {
        cc = Color(46, 230, 168), cc2 = Color(25, 184, 132),
        cSoft = Color(23, 50, 68), cLine = Color(28, 87, 88),
    },
    sun = {
        cc = Color(255, 194, 75), cc2 = Color(255, 157, 43),
        cSoft = Color(48, 46, 57), cLine = Color(91, 76, 60),
    },
}

-- Ponctuation hors Latin-1 (absente des polices) -> équivalent ASCII
local tTypo = {
    ["\226\128\147"] = "-", ["\226\128\148"] = "-",       -- tirets
    ["\226\128\152"] = "'", ["\226\128\153"] = "'",       -- apostrophes
    ["\226\128\156"] = "\"", ["\226\128\157"] = "\"",     -- guillemets
    ["\226\128\166"] = "...",                             -- points de suspension
}

-- ============================================================================
-- HELPERS
-- ============================================================================

local function Latin(s)
    local sOut = tostring(s or ""):gsub("\226\128[\147\148\152\153\156\157\166]", tTypo)
    return sOut
end

-- "a || b || c" du JS : nil, false, 0 et "" passent au suivant
local function JsOr(...)
    local n = select("#", ...)
    for i = 1, n do
        local v = select(i, ...)
        if v and v ~= 0 and v ~= "" then return v end
    end
    return (select(n, ...))
end

-- 12345 -> "12 345" (fmt() du JS)
local function FormatSpaced(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    local sOut = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.Trim(sOut)
end

-- Secondes -> "MM:SS" ou "H:MM:SS" (mmss() du JS, arrondi au-dessus)
local function FormatDuration(fSeconds)
    local s = math.max(0, math.ceil(fSeconds))
    local h = math.floor(s / 3600)
    s = s - h * 3600
    local m = math.floor(s / 60)
    s = s - m * 60
    if h > 0 then return ("%d:%02d:%02d"):format(h, m, s) end
    return ("%02d:%02d"):format(m, s)
end

-- Lettres espacées (letter-spacing du CSS) : positions calculées une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

-- tL[3] = couleur propre à la lettre (sinon cColor)
local function DrawSpaced(t, x, y, cColor, iAlignY)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, tL[3] or cColor, TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
    end
end

-- Stencil sans fonction anonyme (Sunset:DrawStencilMask en alloue 2 par appel)
local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Dégradé horizontal plein (cLeft -> cRight), à utiliser sous stencil
local function HGrad(x, y, w, h, cLeft, cRight)
    surface.SetDrawColor(cLeft)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Boîte arrondie au dégradé d'accent (orange -> corail -> rose)
local function AccentBox(r, x, y, w, h)
    StencilBegin()
    draw.RoundedBox(r, x, y, w, h, color_white)
    StencilApply()
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueLeft)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- ============================================================================
-- CARTE DE GAIN (Argent / Suncoins)
-- ============================================================================

local CARD = {}

function CARD:Init()
    self:SetMouseInputEnabled(false)
    self.iTotal = 0
    self.cTmpVal = Color(0, 0, 0)
    -- matrice / vecteurs réutilisés pour l'effet "pop" (aucune allocation)
    self.mPop = Matrix()
    self.vScale = Vector(1, 1, 1)
    self.vTrans = Vector(0, 0, 0)
end

--[[
    t = {
        tTheme, sIcon, sName, sRate, tF (polices)
        fPeriod     durée d'un cycle de gain (s)
        fDeadline   RealTime() du prochain gain
        fnFormat    total -> texte affiché ("500 €")
    }
]]
function CARD:Setup(t)
    local R = SUI.R
    self.tTheme = t.tTheme
    self.sIcon = t.sIcon
    self.sRate = t.sRate
    self.tF = t.tF
    self.fPeriod = math.max(tonumber(t.fPeriod) or 60, 0.001)
    self.fDeadline = t.fDeadline
    self.fnFormat = t.fnFormat
    self.sVal = self.fnFormat(0)

    self.iRadius = R(1.2)
    self.iBar = math.max(2, R(0.15))
    self.iPadX = R(1.6)

    -- En-tête : tuile icône, nom (majuscules espacées), pastille de gain
    self.iIco = R(2.6)
    self.iIcoR = R(0.75)
    self.iIcoGlyph = R(1.25)
    self.iHeadCY = R(1.5) + math.Round(self.iIco / 2)
    self.iNameX = self.iPadX + self.iIco + R(0.8)
    self.tName = BuildSpaced(SUI.Upper(t.sName), self.tF.name, R(0.72 * 0.14))

    local iRateW, iRateH = SUI.TextSize(self.sRate, self.tF.rate)
    self.iPillW = iRateW + R(0.7) * 2
    self.iPillH = iRateH + R(0.32) * 2
    self.iPillR = math.floor(self.iPillH / 2)
    self.iPillY = self.iHeadCY - math.Round(self.iPillH / 2)

    -- Valeur, sous-titre, barre, pied (hauteurs de ligne du CSS)
    local iValY = R(1.5) + self.iIco + R(1.05)
    local iValH = R(2.5 * 1.1)
    self.iValCY = iValY + math.Round(iValH / 2)
    self.iSubY = iValY + iValH + R(0.15)
    self.iTrackY = self.iSubY + R(0.78 * 1.26) + R(1.15)
    self.iTrackH = R(0.55)
    self.iTrackR = R(0.3)
    local iFootH = R(0.74 * 1.26)
    self.iFootCY = self.iTrackY + self.iTrackH + R(0.6) + math.Round(iFootH / 2)

    -- "+X" flottant : part de top 4.2rem (+.6rem) et monte jusqu'à -2.6rem
    self.iGainY = R(4.2)
    self.iGainFrom = R(0.6)
    self.iGainTo = -R(2.6)
    self.iGainR = R(1.4)
    self.iShadow = math.max(1, R(0.1))

    self:SetSize(R(25), self.iFootCY + math.Round(iFootH / 2) + R(1.5))
end

-- Gain reçu du serveur : total, barre remise à zéro, pop + "+X"
function CARD:OnGain(iGain, sGain)
    local fNow = RealTime()
    self.iTotal = self.iTotal + iGain
    self.sVal = self.fnFormat(self.iTotal)
    self.fDeadline = fNow + self.fPeriod
    self.iCdSec = nil
    self.fPopStart = fNow
    self.fGainStart = fNow
    self.sGain = sGain
end

function CARD:Paint(w, h)
    local th = self.tTheme
    local tF = self.tF
    local r = self.iRadius
    local fNow = RealTime()

    -- Fond (dégradé vertical) + barre d'accent du haut : un seul stencil
    draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
    StencilBegin()
    draw.RoundedBox(r - 1, 1, 1, w - 2, h - 2, color_white)
    StencilApply()
    surface.SetDrawColor(C.WinBot)
    surface.DrawRect(1, 1, w - 2, h - 2)
    surface.SetMaterial(mOpaqueTop)
    surface.SetDrawColor(C.WinTop)
    surface.DrawTexturedRect(1, 1, w - 2, h - 2)
    HGrad(1, 1, w - 2, self.iBar, th.cc, th.cc2)
    StencilEnd()

    local x = self.iPadX

    -- En-tête
    local iIco = self.iIco
    SUI.BoxStroke(self.iIcoR, x, self.iHeadCY - iIco / 2, iIco, iIco, th.cSoft, th.cLine)
    SUI.DrawIconC(self.sIcon, x + iIco / 2, self.iHeadCY, self.iIcoGlyph, th.cc)
    DrawSpaced(self.tName, self.iNameX, self.iHeadCY, C.Muted, TEXT_ALIGN_CENTER)

    local iPillX = w - x - self.iPillW
    SUI.BoxStroke(self.iPillR, iPillX, self.iPillY, self.iPillW, self.iPillH, th.cSoft, th.cLine)
    draw.SimpleText(self.sRate, tF.rate, iPillX + self.iPillW / 2, self.iHeadCY, th.cc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Total de la session : grossit (x1.12) et prend la couleur de la carte
    local fPop = 0
    if self.fPopStart then
        local t = (fNow - self.fPopStart) / 0.45
        if t >= 1 then
            self.fPopStart = nil
        else
            local k = (t < 0.35) and (t / 0.35) or (1 - (t - 0.35) / 0.65)
            fPop = k * k * (3 - 2 * k)
        end
    end

    if fPop > 0 then
        local cVal = SUI.LerpColor(fPop, C.Txt, th.cc, self.cTmpVal)
        local fScale = 1 + 0.12 * fPop
        local sx, sy = self:LocalToScreen(x, self.iValCY)
        self.vScale:SetUnpacked(fScale, fScale, 1)
        self.vTrans:SetUnpacked(sx * (1 - fScale), sy * (1 - fScale), 0)
        self.mPop:Identity()
        self.mPop:SetTranslation(self.vTrans)
        self.mPop:SetScale(self.vScale)
        render.PushFilterMag(TEXFILTER.LINEAR)
        render.PushFilterMin(TEXFILTER.LINEAR)
        cam.PushModelMatrix(self.mPop, true)
        draw.SimpleText(self.sVal, tF.val, x, self.iValCY, cVal, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
        render.PopFilterMin()
        render.PopFilterMag()
    else
        draw.SimpleText(self.sVal, tF.val, x, self.iValCY, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText("gagnés cette session", tF.sub, x, self.iSubY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Barre jusqu'au prochain gain (pleine = gain imminent)
    local fRemain = math.max(0, self.fDeadline - fNow)
    local iTrackW = w - x * 2
    draw.RoundedBox(self.iTrackR, x, self.iTrackY, iTrackW, self.iTrackH, cTrack)
    local iFill = math.Round(iTrackW * math.Clamp(1 - fRemain / self.fPeriod, 0, 1))
    if iFill >= 1 then
        StencilBegin()
        draw.RoundedBox(self.iTrackR, x, self.iTrackY, iFill, self.iTrackH, color_white)
        StencilApply()
        HGrad(x, self.iTrackY, iFill, self.iTrackH, th.cc, th.cc2)
        StencilEnd()
    end

    -- Pied : "Prochain gain" + compte à rebours (texte refait 1 fois / s)
    local iSec = math.ceil(fRemain)
    if iSec ~= self.iCdSec then
        self.iCdSec = iSec
        self.sCd = FormatDuration(iSec)
    end
    draw.SimpleText("Prochain gain", tF.name, x, self.iFootCY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.sCd, tF.name, w - x, self.iFootCY, th.cc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- "+X" qui monte et s'efface (1.5 s)
    if self.fGainStart then
        local t = (fNow - self.fGainStart) / 1.5
        if t >= 1 then
            self.fGainStart = nil
        else
            local fA = (t < 0.15) and (t / 0.15) or (1 - (t - 0.15) / 0.85)
            local e = t * t * (3 - 2 * t)
            local y = self.iGainY + self.iGainFrom + (self.iGainTo - self.iGainFrom) * e
            local xG = w - self.iGainR
            draw.SimpleText(self.sGain, tF.gain, xG + self.iShadow, y + self.iShadow, SUI.Alpha(C.Black, 130 * fA), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText(self.sGain, tF.gain, xG, y, SUI.Alpha(th.cc, 255 * fA), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
end

vgui.Register("SunsetAFK.Card", CARD, "DPanel")

-- ============================================================================
-- CRÉATION / FERMETURE
-- ============================================================================

function sunsetAFK.ui.createBodyLua(moneyRemaining, sunRemaining)

    if IsValid(sunsetAFK.ui.body) then sunsetAFK.ui.body:Remove() end

    local R = SUI.R
    local W, H = ScrW(), ScrH()
    local t = sunsetAFK.ui.BuildPayload(moneyRemaining, sunRemaining)

    -- Valeurs du payload, avec les mêmes replis que le JS
    local iMoneyPerGen = JsOr(t.moneyPerGen, 0)
    local iSunPerGen = JsOr(t.sunPerGen, 0)
    local iSunShown = JsOr(t.sunPerGen, 1)
    local fMoneyPeriod = JsOr(t.moneySeconds, 60)
    local fSunPeriod = JsOr(t.sunSeconds, 600)
    local iSunMinutes = math.Round(fSunPeriod / 60)
    local sWelcome = Latin(t.welcome)
    local sMotivation = Latin(t.motivation)
    local sNightHint = Latin(JsOr(t.nightHint, "Appuie sur n'importe quelle touche pour quitter le mode nuit."))

    -- Polices (résolues une fois)
    local tF = {
        brand      = SUI.Font("Bold", 1.15),
        brandSub   = SUI.Font("SemiBold", 0.78),
        quit       = SUI.Font("Bold", 0.9),
        hero       = SUI.Font("Bold", 3.4),
        heroSub    = SUI.Font("SemiBold", 0.95),
        small      = SUI.Font("Bold", 0.8),      -- pastille "En AFK depuis", gras du pied
        foot       = SUI.Font("SemiBold", 0.8),
        name       = SUI.Font("Bold", 0.72),     -- nom de carte, pied de carte
        rate       = SUI.Font("Bold", 0.68),
        val        = SUI.Font("Bold", 2.5),
        sub        = SUI.Font("SemiBold", 0.78),
        gain       = SUI.Font("Bold", 1.05),
        nightTitle = SUI.Font("Bold", 1.25),
        nightSub   = SUI.Font("SemiBold", 0.85),
    }

    local tState = {
        bSound = true,
        fOpenAt = RealTime(),
    }

    local function Snd(sKey)
        if not tState.bSound then return end
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end

    -- ------------------------------------------------------------------------
    -- Cadre plein écran opaque : fond, lueur, étoiles (ou noir en mode nuit)
    -- ------------------------------------------------------------------------
    local frame = vgui.Create("EditablePanel")
    frame:SetSize(W, H)
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame.bSunsetLua = true
    frame.bNight = false

    local tStars = {}
    local fPx = math.max(1, H / 1080)
    for i = 1, 26 do
        tStars[i] = {
            x = math.floor(math.random() * W),
            y = math.floor(math.random() * H * 0.55),
            s = math.max(1, math.Round((1 + math.random() * 2.2) * fPx)),
            fSpeed = (math.pi * 2) / (2.2 + math.random() * 3),
            fPhase = math.random() * 3,
        }
    end
    local iGlowH = math.Round(H * 0.42)

    function frame:Paint(w, h)
        if self.bNight then
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, h)
            return
        end

        surface.SetDrawColor(cBg)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(mOpaqueBottom)
        surface.SetDrawColor(cGlowSun)
        surface.DrawTexturedRect(0, h - iGlowH, w, iGlowH)

        -- Étoiles : opacité .12 <-> .65 (keyframes "tw")
        local fNow = RealTime()
        for i = 1, #tStars do
            local st = tStars[i]
            local f = 0.5 - 0.5 * math.cos((fNow + st.fPhase) * st.fSpeed)
            surface.SetDrawColor(255, 255, 255, 31 + 135 * f)
            surface.DrawRect(st.x, st.y, st.s, st.s)
        end
    end

    -- Contenu (masqué en mode nuit), fondu d'entrée comme #stage
    local vStage = frame:Add("DPanel")
    vStage:SetPos(0, 0)
    vStage:SetSize(W, H)
    vStage:SetAlpha(0)
    vStage:AlphaTo(255, 0.45, 0.05)

    -- Mode nuit : écran noir, n'importe quelle touche ou clic pour sortir
    local vNight = frame:Add("DPanel")
    vNight:SetPos(0, 0)
    vNight:SetSize(W, H)
    vNight:SetVisible(false)
    vNight:SetCursor("hand")

    local iKeyLast = KEY_LAST or 106
    local tKeyPrev = {}

    local function ExitNight()
        if not frame.bNight then return end
        frame.bNight = false
        vNight:SetVisible(false)
        vStage:SetVisible(true)
    end

    local function EnterNight()
        if frame.bNight then return end
        frame.bNight = true
        vStage:SetVisible(false)
        vNight.fStart = RealTime()
        vNight.iLeft = nil
        vNight.bQuiet = false
        vNight:SetVisible(true)
        -- état des touches à l'entrée : seule une NOUVELLE pression fait sortir
        for i = 1, iKeyLast do tKeyPrev[i] = input.IsKeyDown(i) end
        frame.fNextKeyScan = 0
    end

    -- Touche : événement VGUI si le cadre a le focus, sinon lecture brute du
    -- clavier 20 fois par seconde (marche quel que soit le focus)
    function frame:OnKeyCodePressed()
        if self.bNight then ExitNight() end
    end

    function frame:Think()
        if not self.bNight then return end
        local fNow = RealTime()
        if fNow < self.fNextKeyScan then return end
        self.fNextKeyScan = fNow + 0.05
        for i = 1, iKeyLast do
            local bDown = input.IsKeyDown(i)
            if bDown and not tKeyPrev[i] then
                ExitNight()
                return
            end
            tKeyPrev[i] = bDown
        end
    end

    function vNight:OnMousePressed()
        ExitNight()
    end

    local iNightGap = R(0.45)
    function vNight:Paint(w, h)
        if self.bQuiet then return end
        -- "Ce message disparaît dans : 30s" puis plus rien
        local iLeft = 30 - math.floor(RealTime() - self.fStart)
        if iLeft <= 0 then
            self.bQuiet = true
            return
        end
        if iLeft ~= self.iLeft then
            self.iLeft = iLeft
            self.sCd = "Ce message disparaît dans : " .. iLeft .. "s"
        end
        draw.SimpleText(sNightHint, tF.nightTitle, w / 2, h / 2 - iNightGap / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(self.sCd, tF.nightSub, w / 2, h / 2 + iNightGap / 2, cNightSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- ------------------------------------------------------------------------
    -- Barre du haut : logo, titre, son, mode nuit, quitter
    -- ------------------------------------------------------------------------
    local iTopPadX = R(2.2)
    local iTopCY = R(1.5) + R(1.55)
    local iTopH = R(1.5) * 2 + R(3.1)

    -- Logo serveur (SF4.Config.LogoImgur), "cover" dans 9.5 x 3rem ; tuile
    -- soleil si pas de logo ou s'il n'est pas arrivé au bout de 1.5 s
    local sLogo = (isstring(t.logo) and t.logo ~= "") and t.logo or nil
    local iLogoW, iLogoH = R(9.5), R(3)
    local iTile, iTileR, iTileGlyph = R(3.1), R(0.95), R(1.6)
    local fLogoFallbackAt = RealTime() + 1.5
    local mLogo
    if sLogo then
        mLogo = SUI.WebMaterial(sLogo, function(m) mLogo = m end)
    end
    local iBrandTextX = iTopPadX + (sLogo and iLogoW or iTile) + R(0.95)
    local iBrandOffT, iBrandOffB = R(0.14), R(0.08)

    local iBtnS = R(2.8)
    local iBtnY = iTopCY - math.Round(iBtnS / 2)
    local iTopGap = R(0.9)

    local vQuit = vStage:Add("SunsetAFK.Button")
    vQuit.iRadius = R(0.8)
    vQuit:SetColors(cQuitBg, C.Red, cQuitLine, C.Red, C.Red, C.White)
    vQuit:SetContent("logout", R(1), "Quitter la zone AFK", tF.quit, R(0.6))
    vQuit:SetSize(vQuit:GetContentWide(R(1.35)), iBtnS)
    vQuit:SetPos(W - iTopPadX - vQuit:GetWide(), iBtnY)
    function vQuit:OnHover() Snd("hover") end
    function vQuit:DoClick()
        Snd("click")
        RunConsoleCommand("sunsetAFK_returnFromAFK")
    end

    local vNightBtn = vStage:Add("SunsetAFK.Button")
    vNightBtn.iRadius = R(0.8)
    vNightBtn:SetColors(cBtnBg, cBtnBgH, cBtnLine, cBtnLineH, C.Muted, C.White)
    vNightBtn:SetContent("moon", R(1.15))
    vNightBtn:SetSize(iBtnS, iBtnS)
    vNightBtn:SetPos(vQuit:GetX() - iTopGap - iBtnS, iBtnY)
    function vNightBtn:DoClick()
        Snd("click")
        EnterNight()
    end

    local vSound = vStage:Add("SunsetAFK.Button")
    vSound.iRadius = R(0.8)
    vSound:SetSize(iBtnS, iBtnS)
    vSound:SetPos(vNightBtn:GetX() - iTopGap - iBtnS, iBtnY)

    -- Son coupé : icône et liseré rouges (même au survol, comme .iconBtn.off)
    local function RefreshSound()
        if tState.bSound then
            vSound:SetContent("soundon", R(1.15))
            vSound:SetColors(cBtnBg, cBtnBgH, cBtnLine, cBtnLineH, C.Muted, C.White)
        else
            vSound:SetContent("soundoff", R(1.15))
            vSound:SetColors(cBtnBg, cBtnBgH, cOffLine, cOffLine, C.Red, C.Red)
        end
    end
    RefreshSound()

    function vSound:DoClick()
        tState.bSound = not tState.bSound
        RefreshSound()
        Snd("click")
    end

    -- ------------------------------------------------------------------------
    -- Zone centrale : titre, motivation, "En AFK depuis", cartes
    -- ------------------------------------------------------------------------

    -- "ZONE AFK" : lettres espacées (.14em), dégradé orange -> corail par lettre
    local tHero = BuildSpaced("ZONE AFK", tF.hero, R(3.4 * 0.14))
    for i, tL in ipairs(tHero) do
        local f = (#tHero > 1) and ((i - 1) / (#tHero - 1)) or 0
        tL[3] = SUI.LerpColor(f, C.Acc1, C.Acc2, Color(0, 0, 0))
    end
    local iHeroH = draw.GetFontHeight(tF.hero)
    local iHeroX = math.Round((W - tHero.iWide) / 2)

    local tMotiv = SUI.Wrap(sMotivation, tF.heroSub, W - R(4))
    local iMotivStep = R(0.95 * 1.4)

    -- Pastille "En AFK depuis HH:MM:SS"
    local sElapsedLabel = "En AFK depuis "
    local iPillPadX, iPillGap, iClock = R(1.05), R(0.55), R(0.95)
    local iPillH = R(0.5) * 2 + R(1.12)
    local iPillR = math.floor(iPillH / 2)
    local iLabelW = SUI.TextSize(sElapsedLabel, tF.small)

    -- Pied de page : "Tu gagnes <b>500 €</b> par minute et <b>1 Suncoin</b> ..."
    local tFoot = {
        { "Tu gagnes ", tF.foot, C.Muted2 },
        { FormatSpaced(iMoneyPerGen) .. " €", tF.small, C.Acc1 },
        { " par minute et ", tF.foot, C.Muted2 },
        { FormatSpaced(iSunShown) .. " Suncoin", tF.small, C.Acc1 },
        { " toutes les " .. iSunMinutes .. " minutes tant que tu restes ici.", tF.foot, C.Muted2 },
    }
    local iFootW = 0
    for _, tSeg in ipairs(tFoot) do
        tSeg[4] = SUI.TextSize(tSeg[1], tSeg[2])
        iFootW = iFootW + tSeg[4]
    end
    local iFootH = R(1.5) + R(0.8 * 1.4) + R(1.8)
    local iFootCY = H - R(1.8) - math.Round(R(0.8 * 1.4) / 2)
    local iFootX = math.Round((W - iFootW) / 2)

    -- Cartes
    local fNow = RealTime()
    local vMoney = vStage:Add("SunsetAFK.Card")
    vMoney:Setup({
        tTheme = tThemes.money,
        sIcon = "wallet",
        sName = "Argent",
        sRate = FormatSpaced(iMoneyPerGen) .. " € / min",
        tF = tF,
        fPeriod = fMoneyPeriod,
        fDeadline = fNow + JsOr(t.moneyRemaining, t.moneySeconds, 60),
        fnFormat = function(n) return FormatSpaced(n) .. " €" end,
    })

    local vSun = vStage:Add("SunsetAFK.Card")
    vSun:Setup({
        tTheme = tThemes.sun,
        sIcon = "star",
        sName = "Suncoins",
        sRate = FormatSpaced(iSunShown) .. " Suncoin / " .. iSunMinutes .. " min",
        tF = tF,
        fPeriod = fSunPeriod,
        fDeadline = fNow + JsOr(t.sunRemaining, t.sunSeconds, 600),
        fnFormat = function(n) return FormatSpaced(n) end,
    })

    -- Centrage vertical du bloc titre + cartes entre la barre et le pied
    local iCardGap = R(1.6)
    local iCardH = vMoney:GetTall()
    local iHeroBlockH = iHeroH + R(0.5) + #tMotiv * iMotivStep + R(1) + iPillH
    local iContentH = iHeroBlockH + R(2.2) + iCardH
    local iMidH = H - iFootH - iTopH
    local iHeroY = iTopH + math.max(0, math.Round((iMidH - iContentH) / 2))
    local iMotivY = iHeroY + iHeroH + R(0.5)
    local iPillY = iMotivY + #tMotiv * iMotivStep + R(1)
    local iPillCY = iPillY + math.Round(iPillH / 2)
    local iCardsY = iPillY + iPillH + R(2.2)

    local iCardsX = math.Round((W - vMoney:GetWide() * 2 - iCardGap) / 2)
    vMoney:SetPos(iCardsX, iCardsY)
    vSun:SetPos(iCardsX + vMoney:GetWide() + iCardGap, iCardsY)

    function vStage:Paint(w, h)
        local fT = RealTime()

        -- Logo serveur ou tuile soleil
        if mLogo then
            SUI.DrawMaterialCover(mLogo, iTopPadX, iTopCY - iLogoH / 2, iLogoW, iLogoH)
        elseif not sLogo or fT > fLogoFallbackAt then
            AccentBox(iTileR, iTopPadX, iTopCY - iTile / 2, iTile, iTile)
            SUI.DrawIconC("sun", iTopPadX + iTile / 2, iTopCY, iTileGlyph, C.White)
        end
        draw.SimpleText("Zone AFK", tF.brand, iBrandTextX, iTopCY + iBrandOffT, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sWelcome, tF.brandSub, iBrandTextX, iTopCY + iBrandOffB, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Titre + motivation
        DrawSpaced(tHero, iHeroX, iHeroY, nil, TEXT_ALIGN_TOP)
        for i = 1, #tMotiv do
            draw.SimpleText(tMotiv[i], tF.heroSub, w / 2, iMotivY + (i - 0.5) * iMotivStep, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- "En AFK depuis" : texte et largeur refaits une fois par seconde
        local iSec = math.ceil(fT - tState.fOpenAt)
        if iSec ~= self.iElapsedSec then
            self.iElapsedSec = iSec
            self.sElapsed = FormatDuration(iSec)
            self.iPillW = iPillPadX * 2 + iClock + iPillGap + iLabelW + SUI.TextSize(self.sElapsed, tF.small)
            self.iPillX = math.Round((w - self.iPillW) / 2)
        end
        SUI.BoxStroke(iPillR, self.iPillX, iPillY, self.iPillW, iPillH, cPillBg, cBtnLine)
        local x = self.iPillX + iPillPadX
        SUI.DrawIcon("clock", x, iPillCY - iClock / 2, iClock, C.Acc1)
        x = x + iClock + iPillGap
        draw.SimpleText(sElapsedLabel, tF.small, x, iPillCY, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self.sElapsed, tF.small, x + iLabelW, iPillCY, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Pied de page
        local xF = iFootX
        for i = 1, #tFoot do
            local tSeg = tFoot[i]
            draw.SimpleText(tSeg[1], tSeg[2], xF, iFootCY, tSeg[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            xF = xF + tSeg[4]
        end
    end

    -- ------------------------------------------------------------------------
    -- API conservée pour clientside/network.lua (événements de génération)
    -- ------------------------------------------------------------------------
    frame.moneyFrame = {
        onGeneration = function()
            if not IsValid(vMoney) then return end
            vMoney:OnGain(iMoneyPerGen, "+" .. FormatSpaced(iMoneyPerGen) .. " €")
            Snd("money")
        end
    }
    frame.sunCoinFrame = {
        onGeneration = function()
            if not IsValid(vSun) then return end
            vSun:OnGain(iSunPerGen, "+" .. FormatSpaced(iSunPerGen) .. " Suncoin" .. (iSunPerGen > 1 and "s" or ""))
            Snd("sun")
        end
    }

    sunsetAFK.ui.body = frame
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(frame) end
    return frame

end

-- Fermeture douce : fondu puis suppression (appelée par sunsetAFK.ui.closeBody)
function sunsetAFK.ui.closeBodyLua(frame)

    if not IsValid(frame) or frame.bClosing then return end
    frame.bClosing = true

    frame:SetMouseInputEnabled(false)
    frame:SetKeyboardInputEnabled(false)
    frame:AlphaTo(0, 0.22, 0, function()
        if IsValid(frame) then frame:Remove() end
    end)

    -- Filet de sécurité si l'animation ne tourne pas
    timer.Simple(0.35, function()
        if IsValid(frame) then frame:Remove() end
    end)

end

-- Écran AFK Lua opaque et plein écran : le monde derrière n'est jamais vu,
-- on ne le rend pas (gros gain GPU/CPU sur une session AFK de plusieurs heures).
-- Seulement une fois le fondu d'ouverture terminé (alpha 255).
hook.Add("RenderScene", "SunsetAFK:LuaSkipWorld", function()
    local frame = sunsetAFK and sunsetAFK.ui and sunsetAFK.ui.body
    if IsValid(frame) and frame.bSunsetLua and frame:IsVisible() and frame:GetAlpha() >= 255 then
        return true
    end
end)
]=])

