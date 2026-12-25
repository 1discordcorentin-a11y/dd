-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/contraption_core.lua
TOOL.Category = "Construction"
TOOL.Name = "Contraption Health Core"

TOOL.ClientConVar["healthoverride"] = "0"
TOOL.ClientConVar["model"] = "models/Combine_Helicopter/helicopter_bomb01.mdl"
TOOL.ClientConVar["damagefx"] = "1"
TOOL.ClientConVar["destructionfx"] = "1"
TOOL.ClientConVar["friendlyfire"] = "1"

TOOL.Information = { { name = "left" } }

CreateConVar("sbox_maxcontraptioncores", "4", bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY))
cleanup.Register("contraptioncores")

if CLIENT then
	language.Add("tool.contraption_core.name", "Contraption Health Core")
	language.Add("tool.contraption_core.desc", "Allows you to make any contraption destructible. Health is calculated based on total weight of all attached props")
	language.Add("tool.contraption_core.left", "Attach or update a Contraption Core")
	language.Add("contraptioncores", "Contraption Cores")
end

local CORE_CLASS = "gmod_contraptioncore"

local function isValidModel(mdl)
	return isstring(mdl) and util.IsValidModel(string.lower(mdl))
end

local function placement(trace, ent)
	local ang = trace.HitNormal:Angle()
	ang.pitch = ang.pitch + 90
	return trace.HitPos - trace.HitNormal * ent:OBBMins().z, ang
end

function TOOL:LeftClick(trace)
	local hit = trace.Entity
	if IsValid(hit) and hit:IsPlayer() or hit:IsWorld() then return false end
	if SERVER and not util.IsValidPhysicsObject(hit, trace.PhysicsBone) then return false end
	if CLIENT then return true end

	local ply = self:GetOwner()
	
	local name = "scd_scan_" .. tostring(ply)
	if timer.Exists(name) then ply:ChatPrint("Please wait...") return false end
	
	local model = self:GetClientInfo("model")
	local damageFX = self:GetClientNumber("damagefx")
	local destructionFX = self:GetClientNumber("destructionfx")
	local healthOverride = self:GetClientNumber("healthoverride")
	local friendlyFire = self:GetClientBool("friendlyfire")

	if IsValid(hit) and hit:GetClass() == CORE_CLASS and hit:GetPlayer() == ply then
		hit:SetDamageFX(damageFX)
		hit:SetDestructionFX(destructionFX)
		hit:SetHealthOverride(healthOverride)
		hit:SetFriendlyFire(friendlyFire)
		hit:ScanConnected()
		return true
	end

	if IsValid(hit) and IsValid(hit._ContraptionCore) then
		ply:ChatPrint("This contraption already has a core.")
		return false
	end

	if not isValidModel(model) then return false end
	if not ply:CheckLimit("contraptioncores") then return false end

	local core = MakeContraptionCore(ply, nil, model, trace.HitPos, angle_zero, damageFX, destructionFX, healthOverride, friendlyFire)
	if not IsValid(core) then return false end

	local pos, ang = placement(trace, core)
	core:SetAngles(ang)
	core:SetPos(pos)

	undo.Create("Contraption Core")
		undo.AddEntity(core)
		if IsValid(hit) then
			local weld = constraint.Weld(core, hit, 0, trace.PhysicsBone, 0, true, true)
			if IsValid(weld) then
				ply:AddCleanup("contraptioncores", weld)
				undo.AddEntity(weld)
			end
		end
		undo.SetPlayer(ply)
	undo.Finish()

	core:ScanConnected(true)

	return true
end

if SERVER then
	function MakeContraptionCore(ply, data, model, pos, ang, damageFX, destructionFX, healthOverride, friendlyFire)
		if IsValid(ply) and not ply:CheckLimit("contraptioncores") then return false end
		if not isValidModel(model) then return false end

		local core = ents.Create(CORE_CLASS)
		if not IsValid(core) then return false end

		duplicator.DoGeneric(core, data)
		core:SetModel(model)
		core:SetAngles(ang)
		core:SetPos(pos)
		core:SetDamageFX(damageFX)
		core:SetDestructionFX(destructionFX)
		core:SetHealthOverride(healthOverride)
		core:SetFriendlyFire(friendlyFire)
		core:SetPlayer(ply)
		core:Spawn()

		local phys = core:GetPhysicsObject()
		if not IsValid(phys) then
			core:Remove()
			return false
		end
		phys:SetMass(1)

		DoPropSpawnedEffect(core)
		duplicator.DoGenericPhysics(core, ply, data)

		if IsValid(ply) then
			ply:AddCount("contraptioncores", core)
			ply:AddCleanup("contraptioncores", core)
		end

		return core
	end

	duplicator.RegisterEntityClass(CORE_CLASS, MakeContraptionCore, "Data", "Model", "Pos", "Ang", "DamageFX", "DestructionFX", "HealthOverride", "FriendlyFire")
end

function TOOL:UpdateGhost(ent, ply)
	if not IsValid(ent) then return end

	local trace = ply:GetEyeTrace()
	local hit = trace.Entity
	if not trace.Hit or (IsValid(hit) and (hit:IsPlayer() or hit:GetClass() == CORE_CLASS)) then
		ent:SetNoDraw(true)
		return
	end

	local pos, ang = placement(trace, ent)
	ent:SetPos(pos)
	ent:SetAngles(ang)
	ent:SetNoDraw(false)
end

function TOOL:Think()
	local mdl = self:GetClientInfo("model")
	if mdl ~= self.CheckedModel then
		self.CheckedModel = mdl
		self.ModelOK = isValidModel(mdl)
	end
	if not self.ModelOK then
		self:ReleaseGhostEntity()
		return
	end
	if not IsValid(self.GhostEntity) or self.GhostEntity:GetModel() ~= mdl then
		self:MakeGhostEntity(mdl, vector_origin, angle_zero)
	end
	self:UpdateGhost(self.GhostEntity, self:GetOwner())
