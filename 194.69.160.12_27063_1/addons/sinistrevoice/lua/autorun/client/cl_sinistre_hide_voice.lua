-- oink.industries
-- lua source: addons/sinistrevoice/lua/autorun/client/cl_sinistre_hide_voice.lua
if not CLIENT then return end

hook.Add("PlayerStartVoice", "Sinistre_HideVoiceIcon_PlayerStartVoice", function()
    return true
end)

hook.Add("HUDShouldDraw", "Sinistre_HideVoiceIcon_HUDShouldDraw", function(name)
    if name == "CHudVoiceStatus" then
        return false
    end
end)

