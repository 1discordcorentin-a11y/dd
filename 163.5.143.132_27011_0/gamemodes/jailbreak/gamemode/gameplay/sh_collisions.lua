-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_collisions.lua
-- No collision between players (user rule 2026-12-15): everybody walks through everybody, any team.
--
-- Players are put in COLLISION_GROUP_DEBRIS_TRIGGER. In the engine's collision rules (CGameRules::ShouldCollide)
-- that group only collides with COLLISION_GROUP_NONE: the world, closed doors, props, and every trace that
-- uses the default group, i.e. bullets, melee, taser and explosions. So shots still hit players, while
-- player movement (COLLISION_GROUP_PLAYER_MOVEMENT) and other players go through. It still touches triggers.
--
-- 2026-12-16: the first version used COLLISION_GROUP_PASSABLE_DOOR. Open doors are in that group too, and two
-- entities of that group DO collide: the door pushed players back or let them through at random. Fixed here.
-- Not done with a ShouldCollide hook on purpose: GMod also asks that hook for traces between the shooter and
-- the target, which could let bullets go through players.
local GROUP = COLLISION_GROUP_DEBRIS_TRIGGER

if SERVER then
    local function Apply(ply)
        if not IsValid(ply) then return end
        ply:SetAvoidPlayers(false) -- no soft push between players standing inside each other
        if ply:GetCollisionGroup() ~= GROUP then
            ply:SetCollisionGroup(GROUP)
            ply:CollisionRulesChanged()
        end
    end

    JailBreak.AddHook("PlayerSpawn", function(self, ply)
        Apply(ply)
        timer.Simple(0, function() Apply(ply) end) -- after anything else that runs on spawn
    end, "NoPlayerCollisions")

    JailBreak.AddHook("PlayerInitialSpawn", function(self, ply) Apply(ply) end, "NoPlayerCollisions_Initial")

    -- Safety net: something (an addon, a ragdoll/vehicle exit) may reset the group
    timer.Create("JailBreak:NoPlayerCollisions", 2, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if ply:Alive() and ply:GetCollisionGroup() ~= GROUP then Apply(ply) end
        end
    end)
end

