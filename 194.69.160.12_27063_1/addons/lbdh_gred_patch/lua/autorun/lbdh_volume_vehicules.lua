-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/lbdh_volume_vehicules.lua
--[[ Son des véhicules et des chars : un seul réglage côté joueur (demande d'Antonio du 18/12/2026).

     Menu C > Réglages > « Son des véhicules » (lbdh_menu_c/cl_actions.lua) règle la convar client
     lbdh_vehicules_volume (0 à 1, 1 = son d'origine). Elle s'applique à :
       - moteur simfphys (ralenti, régimes, soupapes, moteur abîmé) : gred_simfphys_patch.lua, ENT:ManageSounds ;
       - chenilles Gredwitch : gredwitch_base_fixed/.../gred_cl_simfphys_functions.lua, gred.TankHandleTracks ;
       - bruit de cabine des chars (LBDH TANK PACK) et des véhicules Panpito : leurs convars de volume suivent celle-ci ;
       - voix d'équipage, démarrage des chars et sons d'entrée dans les véhicules Panpito : ci-dessous.
     Les tirs, les rechargements et les explosions ne bougent pas (repères de combat).

     Voix d'équipage (« diminue aussi les voix un peu dans les chars », 18/12) : jouées à VOIX du volume d'avant,
     pour tout le monde, puis le réglage du joueur par-dessus.

     Sons joués par le serveur (voix, démarrage) : le serveur ne peut pas baisser un son pour un seul joueur. On les
     rejoue donc, une fois par groupe de joueurs qui ont le même réglage (convar envoyée au serveur, FCVAR_USERINFO). ]]

local VOIX = 0.7 -- voix d'équipage : 70 % du volume d'avant (environ -3 dB)

-- Sons rejoués au volume du joueur (début du chemin du fichier) et facteur propre à chacun
local SONS = {
	{ "lbdh/chars/voix/", VOIX },    -- voix d'équipage (LBDH TANK PACK, lbdh_voix_equipage.lua)
	{ "lbdh/chars/moteurs/", 1 },    -- démarrage et arrêt des chars (lbdh_sons_chars.lua)
	{ "panpito/cabine/", 1 },        -- trappe, portière, montée (panpito_cabine.lua)
}

local function Facteur(nom)
	if not isstring(nom) then return nil end
	nom = string.lower(string.gsub(nom, "\\", "/"))
	for _, s in ipairs(SONS) do
		if string.find(nom, s[1], 1, true) then return s[2] end
	end
end

if SERVER then
	AddCSLuaFile()

	local function VolumeDe(ply)
		return math.Clamp(ply:GetInfoNum("lbdh_vehicules_volume", 1), 0, 1)
	end

	local rejoue = false
	hook.Add("EntityEmitSound", "lbdh_volume_vehicules", function(data)
		if rejoue then return end
		local f = Facteur(data.SoundName)
		if not f then return end
		local ent = data.Entity
		local base = (data.Volume or 1) * f
		if not IsValid(ent) then
			data.Volume = base
			return true
		end
		-- les joueurs qui entendraient le son, regroupés par réglage (pas de 5 %)
		local rf = RecipientFilter()
		rf:AddPAS(data.Pos or ent:GetPos())
		local groupes = {}
		for _, ply in ipairs(rf:GetPlayers()) do
			local v = math.Round(VolumeDe(ply) * 20) / 20
			if v > 0 then
				groupes[v] = groupes[v] or {}
				table.insert(groupes[v], ply)
			end
		end
		rejoue = true
		for v, joueurs in pairs(groupes) do
			local filtre = RecipientFilter()
			filtre:AddPlayers(joueurs)
			local ok, err = pcall(ent.EmitSound, ent, data.SoundName, data.SoundLevel, data.Pitch, math.Clamp(base * v, 0, 1),
				data.Channel, data.Flags, data.DSP, filtre)
			if not ok then ErrorNoHalt("[lbdh_volume_vehicules] " .. tostring(err) .. "\n") end
		end
		rejoue = false
		return false -- le son d'origine (même volume pour tous) n'est pas joué
	end)
	return
end

local CV = CreateClientConVar("lbdh_vehicules_volume", "1", true, true,
	"Volume des véhicules et des chars : moteurs, chenilles, cabine, voix d'équipage (0 à 1, 1 = normal)", 0, 1)

-- Lu à chaque image par le moteur simfphys et les chenilles Gredwitch
function LBDH_VolumeVehicules()
	return math.Clamp(CV:GetFloat(), 0, 1)
end

-- Sons joués par le client lui-même (« Fire! » au coup de canon : lbdh_voix_equipage.lua, côté client)
hook.Add("EntityEmitSound", "lbdh_volume_vehicules", function(data)
	local f = Facteur(data.SoundName)
	if not f then return end
	data.Volume = math.Clamp((data.Volume or 1) * f * LBDH_VolumeVehicules(), 0, 1)
	return true
end)

-- Bruit de cabine : ces deux addons ont déjà leur convar de volume (enregistrée chez le joueur), elle suit le
-- réglage quand il le change. Rien au démarrage : un réglage de cabine fait à la main en console reste tel quel.
local CABINES = { "lbdh_chars_cabine_volume", "panpito_cabine_volume" }
cvars.AddChangeCallback("lbdh_vehicules_volume", function()
	local v = tostring(LBDH_VolumeVehicules())
	for _, nom in ipairs(CABINES) do
		local c = GetConVar(nom)
		if c and c:GetString() ~= v then RunConsoleCommand(nom, v) end
	end
end, "lbdh_volume_vehicules")

