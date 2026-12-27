-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/libraries/client/cl_wasiedimgur.lua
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
end)
