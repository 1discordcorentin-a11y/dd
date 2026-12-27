-- oink.industries
-- lua source: lua/flex_lib/client/util.lua
local blur = Material("pp/blurscreen")

--[[
    desc: Draw blur
    return: nil
]]--

function FlexLib:DrawBlur(pnl, intIntensity, intAmount)
    local intX, intY = pnl:LocalToScreen(0, 0)
    local intSW, intSH = ScrW(), ScrH()
    
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(blur)
    
    for i = 1, 3 do
        blur:SetFloat("$blur", (i / (intIntensity or 3) ) * (intAmount or 6))
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(intX * -1, intY * -1, intSW, intSH)
    end
end

--[[
    desc: Draw material
    return: nil
]]--

function FlexLib:DrawMaterial(x, y, w, h, color, mat, ang)
    surface.SetDrawColor(color)
    surface.SetMaterial(mat)
    
    if ( ang ) then
        surface.DrawTexturedRectRotated(x, y, w, h, ang)
    else
        surface.DrawTexturedRect(x, y, w, h)
    end
end

--[[
    desc: Get Text Size
    return: nil
]]--

function FlexLib:GetTextSize(strText, strFont)
    surface.SetFont(strFont)
    return surface.GetTextSize(strText)
end
