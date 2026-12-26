-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/client/gred_tir_table_arme_absente.lua
--[[ ============================================================================
    Tir d'un char : fiche d'arme absente chez le client               [CLIENT]

    Remonte le 28/10 :
        gred_cl_simfphys_functions.lua:1494 : attempt to index local
        'WeaponTab' (a nil value)
        TankShootCannon <- callback <- TankSafetyCheck <- net.Receive

    CE QUI SE PASSE. Quand un char tire, le serveur ne diffuse que le SIÈGE
    (netBroadcast de « gred_net_simfphys_shoot_primary_tankCannon »), et CHAQUE
    client refait le calcul de son côté :

        gred.simfphys[vehicle.CachedSpawnList]
            .Seats[SeatID][vehicle.ArcadeMode and "ArcadeMode" or "NormalMode"]
            [IsPrimary and "Primary" or "Secondary"][SlotID]

    Cinq niveaux, aucun vérifié. Si l'un manque chez le client -- fiche du pack
    pas encore chargée, place renumérotée, mode arcade pas le même qu'au
    serveur, siège dont la fiche n'a pas de « Primary » -- l'erreur part chez
    TOUS les joueurs qui voient le char tirer, à chaque obus.

    CE QU'ON FAIT. On ne devine pas le véhicule : le journal du jeu ne le dit
    pas. On vérifie donc la chaîne avant d'appeler la fonction de Gredwitch, et
    on refuse l'appel plutôt que d'envoyer une erreur. Le tir reste parti côté
    serveur : seuls l'effet de bouche et le son sont sautés chez ce client.

    Et on NOTE le cas : « lbdh_tir_absent » en console imprime les véhicules, la
    place et le niveau qui manquait. Une ligne par couple véhicule+place, pas
    une par obus. C'est ce relevé qui dira quel char corriger, avec son nom de
    spawn au lieu d'une pile d'appels.

    Pur client, réversible, aucune fiche modifiée.
============================================================================ ]]

if SERVER then return end

LBDH_TirAbsent = LBDH_TirAbsent or {}
LBDH_TirAbsent.Cas = LBDH_TirAbsent.Cas or {}

local FONCTIONS = { "TankShootCannon", "TankShootMG", "TankStopMG" }

-- Ce qui manque dans la chaîne, ou nil si tout est là.
local function Manque(seat, SeatID, vehicle, IsPrimary)
	if not IsValid(seat) or not IsValid(vehicle) then return "siege ou vehicule invalide" end
	if not SeatID then return "place inconnue (KeyFromValue)" end

	local nom = vehicle.CachedSpawnList

	if not nom then return "CachedSpawnList absent" end
	if not istable(gred.simfphys) then return "gred.simfphys absent" end

	local info = gred.simfphys[nom]

	if not istable(info) then return "fiche du vehicule absente" end
	if not istable(info.Seats) then return "fiche sans Seats" end

	local st = info.Seats[SeatID]

	if not istable(st) then return "place " .. tostring(SeatID) .. " absente de la fiche" end

	local mode = vehicle.ArcadeMode and "ArcadeMode" or "NormalMode"

	if not istable(st[mode]) then return "pas de " .. mode .. " sur cette place" end

	local cle = IsPrimary and "Primary" or "Secondary"
	local arme = st[mode][cle]

	if not istable(arme) then return "pas de " .. cle .. " sur cette place (" .. mode .. ")" end

	local slot = seat:GetNWInt("SlotID", 1)

	if IsPrimary then
		if not istable(arme[slot]) then return "emplacement " .. tostring(slot) .. " absent de " .. cle end
		if not istable(seat.Primary) or not istable(seat.Primary[slot]) then
			return "siege sans Primary[" .. tostring(slot) .. "] (pas encore initialise)"
		end
	elseif not istable(seat.Secondary) then
		return "siege sans Secondary (pas encore initialise)"
	end

	return nil
end

local function Noter(nomFonction, vehicle, SeatID, raison)
	local nom = IsValid(vehicle) and (vehicle.CachedSpawnList or vehicle:GetClass()) or "?"
	local cle = nom .. " | place " .. tostring(SeatID) .. " | " .. nomFonction

	local cas = LBDH_TirAbsent.Cas[cle]

	if cas then
		cas.n = cas.n + 1

		return
	end

	LBDH_TirAbsent.Cas[cle] = { n = 1, raison = raison }

	-- Une seule fois par couple : la console reste lisible meme en pleine bataille.
	print(string.format("[lbdh] tir : fiche d'arme absente -- %s (%s). Tir ignore chez nous ; « lbdh_tir_absent » pour le releve.",
		cle, raison))
end

local function Emballer(essai)
	if not (istable(gred) and isfunction(gred.TankShootCannon)) then
		if (essai or 1) < 20 then
			timer.Simple(1, function() Emballer((essai or 1) + 1) end)
		end

		return
	end

	LBDH_TirAbsent.Origines = LBDH_TirAbsent.Origines or {}
	LBDH_TirAbsent.Emballages = LBDH_TirAbsent.Emballages or {}

	for _, nomFonction in ipairs(FONCTIONS) do
		local actuelle = gred[nomFonction]

		if isfunction(actuelle) then
			-- Rechargement a chaud : repartir de l'originale mise de cote, jamais
			-- de notre emballage, sinon on s'empile a chaque sauvegarde.
			if LBDH_TirAbsent.Emballages[nomFonction] == actuelle then
				actuelle = LBDH_TirAbsent.Origines[nomFonction]
			else
				LBDH_TirAbsent.Origines[nomFonction] = actuelle
			end

			if isfunction(actuelle) then
				local origine = actuelle

				local function emballage(seat, SeatID, vehicle, IsPrimary, ...)
					local raison = Manque(seat, SeatID, vehicle, IsPrimary)

					if raison then
						Noter(nomFonction, vehicle, SeatID, raison)

						return
					end

					return origine(seat, SeatID, vehicle, IsPrimary, ...)
				end

				LBDH_TirAbsent.Emballages[nomFonction] = emballage
				gred[nomFonction] = emballage
			end
		end
	end

	print("[lbdh] tir des chars : garde-fou pose sur " .. table.concat(FONCTIONS, ", "))
end

hook.Add("InitPostEntity", "lbdh_tir_table_arme", function() Emballer(1) end)
Emballer(1) -- rechargement a chaud

concommand.Add("lbdh_tir_absent", function()
	print("=== lbdh_tir_absent : tirs ignores faute de fiche d'arme ===")

	local cles = table.GetKeys(LBDH_TirAbsent.Cas)

	table.sort(cles)

	for _, cle in ipairs(cles) do
		local cas = LBDH_TirAbsent.Cas[cle]

		print(string.format("   %-70s %4d fois : %s", cle, cas.n, cas.raison))
	end

	if #cles == 0 then print("   (aucun)") end
end)

