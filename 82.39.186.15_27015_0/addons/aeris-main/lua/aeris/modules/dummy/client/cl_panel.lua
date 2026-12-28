-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/dummy/client/cl_panel.lua
local CFG = Aeris.Dummy.Config
local CLASSES = {"ent_aeris_dummy_small", "ent_aeris_dummy_medium", "ent_aeris_dummy_large"}
local TITLE = "Mannequin d'entraînement"
local MIN_SCALE = 0.17
local MAX_SCALE = 0.7
local SCALE_PER_UNIT = 0.0007
local REFERENCE_HEIGHT = 1080
local MIN_COMBO_TIME = 1
local WIDTH = 500
local HEIGHT = 236
local IDLE_HEIGHT = 112
local RADIUS = 22
local COLOR_BACK = Color(11, 26, 56, 225)
local COLOR_LINE = Color(255, 255, 255, 40)
local COLOR_SOFT = Color(178, 200, 232)
local COLOR_CRIT = Color(255, 200, 40)

local function resetCombo(dummy)
	dummy.combo = {total = 0, hits = 0, last = 0, startedAt = CurTime()}

	return dummy.combo
end

net.Receive("Aeris.Dummy:Hit", function()
	local dummy = net.ReadEntity()
	local damage = net.ReadUInt(16)
	local isCrit = net.ReadBool()
	if not IsValid(dummy) then return end

	local combo = dummy.combo
	if not combo or CurTime() - combo.lastAt > CFG.ComboReset then combo = resetCombo(dummy) end

	combo.total = combo.total + damage
	combo.hits = combo.hits + 1
	combo.last = damage
	combo.isCrit = isCrit
	combo.lastAt = CurTime()
end)

net.Receive("Aeris.Dummy:Sway", function()
	local dummy = net.ReadEntity()
	local attacker = net.ReadEntity()
	if not IsValid(dummy) or not IsValid(attacker) or not dummy.StartSway then return end

	dummy:StartSway(attacker)
end)

local function drawText(text, size, weight, x, y, color, alignX)
	draw.SimpleText(text, Aeris:Font(size, weight), RY(x), RY(y), color, alignX or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawBack(height)
	Argon.RNDX.Draw(RY(RADIUS), RY(-WIDTH / 2), RY(-height), RY(WIDTH), RY(height), COLOR_BACK)
end

local function drawIdle()
	drawBack(IDLE_HEIGHT)
	drawText(TITLE, 34, "Bold", 0, -74, color_white)
	drawText("Attaque-le pour mesurer tes dégâts", 26, "Medium", 0, -36, COLOR_SOFT)
end

local function drawCombo(combo)
	local dps = combo.total / math.max(combo.lastAt - combo.startedAt, MIN_COMBO_TIME)
	local label = combo.isCrit and "DERNIER COUP, CRITIQUE" or "DERNIER COUP"
	local hits = combo.hits > 1 and " coups" or " coup"

	drawBack(HEIGHT)
	drawText(label, 25, "SemiBold", 0, -210, COLOR_SOFT)
	drawText(combo.last, 84, "ExtraBold", 0, -156, combo.isCrit and COLOR_CRIT or color_white)

	surface.SetDrawColor(COLOR_LINE)
	surface.DrawRect(RY(-WIDTH / 2 + RADIUS), RY(-106), RY(WIDTH - RADIUS * 2), 2)
	surface.DrawRect(0, RY(-94), 2, RY(76))

	drawText("TOTAL, " .. combo.hits .. hits, 25, "SemiBold", -WIDTH / 4, -82, COLOR_SOFT)
	drawText(combo.total, 50, "Bold", -WIDTH / 4, -38, color_white)
	drawText("PAR SECONDE", 25, "SemiBold", WIDTH / 4, -82, COLOR_SOFT)
	drawText(math.Round(dps, 1), 50, "Bold", WIDTH / 4, -38, color_white)
end

local function drawPanels(dummies, eye, ang)
	for _, dummy in ipairs(dummies) do
		local distance = eye:Distance(dummy:GetPos())
		if dummy:IsDormant() or distance > CFG.Panel.Distance then continue end

		local pos = dummy:GetPos() + Vector(0, 0, dummy:OBBMaxs().z + CFG.Panel.Height)
		local scale = math.Clamp(distance * SCALE_PER_UNIT, MIN_SCALE, MAX_SCALE) * REFERENCE_HEIGHT / ScrH()
		local combo = dummy.combo

		cam.Start3D2D(pos, ang, scale)
			if combo and CurTime() - combo.lastAt <= CFG.ComboReset then
				drawCombo(combo)
			else
				drawIdle()
			end
		cam.End3D2D()
	end
end

hook.Add("PostDrawTranslucentRenderables", "aeris/dummy/draw-panel", function(_, isSkybox)
	if isSkybox or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	local eye = EyePos()
	local ang = Angle(0, EyeAngles().y - 90, 90)
	for _, class in ipairs(CLASSES) do
		drawPanels(Aeris.GetByClass(class), eye, ang)
	end
end)

