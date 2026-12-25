-- oink.industries
-- lua source: lua/zph/cl_finger.lua
-- Палець: ліва рука тягнеться за курсором із легкою інерцією.
-- Це окрема копія рук, бо ліва рука на в'юмоделі прив'язана до правої: так вона не залежить від хвату,
-- плече лишається за кадром, а передпліччя заходить знизу зліва. Бачить лише сам гравець.
local UI = ZPH.UI

local cv_finger = CreateClientConVar("zph_finger", "1", true, false, "1 = your left index finger follows the phone cursor", 0, 1)
function ZPH.FingerEnabled() return cv_finger:GetBool() end

-- Висота кінчика над склом: у спокої і в момент натискання
local HOVER, PRESS = 0.55, 0.06
local FOLLOW = 20
local HIDE_SHIFT = 14

-- Складання Duo: рука бере вільний край половинки і веде її. Відпускає трохи раніше, ніж половинка сяде на місце.
local FOLD_LET_GO = 0.8
local FOLD_REACH_SPEED = 7
-- Висота хвату на краю, частка висоти екрана: близький до камери край видно великим, і нижче палець виходив би за кадр
local FOLD_GRAB_UP = 0.06

local P = "ValveBiped.Bip01_"
local state = { k = 0, press = HOVER, fold = 0, grip = -1 }
local cm

local function Remove()
	if IsValid(cm) then cm:Remove() end
	cm = nil
	state.cal = nil
	state.grip = -1
end
ZPH.RemoveFinger = Remove

local function SetAng(e, name, ang)
	local b = e:LookupBone(P .. name)
	if b then e:ManipulateBoneAngles(b, ang) end
end

-- Жест: вказівний прямий, решта пальців зігнута. Права рука не потрібна: стискаємо її в точку.
local function PoseHand(e)
	for i = 0, e:GetBoneCount() - 1 do
		if string.find(e:GetBoneName(i), "_R_", 1, true) then e:ManipulateBoneScale(i, vector_origin) end
	end
	SetAng(e, "L_Finger1", Angle(0, 14, 0))
	SetAng(e, "L_Finger11", Angle(0, 40, 0))
	SetAng(e, "L_Finger12", Angle(0, 24, 0))
	for i = 2, 4 do
		SetAng(e, "L_Finger" .. i, Angle(0, -22, 0))
		SetAng(e, "L_Finger" .. i .. "1", Angle(0, -46, 0))
		SetAng(e, "L_Finger" .. i .. "2", Angle(0, -34, 0))
	end
end

-- Великий палець: g = 0 відведений (показує пальцем), g = 1 притиснутий до вказівного (тримає край половинки).
-- Вказівний лишається на місці: кінчик виміряний для нього.
local THUMB_POINT, THUMB_PINCH = Angle(16, -14, 0), Angle(30, 10, 0)
local THUMB2_POINT, THUMB2_PINCH = Angle(0, -22, 0), Angle(0, -6, 0)
local function SetGrip(e, g)
	if state.grip == g then return end
	state.grip = g
	SetAng(e, "L_Finger0", LerpAngle(g, THUMB_POINT, THUMB_PINCH))
	SetAng(e, "L_Finger01", LerpAngle(g, THUMB2_POINT, THUMB2_PINCH))
end

-- Вільний край половинки, що рухається. Положення кістки у відкритому стані міряємо один раз, а далі
-- повертаємо край за нею: шарнір іде не рівномірно, і так рука завжди точно на краї.
local function FoldEdge(model, def)
	local bone = model:LookupBone("left")
	if not bone then return end
	if model.ZPHLeftInv == nil then
		local pos, ang = model:GetPos(), model:GetAngles()
		model:SetPos(vector_origin)
		model:SetAngles(angle_zero)
		ZPH.PosePhone(model, def, 1)
		model:InvalidateBoneCache()
		model:SetupBones()
		local rest = model:GetBoneMatrix(bone)
		model.ZPHLeftInv = rest and rest:GetInverse() or false
		model:SetPos(pos)
		model:SetAngles(ang)
		ZPH.PosePhone(model, def, ZPH.FoldK)
		model:InvalidateBoneCache()
		model:SetupBones()
	end
	local m = model:GetBoneMatrix(bone)
	if not m or not model.ZPHLeftInv then return end
	local open = def.open
	return (m * model.ZPHLeftInv) * Vector(open.x + 0.1, open.w / 2 + 0.12, open.h * FOLD_GRAB_UP)
end

local function BonePos(e, name)
	local b = e:LookupBone(P .. name)
	local m = b and e:GetBoneMatrix(b)
	if m then return m:GetTranslation(), m end
end

local function Basis(a, b, c)
	local m = Matrix()
	m:SetField(1, 1, a.x) m:SetField(2, 1, a.y) m:SetField(3, 1, a.z)
	m:SetField(1, 2, b.x) m:SetField(2, 2, b.y) m:SetField(3, 2, b.z)
	m:SetField(1, 3, c.x) m:SetField(2, 3, c.y) m:SetField(3, 3, c.z)
	return m
end

