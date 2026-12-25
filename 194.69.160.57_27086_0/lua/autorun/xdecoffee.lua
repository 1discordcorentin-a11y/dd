-- oink.industries
-- lua source: lua/autorun/xdecoffee.lua
--[[
	Coffee Mod by LemonCola3424(XDE)
	All thirdparty content belongs to their respective owners
--]]

if CLIENT then
	xdecf_mats = {
		["liquid"] = Material("models/xdeedited/flask_liquid2"),
		["coffee"] = Material("xdeedited/coffee.png"),
		["meter"] = Material("xdeedited/meter.png"),
		["water"] = Material("xdeedited/water.png"),
		["beans"] = Material("xdeedited/beans.png"),
		["effect"] = Material("effects/splash4"),
		["light"] = Material("particle/particle_glow_05_addnofog"),
		["smoke"] = Material("particle/particle_smokegrenade"),
	}
	xdecf_langs = {}
	xdecf_langs["zh-CN"] = {
		["Category"] = "咖啡", ["E1"] = "咖啡机", ["E2"] = "咖啡壶", ["E8"] = "贩卖机",
		["E3"] = "咖啡杯", ["E4"] = "咖啡豆", ["E5"] = "水壶", ["E6"] = "液体", ["E7"] = "罐装咖啡", ["E9"] = "烧水壶",
		["E10"] = "速溶咖啡",
	}
	xdecf_langs["en"] = {
		["Category"] = "Coffee", ["E1"] = "Coffee Maker", ["E2"] = "Coffee Pot", ["E8"] = "Vending Machine",
		["E3"] = "Coffee Mug", ["E4"] = "Coffee Beans", ["E5"] = "Water Jug", ["E6"] = "Liquid", ["E7"] = "Canned Coffee", ["E9"] = "Kettle",
		["E10"] = "Instant Coffee",
	}
	xdecf_langs["ru"] = {
		["Category"] = "Кофе",
		["E1"] = "Кофемашина",
		["E2"] = "Кофейник",
		["E3"] = "Кофейная кружка",
		["E4"] = "Кофейные зёрна",
		["E5"] = "Водяной кувшин",
		["E6"] = "Жидкость",
		["E7"] = "Баночный кофе",
		["E8"] = "Торговый автомат",
		["E9"] = "Чайник",
		["E10"] = "Растворимый кофе",
	}
	local ln, lg = GetConVar("gmod_language"):GetString(), "en"
	if istable(xdecf_langs[ln]) then lg = ln end
	for holder, text in pairs(xdecf_langs[lg]) do
		language.Add("xdecf."..holder, text)
	end
	list.Set("ContentCategoryIcons", xdecf_langs[lg]["Category"], "icon16/coffeeicon.png")
	surface.CreateFont("xdecf_Font1", { font = "arial", size = 192, weight = 100, antialias = true, bold = true })
	surface.CreateFont("xdecf_Font2", { font = "arial", size = 128, weight = 100, antialias = true, bold = true })
	surface.CreateFont("xdecf_Font3", { font = "arial", size = 42, weight = 100, antialias = true, bold = true })
	killicon.Add("weapon_xdecf_mug", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("weapon_xdecf_pot", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("weapon_xdecf_can", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("sent_xdecf_liquid", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("sent_xdecf_mug", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("sent_xdecf_pot", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	killicon.Add("sent_xdecf_can", "HUD/killicons/powerpills", Color(255, 255, 255, 255))
	timer.Simple(1, function() --史但有效的?
		language.Add("weapon_xdecf_mug", " ") language.Add("weapon_xdecf_pot", " ")
		language.Add("weapon_xdecf_can", " ") language.Add("sent_xdecf_liquid", " ")
		language.Add("sent_xdecf_mug", " ") language.Add("sent_xdecf_pot", " ")
		language.Add("sent_xdecf_can", " ")
	end)

	local circles, poly = {}, {}
	function xdecf_Circle(x, y, radius, seg, per)
		per = isnumber(per) and per or 1
		seg = isnumber(seg) and seg or radius
		local uc = circles[seg]
		if not uc then
			uc = {}
			for i = 0, seg do
				local a = math.rad((i/seg)*-360 + 180)
				local s, c = math.sin(a), math.cos(a)
				uc[i] = { s, c, s/2 + 0.5, c/2 + 0.5 }
			end
			if seg%1 == 0 then circles[seg] = uc end
		end
		local v = poly[1] or {} poly[1] = v
		v.x, v.y, v.u, v.v = x, y, 0.5, 0.5
		local n = 1
		for i = 0, math.min(seg, math.ceil(seg*per)) do
			local sc = uc[i]
			n = n + 1
			v = poly[n] or {} poly[n] = v
			v.x, v.y, v.u, v.v = x + sc[1]*radius, y + sc[2]*radius, sc[3], sc[4]
		end
		n = n + 1
		v = poly[n] or {} poly[n] = v
		v.x, v.y, v.u, v.v = x, y, 0.5, 0.5
		for j = n + 1, #poly do poly[j] = nil end
		surface.DrawPoly(poly)
	end
	local tr = { collisiongroup = COLLISION_GROUP_WORLD, output = {} }
	function xdecf_InWorld(pos)
		tr.start = pos
		tr.endpos = pos
		util.TraceLine(tr)
		return not tr.output.HitWorld
	end
	local Coffee_Screen = {
		["$pp_colour_addr"] = 0,
		["$pp_colour_addg"] = 0,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = 0,
		["$pp_colour_contrast"] = 1,
		["$pp_colour_colour"] = 1,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0
	}
	hook.Add("RenderScreenspaceEffects", "xdecf_rse", function()
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:Alive() then return end
		local bst, now = ply:GetNWFloat("XDECF_Boost"), CurTime()
		if bst > now then
			local per = math.Clamp((bst - now)/300, 0, 1)
			DrawSharpen(1, per)
			Coffee_Screen["$pp_colour_brightness"] = 0.1*per
			Coffee_Screen["$pp_colour_contrast"] = 1 + 0.1*per
			Coffee_Screen["$pp_colour_mulr"] = per
			Coffee_Screen["$pp_colour_mulg"] = per
			Coffee_Screen["$pp_colour_mulb"] = per
			DrawColorModify(Coffee_Screen)
		end
	end)
	xdecf_held = {}
	function xdecf_RenderHeld()
		for v in pairs(xdecf_held) do
			if IsValid(v) and v:GetDummy() and IsValid(v:GetUser()) then v:RSMove()
			else xdecf_held[v] = nil end
		end
		if next(xdecf_held) == nil then hook.Remove("RenderScene", "xdecf_rs") end
	end
	net.Receive("xdecf_S2C_Gesture", function()
		local ply, act = net.ReadEntity(), net.ReadFloat()
		if IsValid(ply) and ply:IsPlayer() and ply:Alive() then
			ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, math.Round(act), true)
		end
	end)
end

function xdecf_Move(ply, mv, cmd)
	if not ply:Alive() then return end
	local bst, now = ply:GetNWFloat("XDECF_Boost"), CurTime()
	if bst > now then
		local per = 1 + math.Clamp((bst - now)/300, 0, 1)*0.25
		local spd = mv:GetMaxSpeed()
		mv:SetMaxSpeed(spd*per)
		mv:SetMaxClientSpeed(spd*per)
	end
end
if CLIENT then hook.Add("Move", "xdecf_m", xdecf_Move) end

sound.Add({ name = "xdecf.DrinkFinish", channel = CHAN_ITEM, volume = 0.25, level = 65, pitch = { 90, 100 }, sound = "*xdeedited/drinkfinish.wav" })
sound.Add({ name = "xdecf.Drink1", channel = CHAN_ITEM, volume = 1, level = 65, pitch = { 100, 105 }, sound = "*xdeedited/drinkloop.wav" })
sound.Add({ name = "xdecf.Drink2", channel = CHAN_ITEM, volume = 1, level = 65, pitch = { 100, 105 }, sound = "*xdeedited/drinkloop2.wav" })
sound.Add({ name = "xdecf.CanOpen", channel = CHAN_ITEM, volume = 1, level = 65, pitch = { 100, 105 }, sound = "xdeedited/canopen.wav" })
sound.Add({ name = "xdecf.Dispense", channel = CHAN_ITEM, volume = 1, level = 65, pitch = { 100, 105 }, sound = "xdeedited/vending.wav" })

local FIRE_DMG = bit.bor(DMG_BLAST, DMG_BURN, DMG_SLOWBURN)
function xdecf_IsFireDmg(dmg)
	return bit.band(dmg:GetDamageType(), FIRE_DMG) ~= 0
end
function xdecf_DoGesture(ply, act)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or not isnumber(act) then return end
	act = math.Round(act)
	if CLIENT then
		ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, act, true)
	else
		net.Start("xdecf_S2C_Gesture")
		net.WriteEntity(ply)
		net.WriteFloat(act)
		net.Broadcast()
	end
end
function xdecf_BroadEffect(nam, dat)
	local eff = EffectData()
	if isangle(dat.Angles) then eff:SetAngles(dat.Angles) end
	if isnumber(dat.Attachment) then eff:SetAttachment(dat.Attachment) end
	if isnumber(dat.Color) then eff:SetColor(dat.Color) end
	if isnumber(dat.DamageType) then eff:SetDamageType(dat.DamageType) end
	if isnumber(dat.EntIndex) then eff:SetEntIndex(dat.EntIndex) end
	if isnumber(dat.Flags) then eff:SetFlags(dat.Flags) end
	if isnumber(dat.HitBox) then eff:SetHitBox(dat.HitBox) end
	if isnumber(dat.Magnitude) then eff:SetMagnitude(dat.Magnitude) end
	if isnumber(dat.Scale) then eff:SetScale(dat.Scale) end
	if isnumber(dat.Radius) then eff:SetRadius(dat.Radius) end
	if isnumber(dat.MaterialIndex) then eff:SetMaterialIndex(dat.MaterialIndex) end
	if isvector(dat.Normal) then eff:SetNormal(dat.Normal) end
	if isvector(dat.Origin) then eff:SetOrigin(dat.Origin) end
	if isvector(dat.Start) then eff:SetStart(dat.Start) end
	if isnumber(dat.SurfaceProp) then eff:SetSurfaceProp(dat.SurfaceProp) end
	util.Effect(nam, eff, true, true)
end

if CLIENT then
	local EFFECT = {}
	function EFFECT:Init(data)
		self:SetRenderBounds(Vector(-64, -64, -64), Vector(64, 64, 64))
		local Ori = data:GetOrigin()
		local Nor = data:GetNormal()
		local emitter = ParticleEmitter(Ori)
		sound.Play("Water.BulletImpact", Ori)
		local col = (data:GetMagnitude() > 1 and Color(68, 34, 9) or Color(255, 255, 255))
		if emitter:IsValid() then
			for i=1, math.random(4, 6) do
				local particle = emitter:Add("effects/splash2", Ori + VectorRand():GetNormalized()*4)
				particle:SetVelocity(VectorRand():GetNormalized()*8)
				particle:SetLifeTime(0)
				particle:SetDieTime(math.Rand(0.5, 1))
				particle:SetStartAlpha(data:GetMagnitude() <= 1 and 64 or 128)
				particle:SetEndAlpha(0)
				local Size = math.Rand(3, 6)
				particle:SetStartSize(Size)
				particle:SetEndSize(Size)
				particle:SetAirResistance(16)
				particle:SetGravity(Vector(0, 0, -16))
				particle:SetRollDelta(math.Rand(-1, 1))
				particle:SetRoll(math.Rand(0, 360))
				particle:SetColor(col.r, col.g, col.b)
				particle:SetCollide(true)
				particle:SetBounce(0.1)
				particle:SetLighting(false)
			end
			for i=1, math.random(4, 8) do
				local particle = emitter:Add("effects/splash4", Ori + VectorRand():GetNormalized()*8)
				if particle then
					particle:SetVelocity(VectorRand():GetNormalized()*64 + Vector(0, 0, 64))
					particle:SetLifeTime(0)
					particle:SetDieTime(math.Rand(1, 3))
					particle:SetStartAlpha(data:GetMagnitude() <= 1 and 64 or 128)
					particle:SetEndAlpha(0)
					local Siz = math.Rand(0.5, 1)
					particle:SetStartSize(Siz)
					particle:SetEndSize(0)
					particle:SetRoll(math.random(0, 360))
					particle:SetColor(col.r, col.g, col.b)
					particle:SetGravity(Vector(0, 0, -128))
					particle:SetAirResistance(32)
					particle:SetCollide(true)
					particle:SetBounce(0.5)
				end
			end
			emitter:Finish()
		end
		if Nor ~= Vector(0, 0, 0) then
			local emitter2 = ParticleEmitter(Ori, true)
			if emitter2:IsValid() then
				local particle = emitter2:Add("effects/splashwake1", Ori)
				particle:SetAngles(Nor:Angle())
				particle:SetLifeTime(0)
				particle:SetDieTime(math.Rand(0.5, 1))
				particle:SetStartAlpha(128)
				particle:SetEndAlpha(0)
				local Size = math.Rand(4, 8)
				particle:SetStartSize(Size)
				particle:SetEndSize(Size*2)
				particle:SetColor(col.r, col.g, col.b)
				particle:SetLighting(false)
				particle:SetGravity(Vector(0, 0, -32))
				particle:SetCollide(true)
				particle:SetBounce(0.1)
				emitter2:Finish()
			end
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register(EFFECT, "xdecf_splash")
end
if CLIENT then
	local EFFECT = {}
	function EFFECT:Init(data)
		self:SetRenderBounds(Vector(-64, -64, -64), Vector(64, 64, 64))
		local Ori = data:GetOrigin()
		local emitter = ParticleEmitter(Ori)
		sound.Play("player/pills/pills_shake_0"..math.random(1, 5)..".wav", Ori, 70, 110, 0.75)
		if emitter:IsValid() then
			for i=1, math.random(12, 24) do
				local particle = emitter:Add("effects/fleck_cement"..math.random(1, 2), Ori)
				if particle then
					particle:SetVelocity(VectorRand():GetNormalized()*math.random(16, 32) + Vector(0, 0, 48))
					particle:SetDieTime(math.Rand(1, 3))
					particle:SetStartAlpha(255)
					particle:SetEndAlpha(0)
					local Siz = math.Rand(0.5, 1)
					particle:SetStartSize(Siz)
					particle:SetEndSize(Siz)
					particle:SetRoll(math.random(0, 360))
					particle:SetColor(68, 34, 9)
					particle:SetGravity(Vector(0, 0, -256))
					particle:SetAirResistance(32)
					particle:SetCollide(true)
					particle:SetBounce(0.5)
				end
			end
			for i=1, math.random(4, 6) do
				local particle = emitter:Add("particle/particle_smokegrenade", Ori + VectorRand():GetNormalized()*math.Rand(0, 4))
				if particle then
					particle:SetLifeTime(0)
					particle:SetDieTime(math.Rand(1, 2))
					particle:SetStartAlpha(64)
					particle:SetEndAlpha(0)
					local Size = math.Rand(12, 18)
					particle:SetStartSize(Size/2)
					particle:SetEndSize(Size)
					particle:SetRoll(math.random(0, 360))
					particle:SetAirResistance(32)
					particle:SetGravity(VectorRand():GetNormalized()*8)
					particle:SetColor(68, 34, 9)
					particle:SetCollide(true)
					particle:SetBounce(1)
					particle:SetLighting(false)
				end
			end
			emitter:Finish()
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register(EFFECT, "xdecf_beans")
end
