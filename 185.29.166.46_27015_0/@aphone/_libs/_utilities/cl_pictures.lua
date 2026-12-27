-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl_pictures.lua
aphone.GUI = aphone.GUI or {}


aphone.Pictures = aphone.Pictures or {}
local dir = "aphone/" .. string.Replace(game.GetIPAddress(), ":", "_") .. "/"

local createMaterial = Material
local tableInsert = table.insert
local getExtension = string.GetExtensionFromFilename
local stringReplace = string.Replace

if table.IsEmpty(aphone.Pictures) then
for _, fileName in SortedPairs(select(1, file.Find(dir .. "*", "DATA")) or {}, true) do
local mat = createMaterial("../data/" .. dir .. fileName)

if not mat:IsError() then
tableInsert(aphone.Pictures, mat)
end
end
end


local webtable = {}
local downloading = {}
local matColor = createMaterial("color")

function aphone.GUI.WebPicture(name, link, flags)
if webtable[name] and not webtable[name]:IsError() then return webtable[name] end

if not link or link == "" or downloading[name] then return end

local format = getExtension(link:match("^[^?#]+") or link) or "jpg"
local subDir = "aphone/link_" .. name .. "." .. format

if file.Exists(subDir, "DATA") then
local cached = createMaterial("../data/" .. subDir, flags)

if not cached:IsError() then
webtable[name] = cached

return cached
end
end

if string.find(link, "imgur", 1, true) and not string.StartWith(link, "https://i.imgur.com/") then
return matColor
end

downloading[name] = true

local function retryLater()
timer.Simple(30, function()
downloading[name] = nil
end)
end

http.Fetch(link, function(body, _, _, code)
if code < 200 or code >= 300 then
retryLater()
return
end

file.Write(subDir, body)
timer.Simple(3, function()
local downloaded = createMaterial("../data/" .. subDir, flags)

if downloaded:IsError() then
retryLater()
return
end

webtable[name] = downloaded
downloading[name] = nil
end)
end, retryLater)
end

function aphone.GUI.GetWebPicture(name, link, flags)
if webtable[name] and not webtable[name]:IsError() then
return webtable[name]
end

return aphone.GUI.WebPicture(name, link, flags)
end

local function addImgur(url)
if not url then
print("[APhone] No URL provided in addImgur")
return
end

local id = stringReplace(url, aphone.URLUpload, "")
id = stringReplace(id, ".jpg", "")
id = stringReplace(id, ".jpeg", "")

local tblSettings = aphone.Clientside.GetSetting("Imgur_Links", {})
tableInsert(tblSettings, 1, id)
aphone.Clientside.SaveSetting("Imgur_Links", tblSettings)

aphone.GUI.WebPicture("Imgur_" .. id, url)
end

function aphone.GetImgurPics()
return aphone.Clientside.GetSetting("Imgur_Links", {})
end

function aphone.GetImgurMat(imgurID)
if not imgurID or not aphone.URLUpload then return end

if isstring(imgurID) and string.StartWith(imgurID, "preset:") then return nil end

imgurID = stringReplace(imgurID, "imgur://", "")



if #imgurID > 64 or not string.match(imgurID, "^[%w_%-]+$") then return end

return aphone.GUI.GetWebPicture("imgur_" .. imgurID, aphone.URLUpload .. imgurID .. ".jpg", "smooth 1")
end

function aphone.SendImgur(readDir)
if not aphone.URLupload_picture or not aphone.URLUpload then return end

print("[APhone] Uploading picture")

HTTP({
failed = function(reason)
print("[APhone] Upload error:", reason)
aphone.ImgurUploading = nil
end,
success = function(_, body)
print("[APhone] Upload code:", body)
addImgur(aphone.URLUpload .. body .. ".jpg")
aphone.ImgurUploading = nil
end,
method = "POST",
url = aphone.URLupload_picture,
parameters = {
img = util.Base64Encode(file.Read(readDir, "DATA") or "")
}
})
end

hook.Add("aphone_PostLoad", "aphone_LoadClientPictures", function()
for _, v in ipairs(aphone.GetImgurPics()) do
aphone.GetImgurMat(v)
end
end)

hook.Add("aphone_PostLoad", "aphone_LoadBackground", function()
for _, v in ipairs(aphone.backgrounds_imgur) do
aphone.GetImgurMat(v)
end
end)


local matWallpaperFR = createMaterial("paradox_mrp/aphone/wallpaper_fr.png", "smooth 1")
local matWallpaperRU = createMaterial("paradox_mrp/aphone/wallpaper_ru.png", "smooth 1")
local matLandscapeFR = createMaterial("paradox_mrp/computer/wallpaper_fr.png", "smooth 1")
local matLandscapeRU = createMaterial("paradox_mrp/computer/wallpaper_ru.png", "smooth 1")
local matFallbackBG = createMaterial("akulla/aphone/phone_bg.jpg", "smooth 1")

local PRESETS = {
["preset:fr"] = "france",
["preset:ru"] = "russie"
}

local function resolveActiveFaction()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetFactionKey then
return ParadoxMRP.APhone.GetFactionKey()
end

local ply = LocalPlayer()

if IsValid(ply) and ply.GetChar then
local char = ply:GetChar()

if char and char.GetFaction then
return char:GetFaction()
end
end

return "france"
end

function aphone.GUI.GetFactionWallpaper(factionKey, landscape)
local key = factionKey or resolveActiveFaction()
local isRU = key == "russie"
local primary = landscape and (isRU and matLandscapeRU or matLandscapeFR)
or (isRU and matWallpaperRU or matWallpaperFR)

if primary and not primary:IsError() then return primary end

local secondary = landscape and (isRU and matWallpaperRU or matWallpaperFR)
or (isRU and matLandscapeRU or matLandscapeFR)

if secondary and not secondary:IsError() then return secondary end

return matFallbackBG
end

function aphone.GUI.GetPresetWallpaper(presetID, landscape)
local factionKey = PRESETS[presetID]

if factionKey then
return aphone.GUI.GetFactionWallpaper(factionKey, landscape)
end

return aphone.GUI.GetFactionWallpaper(nil, landscape)
end

function aphone.GUI.GetWallpaperPresets()
return {
{id = "preset:fr", labelKey = "wallpaperFR", fallback = "Officiel · France", mat = matWallpaperFR},
{id = "preset:ru", labelKey = "wallpaperRU", fallback = "Officiel · Russie", mat = matWallpaperRU}
}
end

local bgSetting = aphone.Clientside.GetSetting("Background")
local bgValue = bgSetting and aphone.GetImgurMat(bgSetting) or nil

hook.Add("APhone_ChangedBackground", "APhone_GetNewBackground", function()
bgSetting = aphone.Clientside.GetSetting("Background")
bgValue = bgSetting and aphone.GetImgurMat(bgSetting) or nil
end)

function aphone.GUI.GetBackground(landscape)
if isstring(bgSetting) and PRESETS[bgSetting] then
local activeFaction = resolveActiveFaction()

if (activeFaction == "france" or activeFaction == "russie") and PRESETS[bgSetting] ~= activeFaction then
bgSetting = nil
bgValue = nil
aphone.Clientside.SaveSetting("Background", nil, true)
else
return aphone.GUI.GetFactionWallpaper(PRESETS[bgSetting], landscape)
end
end

if bgSetting and bgSetting ~= "" and not string.StartWith(tostring(bgSetting), "preset:")
and bgValue and not bgValue:IsError() then
return bgValue
end

return aphone.GUI.GetFactionWallpaper(nil, landscape)
end

net.Receive("aphone_key", function()
aphone.ClientKey = net.ReadString()
end)

