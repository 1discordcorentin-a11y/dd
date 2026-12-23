-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/calc.lua
TFA.GUESS_NPC_WALKSPEED = 160

-- SUNSET PERF 22/12/2026 : fonctions du moteur appelees sans passer par le __index Lua de l'entite
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable
local CurTime = CurTime
local FrameTime = FrameTime
local IN_SPEED = IN_SPEED

-- Stat lue directement dans les valeurs finales de l'arme (voir LECTURE DIRECTE dans stat.lua), sinon GetStatL
local function Stat(self, self2, nom, defaut)
	local v = self2.SunsetStatsL[nom]
	if v ~= nil then return v end

	return self2.GetStatL(self, nom, defaut)
end

local function l_Lerp(t, a, b) return a + (b - a) * t end
local function l_mathMin(a, b) return (a < b) and a or b end
local function l_mathMax(a, b) return (a > b) and a or b end
local function l_ABS(a) return (a < 0) and -a or a end
local function l_mathClamp(t, a, b)
	if a > b then return b end

	if t > b then
		return b
	end

	if t < a then
		return a
	end

	return t
end

-- SUNSET PERF 24/09/2026 : ces approches exponentielles (variables reseau DT de
-- l'arme) ne se stabilisaient jamais en float32 (~850 ticks de variation apres
-- chaque sprint/marche/saut) -> arme renvoyee a tous les clients presque chaque
-- tick. On fixe la valeur sur la cible quand l'ecart est < 1e-3 (invisible).
local SUNSET_SNAP = 1e-3

local function l_mathApproach(a, b, delta)
	local r

	if a < b then
		r = l_mathMin(a + l_ABS(delta), b)
	else
		r = l_mathMax(a - l_ABS(delta), b)
	end

	if l_ABS(r - b) < SUNSET_SNAP then
		return b
	end

	return r
end

-- SUNSET PERF 24/09/2026 : meme principe pour les decroissances vers 0 (ViewPunch).
local function sunset_snap0(v)
	if l_ABS(v) < SUNSET_SNAP then
		return 0
	end

	return v
end

local sprint_cv = GetConVar("sv_tfa_sprint_enabled")
local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")

-- SUNSET PERF 29/10/2026 : TFA_IsWalking est maintenant un champ Lua pose par tfa_hooks.lua
-- (SetupMove, juste avant ce FinishMove). Le NW2 n'est relu que si le champ manque (NPC, ou
-- ancien tfa_hooks.lua pendant l'envoi a chaud) : meme valeur qu'avant dans tous les cas.
local function sunset_marche(ply)
	local marche = GetTable(ply).TFA_IsWalking

	if marche == nil then
		return ply:GetNW2Bool("TFA_IsWalking")
	end

	return marche
end

-- dit a tfa_hooks.lua qu'il peut arreter d'ecrire le NW2
TFA.SunsetMarcheChamp = true

