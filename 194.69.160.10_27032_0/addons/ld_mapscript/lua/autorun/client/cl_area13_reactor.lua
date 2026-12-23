-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/client/cl_area13_reactor.lua
local map = game.GetMap()
if string.sub(map, 1, 6) ~= "poulet" and map ~= "lockdown_armed_containment_area13" and string.find(map, "area13_v3", 1, true) == nil then return end
print("AREA 13 REACTOR>>>>>>STARTING")

A13 = A13 or {}
A13.Reactor = A13.Reactor or {}

local currentVoice
net.Receive("LD.Reactor.Voice", function()
    local snd = net.ReadString()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if snd == "area13_reactor/reactor_alarm.wav" then
        ply:EmitSound(snd, 0, 100, 0.25)
        return
    end
    if currentVoice then currentVoice:Stop() end

    if snd == "area13_reactor/reactor_final.wav" then
        surface.PlaySound(snd)
        return
    end

    currentVoice = CreateSound(ply, snd)
    if currentVoice then
        currentVoice:SetSoundLevel(0)
        currentVoice:Play()
    end
end)

