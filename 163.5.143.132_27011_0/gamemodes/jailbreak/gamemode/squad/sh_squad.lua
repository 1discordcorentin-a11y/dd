-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/squad/sh_squad.lua
-- Squads: players group up (3 max) to play with their friends. Shared helpers.
-- A player's squad is networked: NW2Int "jb_squad" (0 = none) and "jb_squad_slot" (1..3, its color).
JailBreak.SquadConfig = {
    maxSize = 3,     -- players per squad (user rule 2026-12-14)
    inviteTime = 30, -- seconds an invitation stays valid
}

function JailBreak:SquadId(ply)
    return IsValid(ply) and ply:GetNW2Int("jb_squad", 0) or 0
end

-- Side of a player: "guard", "prisoner" (escaped players too) or nil (staff on duty: no side until he plays again).
-- A squad never mixes the two sides (user rule 2026-12-23).
function JailBreak:SquadCamp(ply)
    local t = IsValid(ply) and ply:Team()
    if t == TEAM_GUARD then return "guard" end
    if t == TEAM_PRISONER or t == TEAM_ESCAPED then return "prisoner" end
end

-- Other players of the same squad (empty if none)
function JailBreak:SquadMates(ply)
    local id, list = self:SquadId(ply), {}
    if id == 0 then return list end
    for _, p in ipairs(player.GetAll()) do
        if p ~= ply and p:GetNW2Int("jb_squad", 0) == id then list[#list + 1] = p end
    end
    return list
end

-- Theme key of a squad color: "squad-1", "squad-2" or "squad-3"
function JailBreak:SquadColorKey(ply)
    return "squad-" .. math.Clamp(IsValid(ply) and ply:GetNW2Int("jb_squad_slot", 1) or 1, 1, 3)
end

