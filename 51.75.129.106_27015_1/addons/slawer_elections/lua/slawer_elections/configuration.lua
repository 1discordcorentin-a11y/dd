-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/configuration.lua
-- Languages you want to use (you can look at the available ones in the languages directory)
Slawer.Elections.CFG.Language = "en"

Slawer.Elections.CFG.PoliticalGroups = {
    {
        name = "No Political Group",
        color = Color(25, 25, 25)
    },
    {
        name = "Republicans",
        color = Color(41, 128, 185)
    },
    {
        name = "Democrats",
        color = Color(192, 57, 43)
    },
}

-- Candidates needed to begin the registration timer
Slawer.Elections.MinCandidatesToBegin = 1

-- Can anyone votes/registers from anywhere? (not NPC)
Slawer.Elections.VoteFromAnywhere = true
Slawer.Elections.RegisterFromAnywhere = true

-- Seconds players have to register
Slawer.Elections.RegistrationDuration = 45

-- Seconds players have to vote
Slawer.Elections.VotingDuration = 45

-- Maximum of candidates that can register to an election
Slawer.Elections.MaxCandidates = 5

-- Price anyone pays to register (0 means none)
Slawer.Elections.PriceToRegister = 500

-- Texts displayed (0 = nothing, 1 = registration, 2 = voting)
Slawer.Elections.HUDTexts = {
    -- [0] = "Elections: There is no election currently",
    [1] = "Elections: You can register",
    [2] = "Elections: You can vote",
}

-- Jobs that cannot register to the elections
Slawer.Elections.Blacklist = {
    -- ["Gangster"] = true,
    -- ["Job Two Name"] = true,
}

Slawer.Elections.CFG.Colors = {
    Primary = Color(11, 20, 40),
    Secondary = Color(19, 30, 54),
    Tertiary = Color(34, 48, 77),

    Red = Color(197, 57, 43),
    Blue = Color(41, 128, 185),
}
