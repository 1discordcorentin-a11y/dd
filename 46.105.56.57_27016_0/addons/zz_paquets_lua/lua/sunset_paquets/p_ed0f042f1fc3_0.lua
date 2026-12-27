-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_ed0f042f1fc3.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/client/cl_network.lua",[=[
-- When a player do a action with a menu and receive a response
net.Receive("MKMeth:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkmeth_panel" then return end

        ePanel.iMenuId = 1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkmeth_panel" then return end

        MKMeth:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKMeth:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    -- L'eye trace est identique pour tous les panels d'une même frame : on le calcule une seule fois.
    local iFrame = FrameNumber()
    if w3d.tCache.iTraceFrame ~= iFrame then
        w3d.tCache.iTraceFrame = iFrame
        w3d.tCache.tTrace = pLocal:GetEyeTrace()
    end

    local tTrace = w3d.tCache.tTrace
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable
    w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/libraries/cl_wasiedimgur.lua",[=[
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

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

    http.Fetch(sImageLink, function(sData)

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

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if WasiedImgur.Downloading[sLink] then return end
    WasiedImgur.Downloading[sLink] = true

    -- Insert it to the download queue
    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)
                
                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                fcHasCallback(mMaterial)

                -- Trigger the next download if there's any
                if WasiedImgur.DownloadQueue[1] then
                    WasiedImgur.DownloadQueue[1].fcDo()
                end

            end, function(sError)

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                print("WasiedImgur Error: ", sError)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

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
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/sh_config.lua",[=[
-- Distance to see the meth tablet
MKMeth.Config.DistanceMethTablet = 500 ^ 2

-- Distance to take action on the tablet
MKMeth.Config.DistanceActionTablet = 150 ^ 2

-- Jobs who can use the tablet and sell
MKMeth.Config.JobsTablet = {
    ["Meth"] = true,
}

-- Logo of the meth system
MKMeth.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Icon of basket
MKMeth.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of meth
MKMeth.Config.PriceMeth = 17000

-- Time to produce a meth
MKMeth.Config.TimeToProduce = 60

-- Percent of produce per level
MKMeth.Config.PercentProducePerLevel = 0.02

-- Default amount of meth produced
MKMeth.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKMeth.Config.DefaultMaxStock = 5

-- Price of a stock
MKMeth.Config.StockPrice = 10

-- Max level on a tablet
MKMeth.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKMeth.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKMeth.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale de meth, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Boost de revente",
        sDesc = "Augmente le prix de revente de votre production. Obtenez des marges plus élevées et maximisez vos revenus à chaque transaction.",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_speed"] = {
        bIsBoost = true,
        sName = "Boost de vitesse",
        sDesc = "Accélère le processus de croissance de vos plants, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre production, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },
    
    ["produc_auto"] = {
        bIsBoost = false,
        sName = "Production automatique",
        sDesc = "Automatise la récolte de votre production. Détendez-vous pendant que vos machines travaillent pour vous !",
        iCoinsPrice = 500,
        iMaxLevel = 1,
        iBoostPerLevel = 3600
    },
    
    ["boost_stock"] = {
        bIsBoost = true,
        sName = "Stockage amélioré",
        sDesc = "Augmente la capacité de stockage de vos ingrédients essentiels à la production. Ne laissez plus une pénurie freiner vos activités lucratives !",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 1
    },

}]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/sh_constants.lua",[=[
MKMeth.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKMeth.Constants["cColors"] = {

	["white"] = color_white,

    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

	["gray_bg1"] = Color(114, 110, 110),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),
    ["green_bg4"] = Color(39, 174, 96),
    ["green_bg5"] = Color(76, 209, 55),

	["yellow_bg1"] = Color(253, 138, 7),
	["yellow_bg2"] = Color(221, 112, 10)

}

-- Query allowed types
MKMeth.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/shared/sh_functions.lua",[=[
-- Get a const from the table MKMeth.Constants
function MKMeth:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKMeth.Constants[sCategoryName] then
        return false, error("MKMeth.Constants[sCategory] is not a valid category")
    end

    return MKMeth.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKMeth.Utils
function MKMeth:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKMeth:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKMeth.Constants
function MKMeth:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKMeth.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKMeth.Constants
function MKMeth:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKMeth.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKMeth:GetFormattedTime(iTime, iType)

    iTime = iTime or 60
    iType = iType or 4

    local iHours = math.floor(iTime / 3600)
    local iMinutes = math.floor((iTime % 3600) / 60)
    local iRemainSeconds = iTime % 60

    local tTypes = {
        [1] = iHours,
        [2] = iMinutes,
        [3] = iRemainSeconds,
        [4] = iTime
    }

    return tTypes[iType]

end

-- Find a package by his unique id
function MKMeth:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = MKMeth.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end

function MKMeth:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKMeth.Config.DefaultMaxStock * iBoost)

end

function MKMeth:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKMeth.Config.TimeToProduce / iTime)

end

function MKMeth:CalculateValuesMeth(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iMethAmount = math.Round(eEntity:GetMethAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKMeth.Config.PriceMeth * iMethAmount) * iBoost)

end

function MKMeth:CalculateValuesMethPlayer(iResellBoost, iMethAmount)

    iResellBoost = iResellBoost or 0
    iMethAmount = iMethAmount or 0

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKMeth.Config.PriceMeth * iMethAmount) * iBoost)

end

-- Calculate the sound level of the entity
function MKMeth:CalculateSoundLevel(iBoostLevel)

    iBoostLevel = iBoostLevel or 0
    local tBoosts = {
        [0] = 70,
        [1] = 52.5,
        [2] = 35,
        [3] = 17.5,
        [4] = 0
    }

    return tBoosts[iBoostLevel]

end

function MKMeth:CalculateAmountMeth(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKMeth.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKMeth.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKMeth.Config.DefaultAmountProduce * iBoost) + (MKMeth.Config.DefaultAmountProduce * iAmountPerLevel))

end]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","itemstore/items/mkweed_resellbox.lua",[=[
ITEM.Name = "Boîte de Weed"
ITEM.Description = "Quelques kilos par ici."
ITEM.Model = "models/props_junk/cardboard_box003a.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("WeedAmount", ent:GetWeedAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_amount = self:GetData("WeedAmount")
	if m_amount then
		ent:SetWeedAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
    ent:CPPISetOwner(ply)
end]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/client/cl_functions.lua",[=[
MKWeed.ScrW = MKWeed.ScrW or ScrW()
MKWeed.ScrH = MKWeed.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKWeed.ScrW end
RY = RY or function(y) return y / 1080 * MKWeed.ScrH end

function MKWeed:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKWeed:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKWeed:Font:3D2D:%s:%i" or "MKWeed:Font:%s:%i")):format(sFont, iSize)

    if not MKWeed.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKWeed.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKWeed:Font3D2D(sFont, iSize)
    return MKWeed:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKWeed:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKWeed:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKWeed:OnScreenSizeChanged", function()

    MKWeed.ScrW = ScrW()
    MKWeed.ScrH = ScrH()

    MKWeed.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/client/cl_interfaces.lua",[=[
-- Show the start menu
function MKWeed:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendiquer cette tente", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the main menu
function MKWeed:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKWeed:Font3D2D("Bold", 150), 525, 295, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKWeed:Font3D2D("Bold", 150), 1830, 295, MKWeed:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Weed Produite: %s kg"):format(iWeedAmount), MKWeed:Font3D2D("Bold", 160), 3565/2, 1080, MKWeed:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Voir la production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendre la production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKWeed:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKWeed:Font3D2D("Bold", 180), 3565/2, 1530, MKWeed:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKWeed:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKWeed:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKWeed:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKWeed:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKWeed:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    local tConfig = MKWeed.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 660, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKWeed:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKWeed:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKWeed:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKWeed:Font3D2D("Bold", 150), 525, 295, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKWeed:Font3D2D("Bold", 150), 1830, 295, MKWeed:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Graines: %i/%i"):format(iStockSeed, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 730, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Terre: %i/%i"):format(iStockSoil, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1020, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Eau: %i/%i"):format(iStockWater, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1310, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Engrais: %i/%i"):format(iStockFertilizer, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1600, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Weed Produite: %s kg"):format(iWeedAmount), MKWeed:Font3D2D("Bold", 150), 2650, 760, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(MKWeed:CalculateValuesWeed(eEntity))), MKWeed:Font3D2D("Bold", 150), 2650, 1160, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKWeed:GetColor("blue_bg2"))

    local iCalcProduc = MKWeed:CalculatuteProducTime(eEntity)

    local iElapsed = eEntity:GetProducStarted() and math.max(CurTime() - eEntity:GetProducStartTime(), 0) or 0
    local iFrac = math.Clamp(iElapsed / iCalcProduc, 0, 1)

    local iPercentage = iFrac * 100
    iLerpTime = Lerp(FrameTime() * 2, iLerpTime, iFrac * 1550)

    draw.RoundedBox(0, 1885, 1400, iLerpTime, 340, MKWeed:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKWeed:Font3D2D("Bold", 150), 2650, 1560, MKWeed:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [0] = function(eEntity) MKWeed:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKWeed:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKWeed:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKWeed:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKWeed:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKWeed:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKWeed:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKWeed:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKWeed:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKWeed:ShowProducMenu(eEntity) end

}

function MKWeed:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/client/cl_network.lua",[=[
-- When a player do a action with a menu and receive a response
net.Receive("MKWeed:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkweed_panel" then return end

        ePanel.iMenuId = 1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkweed_panel" then return end

        MKWeed:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKWeed:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = pLocal:GetEyeTrace()
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable.
    -- Reuse the existing table when possible to avoid allocating one per frame (GC pressure).
    local tButton = w3d.tCache.tButtons[sId]
    if tButton then
        tButton.x, tButton.y, tButton.w, tButton.h = x, y, w, h
        tButton.bHovered = bHovered
        tButton.fcCallback = fcCallback
        tButton.iLastTime = SysTime()
        tButton.iCooldown = os.time()
        tButton.bNoButton = bNoButton
    else
        w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }
    end

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/libraries/cl_wasiedimgur.lua",[=[
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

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

    http.Fetch(sImageLink, function(sData)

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

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if WasiedImgur.Downloading[sLink] then return end
    WasiedImgur.Downloading[sLink] = true

    -- Insert it to the download queue
    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)
                
                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                fcHasCallback(mMaterial)

                -- Trigger the next download if there's any
                if WasiedImgur.DownloadQueue[1] then
                    WasiedImgur.DownloadQueue[1].fcDo()
                end

            end, function(sError)

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                print("WasiedImgur Error: ", sError)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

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
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/sh_config.lua",[=[
-- Distance to see the weed tablet
MKWeed.Config.DistanceWeedTablet = 500 ^ 2

-- Distance to take action on the tablet
MKWeed.Config.DistanceActionTablet = 150 ^ 2

