-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/sh_computer.lua
ParadoxMRP.Computer = ParadoxMRP.Computer or {}

local Computer = ParadoxMRP.Computer

Computer.PRIVILEGE_MANAGE = "paradoxmrp.computer_manage"
Computer.INTERACT_RANGE = 220
Computer.INTERACT_RANGE_SQR = Computer.INTERACT_RANGE * Computer.INTERACT_RANGE
Computer.PLACE_RANGE_SQR = 400 * 400

if CAMI and CAMI.RegisterPrivilege then
CAMI.RegisterPrivilege({
Name = Computer.PRIVILEGE_MANAGE,
MinAccess = "admin",
Description = "Placer, supprimer et administrer les postes Common Computer",
})
end

Computer.Peripherals = {
desktop = {
id = "desktop",
label = "Poste fixe Common Computer",
model = "models/marnal/equipements/veeds/computer/computer.mdl",
kind = "terminal",
},
laptop = {
id = "laptop",
label = "Ordinateur portable tactique",
model = "models/marnal/equipements/veeds/laptop/laptop.mdl",
kind = "terminal",
},
printer2d = {
id = "printer2d",
label = "Imprimante 2D de bureau",
model = "models/marnal/equipements/veeds/printer2d/printer2d.mdl",
kind = "printer",
},
printer3d = {
id = "printer3d",
label = "Imprimante 3D matérielle",
model = "models/marnal/equipements/veeds/imprimante3d/imprimante3d.mdl",
kind = "printer",
},
projector = {
id = "projector",
label = "Vidéoprojecteur de briefing",
model = "models/marnal/equipements/veeds/projecteur/projecteur.mdl",
kind = "projector",
},
paper = {
id = "paper",
label = "Document imprimé",
model = "models/marnal/equipements/veeds/paper/paper.mdl",
kind = "document",
},
camera = {
id = "camera",
label = "Caméra de poste",
model = "models/marnal/equipements/veeds/camera/camera.mdl",
kind = "accessory",
},
deskphone = {
id = "deskphone",
label = "Téléphone de bureau",
model = "models/marnal/equipements/veeds/telbureau/telbureau.mdl",
kind = "accessory",
},
}

Computer.Hooks = {
PRINT_DOCUMENT = "ParadoxMRP:ComputerPrintDocument",
PROJECT_SLIDE = "ParadoxMRP:ComputerProjectSlide",
}

function Computer.PrintDocument(ply, terminalEnt, document)
return hook.Run(Computer.Hooks.PRINT_DOCUMENT, ply, terminalEnt, document)
end

function Computer.ProjectSlide(ply, terminalEnt, slide)
return hook.Run(Computer.Hooks.PROJECT_SLIDE, ply, terminalEnt, slide)
end

Computer.Net = {
OPEN = "ParadoxMRP:ComputerOpen",
REQUEST = "ParadoxMRP:ComputerRequest",
DATA = "ParadoxMRP:ComputerData",
ACTION = "ParadoxMRP:ComputerAction",
FEEDBACK = "ParadoxMRP:ComputerFeedback",
}

Computer.Request = {
BOOTSTRAP = 1,
DASHBOARD = 2,
MATRICULE = 3,
MAIL_LIST = 4,
ALERTS = 5,
REPORTS_LIST = 6,
LEAVES_LIST = 7,
EVALS_LIST = 8,
PROMOTIONS = 9,
ROSTER = 10,
DISCIPLINE = 11,
COMMAND = 12,
ADMIN = 13,
LOANS = 14,
TREASURY = 15,
ECONOMY = 16,
ARMORY = 17,
MAIL_SEARCH = 18,
APPOINTMENTS = 19,
}

Computer.Action = {
SEND_MAIL = 1,
MARK_MAIL_READ = 2,
DELETE_MAIL = 3,
CREATE_REPORT = 4,
UPDATE_REPORT_STATUS = 5,
SUBMIT_LEAVE = 6,
DECIDE_LEAVE = 7,
CREATE_EVAL = 8,
POST_BULLETIN = 9,
PROMOTE_PLAYER = 10,
ISSUE_WARNING = 11,
UNJAIL_PLAYER = 12,
OFFER_LOAN = 13,
DECIDE_LOAN = 14,
REPAY_LOAN = 15,
SUBMIT_BUDGET = 16,
REVIEW_BUDGET = 17,
CLAIM_SHARED_MAIL = 18,
RESPOND_APPOINTMENT = 19,
}

