-- oink.industries
-- lua source: addons/darkrpmodification-master/lua/darkrp_customthings/doorgroups.lua
--[[---------------------------------------------------------------------------
Door groups
---------------------------------------------------------------------------
The server owner can set certain doors as owned by a group of people, identified by their jobs.


HOW TO MAKE A DOOR GROUP:
AddDoorGroup("NAME OF THE GROUP HERE, you will see this when looking at a door", Team1, Team2, team3, team4, etc.)
---------------------------------------------------------------------------]]


-- Example: AddDoorGroup("Cops and Mayor only", TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR)
-- Example: AddDoorGroup("Gundealer only", TEAM_GUN)
AddDoorGroup("Forces de l'ordre",
    TEAM_ASVP,
    TEAM_POLICEMUNICIPALE,
    TEAM_POLICENATIONALE,
    TEAM_BST,
    TEAM_CRS,
    TEAM_BAC,
    TEAM_BRI,
    TEAM_RESPONSABLEGENERAL,
    TEAM_COMMISSAIRE
)