-- Jobs who can use the tablet and sell
MKWeed.Config.JobsTablet = {
    ["Cannabis EasyRP"] = true,
}

-- Logo of the weed system
MKWeed.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Icon of basket
MKWeed.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of weed
MKWeed.Config.PriceWeed = 17000

-- Time to produce a weed
MKWeed.Config.TimeToProduce = 60

-- Percent of produce per level
MKWeed.Config.PercentProducePerLevel = 0.02

-- Default amount of weed produced
MKWeed.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKWeed.Config.DefaultMaxStock = 5

-- Price of a stock
MKWeed.Config.StockPrice = 10

-- Max level on a tablet
MKWeed.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKWeed.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKWeed.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale de cannabis, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Boost de revente",
        sDesc = "Augmente le prix de revente de votre production. Obtenez des marges plus élevées et maximisez vos revenus à chaque transaction.",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_speed"] = {
        bIsBoost = true,
        sName = "Boost de vitesse",
        sDesc = "Accélère le processus de croissance de vos plants, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre production, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },
    
    ["produc_auto"] = {
        bIsBoost = false,
        sName = "Production automatique",
        sDesc = "Automatise la récolte de votre production. Détendez-vous pendant que vos machines travaillent pour vous !",
        iCoinsPrice = 500,
        iMaxLevel = 1,
        iBoostPerLevel = 3600
    },
    
    ["boost_stock"] = {
        bIsBoost = true,
        sName = "Stockage amélioré",
        sDesc = "Augmente la capacité de stockage de vos ingrédients essentiels à la production. Ne laissez plus une pénurie freiner vos activités lucratives !",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 1
    },

}]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/sh_constants.lua",[=[
MKWeed.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKWeed.Constants["cColors"] = {

	["white"] = color_white,

    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

	["gray_bg1"] = Color(114, 110, 110),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),
    ["green_bg4"] = Color(39, 174, 96),
    ["green_bg5"] = Color(76, 209, 55),

	["yellow_bg1"] = Color(253, 138, 7),
	["yellow_bg2"] = Color(221, 112, 10)

}

-- Query allowed types
MKWeed.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_drogue_weedsystem/lua/","mkweed/shared/sh_functions.lua",[=[
-- Get a const from the table MKWeed.Constants
function MKWeed:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKWeed.Constants[sCategoryName] then
        return false, error("MKWeed.Constants[sCategory] is not a valid category")
    end

    return MKWeed.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKWeed.Utils
function MKWeed:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKWeed:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKWeed.Constants
function MKWeed:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKWeed.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKWeed.Constants
function MKWeed:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKWeed.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKWeed:GetFormattedTime(iTime, iType)

    iTime = iTime or 60
    iType = iType or 4

    local iHours = math.floor(iTime / 3600)
    local iMinutes = math.floor((iTime % 3600) / 60)
    local iRemainSeconds = iTime % 60

    local tTypes = {
        [1] = iHours,
        [2] = iMinutes,
        [3] = iRemainSeconds,
        [4] = iTime
    }

    return tTypes[iType]

end

-- Find a package by his unique id
function MKWeed:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = MKWeed.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end

function MKWeed:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKWeed.Config.DefaultMaxStock * iBoost)

end

function MKWeed:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKWeed.Config.TimeToProduce / iTime)

end

function MKWeed:CalculateValuesWeed(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iWeedAmount = math.Round(eEntity:GetWeedAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKWeed.Config.PriceWeed * iWeedAmount) * iBoost)

end

function MKWeed:CalculateValuesWeedPlayer(iResellBoost, iWeedAmount)

    iResellBoost = iResellBoost or 0
    iWeedAmount = iWeedAmount or 0

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKWeed.Config.PriceWeed * iWeedAmount) * iBoost)

end

-- Calculate the sound level of the entity
function MKWeed:CalculateSoundLevel(iBoostLevel)

    iBoostLevel = iBoostLevel or 0
    local tBoosts = {
        [0] = 70,
        [1] = 52.5,
        [2] = 35,
        [3] = 17.5,
        [4] = 0
    }

    return tBoosts[iBoostLevel]

end

function MKWeed:CalculateAmountWeed(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKWeed.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKWeed.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKWeed.Config.DefaultAmountProduce * iBoost) + (MKWeed.Config.DefaultAmountProduce * iAmountPerLevel))

end]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/client/cl_functions.lua",[=[
MKFood.ScrW = MKFood.ScrW or ScrW()
MKFood.ScrH = MKFood.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKFood.ScrW end
RY = RY or function(y) return y / 1080 * MKFood.ScrH end

function MKFood:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKFood:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKFood:Font:3D2D:%s:%i" or "MKFood:Font:%s:%i")):format(sFont, iSize)

    if not MKFood.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKFood.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKFood:Font3D2D(sFont, iSize)
    return MKFood:Font(sFont, iSize, nil, true)
end
]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKFood:OnScreenSizeChanged", function()

    MKFood.ScrW = ScrW()
    MKFood.ScrH = ScrH()

    MKFood.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = pLocal:GetEyeTrace()
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable.
    -- Reuse the existing table instead of allocating a fresh one every frame
    -- (this runs once per button per frame, so the GC churn was significant).
    local tButton = w3d.tCache.tButtons[sId]
    if tButton then
        tButton.x, tButton.y, tButton.w, tButton.h = x, y, w, h
        tButton.bHovered = bHovered
        tButton.fcCallback = fcCallback
        tButton.iLastTime = SysTime()
        tButton.iCooldown = os.time()
        tButton.bNoButton = bNoButton
    else
        w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }
    end

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/sh_config.lua",[=[
-- Distance to see the 3D2D on the entities
MKFood.Config.Distance3D2D = 200 ^ 2

-- Distance to be able to spawn a new entity
MKFood.Config.DistanceSpawn = 1000 ^ 2

-- Ranks who can have a discount on all of the price
MKFood.Config.RanksDiscount = {
    ["superadmin"] = 0.80, -- 80% of the price to pay
    ["viplegendary"] = 0.50,
    ["vipdiamond"] = 0.75,
    ["vipor"] = 0.90, -- 80% of the price to pay
}
]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/sh_constants.lua",[=[
MKFood.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKFood.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(255, 9, 9),
	["green_bg2"] = Color(214, 26, 26),
	["green_bg3"] = Color(214, 26, 26),

}

-- Query allowed types
MKFood.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_foodsystem/lua/","mkfood/shared/sh_functions.lua",[=[
-- Get a const from the table MKFood.Constants
function MKFood:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKFood.Constants[sCategoryName] then
        return false, error("MKFood.Constants[sCategory] is not a valid category")
    end

    return MKFood.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKFood.Utils
function MKFood:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKFood:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKFood.Constants
function MKFood:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKFood.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKFood.Constants
function MKFood:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKFood.Constants["cColors"][sColorName]

end

-- Get the price of a item by the rank of a player
function MKFood:GetDiscountPrice(pPlayer, iAmount)
   
	if not IsValid(pPlayer) or not isnumber(iAmount) then return end
    -- La meilleure réduction entre le grade SAM et le VIP (à part depuis le 14/12/2026, addon sunseteasy_vip)
    local sGroup = SunsetVIP and SunsetVIP.MeilleureCle(pPlayer, MKFood.Config.RanksDiscount, true) or pPlayer:GetUserGroup()
    if not isnumber(MKFood.Config.RanksDiscount[sGroup]) then return iAmount end
    
    local iFinalPourcent = MKFood.Config.RanksDiscount[sGroup]
    return (iAmount * iFinalPourcent)
    
end]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/client/cl_functions.lua",[=[
MKGunS.ScrW = MKGunS.ScrW or ScrW()
MKGunS.ScrH = MKGunS.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKGunS.ScrW end
RY = RY or function(y) return y / 1080 * MKGunS.ScrH end

function MKGunS:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKGunS:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKGunS:Font:3D2D:%s:%i" or "MKGunS:Font:%s:%i")):format(sFont, iSize)

    if not MKGunS.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKGunS.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKGunS:Font3D2D(sFont, iSize)
    return MKGunS:Font(sFont, iSize, nil, true)
end]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKGunS:OnScreenSizeChanged", function()

    MKGunS.ScrW = ScrW()
    MKGunS.ScrH = ScrH()

    MKGunS.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/client/cl_register.lua",[=[
--[[
    MKGunS - Caisse enregistreuse (client)

    Menu DHTML volontairement "vieux site web des années 2000" : fond blanc,
    Times New Roman, tableaux à bordures, boutons gris biseautés, marquee.
    Fausse fenêtre Internet Explorer par-dessus le jeu.

    Pattern F4 / marketplace : HTML en long-string, payload injecté via
    __PAYLOAD__, bridge JS->Lua "gmod.*".
]]--

local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
:root{
  --silver:#d4d0c8; --silverDark:#808080; --silverLight:#ffffff;
  --navy:#000080; --blue2:#1084d0;
  --link:#0000EE; --visited:#551A8B;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 56, 100vw / 96))}
body{font-family:'Times New Roman',Times,serif;width:100vw;height:100vh;overflow:hidden;background:transparent;display:flex;align-items:center;justify-content:center}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(0,0,0,.45)}

/* ---------- Fausse fenêtre IE ---------- */
#win{position:relative;z-index:1;width:66rem;height:48rem;display:flex;flex-direction:column;background:var(--silver);border:2px outset var(--silverLight);box-shadow:.4rem .4rem 0 rgba(0,0,0,.35)}
#titlebar{height:1.7rem;flex-shrink:0;display:flex;align-items:center;gap:.4rem;padding:0 .25rem 0 .45rem;background:linear-gradient(90deg,var(--navy),var(--blue2));color:#fff;font-family:Tahoma,Arial,sans-serif;font-size:.82rem;font-weight:bold}
#titlebar .tt{flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.winbtn{width:1.3rem;height:1.3rem;background:var(--silver);border:2px outset var(--silverLight);font-family:Tahoma,Arial,sans-serif;font-size:.75rem;font-weight:bold;color:#000;display:flex;align-items:center;justify-content:center;cursor:pointer}
.winbtn:active{border-style:inset}
#menubar{height:1.5rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 .6rem;font-family:Tahoma,Arial,sans-serif;font-size:.78rem;color:#000;border-bottom:1px solid var(--silverDark)}
#addrbar{height:1.9rem;flex-shrink:0;display:flex;align-items:center;gap:.5rem;padding:0 .5rem;font-family:Tahoma,Arial,sans-serif;font-size:.78rem;border-bottom:2px groove var(--silverLight)}
#addrbar .url{flex:1;background:#fff;border:2px inset var(--silverLight);padding:.15rem .4rem;font-size:.8rem;color:#000;white-space:nowrap;overflow:hidden}

