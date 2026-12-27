-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_parachute_ground/cl_init.lua
include("shared.lua")

local LABEL_DISTANCE = 400
local LABEL_HEIGHT = 34
local LABEL_ABOVE = 88 -- à la 3e personne, au-dessus de la tête : le corps cacherait le texte
local LABEL_SCALE = 0.1
local BAR_WIDTH, BAR_HEIGHT = 300, 10
local BOUNDS = Vector(320, 320, 420) -- la voile peut pendre sous le bord d'une falaise
local TEXT_COLOR = Color(242, 246, 249)
local BAR_BACK = Color(14, 19, 25, 220)
local BAR_FRONT = Color(255, 196, 84)

function ENT:Initialize()
	self:SetRenderBounds(-BOUNDS, BOUNDS)
end

local CLOTH = "npc/combine_soldier/zipline_clothing%d.wav"
local FALL_SOUND_DELAY, FALL_SOUND_LATE = 0.4, 1.5
local REPACK_SOUND_DELAY = 1.5

-- Même image : la voile du vol part, celle-ci prend sa place et son inclinaison.
function ENT:TakeOver()
	local owner = self:GetChuteOwner()

	if self.TakenOver or not IsValid(owner) then return end

	self.TakenOver = true
	self.FlightYaw, self.FlightRoll, self.FlightLean = ParadoxMRP.Parachute.TakeCanopy(owner, self:GetLandedAt())
	self.TakenAt = CurTime()
end

function ENT:Think()
	local now = CurTime()
	self:TakeOver()

	if self:GetRepackAt() > 0 then
		if now < (self.NextCloth or 0) then return end

		self.NextCloth = now + REPACK_SOUND_DELAY
		self:EmitSound(string.format(CLOTH, math.random(2)), 65, math.random(90, 100), 0.25)
	elseif not self.FallSound and now > self:GetLandedAt() + FALL_SOUND_DELAY then
		self.FallSound = true

		if now < self:GetLandedAt() + FALL_SOUND_LATE then self:EmitSound(string.format(CLOTH, 2), 70, 65, 0.5) end
	end
end

function ENT:OnRemove()
	if IsValid(self.Canopy) then self.Canopy:Remove() end
end

local function play(canopy, name)
	if canopy.mrpSequence == name then return end

	canopy.mrpSequence = name
	local sequence = canopy:LookupSequence(name)

	if sequence >= 0 then canopy:ResetSequence(sequence) end
end

local function smooth(value)
	value = math.Clamp(value, 0, 1)

	return value * value * (3 - 2 * value)
end

-- Les sangles suivent la direction du glisseur : debout en vol, couchées une fois la voile tombée, repliées au rembobinage.
local RISER_REACH = 30
local RISER_MIN = 0.15
local RISER_FLAT = 0.12 -- écrasement de l'écart avant-arrière des sangles posées

local function layRisers(entity, root, slider, fallen)
	local rootMatrix, sliderMatrix = entity:GetBoneMatrix(root), entity:GetBoneMatrix(slider)

	if not rootMatrix or not sliderMatrix then return end

	local pos = rootMatrix:GetTranslation()
	local direction = sliderMatrix:GetTranslation() - pos
	local distance = direction:Length()

	if distance < 0.5 then direction = -entity:GetForward() end

	direction:Normalize()
	-- Rotation depuis la position debout, car les axes de l'os ne sont pas ceux de la voile.
	local standing, laid = Matrix(), Matrix()
	standing:SetTranslation(pos)
	standing:SetAngles(entity:GetAngles())
	laid:SetTranslation(pos)
	laid:SetAngles((-entity:GetRight()):Cross(direction):AngleEx(direction))
	laid:Scale(Vector(Lerp(fallen, 1, RISER_FLAT), 1, math.Clamp(distance / RISER_REACH, RISER_MIN, 1)))
	entity:SetBoneMatrix(root, laid * standing:GetInverseTR() * rootMatrix)
end

-- Juste après le contact, les sangles suivent encore les épaules du porteur qui plie les genoux, puis se détachent.
local ATTACHED_TIME, RELEASE_TIME, ATTACHED_MAX = 0.35, 0.6, 40

