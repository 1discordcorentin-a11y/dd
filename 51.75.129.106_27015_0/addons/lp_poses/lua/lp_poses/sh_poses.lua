-- oink.industries
-- lua source: addons/lp_poses/lua/lp_poses/sh_poses.lua
-- lp_poses : partagé — posture en cours (NW2 « lppose » = index dans Config.Postures, 0 = aucune) et corps
local P = LPPoses
local cfg = P.Config

function P.Posture(ply)
    local i = IsValid(ply) and ply:GetNW2Int("lppose", 0) or 0
    return i > 0 and cfg.Postures[i] or nil, i
end

-- séquence du corps : celle de la posture, sinon l'attente debout (les bras sont placés ensuite, côté client)
function P.Sequence(p) return p.seq or cfg.SequenceDebout end

hook.Add("CalcMainActivity", "LPPoses.Posture", function(ply)
    local p = P.Posture(ply)
    if not p then return end
    local seq = ply:LookupSequence(P.Sequence(p))
    if not seq or seq < 0 then return end
    return ACT_MP_STAND_IDLE, seq
end)