Computer.MailRecipientMode = {
CHARACTER_ID = 1,
REGIMENT = 2,
EMAIL = 3,
SHARED_BOX = 4,
}

Computer.AppointmentStatus = {
PENDING = 1,
ACCEPTED = 2,
DECLINED = 3,
COUNTERED = 4,
}

Computer.AppointmentStatusName = {
[1] = "pending",
[2] = "accepted",
[3] = "declined",
[4] = "countered",
}

Computer.AppointmentStatusLabel = {
[1] = "En attente",
[2] = "Accepté",
[3] = "Refusé",
[4] = "Nouvelle date proposée",
}

Computer.AppointmentResponse = {
ACCEPT = 1,
DECLINE = 2,
COUNTER = 3,
ACCEPT_COUNTER = 4,
}

Computer.RoleOrder = {
"soldier",
"trainer",
"chief",
"staff",
"provost",
"admin",
"borrower",
}

Computer.Roles = {
soldier = {id = "soldier", label = "Militaire"},
trainer = {id = "trainer", label = "Formateur"},
chief = {id = "chief", label = "Chef de régiment"},
staff = {id = "staff", label = "État-major"},
provost = {id = "provost", label = "Prévôtale"},
admin = {id = "admin", label = "Administration"},
borrower = {id = "borrower", label = "Emprunteur"},
}

Computer.Apps = {
{
id = "bivouac",
name = "Bivouac",
subtitle = "Espace personnel",
icon = "bivouac",
group = "personal",
roles = {soldier = true},
request = Computer.Request.DASHBOARD,
},
{
id = "matricule",
name = "Matricule",
subtitle = "Dossier individuel",
icon = "matricule",
group = "personal",
roles = {soldier = true},
desktop = true,
request = Computer.Request.MATRICULE,
},
{
id = "estafette",
name = "Estafette",
subtitle = "Courrier",
icon = "estafette",
group = "personal",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.MAIL_LIST,
},
{
id = "cadence",
name = "Cadence",
subtitle = "Agenda & RDV",
icon = "cadence",
group = "personal",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.APPOINTMENTS,
},
{
id = "vigie",
name = "Vigie",
subtitle = "Notifications",
icon = "vigie",
group = "personal",
roles = {soldier = true},
desktop = true,
request = Computer.Request.ALERTS,
},
{
id = "plume",
name = "Plume",
subtitle = "Rapports",
icon = "plume",
group = "personal",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.REPORTS_LIST,
},
{
id = "releve",
name = "Relève",
subtitle = "Permissions",
icon = "releve",
group = "personal",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.LEAVES_LIST,
},
{
id = "boussole",
name = "Boussole",
subtitle = "Évaluations",
icon = "boussole",
group = "command",
roles = {chief = true, staff = true, admin = true},
roleDesktop = true,
request = Computer.Request.EVALS_LIST,
},
{
id = "chevrons",
name = "Chevrons",
subtitle = "Promotions MRBS",
icon = "chevrons",
group = "command",
roles = {chief = true, staff = true, admin = true},
roleDesktop = true,
request = Computer.Request.PROMOTIONS,
},
{
id = "ralliement",
name = "Ralliement",
subtitle = "Effectifs",
icon = "ralliement",
group = "command",
roles = {soldier = true},
request = Computer.Request.ROSTER,
},
{
id = "balance",
name = "Balance",
subtitle = "Discipline",
icon = "balance",
group = "command",
roles = {provost = true, chief = true, staff = true, admin = true},
roleDesktop = true,
request = Computer.Request.DISCIPLINE,
},
{
id = "bastion",
name = "Bastion",
subtitle = "Commandement",
icon = "bastion",
group = "command",
roles = {chief = true, staff = true, admin = true},
roleDesktop = true,
request = Computer.Request.COMMAND,
},
{
id = "sesame",
name = "Sésame",
subtitle = "Administration",
icon = "sesame",
group = "command",
roles = {admin = true},
roleDesktop = true,
request = Computer.Request.ADMIN,
},
{
id = "mercure",
name = "Mercure",
subtitle = "Cours économiques",
icon = "mercure",
group = "economy",
roles = {soldier = true},
desktop = true,
pinned = true,
request = Computer.Request.ECONOMY,
},
{
id = "tresor",
name = "Trésor",
subtitle = "Finances",
icon = "tresor",
group = "economy",
roles = {soldier = true},
request = Computer.Request.TREASURY,
},
{
id = "relais",
name = "Relais",
subtitle = "Prêts et aides",
icon = "relais",
group = "economy",
roles = {chief = true, staff = true, borrower = true, admin = true},
roleDesktop = true,
request = Computer.Request.LOANS,
},
{
id = "soute",
name = "Soute",
subtitle = "Stocks et livraisons",
icon = "soute",
group = "economy",
roles = {soldier = true},
request = Computer.Request.ARMORY,
},
}

