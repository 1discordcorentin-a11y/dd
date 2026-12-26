-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/playurl.lua
----------------------------------------------------------------------------------------------
--[[                                   DECLARER VARIABLES                                 ]]--
---------------------------------------------------------------------------------------------- 
local sam, command = sam, sam.command

----------------------------------------------------------------------------------------------
--[[                                    DECLARER LES NETS                                 ]]--
---------------------------------------------------------------------------------------------- 

if SERVER then 
    util.AddNetworkString("MAEL:SAM:PLAYURL:PLAY")
    util.AddNetworkString("MAEL:SAM:PLAYURL:STOP")
end

----------------------------------------------------------------------------------------------
--[[                                    DEFINIR COMMANDES                                 ]]--
---------------------------------------------------------------------------------------------- 

command.set_category("URL")

command.new("PlayURL")
    :SetPermission("PlayURL", "admin")
    :AddArg("text", {hint = "URL", optional = false})
    :AddArg("number", {hint = "Volume", min = 0, max = 5, round = false, optional = true, default = 1})
    :Help("Plays a sound from the given URL to all players \n \n[ VOLUME ] \n> 0 = 0%\n> 0.5 = 50%\n> 1 = 100%\n> 2 = 200%   \n> Max =  5")
    :OnExecute(function(ply, url, volume)
        net.Start("MAEL:SAM:PLAYURL:PLAY") 
        net.WriteString(url) 
        net.WriteString(volume)
        net.Broadcast() 
    end)
:End()

command.new("StopURL")
    :SetPermission("StopURL", "admin")
    :Help("Stop URL Sounds")
    :OnExecute(function(ply)
        net.Start("MAEL:SAM:PLAYURL:STOP") 
        net.Broadcast() 
    end)
:End()

----------------------------------------------------------------------------------------------
--[[                                     GERER L'AUDIO                                    ]]--
---------------------------------------------------------------------------------------------- 

if CLIENT then
    net.Receive("MAEL:SAM:PLAYURL:PLAY", function()
        local url = net.ReadString() 
        local volume = net.ReadString()
        sound.PlayURL(url, "", function(station)
            print(volume)
            if IsValid(station) then
                SAM_SOUND_VAR = station
                SAM_SOUND_VAR:Play()
                SAM_SOUND_VAR:SetVolume(tonumber(volume))
            else
                print("Enter a valid URL!")
            end
        end)
    end)

    net.Receive("MAEL:SAM:PLAYURL:STOP", function()
        if IsValid(SAM_SOUND_VAR) then
            SAM_SOUND_VAR:Stop() 
        end
    end)
end

