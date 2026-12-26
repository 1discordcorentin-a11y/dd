-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_blindage_chars.lua
-- Blindage des chars du LBDH TANK PACK (Workshop 3751616924), corrige sans republier le pack.
--
-- Gredwitch lit le blindage a chaque impact dans gred.simfphys[<char>].Armour.GetArmourThickness
-- (gred.GetImpactInfo). On remplace cette fonction : l'effet est immediat, y compris sur les chars
-- deja poses. Fichier partage pour que l'inspecteur de chars (client) montre les memes valeurs.
--
-- Mesure au banc (srcds local, vrais obus de 90 mm M82 APCBC, 100 m, de face) avant correctif :
--   * Tigre : TOUTE la face de tourelle comptait 200 mm -> jamais percee, alors que le 90 mm perce
--     ~178 mm. Le viseur du pilote et la mitrailleuse de caisse comptaient 187 a 237 mm sur des zones
--     trois fois plus grandes que les vraies pieces : pres de la moitie de la plaque avant.
--   * Panzer IV H : faute de frappe du pack (tr.LocalHitpos au lieu de tr.LocalHitPos) -> erreur Lua
--     a chaque obus sur le haut du masque de canon.
--   * Panther : glacis de 80 mm = ~197 mm effectifs contre le 90 mm (table de pente APCBC a 55 deg)
--     -> increvable de face. Choix d'equilibrage (valeur du pack historique) : voir plus bas.
-- Le reste des valeurs du pack n'est pas touche.

if SERVER then AddCSLuaFile() end

local BLINDAGE = {}

-- Panzerkampfwagen VI Ausf. E Tiger. Repere de la caisse : x vers l'avant, z depuis le sol.
BLINDAGE["gred_simfphys_tigere"] = function(vehicle, tr)
	local p = tr.LocalHitPos
	local face, dessus = tr.YawSideDetection, tr.PitchSideDetection == GRED_TANK_TOP

	if p.z > 75 then
		tr.TurretHit = true

		if dessus then
			tr.ArmourThicknessKE = 40
		elseif face == GRED_TANK_FRONT and p.z > 80 then
			-- Face de tourelle : 100 mm de plaque + masque de canon. Le pack mettait 200 mm partout.
			tr.ArmourThicknessKE = 120
		else
			tr.ArmourThicknessKE = 82
		end
	elseif dessus then
		if p.x > 70 then
			tr.ArmourThicknessKE = 62
		elseif p.x > 50 then
			tr.ArmourThicknessKE = 102
		else
			tr.ArmourThicknessKE = 26
		end
	elseif face == GRED_TANK_FRONT then
		if p.x > 100 then
			tr.ArmourThicknessKE = 122
		elseif p.z > 61 and p.z < 64 and p.y > 15 and p.y < 30 then
			tr.ArmourThicknessKE = 1 -- fente du viseur : point faible du pack, garde
		elseif p.z >= 64 and p.z < 70 and p.y > 15 and p.y < 30 then
			tr.ArmourThicknessKE = 150 -- bloc du viseur du pilote (pack : 205, plus 187/237 autour)
		elseif p.z > 60 and p.z < 69 and p.y > -29 and p.y < -19 then
			tr.ArmourThicknessKE = 150 -- rotule de mitrailleuse (pack : 202 sur une zone deux fois plus grande)
		elseif p.x > 70 then
			tr.ArmourThicknessKE = 122
		else
			tr.ArmourThicknessKE = 102
		end
	elseif face == GRED_TANK_REAR and ((p.z > 34 and (p.y < 26 and p.y > 6) or (p.y < -6 and p.y > -26)) or (p.z > 55 and p.z < 62 and p.y < -30)) then
		tr.ArmourThicknessKE = 87
	else
		tr.ArmourThicknessKE = 82
	end

	tr.ArmourThicknessCHEMICAL = tr.ArmourThicknessKE
	return tr
end

-- Pz.Kpfw. IV Ausf. H (custom) : fonction du pack gardee, sauf la branche qui plantait
-- (face avant de tourelle, y -7..11, z 89..96). On y reproduit ce que le pack voulait faire.
-- Enveloppes : on garde la fonction du pack (orig) et on ne corrige qu'une zone.
local ENVELOPPES = {}

ENVELOPPES["gred_simfphys_pzkpfw_iv_h_custom"] = function(orig)
	return function(vehicle, tr)
		local p = tr.LocalHitPos
		local dessusArriere = tr.PitchSideDetection == GRED_TANK_TOP and p.x < 4
		if p.z >= 89 and p.z < 96 and p.y > -7 and p.y < 11 and not dessusArriere
			and tr.YawSideDetection == GRED_TANK_FRONT then
			tr.TurretHit = true
			if p.x > 5 and p.x < 60 then
				tr.ArmourThicknessKE, tr.ArmourThicknessCHEMICAL = 430, 690
			elseif p.x < -24 then
				tr.ArmourThicknessKE, tr.ArmourThicknessCHEMICAL = 30, 285
			else
				tr.ArmourThicknessKE, tr.ArmourThicknessCHEMICAL = 35, 70
			end
			return tr
		end
		return orig(vehicle, tr)
	end
end

-- Panzerkampfwagen V Ausf. G Panther : glacis ramene de 80 a 68 mm (choix d'equilibrage).
-- Effectif APCBC (table de pente a 55 deg) : 90 mm 197 -> 161 (perce ~178 : passe de face),
-- 76 mm 205 -> 168 (perce ~152 : ne passe toujours pas). Mesure au banc, 90 mm : glacis 0/34 -> 31/31
-- de face ; angle a 30 deg, il perce encore mais ricoche plus souvent (13 tirs sur 56).
ENVELOPPES["gred_simfphys_pantherg"] = function(orig)
	return function(vehicle, tr)
		tr = orig(vehicle, tr)
		if not tr.TurretHit and tr.PitchSideDetection == GRED_TANK_TOP and tr.LocalHitPos.x > 50 then
			tr.ArmourThicknessKE = 68
			tr.ArmourThicknessCHEMICAL = 68
		end
		return tr
	end
end

local function Apply()
	if not (gred and istable(gred.simfphys)) then return false end
	local done = true

	for name, fn in pairs(BLINDAGE) do
		local def = gred.simfphys[name]
		if def and def.Armour then
			def.Armour.GetArmourThickness = fn
		else
			done = false
		end
	end

	for name, wrap in pairs(ENVELOPPES) do
		local def = gred.simfphys[name]
		if def and def.Armour and def.Armour.GetArmourThickness then
			-- LBDH_Orig garde la fonction du pack : un rechargement ne l'enveloppe pas deux fois
			def.Armour.LBDH_Orig = def.Armour.LBDH_Orig or def.Armour.GetArmourThickness
			def.Armour.GetArmourThickness = wrap(def.Armour.LBDH_Orig)
		else
			done = false
		end
	end

	return done
end

-- Le pack se charge apres nous (ordre alphabetique des autorun) : on attend ses definitions.
local function TryApply(attempt)
	if Apply() then
		print("[lbdh_gred_patch] blindage corrige : Tigre, Panther, Panzer IV H")
		return
	end
	if attempt < 30 then
		timer.Simple(1, function() TryApply(attempt + 1) end)
	else
		print("[lbdh_gred_patch] blindage : definitions du pack introuvables, rien de change")
	end
end

TryApply(1)