Computer.AppByID = {}
Computer.AppByRequest = {}

for _, app in ipairs(Computer.Apps) do
Computer.AppByID[app.id] = app

if app.request then
Computer.AppByRequest[app.request] = app.id
end
end

Computer.AppByRequest[Computer.Request.MAIL_SEARCH] = "estafette"

Computer.ReportCategories = {
"Compte rendu",
"Demande",
"Incident",
"Discipline",
"Renseignement",
"Logistique",
}

Computer.ReportStatusLabels = {
draft = "Brouillon",
sent = "Transmis",
read = "Lu",
processed = "Traité",
archived = "Archivé",
}

Computer.ReportValidStatuses = {
draft = true,
sent = true,
read = true,
processed = true,
archived = true,
}

Computer.ReportStatusCode = {
draft = 1,
sent = 2,
read = 3,
processed = 4,
archived = 5,
}

Computer.ReportStatusByCode = {
[1] = "draft",
[2] = "sent",
[3] = "read",
[4] = "processed",
[5] = "archived",
}

Computer.LeaveKindCode = {
permission = 1,
absence = 2,
medical = 3,
mission = 4,
}

Computer.LeaveKindByCode = {
[1] = "permission",
[2] = "absence",
[3] = "medical",
[4] = "mission",
}

Computer.LeaveKindLabels = {
permission = "Permission / Repos",
absence = "Absence / Indisponibilité",
medical = "Arrêt médical",
mission = "Mission extérieure / Stage",
}

Computer.LeaveKindLegacyMap = {
permission = "permission",
repos = "permission",
["permission / repos"] = "permission",
absence = "absence",
["absence justifiée"] = "absence",
["indisponibilité"] = "absence",
["absence / indisponibilité"] = "absence",
medical = "medical",
["congé médical"] = "medical",
["arrêt médical"] = "medical",
mission = "mission",
stage = "mission",
["mission extérieure"] = "mission",
["mission détachée"] = "mission",
["mission extérieure / stage"] = "mission",
}

Computer.LeaveKinds = {
{value = "permission", label = Computer.LeaveKindLabels.permission},
{value = "absence", label = Computer.LeaveKindLabels.absence},
{value = "medical", label = Computer.LeaveKindLabels.medical},
{value = "mission", label = Computer.LeaveKindLabels.mission},
}

Computer.LeaveStatusLabels = {
pending = "En attente",
approved = "Approuvée",
rejected = "Refusée",
}

Computer.UrgencyLabels = {
normal = "Normal",
important = "Important",
urgent = "Urgent",
}

Computer.ValidUrgencies = {
normal = true,
important = true,
urgent = true,
}

Computer.UrgencyCode = {
normal = 1,
important = 2,
urgent = 3,
}

Computer.UrgencyByCode = {
[1] = "normal",
[2] = "important",
[3] = "urgent",
}

Computer.DisciplineMeasures = {
"Avertissement",
"Blâme",
"Blocage d'avancement d'échelon",
"Rétrogradation",
"Autre mesure",
}

function Computer.CanAccessApp(roles, appID)
local app = Computer.AppByID[appID]

if not app or not istable(roles) then
return false
end

for roleKey in pairs(app.roles) do
if roles[roleKey] == true then
return true
end
end

return false
end

function Computer.CanManage(ply)
if not IsValid(ply) or not ply:IsPlayer() then
return false
end

local access = ParadoxMRP.Access

if not access then
return false
end

return access.HasPrivilege(ply, Computer.PRIVILEGE_MANAGE)
or access.HasPrivilege(ply, "paradoxmrp.logistics_admin")
end

