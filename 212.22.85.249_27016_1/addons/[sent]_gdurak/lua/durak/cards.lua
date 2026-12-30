-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/cards.lua
durak = durak or {}

durak.SUITS = { "hearts", "diamonds", "clubs", "spades" }
durak.RANKS = { "6", "7", "8", "9", "10", "J", "Q", "K", "A" }
durak.HandSize = 6

function durak.Deck()
    local deck = {}

    for _, s in ipairs(durak.SUITS) do
        for _, r in ipairs(durak.RANKS) do
            deck[#deck + 1] = { suit = s, rank = r }
        end
    end

    table.Shuffle(deck)

    return deck
end

function durak.Path(suit, rank)
    return "cards/" .. suit .. "_" .. rank .. ".png"
end

function durak.BackPath()
    return "cards/card_back.png"
end