-- SUNSET PERF 22/12/2026 : meme calcul, mais une variable deja a sa cible n'est plus recalculee, et les questions
-- posees au moteur (vitesse de course, au sol, touche) ne le sont que si la reponse peut changer le resultat :
-- la course n'est cherchee que touche SPEED enfoncee, la marche que si le joueur demande a avancer.
function SWEP:TFAFinishMove(ply, velocity, movedata)
	local ft = FrameTime()
	local self2 = GetTable(self)

	if CLIENT then
		self2.LastUnpredictedVelocity = velocity
	end

	-- SUNSET PERF 29/10/2026 : comme CalculateRatios : chaque variable reseau lue une fois,
	-- ecrite seulement si elle change (relue apres ecriture pour l'arrondi float).
	local cible = l_mathMin(l_ABS(velocity.z) / 500, 1)
	local ratio = self2.GetJumpRatio(self)

	if ratio ~= cible then
		local v = l_mathApproach(ratio, cible, (cible - ratio) * ft * 20)

		if v ~= ratio then
			self2.SetJumpRatio(self, v)
			ratio = self2.GetJumpRatio(self)
		end
	end

	self2.JumpRatio = ratio
	ratio = self2.GetCrouchingRatio(self)
	cible = self2.IsOwnerCrouching(self) and 1 or 0

	if ratio ~= cible then
		local v = l_mathApproach(ratio, cible, ft / self2.ToCrouchTime)

		if v ~= ratio then
			self2.SetCrouchingRatio(self, v)
			ratio = self2.GetCrouchingRatio(self)
		end
	end

	self2.CrouchingRatio = ratio

	local oldsprinting, oldwalking = self2.GetSprinting(self), self2.GetWalking(self)
	local vellen = velocity:Length2D()
	local spr = false

	--if TFA.Enum.ReloadStatus[status] then
	--  self:SetSprinting(false)
	--elseif sprint_cv:GetBool() and not self:GetStatL("AllowSprintAttack", false) and movedata then
	if movedata and movedata:KeyDown(IN_SPEED) and sprint_cv:GetBool() and not Stat(self, self2, "AllowSprintAttack", false) and ply:OnGround() then
		local speedmult = l_Lerp(self2.GetIronSightsProgress(self), sv_tfa_weapon_weight:GetBool() and Stat(self, self2, "RegularMoveSpeedMultiplier") or 1, Stat(self, self2, "AimingDownSightsSpeedMultiplier"))
		spr = vellen > ply:GetRunSpeed() * 0.6 * speedmult
	end

	if spr ~= oldsprinting then
		self2.SetSprinting(self, spr)
	end

	local customizing = self2.GetCustomizing(self)
	local walk = false

	if not spr and not customizing and vellen > 0 and sunset_marche(ply) then
		walk = vellen > ((ply:IsPlayer() and ply:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED) * (sv_tfa_weapon_weight:GetBool() and Stat(self, self2, "RegularMoveSpeedMultiplier", 1) or 1) * .75) and ply:OnGround()
	end

	if walk ~= oldwalking then
		self2.SetWalking(self, walk)
	end

	self2.walking_updated = oldwalking ~= walk
	self2.sprinting_updated = oldsprinting ~= spr

	if customizing and (self2.GetIronSights(self) or spr or not TFA.Enum.ReadyStatus[self2.GetStatus(self)]) then
		self2.ToggleCustomize(self)
		-- ToggleCustomize (et son NetworkVarNotify) peut toucher aux autres variables : relues
		spr = self2.GetSprinting(self)
		walk = self2.GetWalking(self)
	end

	local adstransitionspeed = (spr or walk) and 7.5 or 12.5

	cible = spr and 1 or 0
	ratio = self2.GetSprintProgress(self)

	if ratio ~= cible then
		local v = l_mathApproach(ratio, cible, (cible - ratio) * ft * adstransitionspeed)

		if v ~= ratio then
			self2.SetSprintProgress(self, v)
		end
	end

	cible = walk and 1 or 0
	ratio = self2.GetWalkProgress(self)

	if ratio ~= cible then
		local v = l_mathApproach(ratio, cible, (cible - ratio) * ft * adstransitionspeed)

		if v ~= ratio then
			self2.SetWalkProgress(self, v)
		end
	end

	-- SUNSET PERF 24/09/2026 : vitesse arrondie a l'unite (ecart < 0,5 u/s sur ~100-250,
	-- sans effet sur la precision) -> la variable reseau ne change plus a chaque tick.
	-- SUNSET PERF 29/10/2026 : capture du 28/10 : LastVelocity faisait encore ~56 mises a jour/s
	-- recues par chaque joueur (armes des autres). Elle n'est lue que par CalculateConeRecoil,
	-- pour le tireur lui-meme (serveur et prediction) : champ Lua, la variable reseau n'est plus
	-- ecrite. Voir sunset_vitesse plus bas.
	self2.SunsetVitesse = math.floor(vellen + 0.5)
	self2.SunsetVitesseT = CurTime()
	self2.SunsetVitesseN = GetTable(ply).TFA_NumCommande
end

local sp = game.SinglePlayer()
local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

