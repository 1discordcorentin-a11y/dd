-- oink.industries
-- lua source: addons/kaven_tickets/lua/kaven_tickets/shared.lua
KavenTickets = KavenTickets or {}
local T = KavenTickets
T.Version = "20261004.2"
local ranks = {helper=true, dev=true, animateur=true, modotest=true, moderateur=true, modoplus=true, devassist=true,
    admin=true, sadmin=true, gerant=true, responsable=true, superadmin=true, fondateur=true}
function T.IsStaff(p)
    return IsValid(p) and p:IsPlayer() and (ranks[p:GetUserGroup()] == true
        or (p.HasPermission and p:HasPermission("see_admin_chat") == true)) or false
end

function T.IsFounder(p)
    return IsValid(p) and p:IsPlayer() and (p:GetUserGroup() == "fondateur" or p:GetUserGroup() == "superadmin") or false
end
function T.Clean(text, limit)
    text = utf8.force(tostring(text or "")):gsub("[%c]", " "):Trim()
    local result, size = {}, 0
    for _, char in utf8.codes(text) do
        local c = utf8.char(char)
        if size + #c > limit then break end
        result[#result+1], size = c, size + #c
    end
    return table.concat(result)
end

