-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/core/sh_core.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
function Suggestions:Notify(pPlayer, strText)
    if (SERVER) then
        net.Start("Suggestions.Notify")
            net.WriteString(strText)
        net.Send(pPlayer)
    else
        local UI = _G.LDUI
        if UI and UI.Toast then
            UI.Toast(strText, "info", 3)
        else
            chat.AddText(Color(194, 59, 59), "[Suggestions] ", color_white, strText)
        end
    end
end
