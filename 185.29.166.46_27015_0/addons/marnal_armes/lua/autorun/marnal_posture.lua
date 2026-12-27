-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/marnal_posture.lua
if SERVER then AddCSLuaFile() end
-- Posture continue du joueur (demande de Mickael, 25/12/2026) : allongé, accroupi, demi-fléchi, debout.
--
-- La hauteur des yeux est la seule valeur réglée. Le corps vu par les autres, les zones touchées par les balles et la
-- vue du joueur en découlent tous : personne ne paraît à couvert alors qu'on peut le toucher.
-- Le bipied choisit cette hauteur d'après l'appui (marnal_bipied.lua). Une touche permet aussi de s'allonger sans lui.
-- Rien n'est enregistré sur le joueur (ni gabarit, ni hauteur de vue du moteur) : une blessure ou une mort ne laisse
-- aucune trace.

MARNAL_POSTURE = MARNAL_POSTURE or {}
local P = MARNAL_POSTURE

P.Config = {
	ProneEye = 18,           -- hauteur des yeux allongé, en unités
	LowEye = 24,             -- à genoux, penché sur un appui bas
	CrouchEye = 40,          -- hauteur réelle des yeux du modèle accroupi
	StandPose = 56,          -- au-dessus, la pose est celle du soldat debout
	DuckBelow = 46,          -- sous cette hauteur, le joueur prend le gabarit accroupi du moteur
	Time = 0.55,             -- durée d'un changement de hauteur derrière un appui
	LieTime = 1.5,           -- durée pour s'allonger depuis la position debout, ou pour se relever
	CrawlSpeed = 50,         -- comme Prone Mod
	CrawlAim = 12,           -- en visant : le corps garde la pose du tireur, il ne fait que se décaler
	CrawlAnim = 54.8,        -- avancée du geste d'origine, en unités par seconde ; jambes : Prone Mod (Stiffy360, George « Stalker » Petrou)
	CrawlFade = 0.2,         -- durée du fondu du jeu entre deux animations
	ShotHold = 0.6,          -- durée de la pose du tireur après un coup de feu, en rampant
	BodyLength = 44,         -- place libre demandée derrière le joueur pour s'allonger
	MaxSlope = 30,
	HullEdge = 16,           -- demi-largeur du gabarit : sur une pente, c'est son bord qui touche le sol
	HeadAhead = 6,           -- avance de la tête sur le centre du joueur, allongé
	HitReach = 70,           -- le corps couché dépasse de tous les côtés du gabarit
	HitBelow = 44, HitAbove = 72
}

local C = P.Config
local KEY_CVAR = "marnal_posture_touche"

-- Cases réseau du joueur, prédites : deux entiers, un nombre à virgule. Hauteurs en dixièmes d'unité, 0 = posture normale.
-- Déjà prises ailleurs : la 28 par le sprint, les nombres à virgule 25 à 27 par la corde lisse.
local TARGET, FROM, START = 27, 26, 29

local band, bnot = bit.band, bit.bnot

local function normalEye(ply)
	return (ply:Crouching() and ply:GetViewOffsetDucked() or ply:GetViewOffset()).z
end