function Computer.FormatMatricule(factionID, charID)
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)
local prefix = faction and faction.flagKey and string.upper(faction.flagKey) or "OP"
local numericID = math.max(0, math.floor(tonumber(charID) or 0))

return string.format("%s-%04d", prefix, numericID)
end

local UTF8_MAX_TRAILING_BYTES = 3

function Computer.CleanText(value, maxLen, allowNewlines)
if not isstring(value) then
return ""
end

local text = value:gsub("\r\n", "\n"):gsub("\r", "\n")

if allowNewlines then
text = text:gsub("[%z\1-\8\11-\31\127]", "")
else
text = text:gsub("[%c]", " ")
end

text = string.Trim(text)

if isnumber(maxLen) and maxLen > 0 and #text > maxLen then
text = string.sub(text, 1, maxLen)


for _ = 1, UTF8_MAX_TRAILING_BYTES do
if utf8.len(text) then break end

text = string.sub(text, 1, -2)
end
end

return text
end

function Computer.FormatDate(timestamp, withTime)
local ts = math.floor(tonumber(timestamp) or 0)

if ts <= 0 then
return "—"
end

if withTime then
return os.date("%d/%m/%Y %H:%M", ts)
end

return os.date("%d/%m/%Y", ts)
end

function Computer.NormalizeLeaveKind(kind)
if not isstring(kind) then
return "permission"
end

local key = string.lower(string.Trim(kind))

return Computer.LeaveKindLegacyMap[key] or "permission"
end

function Computer.GetLeaveKindLabel(kind)
if not isstring(kind) or kind == "" then
return Computer.LeaveKindLabels.permission
end

local key = string.lower(string.Trim(kind))
local canonical = Computer.LeaveKindLegacyMap[key]

if canonical and Computer.LeaveKindLabels[canonical] then
return Computer.LeaveKindLabels[canonical]
end

return kind
end

Computer.FormatMoney = ParadoxMRP.FormatMoney

Computer.EmailDomains = {
france = "armee.fr",
russie = "armee.ru",
}

