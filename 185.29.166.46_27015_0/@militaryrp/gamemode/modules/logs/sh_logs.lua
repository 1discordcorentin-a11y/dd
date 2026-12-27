-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logs/sh_logs.lua

ParadoxMRP.Logs = ParadoxMRP.Logs or {}

local Logs = ParadoxMRP.Logs

Logs.PRIVILEGE = "paradox:logs"


Logs.Domain = {
ALL = 0,
COMBAT = 1,
CONNECTIONS = 2,
ECONOMY = 3,
JOBS = 4,
ADMIN = 5,
PROPS = 6,
}

Logs.DomainLabels = {
[0] = "Tous",
[1] = "Combat",
[2] = "Connexions",
[3] = "Économie",
[4] = "Métiers",
[5] = "Admin",
[6] = "Props",
}


local MRP_EVENTS = {
{id = "mrp.anticheat.aim", category = "Anti-Cheat", name = "Visée", sentence = "{P} — {S}"},
{id = "mrp.anticheat.evasion", category = "Anti-Cheat", name = "Évasion de ban", sentence = "{P} — {S}"},
{id = "mrp.anticheat.install", category = "Anti-Cheat", name = "Empreinte", sentence = "{P} — {S}"},
{
id = "mrp.detention.cuffed_disconnect",
category = "Détention",
name = "Déconnexion menotté",
sentence = "{P} — {S}",
},
{
id = "mrp.detention.cuffed_restore",
category = "Détention",
name = "Restauration menottes",
sentence = "{P} — {S}",
},
{
id = "mrp.medical.critical_disconnect",
category = "Médical",
name = "Déconnexion critique",
sentence = "{P} — {S}",
},
{
id = "mrp.medical.critical_restore",
category = "Médical",
name = "Restauration critique",
sentence = "{P} — {S}",
},
{id = "mrp.medical.suicide", category = "Médical", name = "Suicide", sentence = "{P} — {S}"},
{id = "mrp.karma.recommend", category = "Karma", name = "Recommandation", sentence = "{P} → {P} — {S}"},
{id = "mrp.karma.audit_approve", category = "Karma", name = "Audit approuvé", sentence = "{P} → {P} — {S}"},
{id = "mrp.karma.audit_reject", category = "Karma", name = "Audit rejeté", sentence = "{P} → {P} — {S}"},
{id = "mrp.ticket.event", category = "Tickets", name = "Action ticket", sentence = "{P} — {S}"},
{id = "mrp.ticket.targeted", category = "Tickets", name = "Ticket (cible)", sentence = "{P} → {P} — {S}"},
{id = "mrp.ticket.system", category = "Tickets", name = "Ticket système", sentence = "{S}"},
{id = "mrp.general", category = "MilitaryRP", name = "Événement", sentence = "{S}"},
{id = "mrp.general.player", category = "MilitaryRP", name = "Événement joueur", sentence = "{P} — {S}"},
}

if Paradox.Logs then
Paradox.Logs.RetentionDays = 14

if isfunction(Paradox.Logs.Register) then
for i = 1, #MRP_EVENTS do
local def = MRP_EVENTS[i]
Paradox.Logs.Register(def.id, {
category = def.category,
name = def.name,
sentence = def.sentence,
})
end
end
end

