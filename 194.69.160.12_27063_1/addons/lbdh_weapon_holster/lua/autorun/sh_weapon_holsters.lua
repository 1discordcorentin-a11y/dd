-- oink.industries
-- lua source: addons/lbdh_weapon_holster/lua/autorun/sh_weapon_holsters.lua
--[[
	Weapon Holsters - version LBDH
	Basé sur "Weapon Holsters with editor" de Polyester Duck
	(https://steamcommunity.com/profiles/76561198057599363)

	Réécrit pour La Bataille des Haies :
	- support natif de la base ARC9 (viewmodel c_* utilisé comme modèle monde,
	  détection automatique de toutes les armes ARC9 installées)
	- optimisé pour un serveur peuplé (scan throttlé, cache des bones,
	  distance d'affichage, envoi réseau compressé)
]]

WepHolster = WepHolster or {}

-- Une convar RÉPLIQUÉE se crée UNIQUEMENT sur le serveur : le moteur la pousse
-- ensuite à tous les clients, où GetConVar() la retrouve normalement.
-- Ce fichier étant un autorun partagé, l'appel tournait aussi côté client et y
-- fabriquait une convar CLIENTE du même nom, archivée dans le config du joueur.
-- Elle masquait la valeur du serveur : un client qui l'avait à 0 (héritage de
-- l'ancien addon Weapon Holsters, même nom de convar) n'affichait plus jamais
-- aucune arme rengainée, quoi qu'ait le serveur.
-- Pas de FCVAR_ARCHIVE non plus. C'est cette persistance invisible qui a coupé
-- l'addon pendant des jours : cfg/server.vdf (réécrit tout seul par le moteur à
-- l'extinction) gardait un "sv_weapon_holsters" "0" hérité de l'ancien addon et
-- le réappliquait à chaque démarrage, annulant en silence tout passage à 1 fait
-- en jeu. Sans ARCHIVE, la valeur repart du défaut (1) à chaque démarrage.
-- Pour couper durablement : mettre la ligne dans cfg/server.cfg, où elle est
-- visible et versionnée.
if SERVER then
	CreateConVar("sv_weapon_holsters", "1", {FCVAR_REPLICATED}, "Active les holsters d'armes (côté serveur ; pour couper durablement, ligne dans cfg/server.cfg)")
	CreateConVar("sv_weapon_holsters_auto_arc9", "1", {FCVAR_REPLICATED}, "Génère automatiquement un holster pour chaque arme ARC9 installée")
end

-- Armes HL2 (gardées pour le sandbox / compat éditeur)
WepHolster.HL2Weps = {
	["weapon_pistol"] = "Pistol",
	["weapon_357"] = "357",
	["weapon_frag"] = "Frag Grenade",
	["weapon_crowbar"] = "Crowbar",
	["weapon_shotgun"] = "Shotgun",
	["weapon_rpg"] = "RPG Launcher",
	["weapon_smg1"] = "SMG",
	["weapon_ar2"] = "AR2",
	["weapon_crossbow"] = "Crossbow",
}

-- Positions de départ par famille d'arme (ajustables en jeu via weapon_holsters_editor,
-- puis copier/coller la position d'une arme à l'autre).
WepHolster.Presets = {
	pistol   = {Bone = "ValveBiped.Bip01_Pelvis",     Pos = Vector(0, -8, 0),  Ang = Angle(0, 90, 0)},
	grenade  = {Bone = "ValveBiped.Bip01_Pelvis",     Pos = Vector(3, -5, 6),  Ang = Angle(-95, 0, 0)},
	longgun  = {Bone = "ValveBiped.Bip01_R_Clavicle", Pos = Vector(13, 4, 5),  Ang = Angle(90, 0, 100)},
	launcher = {Bone = "ValveBiped.Bip01_L_Clavicle", Pos = Vector(-16, 5, 0), Ang = Angle(90, 90, 90)},
}

-- SWEP.Class (ARC9) -> preset ; tout ce qui n'est pas listé = longgun (dos)
WepHolster.ClassToPreset = {
	["Pistol"] = "pistol",
	["Grenade"] = "grenade",
	["Anti-Tank Launcher"] = "launcher",
	["Rocket Launcher"] = "launcher",
}

-- Modèle monde réel d'une arme : les armes ARC9 du serveur utilisent un
-- WorldModel placeholder (w_rif_ak47) et affichent en réalité leur viewmodel
-- (MirrorVMWM). C'est donc le viewmodel qu'il faut poser sur le holster.
-- Même ordre de préférence qu'ARC9 lui-même (arc9_base/cl_model.lua) :
-- WorldModelMirror s'il est fourni, sinon le viewmodel.
-- Fonctionne avec une entité arme OU une table SWEP (weapons.Get).
local function validModel(path)
	return isstring(path) and path ~= ""
end

function WepHolster.GetWeaponModel(wep)
	if wep.ARC9 then
		if wep.MirrorVMWM then
			if validModel(wep.WorldModelMirror) then
				return wep.WorldModelMirror
			end

			if validModel(wep.ViewModel) then
				return wep.ViewModel
			end
		end

		return wep.WorldModel
	end

	if isfunction(wep.GetWeaponWorldModel) then
		return wep:GetWeaponWorldModel()
	end

	return wep.WorldModel
end

