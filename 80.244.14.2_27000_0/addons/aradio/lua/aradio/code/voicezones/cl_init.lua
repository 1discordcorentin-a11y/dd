-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/voicezones/cl_init.lua
net.Receive("aradio:NetworkAreaSync", function()
    local c = net.ReadUInt(10)
    aradio.NetworkAreas = {}

    for i= 1, c do
        local origin = net.ReadVector()
        local ang = net.ReadAngle()
        local size = net.ReadUInt(16)
        local isNetwork = net.ReadBool()
    
        table.insert(aradio.NetworkAreas, {
            origin = origin,
            ang = ang,
            size = size,
            isNetwork = isNetwork,
            min = Vector(-size, -size, -size),
        })
    end

    aradio.NetworkAreasBackup = table.Copy(aradio.NetworkAreas)
end)

// Check if he got the sound
local sDuration = SoundDuration("akulla/radio/nosignal.mp3")
if !sDuration or sDuration == 0 then return end

timer.Create("aradio:LoopNoSignalSound", sDuration, 0, function()
    if aradio.noSignalSound then
        aradio.noSignalSound:Stop()
        aradio.noSignalSound:PlayEx(0.05, 100)
    end
end)
timer.Pause("aradio:LoopNoSignalSound")

net.Receive("aradio:NetworkChange", function()
    aradio.noSignal = !net.ReadBool()

    if aradio.noSignal and !aradio.noSignalSound then
        local wep = LocalPlayer():GetActiveWeapon()

        if IsValid(wep) and wep:GetClass() == "aradio" then
            aradio.noSignalSound = CreateSound(wep, "akulla/radio/nosignal.mp3")
            aradio.noSignalSound:PlayEx(0.05, 100)
            aradio.noSignalSound:SetSoundLevel(0)
        end

        timer.Start("aradio:LoopNoSignalSound")
    elseif !aradio.noSignal and aradio.noSignalSound then
        aradio.noSignalSound:Stop()
        aradio.noSignalSound = nil

        timer.Pause("aradio:LoopNoSignalSound")
    end
end)
