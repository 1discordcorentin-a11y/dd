-- oink.industries
-- lua source: addons/floridarp_warns/lua/floridarp_warns/sh_config.lua
FloridaRPWarns = FloridaRPWarns or {}
local W = FloridaRPWarns
W.Config = {
    Commands = {["!warns"] = true, ["!warn"] = true, ["/warns"] = true, ["/warn"] = true, ["!frwarn"] = true},
    Groups = {modo = 1, moderator = 2, moderateur = 2, ["modérateur"] = 2, admin = 3, superadmin = 4,
        ["modo test"] = 1, ["modo [test]"] = 1, ["modo [ test]"] = 1},
    RemoveMinRank = 3, -- admin et superadmin
    ProtectStaff = true, -- ne pas sanctionner un staff de rang egal ou superieur
    AutoBan = true, -- requiert ULib; les bans apparaissent dans ULX
    Thresholds = {[3] = 1440, [5] = 10080}, -- minutes
    MaxReasonBytes = 300,
    PageSize = 25
}
function W.Rank(group)
    return W.Config.Groups[string.lower(tostring(group or ""))] or 0
end