end

local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)
	CPanel:Help("#tool.contraption_core.desc")
	CPanel:ToolPresets("simple_contraption_damage", ConVarsDefault)

	local damageFX = CPanel:ComboBox("Damage Effect", "contraption_core_damagefx")
	damageFX:SetSortItems(false)
	damageFX:AddChoice("None", 0)
	damageFX:AddChoice("Explosion", 1)
	damageFX:AddChoice("Sparks", 2)
	damageFX:AddChoice("Alien Blood", 3)
	CPanel:ControlHelp("The effect that will play when contraption's health reaches certain thresholds")

	local destructionFX = CPanel:ComboBox("Destruction Effect", "contraption_core_destructionfx")
	destructionFX:SetSortItems(false)
	destructionFX:AddChoice("None", 0)
	destructionFX:AddChoice("Explosions", 1)
	destructionFX:AddChoice("Huge Explosion", 2)
	destructionFX:AddChoice("Alien Guts", 3)
	CPanel:ControlHelp("The effect that will play when contraption is about to get destroyed")

	local models = {}
	for mdl in pairs(list.Get("ContraptionCoreModels")) do models[mdl] = {} end
	CPanel:PropSelect("Model", "contraption_core_model", models, 5)

	local ff = CPanel:CheckBox("Friendly Fire", "contraption_core_friendlyfire")
	local ffText = CPanel:ControlHelp("If set to 1, you will be able to damage your own contraptions\nThis can be forced server-side")
	if GetConVar("scd_force_friendly_fire"):GetBool() then
		ff:SetEnabled(false)
		ffText:SetEnabled(false)
	end

	local healthOverride = CPanel:NumSlider("Health override", "contraption_core_healthoverride", 0, GetConVar("scd_max_health"):GetFloat(), 0)
	local healthOverrideText = CPanel:ControlHelp("If set to any value other than 0, the contraption will use this as health instead of using total weight of attached entities\nThis can be disabled server-side")
	if not GetConVar("scd_allow_health_override"):GetBool() then
		healthOverride:SetEnabled(false)
		healthOverrideText:SetEnabled(false)
	end
end

for _, mdl in ipairs({
	"models/combine_helicopter/helicopter_bomb01.mdl",
	"models/maxofs2d/hover_basic.mdl",
	"models/maxofs2d/hover_classic.mdl",
	"models/maxofs2d/hover_rings.mdl",
	"models/xqm/hydcontrolbox.mdl",
	"models/props_junk/trafficcone001a.mdl",
	"models/props_c17/furnitureboiler001a.mdl",
	"models/props_c17/oildrum001.mdl",
	"models/props_combine/breenglobe.mdl",
	"models/hunter/misc/sphere075x075.mdl",
	"models/hunter/misc/sphere1x1.mdl",
	"models/hunter/misc/sphere175x175.mdl",
	"models/props_interiors/vendingmachinesoda01a.mdl",
	"models/props_combine/combinethumper002.mdl",
	"models/xqm/podremake.mdl",
}) do
	list.Set("ContraptionCoreModels", mdl, true)
end

local function explosion(pos)
	local ef = EffectData()
	ef:SetOrigin(pos)
	ef:SetMagnitude(5)
	util.Effect("Explosion", ef)
end

local function blood(pos, flags, scale)
	local ef = EffectData()
	ef:SetOrigin(pos)
	ef:SetFlags(flags)
	ef:SetColor(1)
	ef:SetScale(scale)
	util.Effect("bloodspray", ef)
end

list.Set("ContraptionCoreDamageFX", 0, function() end)
list.Set("ContraptionCoreDamageFX", 1, function(self)
	self:EmitSound("BaseExplosionEffect.Sound")
	explosion(self:GetPos())
end)
list.Set("ContraptionCoreDamageFX", 2, function(self)
	self:EmitSound("ReallyLoudSpark")
	local ef = EffectData()
	ef:SetOrigin(self:GetPos())
	ef:SetMagnitude(15)
	ef:SetRadius(256)
	ef:SetScale(5)
	util.Effect("ElectricSpark", ef)
end)
list.Set("ContraptionCoreDamageFX", 3, function(self)
	self:EmitSound("NPC_Strider.Pain")
	blood(self:GetPos(), 3, 20)
end)

list.Set("ContraptionCoreDestructionFX", 0, function() end)
list.Set("ContraptionCoreDestructionFX", 1, function(self)
	for i = 0, 4 do
		timer.Simple(i, function()
			if not IsValid(self) then return end
			self:EmitSound("BaseExplosionEffect.Sound")
			explosion(self:GetPos() + VectorRand(-128, 128))
		end)
	end
end)

local HUGE_EXPLOSION = { "b", "c", "d", "f", "g", "h", "j", "k" }
list.Set("ContraptionCoreDestructionFX", 2, function(self)
	for ent in pairs(self.ConnectedEntities) do
		if IsValid(ent) then ent:SetMaterial("models/props_debris/plasterwall009d") end
	end
	self:EmitSound("explode_6")
	local pos, ang = self:GetPos(), self:GetAngles()
	for _, s in ipairs(HUGE_EXPLOSION) do
		ParticleEffect("explosion_huge_" .. s, pos, ang, self)
	end
end)
list.Set("ContraptionCoreDestructionFX", 3, function(self)
	self:EmitSound("NPC_Strider.Death")
	for i = 0, 4, 0.5 do
		timer.Simple(i, function()
			if IsValid(self) then blood(self:GetPos(), 5, 30) end
		end)
	end
end)

