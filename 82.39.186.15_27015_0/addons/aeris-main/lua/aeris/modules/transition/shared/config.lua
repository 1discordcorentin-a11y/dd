-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/transition/shared/config.lua
Aeris.Transition.Config = {}

Aeris.Transition.Config.MaxDuration = 30

Aeris.Transition.Config.AnimatorsRanks = {
    ["superadmin"] = true,
    ["animateur"] = true,
}

function Aeris.Transition:CanUse(pPlayer)
    return Aeris.Transition.Config.AnimatorsRanks[pPlayer:GetUserGroup()]
end
