-- oink.industries
-- lua source: addons/lbdh_lvs_patch/lua/autorun/lvs_vitesse_rotation.lua
-- Vitesse de rotation des tourelles LVS (DCA fixes et tout vehicule LVS a tourelle).
-- Fichier separe du Workshop : jamais ecrase par les mises a jour des addons LVS.
--
-- LVS fait tourner la tourelle vers le point vise a vitesse constante
-- (lvs_tank_wheeldrive/modules/sh_turret.lua, ENT:AimTurret) :
--
--     local AimRate = EntTable.TurretAimRate * FrameTime()
--     Pitch = math.ApproachAngle( self:GetTurretPitch(), AimAngles.p, AimRate )
--     Yaw   = math.ApproachAngle( self:GetTurretYaw(),   AimAngles.y, AimRate )
--
-- TurretAimRate est donc une vitesse en degres par seconde, la meme en site et en
-- gisement. Valeurs du pack : Flak 18 a 12.5, Bofors L60 a 24.5 -- un demi-tour de
-- 180 degres demandait 14 secondes au 88, de quoi laisser passer trois avions.
--
-- PARTAGE, PAS SERVEUR : AimTurret tourne sur les deux realms. Le client rejoue le
-- meme calcul pour orienter le modele entre deux paquets ; patcher le serveur seul
-- ferait sauter la tourelle a chaque correction reseau.

AddCSLuaFile()

-- Multiplicateur applique a la valeur d'ORIGINE de chaque classe. On garde les
-- ecarts voulus par le pack (le 88 reste plus lourd a manoeuvrer que le Bofors),
-- on ne fait que resserrer l'echelle.
--   1.5 -> Flak 18 : 12.5 -> 18.75 deg/s (180 deg en 9.6 s au lieu de 14.4 s)
--          Bofors  : 24.5 -> 36.75 deg/s (180 deg en 4.9 s au lieu de 7.3 s)
local MULT = 1.5

-- Toutes les classes LVS a tourelle, pas seulement la DCA : TurretAimRate n'existe
-- que sur les entites qui incluent le module de tourelle, la liste se deduit donc
-- toute seule et suit les packs ajoutes plus tard.
LBDH_LVS_TurretRate = LBDH_LVS_TurretRate or {}
LBDH_LVS_TurretRate.Stock = LBDH_LVS_TurretRate.Stock or {}

local Stock = LBDH_LVS_TurretRate.Stock

-- Idempotent : on recalcule toujours depuis la valeur d'origine memorisee au
-- premier passage, jamais depuis la valeur deja multipliee. Un lua refresh ou un
-- second appel ne composent donc pas les multiplicateurs.
local function ApplyPatch()
	local patched = 0

	for class in pairs(scripted_ents.GetList()) do
		local stored = scripted_ents.GetStored(class)
		local t = stored and stored.t or nil

		if t and isnumber(t.TurretAimRate) then
			if Stock[class] == nil then Stock[class] = t.TurretAimRate end

			t.TurretAimRate = Stock[class] * MULT
			patched = patched + 1
		end
	end

	-- Vehicules deja poses (lua refresh en cours de partie) : leur table d'instance
	-- porte sa propre copie du champ, la table de classe corrigee ci-dessus ne les
	-- rattrape pas.
	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) and isnumber(ent.TurretAimRate) then
			local wanted = Stock[ent:GetClass()]

			if wanted then ent.TurretAimRate = wanted * MULT end
		end
	end

	return patched
end

-- Les SENT du Workshop ne sont pas forcement enregistrees quand cet autorun passe :
-- on retente tant qu'on n'a rien trouve, puis on s'arrete.
local function TryApplyPatch(attempt)
	if ApplyPatch() > 0 then return end

	if attempt < 15 then
		timer.Simple(1, function() TryApplyPatch(attempt + 1) end)
	elseif SERVER then
		ErrorNoHalt("[lbdh_lvs_patch] aucune tourelle LVS trouvee, vitesse de rotation inchangee\n")
	end
end

hook.Add("InitPostEntity", "lbdh_lvs_vitesse_rotation", function()
	TryApplyPatch(1)
end)

TryApplyPatch(1)

