-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_effets.lua
-- Effets des vehicules Panpito (genere par panpito/serie_panpito2.py) : portes animees quand on monte ou
-- descend (sequences porte_conducteur / porte_arriere importees de Panpito), douilles ejectees par les MG (une sur deux).
if CLIENT then return end

-- 05/11 (reste du test : « la porte conducteur s'ouvre deux fois ») : sur 28 vehicules l'animation GoH (doorleft.anm,
-- open_back.anm du Maultier) est DEJA un aller-retour (fermee, ouverte, fermee) ; la sequence la jouait puis la rejouait a
-- l'envers apres une pause. Pour ceux-la on s'arrete a la fin du premier passage (nombre d'images GoH a 30 i/s).
local UN_PASSAGE = {
	blitz3_6 = { porte_conducteur = 100 },
	blitz3_6_art_ammo = { porte_conducteur = 100 },
	blitz3_6_flak30 = { porte_conducteur = 100 },
	blitz3_6_fuel = { porte_conducteur = 100 },
	blitz3_6_radio = { porte_conducteur = 100 },
	blitz3_6_sanitaire = { porte_conducteur = 100 },
	cckw = { porte_conducteur = 90 },
	cckw_engineer = { porte_conducteur = 90 },
	cckw_engineer_late = { porte_conducteur = 90 },
	m13_mgmc = { porte_conducteur = 100 },
	m15a1_cgmc = { porte_conducteur = 100 },
	m16_mgmc = { porte_conducteur = 100 },
	m21_mortar_carrier = { porte_conducteur = 100 },
	m2_halftrack = { porte_conducteur = 100 },
	m3_ambulance = { porte_conducteur = 100 },
	m3_gmc = { porte_conducteur = 100 },
	m3_halftrack = { porte_conducteur = 100 },
	m3a1_commander = { porte_conducteur = 101 },
	m3a1_gmc = { porte_conducteur = 100 },
	m3a1_halftrack = { porte_conducteur = 100 },
	m3a1_scout = { porte_conducteur = 101 },
	m3a1_transport = { porte_conducteur = 101 },
	m4a1_mortar_carrier = { porte_conducteur = 100 },
	opel_maultier = { porte_conducteur = 100, porte_arriere = 100 },
	sdkfz222a = { porte_conducteur = 41 },
	t19_hmc = { porte_conducteur = 100 },
}

local function LancerPorte(veh, seq)
	local id = veh:LookupSequence(seq)
	if not id or id < 0 then return end
	veh:ResetSequence(id)
	veh:SetCycle(0)
	veh:SetPlaybackRate(1)
	local nom = string.gsub(veh.GetSpawn_List and veh:GetSpawn_List() or "", "^[%w]+_goh_", "")
	nom = string.gsub(nom, "^panpito_", "")
	local n = UN_PASSAGE[nom] and UN_PASSAGE[nom][seq]
	if not n then return end
	local jeton = (veh.LBDH_PorteJeton or 0) + 1
	veh.LBDH_PorteJeton = jeton
	local duree = veh:SequenceDuration(id)
	if duree and duree > 0 and n / 30 >= duree - 0.05 then return end   -- modele recompile : sequence deja courte
	timer.Simple(n / 30, function()
		if not IsValid(veh) or veh.LBDH_PorteJeton ~= jeton or veh:GetSequence() ~= id then return end
		veh:SetCycle(1)                     -- fin de la sequence = porte fermee, comme la fin du premier passage
		veh:SetPlaybackRate(0)
	end)
end

-- 01/11 (sa demande : « que les portes ne s'ouvrent pas quand on change de place dans le vehicule ») : une sortie est
-- jouee 0,2 s plus tard, seulement si le joueur n'est pas remonte dans le MEME vehicule entre-temps ; une entree qui
-- suit une sortie du meme vehicule de moins d'une seconde (changement de place) ne joue rien
local function JouerPorte(veh, pod, cond, arr, fond)
	local seq
	if veh.GetDriverSeat and veh:GetDriverSeat() == pod then
		seq = cond
	elseif fond and fond[pod:GetNWInt("pPodIndex", -1)] then
		seq = arr
	end
	if not seq then return end
	LancerPorte(veh, seq)
end

function Panpito_Porte(pod, classe, cond, arr, fond, ply, sortie)
	local veh = IsValid(pod) and pod:GetParent()
	if not (IsValid(veh) and veh.GetSpawn_List and veh:GetSpawn_List() == classe) then return end
	if IsValid(ply) then
		if sortie then
			ply.LBDH_PorteVeh, ply.LBDH_PorteT = veh, CurTime()
			timer.Simple(0.2, function()
				if not (IsValid(ply) and IsValid(veh) and IsValid(pod)) then return end
				local v2 = ply:InVehicle() and ply:GetVehicle()
				if IsValid(v2) and v2:GetParent() == veh then return end          -- changement de place
				JouerPorte(veh, pod, cond, arr, fond)
			end)
			return
		end
		if ply.LBDH_PorteVeh == veh and ply.LBDH_PorteT and CurTime() - ply.LBDH_PorteT < 1.0 then
			ply.LBDH_PorteT = nil
			return                                                                  -- remonte dans le meme vehicule
		end
	end
	local seq
	if veh.GetDriverSeat and veh:GetDriverSeat() == pod then
		seq = cond
	elseif fond and fond[pod:GetNWInt("pPodIndex", -1)] then
		seq = arr
	end
	if not seq then return end
	LancerPorte(veh, seq)
end

function Panpito_Douille(veh, att)
	if not IsValid(veh) then return end
	veh.LBDH_Douilles = ((veh.LBDH_Douilles or 0) + 1) % 2
	if veh.LBDH_Douilles ~= 0 then return end
	local id = veh:LookupAttachment(att)
	local a = id and id > 0 and veh:GetAttachment(id)
	if not a then return end
	local ed = EffectData()
	ed:SetOrigin(a.Pos)
	ed:SetAngles(a.Ang)
	ed:SetEntity(veh)
	util.Effect("RifleShellEject", ed, true, true)
end

-- Lance-flammes (27/10 nuit, sa remarque : « la flamme ne sort pas du canon ») : la base Gredwitch pose la particule a
-- l'attache de bouche moins 30 u sur l'axe X du VEHICULE (ses chars tirent vers l'avant : 30 u dans le tube). Les
-- lance-flammes lateraux du 251/16 tirent sur le cote : la flamme partait 30 u a cote de la bouche. Replacee dans
-- l'axe du tube, dans le repere de l'attache a laquelle elle est accrochee.
-- 04/11 (« Sd.Kfz. 251/16 : on brule quand on tire avec le lance-flammes ») : 30 u en arriere de la bouche, la flamme
-- naissait aux poignees, dans le visage du tireur (le jet serveur, lui, ne le touche pas : verifie avec un bot) -> elle
-- part maintenant 4 u devant la bouche
local FLAMME_RECUL = -4
local function RecalerFlammes(veh)
	local n = 0
	for _, p in ipairs(ents.FindByClass("info_particle_system")) do
		if p:GetParent() == veh and p:GetParentAttachment() > 0 then
			p:SetLocalPos(Vector(-FLAMME_RECUL, 0, 0))
			p:SetLocalAngles(Angle(0, 0, 0))
			n = n + 1
		end
	end
	return n
end
hook.Add("simfphysOnSpawn", "panpito_flammes", function(veh)
	local cl = veh.GetSpawn_List and veh:GetSpawn_List()
	if not (cl and cl:sub(1, 8) == "panpito_") then return end
	local id = "panpito_flammes_" .. veh:EntIndex()
	-- les particules sont creees par l'initialisation Gredwitch, quelques instants apres l'apparition
	timer.Create(id, 0.5, 20, function()
		if not IsValid(veh) then timer.Remove(id) return end
		if RecalerFlammes(veh) > 0 then timer.Remove(id) end
	end)
end)

