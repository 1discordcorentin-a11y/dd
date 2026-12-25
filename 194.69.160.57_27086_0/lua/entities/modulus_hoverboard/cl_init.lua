-- oink.industries
-- lua source: lua/entities/modulus_hoverboard/cl_init.lua

include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

local glow = Material("modulus_hoverboard/glow")
local trail = Material("modulus_hoverboard/trail")
local cv_developer = GetConVar("cl_hoverboard_developer")

local g_HoverEffects = {}

local LocalBoard = nil

local ViewDistanceTarget = 0
local LastViewBoard = nil
local cv_viewdist

local function SetLocalBoard(board)
	if LocalBoard == board then return end
	LocalBoard = board
	Hoverboard_SetGroupEnabled("riding", board ~= nil)

	if board == nil then
		local lp = LocalPlayer()
		if IsValid(lp) then lp.ShouldDisableLegs = false end
	elseif board ~= LastViewBoard then
		LastViewBoard = board
		cv_viewdist = cv_viewdist or GetConVar("hoverboard_viewdist")
		ViewDistanceTarget = math.Clamp(cv_viewdist and cv_viewdist:GetFloat() or 128, 64, 256)
	end
end

local effectfiles = file.Find("entities/modulus_hoverboard/effects/*.lua", "LUA")
for _, filename in pairs(effectfiles) do

	local old_effect = EFFECT

	EFFECT = {}

	function EFFECT:new()
		local obj = {}
		setmetatable(obj, self)
		self.__index = self

		return obj
	end

	include("effects/" .. filename)

	local _, _, effectname = string.find(filename, "([%w_]*)%.lua") -- store

	g_HoverEffects[effectname] = EFFECT

	EFFECT = old_effect -- restore

end

function ENT:Initialize()
	-- hover sound
	self.HoverSoundFile = "weapons/gauss/chargeloop.wav"
	self.HoverSound = CreateSound(self, self.HoverSoundFile)
	self.HoverSoundPlaying = false

	-- grind soud
	self.GrindSoundFile = "physics/metal/metal_grenade_scrape_smooth_loop1.wav"
	self.GrindSound = CreateSound(self, self.GrindSoundFile)
	self.GrindSoundPlaying = false

	-- boost sound
	self.BoostOffSoundFile = "npc/scanner/scanner_nearmiss1.wav"
	self.BoostOnSoundFile = "npc/scanner/scanner_nearmiss2.wav"
	self.BoostSoundFile = "ambient/levels/labs/teleport_rings_loop2.wav"
	self.BoostSound = CreateSound(self, self.BoostSoundFile)

	-- effects list
	self.Effects = {}
	self.EffectsInitialized = false

	-- setup
	--self:SetShouldDrawInViewMode( true ) FIXME
	self:SetRenderBounds(Vector(-24, -8, -16), Vector(24, 8, 16))
end

function ENT:OnRemove(fullUpdate)
	self.HoverSound:Stop()
	self.GrindSound:Stop()
	self.BoostSound:Stop()

	if LocalBoard == self then SetLocalBoard(nil) end

	if not fullUpdate then
		for _, effect in pairs(self.Effects) do
			if effect.Emitter then effect.Emitter:Finish() end
		end
	end
end

function ENT:GetBoardVelocity()
	return self.ClientSpeed or 0
end

