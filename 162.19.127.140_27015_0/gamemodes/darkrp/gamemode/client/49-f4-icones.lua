-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/49-f4-icones.lua














local SITE = "https://kavenrp.fr/f4/armes/"
local VERSION = "1"
local DOSSIER = "kaven_f4"

local materiaux = {}
local demandees = {}

local function chemin(classe) return DOSSIER .. "/" .. classe .. "_v" .. VERSION .. ".png" end


local function charger(classe, fichier)
	local m = Material("data/" .. (fichier or chemin(classe)), "smooth mips")
	if m and not m:IsError() then materiaux[fichier or classe] = m elseif fichier then materiaux[fichier] = false end
end

local function demander(classe)
	if demandees[classe] then return end
	demandees[classe] = true
	if file.Exists(chemin(classe), "DATA") then return charger(classe) end

	local function retenter() timer.Simple(60, function() demandees[classe] = nil end) end

	http.Fetch(SITE .. classe .. ".png?v=" .. VERSION, function(corps, _, _, code)

		if code ~= 200 or not corps or corps:sub(2, 4) ~= "PNG" then return retenter() end
		file.CreateDir(DOSSIER)
		file.Write(chemin(classe), corps)
		charger(classe)
	end, retenter)
end


local classes = {}
local function classeDe(id)
	if not isstring(id) then return end
	local c = classes[id]
	if c ~= nil then return c or nil end
	c = false
	local genre, nom = id:match("^(%a+):(.+)$")
	if genre == "shipment" or genre == "weapon" then
		for _, s in pairs(CustomShipments or {}) do
			if s.name == nom and isstring(s.entity) and s.entity:find("^arc9_") then c = s.entity break end
		end
	end
	classes[id] = c
	return c or nil
end




KAVEN.F4IconesFichiers = KAVEN.F4IconesFichiers or {}





local BOIS, BOIS_VERSION = DOSSIER .. "/bucheron", "1"
local bois = {}

local function iconeBois(id)
	if not isstring(id) then return nil end
	local v = bois[id]
	if v ~= nil then return v or nil end
	bois[id] = false
	local article = id:match("^entity:fw_buy_([%w_]+)$")
	local FW = article and ForestWorks
	local item = FW and istable(FW.Equipment) and isfunction(FW.Equipment.Find) and FW.Equipment.Find(article)
	local nom = item and isstring(item.icon) and item.icon:match("^[%w_]+$")
	if not nom then return nil end
	local icones = istable(FW.Config) and istable(FW.Config.Icons) and FW.Config.Icons.Path or "forestworks/icons/"
	local cible = BOIS .. "/" .. nom .. "_v" .. BOIS_VERSION .. ".png"
	if not file.Exists(cible, "DATA") then
		local octets = file.Read("materials/" .. icones .. nom .. ".png", "GAME")
		if not octets or octets:sub(2, 4) ~= "PNG" then return nil end
		file.CreateDir(DOSSIER)
		file.CreateDir(BOIS)
		file.Write(cible, octets)
	end
	bois[id] = cible
	KAVEN.F4IconesFichiers[id] = cible
	return cible
end


function KAVEN.F4Icone(id)
	local f = KAVEN.F4IconesFichiers[id] or iconeBois(id)
	if f then
		if materiaux[f] == nil then charger(nil, f) end
		return materiaux[f] or nil
	end
	local classe = classeDe(id)
	if not classe then return end
	local m = materiaux[classe]
	if not m then demander(classe) end
	return m
end



function KAVEN.F4IconeFichier(id)
	local f = KAVEN.F4IconesFichiers[id] or iconeBois(id)
	if f then return file.Exists(f, "DATA") and f or nil end
	local classe = classeDe(id)
	if classe and materiaux[classe] then return chemin(classe) end
end


hook.Add("InitPostEntity", "kaven_f4_icones", function()
	timer.Simple(5, function()
		for _, s in pairs(CustomShipments or {}) do
			if isstring(s.entity) and s.entity:find("^arc9_") then demander(s.entity) end
		end
	end)
end)

