-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/hooks.lua

hook.Add("HUDPaint", "Slawer.Elections:HUDPaint", function()
    if Slawer.Elections.HUDTexts[GetGlobalInt("Slawer.Elections:CurrentState")] then
        local sText = Slawer.Elections.HUDTexts[GetGlobalInt("Slawer.Elections:CurrentState")]

        draw.SimpleText(sText, "Slawer.Elections:B35", ScrW() * 0.5 + 2, 10 + 2, color_black, 1)
        draw.SimpleText(sText, "Slawer.Elections:B35", ScrW() * 0.5, 10, color_white, 1)
    end

end)