function ENT:Think()
	local lp = LocalPlayer()
	if IsValid(lp) and self:GetDriver() == lp then
		SetLocalBoard(self)
	elseif LocalBoard == self then
		SetLocalBoard(nil)
	end

	local pos = self:GetPos()
	local dt = FrameTime()
	if self.SpeedPos and dt > 0 then
		local inst = math.min(pos:Distance(self.SpeedPos) / dt, 3000)
		self.ClientSpeed = Lerp(math.min(dt * 10, 1), self.ClientSpeed or inst, inst)
	end
	self.SpeedPos = pos

	-- check grind time
	if self:GetScraping() then

		-- not playing
		if not self.GrindSoundPlaying then

			-- play it
			self.GrindSound:Play()
			self.GrindSoundPlaying = true

		end

	else

		-- still playing
		if self.GrindSoundPlaying then

			-- stop
			self.GrindSound:Stop()
			self.GrindSoundPlaying = false

		end

	end

	-- check sound is playing
	if not self.HoverSoundPlaying and not self:IsGrinding() then

		-- setup sound
		self.HoverSound:SetSoundLevel(60)
		self.HoverSound:Play()
		self.HoverSoundPlaying = true

	elseif self.HoverSoundPlaying and self:IsGrinding() then

		-- stop playing
		self.HoverSound:Stop()
		self.HoverSoundPlaying = false

	else

		if self:WaterLevel() == 0 then

			-- current speed
			local speed = self:GetBoardVelocity()

			-- fractional speed
			speed = speed / 700

			-- calculate speed sound
			local soundspeed = math.Clamp(80 + (speed * 55), 80, 160)

			-- update
			self.HoverSound:ChangePitch(soundspeed, 0)

		else

			self.HoverSound:ChangePitch(0, 0)

		end

	end

	-- check sound
	if self.HoverSoundPlaying and self:GetUp().z < 0.33 then

		-- stop sound
		self.HoverSound:Stop()
		self.HoverSoundPlaying = false

	end

	local boosting = self:GetBoostActive()
	if boosting ~= self.BoostSoundPlaying then

		if boosting then
			self.BoostSound:Play()
			if self.BoostSoundPlaying ~= nil then self:EmitSound(self.BoostOnSoundFile) end
		else
			self.BoostSound:Stop()
			if self.BoostSoundPlaying ~= nil then self:EmitSound(self.BoostOffSoundFile) end
		end

		self.BoostSoundPlaying = boosting

	end

	if not self.EffectsInitialized then

		local model = self:GetModel()
		if model and model ~= "" then

			self.EffectsInitialized = true

			local info = Hoverboard_GetType(model)
			if info then

				for i = 1, 16 do

					local data = info["effect_" .. i]
					if data then

						local fx = g_HoverEffects[data.effect or "trail"]
						if not fx then error("Couldn't init effect " .. tostring(data.effect)) end

						local effect = fx:new()
						effect.Board = self
						effect:Init(data.position or Vector(0, 0, 0), data.normal or Vector(0, 0, 1), data.scale or 1)

						self.Effects[i] = effect

					end

				end

			end

		end

	end

	-- run effect think
	for _, effect in pairs(self.Effects) do effect:Think(_) end

	-- think
	self:NextThink(UnPredictedCurTime())
	return true
end

function ENT:Draw(flags)
	self:DrawModel(flags)

	if halo.RenderedEntity() == self then return end

	for _, effect in pairs(self.Effects) do effect:Render() end

	if cv_developer:GetFloat() == 1 then

		-- for each hover point
		for i = 1, #self.ThrusterPoints do

			--local point = phys:LocalToWorld( self.ThrusterPoints[ i ].Pos )
			local point = self:GetThruster(i)

			local tracelen = tonumber(self:GetHoverHeight()) - (self.ThrusterPoints[i].Diff or 0)

			-- trace for solid
			local trace = {
				start = point,
				endpos = point - Vector(0, 0, tracelen),
				mask = MASK_NPCWORLDSTATIC

			}
			local tr = util.TraceLine(trace)

			local color = Color(128, 255, 128, 255)
			if tr.Hit then
				color = Color(255, 128, 128, 255)
			end

			local scale = (self.ThrusterPoints[i].Spring or 1) * 0.5
			local sprite = 16 * scale
			local beam = 4 * scale

			-- render
			cam.IgnoreZ(true)
			render.SetMaterial(glow)
			render.DrawSprite(point, sprite, sprite, color)
			render.DrawSprite(tr.HitPos, sprite, sprite, color)
			render.SetMaterial(trail)
			render.DrawBeam(point, tr.HitPos, beam, 0, 1, color)
			cam.IgnoreZ(false)

		end

	end
end

function ENT:DrawTranslucent(flags)
	self:Draw(flags)
end

local blocked = {
	"phys_swap",
	"slot",
	"invnext",
	"invprev",
	"lastinv",
	"gmod_tool",
	"gmod_toolmode"
}
Hoverboard_GroupHook("riding", "PlayerBindPress", "Hoverboard_PlayerBindPress", function(ply, bind, pressed)
	local board = ply:GetNWEntity("ScriptedVehicle")

	-- make sure they are using the hoverboard
	if not IsValid(board) or board:GetClass() ~= "modulus_hoverboard" then return end

	-- loop
	for _, block in pairs(blocked) do

		-- found?
		if bind:find(block) then return true --[[ block ]] end

	end
end)

