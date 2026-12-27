-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/sh_computer_org.lua


local Computer = ParadoxMRP.Computer

Computer.Org = Computer.Org or {}
local Org = Computer.Org

Org.PRIVILEGE = "paradoxmrp.cc.org_admin"

if CAMI and CAMI.RegisterPrivilege then
CAMI.RegisterPrivilege({
Name = Org.PRIVILEGE,
MinAccess = "superadmin",
Description = "Modifier l'organigramme du Common Computer (zones, postes, formateurs)",
})
end

Org.MAX_ZONES = 40
Org.MAX_MEMBERS = 400
Org.NAME_LEN = 48
Org.FUNCTION_LEN = 64
Org.REFRESH_SECONDS = 30

Org.Kind = {staff = 1, zone = 2, trainers = 3}
Org.KindByCode = {"staff", "zone", "trainers"}
Org.KindLabel = {
staff = "État-major",
zone = "Zone / régiment",
trainers = "Formateurs",
}

Org.Op = {
ZONE_CREATE = 1,
ZONE_UPDATE = 2,
ZONE_MOVE = 3,
ZONE_DELETE = 4,
MEMBER_ADD = 5,
MEMBER_EDIT = 6,
MEMBER_MOVE = 7,
MEMBER_REMOVE = 8,
}


Computer.Request.ORGCHART = 20
Computer.Action.ORG_EDIT = 20

if not Computer.AppByID.organigramme then
local app = {
id = "organigramme",
name = "Organigramme",
subtitle = "Chaîne de commandement",
icon = "organigramme",
group = "command",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.ORGCHART,
}

Computer.Apps[#Computer.Apps + 1] = app
Computer.AppByID.organigramme = app
end

Computer.AppByRequest[Computer.Request.ORGCHART] = "organigramme"

function Org.CanEdit(ply)
local access = ParadoxMRP.Access

return IsValid(ply) and ply:IsPlayer() and access ~= nil and access.HasPrivilege(ply, Org.PRIVILEGE) == true
end


function Org.GetBrevets(factionID)
local list = {}

for _, spec in ipairs(Computer.TrainerMailboxSpecs[factionID] or {}) do
local key = string.gsub(spec.localPart, "^formateur%.", "")

if spec.localPart ~= "formateurs" and key ~= "" then
list[#list + 1] = {key = key, label = spec.trainingLabel, title = spec.label}
end
end

return list
end

function Org.GetBrevet(factionID, key)
if not isstring(key) or key == "" then
return nil
end

for _, brevet in ipairs(Org.GetBrevets(factionID)) do
if brevet.key == key then
return brevet
end
end

return nil
end

function Org.GetRegiments(factionID)
local list = {}

for id, unit in SortedPairs(ParadoxMRP.JobRegiments or {}) do
local corps = ParadoxMRP.JobCorps and ParadoxMRP.JobCorps[unit.corps]

if corps and corps.faction == factionID then
list[#list + 1] = {id = id, short = unit.short or id, name = unit.name or id}
end
end

return list
end

function Org.IsFactionRegiment(factionID, regID)
local unit = isstring(regID) and ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[regID]
local corps = unit and ParadoxMRP.JobCorps and ParadoxMRP.JobCorps[unit.corps]

return corps ~= nil and corps.faction == factionID
end

