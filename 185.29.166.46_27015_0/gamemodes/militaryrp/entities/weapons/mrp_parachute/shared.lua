-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_parachute/shared.lua
AddCSLuaFile()

local P = ParadoxMRP.Parachute

SWEP.PrintName = "Parachute"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Instructions = "En l'air : avancer pour piquer, reculer pour freiner, côtés pour virer, saut pour ouvrir. Un seul saut par pliage."
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 70
SWEP.UseHands = false -- les bras sont dessinés plus bas, avec les mains du personnage
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 4
SWEP.SlotPos = 5
SWEP.Weight = 0
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

-- Emplacement lu par l'armurerie, comme ceux des armes.
local motifs = {}

for index, skin in ipairs(P.Skins) do
	motifs[index] = skin.id
end

SWEP.Attachments = {[P.SkinGroup] = {header = "Motif de voile", atts = motifs}}

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "ChuteState")
	self:NetworkVar("Float", 0, "ChuteStateAt")
	self:NetworkVar("Float", 1, "Heading")
	self:NetworkVar("Float", 2, "TurnRate")
	self:NetworkVar("Int", 1, "Motif")
	self:NetworkVar("Bool", 0, "Packed")
	self:NetworkVar("Float", 3, "Dive")
	self:NetworkVar("Float", 4, "Steer")
	self:NetworkVar("Float", 5, "KeyTurn")
	self:NetworkVar("Float", 6, "OpenPace")

	if SERVER then self:SetPacked(true) end
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:Think()
	local hold = self:GetChuteState() == P.CANOPY and "duel" or "normal"

	if self:GetHoldType() ~= hold then self:SetHoldType(hold) end
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

if SERVER then return end

local UNITS_PER_METER = 52.5
local TEXT_COLOR = Color(242, 246, 249)
local WARN_COLOR = Color(255, 196, 84)
local groundTrace = {mask = MASK_PLAYERSOLID_BRUSHONLY}

function SWEP:DrawWorldModel()
end

function SWEP:RemoveArms()
	if IsValid(self.ChuteHands) then self.ChuteHands:Remove() end
	if IsValid(self.ChuteArms) then self.ChuteArms:Remove() end

	self.ChuteHands, self.ChuteArms, self.ChuteArmsState = nil, nil, nil
	self.LagAngles, self.ArmsLean, self.LineWeight, self.LineTargets, self.RiserTilt = nil, nil, nil, nil, nil
end

SWEP.OnRemove = SWEP.RemoveArms

function SWEP:PlayArms(name)
	local sequence = self.ChuteArms:LookupSequence(name)

	if sequence < 0 then return end

	self.ChuteArms:ResetSequence(sequence)
	self.ChuteArms:SetCycle(0)
	self.ChuteArms:SetPlaybackRate(1)
end