local function HoverboardDevHUD()
	if cv_developer:GetFloat() ~= 1 then return end

	-- trace
	local tr = LocalPlayer():GetEyeTrace()

	-- check for board
	if IsValid(tr.Entity) and tr.Entity:GetClass() == "modulus_hoverboard" then

		local pos = tr.Entity:WorldToLocal(tr.HitPos) -- get coordinates
		local text = ("Coords: %s"):format(tostring(pos)) -- build string

		-- draw text
		draw.SimpleText(text, "Default",
			ScrW() * 0.5, (ScrH() * 0.5) + 100,
			Color(255, 255, 255, 255),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)

	end
end

local function UpdateDevHUD()
	if cv_developer:GetFloat() == 1 then
		hook.Add("HUDPaint", "Hoverboard_HUDPaint", HoverboardDevHUD)
	else
		hook.Remove("HUDPaint", "Hoverboard_HUDPaint")
	end
end
cvars.AddChangeCallback("cl_hoverboard_developer", UpdateDevHUD, "Hoverboard_DevHUD")
UpdateDevHUD()

Hoverboard_GroupHook("riding", "ShouldDrawLocalPlayer", "hoverboards_draw", function()
	if IsValid(LocalPlayer():GetNWEntity("ScriptedVehicle")) then return false end
end)

local ClientsideViewDistance = 0
local camMins, camMaxs = Vector(-4, -4, -4), Vector(4, 4, 4)

Hoverboard_GroupHook("riding", "CreateMove", "Hoverboards_ViewDistance", function(cmd)
	local wheel = cmd:GetMouseWheel()
	if wheel == 0 then return end

	ViewDistanceTarget = math.Clamp(ViewDistanceTarget - wheel * 10, 64, 256)
end)

Hoverboard_GroupHook("riding", "CalcView", "__111hoverboards_calcview", function(ply, campos, ang, fov)
	local ent = ply:GetNWEntity("ScriptedVehicle")

	ply.ShouldDisableLegs = false -- For some legs mod?
	if not IsValid(ent) or ent:GetClass() ~= "modulus_hoverboard" then return end
	if ply:InVehicle() or not ply:Alive() or ply:GetViewEntity() ~= ply then return end
	ply.ShouldDisableLegs = true

	-- Smooth the view distance
	if ClientsideViewDistance <= 0 then ClientsideViewDistance = ViewDistanceTarget end

	local change = math.max(math.abs(ClientsideViewDistance - ViewDistanceTarget) / 20, 0.1)
	ClientsideViewDistance = math.Approach(ClientsideViewDistance, ViewDistanceTarget, change)

	-- Camera position
	local tr_up = util.TraceHull({
		start = ent:GetPos(),
		endpos = ent:GetPos() + Vector(0, 0, 64),
		filter = { ent, ply },
		mask = MASK_NPCWORLDSTATIC,
		mins = camMins,
		maxs = camMaxs
	})

	local dir = ang:Forward()
	local origin = tr_up.HitPos
	local pos = origin - (dir * ClientsideViewDistance)

	-- Shake their view
	local speed = ent:GetBoardVelocity() - 500
	if ent:IsBoosting() and speed > 0 and ent:GetBoostShake() then

		local power = 14 * (speed / 700)

		local x = math.Rand(-power, power) * 0.1
		local y = math.Rand(-power, power) * 0.1
		local z = math.Rand(-power, power) * 0.1

		pos = pos + Vector(x, y, z)

	end

	-- Keep the camera outside of walls
	local tr = util.TraceHull({
		start = origin,
		endpos = pos,
		filter = { ent, ply },
		mask = MASK_NPCWORLDSTATIC,
		mins = camMins,
		maxs = camMaxs
	})

	-- We are too close to the camera from this point of view, try tracing from the board
	if tr.Fraction < 0.01 then
		tr = util.TraceHull({
			start = ent:GetPos(),
			endpos = pos,
			filter = { ent, ply },
			mask = MASK_NPCWORLDSTATIC,
			mins = camMins,
			maxs = camMaxs
		})
	end

	return {
		origin = tr.HitPos,
		angles = dir:Angle(),
		fov = fov
	}
end)


