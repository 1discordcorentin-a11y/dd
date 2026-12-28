-- oink.industries
-- lua source: addons/argon-lib/lua/argon_lib/client/functions.lua
Argon.Fonts = {}

RY = function(x) return ScrH() * (x / 1080) end

function Argon:Font(iSize, sType, iBlurSize)

    iSize = iSize or 15
    sType = sType or "Medium"
    iBlurSize = iBlurSize or 0

    local sName = ("Argon:Font:%i:%s:%i"):format(iSize, sType, iBlurSize)
    if not Argon.Fonts[sName] then

        surface.CreateFont(sName, {
            font = ("Outfit %s"):format(sType):Trim(),
            size = RY(iSize),
            weight = 0,
            extended = false,
            blursize = iBlurSize
        })

        Argon.Fonts[sName] = true

    end

    return sName

end

function Argon:GetTextSize(sText, sFont)

    surface.SetFont(sFont)
    local iWide, iTall = surface.GetTextSize(sText)

    return iWide, iTall

end

function Argon:GetTextWidth(sText, sFont)

    return select(1, self:GetTextSize(sText, sFont))

end

function Argon:GetTextHeight(sText, sFont)

    return select(2, self:GetTextSize(sText, sFont))

end

function Argon:StencilMask(fn_mask, fn_draw, invert)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_NEVER)
    render.SetStencilFailOperation(STENCIL_REPLACE)

    fn_mask()

    render.SetStencilCompareFunction(invert and STENCIL_GREATER or STENCIL_EQUAL)
    render.SetStencilFailOperation(STENCIL_KEEP)

    fn_draw()

    render.SetStencilEnable(false)
    render.ClearStencil()
end

function Argon:TruncateText(sText, sFont, iMaxWidth)
    surface.SetFont(sFont)

    local w = surface.GetTextSize(sText)
    if w <= iMaxWidth then
        return sText
    end

    local ellipsis = "..."
    local ellipsisWidth = surface.GetTextSize(ellipsis)

    for i = #sText, 1, -1 do
        local sub = string.sub(sText, 1, i)
        local subWidth = surface.GetTextSize(sub)

        if subWidth + ellipsisWidth <= iMaxWidth then
            return sub .. ellipsis
        end
    end

    return ellipsis
end

function Argon:GradientText(sText, sFont, iX, iY, c1, c2, sXAlign, sYAlign)
    sText = tostring(sText)
    sFont = sFont or "DermaDefault"
    iX = iX or 0
    iY = iY or 0
    c1 = c1 or color_white
    c2 = c2 or color_white
    sXAlign = sXAlign or TEXT_ALIGN_LEFT
    sYAlign = sYAlign or TEXT_ALIGN_TOP

    surface.SetFont(sFont)
    local iWText, iHText = surface.GetTextSize(sText)

    local rStep = (c2.r - c1.r) / #sText
    local gStep = (c2.g - c1.g) / #sText
    local bStep = (c2.b - c1.b) / #sText
    local aStep = (c2.a - c1.a) / #sText
    
    if sXAlign == TEXT_ALIGN_CENTER then
        iX = iX - iWText / 2
    elseif sXAlign == TEXT_ALIGN_RIGHT then
        iX = iX - iWText
    end
    
    if sYAlign == TEXT_ALIGN_CENTER then
        iY = iY - iHText / 2
    elseif sYAlign == TEXT_ALIGN_BOTTOM then
        iY = iY - iHText
    end

    local iCurrentX = iX
    for i = 1, #sText do
        local sChar = sText:sub(i, i)
        local color = Color(
            c1.r + rStep * (i - 1),
            c1.g + gStep * (i - 1),
            c1.b + bStep * (i - 1),
            c1.a + aStep * (i - 1)
        )
        
        surface.SetTextColor(color)
        surface.SetTextPos(iCurrentX, iY)
        surface.DrawText(sChar)
        
        local iWChar, _ = surface.GetTextSize(sChar)
        iCurrentX = iCurrentX + iWChar
    end
end

local tCachedMaterials = {}
local tURLMaterials = {}
local tPendingDownloads = {}

function Argon:Material(sMat)
    if tCachedMaterials[sMat] and (not tCachedMaterials[sMat]:IsError()) then return tCachedMaterials[sMat] end
    local mMat = Material(sMat,"smooth noclamp")
    tCachedMaterials[sMat] = mMat
    return mMat
end

function Argon:MaterialFromURL(sURL, fnCallback, sParams)
    if not isstring(sURL) or sURL == "" then
        if fnCallback then fnCallback(nil) end
        return
    end
    
    sParams = sParams or "smooth noclamp"
    
    if tURLMaterials[sURL] then
        if fnCallback then 
            fnCallback(tURLMaterials[sURL])
        end
        return
    end
    
    if tPendingDownloads[sURL] then
        table.insert(tPendingDownloads[sURL], fnCallback)
        return
    end
    
    tPendingDownloads[sURL] = {fnCallback}
    
    local sFileName = util.CRC(sURL) .. ".png"
    local sFilePath = "argon_lib_materials/" .. sFileName
    
    http.Fetch(sURL,
        function(sBody, iSize, tHeaders, iCode)
            if iCode ~= 200 or not sBody or sBody == "" then
                for _, fn in ipairs(tPendingDownloads[sURL] or {}) do
                    if fn then fn(nil) end
                end
                tPendingDownloads[sURL] = nil
                return
            end
            
            if not file.Exists("argon_lib_materials", "DATA") then
                file.CreateDir("argon_lib_materials")
            end
            
            file.Write(sFilePath, sBody)
            
            local sMaterialPath = "../data/" .. sFilePath
            local mMat = Material(sMaterialPath, sParams)
            
            if mMat:IsError() then
                for _, fn in ipairs(tPendingDownloads[sURL] or {}) do
                    if fn then fn(nil) end
                end
                tPendingDownloads[sURL] = nil
                return
            end
            
            tURLMaterials[sURL] = mMat
            
            for _, fn in ipairs(tPendingDownloads[sURL] or {}) do
                if fn then fn(mMat) end
            end
            tPendingDownloads[sURL] = nil
        end,
        function(sError)
            for _, fn in ipairs(tPendingDownloads[sURL] or {}) do
                if fn then fn(nil) end
            end
            tPendingDownloads[sURL] = nil
        end
    )
end

local tSounds = {
    ["click"] = "argon_sfx/click.wav",
    ["hover"] = "argon_sfx/hover.wav",
    ["open"] = "argon_sfx/open.wav",
    ["close"] = "argon_sfx/close.wav",
}

function Argon:PlaySound(sSound)
    local sPath = tSounds[sSound]
    if sPath then
        surface.PlaySound(sPath)
    end
end
