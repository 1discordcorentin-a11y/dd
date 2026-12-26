-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/client/gred_driver_thirdperson.lua
-- Vue 3e personne LIBRE pour les CONDUCTEURS des vehicules simfphys terrestres.
-- Les chars gredwitch et les avions ne sont pas modifies.
--
-- APPROCHE (v3)
--   On pilote la 3e personne NATIVE de simfphys plutot que de renvoyer notre propre vue en
--   CalcView : en vehicule, plusieurs hooks (gred, simfphys, ARC9) se disputent CalcView, et
--   une vue "maison" perd la priorite (constate en jeu : F1 marche a pied, pas en vehicule).
--   simfphys/view.lua (CalcVehicleView) rend deja une orbite LIBRE quand le siege est en 3e
--   personne : la camera se place derriere view.angles (= angles souris, libres car
--   cl_simfphys_mousesteer=0), donc on peut la lever pour une vue aerienne.
--
--   Pour le CONDUCTEUR d'un vehicule whiteliste, chaque frame :
--     1) base.gred_sv_simfphys_forcefirstperson = false  (gred cesse de forcer la 1ere pers.)
--     2) siege:SetThirdPersonMode(<etat !thirdperson du joueur>)  (touche F1, convar
--        thirdperson_view : meme touche qu'a pied).
--
--   Le blocage ARC9 est contourne cote arc9_block_thirdperson via BLOCK.VehicleTPBypass().
--   Conducteur uniquement (IsDrivingSimfphys) ; gunner et chars fermes non listes inchanges.
--   100% local.

if SERVER then return end

LBDH_VehicleThirdPerson = LBDH_VehicleThirdPerson or {}

-- Sous-chaines utilisees pour reconnaitre les semi-chenilles ouvertes qui doivent rester
-- compatibles avec le traitement specifique gredwitch.
local PATTERNS = {
	"sdkfz", "sd_kfz", "sd.kfz", "sd-kfz",                 -- tous les Sd.Kfz
	"halftrack", "half_track", "half-track", "halbkette",  -- tous les halftrack
	"m3_gmc", "m3gmc", "m3_htpc", "m3_ht", "m3_pc",        -- M3 GMC / M3 halftrack (US)
	"m16", "mgmc",                                         -- M16 MGMC
}

local EXTRA_SPAWN = {
	-- ["gred_simfphys_xxx_custom"] = true,
}

-- Tous les vehicules Panpito (29/10, sa demande : 3e personne du conducteur sur tous les
-- nouveaux vehicules). 23 d'entre eux sont des fiches gred sans motif reconnu ci-dessus
-- (Jeep a mitrailleuse, Kettenkrad, M20, M3A1, Maultier...) et restaient en 1re personne.
local EXTRA_PREFIXES = { "panpito_" }

local EXCLUDE = {
	"puma", "sdkfz_234", "sdkfz234", "sd_kfz_234", "sdkfz_2342",
}

local function matches(hay)
	for _, p in ipairs(EXCLUDE) do
		if hay:find(p, 1, true) then return false end
	end
	for _, p in ipairs(PATTERNS) do
		if hay:find(p, 1, true) then return true end
	end
	return false
end

local function IsGredTank(base, spawnName)
	if not (gred and istable(gred.simfphys)) then return false end
	if not spawnName or not gred.simfphys[spawnName] then return false end

	-- Les semi-chenilles gredwitch sont l'exception ouverte. Les autres
	-- vehicules de cette base sont les chars et gardent leurs reglages.
	return not matches((tostring(spawnName) .. " " .. tostring(base:GetModel() or "")):lower())
end

function LBDH_VehicleThirdPerson.IsWhitelisted(base)
	if not IsValid(base) then return false end
	if base.LBDH_TPWhitelisted ~= nil then return base.LBDH_TPWhitelisted end

	local sl  = (base.GetSpawn_List and base:GetSpawn_List()) or ""
	local mdl = base:GetModel() or ""

	-- 23/12 : 222, 231 et 250/9 = chars (liste dans gred_vue_char.lua, charge avant)
	if LBDH_VehicleThirdPerson.EstCharPanpito and LBDH_VehicleThirdPerson.EstCharPanpito(sl, mdl) then
		base.LBDH_TPWhitelisted = false
		return false
	end

	-- le modele aussi : GetSpawn_List peut encore etre vide a la 1re image
	local extra = EXTRA_SPAWN[sl]
	for _, p in ipairs(EXTRA_PREFIXES) do
		if string.StartWith(sl, p) or string.find(string.lower(mdl), "models/" .. p:sub(1, -2) .. "/", 1, true) then extra = true end
	end
	if extra then
		base.LBDH_TPWhitelisted = true
		return true
	end

	local identity = (tostring(sl) .. " " .. tostring(mdl)):lower()
	local ok = matches(identity) or not IsGredTank(base, sl)
	if mdl ~= "" then base.LBDH_TPWhitelisted = ok end
	return ok
end

function LBDH_VehicleThirdPerson.IsWhitelistedDriver(ply)
	ply = ply or LocalPlayer()
	if not IsValid(ply) or not ply:InVehicle() then return false end
	if not ply:IsDrivingSimfphys() then return false end
	return LBDH_VehicleThirdPerson.IsWhitelisted(ply:GetSimfphys())
end

function LBDH_VehicleThirdPerson.EstCommandant(ply)
	ply = ply or LocalPlayer()
	if not IsValid(ply) or not ply:InVehicle() then return false end

	local base = ply:GetSimfphys()
	if not IsValid(base) then return false end

	local spawnName = base.CachedSpawnList or (base.GetSpawn_List and base:GetSpawn_List())
	local info = spawnName and gred and istable(gred.simfphys) and gred.simfphys[spawnName]
	if not (istable(info) and istable(info.Seats)) then return false end

	local seatId = base.LocalPlayerActiveSeatID
	if not seatId and base.pSeat and IsValid(base.LocalPlayerActiveSeat) then
		seatId = table.KeyFromValue(base.pSeat, base.LocalPlayerActiveSeat)
	end
	local seat = seatId and info.Seats[seatId]
	local settings = istable(seat) and seat[base.Mode or "NormalMode"]
	return istable(settings) and settings.IsCommander == true or false
end

function LBDH_VehicleThirdPerson.VueLibre(ply)
	return LBDH_VehicleThirdPerson.IsWhitelistedDriver(ply)
		or LBDH_VehicleThirdPerson.EstCommandant(ply)
end

local function ConducteurChar(ply, base)
	return ply:IsDrivingSimfphys()
		and IsValid(base)
		and not LBDH_VehicleThirdPerson.IsWhitelisted(base)
end

local vehicleThirdPerson = CreateClientConVar(
	"lbdh_vue_vehicule", "0", true, false,
	"Active la vue 3e personne du conducteur et du commandant"
)

local function WantThirdPerson()
	return vehicleThirdPerson:GetBool()
end

hook.Add("PlayerBindPress", "lbdh_gred_vehicle_thirdperson_bind", function(ply, bind, pressed)
	if not pressed or ply ~= LocalPlayer() then return end
	if not LBDH_VehicleThirdPerson.VueLibre(ply) then return end

	bind = string.lower(bind or "")
	if string.find(bind, "gm_showhelp", 1, true) then
		RunConsoleCommand("lbdh_vue_vehicule", WantThirdPerson() and "0" or "1")
	end
end)

concommand.Add("lbdh_vue", function()
	RunConsoleCommand("lbdh_vue_vehicule", vehicleThirdPerson:GetBool() and "0" or "1")
end)

hook.Add("Think", "lbdh_gred_driver_thirdperson", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:InVehicle() then return end

	local base = ply:GetSimfphys()
	if not IsValid(base) then return end
	local pod = ply:GetVehicle()
	if not IsValid(pod) or not pod.SetThirdPersonMode then return end

	local allowed = LBDH_VehicleThirdPerson.VueLibre(ply)
	local want = allowed and WantThirdPerson() or false

	if allowed then
		base.gred_sv_simfphys_forcefirstperson = false
	elseif ConducteurChar(ply, base) then
		base.gred_sv_simfphys_forcefirstperson = true
	end

	if pod:GetThirdPersonMode() ~= want then
		pod:SetThirdPersonMode(want)
	end

	-- 04/11 soir (« il faut permettre de plus dezoomer ») : sur un vehicule a postes Gredwitch, le siege du conducteur
	-- porte la camera speciale de simfphys armed (zz_simfphys_gunner_view), dont le recul est la taille du SIEGE
	-- (~60 u) : on ne voyait ni le vehicule ni la route. Conducteur en 3e personne : camera speciale coupee chez lui,
	-- l'orbite simfphys prend la taille du VEHICULE, et la molette recule jusqu'a 11 fois plus.
	local conduit = want and ply:IsDrivingSimfphys()
	if conduit and pod:GetNWBool("simfphys_SpecialCam") then
		pod:SetNWBool("simfphys_SpecialCam", false)
		pod.LBDH_CameraSpecialeCoupee = true
	elseif not conduit and pod.LBDH_CameraSpecialeCoupee then
		pod:SetNWBool("simfphys_SpecialCam", true)
		pod.LBDH_CameraSpecialeCoupee = nil
	end
end)

-- Le hook Think de gredwitch peut repasser le siege en premiere personne apres
-- notre synchronisation. Reapplique l'etat juste avant CalcVehicleView de simfphys.
hook.Add("CalcVehicleView", "lbdh_gred_driver_thirdperson_view", function(vehicle, ply)
	if ply ~= LocalPlayer() then return end

	local base = ply:GetSimfphys()
	local pod = ply:GetVehicle()
	if not IsValid(base) or not IsValid(pod) or not pod.SetThirdPersonMode then return end

	if ConducteurChar(ply, base) then
		base.gred_sv_simfphys_forcefirstperson = true
		pod:SetThirdPersonMode(false)
		return
	end

	if not LBDH_VehicleThirdPerson.VueLibre(ply) then return end

	base.gred_sv_simfphys_forcefirstperson = false
	pod:SetThirdPersonMode(WantThirdPerson())
end)

hook.Add("ShouldDrawLocalPlayer", "lbdh_gred_driver_thirdperson_draw", function()
	if LBDH_VehicleThirdPerson.VueLibre() and WantThirdPerson() then
		return true
	end
end)

-- Diagnostic : "lbdh_tp_vehicle" en console, assis dans un vehicule. Imprime la detection,
-- l'etat 3e personne effectif, et la LISTE des hooks camera (pour voir qui a la priorite).
local function hookNames(ev)
	local t = hook.GetTable()[ev]
	if not t then return "(aucun)" end
	local names = {}
	for name in pairs(t) do names[#names + 1] = tostring(name) end
	table.sort(names)
	return table.concat(names, ", ")
end

concommand.Add("lbdh_tp_vehicle", function()
	local ply = LocalPlayer()
	local base = IsValid(ply) and ply:GetSimfphys()
	if not IsValid(base) then
		print("[lbdh] Tu n'es pas dans un vehicule simfphys.")
		return
	end
	local pod = ply:GetVehicle()
	print("=== lbdh_tp_vehicle ===")
	print(string.format("spawn=%s | model=%s", tostring(base.GetSpawn_List and base:GetSpawn_List()), tostring(base:GetModel())))
	print(string.format("whitelist=%s | conducteur=%s", tostring(LBDH_VehicleThirdPerson.IsWhitelisted(base)), tostring(ply:IsDrivingSimfphys())))
	print(string.format("thirdperson_view=%s | pod:GetThirdPersonMode()=%s | forcefirstperson(cache)=%s",
		tostring(WantThirdPerson()),
		tostring(IsValid(pod) and pod.GetThirdPersonMode and pod:GetThirdPersonMode()),
		tostring(base.gred_sv_simfphys_forcefirstperson)))
	print("CalcView hooks       : " .. hookNames("CalcView"))
	print("CalcVehicleView hooks: " .. hookNames("CalcVehicleView"))
end)

