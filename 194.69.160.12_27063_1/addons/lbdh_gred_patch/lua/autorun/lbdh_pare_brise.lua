-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/lbdh_pare_brise.lua
-- Pare-brise rabattu par le conducteur (04/11 soir, retour du serveur de test : « permettre a tous les vehicules qui
-- peuvent baisser le pare-brise en customisation de le baisser avec une option "appuyer sur O pour baisser le pare-brise"
-- en tant que conducteur »). Memes bodygroups que le parc automobile (sh_parc_pieces) : 0 = releve, 1 = rabattu.
--   panpito (serie_goh2.py, REPLIS) : « pare_brise_rabat » sur tous les modeles qui ont un pare-brise ;
--   Willys CoD (Vehicule LBDH) : « pare_brise » / « windshield ».
if SERVER then AddCSLuaFile() end

local TOUCHE = KEY_O
local PAR_MODELE = {
	["models/lbdh/vehicules/willys_cod_base.mdl"] = "pare_brise",
	["models/lbdh/vehicules/willys_cod_m1919.mdl"] = "pare_brise",
	["models/willys_cod.mdl"] = "windshield",
}

-- index du bodygroup du pare-brise rabattable du vehicule (nil s'il n'en a pas)
local function IndexPareBrise(veh)
	if veh.LBDH_PareBrise ~= nil then return veh.LBDH_PareBrise or nil end
	local nom = PAR_MODELE[string.lower(veh:GetModel() or "")] or "pare_brise_rabat"
	local i = veh:FindBodygroupByName(nom)
	if i and i >= 0 and veh:GetBodygroupCount(i) >= 2 then
		veh.LBDH_PareBrise = i
		return i
	end
	veh.LBDH_PareBrise = false
	return nil
end

local function VehiculeConduit(ply)
	if not (IsValid(ply) and ply:InVehicle() and ply.IsDrivingSimfphys and ply:IsDrivingSimfphys()) then return nil end
	local veh = ply:GetSimfphys()
	return IsValid(veh) and veh or nil
end

if SERVER then
	local dernier = {}
	hook.Add("PlayerButtonDown", "lbdh_pare_brise", function(ply, touche)
		if touche ~= TOUCHE then return end
		local veh = VehiculeConduit(ply)
		if not veh then return end
		local i = IndexPareBrise(veh)
		if not i then return end
		if dernier[ply] and CurTime() - dernier[ply] < 0.6 then return end
		dernier[ply] = CurTime()
		veh:SetBodygroup(i, veh:GetBodygroup(i) == 0 and 1 or 0)
		veh:EmitSound("doors/door_metal_thin_close2.wav", 60, 115, 0.6)
	end)
	hook.Add("PlayerDisconnected", "lbdh_pare_brise", function(ply) dernier[ply] = nil end)
	return
end

-- rappel en bas de l'ecran pour le conducteur d'un vehicule qui en a un
hook.Add("HUDPaint", "lbdh_pare_brise", function()
	local veh = VehiculeConduit(LocalPlayer())
	if not veh then return end
	local i = IndexPareBrise(veh)
	if not i then return end
	local txt = veh:GetBodygroup(i) == 0 and "O : rabattre le pare-brise" or "O : relever le pare-brise"
	draw.SimpleTextOutlined(txt, "DermaDefaultBold", ScrW() * 0.5, ScrH() - 28, Color(235, 230, 215, 200),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(0, 0, 0, 160))
end)

