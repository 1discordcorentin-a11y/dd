-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/shared/thresholds/kick.lua
local THRESHOLD = {}

THRESHOLD.Name = "Kick"

THRESHOLD.Params = {
    { name = "reason", type = "string" },
}

function THRESHOLD:Execute(pPlayer, ...)
    local tParams = {...}
    local sReason = tParams[1]

    pPlayer:Kick(sReason)
end

WarningSystem7452em:RegisterThreshold("Kick", THRESHOLD)
