-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/escape/cl_escape.lua
-- Short feedback messages from the escape tools (wrong tool, repair, bomb...)
net.Receive("JailBreak:Notify", function()
    local text = net.ReadString()
    local kind = net.ReadUInt(3)
    notification.AddLegacy(text, kind, 3)
    if kind == NOTIFY_ERROR then surface.PlaySound("buttons/button10.wav") end
end)

