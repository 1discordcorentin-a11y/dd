-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/shared.lua
-- Not self.BaseClass: with a gamemode derived from this one (gamemodes/darkrp) it is this same table, an endless loop
DEFINE_BASECLASS("gamemode_base")

GM.Name = "Jailbreak"

function GM:Initialize()
    
    BaseClass.Initialize(self)

end

local _team = team.GetAllTeams()
if _team then 
    if _team[TEAM_SPECTATOR] then 
        _team[TEAM_SPECTATOR].Joinable = false 
    
    end
end
