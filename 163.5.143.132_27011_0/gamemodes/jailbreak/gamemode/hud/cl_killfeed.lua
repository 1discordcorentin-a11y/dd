-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_killfeed.lua
-- Kill feed, client side: turns each death sent by sv_killfeed.lua into a line of the HUD page (cl_killfeed_markup.lua).

-- The default GMod kill feed records nothing any more, so it draws nothing
function GM:AddDeathNotice() end

net.Receive("JailBreak:KillFeed", function()
    local me = LocalPlayer()
    if not IsValid(me) then return end
    local victim = net.ReadUInt(8)
    local d = { v = net.ReadString(), vc = net.ReadString() }
    local cause = net.ReadString()
    local killer
    if net.ReadBool() then
        killer = net.ReadUInt(8)
        d.k, d.kc, d.head = net.ReadString(), net.ReadString(), net.ReadBool()
        local msg = JailBreak.Coins and JailBreak.Coins.ById[net.ReadString()]
        d.say = msg and msg.say or nil -- message bought at the VIP machine
    end

    if victim == me:EntIndex() then d.me = "v" elseif killer == me:EntIndex() then d.me = "k" end

    -- Guns: the drawing of the dealer catalogue. The rest: the icon of the weapon selector.
    local item = JailBreak.Dealer and JailBreak.Dealer.ById[cause]
    if item and item.cat == "weapons" then
        d.gun = item.pic
    elseif cause == "jb_bomb" then
        d.icon = "bomb"
    elseif cause == "fall" or cause == "skull" then
        d.icon = cause
    else
        d.icon = JailBreak:WeaponClassIcon(cause)
    end

    if JailBreak.HUDEmit then JailBreak:HUDEmit("kill", d) end
end)

