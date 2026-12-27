-- oink.industries
-- lua source: @militaryrp/gamemode/modules/karma/sh_karma.lua


ParadoxMRP.Karma = ParadoxMRP.Karma or {}
local Karma = ParadoxMRP.Karma

Karma.NET_NAME = "ParadoxMRP:KarmaNet"
Karma.ACTION_BITS = 4

Karma.ACT_RECOMMEND = 1
Karma.ACT_LIST_PLAYERS = 2
Karma.ACT_PLAYER_DETAIL = 3
Karma.ACT_AUDIT_LIST = 4
Karma.ACT_AUDIT_DECIDE = 5
Karma.ACT_PERKS_LIST = 6

Karma.STATUS_VALIDATED = 1
Karma.STATUS_PENDING_AUDIT = 2
Karma.STATUS_REJECTED = 3

Karma.MAX_NOTE_LEN = 160
Karma.WINDOW_SECONDS = 90 * 86400
Karma.ANTI_CRONY_SECONDS = 7 * 86400
Karma.FILTER_ALL = 0
Karma.FILTER_HIGH_TIER = 1
Karma.FILTER_FLAGGED = 2

Karma.Reasons = {
[1] = "Scène RP exemplaire",
[2] = "Aide nouveau",
[3] = "Leadership",
[4] = "Fair-play",
}
Karma.ReasonCount = 4

Karma.BaseWeightByTier = {
[0] = 0.20,
[1] = 0.75,
[2] = 1.00,
[3] = 1.15,
[4] = 1.35,
[5] = 1.50,
}

Karma.TierNames = {
[0] = "H0 · Sanctionné",
[1] = "H1 · Reprise",
[2] = "H2 · Régulier",
[3] = "H3 · Engagé",
[4] = "H4 · Exemplaire",
[5] = "H5 · Référence",
}

function Karma.ComputeHonorTier(distinctStaff90d, warns90d, bans90d, activeBans)
if (activeBans or 0) > 0 then return 0, Karma.BaseWeightByTier[0] end

local staff = distinctStaff90d or 0

if staff >= 5 then return 5, Karma.BaseWeightByTier[5] end

if staff >= 3 then return 4, Karma.BaseWeightByTier[4] end

if staff == 2 then return 3, Karma.BaseWeightByTier[3] end

if staff == 0 and ((warns90d or 0) + (bans90d or 0)) >= 1 then
return 1, Karma.BaseWeightByTier[1]
end

return 2, Karma.BaseWeightByTier[2]
end

function Karma.ComputeVoteWeight(tier, warns90d, bans90d)
local base = Karma.BaseWeightByTier[tier] or 1.00
local warns = math.max(0, warns90d or 0)
local bans = math.max(0, bans90d or 0)
local raw = math.Clamp(base * (0.5 ^ warns) * (0.25 ^ bans), 0.20, 1.50)

return math.floor(raw * 100 + 0.5) / 100
end

function Karma.ComputeSmoothedRating(weightedSum, weightTotal)
return ((weightedSum or 0) + 15) / ((weightTotal or 0) + 5)
end