function SWEP:BuildArms(state, ply)
	local visual = P.Visuals[P.Config.visual]
	local path = state == P.CANOPY and visual.canopyArms or visual.freefallArms

	-- Même modèle en chute et à l'ouverture : le jeu enchaîne les deux mouvements en fondu.
	if state == P.CANOPY and self.ChuteArmsState == P.FREEFALL and path == visual.freefallArms and IsValid(self.ChuteArms) then
		self.ChuteArmsState = state
		self:PlayArms(visual.pullSequence)
		self.ChuteArms:SetPlaybackRate(math.max(self:GetOpenPace(), 1))
		self:StraightenWrists()

		if visual.animated then self:AimLines(self.ChuteArms) end

		return
	end

	self:RemoveArms()
	self.ChuteArmsState = state

	if not path or not file.Exists(path, "GAME") then return end

	local arms = ClientsideModel(path, RENDERGROUP_VIEWMODEL)

	if not IsValid(arms) then return end

	arms:SetNoDraw(true)
	self.ChuteArms = arms
	self:PlayArms(state == P.CANOPY and visual.pullSequence or visual.fallSequence)

	if state == P.CANOPY then arms:SetPlaybackRate(math.max(self:GetOpenPace(), 1)) end

	if state == P.CANOPY and visual.animated then self:AimLines(arms) end

	local source = ply:GetHands()

	if not IsValid(source) then return end

	local hands = ClientsideModel(source:GetModel(), RENDERGROUP_VIEWMODEL)

	if not IsValid(hands) then return end

	hands:SetNoDraw(true)
	hands:SetSkin(source:GetSkin())

	for index = 0, source:GetNumBodyGroups() - 1 do
		hands:SetBodygroup(index, source:GetBodygroup(index))
	end

	-- Teinte de peau du visage, posée par le serveur sur les mains du joueur. SetSubMaterial s'arrête à l'indice 31.
	for index = 0, math.min(#source:GetMaterials(), 32) - 1 do
		local tone = source:GetSubMaterial(index)

		if tone and tone ~= "" then hands:SetSubMaterial(index, tone) end
	end

	hands:SetParent(arms)
	hands:AddEffects(EF_BONEMERGE)
	self.ChuteHands = hands
end

-- Les suspentes tenues en main montent jusqu'aux coins du glisseur de la vraie voile, qui les prolonge jusqu'à l'aile.
local LINES = 8
local AIM_START, AIM_TIME = 0.5, 0.2 -- avant que les sangles n'entrent dans le champ
local SLIDER_FRONT, SLIDER_SIDE, LINE_GAP = 7.9, 10.6, 0.47 -- demi-mesures du glisseur et écart entre deux suspentes

local function lineTargets(arms)
	local targets = {}

	for index = 0, LINES - 1 do
		-- Par côté, quatre suspentes arrière puis quatre avant.
		local front, gap = index >= 4 and SLIDER_FRONT or -SLIDER_FRONT, (index % 4 - 1.5) * LINE_GAP
		targets[#targets + 1] = {bone = arms:LookupBone("haut_G" .. index), front = front, left = SLIDER_SIDE + gap}
		targets[#targets + 1] = {bone = arms:LookupBone("haut_D" .. index), front = front, left = -SLIDER_SIDE - gap}
	end

	return targets
end

-- Place de chaque attache dans le repère de l'œil. Calculée avant de dessiner les bras, jamais pendant le calcul de leurs os.
function SWEP:UpdateLines()
	local targets, canopy = self.LineTargets, P.GetCanopy(self:GetOwner())

	-- Dès que les pieds touchent le sol, l'heure d'état repart de zéro : les suspentes gardent leur dernière direction.
	if not targets or not IsValid(canopy) or self:GetChuteState() ~= P.CANOPY then return end

	-- Hors de l'écran, la voile ne met pas ses os à jour toute seule.
	canopy:SetupBones()

	local eye, angles = EyePos(), EyeAngles()
	-- Le champ du modèle de vue diffère de celui du décor : on corrige pour tomber au même endroit de l'écran.
	local view = render.GetViewSetup()
	local ratio = math.tan(math.rad(view.fovviewmodel * 0.5)) / math.tan(math.rad(view.fov * 0.5))
	self.LineWeight = math.Clamp((P.OpenProgress(self) - AIM_START) / AIM_TIME, 0, 1)

	local slider = canopy:LookupBone("glisseur")
	local matrix = slider and canopy:GetBoneMatrix(slider)

	if not matrix then return end

	local center, forward, right = matrix:GetTranslation(), canopy:GetForward(), canopy:GetRight()

	for _, target in ipairs(targets) do
		local offset = WorldToLocal(center + forward * target.front - right * target.left, angle_zero, eye, angles)
		offset.y, offset.z = offset.y * ratio, offset.z * ratio
		target.offset = offset
	end
end

-- Sangles : elles suivent la voile, qui bouge avant le corps. SHOULDERS : pied des sangles, depuis l'œil (avant, côté, haut).
local RISERS = {elev_G = 1, elev_D = -1}
local SHOULDERS = Vector(2.5, 9.6, -16.5)
local RISER_LEAN, RISER_LAG = 0.45, 1.1 -- part du penché de la voile, et de son avance sur le corps
local RISER_BACK, RISER_SIDE = 30, 14 -- limites, en degrés. Jamais vers l'avant : elles passeraient devant les yeux
local ARMS_SHARE = 0.3 -- les mains tiennent les commandes : elles suivent un peu

-- Angles des sangles dans la vue. L'ouverture est déjà dans l'animation : ce mouvement prend la suite.
function SWEP:RiserSway(feel)
	local canopy = P.GetCanopy(self:GetOwner())
	local sway = IsValid(canopy) and canopy.mrpSway

	if not sway then return 0, 0 end

	local C = P.Config
	local weight = math.Clamp((P.OpenProgress(self) - C.stretchTime - 0.3) / 0.9, 0, 1)
	-- La voile part avant le corps et tire les sangles en arrière. Quand elle revient, elles restent derrière avec elle.
	local pitch = sway.lean * RISER_LEAN + math.min(sway.lean - sway.bodyLean, 0) * RISER_LAG

	local roll = sway.roll * RISER_LEAN + (sway.roll - sway.bodyRoll) * RISER_LAG + (feel.sway or 0) * 2

	return math.Clamp(pitch, -RISER_BACK, 0) * weight, math.Clamp(roll, -RISER_SIDE, RISER_SIDE) * weight
end

local riserTurn, riserMove, riserBack = Angle(), Matrix(), Matrix() -- réutilisés à chaque image

-- Tourne chaque sangle autour de l'épaule, dans le calcul des os.
local function tiltRisers(entity, tilt)
	local origin, angles = entity:GetPos(), entity:GetAngles()
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	riserTurn:SetUnpacked(0, 0, 0)
	riserTurn:RotateAroundAxis(-right, tilt.pitch)
	riserTurn:RotateAroundAxis(forward, tilt.roll)

	for name, side in pairs(RISERS) do
		local bone = entity:LookupBone(name)
		local matrix = bone and entity:GetBoneMatrix(bone)

		if matrix then
			local pivot = origin + forward * SHOULDERS.x - right * (SHOULDERS.y * side) + up * SHOULDERS.z
			riserMove:SetTranslation(pivot)
			riserMove:SetAngles(riserTurn)
			riserBack:SetTranslation(-pivot)
			entity:SetBoneMatrix(bone, riserMove * riserBack * matrix)
		end
	end
end

function SWEP:SwayRisers(feel)
	self.RiserTilt = self.RiserTilt or {}
	self.RiserTilt.pitch, self.RiserTilt.roll = self:RiserSway(feel)
end

function SWEP:AimLines(arms)
	local targets = lineTargets(arms)
	self.LineTargets = targets

	arms:AddCallback("BuildBonePositions", function(entity)
		if IsValid(self) and self.RiserTilt then tiltRisers(entity, self.RiserTilt) end

		local weight = IsValid(self) and self.LineWeight or 0

		if weight <= 0 then return end

		local eye, angles = EyePos(), EyeAngles()

		for _, target in ipairs(targets) do
			local matrix = target.offset and target.bone and entity:GetBoneMatrix(target.bone)

			if matrix then
				local spot = LocalToWorld(target.offset, angle_zero, eye, angles)
				matrix:SetTranslation(LerpVector(weight, matrix:GetTranslation(), spot))
				entity:SetBoneMatrix(target.bone, matrix)
			end
		end
	end)
end

-- Les bras suivent le regard avec un léger retard, et accompagnent les touches avancer et reculer.
local LAG_RATE, LAG_MAX = 9, 5
local LEAN_RATE, LEAN = 4, 1.2

function SWEP:ArmsOffset(pos, angles, ply)
	local dt = FrameTime()

	if dt > 0 then
		self.LagAngles = LerpAngle(math.min(dt * LAG_RATE, 1), self.LagAngles or angles, angles)
		local push = ply:KeyDown(IN_FORWARD) and 1 or ply:KeyDown(IN_BACK) and -1 or 0
		self.ArmsLean = Lerp(math.min(dt * LEAN_RATE, 1), self.ArmsLean or 0, push)
	end

	local lag = self.LagAngles or angles
	local yaw = math.Clamp(math.AngleDifference(angles.y, lag.y), -LAG_MAX, LAG_MAX)
	local pitch = math.Clamp(math.AngleDifference(angles.p, lag.p), -LAG_MAX, LAG_MAX)
	local feel = P.Feel(ply, self)
	pos = pos + angles:Right() * (yaw * 0.12) + angles:Up() * (pitch * 0.12)
		+ angles:Forward() * ((self.ArmsLean or 0) * LEAN + (feel and feel.arms or 0))
	angles:RotateAroundAxis(angles:Forward(), yaw * 0.5)

	local tilt = self.RiserTilt

	if tilt then
		angles:RotateAroundAxis(-angles:Right(), tilt.pitch * ARMS_SHARE)
		angles:RotateAroundAxis(angles:Forward(), tilt.roll * ARMS_SHARE)
	end

	return pos
end

local WRISTS = {["ValveBiped.Bip01_L_Hand"] = 1, ["ValveBiped.Bip01_R_Hand"] = -1}
local WRIST_MAX = 16

-- En chute libre, les poignets plient sous le vent quand le corps tourne ou bascule. L'axe Z de la main est celui du poignet.
function SWEP:BendWrists(arms, feel)
	local bank, lift = feel.wrist or 0, feel.lift or 0

	for name, sign in pairs(WRISTS) do
		local bone = arms:LookupBone(name)

		if bone then arms:ManipulateBoneAngles(bone, Angle(0, math.Clamp(bank * sign + lift, -WRIST_MAX, WRIST_MAX), 0)) end
	end
end

function SWEP:StraightenWrists()
	for name in pairs(WRISTS) do
		local bone = self.ChuteArms:LookupBone(name)

		if bone then self.ChuteArms:ManipulateBoneAngles(bone, angle_zero) end
	end
end

function SWEP:DrawArms()
	local arms = self.ChuteArms

	if not IsValid(arms) then return end

	arms:FrameAdvance(FrameTime())

	-- Les bras penchent dans le virage et vibrent avec la vitesse.
	local pos, angles = EyePos(), EyeAngles()

	if self:GetChuteState() == P.FREEFALL and FrameTime() > 0 then
		-- Tout le buste s'incline un peu dans le virage.
		local turn = math.AngleDifference(angles.y, self.LastArmsYaw or angles.y) / FrameTime()
		self.LastArmsYaw = angles.y
		self.ArmsRoll = Lerp(math.min(FrameTime() * 5, 1), self.ArmsRoll or 0, math.Clamp(-turn * 0.08, -7, 7))
		angles:RotateAroundAxis(angles:Forward(), self.ArmsRoll)

		local shake = math.Clamp(-self:GetOwner():GetVelocity().z / P.Config.diveSpeed, 0, 1) * 0.12
		pos = pos + angles:Up() * math.sin(CurTime() * 47) * shake + angles:Right() * math.sin(CurTime() * 39) * shake
	end

	if self:GetChuteState() ~= P.FREEFALL then
		pos = self:ArmsOffset(pos, angles, self:GetOwner())
		self:UpdateLines()
	end

	arms:SetPos(pos)
	arms:SetAngles(angles)
	arms:SetupBones()
	arms:DrawModel()

	if IsValid(self.ChuteHands) then self.ChuteHands:DrawModel() end
end

function SWEP:PreDrawViewModel(_, _, ply)
	local state = self:GetChuteState()

	if state == P.NONE then
		-- Les mains lâchent les commandes à l'atterrissage, puis sortent du champ.
		if self.ChuteArmsState == P.CANOPY and IsValid(self.ChuteArms) and ply:OnGround() then
			self.ChuteArmsState = P.NONE
			self.ChuteArmsEnd = CurTime() + P.Visuals[P.Config.visual].handsLandTime
			self:PlayArms("land")
		end

		if self.ChuteArmsState ~= P.NONE or CurTime() >= (self.ChuteArmsEnd or 0) then
			if self.ChuteArms or self.ChuteArmsState then self:RemoveArms() end

			return true
		end

		self:DrawArms()

		return true
	end

	if self.ChuteArmsState ~= state then self:BuildArms(state, ply) end

	-- Le champ s'élargit pendant que la main va chercher la poignée : les bras ne sautent pas d'une image à l'autre.
	local wide = state == P.CANOPY and math.ease.InOutSine(math.Clamp(P.OpenProgress(self) / P.Config.pullTime, 0, 1)) or 0
	self.ViewModelFOV = Lerp(wide, 70, 95)

	local arms = self.ChuteArms

	if not IsValid(arms) then return true end

	local feel = P.Feel(ply, self)

	if feel then
		arms:SetPoseParameter("turn", math.Clamp(feel.hand or 0, -1, 1))
		arms:SetPoseParameter("brake", math.Clamp(feel.brake or 0, 0, 1))

		if state == P.CANOPY then self:SwayRisers(feel) else self:BendWrists(arms, feel) end
	end

	-- Pendant l'ouverture, la valeur de départ reste : les mains partent de là où elles étaient.
	arms:SetPoseParameter("dive", self:GetDive())

	if state == P.CANOPY and arms:GetCycle() >= 0.99 and arms:GetSequenceName(arms:GetSequence()) == P.Visuals[P.Config.visual].pullSequence then
		self:PlayArms("idle")
	end

	self:DrawArms()

	return true
end

local function altitude(ply)
	local pos = ply:GetPos()
	groundTrace.start, groundTrace.filter = pos, ply
	groundTrace.endpos = pos - vector_up * 32768

	return util.TraceLine(groundTrace).Fraction * 32768
end

-- Vue seulement : la position du joueur ne change jamais.
function SWEP:CalcView(ply, pos, angles, fov)
	angles = Angle(angles.p, angles.y + P.SteerYaw(self), angles.r)

	if not P.EffectsEnabled:GetBool() then return pos, angles, fov end

	local feel = P.Feel(ply, self)

	if not feel then return pos, angles, fov end

	local wider
	pos, angles, wider = P.FeelView(feel, pos, angles)

	-- Le corps vibre dans l'air, davantage quand il accélère.
	if self:GetChuteState() == P.FREEFALL then
		local now, dive = CurTime(), math.max(self:GetDive(), 0)
		local speed = math.Clamp(-ply:GetVelocity().z / P.Config.terminalSpeed, 0, 1.4)
		angles.r = angles.r + math.sin(now * 10) * 0.8 * speed * (1 - dive)
		angles.p = angles.p + math.sin(now * 15) * 0.7 * speed * dive
	end

	return pos, angles, fov + wider
end

local RULER_HEIGHT, RULER_STEP = 0.36, 100
local ORANGE_TIME, RED_TIME = 6, 4
local RED_COLOR = Color(255, 72, 60)
local RULER_BACK = Color(14, 19, 25, 170)

-- Règle d'altitude à droite, avec la vitesse de chute sur le curseur.
local function drawRuler(height, fall, color)
	local meters = height / UNITS_PER_METER
	local span = math.max(RULER_STEP * 2, math.ceil(meters / RULER_STEP) * RULER_STEP)
	local tall = ScrH() * RULER_HEIGHT
	local x, y = ScrW() * 0.93, (ScrH() - tall) * 0.5
	surface.SetDrawColor(RULER_BACK)
	surface.DrawRect(x - 2, y, 5, tall)
	surface.SetDrawColor(TEXT_COLOR)

	for mark = 0, 10 do
		local wide = mark % 5 == 0 and 14 or 7
		surface.DrawRect(x + 6, y + tall * mark / 10 - 1, wide, 2)
	end

	draw.SimpleTextOutlined("SOL", "DermaDefaultBold", x + 1, y + tall + 6, TEXT_COLOR, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)

	local cursor = y + tall * (1 - math.Clamp(meters / span, 0, 1))
	surface.SetDrawColor(color)
	surface.DrawRect(x - 10, cursor - 2, 21, 4)
	draw.SimpleTextOutlined(math.floor(meters + 0.5) .. " M", "DermaLarge", x - 18, cursor - 1, color,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 1, color_black)
	draw.SimpleTextOutlined(math.floor(fall / UNITS_PER_METER * 3.6 + 0.5) .. " KM/H", "DermaDefaultBold", x - 18, cursor + 2,
		TEXT_COLOR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black)
end

local KEYS_TIME = 9 -- sous la voile, le rappel des touches s'efface ensuite

local function keyName(command, fallback)
	local key = string.upper(input.LookupBinding(command) or fallback)

	return key == "SPACE" and "ESPACE" or key
end

local keyTexts, keysAt = {}, 0 -- relus chaque seconde : le joueur peut changer ses touches

local function drawKeys(forward, back)
	if CurTime() > keysAt then
		table.Empty(keyTexts)
		keysAt = CurTime() + 1
	end

	keyTexts[forward] = keyTexts[forward] or string.format("[%s] %s   [%s] %s   [%s] [%s] VIRER", keyName("+forward", "avancer"), forward,
		keyName("+back", "reculer"), back, keyName("+moveleft", "gauche"), keyName("+moveright", "droite"))
	draw.SimpleTextOutlined(keyTexts[forward], "DermaDefaultBold", ScrW() * 0.5, ScrH() * 0.78, TEXT_COLOR,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

function SWEP:DrawHUD()
	local state = self:GetChuteState()

	if state == P.NONE then
		if self:GetPacked() then return end

		draw.SimpleTextOutlined("PLUS DE PARACHUTE", "DermaLarge", ScrW() * 0.5, ScrH() * 0.74, WARN_COLOR,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

		return
	end

	local ply = self:GetOwner()
	local height, fall = altitude(ply), math.max(-ply:GetVelocity().z, 0)

	if state == P.CANOPY then
		if P.OpenProgress(self) < KEYS_TIME then drawKeys("ACCÉLÉRER", "FREINER") end

		return drawRuler(height, fall, TEXT_COLOR)
	end

	-- Rappel selon le temps restant : une hauteur fixe serait trop tardive en piqué.
	local remaining = height / math.max(fall, 1)
	local color = remaining < RED_TIME and RED_COLOR or remaining < ORANGE_TIME and WARN_COLOR or TEXT_COLOR
	drawRuler(height, fall, color)

	drawKeys("PIQUER", "RALENTIR")

	-- Sous cette hauteur la voile ne s'ouvre plus : ne pas laisser croire que la touche marche encore.
	if height < P.Config.openHeight then
		draw.SimpleTextOutlined("TROP BAS POUR OUVRIR", "DermaLarge", ScrW() * 0.5, ScrH() * 0.74, RED_COLOR,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

		return
	end

	if remaining < RED_TIME and CurTime() * 5 % 1 > 0.6 then return end

	local key = keyName("+jump", "saut")

	draw.SimpleTextOutlined("[" .. key .. "] OUVRIR LE PARACHUTE", "DermaLarge", ScrW() * 0.5, ScrH() * 0.74, color,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

