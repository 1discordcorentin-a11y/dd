-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ostplayer/client/network.lua
Aeris.Musique = Aeris.Musique or {}
Aeris.Musique.channels = Aeris.Musique.channels or {}
Aeris.Musique.volumes = Aeris.Musique.volumes or {}
Aeris.Musique.ranges = Aeris.Musique.ranges or {}

local SAVE_DELAY = 0.5

function Aeris.Musique:SetVolume(flVolume)
	self.Volume = flVolume

	for vChannel in pairs(self.volumes) do
		if not IsValid(vChannel) then continue end

		self.volumes[vChannel] = flVolume
		vChannel:SetVolume(flVolume)
	end

	timer.Create("aeris/ostplayer/save-volume", SAVE_DELAY, 1, function()
		cookie.Set("aeris_ost_volume", tostring(flVolume))
	end)
end

Aeris.Musique.network = {
    ["Play"] = function(steamid)
        if IsValid(Aeris.Musique.channels[steamid]) then
            Aeris.Musique.channels[steamid]:Stop()
            Aeris.Musique.channels[steamid] = nil
        end

        local pos = net.ReadVector()
        local path = net.ReadString()
        local range = net.ReadUInt(24)
        local notLocal = net.ReadUInt(2)

        local musicLauncher = nil
        if notLocal == 1 or notLocal == 2 then
            musicLauncher = net.ReadEntity()
        end

        sound.PlayFile(path, "noplay", function(channel)
            if not IsValid(channel) then return end
            local flVolume = Aeris.Musique.Volume or 0.5
            channel:SetVolume(flVolume)
            Aeris.Musique.selectedMusic = path
            Aeris.Musique.volumes[channel] = flVolume
            Aeris.Musique.ranges[channel] = range
            channel:Play()
			if steamid == LocalPlayer():SteamID64() then
				Aeris.Musique.isPlaying = true
			end

			local flLen = channel:GetLength()
			if flLen and flLen > 0 then
				local sCachePath = string.gsub(path, "^sound/", "")
				Aeris.Musique.TrackDurations[sCachePath] = flLen
			end

            if notLocal > 0 then
                channel:SetPos(pos)
                channel:Set3DFadeDistance(range, 0)
            end
            Aeris.Musique.channels[steamid] = channel

			if musicLauncher == LocalPlayer() then
				net.Start("Aeris:Music:Control")
				net.WriteString("SetDuration")
				net.WriteFloat(channel:GetLength())
				net.SendToServer()
			end

            hook.Add("Think", "Aeris:Music:Think:" .. steamid, function()
                if not IsValid(channel) then
                    hook.Remove("Think", "Aeris:Music:Think:" .. steamid)
                    return
                end

                local actualSound = Aeris.Musique.volumes[channel]

                if notLocal == 1 and IsValid(musicLauncher) then
                    channel:SetPos(musicLauncher:GetPos())
                    local dist = LocalPlayer():GetPos():Distance(musicLauncher:GetPos())
                    if dist >= Aeris.Musique.ranges[channel] then
                        local volDist = (1 - math.Clamp((dist - Aeris.Musique.ranges[channel]) / 500, 0, 1)) * actualSound
                        channel:SetVolume(volDist)
                    else
                        channel:SetVolume(actualSound)
                    end
                else
                    channel:SetVolume(actualSound)
                end

                if channel:GetTime() >= channel:GetLength() then
                    channel:Stop()
                    Aeris.Musique.channels[steamid] = nil
                    hook.Remove("Think", "Aeris:Music:Think:" .. steamid)
                end
            end)
        end)
    end,
    ["Pause"] = function(steamid)
        if not IsValid(Aeris.Musique.channels[steamid]) then
            return
        end

        if net.ReadBool() then
            Aeris.Musique.channels[steamid]:Pause()
			if steamid == LocalPlayer():SteamID64() then
				Aeris.Musique.isPlaying = false
			end
        else
			if steamid == LocalPlayer():SteamID64() then
				Aeris.Musique.isPlaying = true
			end
            Aeris.Musique.channels[steamid]:Play()
        end
    end,
    ["Stop"] = function(steamid)
        if not IsValid(Aeris.Musique.channels[steamid]) then
            return
        end

        Aeris.Musique.channels[steamid]:Stop()
        Aeris.Musique.channels[steamid] = nil
    end,
    ["Time"] = function(steamid)
        if not IsValid(Aeris.Musique.channels[steamid]) then
            return
        end

        Aeris.Musique.channels[steamid]:SetTime(net.ReadUInt(16))
    end,
    ["Range"] = function(steamid)
        if not IsValid(Aeris.Musique.channels[steamid]) then
            return
        end

        Aeris.Musique.ranges[Aeris.Musique.channels[steamid]] = net.ReadUInt(24)
    end,
}

net.Receive("Aeris:Music:Control", function()
    local id_network = net.ReadString()
    if not Aeris.Musique.network[id_network] then return end
    Aeris.Musique.network[id_network](net.ReadString())
end)
