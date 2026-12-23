-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_ede0ba0406b7.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/generic/cl_item_hud.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.HUD = zgo2.HUD or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.HUD.Draw(ent,func,scale)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local height = ((ent:OBBMaxs().z + ent:OBBMins().z) / 2) + 10
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	cam.Start3D2D(ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, height + 1 * math.sin(CurTime() * 2)), zclib.HUD.GetLookAngles(),scale or 0.1)
		pcall(func)
	cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/generic/sh_destruction.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Destruction = zgo2.Destruction or {}

/*
	NOTE This system handels the destruction of objects
*/

zgo2.Destruction.Effects = {}

local offset = Vector(0, 0, 150)
local function ShootGibs(force,OnCatched)
	// Its a bit of a hacky way todo it but thats how we apply the lua material on the gibs models
	for k,v in pairs(ents.FindByClass("class C_PhysPropClientside")) do
		if not IsValid(v) then continue end

		// Stop if this one already got a material assigned
		if v.zgo2_GibUpdated then continue end

		if not OnCatched(v) then continue end

		v.zgo2_GibUpdated = true

		local phy = v:GetPhysicsObject()
		if IsValid(phy) then
			phy:SetMaterial( "default_silent" )
			phy:SetVelocityInstantaneous((VectorRand(-150, 150) + offset) * force)
			phy:SetAngleVelocityInstantaneous(VectorRand(-500, 500) * force)
		end
	end
end

