-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_photos.lua








KvnTueur = KvnTueur or {}
KvnTueur.Photos = KvnTueur.Photos or {}
local PH = KvnTueur.Photos

local DOSSIER = "kvn_tueur/photos"
local INDEX = "kvn_tueur/photos.json"
local MAX = 60

local liste

local function fiche(p)
	return { fichier = p.fichier, t = p.t, contrat = p.contrat, cible = p.cible, distance = p.distance, lieu = p.lieu }
end


local function propre(p)
	if not istable(p) or not isstring(p.fichier) then return nil end
	if not string.match(p.fichier, "^kvn_tueur/photos/[%w_]+%.jpg$") or not file.Exists(p.fichier, "DATA") then return nil end
	return {
		fichier = p.fichier,
		t = math.floor(tonumber(p.t) or 0),
		contrat = math.floor(tonumber(p.contrat) or 0),
		cible = isstring(p.cible) and string.sub(p.cible, 1, 64) or nil,
		distance = math.floor(tonumber(p.distance) or 0),
		lieu = isstring(p.lieu) and string.sub(p.lieu, 1, 64) or nil,
	}
end

local function charger()
	if liste then return liste end
	liste = {}
	local s = file.Read(INDEX, "DATA")
	local t = s and util.JSONToTable(s)
	if istable(t) then
		for _, p in ipairs(t) do
			local q = propre(p)
			if q then liste[#liste + 1] = q end
		end
	else

		for _, nom in ipairs(file.Find(DOSSIER .. "/*.jpg", "DATA") or {}) do
			local f = DOSSIER .. "/" .. nom
			local q = propre({ fichier = f, t = file.Time(f, "DATA") })
			if q then liste[#liste + 1] = q end
		end
	end
	table.sort(liste, function(a, b) return a.t > b.t end)
	return liste
end

local function sauver()
	file.CreateDir(DOSSIER)
	local json = util.TableToJSON(liste) or "[]"
	file.Write(INDEX, json)
end

function PH.Liste()
	local l, r = charger(), {}
	for i, p in ipairs(l) do r[i] = fiche(p) end
	return r
end

function PH.Supprimer(fichier)
	if not isstring(fichier) then return false end
	local l = charger()
	for i, p in ipairs(l) do
		if p.fichier == fichier then
			table.remove(l, i)
			if file.Exists(fichier, "DATA") then file.Delete(fichier) end
			sauver()
			return true
		end
	end
	return false
end

local compteur = 0
function PH.Ajouter(jpeg, infos)
	if not isstring(jpeg) or #jpeg == 0 then return nil end
	infos = istable(infos) and infos or {}
	local l = charger()
	file.CreateDir(DOSSIER)
	local t = os.time()
	compteur = (compteur + 1) % 1000

	local fichier = string.format("%s/%d_%03d.jpg", DOSSIER, t, compteur)
	file.Write(fichier, jpeg)
	if not file.Exists(fichier, "DATA") then return nil end
	local p = {
		fichier = fichier, t = t,
		contrat = math.floor(tonumber(infos.contrat) or 0),
		cible = isstring(infos.cible) and string.sub(infos.cible, 1, 64) or nil,
		distance = math.floor(tonumber(infos.distance) or 0),
		lieu = isstring(infos.lieu) and string.sub(infos.lieu, 1, 64) or nil,
	}
	table.insert(l, 1, p)
	while #l > MAX do
		local vieille = table.remove(l)
		if vieille and file.Exists(vieille.fichier, "DATA") then file.Delete(vieille.fichier) end
	end
	sauver()
	local f = fiche(p)
	hook.Run("KvnTueur_Photo", f)
	return f
end

