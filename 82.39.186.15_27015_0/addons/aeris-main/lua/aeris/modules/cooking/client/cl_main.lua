-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cooking/client/cl_main.lua
local Cooking = Aeris.Cooking
local CFG = Cooking.Config
local FADE_TIME = 0.15
local CARD_W, CARD_H, CARD_BOTTOM = 380, 76, 40
local ICON_SIZE = 60
local STEAM_INTERVAL = 0.07
local STEAM_DISTANCE = 1200
local STEAM_SPREAD = 7
local STEAM_MATERIALS = {}
for i = 1, 9 do
	STEAM_MATERIALS[i] = string.format("particle/smokesprites_%04d", i)
end

local jobs = {}
local target
local shown = 0
local lastJob
local nextSteam = 0

net.Receive("Aeris.Cooking:State", function()
	local kitchen, cook = net.ReadEntity(), net.ReadEntity()
	local index, duration = net.ReadUInt(Cooking.RECIPE_BITS), net.ReadFloat()
	if not IsValid(kitchen) then return end

	jobs[kitchen] = duration > 0 and {
		cook = cook,
		recipe = CFG.Recipes[index],
		start = CurTime(),
		finish = CurTime() + duration
	} or nil
end)

local function getOwnJob()
	for kitchen, job in pairs(jobs) do
		if IsValid(kitchen) and job.cook == LocalPlayer() and CurTime() < job.finish then return job end
	end
end

function Cooking:IsCooking()
	return shown > 0
end

function Cooking:HasTarget()
	return target ~= nil
end

local function findTarget()
	local isBlocked = not Aeris.HUD.ShouldDraw() or vgui.CursorVisible() or Aeris.Houses.Furniture.IsPlacing()
	if isBlocked or getOwnJob() then return end

	local entity = LocalPlayer():GetEyeTrace().Entity
	if Cooking:GetKitchen(entity) and Cooking:CanReach(LocalPlayer(), entity) then return entity end
end

hook.Add("PlayerBindPress", "aeris/cooking/open-menu", function(_, bind, isPressed)
	if bind ~= CFG.Bind or not isPressed or not IsValid(target) then return end

	Cooking:OpenMenu(target)

	return true
end)

local function drawJob(job)
	local colors = Aeris.HUD.Colors
	local width, height, pad, icon = RY(CARD_W), RY(CARD_H), RY(8), RY(ICON_SIZE)
	local x, y = (ScrW() - width) / 2, ScrH() - height - RY(CARD_BOTTOM) + RY(10) * (1 - shown)
	local textX = x + pad * 2 + icon
	local fraction = math.Clamp(math.TimeFraction(job.start, job.finish, CurTime()), 0, 1)

	surface.SetAlphaMultiplier(shown)
	Argon.RNDX.DrawShadows(RY(18), x, y + RY(3), width, height, colors.Shadow, RY(10), RY(20))
	Argon.RNDX.Draw(RY(18), x, y, width, height, colors.Panel)
	Argon.RNDX.DrawMaterial(0, x + pad, y + pad, icon, icon, color_white,
		Argon:Material(Aeris.Items[job.recipe.class].icon))
	draw.SimpleText(job.recipe.name, Aeris:Font(21, "Bold"), textX, y + RY(20), colors.Ink, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	draw.SimpleText("Ça mijote…", Aeris:Font(18, "SemiBold"), textX, y + RY(42), colors.Muted, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	Aeris.Activities:DrawBar(textX, y + height - RY(18), x + width - RY(16) - textX, RY(7), fraction)
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/cooking/hud", function()
	if not Argon or not Argon.RNDX then return end

	target = findTarget()
	if target and not Aeris.Activities:HasRecentGain() then
		Aeris.HUD.DrawKeyHints({{
			key = string.upper(input.LookupBinding(CFG.Bind) or "?"),
			text = "Cuisiner"
		}})
	end

	local job = getOwnJob()
	lastJob = job or lastJob
	shown = math.Approach(shown, job and 1 or 0, FrameTime() / FADE_TIME)
	if shown > 0 then drawJob(lastJob) end
end)

local function emitSteam(kitchen)
	local item = Aeris.Houses.Furniture.ById[kitchen:GetItemId()]
	local pos = kitchen:LocalToWorld(item.kitchen.steam)
	local emitter = ParticleEmitter(pos)
	local puff = emitter:Add(
		STEAM_MATERIALS[math.random(#STEAM_MATERIALS)],
		pos + VectorRand(-STEAM_SPREAD, STEAM_SPREAD) * Vector(1, 1, 0)
	)
	emitter:Finish()
	if not puff then return end

	puff:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(16, 28)))
	puff:SetDieTime(math.Rand(1.2, 2))
	puff:SetStartAlpha(math.random(45, 75))
	puff:SetEndAlpha(0)
	puff:SetStartSize(math.Rand(2, 4))
	puff:SetEndSize(math.Rand(12, 18))
	puff:SetRoll(math.Rand(0, math.pi * 2))
	puff:SetRollDelta(math.Rand(-0.5, 0.5))
	puff:SetAirResistance(20)
end

hook.Add("Think", "aeris/cooking/steam", function()
	if not next(jobs) or CurTime() < nextSteam then return end

	nextSteam = CurTime() + STEAM_INTERVAL
	for kitchen, job in pairs(jobs) do
		if not IsValid(kitchen) or CurTime() >= job.finish then
			jobs[kitchen] = nil
		elseif not kitchen:IsDormant() and kitchen:GetPos():DistToSqr(EyePos()) < STEAM_DISTANCE ^ 2 then
			emitSteam(kitchen)
		end
	end
end)

