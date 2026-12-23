-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/shared/player.lua
local CONFIG = UBS_GLOBAL.Cfg
local UBS = {
    maxRaiders = (table.Count(CONFIG.RaiderTeams) || 0),
    wepTruckRaid = (table.Count(CONFIG.TruckRaidWeapons) || 0),
    wepSafeRaid = (table.Count(CONFIG.SafeRaidWeapons) || 0),
}

local PLY = FindMetaTable("Player")

function PLY:UBS_IsDonator()
    return CONFIG.DonatorRanks[self:GetUserGroup()]
end

function PLY:UBS_IsConveyor()
    return CONFIG.ConveyorTeams[self:Team()]
end

function PLY:UBS_IsCop()
    return CONFIG.CopsTeams[self:Team()]
end

function PLY:UBS_IsRaider()
    return (UBS.maxRaiders==0 && !self:UBS_IsConveyor() && !self:UBS_IsCop()) && true || CONFIG.RaiderTeams[self:Team()]
end

function PLY:UBS_HasRaidWeapon()
    if !self:GetActiveWeapon() || !IsValid(self:GetActiveWeapon()) then return false end

    return (UBS.wepTruckRaid==0) && true || table.HasValue(CONFIG.TruckRaidWeapons, self:GetActiveWeapon():GetClass())
end

function PLY:UBS_HasSafeRaidWeapon()
    if !self:GetActiveWeapon() || !IsValid(self:GetActiveWeapon()) then return false end

    return (UBS.wepSafeRaid==0) && true || table.HasValue(CONFIG.SafeRaidWeapons, self:GetActiveWeapon():GetClass())
end
