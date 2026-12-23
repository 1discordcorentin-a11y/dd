-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/63b-kristaux-staff.lua
















KAVEN.KristauxStaff = KAVEN.KristauxStaff or {}
local KS = KAVEN.KristauxStaff
local N = KAVEN.Net
local T = KAVEN.Temps

local function grille() return KAVEN.VIP and KAVEN.VIP.Kristaux or {} end

KS.Noms = { modotest = "Modo test", moderateur = "Modérateur", modoplus = "Modérateur+", admin = "Admin", sadmin = "Super-Admin" }


function KS.ParHeure(grade) return (grille().Staff or {})[grade or ""] end

function KS.ParSemaine(grade) return (grille().StaffSemaine or {})[grade or ""] end

function KS.LotMinutes() return grille().LotMinutes or 60 end



local function joursCivils(y, m, d)
	y = (m <= 2) and (y - 1) or y
	local ere = math.floor(y / 400)
	local yoe = y - ere * 400
	local doy = math.floor((153 * ((m + 9) % 12) + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return ere * 146097 + doe - 719468
end



function KS.Semaine(ts)
	ts = ts or os.time()
	local P = T and T.Paris and T.Paris(ts) or os.date("*t", ts)
	local iso = (P.wday + 5) % 7 + 1
	local jeudi = os.date("!*t", joursCivils(P.year, P.month, P.day) * 86400 + 43200 + (4 - iso) * 86400)
	local passe = ((iso - 1) * 86400 + P.hour * 3600 + P.min * 60 + P.sec) / (7 * 86400)
	return string.format("%04d-W%02d", jeudi.year, math.floor((jeudi.yday - 1) / 7) + 1), passe
end












N.Declarer("kvn.staff.kristaux", { champs = {
	{ nom = "actif", type = "booleen" },
	{ nom = "grade", type = "chaine", max = 24 },
	{ nom = "parHeure", type = "entier", min = 0, max = 100000 },
	{ nom = "parSemaine", type = "entier", min = 0, max = 1000000 },
	{ nom = "secondes", type = "entier", min = 0, max = 3600 },
	{ nom = "pause", type = "booleen" },
	{ nom = "recu", type = "booleen" },
	{ nom = "avancee", type = "entier", min = 0, max = 1000 },
	{ nom = "gagne", type = "entier", min = 0, max = 10000000 },
	{ nom = "evt", type = "entier", min = 0, max = 1000000 },
} })

