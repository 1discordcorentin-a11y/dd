-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/classes/cl_pickpocket.lua
-- Pickpocket class, client side: what the server says (sv_pickpocket.lua), read by the bar (hud/cl_hud.lua) and by the
-- hint "Maintenir E" (loadout/cl_weapon_drop.lua).
JailBreak.PickpocketWait = JailBreak.PickpocketWait or {} -- guard -> CurTime when he can be searched again
JailBreak.Pickpocket = nil                                -- { running, name, start, result, resultAt }

net.Receive("JailBreak:Pickpocket", function()
    local state, guard, wait = net.ReadUInt(3), net.ReadEntity(), net.ReadFloat()
    if wait > 0 and IsValid(guard) then JailBreak.PickpocketWait[guard] = CurTime() + wait end
    if state == 0 then
        JailBreak.Pickpocket = { running = true, name = IsValid(guard) and guard:Nick() or "lui", start = CurTime(), result = 0, resultAt = 0 }
        return
    end
    local p = JailBreak.Pickpocket
    if not p or not p.running then return end
    p.running, p.result, p.resultAt = false, state, CurTime()
end)

