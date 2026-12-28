-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/functions.lua
Aeris.Premiums = Aeris.Premiums or {}

local function getActivePremium(pPlayer)
    if not IsValid(pPlayer) then return nil end

    local tEntry = Aeris.Premiums[pPlayer:SteamID()]
    if not tEntry then return nil end

    if os.time() >= (tEntry.expires or 0) then
        if SERVER and Aeris.PremiumHandler then
            Aeris.PremiumHandler:RemovePremiumSteamID(pPlayer:SteamID())
        end
        return nil
    end

    return tEntry
end

function Aeris:IsAdmin(pPlayer)
    return Aeris.Config.AdminRanks[pPlayer:GetUserGroup()]
end

function Aeris:IsStaff(pPlayer)
    return Aeris.Config.StaffRanks[pPlayer:GetUserGroup()] == true
end

function Aeris:IsVIP(pPlayer)
    if Aeris:IsAdmin(pPlayer) then return true end

    local tEntry = getActivePremium(pPlayer)
    return tEntry ~= nil
end

function Aeris:IsVIPPlus(pPlayer)
    if Aeris:IsAdmin(pPlayer) then return true end

    local tEntry = getActivePremium(pPlayer)
    if not tEntry then return false end

    return os.time() < (tEntry.plusExpires or 0)
end

local DAILY_RESET_HOUR = 6
local DAILY_RESET_OFFSET = DAILY_RESET_HOUR * 60 * 60

function Aeris.GetDailyKey()
	return os.date("%Y-%m-%d", os.time() - DAILY_RESET_OFFSET)
end

function Aeris.GetNextDailyReset()
	local tDay = os.date("*t", os.time() - DAILY_RESET_OFFSET)

	return os.time({year = tDay.year, month = tDay.month, day = tDay.day + 1, hour = DAILY_RESET_HOUR})
end

