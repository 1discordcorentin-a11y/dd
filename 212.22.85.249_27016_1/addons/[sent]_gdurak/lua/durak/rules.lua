-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/rules.lua
durak = durak or {}

local rankOrder = {}
for i, r in ipairs(durak.RANKS) do rankOrder[r] = i end

function durak.RankValue(rank)
    return rankOrder[rank]
end

function durak.Beats(def, att, trump)
    if def.suit == att.suit then
        return durak.RankValue(def.rank) > durak.RankValue(att.rank)
    end

    return def.suit == trump and att.suit ~= trump
end

function durak.SameCard(a, b)
    return a.suit == b.suit and a.rank == b.rank
end

function durak.SameRankBatch(cards)
    if not cards or #cards == 0 then return nil end

    local rank = cards[1].rank
    local seen = {}

    for _, c in ipairs(cards) do
        if c.rank ~= rank then return nil end
        local key = c.suit .. c.rank
        if seen[key] then return nil end
        seen[key] = true
    end

    return rank
end