-- Запам'ятовуємо, де в моделі кінчик вказівного і куди дивиться долоня
local function Calibrate()
	cm:SetPos(vector_origin)
	cm:SetAngles(angle_zero)
	cm:SetupBones()
	local hand = BonePos(cm, "L_Hand")
	local index, im = BonePos(cm, "L_Finger12")
	local base = BonePos(cm, "L_Finger1")
	local pinky = BonePos(cm, "L_Finger4")
	if not (hand and index and base and pinky) then return false end
	local tip = index + im:GetAngles():Forward() * 0.75
	local u = (tip - hand):GetNormalized()
	local t = base - pinky
	t = (t - u * t:Dot(u)):GetNormalized()
	local p = u:Cross(t):GetNormalized()
	state.cal = { tip = tip, inv = Basis(u, t, p):GetInverse() }
	return state.cal.inv ~= nil
end

-- Outfitter ставить рукам свою модель лише перед їх малюванням (PreDrawPlayerHands), тож hands:GetModel()
-- між кадрами буває ще серверною; беремо ту, яку він вибрав, щоб палець був тими ж руками, що й тримають телефон
local validHands = {}
local function HandsModel(ply, hands)
	local of = ply.outfitter_hands
	local mdl = istable(of) and of.mdl
	if isstring(mdl) and mdl ~= "" then
		-- "ні" не запам'ятовуємо: модель може ще монтуватись
		if not validHands[mdl] then validHands[mdl] = util.IsValidModel(mdl) or nil end
		if validHands[mdl] then return mdl end
	end
	return hands:GetModel()
end

local function Ensure()
	local ply = LocalPlayer()
	local hands = ply:GetHands()
	if not IsValid(hands) then return false end
	local mdl = HandsModel(ply, hands)
	if IsValid(cm) and cm:GetModel() ~= mdl then Remove() end
	if not IsValid(cm) then
		cm = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if not IsValid(cm) then return false end
		cm:SetNoDraw(true)
		cm:SetSkin(hands:GetSkin())
		for i = 0, hands:GetNumBodyGroups() - 1 do cm:SetBodygroup(i, hands:GetBodygroup(i)) end
		cm.GetPlayerColor = function() return ply:GetPlayerColor() end
		PoseHand(cm)
		SetGrip(cm, 0)
	end
	if not state.cal and not Calibrate() then return false end
	return true
end

-- Малює руку. Q - центр екрана, F - від глядача до екрана, R і U - вправо і вгору, w і h - розмір екрана.
-- model - модель телефона: за її шарніром рука веде половинку Duo.
function ZPH.DrawFinger(Q, F, R, U, w, h, model)
	local dt = math.min(FrameTime(), 0.05)
	local phone = ZPH.Phone
	local fa = ZPH.FoldAnim
	local big = ZPH.BigScreenOn and ZPH.BigScreenOn()
	local foldWant = fa ~= nil and IsValid(model) and fa.t < FOLD_LET_GO and not big
	local want = foldWant or (cv_finger:GetBool() and IsValid(phone) and ZPH.CursorOn and not big)
	state.k = math.Approach(state.k, want and 1 or 0, dt * (foldWant and FOLD_REACH_SPEED or 4))
	state.fold = math.Approach(state.fold, foldWant and 1 or 0, dt * FOLD_REACH_SPEED)
	if state.k <= 0.001 then return end
	if not Ensure() then return end
	SetGrip(cm, math.Round(state.fold, 2))

	local W, H = 1, 1
	if IsValid(phone) then W, H = phone:GetSize() end
	local cx, cy = IsValid(phone) and ZPH.Cur.x / W or 0.5, IsValid(phone) and ZPH.Cur.y / H or 0.62
	if not state.x then state.x, state.y = cx, cy end
	-- легка інерція: кінчик трохи запізнюється за курсором
	local follow = 1 - math.exp(-FOLLOW * dt)
	state.x = state.x + (cx - state.x) * follow
	state.y = state.y + (cy - state.y) * follow
	state.press = Lerp(1 - math.exp(-26 * dt), state.press, ZPH.PressHeld and PRESS or HOVER)

	local e = state.k * state.k * (3 - 2 * state.k)
	local target = Q + R * ((state.x - 0.5) * w) + U * ((0.5 - state.y) * h) - F * state.press
	-- рука зникає вниз і вліво, коли курсор вимкнено
	target = target - (R * 0.55 + U * 0.85) * HIDE_SHIFT * (1 - e)

	if state.fold > 0 and IsValid(model) then
		local edge = FoldEdge(model, ZPH.MyPhone())
		if edge then
			local g = state.fold * state.fold * (3 - 2 * state.fold)
			target = LerpVector(g, target, edge)
		end
	end

	-- передпліччя йде від точки зліва знизу, ближче до глядача
	local anchor = Q - R * (w * 0.5 + 6.5) - U * (h * 0.5 + 7) - F * 6
	-- половинку рука веде знизу: збоку вона ховалась би за цією ж половинкою, коли та повернута до глядача
	if state.fold > 0 then
		local g = state.fold * state.fold * (3 - 2 * state.fold)
		anchor = LerpVector(g, anchor, target - U * 12 - R * 2.5 - F * 3)
	end
	local u = (target - anchor):GetNormalized()
	local p = (F - u * F:Dot(u)):GetNormalized()
	local t = p:Cross(u):GetNormalized()

	local rot = Basis(u, t, p) * state.cal.inv
	local ang = rot:GetAngles()
	cm:SetAngles(ang)
	cm:SetPos(target - rot * state.cal.tip)
	cm:SetupBones()
	cm:DrawModel()
end

-- Гравець прибрав телефон: копія більше не потрібна
hook.Add("Think", "ZPH_FingerCleanup", function()
	if not IsValid(cm) then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then Remove() return end
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "zph_phone" then Remove() end
end)

