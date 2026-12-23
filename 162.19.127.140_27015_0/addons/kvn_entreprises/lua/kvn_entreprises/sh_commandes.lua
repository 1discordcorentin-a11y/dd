-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_commandes.lua








KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Config = E.Config or {}
local C = E.Config
E.Commandes = E.Commandes or {}
local CM = E.Commandes




local DEFAUTS = {




	arrivee_s = 8,
	repit_s = 20,
	repit_abandon_s = 10,
	accepter_tenir_s = 1,
	arrivee_poste_s = 2,
	premiere_s = 3,
	recap_s = 5,
	ignoree_s = 180,


	ignoree_progres = 150,



	ignoree_vitesse = 200,
	ignoree_max_s = 600,
	ignoree_alerte_s = 30,
	abandon_tenir_s = 2,



	mort_ecran_s = 150,
	mort_pause_s = 90,
	mort_pause_max_s = 420,
	mort_vitesse = 220,
	mort_marge_s = 45,
	repechage_s = 1.5,
	hors_zone_s = 20,
	zone_rayon = 5906,
	demarrage_rayon = 590,
	repere_efface = 118,
	portee = 100,
	rayon_vise = 16,
	geste_delai_s = 0.25,
	vitesse_max = 450,
	ench_pas = 0.02,
	ench_max = 5,
	ench_oubli_s = 180,
	ench_deco_s = 600,






	cadence_minutes = 60,
	cadence_reserve = 10,
	cadence_plancher = 0.05,

	parfait_marge = 1.3,
	part_rate = 0.30,
	seuil_passable = 0.75,
	parfait_avance_s = 30,
	recalage_valeur_minute = 1.07,
	objets_max = 40,
	cibles_max = 12,
	etapes_max = 12,
	consigne_max = 40,
	titre_max = 32,
	marche_porter = 0.75,
	vitesse_garer = 60,
	moment_max_s = 4,
	outil = "kvn_ent_outil",
	signee_part = 0.1,
	recents = 3,
	demo = false,
}
C.Commandes = C.Commandes or {}
for k, v in pairs(DEFAUTS) do
	if C.Commandes[k] == nil then C.Commandes[k] = v end
end
CM.Defauts = DEFAUTS





function CM.Plafond(reserve, t0, t, minutes)
	local cfg = C.Commandes
	local plein = tonumber(cfg.cadence_reserve) or DEFAUTS.cadence_reserve
	local heure = tonumber(cfg.cadence_minutes) or DEFAUTS.cadence_minutes
	minutes = tonumber(minutes) or 0
	if plein <= 0 or heure <= 0 or heure == math.huge then return 1, plein end
	local r = tonumber(reserve)
	if not r then r = plein end
	local ecoule = math.max(0, (tonumber(t) or 0) - (tonumber(t0) or tonumber(t) or 0))
	r = math.Clamp(r + ecoule * math.max(0, heure - plein) / 3600, 0, plein)
	if minutes <= 0 then return 1, r end
	local part = math.Clamp(r / minutes, math.Clamp(tonumber(cfg.cadence_plancher) or 0, 0, 1), 1)
	return part, math.max(0, r - minutes * part)
end


function CM.PlafondAttente(reserve, minutes)
	local cfg = C.Commandes
	local plein = tonumber(cfg.cadence_reserve) or DEFAUTS.cadence_reserve
	local recharge = ((tonumber(cfg.cadence_minutes) or DEFAUTS.cadence_minutes) - plein) / 3600
	local manque = math.min(tonumber(minutes) or 0, plein) - (tonumber(reserve) or plein)
	if manque <= 0 or recharge <= 0 then return 0 end
	return manque / recharge
end





function CM.PlaceVueOutil(rayon)
	local r = math.Clamp(tonumber(rayon) or 6, 1, 60)
	local d = math.max(14, r / math.tan(math.rad(5.5)))
	return d, d * 0.40, -d * 0.30
end







CM.NET = "kvn_ent_cmd"
if SERVER then util.AddNetworkString(CM.NET) end

CM.OP = { ETAT = 1, RECAP = 2, FIN = 3, PUCE = 4 }
CM.ORDRE = { PAUSE = 1, REPRENDRE = 2, CHOISIR = 3, ABANDONNER = 4 }

CM.TYPES = { aller = 1, interagir = 2, porter = 3, prendre = 4, deposer = 5, conduire = 6, viser = 7, choisir = 8, libre = 9 }
CM.TYPE_NOM = {}
for k, v in pairs(CM.TYPES) do CM.TYPE_NOM[v] = k end

CM.EVT = { RIEN = 0, GAIN = 1, ERREUR = 2, ETAPE = 3, NOUVEAU = 4, PRISE = 5, POSE = 6, AVERTIR = 7 }
CM.NOTES = { echec = 1, passable = 2, bien = 3, parfait = 4 }
CM.NOTE_NOM = { "echec", "passable", "bien", "parfait" }
CM.TOUCHE = { E = 1, CLIC_G = 2, CLIC_D = 3 }
CM.STYLE = { NORMAL = 0, PLACE = 1, CACHE = 2 }
CM.ETAT = { EN_COURS = 0, MORT = 1, HORS_ZONE = 2 }
CM.PUCE = { RIEN = 0, SERVICE = 1, REJOINDRE = 2, PAUSE = 3, ATTENTE = 4, OFFRE = 5 }
CM.BITS = { OP = 3, ID = 16, ETAPE = 4, OBJ = 6, MODELES = 5, CIBLES = 4, OPTIONS = 3 }






function CM.Viser(o, d, p, rayon, portee)
	local dx, dy, dz = p.x - o.x, p.y - o.y, p.z - o.z
	local t = dx * d.x + dy * d.y + dz * d.z
	if t <= 0 then return false, t, math.huge end
	local d2 = dx * dx + dy * dy + dz * dz
	local ecart = math.sqrt(math.max(0, d2 - t * t))
	local dist = math.sqrt(d2)
	return ecart <= rayon and dist <= portee + rayon, dist, ecart
end


function CM.Meilleure(o, d, cibles, rayonDefaut, porteeDefaut)
	local meilleur, bt
	for i, c in ipairs(cibles) do
		local ok, t = CM.Viser(o, d, c.pos, c.rayon or rayonDefaut, c.portee or porteeDefaut)
		if ok and (not bt or t < bt) then meilleur, bt = i, t end
	end
	return meilleur
end

local floor = math.floor


function CM.Distance(u)
	local m = floor((tonumber(u) or 0) / 39.37 + 0.5)
	if m < 1000 then return m .. " m" end
	local km = floor(m / 100 + 0.5) / 10
	return (string.gsub(string.format("%.1f km", km), "%.", ","))
end


function CM.Chrono(s)
	s = math.max(0, math.ceil(tonumber(s) or 0))
	return string.format("%d:%02d", floor(s / 60), s % 60)
end


function CM.Ench(n)
	local v = 1 + (tonumber(n) or 0) * (C.Commandes.ench_pas or 0.02)
	return "×" .. (string.gsub(string.format("%.2f", v), "%.", ","))
end


function CM.Mult(v)
	local s = string.format("%.2f", tonumber(v) or 1)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", "")
	return "×" .. (string.gsub(s, "%.", ","))
end


function CM.Longueur(s)
	local _, n = string.gsub(tostring(s or ""), "[^\128-\191]", "")
	return n
end


function CM.CouperCar(s, n)
	s = tostring(s or "")
	if CM.Longueur(s) <= n then return s end
	local out, c = {}, 0
	for ch in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
		c = c + 1
		if c > n then break end
		out[#out + 1] = ch
	end
	return table.concat(out)
end