/* ---------- La page ---------- */
#page{flex:1;min-height:0;overflow-y:scroll;overflow-x:hidden;background:#fff;color:#000;padding:.8rem 1rem 1.4rem;font-size:.95rem;cursor:default}
#page::-webkit-scrollbar{width:1rem}
#page::-webkit-scrollbar-track{background:var(--silver)}
#page::-webkit-scrollbar-thumb{background:var(--silver);border:2px outset var(--silverLight)}

a{color:var(--link);text-decoration:underline;cursor:pointer}
a.on{color:#CC0000;font-weight:bold;text-decoration:none}

h1{font-size:2.1rem;color:var(--navy);text-align:center;letter-spacing:.05em}
.slogan{text-align:center;font-style:italic;font-size:.95rem;margin-top:.1rem}
marquee{display:block;color:#CC0000;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.85rem;margin:.4rem 0}
hr{border:none;border-top:1px solid #808080;margin:.5rem 0}

table{border-collapse:collapse}
.navtbl{width:100%;background:#efefef;border:1px solid #808080;margin:.3rem 0 .7rem}
.navtbl td{padding:.35rem .4rem;text-align:center;font-family:Arial,Helvetica,sans-serif;font-size:.85rem}

.itemtbl{width:100%;border:1px solid #808080}
.itemtbl th{background:#c0c0c0;border:1px solid #808080;padding:.3rem .5rem;font-family:Arial,Helvetica,sans-serif;font-size:.85rem;text-align:left}
.itemtbl td{border:1px solid #a0a0a0;padding:.28rem .5rem;font-size:.92rem}
.itemtbl tr.alt td{background:#f2f2f2}
.itemtbl tr.cathead td{background:var(--navy);color:#fff;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.85rem;letter-spacing:.04em}
.prixtd{text-align:right;white-space:nowrap;font-family:'Courier New',monospace;font-weight:bold}

button{font-family:Tahoma,Arial,sans-serif;font-size:.8rem;color:#000;background:var(--silver);border:2px outset var(--silverLight);padding:.15rem .6rem;cursor:pointer}
button:active{border-style:inset}
button.big{font-size:.95rem;font-weight:bold;padding:.35rem .8rem;width:100%}

.carttbl{width:100%;border:2px solid var(--navy);background:#ffffcc}
.carttbl td.hd{background:var(--navy);color:#fff;font-family:Arial,Helvetica,sans-serif;font-weight:bold;padding:.35rem .5rem;font-size:.9rem}
.carttbl td{padding:.25rem .45rem;font-size:.88rem}
.cartline td{border-bottom:1px dotted #808080}
.qtylnk{font-family:'Courier New',monospace;font-weight:bold;text-decoration:none;color:var(--link)}
.tot{font-weight:bold;color:#CC0000;font-size:1rem;text-align:right;font-family:'Courier New',monospace}
.err{display:none;color:#CC0000;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.8rem;text-align:center;padding:.3rem 0;animation:blink 1s step-start infinite}
.err.show{display:block}
@keyframes blink{50%{opacity:0}}

.footer{text-align:center;font-family:Arial,Helvetica,sans-serif;font-size:.72rem;color:#555;margin-top:.8rem}
.counter{display:inline-block;background:#000;color:#00FF00;font-family:'Courier New',monospace;font-weight:bold;padding:.1rem .4rem;letter-spacing:.15em;border:1px solid #808080}
.constr{background:repeating-linear-gradient(45deg,#ffd700,#ffd700 .6rem,#000 .6rem,#000 1.2rem);color:#fff;text-align:center;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.8rem;padding:.15rem;margin-top:.6rem}
.constr span{background:#fff;color:#000;padding:0 .5rem}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="titlebar">
    <span class="tt" id="ttl">Commande fournisseur - Microsoft Internet Explorer</span>
    <div class="winbtn" onclick="uiClose()">_</div>
    <div class="winbtn" onclick="uiClose()">X</div>
  </div>
  <div id="menubar"><span>Fichier</span><span>Edition</span><span>Affichage</span><span>Favoris</span><span>Outils</span><span>?</span></div>
  <div id="addrbar"><span>Adresse</span><div class="url" id="url"></div><button onclick="uiClose()">OK</button></div>
  <div id="page">
    <h1 id="siteName"></h1>
    <div class="slogan" id="siteSlogan"></div>
    <marquee scrollamount="5" id="mq"></marquee>
    <hr>
    <table class="navtbl"><tr><td id="nav"></td></tr></table>
    <table width="100%"><tr>
      <td valign="top" style="padding-right:.8rem"><div id="items"></div></td>
      <td valign="top" width="34%"><div id="cart"></div></td>
    </tr></table>
    <div class="constr"><span>&#9888; Merci de respecter les lois en vigueur pour toute vente d'arme &agrave; feu &#9888;</span></div>
    <div class="footer">
      &copy; 1997-2026 <span id="siteName2"></span> &mdash; Meilleur affichage en 800x600 avec Internet Explorer 5.0<br>
      Vous &ecirc;tes le visiteur n&deg; <span class="counter" id="counter">000000</span> &mdash; webmaster@armurerie-easyrp.fr
    </div>
  </div>
</div>
<script>
var DATA = __PAYLOAD__;
var CART = {};   // id -> quantité
var CUR = 'ALL';

function snd(k){ try{ gmod.PlaySound(k); }catch(e){} }
function esc(s){ return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function fmt(n){ return DATA.moneyPrefix + String(n).replace(/\B(?=(\d{3})+(?!\d))/g,','); }

function uiClose(){ snd('click'); try{ gmod.Close(); }catch(e){} }

function setCat(i){ CUR = (i < 0) ? 'ALL' : DATA.cats[i]; snd('click'); renderNav(); renderItems(); }

function renderNav(){
    var h = '[ <a class="' + (CUR === 'ALL' ? 'on' : '') + '" onclick="setCat(-1)">Tout</a> ]';
    for (var i = 0; i < DATA.cats.length; i++){
        var c = DATA.cats[i];
        h += ' | [ <a class="' + (CUR === c ? 'on' : '') + '" onclick="setCat(' + i + ')">' + esc(c) + '</a> ]';
    }
    document.getElementById('nav').innerHTML = h;
}

function itemRow(it, alt){
    return '<tr class="' + (alt ? 'alt' : '') + '"><td>' + esc(it.name) + '</td>'
         + '<td class="prixtd">' + fmt(it.price) + '</td>'
         + '<td align="center"><button onclick="addCart(\'' + it.id + '\')">Ajouter au panier &gt;&gt;</button></td></tr>';
}

function renderItems(){
    var h = '<table class="itemtbl"><tr><th>Article</th><th style="text-align:right">Prix unitaire</th><th></th></tr>';

    if (CUR === 'ALL'){
        // Un seul en-tête par catégorie, même si les articles arrivent dans le désordre
        for (var c = 0; c < DATA.cats.length; c++){
            var cat = DATA.cats[c], rows = '', alt = false;
            for (var i = 0; i < DATA.items.length; i++){
                if (DATA.items[i].cat !== cat) continue;
                rows += itemRow(DATA.items[i], alt); alt = !alt;
            }
            if (rows) h += '<tr class="cathead"><td colspan="3">&raquo; ' + esc(cat) + '</td></tr>' + rows;
        }
    } else {
        var alt2 = false;
        for (var j = 0; j < DATA.items.length; j++){
            if (DATA.items[j].cat !== CUR) continue;
            h += itemRow(DATA.items[j], alt2); alt2 = !alt2;
        }
    }

    h += '</table>';
    document.getElementById('items').innerHTML = h;
}

function itemMax(it){ return (it && it.max) ? it.max : DATA.maxPerItem; }

function addCart(id){ modCart(id, 1); }
function modCart(id, d){
    snd('click');
    var max = itemMax(itemById(id));
    var q = (CART[id] || 0) + d;
    var over = q > max;
    if (over) q = max;
    if (q <= 0){ delete CART[id]; } else { CART[id] = q; }
    renderCart();
    if (over) showErr('Maximum ' + max + ' par article !');
}
function delCart(id){ snd('click'); delete CART[id]; renderCart(); }
function clearCart(){ snd('click'); CART = {}; renderCart(); }

// units = articles comptés dans le quota (cnt 0 = munitions, hors quota)
// pieces = tout ce qui est dans le panier
function cartTotals(){
    var units = 0, pieces = 0, price = 0;
    for (var id in CART){
        var it = itemById(id);
        if (!it) continue;
        if (it.cnt !== 0) units += CART[id];
        pieces += CART[id];
        price += CART[id] * it.price;
    }
    return { units: units, pieces: pieces, price: price };
}
function itemById(id){
    for (var i = 0; i < DATA.items.length; i++){ if (DATA.items[i].id === id) return DATA.items[i]; }
    return null;
}

var errTimer = null;
function showErr(msg){
    var el = document.getElementById('err');
    if (!el) return;
    el.innerHTML = esc(msg); el.classList.add('show');
    if (errTimer) clearTimeout(errTimer);
    errTimer = setTimeout(function(){ el.classList.remove('show'); }, 3000);
}

function renderCart(){
    var t = cartTotals();
    var h = '<table class="carttbl" width="100%">'
          + '<tr><td class="hd" colspan="4">VOTRE PANIER (' + t.units + '/' + DATA.maxTotalUnits + ')</td></tr>';
    var has = false;
    for (var id in CART){
        var it = itemById(id);
        if (!it) continue;
        has = true;
        h += '<tr class="cartline"><td>' + esc(it.name) + '</td>'
           + '<td nowrap align="center"><a class="qtylnk" onclick="modCart(\'' + id + '\',-1)">[-]</a> <b>' + CART[id] + '</b> <a class="qtylnk" onclick="modCart(\'' + id + '\',1)">[+]</a></td>'
           + '<td class="prixtd">' + fmt(it.price * CART[id]) + '</td>'
           + '<td><a class="qtylnk" onclick="delCart(\'' + id + '\')" style="color:#CC0000">[X]</a></td></tr>';
    }
    if (!has) h += '<tr><td colspan="4" align="center" style="padding:.8rem"><i>(votre panier est vide)</i></td></tr>';
    h += '<tr><td colspan="2"><b>TOTAL :</b></td><td class="tot" colspan="2">' + fmt(t.price) + '</td></tr>'
       + '<tr><td colspan="4"><div class="err" id="err"></div>'
       + '<button class="big" onclick="submitOrder()">&#10003; PASSER LA COMMANDE</button><br><br>'
       + '<button style="width:100%" onclick="clearCart()">Vider le panier</button></td></tr>'
       + '</table>';
    document.getElementById('cart').innerHTML = h;
}

function submitOrder(){
    snd('click');
    var t = cartTotals();
    if (t.pieces <= 0) return showErr('Votre panier est vide !');
    if (t.units > DATA.maxTotalUnits) return showErr('Maximum ' + DATA.maxTotalUnits + ' articles par commande (munitions non comptées) !');
    var lines = [];
    for (var id in CART) lines.push({ id: id, qty: CART[id] });
    try{ gmod.Order(JSON.stringify(lines)); }catch(e){}
}

// Init
document.getElementById('siteName').innerHTML = esc(DATA.siteName);
document.getElementById('siteName2').innerHTML = esc(DATA.siteName);
document.getElementById('siteSlogan').innerHTML = esc(DATA.siteSlogan);
document.getElementById('url').innerHTML = esc(DATA.siteURL);
document.getElementById('mq').innerHTML = '&#9733;&#9733;&#9733; Bienvenue ' + esc(DATA.player) + ' !!! Promotions toute l\'ann&eacute;e sur les fusils d\'assaut !!! Livraison imm&eacute;diate en caisse s&eacute;curis&eacute;e !!! &#9733;&#9733;&#9733;';
document.getElementById('counter').innerHTML = String(Math.floor(100000 + Math.random() * 899999));
renderNav(); renderItems(); renderCart();
try{ gmod.Ready(); }catch(e){}
</script>
</body>
</html>]==]

MKGunS.tRegisterUI = MKGunS.tRegisterUI or {}

-- Le payload (catalogue, prix, limites, habillage) est construit par le SERVEUR
-- et reçu à l'ouverture : une modification de sh_config.lua suivie de
-- "mkguns_reload" est prise en compte sans reconnexion ni redémarrage.
function MKGunS:OpenRegisterMenu(eEntity, sPayload)

    local tUI = self.tRegisterUI
    if IsValid(tUI.vFrame) then return end
    if not isstring(sPayload) or sPayload == "" then return end

    -- Client 32 bits : version Lua (cl_register_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and self.OpenRegisterMenuLua then return self:OpenRegisterMenuLua(eEntity, sPayload) end

    tUI.eEntity = eEntity

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then MKGunS:CloseRegisterMenu() end
    end
    function vFrame:Think()
        -- Ferme le menu si la caisse disparaît ou si on s'éloigne trop
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) or LocalPlayer():GetPos():DistToSqr(eRegister:GetPos()) > MKGunS.Config.Distance3D2D then
            MKGunS:CloseRegisterMenu()
        end
    end
    tUI.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    tUI.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() MKGunS:CloseRegisterMenu() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)
    vHTML:AddFunction("gmod", "Order", function(sJson)

        local tLines = util.JSONToTable(tostring(sJson or "")) or {}
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) then return end

        local iCount = math.min(#tLines, 32)

        net.Start("MKGunS:Register:Order")
            net.WriteEntity(eRegister)
            net.WriteUInt(iCount, 8)
            for i = 1, iCount do
                local t = tLines[i]
                net.WriteString(tostring(t.id or ""))
                net.WriteUInt(math.Clamp(math.floor(tonumber(t.qty) or 0), 0, 255), 8)
            end
        net.SendToServer()

    end)

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sPayload end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()

end

function MKGunS:CloseRegisterMenu()

    local tUI = self.tRegisterUI
    if IsValid(tUI.vFrame) then
        -- Menu Lua (32 bits) : fermeture animée du kit SunsetUI
        if tUI.vFrame.bSUI then tUI.vFrame:Close() else tUI.vFrame:Remove() end
    end
    tUI.vFrame = nil
    tUI.vHTML = nil
    tUI.eEntity = nil

end

net.Receive("MKGunS:Register:Open", function()
    local eEntity = net.ReadEntity()
    MKGunS:OpenRegisterMenu(eEntity, net.ReadString())
end)

net.Receive("MKGunS:Register:Result", function()
    if net.ReadBool() then
        MKGunS:CloseRegisterMenu()
    end
end)

-- Contenu d'une caisse de livraison (affiché sur le papier 3D2D de la caisse)
net.Receive("MKGunS:Register:CrateInfo", function()
    local eCrate = net.ReadEntity()
    local tContents = util.JSONToTable(net.ReadString()) or {}
    local tPaper = util.JSONToTable(net.ReadString() or "") or nil
    if IsValid(eCrate) then
        eCrate.tContents = tContents
        eCrate.tPaper = tPaper -- placement envoyé par le serveur (réglable à chaud)
    end
end)

-- La config a été rechargée : les caisses redemandent leurs infos au serveur
net.Receive("MKGunS:Register:Refresh", function()
    for _, eCrate in ipairs(ents.FindByClass("mkguns_deliverycrate")) do
        eCrate.tContents = nil
        eCrate.tPaper = nil
        eCrate.iNextRequest = 0
    end
end)
]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/client/cl_register_lua.lua",[=[
--[[
    MKGunS - Caisse enregistreuse en Lua pur (clients 32 bits)

    Même faux site "années 2000 dans Internet Explorer" que la version DHTML
    (cl_register.lua), dessiné en VGUI : biseaux Windows 98 en rectangles,
    marquee = texte qui défile, rayures du bandeau = polygones précalculés.
    Choisi par MKGunS:OpenRegisterMenu quand SunsetUI.UseLua() (client
    32 bits, ou "sunset_ui_lua 1" pour tester). Pas de palette Sunset ici,
    seules les polices passent par SunsetUI.Font.

    Panier : logique du JS reprise telle quelle (max par article it.max ou
    maxPerItem, quota maxTotalUnits vérifié à la commande, munitions cnt = 0
    hors quota). Commande envoyée comme le pont gmod.Order :
    net MKGunS:Register:Order (Entity, UInt8 nombre <= 32, String id + UInt8 qté).

    /!\ Ce fichier est chargé AVANT la librairie Sunset (ordre des autorun) :
    SunsetUI n'est jamais lu au chargement, seulement à l'ouverture.
]]--

MKGunS = MKGunS or {}

local SUI   -- kit SunsetUI (résolu à l'ouverture)
local fK = 1 -- rem de la page (min(vh/56, vw/96)) / rem du kit

local sClickSound = "garrysmod/ui_click.wav"

-- Couleurs du faux site (créées une fois)
local cSilver  = Color(212, 208, 200)   -- #d4d0c8
local cLight   = Color(255, 255, 255)
local cLight2  = Color(223, 223, 223)   -- #dfdfdf
local cDark    = Color(128, 128, 128)   -- #808080
local cDarker  = Color(64, 64, 64)      -- #404040
local cNavy    = Color(0, 0, 128)       -- #000080
local cBlue2   = Color(16, 132, 208)    -- #1084d0
local cBlack   = Color(0, 0, 0)
local cWhite   = Color(255, 255, 255)
local cLink    = Color(0, 0, 238)       -- #0000EE
local cRed     = Color(204, 0, 0)       -- #CC0000
local cNavBg   = Color(239, 239, 239)   -- #efefef
local cTh      = Color(192, 192, 192)   -- #c0c0c0
local cTdLine  = Color(160, 160, 160)   -- #a0a0a0
local cAlt     = Color(242, 242, 242)   -- #f2f2f2
local cCart    = Color(255, 255, 204)   -- #ffffcc
local cDotted  = Color(176, 176, 176)   -- trait des lignes du panier (pointillés simplifiés)
local cGold    = Color(255, 215, 0)     -- #ffd700
local cFoot    = Color(85, 85, 85)      -- #555
local cCounter = Color(0, 255, 0)
local cDim     = Color(0, 0, 0, 115)    -- rgba(0,0,0,.45)
local cShadow  = Color(0, 0, 0, 89)     -- rgba(0,0,0,.35)

-- Polices (tailles en rem de la page, converties par fK)
local tFontDefs = {
    title  = { "Bold", 2.1 },     -- nom du site
    bar    = { "Bold", 0.85 },    -- barre de titre, en-têtes, liens actifs, marquee, bandeau
    ui     = { "Medium", 0.8 },   -- menus, adresse, boutons, liens
    body   = { "Medium", 0.92 },  -- cellules, slogan
    bodyb  = { "Bold", 0.92 },    -- prix, quantités, TOTAL
    big    = { "Bold", 0.95 },    -- gros bouton, total
    small  = { "Medium", 0.72 },  -- pied de page
    smallb = { "Bold", 0.72 },    -- compteur, boutons de fenêtre
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SUI.Font(t[1], t[2] * fK)
    tFontCache[sKey] = sFont
    return sFont
end

local function E(n) return SUI.R(n * fK) end
local function FH(sKey) return draw.GetFontHeight(F(sKey)) end

local function Snd() surface.PlaySound(sClickSound) end

-- Prix : préfixe + virgules de milliers (fmt du JS)
local function Fmt(sPrefix, n)
    local s = tostring(n)
    local sSign, sInt, sRest = s:match("^(%-?)(%d+)(.*)$")
    if not sInt then return sPrefix .. s end
    sInt = sInt:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if sInt:sub(1, 1) == "," then sInt = sInt:sub(2) end
    return sPrefix .. sSign .. sInt .. sRest
end

-- Biseau Windows 98 (2 px) : relief (outset) ou creux (inset)
local function Bevel(x, y, w, h, bInset)
    local cA, cB, cC, cD = cLight, cBlack, cLight2, cDark
    if bInset then cA, cB, cC, cD = cDark, cLight, cDarker, cLight2 end
    surface.SetDrawColor(cA)
    surface.DrawRect(x, y, w - 1, 1)
    surface.DrawRect(x, y, 1, h - 1)
    surface.SetDrawColor(cB)
    surface.DrawRect(x, y + h - 1, w, 1)
    surface.DrawRect(x + w - 1, y, 1, h)
    surface.SetDrawColor(cC)
    surface.DrawRect(x + 1, y + 1, w - 3, 1)
    surface.DrawRect(x + 1, y + 1, 1, h - 3)
    surface.SetDrawColor(cD)
    surface.DrawRect(x + 1, y + h - 2, w - 2, 1)
    surface.DrawRect(x + w - 2, y + 1, 1, h - 2)
end

-- Bouton gris biseauté (creux quand on appuie)
local function W98Button(vParent, sLabel, sFont, sIcon)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.sLabel, v.sFont, v.sIcon = sLabel, sFont or "ui", sIcon
    local iIco = sIcon and math.Round(FH(v.sFont) * 0.9) or 0
    local iGap = sIcon and E(0.3) or 0
    v:SetSize(SUI.TextSize(sLabel, F(v.sFont)) + iIco + iGap + E(0.6) * 2 + 4, FH(v.sFont) + E(0.15) * 2 + 4)
    function v:Paint(w, h)
        local bDown = self:IsDown()
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, bDown)
        local o = bDown and 1 or 0
        local sF = F(self.sFont)
        local tw = SUI.TextSize(self.sLabel, sF)
        local x = math.floor((w - tw - iIco - iGap) / 2) + o
        if self.sIcon then
            SUI.DrawIcon(self.sIcon, x, math.floor((h - iIco) / 2) + o, iIco, cBlack)
            x = x + iIco + iGap
        end
        draw.SimpleText(self.sLabel, sF, x, h / 2 + o, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    return v
end

-- Lien texte cliquable ([-] [+] [X])
local function TextLink(vParent, sText, cColor, fnClick)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v:SetSize(SUI.TextSize(sText, F("bodyb")), FH("bodyb"))
    function v:Paint(w, h)
        draw.SimpleText(sText, F("bodyb"), 0, h / 2, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    v.DoClick = fnClick
    return v
end

-- Pile verticale : enfants (tRows, dans l'ordre) empilés à la largeur du
-- panel ; la hauteur d'une ligne vient de :GetRowH(w) ou de sa taille.
local function Stack(vParent)
    local v = vParent:Add("DPanel")
    v.tRows = {}
    function v:AddRow(vRow) self.tRows[#self.tRows + 1] = vRow return vRow end
    function v:Reset()
        for _, vRow in ipairs(self.tRows) do if IsValid(vRow) then vRow:Remove() end end
        self.tRows = {}
    end
    function v:PerformLayout(w)
        local y = 0
        for _, vRow in ipairs(self.tRows) do
            if IsValid(vRow) and vRow:IsVisible() then
                local h = vRow.GetRowH and vRow:GetRowH(w) or vRow:GetTall()
                vRow:SetPos(0, y)
                vRow:SetSize(w, h)
                y = y + h
            end
        end
        if self:GetTall() ~= y then self:SetTall(y) end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Envoi de la commande : identique au pont gmod.Order de cl_register.lua
-- ---------------------------------------------------------------------------
local function SendOrder(tLines)
    local eRegister = MKGunS.tRegisterUI.eEntity
    if not IsValid(eRegister) then return end

    local iCount = math.min(#tLines, 32)

    net.Start("MKGunS:Register:Order")
        net.WriteEntity(eRegister)
        net.WriteUInt(iCount, 8)
        for i = 1, iCount do
            local t = tLines[i]
            net.WriteString(tostring(t.id or ""))
            net.WriteUInt(math.Clamp(math.floor(tonumber(t.qty) or 0), 0, 255), 8)
        end
    net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
function MKGunS:OpenRegisterMenuLua(eEntity, sPayload)

    SUI = SunsetUI
    if not SUI then return end

    local DATA = util.JSONToTable(tostring(sPayload or ""))
    if not istable(DATA) then return end
    DATA.cats = istable(DATA.cats) and DATA.cats or {}
    DATA.items = istable(DATA.items) and DATA.items or {}
    local sPrefix = tostring(DATA.moneyPrefix or "")

    local tUI = self.tRegisterUI
    tUI.eEntity = eEntity

    fK = math.min(ScrH() / 56, ScrW() / 96) / math.min(ScrH() / 52, ScrW() / 82)
    tFontCache = {}

    -- Catalogue (itemById du JS : premier article de cet id)
    local tById = {}
    for _, it in ipairs(DATA.items) do
        if istable(it) then
            it.id = tostring(it.id or "")
            it.sName = tostring(it.name or "")
            it.sPrice = Fmt(sPrefix, it.price)
            if tById[it.id] == nil then tById[it.id] = it end
        end
    end

    local tCart, tOrder = {}, {}  -- id -> quantité ; ordre d'insertion (objet JS)
    local sCur = "ALL"
    local ctx = {}

    -- ----- Fenêtre -----
    local vMenu = SUI.CreateMenu({ bNoWindow = true, bCloseOnDim = false, cDim = cDim })
    vMenu.bSUI = true
    tUI.vFrame = vMenu
    tUI.vHTML = nil

    local vWin = vMenu:Add("DPanel")
    vWin:SetSize(math.min(E(66), ScrW() - SUI.R(1)), math.min(E(48), ScrH() - SUI.R(1)))
    vWin:Center()
    vWin:DockPadding(2, 2, 2, 2)
    function vWin:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, false)
    end
    function vWin:OnMousePressed() end -- le clic dans la fenêtre ne remonte pas au fond

    local iShadow = E(0.4)
    function vMenu:Paint(w, h)
        surface.SetDrawColor(self.cDim)
        surface.DrawRect(0, 0, w, h)
        local x, y = vWin:GetPos()
        surface.SetDrawColor(cShadow)
        surface.DrawRect(x + iShadow, y + iShadow, vWin:GetWide(), vWin:GetTall())
    end

    local function Close()
        Snd()
        MKGunS:CloseRegisterMenu()
    end

    -- Ferme si la caisse disparaît ou si on s'éloigne trop ; fin du message d'erreur
    function vMenu:OnThink()
        if self.bClosing then return end
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) or LocalPlayer():GetPos():DistToSqr(eRegister:GetPos()) > MKGunS.Config.Distance3D2D then
            MKGunS:CloseRegisterMenu()
            return
        end
        if ctx.sErr and RealTime() > ctx.fErrUntil then
            ctx.sErr = nil
            ctx.Relayout()
        end
    end
    function vMenu:OnClose()
        if tUI.vFrame == self then
            tUI.vFrame = nil
            tUI.vHTML = nil
            tUI.eEntity = nil
        end
    end
    function vMenu:OnRemoved()
        if tUI.vFrame == self then
            tUI.vFrame = nil
            tUI.vHTML = nil
            tUI.eEntity = nil
        end
    end

    -- Barre de titre
    local vTitle = vWin:Add("DPanel")
    vTitle:Dock(TOP)
    vTitle:SetTall(E(1.7))
    vTitle:DockPadding(E(0.45), math.floor((E(1.7) - E(1.3)) / 2), E(0.25), math.floor((E(1.7) - E(1.3)) / 2))
    local sWinTitle = "Commande fournisseur - Microsoft Internet Explorer"
    function vTitle:Paint(w, h)
        surface.SetDrawColor(cBlue2)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(SUI.Mat.GradL) -- opaque à gauche : bleu marine -> bleu clair
        surface.SetDrawColor(cNavy)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(SUI.Ellipsis(sWinTitle, F("bar"), w - E(4)), F("bar"), E(0.45), h / 2, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for _, s in ipairs({ "X", "_" }) do
        local vBtn = W98Button(vTitle, s, "smallb")
        vBtn:Dock(RIGHT)
        vBtn:SetWide(E(1.3))
        vBtn:DockMargin(E(0.4), 0, 0, 0)
        vBtn.DoClick = Close
    end

    -- Barre de menus
    local tMenus = { "Fichier", "Edition", "Affichage", "Favoris", "Outils", "?" }
    local vMenuBar = vWin:Add("DPanel")
    vMenuBar:Dock(TOP)
    vMenuBar:SetTall(E(1.5))
    function vMenuBar:Paint(w, h)
        local x = E(0.6)
        for _, s in ipairs(tMenus) do
            x = x + draw.SimpleText(s, F("ui"), x, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + E(1)
        end
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Barre d'adresse (OK ferme, comme le HTML)
    local sURL = tostring(DATA.siteURL or "")
    local vAddr = vWin:Add("DPanel")
    vAddr:Dock(TOP)
    vAddr:SetTall(E(1.9))
    local vOK = W98Button(vAddr, "OK", "ui")
    vOK.DoClick = Close
    local iAddrLbl = SUI.TextSize("Adresse", F("ui"))
    function vAddr:PerformLayout(w, h)
        vOK:SetPos(w - E(0.5) - vOK:GetWide(), math.floor((h - 2 - vOK:GetTall()) / 2))
    end
    function vAddr:Paint(w, h)
        local cy = (h - 2) / 2
        draw.SimpleText("Adresse", F("ui"), E(0.5), cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x0 = E(0.5) + iAddrLbl + E(0.5)
        local x1 = vOK:GetX() - E(0.5)
        local bh = FH("ui") + E(0.15) * 2 + 4
        local by = math.floor(cy - bh / 2)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(x0, by, x1 - x0, bh)
        Bevel(x0, by, x1 - x0, bh, true)
        draw.SimpleText(SUI.Ellipsis(sURL, F("ui"), x1 - x0 - E(0.8)), F("ui"), x0 + E(0.4), cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- liseré "groove"
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, h - 2, w, 1)
        surface.SetDrawColor(cLight)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- ----- La page (défilement, barre grise biseautée) -----
    local vPage = vWin:Add("DScrollPanel")
    vPage:Dock(FILL)
    function vPage:Paint(w, h)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(0, 0, w, h)
    end
    local vBar = vPage:GetVBar()
    vBar:SetWide(E(1))
    vBar:SetHideButtons(true)
    function vBar:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
    end
    function vBar.btnGrip:Paint(w, h)
        surface.SetDrawColor(cSilver)
        surface.DrawRect(0, 0, w, h)
        Bevel(0, 0, w, h, false)
    end

    local vBody = vPage:Add("DPanel")
    vBody:Dock(TOP)
    vBody:DockPadding(E(1), E(0.8), E(1), E(1.4))
    function vBody:Paint() end
    function vBody:PerformLayout()
        local iOld = self:GetTall()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        local iH = self:GetTall() + iB
        self:SetTall(iH)
        if iH ~= iOld then self:InvalidateParent() end
    end

    local function TextPanel(sText, sFont, cColor, iTopMargin)
        local v = vBody:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(FH(sFont))
        v:DockMargin(0, iTopMargin or 0, 0, 0)
        v:SetMouseInputEnabled(false)
        function v:Paint(w, h)
            draw.SimpleText(SUI.Ellipsis(sText, F(sFont), w), F(sFont), w / 2, 0, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        return v
    end

    local sSite = tostring(DATA.siteName or "")
    TextPanel(sSite, "title", cNavy)
    TextPanel(tostring(DATA.siteSlogan or ""), "body", cBlack, E(0.1))

    -- Marquee : le texte entre par la droite et sort par la gauche
    local sMarquee = "*** Bienvenue " .. tostring(DATA.player or "") .. " !!! Promotions toute l'année sur les fusils d'assaut !!! Livraison immédiate en caisse sécurisée !!! ***"
    local fMqStart = RealTime()
    local vMarquee = vBody:Add("DPanel")
    vMarquee:Dock(TOP)
    vMarquee:SetTall(FH("bar"))
    vMarquee:DockMargin(0, E(0.4), 0, E(0.4))
    vMarquee:SetMouseInputEnabled(false)
    function vMarquee:Paint(w, h)
        local tw = SUI.TextSize(sMarquee, F("bar"))
        local x = w - ((RealTime() - fMqStart) * 59) % (w + tw)
        draw.SimpleText(sMarquee, F("bar"), x, 0, cRed, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vHr = vBody:Add("DPanel")
    vHr:Dock(TOP)
    vHr:SetTall(1)
    vHr:DockMargin(0, E(0.1), 0, E(0.5))
    function vHr:Paint(w, h)
        surface.SetDrawColor(cDark)
        surface.DrawRect(0, 0, w, h)
    end

    -- Catégories : "[ Tout ] | [ Cat ] ..." centrées, retour à la ligne si besoin
    local vNav = vBody:Add("DPanel")
    vNav:Dock(TOP)
    vNav:DockMargin(0, E(0.3), 0, E(0.7))
    vNav.tGroups = {}
    local function BuildNav()
        local tGroups = {}
        local tKeys = { "ALL" }
        local tLabels = { "Tout" }
        for _, c in ipairs(DATA.cats) do
            tKeys[#tKeys + 1] = c
            tLabels[#tLabels + 1] = tostring(c)
        end
        for i, sKey in ipairs(tKeys) do
            local bOn = sCur == sKey
            local sLinkFont = bOn and F("bar") or F("ui")
            local sPre = (i > 1 and "| " or "") .. "[ "
            local iPre = SUI.TextSize(sPre, F("ui"))
            local iLink = SUI.TextSize(tLabels[i], sLinkFont)
            local iPost = SUI.TextSize(" ]", F("ui"))
            tGroups[i] = { sKey = sKey, sPre = sPre, sLink = tLabels[i], sLinkFont = sLinkFont, bOn = bOn,
                iPre = iPre, iLink = iLink, iW = iPre + iLink + iPost }
        end
        vNav.tGroups = tGroups
        vNav:InvalidateLayout()
    end
    function vNav:PerformLayout(w)
        local iPad = E(0.4)
        local iLineH = FH("ui") + E(0.2)
        local iSpace = SUI.TextSize(" ", F("ui"))
        local tLines, tLine, x = {}, {}, 0
        for _, g in ipairs(self.tGroups) do
            local iAdd = (#tLine > 0 and iSpace or 0) + g.iW
            if #tLine > 0 and x + iAdd > w - iPad * 2 then
                tLines[#tLines + 1] = { tLine, x }
                tLine, x, iAdd = {}, 0, g.iW
            end
            g.iOff = x + (#tLine > 0 and iSpace or 0)
            tLine[#tLine + 1] = g
            x = x + iAdd
        end
        if #tLine > 0 then tLines[#tLines + 1] = { tLine, x } end
        for i, t in ipairs(tLines) do
            local x0 = math.floor((w - t[2]) / 2)
            for _, g in ipairs(t[1]) do
                g.x = x0 + g.iOff
                g.y = E(0.35) + (i - 1) * iLineH
                g.h = iLineH
            end
        end
        local iH = E(0.35) * 2 + #tLines * iLineH
        if self:GetTall() ~= iH then
            self:SetTall(iH)
            self:InvalidateParent()
        end
    end
    function vNav:Paint(w, h)
        surface.SetDrawColor(cNavBg)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(0, 0, w, h)
        for _, g in ipairs(self.tGroups) do
            if g.x then
                local cy = g.y + g.h / 2
                draw.SimpleText(g.sPre, F("ui"), g.x, cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local lx = g.x + g.iPre
                draw.SimpleText(g.sLink, g.sLinkFont, lx, cy, g.bOn and cRed or cLink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if not g.bOn then
                    surface.SetDrawColor(cLink)
                    surface.DrawRect(lx, math.floor(cy + FH("ui") / 2) - 1, g.iLink, 1)
                end
                draw.SimpleText(" ]", F("ui"), lx + g.iLink, cy, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
    local function NavHit(mx, my)
        for _, g in ipairs(vNav.tGroups) do
            if g.x and mx >= g.x + g.iPre and mx <= g.x + g.iPre + g.iLink and my >= g.y and my <= g.y + g.h then return g end
        end
    end
    function vNav:Think()
        local g
        if self:IsHovered() then g = NavHit(self:CursorPos()) end
        local sCursor = g and "hand" or "arrow"
        if self.sCursor ~= sCursor then
            self.sCursor = sCursor
            self:SetCursor(sCursor)
        end
    end

    -- Articles (gauche) + panier (droite, 34 %)
    local vMain = vBody:Add("DPanel")
    vMain:Dock(TOP)
    function vMain:Paint() end
    local vItems = Stack(vMain)
    local vCart = Stack(vMain)
    function vItems:PaintOver(w, h)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(0, 0, w, h)
    end
    function vCart:Paint(w, h)
        surface.SetDrawColor(cCart)
        surface.DrawRect(0, 0, w, h)
    end
    function vCart:PaintOver(w, h)
        surface.SetDrawColor(cNavy)
        surface.DrawOutlinedRect(0, 0, w, h)
        surface.DrawOutlinedRect(1, 1, w - 2, h - 2)
    end
    function vMain:PerformLayout(w)
        local iCartW = math.floor(w * 0.34)
        local iItemsW = w - iCartW - E(0.8)
        vItems:SetPos(0, 0)
        vItems:SetWide(iItemsW)
        vItems:InvalidateLayout(true)
        vCart:SetPos(w - iCartW, 0)
        vCart:SetWide(iCartW)
        vCart:InvalidateLayout(true)
        local iH = math.max(vItems:GetTall(), vCart:GetTall())
        if self:GetTall() ~= iH then
            self:SetTall(iH)
            self:InvalidateParent()
        end
    end

    function ctx.Relayout()
        vMain:InvalidateLayout()
        vBody:InvalidateLayout()
        vPage:InvalidateLayout()
    end

    -- Bandeau "en construction" : rayures à 45° (polygones calculés à la mise en page)
    local sConstr = "Merci de respecter les lois en vigueur pour toute vente d'arme à feu"
    local vConstr = vBody:Add("DPanel")
    vConstr:Dock(TOP)
    vConstr:DockMargin(0, E(0.6), 0, 0)
    vConstr:SetTall(FH("bar") + E(0.15) * 2)
    vConstr:SetMouseInputEnabled(false)
    function vConstr:PerformLayout(w, h)
        local tPolys = {}
        local iBand = math.max(2, math.Round(E(0.6) * 1.4142))
        local x = -h - iBand
        while x < w do
            tPolys[#tPolys + 1] = {
                { x = x, y = 0 }, { x = x + iBand, y = 0 },
                { x = x + iBand + h, y = h }, { x = x + h, y = h },
            }
            x = x + iBand * 2
        end
        self.tPolys = tPolys
    end
    function vConstr:Paint(w, h)
        surface.SetDrawColor(cGold)
        surface.DrawRect(0, 0, w, h)
        if self.tPolys then
            draw.NoTexture()
            surface.SetDrawColor(cBlack)
            for _, t in ipairs(self.tPolys) do surface.DrawPoly(t) end
        end
        local sF = F("bar")
        local iI = FH("bar")
        local tw = SUI.TextSize(sConstr, sF)
        local iBoxW = tw + (iI + E(0.3)) * 2 + E(0.5) * 2
        local bx = math.floor((w - iBoxW) / 2)
        local by = E(0.15)
        surface.SetDrawColor(cWhite)
        surface.DrawRect(bx, by, iBoxW, h - by * 2)
        local x = bx + E(0.5)
        SUI.DrawIcon("alert", x, by, iI, cBlack)
        x = x + iI + E(0.3)
        draw.SimpleText(sConstr, sF, x, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        SUI.DrawIcon("alert", x + tw + E(0.3), by, iI, cBlack)
    end

    -- Pied de page + compteur de visites (6 chiffres espacés)
    local sFoot1 = "© 1997-2026 " .. sSite .. " - Meilleur affichage en 800x600 avec Internet Explorer 5.0"
    local sFoot2a, sFoot2b = "Vous êtes le visiteur n° ", " - webmaster@armurerie-easyrp.fr"
    local tDigits = {}
    for c in tostring(math.floor(100000 + math.random() * 899999)):gmatch("%d") do tDigits[#tDigits + 1] = c end
    local vFooter = vBody:Add("DPanel")
    vFooter:Dock(TOP)
    vFooter:DockMargin(0, E(0.8), 0, 0)
    local iFootLine = math.max(FH("small"), FH("smallb") + E(0.2)) + 2
    vFooter:SetTall(iFootLine * 2)
    vFooter:SetMouseInputEnabled(false)
    function vFooter:Paint(w, h)
        draw.SimpleText(sFoot1, F("small"), w / 2, iFootLine / 2, cFoot, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local sF, sFB = F("small"), F("smallb")
        local iDigit = SUI.TextSize("0", sFB)
        local iSpacing = E(0.72 * 0.15)
        local iCntW = #tDigits * (iDigit + iSpacing) + E(0.4) * 2
        local wa, wb = SUI.TextSize(sFoot2a, sF), SUI.TextSize(sFoot2b, sF)
        local x = math.floor((w - wa - iCntW - wb) / 2)
        local cy = iFootLine * 1.5
        draw.SimpleText(sFoot2a, sF, x, cy, cFoot, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + wa
        local bh = FH("smallb") + E(0.2)
        surface.SetDrawColor(cBlack)
        surface.DrawRect(x, cy - bh / 2, iCntW, bh)
        surface.SetDrawColor(cDark)
        surface.DrawOutlinedRect(x, cy - bh / 2, iCntW, bh)
        local dx = x + E(0.4)
        for _, c in ipairs(tDigits) do
            draw.SimpleText(c, sFB, dx, cy, cCounter, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            dx = dx + iDigit + iSpacing
        end
        draw.SimpleText(sFoot2b, sF, x + iCntW, cy, cFoot, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- -----------------------------------------------------------------------
    -- Panier (logique du JS)
    -- -----------------------------------------------------------------------
    local function ItemMax(it)
        -- (it && it.max) ? it.max : DATA.maxPerItem  (0 = valeur par défaut)
        local iMax = it and tonumber(it.max)
        if iMax and iMax ~= 0 then return iMax end
        return tonumber(DATA.maxPerItem)
    end

    local function SetQty(sId, q)
        if q <= 0 then
            if tCart[sId] then
                tCart[sId] = nil
                for i = #tOrder, 1, -1 do if tOrder[i] == sId then table.remove(tOrder, i) end end
            end
        else
            if not tCart[sId] then tOrder[#tOrder + 1] = sId end
            tCart[sId] = q
        end
    end

    -- units = articles comptés dans le quota (cnt 0 = munitions, hors quota)
    -- pieces = tout ce qui est dans le panier
    local function CartTotals()
        local iUnits, iPieces, iPrice = 0, 0, 0
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then
                local q = tCart[sId]
                if it.cnt ~= 0 then iUnits = iUnits + q end
                iPieces = iPieces + q
                iPrice = iPrice + q * (tonumber(it.price) or 0)
            end
        end
        return iUnits, iPieces, iPrice
    end

    local function ShowErr(sMsg)
        ctx.sErr = sMsg
        ctx.fErrStart = RealTime()
        ctx.fErrUntil = RealTime() + 3
        ctx.Relayout()
    end

    local RenderCart

    local function ModCart(sId, d)
        Snd()
        local iMax = ItemMax(tById[sId])
        local q = (tCart[sId] or 0) + d
        local bOver = iMax ~= nil and q > iMax
        if bOver then q = iMax end
        SetQty(sId, q)
        RenderCart()
        if bOver then ShowErr("Maximum " .. tostring(iMax) .. " par article !") end
    end

    local function DelCart(sId)
        Snd()
        SetQty(sId, 0)
        RenderCart()
    end

    local function ClearCart()
        Snd()
        tCart, tOrder = {}, {}
        RenderCart()
    end

    local function SubmitOrder()
        Snd()
        local iUnits, iPieces = CartTotals()
        if iPieces <= 0 then return ShowErr("Votre panier est vide !") end
        local iMaxTotal = tonumber(DATA.maxTotalUnits)
        if iMaxTotal and iUnits > iMaxTotal then
            return ShowErr("Maximum " .. tostring(DATA.maxTotalUnits) .. " articles par commande (munitions non comptées) !")
        end
        local tLines = {}
        for _, sId in ipairs(tOrder) do tLines[#tLines + 1] = { id = sId, qty = tCart[sId] } end
        SendOrder(tLines)
    end

    -- Tableau des articles ----------------------------------------------------
    local iCellPad = E(0.5)
    local function ItemCols(w)
        return w - vItems.iBtnColW - vItems.iPriceW, w - vItems.iBtnColW
    end

    local function RenderItems()
        vItems:Reset()
        local iBtnW = W98Button(vItems, "Ajouter au panier >>", "ui")
        local iAddW, iAddH = iBtnW:GetWide(), iBtnW:GetTall()
        iBtnW:Remove()
        local iPriceW = SUI.TextSize("Prix unitaire", F("bar"))
        for _, it in ipairs(DATA.items) do
            if istable(it) then iPriceW = math.max(iPriceW, SUI.TextSize(it.sPrice, F("bodyb"))) end
        end
        vItems.iPriceW = iPriceW + iCellPad * 2
        vItems.iBtnColW = iAddW + iCellPad * 2

        -- En-tête
        local vHead = vItems:AddRow(vItems:Add("DPanel"))
        vHead:SetTall(FH("bar") + E(0.3) * 2 + 1)
        function vHead:Paint(w, h)
            surface.SetDrawColor(cTh)
            surface.DrawRect(0, 0, w, h)
            local x1, x2 = ItemCols(w)
            draw.SimpleText("Article", F("bar"), iCellPad, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Prix unitaire", F("bar"), x2 - iCellPad, h / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            surface.SetDrawColor(cDark)
            surface.DrawRect(0, h - 1, w, 1)
            surface.DrawRect(x1, 0, 1, h)
            surface.DrawRect(x2, 0, 1, h)
        end

        local iRowH = math.max(FH("body"), iAddH) + E(0.28) * 2 + 1
        local function ItemRow(it, bAlt)
            local v = vItems:AddRow(vItems:Add("DPanel"))
            v:SetTall(iRowH)
            local vAdd = W98Button(v, "Ajouter au panier >>", "ui")
            function vAdd:DoClick() ModCart(it.id, 1) end -- addCart du JS
            function v:PerformLayout(w, h)
                local _, x2 = ItemCols(w)
                vAdd:SetPos(x2 + math.floor((w - x2 - vAdd:GetWide()) / 2), math.floor((h - 1 - vAdd:GetTall()) / 2))
            end
            function v:Paint(w, h)
                if bAlt then
                    surface.SetDrawColor(cAlt)
                    surface.DrawRect(0, 0, w, h)
                end
                local x1, x2 = ItemCols(w)
                draw.SimpleText(SUI.Ellipsis(it.sName, F("body"), x1 - iCellPad * 2), F("body"), iCellPad, (h - 1) / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(it.sPrice, F("bodyb"), x2 - iCellPad, (h - 1) / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(cTdLine)
                surface.DrawRect(0, h - 1, w, 1)
                surface.DrawRect(x1, 0, 1, h)
                surface.DrawRect(x2, 0, 1, h)
            end
        end

        local function CatRow(sCat)
            local v = vItems:AddRow(vItems:Add("DPanel"))
            v:SetTall(FH("bar") + E(0.28) * 2 + 1)
            local sText = "» " .. sCat
            function v:Paint(w, h)
                surface.SetDrawColor(cNavy)
                surface.DrawRect(0, 0, w, h)
                draw.SimpleText(sText, F("bar"), iCellPad, h / 2, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        if sCur == "ALL" then
            -- Un seul en-tête par catégorie, même si les articles arrivent dans le désordre
            for _, sCat in ipairs(DATA.cats) do
                local bAlt, bHead = false, false
                for _, it in ipairs(DATA.items) do
                    if istable(it) and it.cat == sCat then
                        if not bHead then CatRow(tostring(sCat)) bHead = true end
                        ItemRow(it, bAlt)
                        bAlt = not bAlt
                    end
                end
            end
        else
            local bAlt = false
            for _, it in ipairs(DATA.items) do
                if istable(it) and it.cat == sCur then
                    ItemRow(it, bAlt)
                    bAlt = not bAlt
                end
            end
        end
        ctx.Relayout()
    end

    -- Panier ------------------------------------------------------------------
    local iCartPad = E(0.45)
    RenderCart = function()
        vCart:Reset()
        ctx.sErr = nil -- renderCart du JS recrée le message d'erreur caché

        local iUnits, _, iPrice = CartTotals()
        local sHead = "VOTRE PANIER (" .. iUnits .. "/" .. tostring(DATA.maxTotalUnits) .. ")"
        local sTotal = Fmt(sPrefix, iPrice)

        local vHead = vCart:AddRow(vCart:Add("DPanel"))
        vHead:SetTall(FH("bar") + E(0.35) * 2 + 2)
        function vHead:Paint(w, h)
            surface.SetDrawColor(cNavy)
            surface.DrawRect(0, 0, w, h)
            draw.SimpleText(SUI.Ellipsis(sHead, F("bar"), w - E(1)), F("bar"), E(0.5), h / 2 + 1, cWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- Colonnes : nom | [-] q [+] | prix | [X]
        local iMinus, iPlus, iX = SUI.TextSize("[-]", F("bodyb")), SUI.TextSize("[+]", F("bodyb")), SUI.TextSize("[X]", F("bodyb"))
        local iQtyW = iMinus + iPlus + SUI.TextSize(" 99 ", F("bodyb")) + iCartPad * 2
        local iXW = iX + iCartPad * 2
        local iPriceW = 0
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then iPriceW = math.max(iPriceW, SUI.TextSize(Fmt(sPrefix, (tonumber(it.price) or 0) * tCart[sId]), F("bodyb"))) end
        end
        iPriceW = iPriceW + iCartPad * 2
        local iLineH = FH("body")

        local bAny = false
        for _, sId in ipairs(tOrder) do
            local it = tById[sId]
            if it then
                bAny = true
                local sQty = tostring(tCart[sId])
                local sLinePrice = Fmt(sPrefix, (tonumber(it.price) or 0) * tCart[sId])
                local v = vCart:AddRow(vCart:Add("DPanel"))
                local vMinus = TextLink(v, "[-]", cLink, function() ModCart(sId, -1) end)
                local vPlus = TextLink(v, "[+]", cLink, function() ModCart(sId, 1) end)
                local vDel = TextLink(v, "[X]", cRed, function() DelCart(sId) end)
                function v:GetRowH(w)
                    self.tName = SUI.Wrap(it.sName, F("body"), math.max(E(2), w - iQtyW - iPriceW - iXW - iCartPad * 2), 3)
                    return math.max(#self.tName * iLineH, FH("bodyb")) + iCartPad * 2 + 1
                end
                function v:PerformLayout(w, h)
                    local cy = math.floor((h - 1 - vMinus:GetTall()) / 2)
                    local xQ = w - iXW - iPriceW - iQtyW
                    local iQw = SUI.TextSize(" " .. sQty .. " ", F("bodyb"))
                    local x = xQ + math.floor((iQtyW - iMinus - iQw - iPlus) / 2)
                    vMinus:SetPos(x, cy)
                    vPlus:SetPos(x + iMinus + iQw, cy)
                    vDel:SetPos(w - iXW + iCartPad, cy)
                    self.iQtyX = x + iMinus + math.floor(iQw / 2)
                end
                function v:Paint(w, h)
                    if not self.tName then return end
                    local y = math.floor((h - 1 - #self.tName * iLineH) / 2)
                    for i, s in ipairs(self.tName) do
                        draw.SimpleText(s, F("body"), iCartPad, y + (i - 1) * iLineH, cBlack)
                    end
                    if self.iQtyX then
                        draw.SimpleText(sQty, F("bodyb"), self.iQtyX, (h - 1) / 2, cBlack, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    draw.SimpleText(sLinePrice, F("bodyb"), w - iXW - iCartPad, (h - 1) / 2, cBlack, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    surface.SetDrawColor(cDotted)
                    surface.DrawRect(2, h - 1, w - 4, 1)
                end
            end
        end

        if not bAny then
            local v = vCart:AddRow(vCart:Add("DPanel"))
            v:SetTall(iLineH + E(0.8) * 2)
            function v:Paint(w, h)
                draw.SimpleText("(votre panier est vide)", F("body"), w / 2, h / 2, cBlack, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- TOTAL
        local vTot = vCart:AddRow(vCart:Add("DPanel"))
        vTot:SetTall(math.max(FH("bodyb"), FH("big")) + iCartPad * 2)
        function vTot:Paint(w, h)
            draw.SimpleText("TOTAL :", F("bodyb"), iCartPad + 2, h / 2, cBlack, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sTotal, F("big"), w - iCartPad - 2, h / 2, cRed, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- Message d'erreur clignotant + boutons
        local vAct = vCart:AddRow(vCart:Add("DPanel"))
        local vOrder = W98Button(vAct, "PASSER LA COMMANDE", "big", "check")
        vOrder.DoClick = SubmitOrder
        local vClear = W98Button(vAct, "Vider le panier", "ui")
        vClear.DoClick = ClearCart
        local iErrH = FH("bar") + E(0.3) * 2
        local function ErrH() return ctx.sErr and iErrH or 0 end
        function vAct:GetRowH()
            return iCartPad + ErrH() + vOrder:GetTall() + iLineH * 2 + vClear:GetTall() + iCartPad + 2
        end
        function vAct:PerformLayout(w)
            local y = iCartPad + ErrH()
            vOrder:SetPos(iCartPad + 2, y)
            vOrder:SetWide(w - iCartPad * 2 - 4)
            y = y + vOrder:GetTall() + iLineH * 2
            vClear:SetPos(iCartPad + 2, y)
            vClear:SetWide(w - iCartPad * 2 - 4)
        end
        function vAct:Paint(w, h)
            if ctx.sErr and (RealTime() - ctx.fErrStart) % 1 >= 0.5 then
                draw.SimpleText(SUI.Ellipsis(ctx.sErr, F("bar"), w - iCartPad * 2), F("bar"), w / 2, iCartPad + iErrH / 2, cRed, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        ctx.Relayout()
    end

    -- Le message d'erreur change la hauteur du panier
    local fBaseRelayout = ctx.Relayout
    function ctx.Relayout()
        vCart:InvalidateLayout()
        for _, v in ipairs(vCart.tRows) do if IsValid(v) then v:InvalidateLayout() end end
        fBaseRelayout()
    end

    function vNav:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        local g = NavHit(self:CursorPos())
        if not g then return end
        -- setCat du JS
        sCur = g.sKey
        Snd()
        BuildNav()
        RenderItems()
    end

    BuildNav()
    RenderItems()
    RenderCart()

end
]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

-- L'eye trace ne dépend pas de la cible 3D2D : on la calcule une seule fois par
-- frame, peu importe le nombre d'éléments 3D2D affichés en même temps.
local iTraceFrame, tCachedTrace
local function GetFrameEyeTrace(pl)
    local iFrame = FrameNumber()
    if iTraceFrame ~= iFrame then
        tCachedTrace = pl:GetEyeTrace()
        iTraceFrame = iFrame
    end
    return tCachedTrace
end

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = GetFrameEyeTrace(pLocal)
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable
    w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/sh_config.lua",[=[
-- Distance to see the 3D2D on the entities
MKGunS.Config.Distance3D2D = 300 ^ 2

-- Distance to be able to spawn a new entity
MKGunS.Config.DistanceSpawn = 1000 ^ 2

-- Ranks who can have a discount on all of the price
MKGunS.Config.RanksDiscount = {
    ["superadmin"] = 1, -- 80% of the price to pay
    ["viplegendary"] = 0.50,
    ["vipdiamond"] = 0.75,
    ["vipor"] = 0.90, 
}

-- VendingMachine config 
MKGunS.Config.VendingMachineConfig = {

    sModel = "models/props_interiors/vendingmachinesoda01a.mdl",
    iMaxEntities = 5,
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },
    tPosButtons = {
        iUp = 23,
        iForward = -20,
        iRight = -21
    },
    tAngButtons = {
        iUp = 0,
        iForward = 90,
        iRight = -90
    },
    tButtons = {

        -- Le distributeur 3D2D n'existe plus : ces boutons ne servent qu'au
        -- catalogue de la caisse enregistreuse (en-tête bNoButton = catégorie),
        -- les positions / tailles ne sont donc pas renseignées ici.
        { bNoButton = true, sText = "-------  Nouvelles armes  -------" },
        { sText = "M29 Satan",           sClassWeapon = "tfa_m29satan",               bIsArmor = false, iPrice = 50000 },
        { sText = "Desert Eagle",        sClassWeapon = "tfa_ins2_deagle",            bIsArmor = false, iPrice = 75000 },
        { sText = "KRISS Vector",        sClassWeapon = "tfa_vector",                 bIsArmor = false, iPrice = 150000 },
        { sText = "MP40",                sClassWeapon = "tfa_ins2_wpn_steyrmp40",     bIsArmor = false, iPrice = 150000 },
        { sText = "MP5K",                sClassWeapon = "tfa_ins2_wpn_hkmp5kpdw",     bIsArmor = false, iPrice = 150000 },
        { sText = "SCAR-H SSR",          sClassWeapon = "tfa_ins2_scar_h_ssr",        bIsArmor = false, iPrice = 200000 },
        { sText = "FAMAS F1",            sClassWeapon = "tfa_ins2_famas",             bIsArmor = false, iPrice = 200000 },
        { sText = "M4A1",                sClassWeapon = "tfa_ins2_eftm4a1",           bIsArmor = false, iPrice = 200000 },
        { sText = "AK-74",               sClassWeapon = "tfa_ins2_wpn_ak74izh",       bIsArmor = false, iPrice = 250000 },
        { sText = "SA80 (L85A2)",        sClassWeapon = "tfa_ins2_l85a2",             bIsArmor = false, iPrice = 250000 },
        { sText = "MK18",                sClassWeapon = "tfa_ins2_mk18",              bIsArmor = false, iPrice = 250000 },
        { sText = "Remington M24 SWS",   sClassWeapon = "tfa_ins2_remington_m24_sws", bIsArmor = false, iPrice = 400000 },
        { sText = "M249 LMG",            sClassWeapon = "tfa_m249lmg",                bIsArmor = false, iPrice = 500000 },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = -250,

            iButtonSizeX = 405,
            iButtonSizeY = 50,

            sText = "-------  Fusil d'assault  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = -185,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "TAR21",
            sClassWeapon = "tfa_tar21",
            bIsArmor = false,
            iPrice = 20000,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = -185,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "G36",
            sClassWeapon = "tfa_g36",
            bIsArmor = false,
            iPrice = 25000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = -120,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "G3A3",
            sClassWeapon = "tfa_g3a3",
            bIsArmor = false,
            iPrice = 22500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = -120,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "AK 47",
            sClassWeapon = "tfa_ak47",
            bIsArmor = false,
            iPrice = 75000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = -50,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  SMG  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 5,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "P90",
            sClassWeapon = "tfa_smgp90",
            bIsArmor = false,
            iPrice = 12500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = 5,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "UMP45",
            sClassWeapon = "tfa_ump45",
            bIsArmor = false,
            iPrice = 15000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 70,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "UZI",
            sClassWeapon = "tfa_uzi",
            bIsArmor = false,
            iPrice = 10000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 140,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Pistolet  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 200,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "Colt 1911",
            sClassWeapon = "tfa_colt1911",
            bIsArmor = false,
            iPrice = 7500,

        },
        {

            bNoButton = false,

            iButtonPosX = 205,
            iButtonPosY = 200,

            iButtonSizeX = 200,
            iButtonSizeY = 60,

            sText = "Beretta",
            sClassWeapon = "tfa_m92beretta",
            bIsArmor = false,
            iPrice = 5000,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 265,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "USP",
            sClassWeapon = "tfa_usp",
            bIsArmor = false,
            iPrice = 7500,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 335,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Pompes  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 390,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "Mossberg 590",
            sClassWeapon = "tfa_mossberg590",
            bIsArmor = false,
            iPrice = 40000,

        },

        {

            bNoButton = true,

            iButtonPosX = 0,
            iButtonPosY = 460,

            iButtonSizeX = 405,
            iButtonSizeY = 40,

            sText = "-------  Kevlar  -------",

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 515,

            iButtonSizeX = 405,
            iButtonSizeY = 60,

            sText = "Kevlar 100%",
            sClassWeapon = "light kevlar armor",
            bIsArmor = true,
            iArmor = 100, -- armure donnée directement par la caisse de livraison
            iPrice = 10000,

        },

    }

} 

-- CashRegister config (caisse enregistreuse de commande, réservée au vendeur d'armes)
MKGunS.Config.CashRegisterConfig = {

    sModel = "models/sickness/cashregister_pos.mdl",
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },

    -- Limites d'une commande
    iMaxPerItem = 9,    -- quantité maximum par article (valeur par défaut)
    iMaxTotalUnits = 9, -- quantité maximum d'articles comptés dans une commande

    -- Limites par type d'article ("weapon", "armor", "ammo") :
    --   iMax         = quantité maximum pour un article de ce type
    --   bIgnoreTotal = true -> l'article n'entre pas dans le quota des 9
    tTypeLimits = {
        ["weapon"] = { iMax = 1 },
        ["armor"] = { iMax = 1 },
        ["ammo"] = { iMax = 10, bIgnoreTotal = true },
    },

    -- Habillage du faux site web
    sSiteName = "ARMURERIE-EASYRP",
    sSiteSlogan = "Votre grossiste en armement depuis 1997",
    sSiteURL = "http://www.armurerie-easyrp.fr/commande.php",

    -- Articles vendus uniquement via la caisse enregistreuse (pas de bouton
    -- sur le distributeur 3D2D). sType "armor" + iArmor = kevlar donné
    -- directement sur le joueur à l'ouverture de la caisse de livraison.
    tExtraItems = {
        {
            sName = "Kevlar 50%",
            sCategory = "Kevlar",
            iPrice = 5000,
            sType = "armor",
            iArmor = 50,
        },
        {
            sName = "Kevlar 150%",
            sCategory = "Kevlar",
            iPrice = 30000,
            sType = "armor",
            iArmor = 150,
        },
    },

}

-- Delivery config (caisse de livraison spawnée près de la caisse enregistreuse)
MKGunS.Config.DeliveryConfig = {

    sModel = "models/items/item_item_crate.mdl",

    iMaxCrates = 4,      -- caisses en attente maximum par caisse enregistreuse
    iLifeTime = 0,       -- secondes avant disparition d'une caisse non récupérée
                         -- (0 = jamais ; la caisse disparaît quand le vendeur
                         --  qui a commandé déconnecte ou change de métier)

    -- ============================================================
    -- RÉGLAGE DU PAPIER (liste du contenu affichée sur la boîte)
    -- Position en unités monde par rapport au centre de la boîte :
    --   iUp      = hauteur, iForward = avant/arrière, iRight = gauche/droite
    -- Angles (mêmes conventions que tAngButtons du distributeur) :
    --   iForward / iRight / iUp = rotations successives du plan 3D2D
    -- fScale = taille globale du papier
    -- ============================================================
    tPosPaper = {
        iUp = 13,
        iForward = 17.5,
        iRight = 0
    },
    tAngPaper = {
        iForward = 90,
        iRight = -90,
        iUp = 0
    },
    fScale = 0.055,

}

-- Ammobox config
MKGunS.Config.AmmoboxConfig = {

    sModel = "models/Items/ammocrate_ar2.mdl",
    iMaxEntities = 5,
    bAccessTeams = {
        ["Vendeur d'armes"] = true,
    },
    tPosButtons = {
        iUp = 17.2,
        iForward = -18.3,
        iRight = -18
    },
    tAngButtons = {
        iUp = 0,
        iForward = 90,
        iRight = -90
    },
    tButtons = {

        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 50,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Pistolet",
            sAmmoClass = "tfa_ammo_pistol",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 115,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "SMG",
            sAmmoClass = "tfa_ammo_smg",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 180,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Assault",
            sAmmoClass = "tfa_ammo_ar2",
            iPrice = 50,

        },

        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 50,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "Pompes",
            sAmmoClass = "tfa_ammo_buckshot",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 115,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = "357",
            sAmmoClass = "tfa_ammo_357",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 185,
            iButtonPosY = 180,

            iButtonSizeX = 180,
            iButtonSizeY = 60,

            sText = ".308",
            sAmmoClass = "tfa_ammo_winchester",
            iPrice = 50,

        },
        {

            bNoButton = false,

            iButtonPosX = 0,
            iButtonPosY = 245,

            iButtonSizeX = 365,
            iButtonSizeY = 60,

            sText = "Sniper",
            sAmmoClass = "tfa_ammo_sniper_rounds",
            iPrice = 50,

        },

    }

} ]=])

