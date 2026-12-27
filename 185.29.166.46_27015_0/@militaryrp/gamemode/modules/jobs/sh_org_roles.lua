-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/sh_org_roles.lua
ParadoxMRP.OrgRoles = ParadoxMRP.OrgRoles or {}

local OrgRoles = ParadoxMRP.OrgRoles

OrgRoles.NET_SYNC = "ParadoxMRP:OrgRolesSync"
OrgRoles.NET_MANAGE = "ParadoxMRP:OrgManagement"

OrgRoles.Action = {
REQUEST_DASHBOARD = 1,
GRANT_ROLE = 2,
REVOKE_ROLE = 3,
ALLOCATE_FUNDS = 4,
SEARCH_CANDIDATES = 5,
}

OrgRoles.Response = {
DASHBOARD = 1,
FEEDBACK = 2,
SEARCH_RESULTS = 3,
}

OrgRoles.RoleOrder = {
"faction_manager",
"faction_comanager",
"faction_treasurer",
"regiment_manager",
"regiment_comanager",
"regiment_treasurer",
}

OrgRoles.Roles = {
faction_manager = {
id = "faction_manager",
code = 1,
kind = "function",
scope = "faction",
label = "Gérant de faction",
unique = true,
autoTreasury = true,
},
faction_comanager = {
id = "faction_comanager",
code = 2,
kind = "function",
scope = "faction",
label = "Co-gérant de faction",
unique = false,
autoTreasury = false,
},
regiment_manager = {
id = "regiment_manager",
code = 3,
kind = "function",
scope = "regiment",
label = "Gérant de régiment",
unique = true,
autoTreasury = true,
},
regiment_comanager = {
id = "regiment_comanager",
code = 4,
kind = "function",
scope = "regiment",
label = "Co-gérant de régiment",
unique = false,
autoTreasury = false,
},
faction_treasurer = {
id = "faction_treasurer",
code = 5,
kind = "habilitation",
scope = "faction",
label = "Trésorier de faction",
unique = false,
autoTreasury = true,
},
regiment_treasurer = {
id = "regiment_treasurer",
code = 6,
kind = "habilitation",
scope = "regiment",
label = "Trésorier de régiment",
unique = false,
autoTreasury = true,
},
}

OrgRoles.CodeToRole = {}
OrgRoles.RoleToCode = {}

for roleID, def in pairs(OrgRoles.Roles) do
OrgRoles.CodeToRole[def.code] = roleID
OrgRoles.RoleToCode[roleID] = def.code
end

function OrgRoles.GetDefinition(roleType)
if not isstring(roleType) then
return nil
end

return OrgRoles.Roles[roleType]
end

function OrgRoles.IsValidRole(roleType)
return OrgRoles.GetDefinition(roleType) ~= nil
end

function OrgRoles.IsFunction(roleType)
local def = OrgRoles.GetDefinition(roleType)

return def ~= nil and def.kind == "function"
end

function OrgRoles.IsHabilitation(roleType)
local def = OrgRoles.GetDefinition(roleType)

return def ~= nil and def.kind == "habilitation"
end

function OrgRoles.IsUniqueRole(roleType)
local def = OrgRoles.GetDefinition(roleType)

return def ~= nil and def.unique == true
end

function OrgRoles.GetFactionForScope(scopeType, scopeID)
if not isstring(scopeID) or scopeID == "" then
return nil
end

if scopeType == "faction" then
return ParadoxMRP.GetFaction(scopeID) and scopeID or nil
end

if scopeType == "regiment" then
local unit = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[scopeID]
local corps = unit and ParadoxMRP.JobCorps and ParadoxMRP.JobCorps[unit.corps]

return corps and corps.faction or nil
end

return nil
end

function OrgRoles.BuildUniqueSlot(roleType, scopeID)
if not OrgRoles.IsUniqueRole(roleType) or not isstring(scopeID) or scopeID == "" then
return nil
end

return roleType .. ":" .. scopeID
end

