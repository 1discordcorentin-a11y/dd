-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_vue_char.lua
-- Vue en char : Ctrl coupe, reculs regles par le serveur, 3e personne seulement conducteur de vehicule ouvert et commandant (15-16/10).
--
-- 1) Ctrl. Dans un vehicule, le gamemode de base (gamemodes/base/gamemode/init.lua,
--    GM:VehicleMove) fait deux choses : IN_DUCK (Ctrl) bascule le siege en 3e
--    personne, et la molette change la distance de la camera (jusqu'a 11 fois le
--    rayon du vehicule). C'est par la que l'orbite revenait : Ctrl sur la place
--    radio, que Gredwitch ne force pas en 1re personne, puis molette. Dans un
--    vehicule simfphys (chars, semi-chenilles, voitures), on n'appelle plus cette
--    fonction : la 3e personne ne passe plus que par lbdh_vue (conducteur d'un
--    vehicule ouvert), pilotee par gred_driver_thirdperson.lua.
--
-- 2) Les reculs de camera etaient des convars CLIENT : n'importe qui pouvait
--    taper « lbdh_char_dezoom 1 » ou « lbdh_vue_recul_char 5000 » en console et
--    retrouver la vue aerienne. Ils sont desormais repliques depuis le serveur.
--
-- 3) 15/10, second passage : plus AUCUNE 3e personne en char, commandant
--    compris (« les joueurs ont trouve les commandes ») : pas de touche.
--    Seul le conducteur d'un vehicule ouvert garde lbdh_vue.
--
-- 4) 16/10 : le commandant ne partage plus la place du tireur (voir plus bas).
--
-- 5) 16/10, a sa demande : le commandant retrouve la 3e personne, par lbdh_vue
--    seulement (pas de touche), avec la camera des semi-chenilles
--    (orbite simfphys plafonnee a lbdh_sv_vue_recul). Voir gred_driver_thirdperson.lua.
--    La camera a la bouche du canon (gred_sv_simfphys_camera_tankgunnersight)
--    est coupee aussi : le bout du tube passe a travers haies et murs.

if SERVER then AddCSLuaFile() end

LBDH_VueChar = LBDH_VueChar or {}
LBDH_VehicleThirdPerson = LBDH_VehicleThirdPerson or {}

----------------------------------------------------------------------------
-- Vehicules ouverts (semi-chenilles, M16...) : ils gardent leur 3e personne
--
-- 17/10 : « a cause de tes modifications sur les chars, j'ai plus la 3eme
-- personne sur les semi-chenilles ». Les verrous du 15/10 (Ctrl coupe, toute
-- place autre que conducteur remise en 1re personne, aucun recul) visaient
-- TOUS les vehicules simfphys. Ils ne visent plus que les chars : dans un
-- vehicule de cette liste, toutes les places retrouvent Ctrl, F1 et la
-- molette comme avant le 15/10, avec le recul plafonne a lbdh_sv_vue_recul.
-- La liste vivait dans gred_driver_thirdperson.lua (client) ; le serveur en
-- a besoin pour Ctrl, elle est donc ici, partagee.
----------------------------------------------------------------------------

-- Sous-chaines cherchees dans le nom de spawn (GetSpawn_List) ET le modele, en minuscules.
-- Confirmes en jeu : spawn "simfphys_lmrx_m3_gmc" / model ".../m3_gmc.mdl",
-- "gred_simfphys_sdkfz_6_2_custom" / ".../sdkfz_6_2.mdl", ".../m3_htpc.mdl".
local PATTERNS = {
	"sdkfz", "sd_kfz", "sd.kfz", "sd-kfz",                 -- tous les Sd.Kfz (250, 251, 6/2, 7, 9, 234...)
	"hanomag", "kettenkrad", "zugkraftwagen", "zgkw",      -- autres noms des semi-chenilles allemands
	"halftrack", "half_track", "half-track", "halbkette",  -- tous les halftrack
	"m3_gmc", "m3gmc", "m3_htpc", "m3_ht", "m3_pc",        -- M3 GMC / M3 halftrack (US)
	"m2_ht", "m2ht", "m5_ht", "m5ht", "m9_ht", "m9ht",     -- autres semi-chenilles US sur base M3
	"m16", "mgmc", "m15", "cgmc",                          -- M16 MGMC, M15 CGMC (11/10 : nouveaux)
}

local EXTRA_SPAWN = {
	-- ["gred_simfphys_xxx_custom"] = true,
}

-- Ecarte AVANT les motifs ci-dessus : ce qui porte un nom de semi-chenille sans
-- en etre un.
local EXCLUDE = {
	-- Sd.Kfz 234/2 Puma : blinde a HUIT ROUES, pas un semi-chenille. Il tombait
	-- dans le motif « sdkfz » et recevait la 3e personne. Retire le 11/10, sa demande.
	"puma", "sdkfz_234", "sdkfz234", "sd_kfz_234", "sdkfz_2342",
}

