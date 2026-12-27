-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/channels/cl_init.lua
net.Receive("aradio:ChannelUpdate", function()
    local actionID = net.ReadUInt(4)
    local lp = LocalPlayer()

    if actionID == 0 then
        // Leave Channel ( Me )
        LocalPlayer().aradioChannelID = nil
        aradio:ResetDerma()
    elseif actionID == 1 then
        // Join channel ( Me )
        local name = net.ReadString()
        LocalPlayer().aradioChannelID = name

        aradio.Channels[name] = aradio.Channels[name] or {}
        aradio.Channels[name].members = {}

        local c = net.ReadUInt(7)

        for i=1, c do
            local e = net.ReadEntity()
            table.insert(aradio.Channels[name].members, e)
            e.aradioChannelID = name
            e.aradioIsMuted = net.ReadBool()
        end

        aradio.stateMuted = true
        aradio.stateHear = false

        aradio:ResetDerma()
    elseif actionID == 2 then
        // People joining
        local ent = net.ReadEntity()

        table.insert(aradio.Channels[lp.aradioChannelID].members, ent)
        ent.aradioChannelID = lp.aradioChannelID
        ent.aradioIsMuted = false

        if ent != lp and IsValid(ent) and IsValid(aradio.playerscrolllist) then
            aradio.playerscrolllist:addPlayer(ent)
        end
    elseif actionID == 3 then
        // People leaving
        local ply = net.ReadEntity()

        table.RemoveByValue(aradio.Channels[lp.aradioChannelID].members, ply)
        ply.aradioChannelID = nil

        if IsValid(aradio.playerscrolllist) and IsValid(ply) then
            aradio.playerscrolllist:removePlayer(ply)
        end
    elseif actionID == 4 then
        // New channel
        local c = net.ReadString()
        aradio.Channels[c] = {
            members = {},
            password = net.ReadBool()
        }
    elseif actionID == 5 then
        // Delete channel
        local name = net.ReadString()

        if !aradio.Channels[name] then return end

        for k, v in ipairs(aradio.Channels[name].members) do
            if IsValid(v) then
                v.aradioChannelID = nil
            end
        end
        aradio.Channels[name] = nil
    elseif actionID == 6 then
        // Sync all channels
        table.Merge(aradio.Channels, util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(32)))))
    elseif actionID == 7 then
        local e = net.ReadEntity()

        
        if IsValid(e) then
            e.aradioIsMuted = net.ReadBool()
        end
    elseif actionID == 8 then
        local id = lp.aradioChannelID
        local uid = net.ReadUInt(16)

        for i=1, #aradio.Channels[id].members do
            local v = aradio.Channels[id].members[i]
            
            if !v then
                table.remove(aradio.Channels[id].members, i)
            elseif !IsValid(v) then
                table.remove(aradio.Channels[id].members, i)
            elseif !v.UserID then
                table.remove(aradio.Channels[id].members, i)
            elseif v:UserID() == uid then
                table.remove(aradio.Channels[id].members, i)
            end
        end
    end
end)

// Sound when he stop speaking
hook.Add("PlayerStartVoice", "aradio:SpeakEffect", function(ply)
    ply.aradioStartSpeak = CurTime() + (aradio.Config.VoiceSoundCooldown or 2)
end)

hook.Add("PlayerEndVoice", "aradio:SpeakEffect", function(ply)
    local lp = LocalPlayer()

    ply.aradioStartSpeak = ply.aradioStartSpeak or CurTime() + (aradio.Config.VoiceSoundCooldown or 2)

    if aradio.Config.EndSound != 0 and ply.aradioStartSpeak < CurTime() and ply.aradioChannelID and ply.aradioChannelID == lp.aradioChannelID and !aradio.stateHear and !aradio.stateMuted then
        local e = lp:GetActiveWeapon()

        if IsValid(e) and e:GetClass() == "aradio" then
            lp:EmitSound("akulla/radio/soundend" .. aradio.Config.EndSound .. ".mp3", 50, 100, vol)
        end
    end
end)

// Chat if not darkrp
net.Receive("aradio:Chat", function()
    local e = net.ReadEntity()

    if IsValid(e) then
        chat.AddText(aradio.Colors.Blue, aradio.Config.Prefix, " ", e:Nick(), ": ", color_white, net.ReadString())
    end
end)
