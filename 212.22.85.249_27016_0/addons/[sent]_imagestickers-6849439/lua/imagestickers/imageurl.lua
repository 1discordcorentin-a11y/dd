-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/imagestickers/imageurl.lua
-- Turns whatever the user pasted into a direct image URL, and identifies downloaded image data.
-- Whether a URL may be fetched at all is decided by the client's whitelist (urlwhitelist.lua).
local gurl = ImageStickers.gurl

ImageStickers.ImageURL = {}

local supportedFormats = {"png", "jpg"}

--Magic bytes -> format. GIF/WEBP are recognised only so we can give a useful error.
local signatures = {
    {format = "png",  bytes = "\137PNG\r\n\26\n"},
    {format = "jpg",  bytes = "\255\216\255"},
    {format = "gif",  bytes = "GIF8"},
    {format = "webp", bytes = "RIFF", at = 1, also = "WEBP", alsoAt = 9},
}

---Validates the link and rewrites share/page links to direct downloads.
---@return boolean ok
---@return string urlOrError
function ImageStickers.ImageURL.Normalize(link)
    if link == nil or string.Trim(link) == "" then
        return false, ImageStickers.Language.GetPhrase("imagesticker.nourl", "No URL")
    end

    link = string.Trim(link)
    local scheme = string.match(link, "^(%w-)://")
    if scheme == nil then
        link = "https://" .. link
    elseif scheme ~= "http" and scheme ~= "https" then
        return false, "Bad link (must be http or https)"
    end

    link = gurl.make_downloadable(link)
    if gurl.site_of(link) == nil then
        return false, "Bad link (malformed URL)"
    end

    return true, link
end

---@return string host The lowercase host of a normalized URL, for messages.
function ImageStickers.ImageURL.Host(link)
    local site = gurl.site_of(link)
    return site and string.match(site, "^([^/]+)") or link
end

---Identifies image data by its leading bytes, so links don't need a file extension.
---@return string? format One of "png", "jpg", "gif", "webp", or nil if not an image.
function ImageStickers.ImageURL.SniffFormat(body)
    if not isstring(body) then return nil end

    for _, sig in ipairs(signatures) do
        local at = sig.at or 1
        if string.sub(body, at, at + #sig.bytes - 1) == sig.bytes then
            if sig.also == nil or string.sub(body, sig.alsoAt, sig.alsoAt + #sig.also - 1) == sig.also then
                return sig.format
            end
        end
    end

    return nil
end

function ImageStickers.ImageURL.IsSupportedFormat(format)
    return table.HasValue(supportedFormats, format)
end

function ImageStickers.ImageURL.SupportedFormats()
    return supportedFormats
end

---Filesystem-safe cache key for a normalized URL.
function ImageStickers.ImageURL.CacheKey(link)
    return util.SHA1(link)
end

