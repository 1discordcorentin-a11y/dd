-- oink.industries
-- lua source: lua/autorun/client/parisrp_hidevoice.lua
hook.Add("HUDShouldDraw", "ParisRP_HideVoice", function(name)
    if name == "CHudVoiceStatus" or name == "CHudVoiceSelfStatus" then
        return false
    end
end)

hook.Add("PlayerStartVoice", "ParisRP_HideVoicePanel", function(ply)
    return true
end)
