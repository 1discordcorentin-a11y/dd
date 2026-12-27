-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!teams/sh_teams.lua
Teams = Teams or {}

function AddTeam( Name, color, model, Description, command, spawn )
    local CustomTeam = { name = Name, model = model, Des = Description, command = command, spawn = spawn }
    table.insert( Teams, CustomTeam )
    team.SetUp( #Teams, Name, color )
    team.SetSpawnPoint(#Teams, spawn)
    local Team = #Teams

    if type( model ) == "table" then
        for _, v in pairs( model ) do util.PrecacheModel( v ) end
    else 
        util.PrecacheModel( model )
    end

    return Team
end

function team.GetModels( index )
    return Teams[ index ].model
end

function GM:CreateTeams()
    -- Prisoner 106 (Trepang2, Workshop 3302260773, user 2026-12-19): bodygroups helmet/vest/pouches/ammo,
    -- see gameplay/sh_playermodels.lua and gameplay/sv_bodygroups.lua
    TEAM_PRISONER = AddTeam( "Prisoner", Color(235, 103, 52), {
        "models/trepang/playerm/prisoner106.mdl",
    },"Prisoner", "prisoner", 
    {
        "info_player_start"
    } )
    -- IGB 106 (Trepang2 Subject 106 pack, Workshop 3034903001, user 2026-12-23): bodygroups in gameplay/sh_gameplay_config.lua
    TEAM_GUARD = AddTeam( "Guard", Color(52, 95, 235), "models/tpang/playerm/igb106.mdl", "Guard", "guard", {"info_landmark"} )
    -- UA Marcus (Urban Assault, user 2026-12-20): put on when a prisoner escapes (gameplay/sv_playermodels.lua)
    TEAM_ESCAPED = AddTeam( "Escaped", Color(229, 56, 59), "models/urbanassault/ua_marcus.mdl", "Escaped", "escaped", {"info_player_start"} )
end
//GM:CreateTeams()
