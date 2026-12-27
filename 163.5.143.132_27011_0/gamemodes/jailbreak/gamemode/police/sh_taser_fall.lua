-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/police/sh_taser_fall.lua
-- A tased player falls as a ragdoll for the time of the stun (user 2026-12-24), and keeps talking.
-- He never dies nor respawns: he stays alive, frozen and hidden next to a prop_ragdoll, so his weapons, health, Kevlar,
-- class and voice are untouched. The two entities know each other through these two functions.

-- Ragdoll of a player lying on the floor, or nil
function JailBreak:BodyOf(ply)
    local body = ply:GetNW2Entity("jb_ragdoll")
    return IsValid(body) and body or nil
end

-- The player himself, or the one this ragdoll stands for. nil for anything else.
function JailBreak:PlayerOf(ent)
    if not IsValid(ent) then return nil end
    if ent:IsPlayer() then return ent end
    if ent:GetClass() ~= "prop_ragdoll" then return nil end
    local ply = ent:GetNW2Entity("jb_body_of")
    return IsValid(ply) and ply:IsPlayer() and ply or nil
end

