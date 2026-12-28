-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/scoreboard/shared/config.lua
Aeris.Scoreboard.Config = Aeris.Scoreboard.Config or {}

local CFG = Aeris.Scoreboard.Config

CFG.Icons = {
    search = "aeris/scoreboard/search.png",
    close = "aeris/close_icon.png",
    trainer = "aeris/scoreboard/trainer.png",
    pokemon = "aeris/scoreboard/pokemon.png",
    coin = "aeris/coin.png",
    signal = "aeris/scoreboard/signal.png",
}

CFG.Materials = {
    pattern = "aeris/scoreboard/pattern.png",
}

CFG.Pattern = {
    sourceSize = 500,
    scale = 0.5,
}

CFG.IconColors = {
    search = Color(21, 128, 252),
    close = Color(0, 0, 0),
    trainer = Color(228, 53, 46),
    pokemon = Color(21, 128, 252),
    coin = color_white,
    signal = Color(57, 193, 97),
}

CFG.SteamNameMaxWidth = 232

CFG.StaffHint = " · cliquez sur un joueur pour agir"

CFG.StaffPanel = {
    width = 700,
    height = 590,
    right = 1304,
    top = 114,
    padding = 20,
}

CFG.Ping = {
    good = 80,
    medium = 150,
    colors = {
        good = Color(57, 193, 97),
        medium = Color(255, 184, 0),
        bad = Color(228, 53, 46),
    },
}

CFG.Anim = {
    open = 0.15,
    close = 0.12,
    row = 0.2,
    rowStagger = 0.03,
    rowSlide = 18,
    scaleFrom = 0.94,
}

CFG.Colors = {
    background = Color(238, 242, 251),
    pattern = Color(255, 255, 255, 255 * 0.02),
    border = Color(221, 221, 221),
    accent1 = Color(28, 184, 247),
    accent2 = Color(19, 113, 220),
    subtitle = Color(22, 119, 242),
    tableBg = Color(249, 250, 253),
    headerBg = Color(237, 242, 252),
    headerText = Color(25, 47, 71),
    rowShadow = Color(0, 0, 0, 255 * 0.05),
    playerName = Color(21, 128, 252),
    placeholder = Color(115, 115, 115),
    levelBarBg = Color(211, 219, 229),
    levelBarFill = Color(21, 128, 252),
    jobOutline = Color(0, 0, 0, 255 * 0.2),
    scrollTrack = Color(230, 238, 252),
    scrollGrip = Color(21, 128, 252),
}