function ENT:FollowOwner(canopy, root)
	local P, owner = ParadoxMRP.Parachute, self:GetChuteOwner()
	local since = CurTime() - self:GetLandedAt()
	local weight = 1 - smooth((since - ATTACHED_TIME) / RELEASE_TIME)

	if weight <= 0 or not IsValid(owner) or self:GetRepackAt() > 0 then return end

	local matrix = canopy:GetBoneMatrix(root)

	if not matrix then return end

	local shift = P.Shoulders(owner) - matrix:GetTranslation()

	if shift:LengthSqr() < ATTACHED_MAX * ATTACHED_MAX then
		matrix:SetTranslation(matrix:GetTranslation() + shift * weight)
		canopy:SetBoneMatrix(root, matrix)
	end

	P.HoldToggles(canopy, owner, weight)
end

-- Ajoute à chaque os de la voile le décalage relevé sur le terrain.
function ENT:Drape(canopy)
	local P = ParadoxMRP.Parachute
	local offsets = P.DrapeOffsets(self:GetPos(), self:GetAngles().y, P.GroundPose)
	local bones = {}
	local root, slider = canopy:LookupBone("root"), canopy:LookupBone("glisseur")

	for name, offset in pairs(offsets) do
		local bone = canopy:LookupBone(name)

		if bone then
			local flat = P.GroundPose[name]
			bones[bone] = {offset = offset, reach = math.max(math.sqrt(flat.x * flat.x + flat.y * flat.y), 1)}
		end
	end

	canopy:AddCallback("BuildBonePositions", function(entity)
		if not IsValid(self) then return end

		local origin = entity:GetPos()
		local repacking = self:GetRepackAt() > 0
		local fallen = repacking and 1 or smooth((entity:GetCycle() - 0.1) / 0.55)

		for bone, data in pairs(bones) do
			local matrix = entity:GetBoneMatrix(bone)

			if matrix then
				local pos = matrix:GetTranslation()
				local weight = fallen

				-- Rembobinage : le tissu quitte le relief en revenant vers le joueur.
				if repacking then
					local x, y = pos.x - origin.x, pos.y - origin.y
					weight = math.min(math.sqrt(x * x + y * y) / data.reach, 1)
				end

				matrix:SetTranslation(pos + data.offset * weight)
				entity:SetBoneMatrix(bone, matrix)
			end
		end

		if root then self:FollowOwner(entity, root) end
		if root and slider then layRisers(entity, root, slider, fallen) end
	end)
end

local SETTLE_TIME = 0.5

function ENT:UpdateCanopy()
	local P = ParadoxMRP.Parachute
	local visual = P.Visual()

	if not visual then return end

	if not IsValid(self.Canopy) then
		self.Canopy = ClientsideModel(visual.canopy, RENDERGROUP_OPAQUE)

		if not IsValid(self.Canopy) then return end

		self.Canopy:SetNoDraw(true)

		if visual.animated then self:Drape(self.Canopy) end
	end

	local canopy, repackAt = self.Canopy, self:GetRepackAt()
	canopy:SetSkin(self:GetMotif())
	local pos, angles = self:GetPos(), self:LocalToWorldAngles(Angle(0, visual.yaw, 0))
	local tilt = self.FlightRoll and 1 - smooth((CurTime() - self.TakenAt) / SETTLE_TIME) or 0

	if tilt > 0 then
		-- La voile revient à plat en tournant autour des épaules du porteur.
		local pivot = pos + vector_up * visual.height
		angles:RotateAroundAxis(vector_up, math.AngleDifference(self.FlightYaw, self:GetAngles().y) * tilt)

		local flat = Angle(0, angles.y - visual.yaw, 0)
		angles:RotateAroundAxis(-flat:Right(), self.FlightLean * tilt)
		angles:RotateAroundAxis(flat:Forward(), self.FlightRoll * tilt)
		pos = pivot - angles:Up() * visual.height
	end

	canopy:SetPos(pos)
	canopy:SetAngles(angles)

	if not visual.animated then
		-- Visuel sans animation de chute : la voile s'écrase à plat.
		local fallen = math.Clamp((CurTime() - self:GetLandedAt()) / 1.5, 0, 1)
		local matrix = Matrix()
		matrix:Scale(Vector(visual.scale, visual.scale, visual.scale * Lerp(fallen, 1, 0.06)))
		canopy:EnableMatrix("RenderMultiply", matrix)
	elseif repackAt > 0 then
		play(canopy, "repack")
		canopy:SetCycle(math.Clamp((CurTime() - repackAt) / P.Config.repackTime, 0, 0.999))
	else
		play(canopy, "land")
		canopy:SetCycle(math.Clamp((CurTime() - self:GetLandedAt()) / visual.landTime, 0, 0.999))
	end

	return canopy