-- 23/12, sa demande : les blindes Panpito de la Panzer suivent la regle des chars (3e personne au
-- commandant seulement). Fiches exactes : les autres Panpito (camions, voitures, semi-chenilles) ne
-- changent pas. Lu aussi par gred_driver_thirdperson.lua (client).
LBDH_VehicleThirdPerson.CHARS_PANPITO = {
	"panpito_sdkfz222a",
	"panpito_sdkfz231",
	"panpito_sdkfz250a_9",
}

-- Fiche ou modele : GetSpawn_List peut encore etre vide a la premiere image chez le client.
function LBDH_VehicleThirdPerson.EstCharPanpito(sl, mdl)
	mdl = string.lower(mdl or "")

	for _, nom in ipairs(LBDH_VehicleThirdPerson.CHARS_PANPITO) do
		if sl == nom or mdl == "models/panpito/vehicules/" .. string.sub(nom, 9) .. ".mdl" then return true end
	end

	return false
end

function LBDH_VehicleThirdPerson.Correspond(hay)
	for _, p in ipairs(EXCLUDE) do
		if hay:find(p, 1, true) then return false end
	end
	for _, p in ipairs(PATTERNS) do
		if hay:find(p, 1, true) then return true end
	end
	return false
end

function LBDH_VehicleThirdPerson.IsWhitelisted(base)
	if not IsValid(base) then return false end
	if base.LBDH_TPWhitelisted ~= nil then return base.LBDH_TPWhitelisted end

	local sl  = (base.GetSpawn_List and base:GetSpawn_List()) or ""
	local mdl = base:GetModel() or ""

	if LBDH_VehicleThirdPerson.EstCharPanpito(sl, mdl) then
		base.LBDH_TPWhitelisted = false
		return false
	end

	-- 04/11 soir (retour du test : « le conducteur ne peut pas assez dezoom » sur T19, M6, M3, M3A1) : les vehicules
	-- Panpito n'etaient reconnus que par le client (gred_driver_thirdperson.lua) ; ici, cote serveur, GM:VehicleMove
	-- coupait la molette et remettait le recul a 0 sur ceux dont le nom ne contient aucun motif ci-dessus
	if EXTRA_SPAWN[sl] or string.StartWith(sl, "panpito_") or string.find(string.lower(mdl), "models/panpito/", 1, true) then
		base.LBDH_TPWhitelisted = true
		return true
	end

	local ok = LBDH_VehicleThirdPerson.Correspond((tostring(sl) .. " " .. tostring(mdl)):lower())
	if mdl ~= "" then base.LBDH_TPWhitelisted = ok end
	return ok
end

local DRAPEAUX = SERVER and bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED) or FCVAR_REPLICATED

CreateConVar("lbdh_sv_vue_recul", "200", DRAPEAUX,
	"Recul max de la camera, conducteur d'un vehicule ouvert en 3e personne (unites, 0 = vue d'origine)", 0, 2000)
CreateConVar("lbdh_sv_vue_recul_char", "0", DRAPEAUX,
	"Recul max de la camera des autres places en char (unites, 0 = aucun dezoom)", 0, 2000)

----------------------------------------------------------------------------
-- Commandant separe du tireur
--
-- Sur le Puma (Sd.Kfz 234), le Panzer 38(t) et le M8 Greyhound, la place de
-- commandant (IsCommander) EST la place du tireur : meme siege, canon et
-- viseur. On met le commandant sur une autre place de la tourelle, le
-- chargeur d'abord (place 3 sur les trois). La radio suit : Gredwitch la
-- donne a tout siege IsCommander. « lbdh_cdt_liste » en console pour voir
-- les vehicules touches.
----------------------------------------------------------------------------
local MODES = { "NormalMode", "ArcadeMode" }

-- Place du tireur = celle qui a le viseur du canon.
local function EstTireur(st)
	return istable(st) and istable(st.Sight)
end

-- Copie de surface de la table du siege avant d'y toucher : les packs
-- partagent souvent une table entre deux modes ou deux sieges
-- (Seats[4].NormalMode = Seats[4].ArcadeMode).
local function Propre(info, id, mode)
	local seat = info.Seats[id]
	local st = seat[mode]
	local copie = {}

	for k, v in pairs(st) do copie[k] = v end

	for _, m in ipairs(MODES) do
		if seat[m] == st then seat[m] = copie end
	end

	return copie
end

LBDH_VueChar.Deplaces = LBDH_VueChar.Deplaces or {}

