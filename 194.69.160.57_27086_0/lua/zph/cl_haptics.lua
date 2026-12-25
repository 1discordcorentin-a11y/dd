-- oink.industries
-- lua source: lua/zph/cl_haptics.lua
-- Вібрація: на вхідне повідомлення, дзвінок чи запрошення телефон дрижить у руці двома короткими імпульсами,
-- а схований у кишені - гудить (чути лише гравцеві). Focus і авіарежим її вимикають, як сповіщення.
-- Вимикається в Settings > Sounds (zph_vibrate).
local UI = ZPH.UI

local cv_vib = CreateClientConVar("zph_vibrate", "1", true, false, "1 = the phone vibrates on messages and calls", 0, 1)
-- телефон у руці ледь рухається і погойдується на ходу (VMUpdate у cl_phone.lua)
local cv_motion = CreateClientConVar("zph_phone_motion", "1", true, false, "1 = the phone in your hand sways a little when you walk", 0, 1)
function ZPH.MotionOn() return cv_motion:GetBool() end

-- два імпульси, як у звуку vibrate.wav
local PULSES = { { 0, 0.16 }, { 0.24, 0.40 } }
local LEN = 0.42
local buzzT0 = -10

local function Quiet()
	return ZPH.CtlGet and (ZPH.CtlGet("focus") or ZPH.CtlGet("air"))
end

local function PhoneInHand()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == "zph_phone"
end

function ZPH.Buzz(force)
	if not cv_vib:GetBool() then return end
	if not force and Quiet() then return end
	local now = RealTime()
	if now - buzzT0 < LEN then return end
	buzzT0 = now
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	-- у руці гудіння тихіше: його вже видно
	local vol = PhoneInHand() and 0.18 or 0.45
	ply:EmitSound("zph/vibrate.wav", 55, 100, vol * math.Clamp((ZPH.Volume or 70) / 100, 0.2, 1), CHAN_STATIC)
end

-- зсув телефона в руці зараз: від -1 до 1
function ZPH.BuzzOffset()
	local t = RealTime() - buzzT0
	if t < 0 or t > LEN then return 0 end
	local env = 0
	for _, p in ipairs(PULSES) do
		if t >= p[1] and t <= p[2] then
			local k = (t - p[1]) / (p[2] - p[1])
			env = math.max(env, math.min(1, k * 10) * math.min(1, (1 - k) * 8))
		end
	end
	return env * (math.sin(t * 2 * math.pi * 34) * 0.7 + math.sin(t * 2 * math.pi * 53) * 0.3)
end

-- Вхідні події: повідомлення, Telegram, дзвінки та всі запрошення
local function Wrap(name)
	local orig = ZPH[name]
	if not orig or ZPH["_buzz_" .. name] then return end
	ZPH["_buzz_" .. name] = orig
	ZPH[name] = function(...)
		ZPH.Buzz()
		return orig(...)
	end
end

hook.Add("InitPostEntity", "ZPH_HapticsWrap", function()
	Wrap("MsgPopup")
	Wrap("ShowInvite")
end)
-- на випадок перезавантаження Lua посеред гри
timer.Simple(0, function()
	Wrap("MsgPopup")
	Wrap("ShowInvite")
end)

