-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/emotes.lua
durak = durak or {}

durak.Emotes = {
    "Angry", "Cringe", "Flowers", "Fuck", "Happy", "Kiss",
    "Laugh", "Neutral", "Oops", "Point", "Think", "Tongue", "Whistle",
} --Maybe i will add more emotes

durak.EmoteCooldown = 0.3
durak.EmoteGrow = 0.5
durak.EmoteHold = 1.2
durak.EmoteFade = 0.5

function durak.EmotePath(name)
    return "emoji/" .. name .. ".png"
end