function LBDH_VueChar.DeplacerCommandants()
	if not (gred and istable(gred.simfphys)) then return false end

	for nom, info in pairs(gred.simfphys) do
		if istable(info) and istable(info.Seats) and not info.LBDH_CdtVerifie then
			info.LBDH_CdtVerifie = true

			for _, mode in ipairs(MODES) do
				local ids = {}

				for id, s in pairs(info.Seats) do
					if isnumber(id) and istable(s) and istable(s[mode]) then ids[#ids + 1] = id end
				end

				table.sort(ids)

				local tireurs, autre = {}, nil

				for _, id in ipairs(ids) do
					local st = info.Seats[id][mode]

					if st.IsCommander then
						if EstTireur(st) then
							tireurs[#tireurs + 1] = id
						elseif not autre then
							autre = id
						end
					end
				end

				if #tireurs > 0 then
					-- Une autre place est deja commandant (M8) : on retire juste le titre au tireur.
					-- Sinon le chargeur, puis la premiere place hors conducteur sans viseur.
					if not autre then
						for _, id in ipairs(ids) do
							local st = info.Seats[id][mode]

							if id ~= 0 and st.IsLoader and not EstTireur(st) then autre = id break end
						end
					end

					if not autre then
						for _, id in ipairs(ids) do
							if id ~= 0 and not EstTireur(info.Seats[id][mode]) then autre = id break end
						end
					end

					if autre then
						for _, id in ipairs(tireurs) do
							Propre(info, id, mode).IsCommander = nil
						end

						Propre(info, autre, mode).IsCommander = true

						LBDH_VueChar.Deplaces[nom .. " (" .. mode .. ")"] =
							"place " .. table.concat(tireurs, ",") .. " -> place " .. autre
					end
				end
			end
		end
	end

	return true
end

-- Tout est defini au chargement des autorun ; Initialize passe apres eux.
-- Rappel a chaud : un vehicule deja traite porte LBDH_CdtVerifie.
hook.Add("Initialize", "lbdh_vue_char_commandants", function()
	LBDH_VueChar.DeplacerCommandants()
end)

timer.Simple(0, function() LBDH_VueChar.DeplacerCommandants() end)

timer.Create("lbdh_vue_char_wait_for_gred", 1, 30, function()
	if LBDH_VueChar.DeplacerCommandants() then
		timer.Remove("lbdh_vue_char_wait_for_gred")
	end
end)

concommand.Add("lbdh_cdt_liste", function(ply)
	if SERVER and IsValid(ply) and not ply:IsAdmin() then return end

	LBDH_VueChar.DeplacerCommandants()

	print("=== lbdh_cdt_liste : commandant deplace hors de la place du tireur ===")

	local noms = table.GetKeys(LBDH_VueChar.Deplaces)
	table.sort(noms)

	for _, nom in ipairs(noms) do print("   " .. nom .. " : " .. LBDH_VueChar.Deplaces[nom]) end

	if #noms == 0 then print("   (aucun)") end
end)

----------------------------------------------------------------------------
-- Ctrl et molette coupes dans les vehicules simfphys (serveur)
----------------------------------------------------------------------------
if SERVER then
	local function PoserVehicleMove()
		local gm = GAMEMODE or GM

		if not gm then return end

		local actuelle = gm.VehicleMove

		-- Rechargement a chaud : repartir de l'origine mise de cote, pas de notre emballage.
		if actuelle == LBDH_VueChar.VehicleMoveEmballe then
			actuelle = LBDH_VueChar.VehicleMoveOrigine
		end

		LBDH_VueChar.VehicleMoveOrigine = actuelle

		local function emballe(self, ply, vehicle, mv)
			local base = ply.GetSimfphys and ply:GetSimfphys()

			-- 17/10 : chars seulement ; un vehicule ouvert garde Ctrl et la molette.
			if IsValid(vehicle) and IsValid(base) and not LBDH_VehicleThirdPerson.IsWhitelisted(base) then
				-- Ni bascule de vue (Ctrl), ni recul a la molette. Un siege reste
				-- d'un Ctrl d'avant le correctif est remis a zero.
				if vehicle.GetCameraDistance and vehicle:GetCameraDistance() ~= 0 then
					vehicle:SetCameraDistance(0)
				end

				if vehicle.GetThirdPersonMode and vehicle:GetThirdPersonMode() then
					vehicle:SetThirdPersonMode(false)
				end

				return
			end

			local origine = LBDH_VueChar.VehicleMoveOrigine

			if isfunction(origine) then return origine(self, ply, vehicle, mv) end
		end

		LBDH_VueChar.VehicleMoveEmballe = emballe
		gm.VehicleMove = emballe
	end

	hook.Add("Initialize", "lbdh_vue_char_vehiclemove", PoserVehicleMove)

	-- Camera du viseur posee a la bouche du canon : coupee pour tout le monde.
	local function CouperCameraBouche()
		local cv = GetConVar("gred_sv_simfphys_camera_tankgunnersight")

		if cv and cv:GetBool() then RunConsoleCommand("gred_sv_simfphys_camera_tankgunnersight", "0") end
	end

	hook.Add("InitPostEntity", "lbdh_vue_char_bouche", CouperCameraBouche)
	timer.Simple(5, CouperCameraBouche)

	if GAMEMODE then PoserVehicleMove() end -- rechargement a chaud
end