-- Il vise, ou vient de tirer : l'arme revient à l'épaule, même s'il était en train de ramper.
local function aiming(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsTFAWeapon then return false end
	if wep:GetIronSightsRaw() then return true end

	return CurTime() < wep:GetLastGunFire() + C.ShotHold
end

local function ease(x) return x * x * (3 - 2 * x) end

-- Le joueur s'allonge, se relève ou reste couché, au lieu de se régler sur un appui.
local function lying(ply)
	local low, target = C.ProneEye * 10, ply:GetDTInt(TARGET)
	if target > 0 and target <= low then return true end

	return ply:GetDTFloat(START) > 0 and ply:GetDTInt(FROM) <= low
end

P.Lying = lying

-- Hauteur des yeux à chaque moment du geste « s'allonger », de debout (0) à couché (1) : la vue du joueur et son corps
-- descendent ensemble, un genou au sol, puis la main, puis les jambes en arrière.
local LIE_STEPS = {{64, 0}, {60, 0.12}, {51.5, 0.24}, {42, 0.36}, {36.5, 0.47}, {29, 0.58}, {26.5, 0.67}, {24.5, 0.76}, {22, 0.83}, {20, 0.9}, {18.6, 0.95}, {18, 1}}

-- Lit la table dans un sens ou dans l'autre : colonne connue, colonne cherchée.
local function lieStep(known, wanted, value)
	local descending = known == 1

	for i = 2, #LIE_STEPS do
		local a, b = LIE_STEPS[i - 1], LIE_STEPS[i]
		local reached = descending and value >= b[1] or not descending and value <= b[2]
		if reached then return Lerp(math.Clamp((value - a[known]) / (b[known] - a[known]), 0, 1), a[wanted], b[wanted]) end
	end

	return LIE_STEPS[#LIE_STEPS][wanted]
end

local function lieCycle(eye) return lieStep(1, 2, eye) end

local function wantedEye(ply)
	local target = ply:GetDTInt(TARGET)

	return target > 0 and target / 10 or normalEye(ply)
end

local function duration(ply)
	if not lying(ply) then return C.Time end

	-- déjà accroupi, il reste moins de chemin
	local way = math.abs(lieCycle(wantedEye(ply)) - lieCycle(ply:GetDTInt(FROM) / 10))

	return C.LieTime * math.Clamp(way, 0.45, 1)
end

-- Hauteur des yeux demandée, ou nil en posture normale.
function P.Target(ply)
	local target = ply:GetDTInt(TARGET)

	return target > 0 and target / 10 or nil
end

function P.IsProne(ply)
	local target = ply:GetDTInt(TARGET)

	return target > 0 and target <= C.ProneEye * 10
end

-- Hauteur des yeux à cet instant, puis vrai tant que la posture diffère de celle du moteur.
function P.Eye(ply)
	local target = ply:GetDTInt(TARGET)
	local start = ply:GetDTFloat(START)
	if target <= 0 and start <= 0 then return normalEye(ply), false end

	local wanted, from = wantedEye(ply), ply:GetDTInt(FROM) / 10
	local progress = math.Clamp((CurTime() - start) / duration(ply), 0, 1)
	if progress >= 1 then return wanted, target > 0 end
	if lying(ply) then return lieStep(2, 1, Lerp(progress, lieCycle(from), lieCycle(wanted))), true end

	return Lerp(ease(progress), from, wanted), true
end

function P.Set(ply, eye)
	local target = eye and math.Round(eye * 10) or 0
	if ply:GetDTInt(TARGET) == target then return end

	ply:SetDTInt(FROM, math.Round(P.Eye(ply) * 10))
	ply:SetDTInt(TARGET, target)
	ply:SetDTFloat(START, CurTime())
end

-- Le moteur ne teste les zones touchées que dans une boîte autour du joueur, de la taille de son gabarit par défaut.
-- Couché, les jambes en sortent : sans boîte élargie, les balles les traverseraient.
local function widenHitArea(ply, wide)
	if CLIENT or (ply.MarnalHitArea or false) == wide then return end

	ply.MarnalHitArea = wide

	-- le moteur ne range le joueur dans sa nouvelle boîte qu'au changement de type : passer par celui d'origine d'abord
	ply:SetSurroundingBoundsType(BOUNDS_COLLISION)

	if wide then
		ply:SetSurroundingBounds(Vector(-C.HitReach, -C.HitReach, -C.HitBelow), Vector(C.HitReach, C.HitReach, C.HitAbove))
	end
end

-- Retour immédiat : blessure, mort, véhicule. Les autres systèmes reprennent la main tout de suite.
function P.Clear(ply)
	widenHitArea(ply, false)
	if ply:GetDTInt(TARGET) == 0 and ply:GetDTFloat(START) == 0 then return end

	ply:SetDTInt(TARGET, 0)
	ply:SetDTInt(FROM, 0)
	ply:SetDTFloat(START, 0)
	ply:SetCurrentViewOffset(ply:Crouching() and ply:GetViewOffsetDucked() or ply:GetViewOffset())
end

function P.Blocked(ply)
	if not ply:Alive() or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return true end

	local medical = MarnalMedical
	if medical and medical.State
		and (medical.State(ply) ~= medical.NORMAL or medical.IsDragging(ply) or medical.IsBusy(ply)) then return true end

	local detention = ParadoxMRP and ParadoxMRP.Detention

	return detention and detention.IsCuffed and (detention.IsCuffed(ply) or detention.IsKnockedOut(ply)) or false
end

local line = {mask = MASK_SOLID}
local lineResult = {}
line.output = lineResult

-- Assez de place derrière pour les jambes ?
function P.RoomToLie(ply, yaw)
	local start = ply:GetPos() + Vector(0, 0, 12)

	line.filter = ply
	line.start = start
	line.endpos = start - Angle(0, yaw, 0):Forward() * C.BodyLength + Vector(0, 0, 12) -- un sol qui monte ne gêne pas
	util.TraceLine(line)

	return not lineResult.Hit
end

function P.Toggle(ply)
	if P.Blocked(ply) or not ply:OnGround() or ply:GetDTFloat(START) + duration(ply) > CurTime() then return end

	if P.IsProne(ply) then
		P.Set(ply, nil)
	elseif P.CanLie(ply, ply:EyeAngles().y) then
		P.Set(ply, C.ProneEye)
	end
end

hook.Add("PlayerButtonDown", "MarnalPosture", function(ply, button)
	if button == ply:GetInfoNum(KEY_CVAR, 0) and button ~= 0 and IsFirstTimePredicted() then P.Toggle(ply) end
end)

local REMOVED = bit.bor(IN_JUMP, IN_SPEED)

hook.Add("SetupMove", "MarnalPosture", function(ply, mv)
	local target = ply:GetDTInt(TARGET)
	if target <= 0 and ply:GetDTFloat(START) <= 0 then return end

	if P.Blocked(ply) then
		P.Clear(ply)

		return
	end

	if target <= 0 then
		-- il se relève : pas de course avant d'être sur ses pieds
		if lying(ply) and P.Eye(ply) < C.CrouchEye then
			mv:SetMaxSpeed(1)
			mv:SetMaxClientSpeed(1)
		end

		return
	end

	if not ply:OnGround() and mv:GetVelocity().z < -200 then
		P.Set(ply, nil)

		return
	end

	if P.IsProne(ply) then
		if mv:KeyPressed(IN_JUMP) or mv:KeyPressed(IN_SPEED) then P.Set(ply, nil) end

		local speed = CurTime() < ply:GetDTFloat(START) + duration(ply) and 1 or aiming(ply) and C.CrawlAim or C.CrawlSpeed
		mv:SetMaxSpeed(speed)
		mv:SetMaxClientSpeed(speed)
		mv:SetButtons(band(mv:GetButtons(), bnot(REMOVED)))
	end

	-- le gabarit suit la posture, pas la touche : le joueur peut lâcher ou garder « accroupi » enfoncé
	if target < C.DuckBelow * 10 then
		mv:AddKey(IN_DUCK)
	else
		mv:SetButtons(band(mv:GetButtons(), bnot(IN_DUCK)))
	end
end)

-- Le moteur a déjà déplacé le joueur : sa hauteur de vue du moment est remplacée, sans toucher à ses réglages.
hook.Add("FinishMove", "MarnalPosture", function(ply)
	if ply:GetDTInt(TARGET) <= 0 and ply:GetDTFloat(START) <= 0 then return end

	local eye, active = P.Eye(ply)
	local slope = ply.MarnalSlope
	ply:SetCurrentViewOffset(Vector(0, 0, eye - (slope and slope.drop or 0)))
	widenHitArea(ply, active)
	if not active then ply:SetDTFloat(START, 0) end
end)

if SERVER then
	hook.Add("PlayerSpawn", "MarnalPosture", function(ply) P.Clear(ply) end)
	hook.Add("PlayerDeath", "MarnalPosture", function(ply) P.Clear(ply) end)
	hook.Add("PlayerEnteredVehicle", "MarnalPosture", function(ply) P.Clear(ply) end)
end

-- Corps vu par les autres -----------------------------------------------------------------------------------------------
-- Calculé sur le serveur comme sur les clients : les zones touchées suivent la pose affichée.
-- Les animations sont celles de m_anm_slot_046.mdl. L'œil y tombe dans l'axe du viseur, la crosse contre l'épaule.

local BLEND = GESTURE_SLOT_SWIM
local PRONE = {long = "marnal_tir_couche", short = "marnal_tir_couche_pistolet", free = "marnal_couche_libre"}
local HELD = "marnal_tir_couche_tenue" -- arme longue sans bipied : la main gauche la porte
local CRAWL = {long = "marnal_ramper_arme", short = "marnal_ramper_libre", free = "marnal_ramper_libre"}
local LIE_DOWN, RESTED = "marnal_se_coucher", "marnal_tir_appui"
local LIE = {long = LIE_DOWN, short = "marnal_se_coucher_pistolet", free = "marnal_se_coucher_libre"}
local LONG = {ar2 = true, smg = true, rpg = true, shotgun = true, crossbow = true, passive = true}
local SHORT = {pistol = true, revolver = true, duel = true}

local sequences = {}

local function sequence(ply, name)
	local model = ply:GetModel()
	local known = sequences[model]

	if not known then
		known = {}
		sequences[model] = known
	end

	local id = known[name]

	if not id then
		id = ply:LookupSequence(name) or -1
		if id >= 0 then known[name] = id end
	end

	return id
end

-- Sans les animations, le corps resterait accroupi alors que la vue est au ras du sol : on ne s'allonge pas.
function P.CanLie(ply, yaw)
	return sequence(ply, LIE_DOWN) >= 0 and P.RoomToLie(ply, yaw)
end

local function grip(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsTFAWeapon then return "free" end

	local hold = wep:GetHoldType()

	return LONG[hold] and "long" or SHORT[hold] and "short" or "free"
end

local function proneSequence(ply)
	local kind = grip(ply)
	local bipod = MARNAL_BIPIED

	if kind == "long" and not (bipod and bipod.IsDeployed(ply:GetActiveWeapon())) then
		local held = sequence(ply, HELD)
		if held >= 0 then return held end
	end

	return sequence(ply, PRONE[kind])
end

-- Il rampe, ou le corps finit de quitter ce geste : c'est l'animation qui place l'arme dans ses mains, pas la visée.
function P.Crawling(ply)
	return CurTime() < (ply.MarnalCrawlEnd or 0)
end

-- Part de la pose haute : de 0 (accroupi) à 1 (debout).
local function standing(eye)
	return math.Clamp((eye - C.CrouchEye) / (C.StandPose - C.CrouchEye), 0, 1)
end

local function active(ply)
	if ply:GetDTInt(TARGET) <= 0 and ply:GetDTFloat(START) <= 0 then return end
	if P.Blocked(ply) then return end

	local eye, on = P.Eye(ply)
	if on then return eye end
end

-- Ce que fait le corps : "prone" (couché), "lie" (il se couche ou se relève), "rest" (arme sur un appui), ou nil.
local function stage(ply, eye, moving)
	if lying(ply) then
		if eye <= C.ProneEye + 0.1 then return "prone" end

		-- déjà sur ses pieds et il marche : la marche du jeu reprend
		return not (moving and eye >= C.CrouchEye) and "lie" or nil
	end

	-- sans l'animation d'appui, le mélange accroupi et debout du jeu suit la hauteur des yeux
	return grip(ply) == "long" and sequence(ply, RESTED) >= 0 and "rest" or nil
end

P.Stage = stage

hook.Add("CalcMainActivity", "MarnalPosture", function(ply, velocity)
	local eye = active(ply)
	if not eye then return end

	local moving = velocity:Length2DSqr() > 25
	local now = stage(ply, eye, moving)

	if now == "prone" then
		if moving and not aiming(ply) then return ACT_MP_CROUCHWALK, sequence(ply, CRAWL[grip(ply)]) end

		return ACT_MP_CROUCH_IDLE, proneSequence(ply)
	end

	if now == "lie" then return ACT_MP_CROUCH_IDLE, sequence(ply, LIE[grip(ply)]) end
	if moving then return end
	if now == "rest" then return ACT_MP_CROUCH_IDLE, sequence(ply, RESTED) end

	return standing(eye) >= 0.5 and ACT_MP_STAND_IDLE or ACT_MP_CROUCH_IDLE, -1
end)

-- Pente ----------------------------------------------------------------------------------------------------------------
-- Allongé, le corps suit le sol : hauteur relevée devant, derrière et sur les côtés, quelques fois par seconde.

local ground = {mask = MASK_SOLID}
local groundResult = {}
ground.output = groundResult

local function groundHeight(ply, offset)
	local pos = ply:GetPos() + offset

	ground.filter = ply
	ground.start = pos + Vector(0, 0, 30)
	ground.endpos = pos - Vector(0, 0, 40)
	util.TraceLine(ground)

	return groundResult.Hit and not groundResult.StartSolid and groundResult.HitPos.z or nil
end

local function tilt(ply, from, to)
	local a, b = groundHeight(ply, from), groundHeight(ply, to)
	if not a or not b then return 0 end

	local degrees = math.deg(math.atan2(b - a, (to - from):Length2D()))

	return math.abs(degrees) <= C.MaxSlope + 5 and math.Clamp(degrees, -C.MaxSlope, C.MaxSlope) or 0
end

local function followGround(ply)
	local slope = ply.MarnalSlope

	if not slope then
		slope = {next = 0, pitch = 0, roll = 0, drop = 0}
		ply.MarnalSlope = slope
	end

	local time = CurTime()

	if time >= slope.next then
		slope.next = time + 0.2

		local yaw = Angle(0, ply:EyeAngles().y, 0)
		local forward, right = yaw:Forward(), yaw:Right()
		slope.wantedPitch = tilt(ply, forward * -46, forward * 22)
		slope.wantedRoll = tilt(ply, right * 14, right * -14)
	end

	local rate = 1 - math.exp(-8 * FrameTime())
	slope.pitch = Lerp(rate, slope.pitch, slope.wantedPitch)
	slope.roll = Lerp(rate, slope.roll, slope.wantedRoll)

	-- la tête descend avec le corps : la vue du joueur aussi, il ne voit pas par-dessus ce qui cache sa tête
	local rise, side = math.tan(math.rad(slope.pitch)), math.tan(math.rad(slope.roll))
	slope.drop = math.max(0, C.HullEdge * (math.abs(rise) + math.abs(side)) - C.HeadAhead * rise)
	slope.drop = math.min(slope.drop, 10)

	ply:SetPoseParameter("marnal_pente", slope.pitch)
	ply:SetPoseParameter("marnal_devers", slope.roll)
end

local function layer(ply, slot, id, weight)
	if id < 0 or weight < 0.01 then return false end

	ply:AddVCDSequenceToGestureSlot(slot, id, 0, false)
	ply:AnimSetGestureWeight(slot, weight)

	return true
end

local function poseSequence(ply, activity)
	return ply:SelectWeightedSequence(ply:TranslateWeaponActivity(activity))
end

hook.Add("UpdateAnimation", "MarnalPosture", function(ply, velocity)
	local eye = active(ply)

	if not eye then
		if ply.MarnalPostureLayer then
			ply.MarnalPostureLayer, ply.MarnalSlope = nil, nil
			ply:AnimResetGestureSlot(BLEND)
		end

		return
	end

	ply.MarnalPostureLayer = true

	local moving = velocity:Length2DSqr() > 25
	local now = stage(ply, eye, moving)

	if now ~= "prone" then ply.MarnalSlope = nil end

	-- le corps entier suit le regard : la crosse reste à l'épaule quand le tireur tourne
	if now and (now ~= "rest" or not moving) then ply:SetRenderAngles(Angle(0, ply:EyeAngles().y, 0)) end

	if now == "prone" then
		ply:AnimResetGestureSlot(BLEND)
		followGround(ply)

		local rate = 1

		if moving and not aiming(ply) then
			local backward = velocity:Dot(Angle(0, ply:EyeAngles().y, 0):Forward()) < -1
			rate = velocity:Length2D() / C.CrawlAnim * (backward and -1 or 1)
			ply.MarnalCrawlEnd = CurTime() + C.CrawlFade
		end

		ply:SetPlaybackRate(rate)

		return true
	elseif now == "lie" then
		ply:AnimResetGestureSlot(BLEND)
		ply:SetPlaybackRate(0)
		ply:SetCycle(lieCycle(eye))

		return true
	elseif now == "rest" and not moving then
		ply:AnimResetGestureSlot(BLEND)
		ply:SetPoseParameter("marnal_appui", eye - C.ProneEye)
		ply:SetPlaybackRate(1)

		return true
	end

	-- Entre accroupi et debout, la pose principale garde plus de la moitié du poids et l'autre se superpose.
	local high = standing(eye)
	local other = high >= 0.5 and ACT_MP_CROUCH_IDLE or ACT_MP_STAND_IDLE
	local blended = not moving and layer(ply, BLEND, poseSequence(ply, other), high >= 0.5 and 1 - high or high)

	if not blended then ply:AnimResetGestureSlot(BLEND) end
end)

if SERVER then return end

-- Touche ----------------------------------------------------------------------------------------------------------------
-- Même place sur les deux claviers : W en AZERTY (avancer sur Z), Z en QWERTY.

function P.DefaultKey()
	return input.LookupBinding("+forward") == "w" and KEY_Z or KEY_W
end

local keyConVar = CreateClientConVar(KEY_CVAR, "0", false, true, "Touche pour s'allonger, reprise du menu Paramètres")

local function syncKey()
	local binds = ParadoxMRP and ParadoxMRP.Binds
	local key = binds and binds.GetKey and tonumber(binds.GetKey("prone")) or P.DefaultKey()

	if key ~= keyConVar:GetInt() then keyConVar:SetInt(key) end
end

hook.Add("InitPostEntity", "MarnalPostureTouche", syncKey)
hook.Add("ParadoxMRP:BindsChanged", "MarnalPostureTouche", function() timer.Simple(0, syncKey) end)
timer.Simple(0, syncKey)