local function GibWeed(PlantID,pos,scale)
	local dat = zgo2.Plant.GetData(PlantID)
	ShootGibs(1,function(ent)

		// Check if the C_PhysPropClientside is even from the plant model
		if not zclib.util.InDistance(ent:GetPos(), pos, 200) then return false end

		zgo2.Plant.UpdateMaterial(ent,dat,false,true)
		ent:SetModelScale(scale,0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		return true
	end)
end

local WeedJunks = {
	[ "models/zerochain/props_growop2/zgo2_jar_break01.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_jar_break02.mdl" ] = true,

	[ "models/zerochain/props_growop2/zgo2_doobytable_break02.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_doobytable_break03.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_doobytable_break04.mdl" ] = true,
}
local function GibJar(PlantID,pos,IsEmpty)
	local dat = zgo2.Plant.GetData(PlantID)
	ShootGibs(1,function(ent)

		// Check if the C_PhysPropClientside is even from the plant model
		if not zclib.util.InDistance(ent:GetPos(), pos, 200) then return false end

		// If the jar was empty then quick remove the weed junk entity
		if IsEmpty and WeedJunks[ ent:GetModel() ] then
			ent:Remove()
			return false
		end

		zgo2.Plant.UpdateMaterial(ent,dat,false,true)

		return true
	end)
end

local function GibPot(PotID,pos,scale)
	local dat = zgo2.Pot.GetData(PotID)
	ShootGibs(1,function(ent)

		if not string.find(ent:GetModel(),"models/zerochain/props_growop2/zgo2_pot") then return false end

		// If the jar was empty then quick remove the weed junk entity
		if IsEmpty and WeedJunks[ ent:GetModel() ] then
			ent:Remove()
			return false
		end

		ent:SetModelScale(scale,0)
		zgo2.Pot.ApplyMaterial(ent,dat,false)

		return true
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

zgo2.Destruction.Effects["zgo2_plant"] = function(ent)

	if SERVER then
		zclib.NetEvent.Create("zgo2_plant_leafexplode", { ent:GetPos(), ent:GetPlantID(), 600 })
		zgo2.Pot.Reset(ent:GetParent())
	else

		ent:GibBreakClient(vector_origin)

		GibWeed(ent:GetPlantID(),ent:GetPos(),ent:GetModelScale())
	end
end

zgo2.Destruction.Effects["zgo2_weedbranch"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		GibWeed(ent:GetPlantID(),ent:GetPos(),1)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_plant_cut")

		local PlantData = zgo2.Plant.GetData(ent:GetPlantID())
		if not PlantData then return end

		zgo2.util.ParticleExplosion(ent:GetPos(),3,10,1,function()
			return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid
		end)

		zgo2.util.ParticleExplosion(ent:GetPos(),3,10,1,function()
			return "!zgo2_plant_hair_dried_" .. PlantData.uniqueid
		end)
	end
end

zgo2.Destruction.Effects["zgo2_weedblock"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		GibWeed(ent:GetWeedID(),ent:GetPos(),1)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_plant_cut")

		local PlantData = zgo2.Plant.GetData(ent:GetWeedID())
		if not PlantData then return end

		zgo2.util.ParticleExplosion(ent:GetPos(),3,10,1,function()
			return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid
		end)

		zgo2.util.ParticleExplosion(ent:GetPos(),3,10,1,function()
			return "!zgo2_plant_hair_dried_" .. PlantData.uniqueid
		end)
	end
end

zgo2.Destruction.Effects["zgo2_jar"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		GibJar(ent:GetWeedID(),ent:GetPos(),ent:GetWeedAmount() <= 0)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_plant_cut")
	end
end

zgo2.Destruction.Effects["zgo2_pot"] = function(ent)

	if SERVER then
		local plant = ent:GetPlant()
		if IsValid(plant) then zclib.NetEvent.Create("zgo2_plant_leafexplode", { plant:GetPos(), plant:GetPlantID(), 600 }) end

		if ent:GetHasSoil() then
			zclib.NetEvent.Create("zgo2_pot_expodedirt", { ent:LocalToWorld(ent:OBBCenter()) })
		end
	else
		ent:GibBreakClient(vector_origin)

		GibPot(ent:GetPotID(),ent:GetPos(),ent:GetModelScale())

		local plant = ent:GetPlant()
		if IsValid(plant) then
			local effect = zgo2.Destruction.Effects[plant:GetClass()]
			if effect then effect(plant) end
		end
	end
end

zgo2.Destruction.Effects["zgo2_crate"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		ShootGibs(1,function(entity)

			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_crate") then return false end

			return true
		end)

		for k, data in pairs(ent.WeedBranches) do
			local PlantData = zgo2.Plant.GetData(data.id)
			if not PlantData then continue end
			zgo2.util.ParticleExplosion(ent:GetPos(), 3, 10, 1.5, function() return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid end)
			zgo2.util.ParticleExplosion(ent:GetPos(), 3, 10, 1.5, function() return "!zgo2_plant_hair_dried_" .. PlantData.uniqueid end)
		end
	end
end

zgo2.Destruction.Effects["zgo2_soil"] = function(ent)

	if CLIENT then
		zclib.Effect.ParticleEffect("zgo2_dirt_explo", ent:GetPos(), ent:GetAngles(), ent)
		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_dirt")
	end
end

zgo2.Destruction.Effects["zgo2_motor"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_motor") then return false end
			return true
		end)

		ent:EmitSound("zgo2_bulb_burnout")
		zclib.Effect.ParticleEffect("zgo2_electro", ent:GetPos(), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_jarcrate"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		ShootGibs(1,function(entity)

			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_jarcrate") then return false end

			return true
		end)
	else
		for k,v in pairs(ent.WeedList) do
			if not IsValid(v) then continue end
			zgo2.JarCrate.DropJar(ent, v,true)

			zgo2.Destruction.Destroy(v)
		end
	end
end

zgo2.Destruction.Effects["zgo2_fuel"] = function(ent)

	if SERVER then
		zclib.Effect.Generic("HelicopterMegaBomb",ent:GetPos())
		ent:EmitSound("ambient/fire/gascan_ignite1.wav")
	end
end

zgo2.Destruction.Effects["zgo2_bulb"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		ShootGibs(1,function(entity)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_bulb") then return false end

			return true
		end)
	end
end

zgo2.Destruction.Effects["zgo2_battery"] = function(ent)

	if CLIENT then
		ent:EmitSound("zgo2_bulb_burnout")
		zclib.Effect.ParticleEffect("zgo2_electro", ent:GetPos(), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_palette"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		ShootGibs(1,function(entity)

			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_palette") then return false end

			return true
		end)

		/*
		for k, id in pairs(ent.WeedList) do
			local PlantData = zgo2.Plant.GetData(id)
			if not PlantData then continue end
			zgo2.util.ParticleExplosion(ent:LocalToWorld(VectorRand(-50,50)), 3, 60, 1.5, function() return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid end)
			zgo2.util.ParticleExplosion(ent:LocalToWorld(VectorRand(-50,50)), 3, 60, 1.5, function() return "!zgo2_plant_hair_dried_" .. PlantData.uniqueid end)
		end
		*/
	else

		for k, id in pairs(ent.WeedList) do
			local PlantData = zgo2.Plant.GetData(id)
			if not PlantData then return end
			local aent = ents.Create("zgo2_weedblock")
			if not IsValid(aent) then return end
			aent:SetPos(ent:GetPos() + zclib.util.GetRandomPositionInsideCircle(0, 150, math.random(50)))
			aent:SetAngles(angle_zero)
			aent:Spawn()
			aent:Activate()
			aent:SetWeedID(id)
			timer.Simple(0.1,function()
				if IsValid(aent) then
					zgo2.Destruction.Destroy(aent)
				end
			end)
		end

	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

zgo2.Destruction.Effects["zgo2_bong"] = function(ent)

	if CLIENT then
		// TODO Add glass shatter particle effect
		/*
		ent:GibBreakClient(vector_origin)

		ShootGibs(10,function(entity)

			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_bong") then return false end

			return true
		end)
		*/
	end
end

zgo2.Destruction.Effects["zgo2_clipper"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_weedcruncher") then return false end
			return true
		end)

		ent:EmitSound("zgo2_bulb_burnout")
		zclib.Effect.ParticleEffect("zgo2_electro", ent:GetPos(), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_generator"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_generator") then return false end
			return true
		end)

		ent:EmitSound("zgo2_bulb_burnout")
		zclib.Effect.ParticleEffect("zgo2_electro", ent:GetPos(), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_tent"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_tent") then return false end
			return true
		end)
	end
end

zgo2.Destruction.Effects["zgo2_rack"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_rack") then return false end
			return true
		end)
	end
end

zgo2.Destruction.Effects["zgo2_pump"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_pump") then return false end
			return true
		end)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_water")
		zclib.Effect.ParticleEffect("zgo2_water_explosion", ent:LocalToWorld(ent:OBBCenter()), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_watertank"] = function(ent)

	if CLIENT then
		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_water")
		zclib.Effect.ParticleEffect("zgo2_water_explosion", ent:LocalToWorld(ent:OBBCenter()), ent:GetAngles(), nil)
	end
end

zgo2.Destruction.Effects["zgo2_packer"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"models/zerochain/props_growop2/zgo2_weedpacker") then return false end
			return true
		end)
	end
end

zgo2.Destruction.Effects["zgo2_lamp"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)
		ShootGibs(1,function(entity)
			if not string.find(entity:GetModel(),"_lamp") then return false end
			return true
		end)
	end
end

zgo2.Destruction.Effects["zgo2_doobytable"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		GibJar(ent:GetWeedID(),ent:GetPos(),ent:GetWeedAmount() <= 0)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_plant_cut")
	end
end

zgo2.Destruction.Effects["zgo2_baggy"] = function(ent)

	if CLIENT then
		ent:GibBreakClient(vector_origin)

		GibJar(ent:GetWeedID(),ent:GetPos(),ent:GetWeedAmount() <= 0)

		zclib.Sound.EmitFromPosition(ent:GetPos(),"zgo2_plant_cut")
	end
end

if CLIENT then return end

/*
	Called on init to set the health
*/
function zgo2.Destruction.SetupHealth(ent)
	if not IsValid(ent) then return end
	local health = zgo2.config.Damageable[ent:GetClass()]
	if not health then return end
	if health <= 0 then return end

	health = health * ent:GetModelScale()

	ent:SetHealth(health)
	ent:SetMaxHealth(health)

	ent:PrecacheGibs()
end

/*
	Called when the entity gets damaged
*/
function zgo2.Destruction.OnDamaged(ent,dmginfo)
	if not IsValid(ent) then return end
	if not zgo2.config.Damageable[ent:GetClass()] then return end
	if zgo2.config.Damageable[ent:GetClass()] <= 0 then return end
	ent:SetHealth(ent:Health() - dmginfo:GetDamage())

	if ent:Health() <= 0 then
		zgo2.Destruction.Destroy(ent)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*
	Triggers the effects and removal of the object
*/
function zgo2.Destruction.Destroy(ent)
	if ent.Destroyed then return end
	ent.Destroyed = true

	-- need to disable this part because it cause crash for 64 bit of gmod.
	-- zclib.NetEvent.Create("zgo2_destruction", {ent})

	-- local effect = zgo2.Destruction.Effects[ent:GetClass()]
	-- if effect then effect(ent) end

	zclib.Entity.SafeRemove(ent)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/generic/sh_smoke_anim.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.SmokeAnim = zgo2.SmokeAnim or {}

/*

	Handels the smoking animation of the player world model

*/

if SERVER then
	util.AddNetworkString("zgo2.SmokeAnim.Start")
	function zgo2.SmokeAnim.Start(ply)
		net.Start("zgo2.SmokeAnim.Start")
		net.WriteEntity(ply)
		net.Broadcast()
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	util.AddNetworkString("zgo2.SmokeAnim.Stop")
	function zgo2.SmokeAnim.Stop(ply)
		net.Start("zgo2.SmokeAnim.Stop")
		net.WriteEntity(ply)
		net.Broadcast()
	end

	// Creates the bong exhale effect
	util.AddNetworkString("zgo2.SmokeAnim.Effect")
	function zgo2.SmokeAnim.Effect(ply,SmokeCount)
		if not IsValid(ply) then return end
		net.Start("zgo2.SmokeAnim.Effect")
		net.WriteEntity(ply)
		net.WriteUInt(SmokeCount,10)
		net.SendPVS(ply:GetPos())
	end
else
	net.Receive("zgo2.SmokeAnim.Start", function(len)
		local ply = net.ReadEntity()

		if IsValid(ply) then
			ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_TAUNT_LAUGH, false)
		end
	end)

	net.Receive("zgo2.SmokeAnim.Stop", function(len)
		local ply = net.ReadEntity()

		if IsValid(ply) then
			ply:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD)
		end
	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local gravity = Vector(0, 0, -5)
	net.Receive("zgo2.SmokeAnim.Effect", function(len)
		local Smoker = net.ReadEntity()
		local SmokeCount = net.ReadUInt(10)
		if not SmokeCount then return end
		if not IsValid(Smoker) then return end
		if not Smoker:IsPlayer() then return end
		if not Smoker:Alive() then return end

		local Bong = Smoker:GetActiveWeapon()
		if not IsValid(Bong) then return end
		if not Bong.GetWeedID then return end

		local WeedID = Bong:GetWeedID()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		zclib.Sound.EmitFromEntity("zgo2_bong_exhale_short", Smoker)

		local attach = Smoker:GetAttachment(Smoker:LookupAttachment("mouth"))
		if not attach then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		local pos = attach.Pos

		if not Smoker.zgo2_SmokeEmitter or not Smoker.zgo2_SmokeEmitter:IsValid() then Smoker.zgo2_SmokeEmitter = ParticleEmitter( pos , false ) end

		local UseCount = 10
		if Bong:GetClass() == "zgo2_bong" then
			local BongData = zgo2.Bong.GetData(Bong:GetBongID())
			UseCount = math.Round(BongData.capacity / zgo2.config.Bong.Use)
		end

		local effect_length = (3 / UseCount) * SmokeCount
		if effect_length >= 3 then
			zclib.Sound.EmitFromEntity("zgo2_bong_exhale_long", Smoker)
		elseif effect_length >= 1.5 then
			zclib.Sound.EmitFromEntity("zgo2_bong_exhale_mid", Smoker)
		else
			zclib.Sound.EmitFromEntity("zgo2_bong_exhale_short", Smoker)
		end

		local function ValidEmitter() return IsValid(Smoker) and Smoker.zgo2_SmokeEmitter and Smoker.zgo2_SmokeEmitter:IsValid() end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		local col = zgo2.Plant.GetColor(WeedID)
		local function SpawnParticle()

			attach = Smoker:GetAttachment(Smoker:LookupAttachment("mouth"))
			if not attach then return end

			pos = attach.Pos

			local particle = Smoker.zgo2_SmokeEmitter:Add("zerochain/zgo2/particle/skankcloud", pos)
			particle:SetVelocity(attach.Ang:Forward() * 200)
			particle:SetAngles(Angle(math.random(0, 360), math.random(0, 360), math.random(0, 360)))
			particle:SetDieTime(math.random(2, 9))
			particle:SetStartAlpha(150)
			particle:SetEndAlpha(0)
			particle:SetStartSize(math.random(1, 3))
			particle:SetEndSize(math.random(80, 100))
			particle:SetColor(col.r, col.g, col.b)
			particle:SetGravity(gravity)
			particle:SetAirResistance(55)
		end

		local count = math.Round(effect_length / 0.05)

		local delay = 0.05
		for i = 1,count do
			timer.Simple(delay, function() if ValidEmitter() then SpawnParticle() end end)
			delay = delay + 0.05
		end

		timer.Simple(effect_length,function()
			if ValidEmitter() then
				Smoker.zgo2_SmokeEmitter:Finish()
				Smoker.zgo2_SmokeEmitter = NULL
			end
		end)
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/higheffect/cl_screeneffect.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.ScreenEffect = zgo2.ScreenEffect or {}

/*

	ScreenEffects are show when players get stoned

*/

net.Receive("zgo2.ScreenEffect.Start", function(len)
    zclib.Debug_Net("zgo2.ScreenEffect.Start", len)

    local UniqueID = net.ReadUInt(32)
	local WeedTHC = net.ReadUInt(20)
	local Duration = net.ReadFloat()

	if LocalPlayer().zgo2_screeneffect_id ~= UniqueID then
		zgo2.ScreenEffect.Stop(true)
		LocalPlayer().zgo2_screeneffect_duration = 0
	end

	local PlantData = zgo2.Plant.GetData(UniqueID)
	if not PlantData then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	LocalPlayer().zgo2_screeneffect_id = UniqueID
	LocalPlayer().zgo2_screeneffect_duration = Duration
	LocalPlayer().zgo2_screeneffect_thc = WeedTHC

	zgo2.ScreenEffect.Start(PlantData)
end)

local function BuildMaterialID(PlantData,IsRefract,IsEditor)
	if not IsRefract then
		return IsEditor and "zgo2_screeneffect_editor" or "zgo2_screeneffect_" .. PlantData.uniqueid
	else
		return IsEditor and "zgo2_screeneffect_refract_editor" or "zgo2_screeneffect_refract_" .. PlantData.uniqueid
	end
end

/*
	Rebuilds / Updates all materials which are used for this ScreenEffect
*/
function zgo2.ScreenEffect.RebuildMaterial(PlantData,IsEditor)
	local diff = zgo2.ScreenEffect.GetMaterial(PlantData,BuildMaterialID(PlantData,false,IsEditor))
	local refract = zgo2.ScreenEffect.GetMaterial(PlantData,BuildMaterialID(PlantData,true,IsEditor),true)
	// Vrai quand les deux materiaux sont faits (images telechargees)
	return diff ~= nil and refract ~= nil
end

// NOTE Its confusing but the vectors needs to be a string and in format "[ 0 0 0 ]" since thats how vmt likes to read it
local function ConvertToVMTVector(vec) return "[ " .. vec.x .. vec.y .. vec.z .. " ]" end

/*
	Builds / Updates the ScreenEffect material
*/
zgo2.ScreenEffect.CachedMaterials = {}
function zgo2.ScreenEffect.GetMaterial(PlantData,MatID,IsRefract)
	local m_material

	// Create / Cache the material
	if zgo2.ScreenEffect.CachedMaterials[MatID] == nil then

		local Shader = "UnlitGeneric"
		local params = {

			[ "$ignorez" ] = 1,

			[ "$basealpha" ] = 1,

			[ "$angle" ] = 0,
			[ "$translate" ] = ConvertToVMTVector(Vector(0,0,0)),
			[ "$center" ] = ConvertToVMTVector(Vector(0.5,0.5,0)),

			[ "$basescale" ] = ConvertToVMTVector(Vector(0.75,0.75,0)),
			[ "$finalscale" ] = ConvertToVMTVector(Vector(0.75,0.75,0)),

			[ "$spin_speed" ] = 0,
			[ "$spin_snap" ] = 0,

			[ "$blink_interval" ] = 1,
			[ "$blink_min" ] = 0,
			[ "$blink_max" ] = 0,

			[ "$bounce_interval" ] = 0,
			[ "$bounce_min" ] = 0,
			[ "$bounce_max" ] = 0,

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			["Proxies"] = {

				["zgo2_spin"] = {
					[ "speed" ] = "$spin_speed",
					[ "snap" ] = "$spin_snap",
					[ "resultVar" ] = "$angle",
				},

				["zgo2_bounce"] = {
					[ "interval" ] = "$bounce_interval",
					[ "min" ] = "$bounce_min",
					[ "max" ] = "$bounce_max",
					[ "resultVar" ] = "$finalscale",
				}
			}
		}

		if IsRefract then
			Shader = "Refract"

			params[ "$bluramount" ] = 0

			params[ "$baserefractamount" ] = 0.01
			params[ "$refractamount" ] = 0.01

			params[ "$refracttint" ] = ConvertToVMTVector(Vector(1,1,1))

			params[ "Proxies" ][ "TextureTransform" ] = {
				[ "translateVar" ] = "$translate",
				[ "scaleVar" ] = "$finalscale",
				[ "rotateVar" ] = "$angle",
				[ "centerVar" ] = "$center",
				[ "resultVar" ] = "$bumptransform",
			}

			params[ "Proxies" ][ "zgo2_blink" ] = {
				[ "initial" ] = "$baserefractamount",
				[ "interval" ] = "$blink_interval",
				[ "min" ] = "$blink_min",
				[ "max" ] = "$blink_max",
				[ "resultVar" ] = "$refractamount",
			}
		else
			params[ "Proxies" ][ "TextureTransform" ] = {
				[ "translateVar" ] = "$translate",
				[ "scaleVar" ] = "$finalscale",
				[ "rotateVar" ] = "$angle",
				[ "centerVar" ] = "$center",
				[ "resultVar" ] = "$basetexturetransform",
			}

			params[ "Proxies" ][ "zgo2_blink" ] = {
				[ "initial" ] = "$basealpha",
				[ "interval" ] = "$blink_interval",
				[ "min" ] = "$blink_min",
				[ "max" ] = "$blink_max",
				[ "resultVar" ] = "$alpha",
			}
		end

		zgo2.ScreenEffect.CachedMaterials[ MatID ] = CreateMaterial(MatID, Shader, params)
	end
	m_material = zgo2.ScreenEffect.CachedMaterials[MatID]

	local key = "basetexture"
	if IsRefract then key = "refract" end

	local BaseTextureMat
	if PlantData.screeneffect[ key .. "_url" ] then
		zclib.Imgur.GetMaterial(tostring(PlantData.screeneffect[ key .. "_url" ]), function(result)
			if result then
				BaseTextureMat = result
			end
		end)
	end
	if not BaseTextureMat then return end

	local base_target = zgo2.util.PushTexture(255,255,255,255,MatID,function()
		surface.SetDrawColor(PlantData.screeneffect[ key .. "_color" ] or color_white)
		surface.SetMaterial(BaseTextureMat)
		surface.DrawTexturedRect(0,0,ScrW(), ScrH())
	end)
	m_material:SetTexture(IsRefract and "$normalmap" or "$basetexture", base_target)

	m_material:SetFloat("$basealpha",PlantData.screeneffect[ key .. "_alpha"] or 1)

	local scale = PlantData.screeneffect[ key .. "_scale" ]
	m_material:SetVector("$basescale",Vector(scale,scale,0))
	m_material:SetVector("$finalscale",Vector(scale,scale,0))

	m_material:SetFloat("$blink_interval", PlantData.screeneffect[ key .. "_blink_interval" ] or 0)
	m_material:SetFloat("$blink_min", PlantData.screeneffect[ key .. "_blink_min" ] or 0.1)
	m_material:SetFloat("$blink_max", PlantData.screeneffect[ key .. "_blink_max" ] or 0.2)

	m_material:SetFloat("$spin_speed", PlantData.screeneffect[ key .. "_spin_speed" ] or 0)
	m_material:SetFloat("$spin_snap", PlantData.screeneffect[ key .. "_spin_snap" ] or 0)

	m_material:SetFloat("$bounce_interval", PlantData.screeneffect[ key .. "_bounce_interval" ] or 0)
	m_material:SetFloat("$bounce_min", PlantData.screeneffect[ key .. "_bounce_min" ] or 1)
	m_material:SetFloat("$bounce_max", PlantData.screeneffect[ key .. "_bounce_max" ] or 1)

	if IsRefract then
		m_material:SetFloat("$bluramount", PlantData.screeneffect[ key .. "_blur" ] or 1)
		m_material:SetFloat("$refractamount", PlantData.screeneffect[ key .. "_ref" ] or 1)
		m_material:SetFloat("$baserefractamount", PlantData.screeneffect[ key .. "_ref" ] or 1)

		local tint = PlantData.screeneffect[ key .. "_tint" ] or color_white
		m_material:SetVector("$refracttint",zclib.util.ColorToVector(tint))
	end

	// Refresh the material
	m_material:Recompute()

	return m_material
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*
	Starts the screeneffect
*/
function zgo2.ScreenEffect.Start(PlantData,IsEditor)

	zgo2.ScreenEffect.Stop()

	// SUNSET PERF 22/12/2026 : Start repasse toutes les 0,5 s pendant qu'on fume : materiaux refaits toutes les 30 s au plus
	if IsEditor then
		zgo2.ScreenEffect.RebuildMaterial(PlantData,IsEditor)
	elseif zgo2.util.NeedMaterialBuild(PlantData) and zgo2.ScreenEffect.RebuildMaterial(PlantData) then
		zgo2.util.MaterialBuilt(PlantData)
	end

	zgo2.ScreenEffect.PlayMusic(PlantData)

	local mat_diff = BuildMaterialID(PlantData,false,IsEditor)
	local mat_refract = BuildMaterialID(PlantData,true,IsEditor)

	local ply = LocalPlayer()
	hook.Add( "RenderScreenspaceEffects", "zgo2_screeneffect_editor", function()

		if not ply:Alive() then
			zgo2.ScreenEffect.Stop(true)
			return
		end

		local intensity = 1
		if not IsEditor then
			// Scales the effect according to duration
			intensity = math.Clamp((1 / (zgo2.config.HighEffect.MaxDuration * 0.3)) * ply.zgo2_screeneffect_duration, 0, 1)

			// Scales the intensity according to THC
			intensity = (intensity / 100) * (LocalPlayer().zgo2_screeneffect_thc or 50)

			ply.zgo2_screeneffect_intensity = intensity
		end

		DrawBloom(PlantData.screeneffect.bloom_darken, PlantData.screeneffect.bloom_multiply * intensity, PlantData.screeneffect.bloom_sizex, PlantData.screeneffect.bloom_sizey, PlantData.screeneffect.bloom_passes, PlantData.screeneffect.bloom_colormul, (1 / 255) * PlantData.screeneffect.bloom_color.r, (1 / 255) * PlantData.screeneffect.bloom_color.g, (1 / 255) * PlantData.screeneffect.bloom_color.b)

		DrawMaterialOverlay("!" .. mat_diff, 0)

		DrawMaterialOverlay("!" .. mat_refract, PlantData.screeneffect.refract_ref or 0)

		DrawMotionBlur(PlantData.screeneffect.mblur_addalpha, PlantData.screeneffect.mblur_drawalpha * intensity, PlantData.screeneffect.mblur_delay)

		ply:SetDSP(PlantData.screeneffect.audio_dsp,true)

		if not IsEditor then

			ply.zgo2_screeneffect_duration = math.Clamp((ply.zgo2_screeneffect_duration or 0) - (1 * FrameTime()),0,zgo2.config.HighEffect.MaxDuration)

			if ply.zgo2_screeneffect_duration <= 0 then
				zgo2.ScreenEffect.Stop(true)
			end
		end
	end)
end

/*
	Stops the screeneffect
*/
function zgo2.ScreenEffect.Stop(Reset)
	local ply = LocalPlayer()
	if Reset then
		ply.zgo2_screeneffect_duration = nil
		ply.zgo2_screeneffect_id = nil
		zgo2.ScreenEffect.StopMusic()
	end
	ply:SetDSP(0,true)
	hook.Remove( "RenderScreenspaceEffects", "zgo2_screeneffect_editor")
end

/*
	Stops the background music for this screeneffect
*/
function zgo2.ScreenEffect.StopMusic()
	local ply = LocalPlayer()
	if ply.zgo2_ScreenEffect_AudioSource and ply.zgo2_ScreenEffect_AudioSource:IsPlaying() == true then
		ply.zgo2_ScreenEffect_AudioSource:Stop()
		ply.zgo2_ScreenEffect_AudioSource = nil
	end
end

/*
	Plays the background music for this screeneffect
*/
function zgo2.ScreenEffect.PlayMusic(PlantData)
	local ply = LocalPlayer()

	if ply.zgo2_ScreenEffect_AudioSource == nil then
		ply.zgo2_ScreenEffect_AudioSource = CreateSound(ply, "zgo2_weedmusic_" .. PlantData.uniqueid)
	end

	if ply.zgo2_ScreenEffect_AudioSource:IsPlaying() == false then
		ply.zgo2_ScreenEffect_AudioSource:Play()
		ply.zgo2_ScreenEffect_AudioSource:ChangeVolume(0, 0)
		ply.zgo2_ScreenEffect_AudioSource:ChangeVolume(1, 2)
	end
end

/*
	Sets up the music used in this screen effect
*/
function zgo2.ScreenEffect.SetMusic(PlantData,path)

	// We dont need the sound folder in the path
	if string.sub(path,1,6) == "sound/" then path = string.Replace(path,"sound/","") end

	PlantData.screeneffect.audio_music = path
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	sound.Add({
		name = "zgo2_weedmusic_" .. PlantData.uniqueid,
		channel = CHAN_STATIC,
		volume = 1,
		level = 80,
		pitch = { 100, 100 },
		sound = PlantData.screeneffect.audio_music
	})
end


/*
	Returns a bouncing valule with a nice ease
*/
local function Bounce(Interval)
	local time = CurTime() / Interval
	local sin = math.sin(time)
	sin = math.abs(sin)
	sin = math.ease.InSine(sin)
	return sin
end


/*

	Makes the value blink

*/
matproxy.Add({
    name = "zgo2_blink",
    init = function(self, mat, values)
		self.initial = values.initial
		self.interval = values.interval
		self.min = values.min
		self.max = values.max
		self.ResultTo = values.resultvar
    end,
    bind = function(self, mat, ent)

		local interval = mat:GetFloat(self.interval)
		local min = mat:GetFloat(self.min)
		local max = mat:GetFloat(self.max)

		local alpha = Lerp(0.5,min,max)
		if interval > 0 then
			alpha = Lerp(Bounce(interval),min,max)
		end
		alpha = alpha * mat:GetFloat(self.initial)

		if LocalPlayer().zgo2_screeneffect_duration and LocalPlayer().zgo2_screeneffect_duration > 0 then
			alpha = alpha * (LocalPlayer().zgo2_screeneffect_intensity or 1)
		end

		mat:SetFloat(self.ResultTo,alpha)
    end
})

/*

	Makes the value bounce, similiar to blink

*/
matproxy.Add({
    name = "zgo2_bounce",
    init = function(self, mat, values)
		self.interval = values.interval
		self.min = values.min
		self.max = values.max
		self.ResultTo = values.resultvar
    end,
    bind = function(self, mat, ent)

		local interval = mat:GetFloat(self.interval)
		local min = mat:GetFloat(self.min)
		local max = mat:GetFloat(self.max)

		local basescale = mat:GetVector("$basescale")
		local scale = basescale

		if interval > 0 then scale:Mul(Lerp(Bounce(interval),min,max)) end

		mat:SetVector(self.ResultTo,scale)
    end
})

/*

	Makes the value spin and snap to certain degrees

*/
matproxy.Add({
    name = "zgo2_spin",
    init = function(self, mat, values)
		self.speed = values.speed
		self.snap = values.snap
        self.ResultTo = values.resultvar
    end,
    bind = function(self, mat, ent)
		local speed = mat:GetFloat(self.speed)
		local snap = mat:GetFloat(self.snap)

		local angle = CurTime() * speed
		if snap > 0 then angle = zclib.util.SnapValue(snap,angle) end

		mat:SetFloat(self.ResultTo,angle)
    end
})
]=])
A("addons/gms_zero_weed/lua/","zgo2/jar/cl_jar.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Jar = zgo2.Jar or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	The weed jar holds weed

*/
function zgo2.Jar.Think(Jar)
	if zgo2.Plant.UpdateMaterials[ Jar ] == nil then
		zgo2.Plant.UpdateMaterials[ Jar ] = true
	end
end

function zgo2.Jar.Draw(Jar)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Jar:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	if zclib.Entity.GetLookTarget() ~= Jar then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local id = Jar:GetWeedID()
	if id and id > 0 then
		zgo2.HUD.Draw(Jar,function()
			local name = zgo2.Plant.GetName(id)
			local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.2
			draw.RoundedBox(20, -boxSize/2,-90, boxSize, 210, zclib.colors["black_a200"])
			draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(Jar:GetWeedAmount() .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, 20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(Jar:GetWeedTHC() .. "%", zclib.GetFont("zclib_world_font_medium"), 0, 80, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, 150, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end,0.05)
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/jar/cl_jar_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Jar = zgo2.Jar or {}

net.Receive("zgo2.Jar.Split", function(len,ply)
    zclib.Debug_Net("zgo2.Jar.Split", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local Jar = net.ReadEntity()
	if not IsValid(Jar) then return end

	zgo2.Jar.Split(Jar)
end)

function zgo2.Jar.Split(Jar)
	zclib.vgui.Page(zgo2.language["Jar"], function(main, top)
        main:SetSize(800 * zclib.wM, 400 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		local Machines_content = vgui.Create("DPanel", main)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h)
			draw.SimpleText(zgo2.language[ "Select Amount" ], zclib.GetFont("zclib_font_big"), w / 2, 20 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end

		local selectedAmount = math.Clamp(Jar:GetWeedAmount(), 0, zgo2.config.Baggy.Capacity)
		local AmountSlider = zgo2.vgui.NumSlider(Machines_content, selectedAmount, zgo2.language[ "Amount" ] .. ":", function(val)
			selectedAmount = val
		end, 0, math.Clamp(selectedAmount, 0, zgo2.config.Baggy.Capacity), 0)
		AmountSlider:Dock(TOP)
		AmountSlider:SetTall(40* zclib.hM)
		AmountSlider:DockMargin(20 * zclib.wM, 90 * zclib.hM, 20 * zclib.wM, 0 * zclib.hM)
		AmountSlider.PerformLayout = function(self) self.Label:SetWide(self:GetWide() / 6.5) end
		AmountSlider:DockPadding(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 0 * zclib.hM)
		AmountSlider:SetValue(selectedAmount)
		AmountSlider.TextArea:SetNumeric(true)
		AmountSlider.TextArea.PerformLayout = function(s, width, height)
			s:SetWide(56 * zclib.wM)
			s:SetFontInternal(zclib.GetFont("zclib_font_small"))
		end

		local yes = zgo2.vgui.Button(Machines_content, zgo2.language[ "Confirm" ], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "green01" ], function()

			if selectedAmount <= 0 then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

			main:Remove()

			// Start pointer system
			zgo2.Jar.ChooseSpawnPos(Jar,function(pos)

				zclib.PointerSystem.Stop()

				net.Start("zgo2.Jar.Split")
				net.WriteEntity(Jar)
				net.WriteUInt(math.Round(selectedAmount), 32)
				net.WriteVector(pos)
				net.SendToServer()

			end, function()
				zgo2.Jar.Split(Jar)
			end)
		end)
		yes:Dock(LEFT)
		yes:SetWide(200 * zclib.wM)
		yes:DockMargin(20 * zclib.wM, 20 * zclib.hM, 0 * zclib.wM, 20 * zclib.hM)

		local No = zgo2.vgui.Button(Machines_content, zgo2.language["Cancel"], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "red01" ], function()
			main:Remove()
		end)
		No:Dock(RIGHT)
		No:SetWide(200 * zclib.wM)
		No:DockMargin(10 * zclib.wM, 20 * zclib.hM, 20 * zclib.wM, 20 * zclib.hM)
	end)
end

function zgo2.Jar.ChooseSpawnPos(Jar,OnSelect,OnCancel)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if IsValid(SelectionWindow) then SelectionWindow:Remove() end

	local ply = LocalPlayer()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	zclib.PointerSystem.Start(Jar, function()
		// OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName = zgo2.language["Chooseposition"]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		// OnLeftClick
		local pos = zclib.PointerSystem.Data.Pos
		if not pos then return end

		if not zclib.util.InDistance(pos,ply:GetPos(), 300) then return end

		pcall(OnSelect,pos)

	end, function()

		// Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
			if zclib.PointerSystem.Data.Pos and zclib.util.InDistance(zclib.PointerSystem.Data.Pos,ply:GetPos(), 300)  then
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.colors[ "green01" ])
			else
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.colors[ "red01" ])
			end
		end
	end, nil, function()
		pcall(OnCancel)
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/joint/cl_joint.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Joint = zgo2.Joint or {}
zgo2.Joint.List = zgo2.Joint.List or {}

/*

	Bongs are used to smoke da weed

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function zgo2.Joint.Initialize(Joint)
	Joint:SetHoldType(Joint.HoldType)
	Joint.LastWeed = -1
	Joint.LastWeedAmount = -1
	Joint.WeedLevel = -1
end

function zgo2.Joint.DrawHUD(Joint)
	local weed = Joint:GetWeedID()

	if Joint.LastWeed ~= weed then
		Joint.LastWeed = weed
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		if Joint.LastWeed ~= -1 then
			Joint.WeedLevel = Joint:GetWeedAmount()
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local weed_amount = Joint:GetWeedAmount()

	if Joint.LastWeedAmount ~= weed_amount then
		Joint.LastWeedAmount = weed_amount
	end

	if Joint.LastWeed ~= -1 then
		Joint.WeedLevel = Joint.WeedLevel - 2 * FrameTime()
		Joint.WeedLevel = math.Clamp(Joint.WeedLevel, Joint.LastWeedAmount, zgo2.config.DoobyTable.WeedPerJoint)
		local width = (315 / zgo2.config.DoobyTable.WeedPerJoint) * Joint.WeedLevel
		draw.RoundedBox(5, 800 * zclib.wM, 1027 * zclib.hM, 320 * zclib.wM, 45 * zclib.hM, zclib.colors[ "black_a100" ])
		draw.RoundedBox(5, 803 * zclib.wM, 1029 * zclib.hM, width * zclib.wM, 41 * zclib.hM, zgo2.Plant.GetColor(weed))
		draw.SimpleText(zgo2.Plant.GetName(weed), zclib.GetFont("zclib_font_medium"), 960 * zclib.wM, 1065 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

function zgo2.Joint.Think(Joint)
	zclib.util.LoopedSound(LocalPlayer(), "zgo2_joint_loop", Joint:GetIsSmoking())
end

function zgo2.Joint.Holster(Joint)
	if IsValid(LocalPlayer()) then
		LocalPlayer():StopSound("zgo2_joint_loop")
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function zgo2.Joint.OnRemove(Joint)
	if IsValid(LocalPlayer()) then
		LocalPlayer():StopSound("zgo2_joint_loop")
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/lamp/cl_lamp.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Lamp = zgo2.Lamp or {}
zgo2.Lamp.List = zgo2.Lamp.List or {}

/*

	Lamps are used to provide the plants with light, depending on the lamp it can have diffrent colors, muliply bulbs and a wider light cone

*/
function zgo2.Lamp.Initialize(Lamp)
	Lamp:DrawShadow(false)
	Lamp:DestroyShadow()

	Lamp.PixVis =  {}

	Lamp.LightColor = Lamp.LightColor or Color(255,220,150)

	timer.Simple(0.2, function()
		if IsValid(Lamp) then
			Lamp.m_Initialized = true
		end
	end)
end

function zgo2.Lamp.OnRemove(Lamp)
	zgo2.Lamp.List[Lamp] = nil
	zgo2.Lamp.RemoveCones(Lamp)
	Lamp:StopSound(zgo2.Lamp.CausesHeat(Lamp) and "zgo2_lamp_sodium_loop" or "zgo2_lamp_led_loop")
end

// SUNSET PERF 29/10/2026 : capture client du 28/10 23h47 : Draw de la lampe 230 Ko/s + DrawTranslucent 115 Ko/s
// (RENDERGROUP_BOTH : Draw passe 2 fois par image). Une LED recalculait a chaque dessin ~8 Vector par sprite
// (8 sprites par ampoule) et le panneau ses LocalToWorld. Ces positions ne dependent que de la position et des
// angles de la lampe : elles sont gardees tant que GetPos et GetAngles sont identiques au bit pres (calculees une
// fois par la meme expression qu'avant, donc memes valeurs). Rendu identique.
local function DrawCache(Lamp, pos)
	local ang = Lamp:GetAngles()
	local c = Lamp.zgo2_DrawCache
	if c == nil or c.pos ~= pos or c.ang ~= ang or c.dl == nil then
		c = { pos = pos, ang = ang, l2w = {}, l2wa = {}, spr = {}, dl = {} }
		Lamp.zgo2_DrawCache = c
	end
	return c
end

// Les Vector/Angle gardes ne sont jamais modifies : cam.Start3D2D, util.PixelVisible et render.DrawSprite les copient
local function L2W(c, Lamp, lpos)
	local w = c.l2w[lpos]
	if w == nil then
		w = Lamp:LocalToWorld(lpos)
		c.l2w[lpos] = w
	end
	return w
end

local function L2WA(c, Lamp, lang)
	local w = c.l2wa[lang]
	if w == nil then
		w = Lamp:LocalToWorldAngles(lang)
		c.l2wa[lang] = w
	end
	return w
end

/*
	Draw ui and light stuff
*/
function zgo2.Lamp.OnDraw(Lamp)

	// Position de la lampe et du joueur : lues une fois par dessin (PixVisLight les renvoie s'il les a lues)
	local pos, lpPos, c

	// Draw the light sprites
	if zgo2.Lamp.EmittingLight(Lamp) then
		pos, lpPos, c = zgo2.Lamp.PixVisLight(Lamp)
	end

	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if pos == nil then pos = Lamp:GetPos() end
	if lpPos == nil then lpPos = LocalPlayer():GetPos() end
	if zclib.util.InDistance(pos, lpPos, zgo2.util.RenderDistance_UI) == false then return end
	if c == nil then c = DrawCache(Lamp, pos) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	local switch_vec , switch_ang = zgo2.Lamp.GetUI_Switch(Lamp)

	// Draw some light switch indicator
	local w, h = 100, 100
	cam.Start3D2D(L2W(c, Lamp, switch_vec), L2WA(c, Lamp, switch_ang), 0.05)

		draw.RoundedBox(h/2, -w / 2, -h / 2, w, h, Lamp:GetLightSwitch() and zclib.colors["orange01"] or zclib.colors["blue02"])
		surface.SetDrawColor(zclib.colors[ "white_a100" ])
		surface.SetMaterial(zclib.Materials.Get("switch"))
		surface.DrawTexturedRectRotated(0, 0, w, h, 0)

		if Lamp:OnLightSwitch(LocalPlayer()) then
			draw.RoundedBox(h / 2, -w / 2, -h / 2, w, h, zclib.colors[ "white_a100" ])
		end
	cam.End3D2D()

	// If the lamp support multi colors then add a color change button
	if zgo2.Lamp.CanChangeColor(Lamp) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		local color_vec , color_ang = zgo2.Lamp.GetUI_Color(Lamp)

		cam.Start3D2D(L2W(c, Lamp, color_vec), L2WA(c, Lamp, color_ang), 0.05)

			draw.RoundedBox(h/2, -w / 2, -h / 2, w, h, Lamp.LightColor or zclib.colors["blue02"])

			surface.SetDrawColor(zclib.colors[ "white_a100" ])
			surface.SetMaterial(zclib.Materials.Get("appearance"))
			surface.DrawTexturedRectRotated(0, 0, w, h, 0)

			if Lamp:OnColorChange(LocalPlayer()) then
				draw.RoundedBox(h / 2, -w / 2, -h / 2, w, h, zclib.colors[ "white_a100" ])
			end
		cam.End3D2D()
	end

	// Draw some power indicator
	if Lamp:GetPower() > 0 then

		local power_vec , power_ang = zgo2.Lamp.GetUI_Power(Lamp)

		cam.Start3D2D(L2W(c, Lamp, power_vec), L2WA(c, Lamp, power_ang), 0.05)
			zgo2.util.DrawBar(250,50,zclib.Materials.Get("zgo2_icon_power"), zclib.colors[ "orange01" ],0, 0, (1 / zgo2.config.Battery.Power) * Lamp:GetPower())
		cam.End3D2D()
	end
end

/*
	Render the visible Light sprite
*/
// Renvoie la position de la lampe, celle du joueur et le cache s'ils ont ete lus (OnDraw les reprend)
function zgo2.Lamp.PixVisLight(Lamp)
	if not zclib.Convar.GetBool("zgo2_cl_lightsprite") then return end
	local pos, lpPos = Lamp:GetPos(), LocalPlayer():GetPos()
	if zclib.util.InDistance(pos, lpPos, 600) == false then return pos, lpPos end

	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return pos, lpPos end
	if not dat.visuals then return pos, lpPos end

	local c
	for k,v in pairs(dat.visuals) do
		if not v.sprite then continue end

		if not zgo2.Lamp.HasBulb(Lamp,k) then
			continue
		end

		local w,h = v.sprite.w , v.sprite.h

		if c == nil then c = DrawCache(Lamp, pos) end
		local LightPos = L2W(c, Lamp, v.lpos)

		render.SetMaterial(zclib.Materials.Get("light_sprite"))

		// (ViewNormal = LightPos - EyePos() normalise n'etait utilise nulle part : retire)

		//debugoverlay.BoxAngles( LightPos, Vector(-2,-20,-10), Vector(2,20,2), Lamp:LocalToWorldAngles(v.lang), 0.01,Color( 0, 255, 0 ,10) )

		// Create the handler if it doesent exist
		if Lamp.PixVis[k] == nil then Lamp.PixVis[k] = util.GetPixelVisibleHandle() end

		local Visibile = util.PixelVisible(LightPos, 1, Lamp.PixVis[k])
		if (not Visibile or Visibile < 0.1) then continue end

		if v.sprite.count then
			// Positions des sprites calculees une fois (meme expression qu'avant) tant que la lampe ne bouge pas
			local list = c.spr[v]
			if list == nil then
				list = {}
				local ang = Lamp:LocalToWorldAngles(v.lang)
				for i = 1, v.sprite.count do
					list[i] = Lamp:LocalToWorld(v.lpos) + (-ang:Right() * (v.sprite.z_dist * i)) + (ang:Right() * (v.sprite.z_dist * (v.sprite.count / 1.8)))
				end
				c.spr[v] = list
			end
			for i = 1, #list do
				render.DrawSprite(list[i], w, h, Lamp.LightColor)
			end
		else
			render.DrawSprite(LightPos, w, h, Lamp.LightColor)
		end
	end

	return pos, lpPos, c
end

/*
	Render dynamic light
*/
// LampPos : position de la lampe deja lue par PreDraw (facultatif)
function zgo2.Lamp.DynamicLight(Lamp, LampPos)
	if not zclib.Convar.GetBool("zgo2_cl_dynlight") then return end

	/*
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return end
	if not dat.visuals then return end
	local v = dat.visuals[1]
	local pos = Lamp:LocalToWorld(v.light.lpos or v.lpos) + (Lamp:LocalToWorldAngles(v.light.lang or v.lang):Up() * -5)

	local dlight01 = DynamicLight(Lamp:EntIndex())
	if dlight01 then
		dlight01.pos = pos
		dlight01.r = Lamp.LightColor.r
		dlight01.g = Lamp.LightColor.g
		dlight01.b = Lamp.LightColor.b
		dlight01.brightness = 1
		dlight01.Decay = 1000
		dlight01.Size = v.light.size * 2
		dlight01.DieTime = CurTime() + 1
	end
	*/

	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return end
	if not dat.visuals then return end

	local c
	for k, v in pairs(dat.visuals) do

		if not zgo2.Lamp.HasBulb(Lamp,k) then
			continue
		end

		if not v.light then continue end

		// SUNSET PERF 22/12/2026 : position gardee tant que la lampe ne bouge pas (meme calcul qu'avant)
		if c == nil then c = DrawCache(Lamp, LampPos or Lamp:GetPos()) end
		local pos = c.dl[v]
		if pos == nil then
			pos = Lamp:LocalToWorld(v.light.lpos or v.lpos) + (Lamp:LocalToWorldAngles(v.light.lang or v.lang):Up() * -1)
			pos = pos + (Lamp:LocalToWorldAngles(v.light.lang or v.lang):Up() * -(v.light.offset or 1))
			c.dl[v] = pos
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		local dlight01 = DynamicLight(Lamp:EntIndex() + pos.x + pos.y + pos.z)
		if dlight01 then

			//debugoverlay.Sphere(pos,1,0.1,Color( 255, 0, 0 ),false)

			dlight01.pos = pos
			dlight01.r = Lamp.LightColor.r
			dlight01.g = Lamp.LightColor.g
			dlight01.b = Lamp.LightColor.b
			dlight01.brightness = 1
			dlight01.Decay = 1000
			dlight01.Size = v.light.size
			dlight01.DieTime = CurTime() + 1
		end
	end
end

/*
	Adds the lamp to the list
*/
function zgo2.Lamp.OnThink(Lamp)
	if zgo2.Lamp.List[Lamp] == nil then
		zgo2.Lamp.List[Lamp] = true
	end

	zclib.util.LoopedSound(Lamp, zgo2.Lamp.CausesHeat(Lamp) and "zgo2_lamp_sodium_loop" or "zgo2_lamp_led_loop", zgo2.Lamp.IsEmittingLight(Lamp))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Handles the client light ray model being created / Updated
*/
function zgo2.Lamp.Logic()
    for ent,_ in pairs(zgo2.Lamp.List) do
        if not IsValid(ent) then
			continue
		end

		if not ent.m_Initialized then continue end

		if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then
			ent.ReceiveBulbData = nil
			continue
		end

		// Ask the server about the current bulbs info if the lamp has some
		if zgo2.Lamp.UsesBulbs(ent) and (ent.NextBulbRequest == nil or CurTime() > ent.NextBulbRequest) and not ent.ReceiveBulbData then
			net.Start("zgo2.Lamp.UpdateBulbs")
			net.WriteEntity(ent)
			net.SendToServer()
			ent.NextBulbRequest = CurTime() + 3
		end

        // If we cant see the lamp then skip
        if zclib.util.IsInsideViewCone(ent:GetPos(),EyePos(),EyeAngles(),1000,2000) == false then
			ent.UpdatedLight_model = nil
            continue
        end

		// Remove the light ray if we are not emitting light
		if not zgo2.Lamp.EmittingLight(ent) then
			zgo2.Lamp.RemoveCones(ent)
			ent.UpdatedLight_model = nil
			continue
		end

		if ent.UpdatedLight_model == nil then

			// Create  / update the light models for this lamp
			zgo2.Lamp.UpdateLight(ent)

			ent.UpdatedLight_model = true
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

		zgo2.Lamp.UpdateLightBeam(ent)
    end
end
zclib.Timer.Remove("zgo2_lamp_logic")
zclib.Timer.Create("zgo2_lamp_logic", 1, 0, function() zgo2.Lamp.Logic() end)

function zgo2.Lamp.PreDraw()
	if not LocalPlayer().zgo2_Initialized then return end
	// SUNSET PERF 22/12/2026 : DynamicLight ne fait rien quand ce reglage est coupe ; position du joueur lue une fois
	if not zclib.Convar.GetBool("zgo2_cl_dynlight") then return end
	local lpPos
	for ent,_ in pairs(zgo2.Lamp.List) do
        if not IsValid(ent) then
			continue
		end

		if not ent.m_Initialized then continue end

		local pos = ent:GetPos()
		if lpPos == nil then lpPos = LocalPlayer():GetPos() end
		if zclib.util.InDistance(pos, lpPos, 600) == false then continue end

		// Remove the light ray if we are not emitting light
		if not zgo2.Lamp.EmittingLight(ent) then
			continue
		end

		// Draw the realtime dynamic light
		zgo2.Lamp.DynamicLight(ent, pos)
    end
end
zclib.Hook.Remove("PreDrawHUD", "zgo2_lamp_draw")
zclib.Hook.Add("PreDrawHUD", "zgo2_lamp_draw", function() zgo2.Lamp.PreDraw() end)

/*
	Creates a clientmodel
*/
local function AddCSEnt(Lamp,mdl)

	local ent = ClientsideModel( mdl )
	if not IsValid(ent) then return end
	table.insert(zgo2.ClientModels,ent)
	ent:SetModel(mdl)
	ent:Spawn()

	local width,height = 1,2.5
	local scale = Vector(width,width,height)
	local vmat = Matrix()
	vmat:Scale(scale)
	ent:EnableMatrix( "RenderMultiply", vmat )

	ent:SetParent(Lamp)
	ent.Lamp = Lamp
	return ent
end

/*
	Creates / Updates the LightRays
*/
function zgo2.Lamp.UpdateLight(Lamp)

	if not zclib.Convar.GetBool("zgo2_cl_lightbeam") then
		zgo2.Lamp.RemoveCones(Lamp)
		return
	end

	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return end
	if not dat.visuals then return end

	if Lamp.LightCones == nil then Lamp.LightCones = {} end

	if not zgo2.Lamp.EmittingLight(Lamp) then return end

	for k,v in pairs(dat.visuals) do
		if not v.cone then continue end

		if not zgo2.Lamp.HasBulb(Lamp,k) then
			if IsValid(Lamp.LightCones[k]) then
				Lamp.LightCones[k]:Remove()
			end
			continue
		end

		if not IsValid(Lamp.LightCones[k]) then
			Lamp.LightCones[k] = AddCSEnt(Lamp,"models/zerochain/props_growop2/zgo2_lightray01.mdl")
			Lamp.LightCones[k]:SetRenderMode(RENDERMODE_TRANSCOLOR)
			zgo2.Lamp.UpdateBeamColor(Lamp,Lamp.LightCones[k])
		end
		Lamp.LightCones[k]:SetParent(nil)
		Lamp.LightCones[k]:SetPos(Lamp:LocalToWorld(v.lpos))
		Lamp.LightCones[k]:SetAngles(Lamp:LocalToWorldAngles(v.lang))
		Lamp.LightCones[k]:SetParent(Lamp)
	end
end

/*
	Removes all the light cones from the lamp
*/
function zgo2.Lamp.RemoveCones(Lamp)
	if Lamp.LightCones then
		for k,v in pairs(Lamp.LightCones) do
			if v and IsValid(v) then v:Remove() end
		end
	end
end

/*
	Gets called when the light color changes
*/
function zgo2.Lamp.OnColorChange(Lamp)
	if IsValid(Lamp) and Lamp.LightCones then
		for k, v in pairs(Lamp.LightCones) do
			if v and IsValid(v) then
				zgo2.Lamp.UpdateBeamColor(Lamp,v)
			end
		end
	end
end

function zgo2.Lamp.UpdateBeamColor(Lamp,Beam)
	Beam:SetColor(Color(Lamp.LightColor.r * 0.4,Lamp.LightColor.g * 0.4,Lamp.LightColor.b * 0.4,255))
end

/*
	Updates the light beam scale according to where the lamp light is hitting the wall
*/
function zgo2.Lamp.UpdateLightBeam(Lamp)

	if not zclib.Convar.GetBool("zgo2_cl_lightbeam") then
		zgo2.Lamp.RemoveCones(Lamp)
		return
	end

	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())

	for id,data in pairs(dat.visuals) do

		if not Lamp.LightCones then continue end

		local ent = Lamp.LightCones[id]

		if not zgo2.Lamp.HasBulb(Lamp,id) then
			if IsValid(ent) then
				ent:Remove()
			end
			continue
		end

		if not IsValid(ent) then continue end

		ent:SetParent(nil)

		local pos,ang = Lamp:LocalToWorld(data.lpos) , Lamp:LocalToWorldAngles(data.lang)

		ent:SetPos(pos)
		ent:SetAngles(ang)

		local dist = 300

		ang:RotateAroundAxis(ang:Right(),-90)

		local tr = util.TraceLine( {
			start = pos,
			endpos = pos + ang:Forward() * dist,
			mask = MASK_PLAYERSOLID_BRUSHONLY,
		} )

		local len = 1
		if tr and tr.Fraction then len = tr.Fraction end

		// debugoverlay.Line(pos,pos + ang:Forward() * dist,1,Color( 0, 255, 0 ),true)
		// debugoverlay.Text( pos, id, 1, true )

		local scale = Vector(data.cone.w ,data.cone.h,data.cone.d * len)
		local vmat = Matrix()
		vmat:Scale(scale)
		ent:EnableMatrix( "RenderMultiply", vmat )

		ent:SetParent(Lamp)
	end
end

/*
	Update which slots has which bulb
*/
net.Receive("zgo2.Lamp.UpdateBulbs", function(len,ply)
    zclib.Debug_Net("zgo2.Lamp.UpdateBulbs", len)

    local Lamp = net.ReadEntity()
	if not IsValid(Lamp) then return end
	if not Lamp:IsValid() then return end
	if Lamp:GetClass() ~= "zgo2_lamp" then return end

	local count = net.ReadUInt(4)

	Lamp.Bulbs = {}
	for i=1,count do Lamp.Bulbs[net.ReadUInt(4)] = net.ReadBool() end

	zgo2.Lamp.UpdateLight(Lamp)

	Lamp.ReceiveBulbData = true
end)

/*
	Returns true if all bulbs are added
*/
function zgo2.Lamp.HasBulb(Lamp,id)
	if not zgo2.Lamp.UsesBulbs(Lamp) then return true end
	if not Lamp.Bulbs then return false end

	return Lamp.Bulbs[id] == true
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/lamp/cl_lamp_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Lamp = zgo2.Lamp or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

net.Receive("zgo2.Lamp.SelectColor", function(len, ply)
	zclib.Debug_Net("zgo2.Lamp.SelectColor", len)
	local Lamp = net.ReadEntity()
	zgo2.Lamp.OpenColorSelector(Lamp)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zgo2.Lamp.OpenColorSelector(Lamp)
	zclib.vgui.Page(zgo2.language[ "Light Color" ], function(main, top)
		main:SetSize(400 * zclib.wM, 300 * zclib.hM)
		main:DockPadding(0, 15, 0, 10)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors[ "red01" ], function()
			main:Close()
		end, function() return false end, zgo2.language[ "Close" ])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		local color = Lamp:GetLampColor()
		color = Color(color.x, color.y, color.z)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		local paint_color = zclib.vgui.Colormixer(main, color, function(col) end, function(col, s)
			net.Start("zgo2.Lamp.SelectColor")
			net.WriteEntity(Lamp)
			net.WriteUInt(col.r, 8)
			net.WriteUInt(col.g, 8)
			net.WriteUInt(col.b, 8)
			net.SendToServer()
		end)

		paint_color:DockMargin(10, 0, 10, 0)
		paint_color:Dock(FILL)
		paint_color:SetWangs(false)
		paint_color:SetAlphaBar(false)
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/lamp/sh_lamp.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Lamp = zgo2.Lamp or {}

/*

	Lamps are used to provide the Lamps with light, depending on the lamp it can have diffrent colors, muliply bulbs and a wider light cone

*/

/*
	Get the UniqueID
*/
function zgo2.Lamp.GetID(ListID)
    return zgo2.Lamp.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Lamp.GetListID(UniqueID)
    return zgo2.config.Lamps_ListID[UniqueID] or 0
end

/*
	Get the Lamp config data
*/
function zgo2.Lamp.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Lamps[UniqueID] then return zgo2.config.Lamps[UniqueID] end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Lamp.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Lamps[id] then
        return zgo2.config.Lamps[id]
    end
end

/*
	Tell us if the lamp currently capable of emitting light
*/
function zgo2.Lamp.EmittingLight(Lamp)
	return Lamp:GetLightSwitch() and Lamp:GetPower() > 0
end

/*
	Returns the current color of the lamp
*/
function zgo2.Lamp.GetLightColor(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return Color(255,220,150) end
	return dat.color.default or Color(255,220,150)
end

/*
	Returns the name
*/
function zgo2.Lamp.GetName(UniqueID)
	local dat = zgo2.Lamp.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end

/*
	Called when the light color changes
*/
function zgo2.Lamp.UpdateLightColorVar(Lamp,newColor)
	Lamp.LightColor = Color(newColor.x,newColor.y,newColor.z,225)

	if CLIENT then
		zgo2.Lamp.OnColorChange(Lamp)
	end

	Lamp.ColorHue, Lamp.ColorSat, Lamp.ColorVal = ColorToHSV(Lamp.LightColor)
end

/*
	Returns if this lamp can change its color
*/
function zgo2.Lamp.CanChangeColor(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if not dat then return false end
	return dat.color.change == true
end

/*
	Returns if this lamp causes heat
*/
function zgo2.Lamp.CausesHeat(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	return dat.heat == true
end

/*
	Returns if this lamp can only be placed in a tent
*/
function zgo2.Lamp.TentOnly(LampID)
	local dat = zgo2.Lamp.GetData(LampID)
	return dat.tent == true
end

/*
	Returns if this lamp uses bulbs
*/
function zgo2.Lamp.UsesBulbs(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	return dat.bulbs
end

/*
	Check if the provided position is in the lit area
*/
function zgo2.Lamp.InsideLightArea(Lamp,ent)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	local tPos = Lamp:WorldToLocal(ent:GetPos())

	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	local result
	for k,data in pairs(dat.visuals) do

		if Lamp.Bulbs and not Lamp.Bulbs[k] then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		local lpos , lang, h, d = data.lpos , data.lang , data.cone.h , data.cone.d

		h = h * 65
		d = d * 150 // 320

		local bpos,bang = Lamp:LocalToWorld(lpos) , Lamp:LocalToWorldAngles(lang)
		bang:RotateAroundAxis(bang:Right(),-90)
		local tr = util.TraceLine( {
			start = bpos,
			endpos = bpos + bang:Forward() * d,
			mask = MASK_PLAYERSOLID_BRUSHONLY,
		} )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		// How much of the fraction was used?
		if tr and tr.Fraction then d = d * tr.Fraction end

		// Check if the position of the plant is in distance of the light cone, if its inside the view cone and if its height is in the allowed range
		// NOTE Its a lot of checks but way better then calling ents.FindInCone per second per plant and i also dont have to Calculate a rotated box check.
		if zclib.util.InDistance(bpos, ent:GetPos(), d) and zclib.util.IsInsideViewCone(ent:GetPos(),bpos,bang,d,400) and tPos.z > -60 and tPos.z < h then
			//debugoverlay.Sphere(ent:GetPos(),5,1,Color( 0,255, 0 ),true)
			result = true
			break
		end
	end

	return result
end

/*
	Returns the ui data
*/
// Where is the on switch
local switch_vec = Vector(4.3, 0, 42)
local switch_ang = Angle(0, 90, 90)

// Where is the color change button
local color_vec = Vector(4.3, 0, 35)
local color_ang = Angle(0, 90, 90)

// Where should the power be displayed
local power_vec = Vector(18.5, 0, 7)
local power_ang = Angle(0, 90, 90)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.Lamp.GetUI_Power(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if dat.ui then
		return dat.ui.power_vec or power_vec , dat.ui.power_ang or power_ang
	else
		return power_vec , power_ang
	end
end

function zgo2.Lamp.GetUI_Switch(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if dat.ui then
		return dat.ui.switch_vec or switch_vec , dat.ui.switch_ang or switch_ang
	else
		return switch_vec , switch_ang
	end
end

function zgo2.Lamp.GetUI_Color(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	if dat.ui then
		return dat.ui.color_vec or color_vec , dat.ui.color_ang or color_ang
	else
		return color_vec , color_ang
	end
end

/*
	Returns if this lamp causes heat
*/
function zgo2.Lamp.GetPowerUsage(Lamp)
	local dat = zgo2.Lamp.GetData(Lamp:GetLampID())
	return dat.power or 1
end

/*
	Returns how many bulbs the lamp has
*/
function zgo2.Lamp.GetActiveBulbs(Lamp)
	if Lamp.Bulbs then
		local count = 0
		for k, v in pairs(Lamp.Bulbs) do if v then count = count + 1 end end
		return count
	else
		return 99
	end
end

/*
	Is the lamp currently emitting light?
*/
function zgo2.Lamp.IsEmittingLight(Lamp)
	return Lamp:GetLightSwitch() and Lamp:GetPower() > 0 and zgo2.Lamp.GetActiveBulbs(Lamp) > 0
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_cn.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "cn" then
	zgo2.language[ "Close" ] = "关闭"
	zgo2.language[ "Back" ] = "返回"
	zgo2.language[ "Delete" ] = "删除"
	zgo2.language[ "Save" ] = "保存"
	zgo2.language[ "Edit" ] = "编辑"
	zgo2.language[ "confirm_delete" ] = "删除吗?"
	zgo2.language[ "confirm_duplicate" ] = "复制吗?"
	zgo2.language[ "Duplicate" ] = "复制"
	zgo2.language[ "ClipboardTooltip" ] = "复制到剪贴板"
	zgo2.language[ "Create" ] = "创建"
	zgo2.language[ "Randomize" ] = "随机"
	zgo2.language[ "Randomize Style" ] = "随机样式"
	zgo2.language[ "Randomizing" ] = "随机中..."
	zgo2.language[ "Price" ] = "价格"
	zgo2.language[ "Capacity" ] = "容量"
	zgo2.language[ "Name" ] = "名称"
	zgo2.language[ "Rank Restriction" ] = "组别限制"
	zgo2.language[ "Job Restriction" ] = "职业限制"
	zgo2.language[ "Basic" ] = "基础的"
	zgo2.language[ "Main" ] = "主要的"
	zgo2.language[ "Mesh" ] = "网状化"
	zgo2.language[ "Color" ] = "颜色"
	zgo2.language[ "Image" ] = "图像"
	zgo2.language[ "Shine" ] = "发光"
	zgo2.language[ "Exponent" ] = "期望"
	zgo2.language[ "Boost" ] = "提升"
	zgo2.language[ "Tint" ] = "着色"
	zgo2.language[ "Fresnel" ] = "菲涅耳"
	zgo2.language[ "PositionX" ] = "X位置"
	zgo2.language[ "PositionY" ] = "Y位置"
	zgo2.language[ "Scale" ] = "比例"
	zgo2.language[ "Color01" ] = "颜色01"
	zgo2.language[ "Color02" ] = "颜色02"
	zgo2.language[ "Stat Editor" ] = "统计编辑器"
	zgo2.language[ "Seed Editor" ] = "种子编辑器"
	zgo2.language[ "Effect Editor" ] = "效果编辑器"
	zgo2.language[ "Width" ] = "宽度"
	zgo2.language[ "Height" ] = "高度"
	zgo2.language[ "Style - Stem" ] = "风格 - 茎"
	zgo2.language[ "Style - Leaf01" ] = "风格 - 叶子01"
	zgo2.language[ "Style - Leaf02" ] = "风格 - 叶子02"
	zgo2.language[ "Style - Bud" ] = "风格 - 芽"
	zgo2.language[ "Style - Hair" ] = "风格 - 鬃"
	zgo2.language[ "Title" ] = "标题"
	zgo2.language[ "Display" ] = "展示"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "质地"
	zgo2.language[ "Alpha" ] = "阿尔法"
	zgo2.language[ "Spin - Speed" ] = "旋转-速度"
	zgo2.language[ "Spin - Step" ] = "旋转-步骤"
	zgo2.language[ "Blink - Interval" ] = "闪烁 - 间隔"
	zgo2.language[ "Blink - Min" ] = "闪烁 - 最小"
	zgo2.language[ "Blink - Max" ] = "闪烁 - 最大"
	zgo2.language[ "Bounce - Interval" ] = "反弹 - 间隔"
	zgo2.language[ "Bounce - Min" ] = "弹跳 - 最小"
	zgo2.language[ "Bounce - Max" ] = "弹跳 - 最大"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "翘曲（正常映射折射）"
	zgo2.language[ "Refraction" ] = "折射角"
	zgo2.language[ "Blur" ] = "模糊"
	zgo2.language[ "Bloom" ] = "盛开"
	zgo2.language[ "Darken" ] = "加深"
	zgo2.language[ "Multiply" ] = "乘"
	zgo2.language[ "SizeX" ] = "尺寸X"
	zgo2.language[ "SizeY" ] = "尺寸Y"
	zgo2.language[ "Passes" ] = "通过"
	zgo2.language[ "ColorMultiply" ] = "多重颜色"
	zgo2.language[ "Ranks" ] = "组别"
	zgo2.language[ "Jobs" ] = "职业"
	zgo2.language[ "Add Item" ] = "添加物品"
	zgo2.language[ "Motion Blur" ] = "运动模糊"
	zgo2.language[ "AddAlpha" ] = "添加阿尔法"
	zgo2.language[ "DrawAlpha" ] = "绘制阿尔法"
	zgo2.language[ "Delay" ] = "延迟"
	zgo2.language[ "Music File" ] = "音乐文件"
	zgo2.language[ "Music Libary" ] = "音乐库"
	zgo2.language[ "Invalid File" ] = "无效的文件!"
	zgo2.language[ "Play" ] = "播放"
	zgo2.language[ "Stop" ] = "停止"
	zgo2.language[ "BlendMode" ] = "混合模式"
	zgo2.language[ "ClipboardNotify" ] = "数据已复制到剪贴板!"
	zgo2.language[ "Yes" ] = "是的"
	zgo2.language[ "No" ] = "不"
	zgo2.language[ "Cached Images" ] = "已缓存的图像"
	zgo2.language[ "Loading" ] = "加载中"
	zgo2.language[ "Audio" ] = "声音信号"
	zgo2.language[ "Bong Selection" ] = "水烟枪选择"
	zgo2.language[ "Bong Editor" ] = "水烟枪编辑器"
	zgo2.language[ "Missing Weed" ] = "缺失种子!"
	zgo2.language[ "Missing Jar" ] = "缺失罐子!"
	zgo2.language[ "WrongWeedTypeJar" ] = "罐子里的杂草类型不对!"
	zgo2.language[ "WrongJob" ] = "你没有正确的工作来做这个!"
	zgo2.language[ "WrongRank" ] = "你没有正确的组别来做这个!"
	zgo2.language[ "StartPoint" ] = "设置开始的点"
	zgo2.language[ "EndPoint" ] = "设置结束的点"
	zgo2.language[ "Cancel" ] = "取消"
	zgo2.language[ "Confirm" ] = "确认"
	zgo2.language[ "Connect" ] = "连接"
	zgo2.language[ "Disconnect" ] = "断开连接"
	zgo2.language[ "Light Color" ] = "灯光颜色"
	zgo2.language[ "Logbook" ] = "日志簿"
	zgo2.language[ "Logbook_share_tooltip" ] = "与另一名玩家共享日志簿。（他/她的日志数据将添加到您的日志中）"
	zgo2.language[ "Logbook_reset_tooltip" ] = "重置日志数据."
	zgo2.language[ "Share" ] = "分享"
	zgo2.language[ "Amount" ] = "数量"
	zgo2.language[ "Expenses" ] = "费用"
	zgo2.language[ "Earnings" ] = "收益"
	zgo2.language[ "Shipping Cost" ] = "购买消费"
	zgo2.language[ "Dryline Rope" ] = "干绳索"
	zgo2.language[ "Choose Mule" ] = "选择马仔"
	zgo2.language[ "Speed" ] = "速度"
	zgo2.language[ "Spillage" ] = "溢出"
	zgo2.language[ "Choose" ] = "选择"
	zgo2.language[ "NotEnoughMoney" ] = "你没有足够的钱!"
	zgo2.language[ "Export" ] = "出口"
	zgo2.language[ "Export_tooltip" ] = "使用选定的马仔将杂草出口到不同的市场."
	zgo2.language[ "Select Destination" ] = "选择目的地"
	zgo2.language[ "Start" ] = "开始"
	zgo2.language[ "km" ] = "公里"
	zgo2.language[ "Contracts" ] = "合同"
	zgo2.language[ "Fee" ] = "服务费"
	zgo2.language[ "transfer_limit" ] = "达到传送限制!"
	zgo2.language[ "no_selection" ] = "没有选择任何东西!"
	zgo2.language[ "invalid_cargo_destination" ] = "你的货物已经到了!"
	zgo2.language[ "cargo_export_tooltip" ] = "将所选货物出口到另一个市场."
	zgo2.language[ "cargo_sell_tooltip" ] = "在当前市场上出售选定的货物."
	zgo2.language[ "Sell" ] = "出售"
	zgo2.language[ "NoCargo" ] = "[ 请勿装卸 ]"
	zgo2.language[ "Select Amount" ] = "选择金额"
	zgo2.language[ "California" ] = "加利福尼亚"
	zgo2.language[ "Jamaica" ] = "牙买加"
	zgo2.language[ "Amsterdam" ] = "阿姆斯特丹"
	zgo2.language[ "Tokyo" ] = "日本"
	zgo2.language[ "Sydney" ] = "悉尼"
	zgo2.language[ "Taiwan" ] = "台湾"
	zgo2.language[ "Tansania" ] = "坦萨尼亚"
	zgo2.language[ "Chile" ] = "智利"
	zgo2.language[ "Paris" ] = "巴黎"
	zgo2.language[ "Kiev" ] = "基辅"
	zgo2.language[ "Moscow" ] = "莫斯科"
	zgo2.language[ "New York" ] = "纽约"
	zgo2.language[ "Beijing" ] = "北京"
	zgo2.language[ "Grow Time" ] = "生长时间"
	zgo2.language[ "Harvest Amount" ] = "收获数量"
	zgo2.language[ "Speed Boost" ] = "速度提升"
	zgo2.language[ "Harvest Boost" ] = "收获提升"
	zgo2.language[ "Capacity" ] = "容量"
	zgo2.language[ "RefillRate" ] = "填充率"
	zgo2.language[ "Fuel Capacity" ] = "燃料容量"
	zgo2.language[ "PowerRate" ] = "功率"
	zgo2.language[ "Purchase" ] = "购买"
	zgo2.language[ "PotsToRackRequierment" ] = "罐子需要放在架子上或帐篷里!"
	zgo2.language[ "LampsToTentRequierment" ] = "这盏灯只能放在帐篷里!"
	zgo2.language[ "MotorToClipper" ] = "这只能安装在除草机中!"
	zgo2.language[ "BulbToSodiumLamp" ] = "这只能安装在钠灯中!"
	zgo2.language[ "BatteryToMachine" ] = "这只能安装在灯或除草机上!"
	zgo2.language[ "ClipperNeedsMotor" ] = "首先需要升级电机!"
	zgo2.language[ "Weed Dealer" ] = "杂草经销商"
	zgo2.language[ "Export Manager" ] = "出口管理"
	zgo2.language[ "Cargo Info" ] = "货物信息"
	zgo2.language[ "Cargo Info Tooltip" ] = "显示你可以在这里出售哪些货物."
	zgo2.language[ "Request Pickup" ] = "请求取货"
	zgo2.language[ "Request Pickup Tooltip" ] = "将你的商品发送到全球市场."
	zgo2.language[ "Marketplace" ] = "市场"
	zgo2.language[ "Marketplace Tooltip" ] = "打开市场地图"
	zgo2.language[ "Buy Bongs" ] = "购买水烟枪"
	zgo2.language[ "Buy Bongs Tooltip" ] = "打开水烟枪枪店"
	zgo2.language[ "Quick Sell" ] = "快速出售"
	zgo2.language[ "Quick Sell Tooltip" ] = "直接出售少量杂草."
	zgo2.language[ "Bongs" ] = "水烟枪"
	zgo2.language[ "Quick Sell Cooldown" ] = "我现在还没空，晚点回来!"
	zgo2.language[ "NoCargoToSell" ] = "[ 没有货物可以出售 ]"
	zgo2.language[ "Quick Sell Failed" ] = "等你有东西给我带来的时候回来!"
	zgo2.language[ "RequestPickup_failed" ] = "我目前没有任何空闲的投放点，稍后再来!"
	zgo2.language[ "RequestPickup_failed02" ] = "我已经给你分配了一个投放点!"
	zgo2.language[ "RequestPickup_accepted" ] = "在标记的位置交付你的货物，以便我的马仔可以取走它!"
	zgo2.language[ "RequestPickup_completed" ] = "你的货物已成功移至 $Location"
	zgo2.language[ "Drop" ] = "投放"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "需要更多的杂草!"
	zgo2.language[ "Plant Selection" ] = "植物选择"
	zgo2.language[ "Plant Editor" ] = "植物编辑器"
	zgo2.language[ "MoneyPer" ] = "每 $Unit 的钱:"
	zgo2.language[ "Grow Stats" ] = "成长状态"
	zgo2.language[ "Water" ] = "水"
	zgo2.language[ "RequiereLightcolor" ] = "需要灯光颜色"
	zgo2.language[ "Lightcolor" ] = "灯光颜色"
	zgo2.language[ "Weed Stats" ] = "种子状态"
	zgo2.language[ "THC" ] = "四氢大麻酚"
	zgo2.language[ "Gradient" ] = "梯度"
	zgo2.language[ "Dots" ] = "圆点"
	zgo2.language[ "ZickZack" ] = "曲折"
	zgo2.language[ "Sphere" ] = "球面"
	zgo2.language[ "Polygon" ] = "多边形"
	zgo2.language[ "Pyramid" ] = "锥体"
	zgo2.language[ "Star" ] = "星星"
	zgo2.language[ "Stripes" ] = "彩条"
	zgo2.language[ "Weave" ] = "编织"
	zgo2.language[ "Pot Selection" ] = "锅的选择"
	zgo2.language[ "Pot Editor" ] = "锅的编辑器"
	zgo2.language[ "Grow Boost" ] = "生长提升"
	zgo2.language[ "Hose Connection" ] = "软管连接"
	zgo2.language[ "Harvest Ready" ] = "已经可以收割了"
	zgo2.language[ "Missing Light!" ] = "缺少光线!"
	zgo2.language[ "Wrong Color!" ] = "错误的颜色!"
	zgo2.language[ "Overheat!" ] = "过热!"
	zgo2.language[ "Is cramped!" ] = "过于拥挤!"
	zgo2.language[ "Missing Water!" ] = "缺水!"
	zgo2.language[ "ConnectionLimitReached" ] = "达到连接限制!"
	zgo2.language[ "Plant" ] = "栽种"
	zgo2.language[ "PotMissingRack" ] = "锅需要先放在架子上或帐篷里!"
	zgo2.language[ "Seeds" ] = "种子"
	zgo2.language[ "Soil" ] = "土壤"
	zgo2.language[ "Jar Crate" ] = "罐子箱"
	zgo2.language[ "Drying Line" ] = "干燥线"
	zgo2.language[ "Weed Clipper" ] = "杂草剪刀"
	zgo2.language[ "Weed Clipper - Motor" ] = "杂草剪刀-电机"
	zgo2.language[ "Weed Packer" ] = "杂草包装"
	zgo2.language[ "Palette" ] = "运输板"
	zgo2.language[ "Jar" ] = "罐"
	zgo2.language[ "Transport Crate" ] = "运输箱"
	zgo2.language[ "Log Book" ] = "日志簿"
	zgo2.language[ "Water Pump" ] = "水泵"
	zgo2.language[ "Battery" ] = "电池"
	zgo2.language[ "Fuel" ] = "燃料"
	zgo2.language[ "Sodium Bulb" ] = "钠灯泡"
	zgo2.language[ "No free socket found!" ] = "没有空闲插座!"
	zgo2.language[ "Place" ] = "地方"
	zgo2.language[ "Generator - Small" ] = "发电机-小"
	zgo2.language[ "Generator - Large" ] = "发电机-大"
	zgo2.language[ "Sodium - Small" ] = "钠 - 小"
	zgo2.language[ "Sodium - Medium" ] = "钠-中"
	zgo2.language[ "Sodium - Big" ] = "钠-大"
	zgo2.language[ "LED - Small" ] = "LED灯 - 小"
	zgo2.language[ "LED - Medium" ] = "LED灯 - 中"
	zgo2.language[ "LED - Big" ] = "LED灯 - 大"
	zgo2.language[ "Tent - Sodium" ] = "帐篷 - 钠"
	zgo2.language[ "Tent - LED" ] = "帐篷 - LED灯"
	zgo2.language[ "Rack" ] = "支架"
	zgo2.language[ "Tent - Small" ] = "帐篷 - 小"
	zgo2.language[ "Tent - Big" ] = "帐篷 - 大"
	zgo2.language[ "Watertank - Small" ] = "水箱-小"
	zgo2.language[ "Watertank - Big" ] = "水箱-大"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "杂草枝需要先干燥!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."

	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])

