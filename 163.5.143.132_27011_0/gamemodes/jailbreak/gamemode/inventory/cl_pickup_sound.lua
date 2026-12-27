-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/inventory/cl_pickup_sound.lua
-- Pickup sound: a short blip, a little higher for each resource picked up in a row (combo resets after 1.5 s).
local combo, last = 0, 0

net.Receive("JailBreak:PickupSound", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end -- still joining: the server can pick up a resource for us before our player exists here
    local now = CurTime()
    combo = (now - last < 1.5) and math.min(combo + 1, 10) or 0
    last = now
    ply:EmitSound("buttons/blip1.wav", 75, 100 + combo * 8, 0.5, CHAN_AUTO)
end)

