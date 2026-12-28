-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/premium_handler.lua
Aeris.Premiums = Aeris.Premiums or {}
Aeris.PremiumHandler = Aeris.PremiumHandler or {}

net.Receive("Aeris:PremiumHandler:SendPremiums", function()
    Aeris.Premiums = net.ReadTable() or {}
end)

hook.Add("InitPostEntity", "Aeris:PremiumHandler:RequestPremiums", function()
    net.Start("Aeris:PremiumHandler:RequestPremiums")
    net.SendToServer()
end)

function Aeris.PremiumHandler:IsPremium(sMinTier)
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) then return false end

    local tEntry = Aeris.Premiums[pPlayer:SteamID()]
    if not tEntry then return false end
    if os.time() >= (tEntry.expires or 0) then return false end

    if not sMinTier then return true end

    sMinTier = string.lower(tostring(sMinTier))
    if sMinTier ~= "vip+" and sMinTier ~= "vipplus" and sMinTier ~= "vip_plus" then return true end

    return os.time() < (tEntry.plusExpires or 0)
end