end

-- Vue extérieure du porteur : la voile tombe derrière lui, droit sur la caméra. Elle s'efface pendant qu'elle la traverse,
-- et revient une fois posée. Vue de côté ou de face, elle tombe sans rien cacher et reste visible.
local PASS_START, PASS_END, PASS_FADE = 0.2, 1.9, 0.35
local BEHIND_START, BEHIND_RANGE = 0.35, 0.35

function ENT:CameraFade()
	local since = CurTime() - self:GetLandedAt()

	if since > PASS_END + PASS_FADE then return 1 end

	local toCamera = EyePos() - self:GetPos()
	toCamera.z = 0
	toCamera:Normalize()
	local behind = smooth((-toCamera:Dot(self:GetForward()) - BEHIND_START) / BEHIND_RANGE)
	local passing = smooth((since - PASS_START) / PASS_FADE) - smooth((since - PASS_END) / PASS_FADE)

	return 1 - behind * passing
end

function ENT:Draw()
	self:TakeOver()
	local canopy, viewer, visual = self:UpdateCanopy(), LocalPlayer(), ParadoxMRP.Parachute.Visual()
	local outside = viewer:ShouldDrawLocalPlayer()

	if canopy then
		local owned = self:GetChuteOwner() == viewer

		if visual.animated then
			-- Tant que les mains lâchent les commandes, le porteur voit leurs sangles et pas celles-ci.
			local hidden = owned and not outside and CurTime() < self:GetLandedAt() + visual.handsLandTime
			canopy:SetBodygroup(ParadoxMRP.Parachute.LowerGroup, hidden and 1 or 0)
		end

		local alpha = owned and outside and self:CameraFade() or 1

		if alpha > 0 then
			canopy:SetupBones()
			render.SetBlend(alpha)
			canopy:DrawModel()
			render.SetBlend(1)
		end
	end

	if self:GetChuteOwner() ~= viewer or viewer:GetPos():DistToSqr(self:GetPos()) > LABEL_DISTANCE ^ 2 then return end

	local P, now, repackAt = ParadoxMRP.Parachute, CurTime(), self:GetRepackAt()
	local remaining = math.max(0, math.ceil(self:GetExpiresAt() - now))
	local text = repackAt > 0 and "REMBOBINAGE..." or "[E] MAINTENIR POUR REMBOBINER  " .. remaining .. " S"

	-- Trop loin pour rembobiner : on ne promet pas la touche.
	if repackAt <= 0 and viewer:EyePos():DistToSqr(self:GetPos()) > P.Config.repackDistance ^ 2 then
		text = "PARACHUTE  " .. remaining .. " S"
	end

	cam.Start3D2D(self:GetPos() + vector_up * (outside and LABEL_ABOVE or LABEL_HEIGHT), Angle(0, EyeAngles().y - 90, 90), LABEL_SCALE)
		draw.SimpleTextOutlined(text, "DermaLarge", 0, 0, TEXT_COLOR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

		if repackAt > 0 then
			local done = math.Clamp((now - repackAt) / P.Config.repackTime, 0, 1)
			surface.SetDrawColor(BAR_BACK)
			surface.DrawRect(-BAR_WIDTH * 0.5, 24, BAR_WIDTH, BAR_HEIGHT)
			surface.SetDrawColor(BAR_FRONT)
			surface.DrawRect(-BAR_WIDTH * 0.5, 24, BAR_WIDTH * done, BAR_HEIGHT)
		end
	cam.End3D2D()
end

