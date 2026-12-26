-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/lbdh_vehicules_poses.lua
-- Poses des playermodels dans les vehicules simfphys LBDH (15/10).
-- Reprend le systeme PlayerBoneManipulate des vehicules LVS : quand un joueur s'assoit, on tourne quelques os de son
-- playermodel (cote serveur : ManipulateBoneAngles est diffuse a tous les clients) ; tout est remis a zero a la sortie.
-- Index de place = pPodIndex simfphys : 1 = conducteur, 2 = premier passager, 3 = deuxieme...
-- Poses copiees de la Willys LVS de ComradeBear (codww2_willysjeep, shared.lua), faites pour drive_jeep (conducteur)
-- et sit_rollercoaster (passagers) : les PassengerSeats des vehicules ci-dessous utilisent donc anim = "sit_rollercoaster".

LBDH_PosesVehicules = LBDH_PosesVehicules or {}
local P = LBDH_PosesVehicules

local B = "ValveBiped.Bip01_"
local WILLYS = {
	[1] = {
		Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0),
		R_Thigh = Angle(0,-15,-10), L_Thigh = Angle(2,-15,10),
		R_Calf = Angle(0,30,0), L_Calf = Angle(0,25,0),
		R_Foot = Angle(0,-20,0), L_Foot = Angle(0,15,0),
		R_UpperArm = Angle(15,20,-15), L_UpperArm = Angle(0,15,0),
		R_Forearm = Angle(0,-35,0), L_Forearm = Angle(0,-30,0),
		R_Hand = Angle(0,0,0), L_Hand = Angle(0,0,0),
	},
	[2] = {
		Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0),
		R_Thigh = Angle(0,-15,0), L_Thigh = Angle(2,-15,0),
		R_Calf = Angle(0,-10,0), L_Calf = Angle(0,-10,0),
		R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0),
		R_UpperArm = Angle(15,25,25), L_UpperArm = Angle(-15,-15,-15),
		R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(0,0,0),
		R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-25,-35),
	},
	[3] = {
		Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0),
		R_Thigh = Angle(0,-35,0), L_Thigh = Angle(2,-35,0),
		R_Calf = Angle(0,15,0), L_Calf = Angle(0,15,0),
		R_Foot = Angle(-20,20,0), L_Foot = Angle(20,20,0),
		R_UpperArm = Angle(25,-25,-15), L_UpperArm = Angle(-25,-25,-15),
		R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(5,-10,0),
		R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-40,-35),
	},
	[4] = {
		Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0),
		R_Thigh = Angle(0,-35,0), L_Thigh = Angle(2,-35,0),
		R_Calf = Angle(0,15,0), L_Calf = Angle(0,15,0),
		R_Foot = Angle(-20,20,0), L_Foot = Angle(20,20,0),
		R_UpperArm = Angle(40,65,50), L_UpperArm = Angle(-35,-15,-15),
		R_Forearm = Angle(-15,40,0), L_Forearm = Angle(5,-10,0),
		R_Hand = Angle(5,-20,90), L_Hand = Angle(0,-20,-40),
	},
}

-- conducteur sans les bras : sur les Willys CoD a volant fixe, les mains sont posees sur la jante par cinematique inverse
-- (T.Volants de client/lbdh_vehicules_tireur.lua) ; les angles LVS des bras les envoyaient a cote du volant (vu le 15/10)
local CONDUCTEUR_JAMBES = {}
for nom, ang in pairs(WILLYS[1]) do
	if not (nom:find("Arm") or nom:find("Hand")) then CONDUCTEUR_JAMBES[nom] = ang end
end

-- classe simfphys -> { [pPodIndex] = pose }
P.Classes = {
	-- Jeep (modele Willys CoD) : conducteur, passager avant, banquette arriere droite, banquette arriere gauche
	sim_fphys_jeep_uscod = { [1] = CONDUCTEUR_JAMBES, [2] = WILLYS[2], [3] = WILLYS[3], [4] = WILLYS[4] },
	-- Jeep armee : conducteur, passager avant (place 3), passage de roue arriere (place 4) ; le tireur (place 2) est
	-- pose par lbdh_vehicules_tireur.lua
	lbdh_willys_cod_m1919 = { [1] = CONDUCTEUR_JAMBES, [3] = WILLYS[2], [4] = WILLYS[3] },
	-- Jeep ambulance : conducteur et passager avant (les blesses allonges sur les brancards gardent leur posture)
	lbdh_willys_cod_medic = { [1] = CONDUCTEUR_JAMBES, [2] = WILLYS[2] },
}

if CLIENT then return end

local function Remettre(ply)
	local os = ply.LBDH_PoseOs
	if not os then return end
	ply.LBDH_PoseOs = nil
	for id in pairs(os) do
		ply:ManipulateBoneAngles(id, Angle(0, 0, 0))
	end
end

local function Poser(ply, pose)
	Remettre(ply)
	local os = {}
	for nom, ang in pairs(pose) do
		local id = ply:LookupBone(B .. nom)
		if id then
			ply:ManipulateBoneAngles(id, ang)
			os[id] = true
		end
	end
	ply.LBDH_PoseOs = os
end

hook.Add("PlayerEnteredVehicle", "lbdh_vehicules_poses", function(ply, pod)
	local veh = IsValid(pod) and pod:GetParent()
	if not IsValid(veh) or not veh.GetSpawn_List then return end
	local cfg = P.Classes[veh:GetSpawn_List()]
	if not cfg then return end
	-- pPodIndex est pose par simfphys a la creation des sieges ; le conducteur n'en a pas toujours un
	local index = (veh.GetDriverSeat and veh:GetDriverSeat() == pod) and 1 or pod:GetNWInt("pPodIndex", -1)
	local pose = cfg[index]
	if pose then Poser(ply, pose) end
end)

hook.Add("PlayerLeaveVehicle", "lbdh_vehicules_poses", Remettre)
hook.Add("PlayerSpawn", "lbdh_vehicules_poses", Remettre)
hook.Add("PlayerDeath", "lbdh_vehicules_poses", Remettre)

