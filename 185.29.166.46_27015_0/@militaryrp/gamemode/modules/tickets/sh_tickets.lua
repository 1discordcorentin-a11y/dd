-- oink.industries
-- lua source: @militaryrp/gamemode/modules/tickets/sh_tickets.lua

ParadoxMRP.Tickets = ParadoxMRP.Tickets or {}

local Tickets = ParadoxMRP.Tickets

Tickets.NET_TICKET = "ParadoxMRP:TicketNet"
Tickets.NET_SUPERVISION = "ParadoxMRP:SupervisionNet"

Tickets.PRIV_STAFF = "paradoxmrp.tickets_staff"
Tickets.PRIV_SUPERVISION = "paradoxmrp.supervision_view"
Tickets.PRIV_KARMA_SUPERADMIN = "paradoxmrp.karma_superadmin"

Tickets.MAX_DESC_LEN = 400
Tickets.MAX_REASON_LEN = 160
Tickets.FAQ_HELPED_COOLDOWN = 60

Tickets.Categories = {
[1] = {
id = 1,
name = "Règle & Combat",
priority = 1,
sla = 60,
faq = {
{
q = "Tir allié / Teamkill ?",
a = "L'anti-teamkill renvoie automatiquement les dégâts à l'auteur. "
.. "Si un abus volontaire persiste, ouvrez un ticket avec l'heure et le nom.",
},
{
q = "Règles de zone de capture ?",
a = "Les prises de zone se jouent uniquement en combat actif sans spawnkill "
.. "ni campement dans la base principale ennemie.",
},
},
},
[2] = {
id = 2,
name = "Bug / Coincé",
priority = 1,
sla = 60,
faq = {
{
q = "Bloqué dans le décor ou un véhicule ?",
a = "Essayez d'abord de vous accroupir, sortir du siège ou utiliser la touche "
.. "d'interaction. Si vous restez coincé, ouvrez un ticket P1.",
},
{
q = "Interface ou inventaire figé ?",
a = "Appuyez sur Échap ou tapez retry dans la console uniquement hors combat "
.. "si le problème persiste.",
},
},
},
[3] = {
id = 3,
name = "Signalement HRP",
priority = 2,
sla = 180,
faq = {
{
q = "Préparer un signalement efficace",
a = "Indiquez le nom RP ou Steam du joueur, l'heure exacte et les faits précis. "
.. "Le staff accède directement aux logs ±2 min.",
},
{
q = "Insultes ou HRP vocal ?",
a = "Évitez d'escalader en vocal ; ouvrez un ticket en précisant le lieu "
.. "et les témoins présents.",
},
},
},
[4] = {
id = 4,
name = "Whitelist / Métier",
priority = 3,
sla = 600,
faq = {
{
q = "Accéder à un régiment ou grade ?",
a = "Les whitelists et formations se gèrent via !wh / !mrbs par vos officiers "
.. "de régiment. Consultez un officier avant d'appeler un staff.",
},
{
q = "Changer de métier ou de tenue ?",
a = "Utilisez F4 pour changer de métier éligible et l'armoire !tenue / "
.. "l'armurerie dans votre base.",
},
},
},
[5] = {
id = 5,
name = "Question / RP",
priority = 3,
sla = 600,
faq = {
{
q = "Commandes utiles en jeu",
a = "/ooc ou // (HRP), .// (LOOC), /radio (radio faction), !tenue, !warns, "
.. "!wh, !mrbs, !minimap.",
},
{
q = "Besoin d'aide pour débuter ?",
a = "Rejoignez votre régiment au spawn et demandez un briefing à un "
.. "sous-officier ou officier de votre camp.",
},
},
},
}

Tickets.Priorities = {
[1] = {label = "P1", name = "Urgent", sla = 60},
[2] = {label = "P2", name = "Standard", sla = 180},
[3] = {label = "P3", name = "Info", sla = 600},
}

Tickets.STATUS_OPEN = 1
Tickets.STATUS_CLAIMED = 2
Tickets.STATUS_RESOLVED = 3
Tickets.STATUS_CANCELLED = 4
Tickets.STATUS_DUPLICATE = 5

Tickets.StatusLabels = {
[1] = "En attente",
[2] = "Pris en charge",
[3] = "Résolu",
[4] = "Annulé",
[5] = "Doublon",
}

Tickets.OPINION_USEFUL = 1
Tickets.OPINION_NEUTRAL = 2
Tickets.OPINION_UNSATISFIED = 3

Tickets.TAG_NONE = 0
Tickets.TAG_SPEED = 1
Tickets.TAG_CLARITY = 2
Tickets.TAG_LISTEN = 3

Tickets.Tags = {
[1] = "Rapidité",
[2] = "Clarté",
[3] = "Écoute",
}

Tickets.PERIOD_DAY = 1
Tickets.PERIOD_WEEK = 2
Tickets.PERIOD_MONTH = 3
Tickets.PERIOD_TOTAL = 4

Tickets.PeriodLabels = {
[1] = "Jour",
[2] = "Semaine",
[3] = "Mois",
[4] = "Total",
}


Tickets.ACT_CREATE = 1
Tickets.ACT_FAQ_HELPED = 2
Tickets.ACT_CANCEL_OWN = 3
Tickets.ACT_SUBMIT_RATING = 4
Tickets.ACT_STAFF_SYNC_REQ = 5
Tickets.ACT_STAFF_CLAIM = 6
Tickets.ACT_STAFF_UNCLAIM = 7
Tickets.ACT_STAFF_CLOSE = 8
Tickets.ACT_STAFF_QUICK = 9
Tickets.ACT_STAFF_LOGS_CTX = 10


Tickets.NET_OWN_STATE = 1
Tickets.NET_STAFF_SYNC = 2
Tickets.NET_PROMPT_RATING = 3
Tickets.NET_RATING_ACK = 4
Tickets.NET_STAFF_LOGS_CTX = 5
Tickets.NET_FEEDBACK = 6


Tickets.QUICK_GOTO = 1
Tickets.QUICK_BRING = 2
Tickets.QUICK_SPECTATE = 3
Tickets.QUICK_RETURN = 4


Tickets.SUP_QUERY_OVERVIEW = 1
Tickets.SUP_QUERY_STAFF = 2
Tickets.SUP_OVERVIEW_DATA = 1
Tickets.SUP_STAFF_DATA = 2

function Tickets.GetCategory(id)
return isnumber(id) and Tickets.Categories[id] or nil
end

function Tickets.GetPriority(id)
return isnumber(id) and Tickets.Priorities[id] or nil
end

function Tickets.IsStaff(ply)
if not IsValid(ply) or not ply:IsPlayer() then
return false
end

local access = ParadoxMRP and ParadoxMRP.Access

if access and isfunction(access.HasPrivilege) then
return access.HasPrivilege(ply, Tickets.PRIV_STAFF) == true
end

return false
end

function Tickets.CanSupervise(ply)
if not IsValid(ply) or not ply:IsPlayer() then
return false
end

local access = ParadoxMRP and ParadoxMRP.Access

if access and isfunction(access.HasPrivilege) then
return access.HasPrivilege(ply, Tickets.PRIV_SUPERVISION) == true
or access.HasPrivilege(ply, Tickets.PRIV_KARMA_SUPERADMIN) == true
end

return false
end

