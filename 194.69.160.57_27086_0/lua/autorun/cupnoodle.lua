-- oink.industries
-- lua source: lua/autorun/cupnoodle.lua
if CLIENT then
	surface.CreateFont("xdecn_Font1", { font = "tahoma", size = 24, weight = 100, antialias = true, bold = true })
	surface.CreateFont("xdecn_Font2", { font = "tahoma", size = 96, antialias = true })
	surface.CreateFont("xdecn_Font3", { font = "tahoma", size = 48, weight = 10, antialias = true, bold = true })
	surface.CreateFont("xdecn_Font4", { font = "tahoma", size = 48, weight = 10, blursize = 6, antialias = true, bold = true })
	surface.CreateFont("xdecn_Font5", { font = "tahoma", size = 18, weight = 100, antialias = true })

	xdecn_langs = {}
	xdecn_langs["zh-CN"] = {
		["Category"] = "方便面", ["Kettle"] = "炊壶", ["Stove"] = "便携炉", ["Trash"] = "垃圾桶", ["Bottle"] = "拼装水",
		["TypeYellow"] = "方便面(藤椒)", ["TypeRed"] = "方便面(红烧牛肉)", ["TypeGreen"] = "方便面(香菇炖鸡)",
		["TypeOrange"] = "方便面(排骨)", ["Type3"] = "优",
		["Temp1"] = "凉", ["Temp2"] = "温", ["Temp4"] = "热", ["Temp5"] = "烫",
		["Flavor1"] = "淡", ["Flavor2"] = "微淡", ["Flavor4"] = "浓", ["Flavor5"] = "特浓",
		["Textur1"] = "干", ["Textur2"] = "较硬", ["Textur4"] = "较软", ["Textur5"] = "特软",
		["Water1"] = "少", ["Water2"] = "较少", ["Water4"] = "较多", ["Water5"] = "特多",
		["Temp"] = "温度", ["Flavor"] = "味道", ["Textur"] = "口感", ["Water"] = "水分",
		["Rating"] = "评级", ["Result1"] = "血量", ["Result2"] = "护甲", ["Result3"] = "移动速度",
		["Result4"] = "超量回复", ["Result5"] = "伤害", ["Result6"] = "防御", ["Poison"] = "毒药",
		["Finished"] = "方便面的效果已结束,你感觉你可以再吃一碗了!", ["NotAgain"] = "你暂时不想再吃方便面了!",
	}
	xdecn_langs["en"] = {
		["Category"] = "Cupnoodle", ["Kettle"] = "Kettle", ["Stove"] = "Portable Stove", ["Trash"] = "Trashcan", ["Bottle"] = "Water Bottle",
		["TypeYellow"] = "Noodle(Pepper)", ["TypeRed"] = "Noodle(Braised Beef)", ["TypeGreen"] = "Noodle(Stewed Chicken)",
		["TypeOrange"] = "Noodle(Pork)", ["Type3"] = "Perfect",
		["Temp1"] = "Cold", ["Temp2"] = "Warm", ["Temp4"] = "Hot", ["Temp5"] = "Too Hot",
		["Flavor1"] = "Tasteless", ["Flavor2"] = "Light", ["Flavor4"] = "Strong", ["Flavor5"] = "Too Strong",
		["Textur1"] = "Dry", ["Textur2"] = "Tough", ["Textur4"] = "Soft", ["Textur5"] = "Too Soft",
		["Water1"] = "Too Little", ["Water2"] = "Need More", ["Water4"] = "Need Less", ["Water5"] = "Too Much",
		["Temp"] = "Temp", ["Flavor"] = "Flavor", ["Textur"] = "Texture", ["Water"] = "Water",
		["Rating"] = "Rating", ["Result1"] = "Health", ["Result2"] = "Armor", ["Result3"] = "Movement Speed",
		["Result4"] = "Overheal", ["Result5"] = "Damage", ["Result6"] = "Damage Resistance", ["Poison"] = "Poison",
		["Finished"] = "The cupnoodle boost is over, you feel like you could eat again!", ["NotAgain"] = "You don't really want to eat another one for now!",
	}
	local ln, lg = GetConVar("gmod_language"):GetString(), "en"
	if istable(xdecn_langs[ln]) then lg = ln end
	for holder, text in pairs(xdecn_langs[lg]) do
		language.Add("xdecn."..holder, text)
	end
	list.Set("ContentCategoryIcons", "#xdecn.Category", "icon16/noodle.png")

	xdecn_mats = {
		["liquid"] = Material("models/xdeedited/flask_liquid2"),
		["noodle"] = Material("noodles/noodles/noodles_cook"),
		["grad"] = Material("gui/center_gradient"),
	}
	xdecn_colors = {
		Color(255, 0, 97),
		Color(255, 191, 0),
		Color(33, 161, 0),
		Color(0, 96, 255),
		Color(220, 0, 191),
	}
	xdecn_rates = {
		{ "D", Color(182, 182, 182) },
		{ "C", Color(63, 127, 0) },
		{ "B", Color(0, 161, 255) },
		{ "A", Color(255, 0, 191) },
		{ "S", Color(225, 255, 0) },
	}
	xdecn_notes = {}

	local NOTE_ANG = Angle(0, 90, 90)
	function xdecn_DrawNotes()
		local ply = LocalPlayer()
		if IsValid(ply) then
			if not ply:Alive() or table.IsEmpty(xdecn_notes) then
				xdecn_notes = {}
				hook.Remove("PreDrawEffects", "xdecn_pde")
			else
				local st, eye, rise = SysTime(), ply:EyePos(), 3*FrameTime()
				for k = #xdecn_notes, 1, -1 do local v = xdecn_notes[k]
					if v[3] <= st then
						table.remove(xdecn_notes, k)
						continue
					end
					if not isvector(v[1]) then
						v[1] = Vector(v[1][1], v[1][2], v[1][3])
					end
					local pp = v[1]
					pp.z = pp.z + rise
					local _, aa = LocalToWorld(vector_origin, NOTE_ANG, pp, (eye - pp):Angle())
					local al1 = math.Clamp((v[2] - st)/0.5, 0, 1)
					local al2 = math.Clamp((v[3] - st)/0.5, 0, 1)

					cam.Start3D2D(pp, aa, 0.075)
					cam.IgnoreZ(true)
					local tab, col = v[4], v[5]
					if isvector(col) then
						col = Color(col.r, col.g, col.b) v[5] = col
					elseif not IsColor(col) then
						col = color_white v[5] = col
					end
					if not v[6] then
						local lines = {}
						for n, m in pairs(tab) do
							local id = tonumber(m[1])
							local str = language.GetPhrase("xdecn.Result"..id).." +"
							if id == 3 or id == 5 or id == 6 then
								str = str..m[2].."%"
								if m[3] then str = str.." ("..m[3].."s)" end
							else
								str = str..m[2]
							end
							lines[n] = str
						end
						v[6] = lines
					end
					local c1, c2, c3 = Color(col.r, col.g, col.b, al1*255), Color(col.r*al2, col.g*al2, col.b*al2, 255*al2), Color(0, 0, 0, 255*al2)
					for n, str in pairs(v[6]) do
						draw.SimpleText(str, "xdecn_Font4", 0, (n - 1)*48, c1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						draw.SimpleTextOutlined(str, "xdecn_Font3", 0, (n - 1)*48, c2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, c3)
					end
					cam.IgnoreZ(false)
					cam.End3D2D()
				end
			end
		end
	end

	local circles = {}
	function xdecn_UnitCircle(seg)
		local cir = circles[seg]
		if cir then return cir end
		cir = { { x = 0, y = 0, u = 0.5, v = 0.5 } }
		for i = 0, seg do
			local a = math.rad((i/seg)*-360 + 180)
			local s, c = math.sin(a), math.cos(a)
			cir[#cir + 1] = { x = s*100, y = c*100, u = s/2 + 0.5, v = c/2 + 0.5 }
		end
		cir[#cir + 1] = { x = 0, y = 0, u = 0.5, v = 0.5 }
		circles[seg] = cir
		return cir
	end

	net.Receive("xdecn_S2C_Gesture", function()
		local ply, act = net.ReadEntity(), net.ReadFloat()
		if IsValid(ply) and isnumber(act) and ply:IsPlayer() and ply:Alive() then
			ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, math.Round(act), true)
		end
	end)
	net.Receive("xdecn_S2C_Note", function()
		xdecn_AddNote(LocalPlayer(), util.JSONToTable(net.ReadString()))
	end)
	net.Receive("xdecn_S2C_Chat", function()
		local tab = util.JSONToTable(net.ReadString())
		for k, v in pairs(tab) do
			if not isstring(v) then
				tab[k] = Color(v[1], v[2], v[3])
			elseif string.Left(v, 1) == "#" then
				tab[k] = language.GetPhrase(string.Right(v, string.len(v) - 1))
			end
		end
		chat.AddText(unpack(tab))
	end)
end

sound.Add({ name = "xdecn.Poisoned", channel = CHAN_VOICE, volume = 0.6, level = 65, pitch = { 95, 105 }, sound = {
	"ambient/voices/cough1.wav",
	"ambient/voices/cough2.wav",
	"ambient/voices/cough3.wav",
	"ambient/voices/cough4.wav",
	"ambient/voices/citizen_beaten2.wav",
	"ambient/voices/citizen_beaten3.wav",
	"ambient/voices/citizen_beaten4.wav",
	"ambient/voices/citizen_beaten5.wav"
} })
sound.Add({ name = "xdecn.Refuse", channel = CHAN_VOICE, volume = 0.6, level = 65, pitch = { 95, 105 }, sound = {
	"*vo/npc/Barney/ba_no01.wav",
	"*vo/npc/Barney/ba_no02.wav",
} })

function xdecn_Move(ply, mv, cmd)
	local spdb = ply:GetNWFloat("XDECN_Speed")
	if spdb > 0 and ply:Alive() then
		local per, spd = math.max(1, spdb), mv:GetMaxSpeed()
		mv:SetMaxSpeed(spd*per)
		mv:SetMaxClientSpeed(spd*per)
	end
end
if CLIENT then hook.Add("Move", "xdecn_m", xdecn_Move) end

xdecn_seasons = {
	Color(224, 0, 8), -- 牛肉
	Color(240, 191, 0), -- 排骨
	Color(0, 249, 0), -- 藤椒
	Color(240, 249, 0), -- 炖鸡
	Color(0, 228, 13), -- 菜包
	Color(212, 242, 231), -- 水
}

function xdecn_GetGrade(num, temp)
	if not isnumber(num) or num == 0 then
		return 1
	end
	if not temp then
		if num <= 0 or num >= 4 then
			return 1
		elseif num <= 0.6 or num >= 3.4 then
			return 2
		elseif num <= 1.2 or num >= 2.8 then
			return 3
		elseif num <= 1.8 or num >= 2.2 then
			return 4
		else
			return 5
		end
	else
		if num <= 0.8 then
			return 1
		elseif num <= 1.6 then
			return 2
		elseif num <= 2.4 then
			return 3
		elseif num <= 3.2 then
			return 4
		else
			return 5
		end
	end
end

function xdecn_CalcRate(num, div)
	if not isnumber(num) or not isnumber(div) or div == 0 then
		return 0, 0
	end
	local cla = math.Clamp(num, 0, div*4)
	local rat = math.floor(cla/div)
	local per = math.Clamp((cla - rat*div)/div, 0, 1)
	return rat, per
end

function xdecn_AddNote(ply, vel, note, col)
	if SERVER then
		net.Start("xdecn_S2C_Note")
		net.WriteString(util.TableToJSON({ vel, note, isvector(col) and col or Vector(255, 255, 255) }))
		net.Send(ply)
	else
		table.insert(xdecn_notes, { vel[1], SysTime() + 0.5, SysTime() + 3.5, vel[2], vel[3] })
		hook.Add("PreDrawEffects", "xdecn_pde", xdecn_DrawNotes)
	end
end

function xdecn_DoGesture(ply, act) -- she搬来的手势函
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or not isnumber(act) then return end
	act = math.Round(act)
	if CLIENT then
		ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, act, true)
	else
		net.Start("xdecn_S2C_Gesture")
		net.WriteEntity(ply)
		net.WriteFloat(act)
		net.Broadcast()
	end
end
function xdecn_BroadEffect(nam, dat, ent) -- she搬来的特效函
	if not isstring(nam) or not istable(dat) then return end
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
	eff:SetEntity(IsEntity(ent) and ent or Entity(0))
	util.Effect(nam, eff, true, true)
end

if CLIENT then
	local EFFECT = {}
	function EFFECT:Init(data)
		self:SetRenderBounds(Vector(-64, -64, -64), Vector(64, 64, 64))
		local Ori, Col = data:GetOrigin(), data:GetStart()
		local Rad, Sca = data:GetRadius(), data:GetScale()
		local emitter = ParticleEmitter(Ori)
		if emitter:IsValid() then
			if Rad > 0 then
				for i=1, math.random(12, 24) do
					local particle = emitter:Add("effects/fleck_cement"..math.random(1, 2), Ori)
					if particle then
						particle:SetVelocity(VectorRand():GetNormalized()*math.random(8, 16) + Vector(0, 0, 16))
						particle:SetDieTime(math.Rand(0.5, 1))
						particle:SetStartAlpha(255)
						particle:SetEndAlpha(0)
						local Siz = math.Rand(0.5, 1.5)
						particle:SetStartSize(Siz)
						particle:SetEndSize(0)
						particle:SetRoll(math.random(0, 360))
						particle:SetColor(Col.x, Col.y, Col.z)
						particle:SetGravity(Vector(0, 0, -128))
						particle:SetAirResistance(32)
						particle:SetCollide(true)
						particle:SetBounce(0.5)
					end
				end
			end
			if Sca > 0 then
				for i=1, math.random(4, 6) do
					local particle = emitter:Add("particle/smokesprites_000"..math.random(1, 9), Ori + VectorRand():GetNormalized()*math.Rand(0, 4))
					if particle then
						particle:SetVelocity(VectorRand():GetNormalized()*8 + Vector(0, 0, 8))
						particle:SetDieTime(math.Rand(0.5, 1))
						particle:SetStartAlpha(128)
						particle:SetEndAlpha(0)
						local Size = math.Rand(8, 12)
						particle:SetStartSize(Size/2)
						particle:SetEndSize(Size)
						particle:SetRoll(math.random(0, 360))
						particle:SetAirResistance(32)
						particle:SetGravity(Vector(0, 0, -32))
						particle:SetColor(Col.x, Col.y, Col.z)
						particle:SetCollide(true)
						particle:SetBounce(1)
						particle:SetLighting(false)
					end
				end
			end
			emitter:Finish()
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register(EFFECT, "xdecn_pour")
end

include("includes/modules/outline.lua")