-- SUNSET PERF 22/12/2026 : une valeur deja a sa cible n'est plus recalculee (l'approche rendait la meme valeur), et le
-- recul deja retombe a zero non plus : arme au repos, il ne reste que des lectures.
function SWEP:CalculateRatios()
	local owent = ENTITY.GetOwner(self)
	--if not IsValid(owent) or not owent:IsPlayer() then return end
	if not IsValid(owent) then return end

	local self2 = GetTable(self)

	if self2.ratios_calc == nil then
		self2.ratios_calc = true
	end

	local ft = FrameTime()

	if ft <= 0 then return end

	local is = self2.GetIronSights(self)
	local spr = self2.GetSprinting(self)

	local ist = is and 1 or 0
	local sprt = spr and 1 or 0

	if not owent:IsPlayer() then
		self2.TFAFinishMove(self, owent, owent:GetVelocity())
	end

	-- SUNSET PERF 29/10/2026 : capture du 29/10 midi : ~50 us par arme et par tick, surtout les
	-- variables reseau relues 2-3 fois et reecrites a chaque tick avec la meme valeur (arme au
	-- repos : toutes deja a leur cible). Chaque variable est lue une fois, et n'est ecrite que si
	-- la nouvelle valeur differe : une ecriture identique ne change rien (ni reseau ni valeur, et
	-- aucun NetworkVarNotify sur ces variables). Apres une ecriture, relue (arrondi float) comme
	-- l'original. Meme calcul serveur et joueur (prediction).
	local spreadratio = self2.GetSpreadRatio(self)
	local spreadmax = Stat(self, self2, "Primary.SpreadMultiplierMax")
	local v

	if spreadratio ~= 1 or (spreadmax or 1) < 1 then
		local lastshoottime = self2.GetLastGunFire(self, -1)

		if lastshoottime < 0 or CurTime() >= (lastshoottime + Stat(self, self2, "Primary.SpreadRecoveryDelay")) then
			v = l_mathClamp(spreadratio - Stat(self, self2, "Primary.SpreadRecovery") * ft, 1, spreadmax)

			if v ~= spreadratio then
				self2.SetSpreadRatio(self, v)
				spreadratio = self2.GetSpreadRatio(self)
			end
		end
	end

	local isprogress = self2.GetIronSightsProgress(self)

	if isprogress ~= ist then
		local adstransitionspeed

		if is then
			adstransitionspeed = 12.5 / (Stat(self, self2, "IronSightTime") / 0.3)
		elseif spr or self2.GetWalking(self) then
			adstransitionspeed = 7.5
		else
			adstransitionspeed = 12.5
		end

		adstransitionspeed = l_mathMin(adstransitionspeed, 1000)
		v = l_mathApproach(isprogress, ist, (ist - isprogress) * ft * adstransitionspeed)

		if v ~= isprogress then
			self2.SetIronSightsProgress(self, v)
			isprogress = self2.GetIronSightsProgress(self)
		end
	end

	local sprintprogress = self2.GetSprintProgress(self)
	local holsterprogress = self2.GetProceduralHolsterProgress(self)

	if holsterprogress ~= sprt then
		v = l_mathApproach(holsterprogress, sprt, (sprt - sprintprogress) * ft * self2.ProceduralHolsterTime * 15)

		if v ~= holsterprogress then
			self2.SetProceduralHolsterProgress(self, v)
			holsterprogress = self2.GetProceduralHolsterProgress(self)
		end
	end

	local inspectprogress = self2.GetInspectingProgress(self)
	local inspectt = self2.GetCustomizing(self) and 1 or 0

	if inspectprogress ~= inspectt then
		v = l_mathApproach(inspectprogress, inspectt, (inspectt - inspectprogress) * ft * 10)

		if v ~= inspectprogress then
			self2.SetInspectingProgress(self, v)
			inspectprogress = self2.GetInspectingProgress(self)
		end
	end

	if self2.GetRecoilThink(self) then
		local time = CurTime()

		if self2.GetRecoilLoop(self) then
			-- loop or after loop

			if self2.GetRecoilLoopWait(self) < time then
				self2.SetRecoilOutProgress(self, l_mathMin(1, self2.GetRecoilOutProgress(self) + ft / self2.Primary_TFA.RecoilLUT["out"].cooldown_speed))

				if self2.GetRecoilOutProgress(self) == 1 then
					self2.SetRecoilThink(self, false)
					self2.SetRecoilLoop(self, false)
					self2.SetRecoilLoopProgress(self, 0)
					self2.SetRecoilInProgress(self, 0)
					self2.SetRecoilOutProgress(self, 0)
				end
			end
		else
			-- IN only

			if self2.GetRecoilInWait(self) < time then
				self2.SetRecoilInProgress(self, l_mathMax(0, self2.GetRecoilInProgress(self) - ft / self2.Primary_TFA.RecoilLUT["in"].cooldown_speed))

				if self2.GetRecoilInProgress(self) == 0 then
					self2.SetRecoilThink(self, false)
				end
			end
		end
	end

	local build = self2.GetViewPunchBuild(self)
	local punchp = self2.GetViewPunchP(self)
	local punchy = self2.GetViewPunchY(self)

	if (build ~= 0 or punchp ~= 0 or punchy ~= 0) and not sv_tfa_recoil_legacy:GetBool() then
		ft = l_mathClamp(ft, 0, 1)
		-- SUNSET PERF 24/09/2026 : sunset_snap0 = fixe a 0 sous 1e-3 (voir en haut du fichier).
		v = sunset_snap0(l_mathMax(0, build - build * ft))

		if v ~= build then
			self2.SetViewPunchBuild(self, v)
			build = self2.GetViewPunchBuild(self)
		end

		build = l_mathMax(0, 4.5 - build)
		ft = ft * build * build

		v = sunset_snap0(punchp - punchp * ft)

		if v ~= punchp then
			self2.SetViewPunchP(self, v)
		end

		v = sunset_snap0(punchy - punchy * ft)

		if v ~= punchy then
			self2.SetViewPunchY(self, v)
		end
	end

	self2.SpreadRatio = spreadratio
	self2.IronSightsProgress = isprogress
	self2.SprintProgress = sprintprogress
	self2.WalkProgress = self2.GetWalkProgress(self)
	self2.ProceduralHolsterProgress = holsterprogress
	self2.InspectingProgress = inspectprogress

	if sp and CLIENT then
		self2.Inspecting = self2.GetCustomizing(self) --compatibility
	end

	self2.CLIronSightsProgress = isprogress --compatibility