local EMAIL_TRANSLIT = {
["À"] = "a", ["Á"] = "a", ["Â"] = "a", ["Ã"] = "a", ["Ä"] = "a", ["Å"] = "a",
["à"] = "a", ["á"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["å"] = "a",
["Æ"] = "ae", ["æ"] = "ae",
["Ç"] = "c", ["ç"] = "c",
["È"] = "e", ["É"] = "e", ["Ê"] = "e", ["Ë"] = "e",
["è"] = "e", ["é"] = "e", ["ê"] = "e", ["ë"] = "e",
["Ì"] = "i", ["Í"] = "i", ["Î"] = "i", ["Ï"] = "i",
["ì"] = "i", ["í"] = "i", ["î"] = "i", ["ï"] = "i",
["Ñ"] = "n", ["ñ"] = "n",
["Ò"] = "o", ["Ó"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ö"] = "o", ["Ø"] = "o",
["ò"] = "o", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o", ["ø"] = "o",
["Œ"] = "oe", ["œ"] = "oe",
["Ù"] = "u", ["Ú"] = "u", ["Û"] = "u", ["Ü"] = "u",
["ù"] = "u", ["ú"] = "u", ["û"] = "u", ["ü"] = "u",
["Ý"] = "y", ["Ÿ"] = "y", ["ý"] = "y", ["ÿ"] = "y",
["ß"] = "ss",
["’"] = "", ["‘"] = "", ["–"] = "-", ["—"] = "-",
["А"] = "a", ["а"] = "a", ["Б"] = "b", ["б"] = "b", ["В"] = "v", ["в"] = "v",
["Г"] = "g", ["г"] = "g", ["Д"] = "d", ["д"] = "d", ["Е"] = "e", ["е"] = "e",
["Ё"] = "e", ["ё"] = "e", ["Ж"] = "zh", ["ж"] = "zh", ["З"] = "z", ["з"] = "z",
["И"] = "i", ["и"] = "i", ["Й"] = "y", ["й"] = "y", ["К"] = "k", ["к"] = "k",
["Л"] = "l", ["л"] = "l", ["М"] = "m", ["м"] = "m", ["Н"] = "n", ["н"] = "n",
["О"] = "o", ["о"] = "o", ["П"] = "p", ["п"] = "p", ["Р"] = "r", ["р"] = "r",
["С"] = "s", ["с"] = "s", ["Т"] = "t", ["т"] = "t", ["У"] = "u", ["у"] = "u",
["Ф"] = "f", ["ф"] = "f", ["Х"] = "kh", ["х"] = "kh", ["Ц"] = "ts", ["ц"] = "ts",
["Ч"] = "ch", ["ч"] = "ch", ["Ш"] = "sh", ["ш"] = "sh", ["Щ"] = "shch", ["щ"] = "shch",
["Ъ"] = "", ["ъ"] = "", ["Ы"] = "y", ["ы"] = "y", ["Ь"] = "", ["ь"] = "",
["Э"] = "e", ["э"] = "e", ["Ю"] = "yu", ["ю"] = "yu", ["Я"] = "ya", ["я"] = "ya",
}

function Computer.GetFactionEmailDomain(factionID)
if isstring(factionID) and Computer.EmailDomains[factionID] then
return Computer.EmailDomains[factionID]
end

local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)

if faction and isstring(faction.flagKey) and faction.flagKey ~= "" then
return "armee." .. string.lower(faction.flagKey)
end

return "armee.mil"
end

local function translitChar(ch)
return EMAIL_TRANSLIT[ch] or "-"
end

function Computer.NormalizeEmailPart(value, maxLen)
if not isstring(value) then
return ""
end

local text = string.Trim(value)

if text == "" then
return ""
end

text = text:gsub("[\194-\244][\128-\191]*", translitChar)
text = string.lower(text)
text = text:gsub("'", "")
text = text:gsub("[^a-z0-9]+", "-")
text = text:gsub("%-+", "-")
text = text:gsub("^%-+", ""):gsub("%-+$", "")

local limit = isnumber(maxLen) and maxLen > 0 and maxLen or 48

if #text > limit then
text = string.sub(text, 1, limit):gsub("%-+$", "")
end

return text
end

function Computer.SplitCharacterName(fullName, firstName, lastName)
local cleanFirst = isstring(firstName) and string.Trim(firstName) or ""
local cleanLast = isstring(lastName) and string.Trim(lastName) or ""

if cleanFirst ~= "" and cleanLast ~= "" then
return cleanFirst, cleanLast
end

local raw = isstring(fullName) and string.Trim(fullName) or ""

if raw == "" then
return cleanFirst, cleanLast
end

local parts = {}

for token in string.gmatch(raw, "%S+") do
parts[#parts + 1] = token
end

if #parts == 1 then
return "", parts[1]
end

return parts[1], table.concat(parts, " ", 2)
end

function Computer.BuildEmailBase(firstName, lastName, fullName)
local first, last = Computer.SplitCharacterName(fullName, firstName, lastName)
local normLast = Computer.NormalizeEmailPart(last, 44)
local normFirst = Computer.NormalizeEmailPart(first, 44)

if normLast ~= "" and normFirst ~= "" then
return normLast .. "." .. normFirst
end

if normLast ~= "" then
return normLast
end

return normFirst
end

function Computer.ParseScheduleTimestamp(dateText)
if not isstring(dateText) then
return 0
end

local clean = string.Trim(dateText)

if clean == "" then
return 0
end

local d, m, y, hr, mn = clean:match("^(%d%d?)[/%-](%d%d?)[/%-](%d%d%d%d)%s+(%d%d?)[:hH](%d%d)$")

if not d then
d, m, y = clean:match("^(%d%d?)[/%-](%d%d?)[/%-](%d%d%d%d)$")
hr, mn = "12", "00"
end

if not d then
y, m, d, hr, mn = clean:match("^(%d%d%d%d)%-(%d%d?)%-(%d%d?)%s+(%d%d?)[:hH](%d%d)$")
end

if not d then
y, m, d = clean:match("^(%d%d%d%d)%-(%d%d?)%-(%d%d?)$")
hr, mn = "12", "00"
end

local day = tonumber(d)
local month = tonumber(m)
local year = tonumber(y)
local hour = tonumber(hr)
local minute = tonumber(mn)

if not day or not month or not year or not hour or not minute then
return 0
end

if year < 2020 or year > 2099 or month < 1 or month > 12 or day < 1 or day > 31
or hour < 0 or hour > 23 or minute < 0 or minute > 59 then
return 0
end

return tonumber(os.time({
year = year,
month = month,
day = day,
hour = hour,
min = minute,
sec = 0,
})) or 0
end

Computer.TrainerMailboxSpecs = {
france = {
{
localPart = "formateurs",
label = "Formateurs (Général)",
trainingLabel = "Formation générale",
certs = nil,
},
{
localPart = "formateur.tp",
label = "Formateur Tireur de Précision (FR-F2)",
trainingLabel = "Tireur de Précision (FR-F2)",
certs = {"fr_precision_frf2"},
},
{
localPart = "formateur.teld",
label = "Formateur Tireur d'Élite (TELD)",
trainingLabel = "Tireur d'Élite Longue Distance (TELD)",
certs = {"fr_precision_teld"},
},
{
localPart = "formateur.para",
label = "Formateur Parachutiste",
trainingLabel = "Brevet Parachutiste",
certs = {"fr_para_bmp", "fr_para_chuteur", "fr_para_moniteur"},
},
{
localPart = "formateur.montagne",
label = "Formateur Montagne",
trainingLabel = "Brevet Montagne",
certs = {
"fr_montagne_bam_bsm",
"fr_montagne_basm",
"fr_montagne_cehm",
"fr_montagne_qualification",
"fr_montagne_perfectionnement",
"fr_montagne_expertise",
"fr_montagne_instructeur_bstat",
},
},
{
localPart = "formateur.cnec",
label = "Formateur Commando (CNEC)",
trainingLabel = "Techniques Commando (CNEC)",
certs = {"fr_cnec_specialise", "fr_cnec_moniteur", "fr_cnec_instructeur"},
},
{
localPart = "formateur.sante",
label = "Formateur Sauvetage au Combat (SC1-SC3)",
trainingLabel = "Sauvetage au Combat (SC1-SC3)",
certs = {"fr_sante_sc1", "fr_sante_sc2", "fr_sante_sc3"},
},
{
localPart = "formateur.alat",
label = "Formateur Pilote ALAT",
trainingLabel = "Pilote Hélicoptère ALAT",
certs = {"fr_alat_pilote", "fr_alat_moniteur"},
},
{
localPart = "formateur.istc",
label = "Formateur Tir ISTC (FAMAS)",
trainingLabel = "Tir de Combat ISTC (FAMAS)",
certs = {"fr_istc_moniteur_famas", "fr_istc_instructeur_famas"},
},
{
localPart = "formateur.caesar",
label = "Formateur Artillerie CAESAR",
trainingLabel = "Artillerie CAESAR",
certs = {"fr_caesar_instructeur"},
},
{
localPart = "formateur.reaper",
label = "Formateur Drone Reaper",
trainingLabel = "Drone Reaper",
certs = {"fr_reaper_pilote", "fr_reaper_capteur"},
},
{
localPart = "formateur.professionnel",
label = "Formateur Brevets Professionnels (BMPE/BMP)",
trainingLabel = "Brevets Professionnels (BMPE / BMP1 / BMP2)",
certs = {"fr_professionnel_bmpe", "fr_professionnel_bmp1", "fr_professionnel_bmp2"},
},
},
russie = {
{
localPart = "formateurs",
label = "Formateurs (Général)",
trainingLabel = "Formation générale",
certs = nil,
},
{
localPart = "formateur.specialiste3",
label = "Formateur Spécialiste 3e classe",
trainingLabel = "Spécialiste de 3e classe",
certs = {"ru_specialiste_3"},
},
{
localPart = "formateur.specialiste2",
label = "Formateur Spécialiste 2e classe",
trainingLabel = "Spécialiste de 2e classe",
certs = {"ru_specialiste_2"},
},
{
localPart = "formateur.specialiste1",
label = "Formateur Spécialiste 1re classe",
trainingLabel = "Spécialiste de 1re classe",
certs = {"ru_specialiste_1"},
},
{
localPart = "formateur.maitre",
label = "Formateur Maître",
trainingLabel = "Qualification Maître",
certs = {"ru_specialiste_maitre"},
},
{
localPart = "formateur.tp",
label = "Formateur Tireur de Précision",
trainingLabel = "Tireur de Précision",
certs = nil,
},
{
localPart = "formateur.para",
label = "Formateur Parachutiste",
trainingLabel = "Formation Parachutiste",
certs = nil,
},
{
localPart = "formateur.pilote",
label = "Formateur Pilote Hélicoptère",
trainingLabel = "Pilote Hélicoptère",
certs = nil,
},
{
localPart = "formateur.montagne",
label = "Formateur Montagne",
trainingLabel = "Formation Montagne",
certs = nil,
},
{
localPart = "formateur.sante",
label = "Formateur Santé / Médecin",
trainingLabel = "Formation Médicale de Combat",
certs = nil,
},
{
localPart = "formateur.blindes",
label = "Formateur Blindés / Chars",
trainingLabel = "Équipage Blindés & Chars",
certs = nil,
},
},
}

local function extractRegimentSlug(regID, flagKey)
local raw = string.lower(tostring(regID or ""))

if isstring(flagKey) and flagKey ~= "" then
local prefix = string.lower(flagKey) .. "_"

if string.sub(raw, 1, #prefix) == prefix then
raw = string.sub(raw, #prefix + 1)
end
end

return Computer.NormalizeEmailPart(raw, 40)
end

local function registerSharedMailbox(byFaction, byKey, entry)
if not entry or not isstring(entry.email) or entry.email == "" then
return
end

local key = string.lower(entry.email)

if byKey[key] then
return
end

entry.key = key
entry.email = key
byKey[key] = entry
byFaction[entry.faction] = byFaction[entry.faction] or {}
local list = byFaction[entry.faction]
list[#list + 1] = entry
end

function Computer.RebuildSharedMailboxes()
local byFaction = {}
local byKey = {}

for factionID, faction in SortedPairs(ParadoxMRP.Factions or {}) do
local domain = Computer.GetFactionEmailDomain(factionID)
local trainers = Computer.TrainerMailboxSpecs[factionID] or {}

for _, spec in ipairs(trainers) do
registerSharedMailbox(byFaction, byKey, {
email = spec.localPart .. "@" .. domain,
faction = factionID,
kind = "trainer",
regimentID = "",
label = spec.label,
displayMeta = "Boîte commune Formateurs - " .. spec.trainingLabel,
trainingLabel = spec.trainingLabel,
certs = spec.certs,
})
end

registerSharedMailbox(byFaction, byKey, {
email = "etat.major@" .. domain,
faction = factionID,
kind = "staff",
regimentID = "",
label = "État-Major Général (" .. (faction.country or factionID) .. ")",
displayMeta = "État-Major Général - " .. (faction.country or factionID),
trainingLabel = "",
certs = nil,
})

for regID, unit in SortedPairs(ParadoxMRP.JobRegiments or {}) do
local corps = ParadoxMRP.JobCorps and ParadoxMRP.JobCorps[unit.corps]

if corps and corps.faction == factionID then
local slug = extractRegimentSlug(regID, faction.flagKey)
local shortName = unit.short or regID

if slug ~= "" then
registerSharedMailbox(byFaction, byKey, {
email = slug .. "@" .. domain,
faction = factionID,
kind = "regiment",
regimentID = regID,
label = "Régiment " .. shortName,
displayMeta = "Chef de régiment - " .. shortName,
trainingLabel = "",
certs = nil,
})
registerSharedMailbox(byFaction, byKey, {
email = "etat.major." .. slug .. "@" .. domain,
faction = factionID,
kind = "staff",
regimentID = regID,
label = "État-Major " .. shortName,
displayMeta = "État-Major - " .. shortName,
trainingLabel = "",
certs = nil,
})
end
end
end
end

Computer.SharedMailboxesByFaction = byFaction
Computer.SharedMailboxByKey = byKey
Computer.SharedMailboxes = byKey
end

function Computer.GetSharedMailboxes(factionID)
if not Computer.SharedMailboxesByFaction then
Computer.RebuildSharedMailboxes()
end

if not isstring(factionID) or factionID == "" then
return {}
end

return Computer.SharedMailboxesByFaction[factionID] or {}
end

function Computer.GetSharedMailbox(keyOrEmail)
if not Computer.SharedMailboxByKey then
Computer.RebuildSharedMailboxes()
end

if not isstring(keyOrEmail) or keyOrEmail == "" then
return nil
end

return Computer.SharedMailboxByKey[string.lower(string.Trim(keyOrEmail))]
end

Computer.RebuildSharedMailboxes()

