-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/police/sh_police.lua
-- Guard tools: handcuffs (weapon_jb_handcuffs) and taser (weapon_jb_taser). Settings shared by server and client.
JailBreak.PoliceConfig = {
    cuffRange = 80,        -- units: handcuffs work up close. They confiscate the tools, never the weapons
    cuffTime = 1.5,        -- seconds to hold left click (instant on a tased target, and for the jailer class)
    disarmNoPickup = 5,    -- seconds a disarmed player cannot pick anything up
    taserRange = 350,      -- units
    taserRecharge = 4,     -- seconds between two shots
    stunTime = 1.5,        -- seconds a tased player cannot move (electrician class: longer)
    stunRagdoll = true,    -- a tased player falls on the floor (sv_taser_fall.lua); false = frozen standing up
    stunImmunity = 2,      -- seconds after a stun during which a new tase does nothing (no stun lock)
    dropDespawn = 180,     -- seconds before dropped weapons / resources disappear
    toolDespawn = 60,      -- same for everything of ours that is not a gun: tools, handcuffs, taser, keycard... (user 2026-12-27)
    toolBounty = 100,      -- $ for a guard who picks up an escape tool (JailBreak.ToolClasses). Below every dealer price and
                           -- below ClassConfig.customsPay: no farming, and the customs class stays worth it
}