end

SWEP.Primary.IronRecoilMultiplier = 0.5 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchRecoilMultiplier = 0.65 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.JumpRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.WallRecoilMultiplier = 1.1 --Multiply recoil by this factor when we're changing state e.g. not completely ironsighted.  This is proportional, not inversely.
SWEP.ChangeStateRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.5 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
SWEP.ChangeStateAccuracyMultiplier = 1.5 --Less is more.  A change of state is when we're in the progress of doing something, like crouching or ironsighting.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.JumpAccuracyMultiplier = 2 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.WalkAccuracyMultiplier = 1.35 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.ToCrouchTime = 0.25

-- SUNSET PERF 29/10/2026 : valeur qu'aurait la variable reseau LastVelocity.
-- - champ pose par TFAFinishMove dans cette commande (meme TFA_NumCommande, voir tfa_hooks.lua)
--   ou dans une commande precedente (heure plus ancienne) : c'est elle ;
-- - sinon le client rejoue sa prediction et TFAFinishMove n'a pas encore tourne pour cette
--   commande : la variable reseau aurait ete remise a la valeur du serveur (vitesse de la
--   commande precedente), qui est aussi la vitesse du joueur remise par le serveur a ce moment ;
-- - jamais pose (arme pas encore tenue depuis l'envoi) : la variable reseau, comme avant.
local function sunset_vitesse(self, self2, owner)
	local t = self2.SunsetVitesseT

	if t == nil then
		return self2.GetLastVelocity(self)
	elseif t < CurTime() or self2.SunsetVitesseN == GetTable(owner).TFA_NumCommande then
		return self2.SunsetVitesse
	end

	return math.floor(owner:GetVelocity():Length2D() + 0.5)
end

local mult_cvar = GetConVar("sv_tfa_spread_multiplier")
local rec_cvar = GetConVar("sv_tfa_recoil_multiplier")
local dynacc_cvar = GetConVar("sv_tfa_dynamicaccuracy")
local ccon, crec

SWEP.JumpRatio = 0

function SWEP:GetBaseSpread()
	local self2 = GetTable(self)

	return self2.GetStatL(self, "Primary.Spread") or self2.GetStatL(self, "Primary.Accuracy")
end

function SWEP:GetBaseRecoil()
	return GetTable(self).GetStatL(self, "Primary.Recoil")
end

-- SUNSET PERF 22/12/2026 : meme calcul (tir sur le serveur, tir et viseur a l'ecran chez le joueur) ; stats lues
-- directement, chaque variable de l'arme et le proprietaire lus une seule fois.
function SWEP:CalculateConeRecoil()
	local self2 = GetTable(self)
	local isr = self2.GetIronSightsProgress(self)
	local dynacc = dynacc_cvar:GetBool() and Stat(self, self2, "Primary.NumShots") <= 1

	local acv = self2.GetBaseSpread(self)
	local recbase = self2.GetBaseRecoil(self)
	local recv = recbase * 5
	local ironacc = self2.GetStatL(self, "Primary.IronAccuracy")
	local ironrec = Stat(self, self2, "Primary.IronRecoilMultiplier")

	if dynacc then
		local isr_1 = l_mathClamp(isr * 2, 0, 1)
		local isr_2 = l_mathClamp((isr - 0.5) * 2, 0, 1)
		local chacc = Stat(self, self2, "ChangeStateAccuracyMultiplier")
		local chrec = Stat(self, self2, "ChangeStateRecoilMultiplier")

		ccon = l_Lerp(isr_2, l_Lerp(isr_1, acv, acv * chacc), ironacc)
		crec = l_Lerp(isr_2, l_Lerp(isr_1, recv, recv * chrec), recv * ironrec)

		local crc = self2.GetCrouchingRatio(self)
		local crc_1 = l_mathClamp(crc * 2, 0, 1)
		local crc_2 = l_mathClamp((crc - 0.5) * 2, 0, 1)

		ccon = l_Lerp(crc_2, l_Lerp(crc_1, ccon, ccon * chacc), ccon * Stat(self, self2, "CrouchAccuracyMultiplier"))
		crec = l_Lerp(crc_2, l_Lerp(crc_1, crec, self2.GetStatL(self, "Primary.Recoil") * chrec), crec * Stat(self, self2, "CrouchRecoilMultiplier"))
	else
		ccon = l_Lerp(isr, acv, ironacc)
		crec = l_Lerp(isr, recv, recv * ironrec)
	end

	local owner = ENTITY.GetOwner(self)
	local valide = IsValid(owner)
	local isply = valide and owner:IsPlayer()

	if dynacc then
		local ovel

		if not valide then
			ovel = 0
		elseif isply then
			ovel = sunset_vitesse(self, self2, owner)
		else
			ovel = owner:GetVelocity():Length2D()
		end

		local vfc_1 = l_mathClamp(ovel / (isply and owner:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED), 0, 2)

		ccon = l_Lerp(vfc_1, ccon, ccon * Stat(self, self2, "WalkAccuracyMultiplier"))
		crec = l_Lerp(vfc_1, crec, crec * Stat(self, self2, "WallRecoilMultiplier"))

		local jr = self2.GetJumpRatio(self)

		ccon = l_Lerp(jr, ccon, ccon * Stat(self, self2, "JumpAccuracyMultiplier"))
		crec = l_Lerp(jr, crec, crec * Stat(self, self2, "JumpRecoilMultiplier"))
	end

	ccon = ccon * self2.GetSpreadRatio(self)

	ccon = ccon * mult_cvar:GetFloat()
	crec = crec * rec_cvar:GetFloat()

	if not isply and valide then
		local prof = owner:GetCurrentWeaponProficiency()

		if prof == WEAPON_PROFICIENCY_POOR then
			ccon = ccon * 8
		elseif prof == WEAPON_PROFICIENCY_AVERAGE then
			ccon = ccon * 5
		elseif prof == WEAPON_PROFICIENCY_GOOD then
			ccon = ccon * 3
		elseif prof == WEAPON_PROFICIENCY_VERY_GOOD then
			ccon = ccon * 2
		elseif prof == WEAPON_PROFICIENCY_PERFECT then
			ccon = ccon * 1.5
		end
	end

	return ccon, crec
end

