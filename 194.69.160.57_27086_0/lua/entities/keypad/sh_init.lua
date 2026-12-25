-- oink.industries
-- lua source: lua/entities/keypad/sh_init.lua
ENT.Base = WireLib and "base_wire_entity" or "base_gmodentity"
ENT.Type = "anim"

ENT.Model = Model("models/props_lab/keypad.mdl")
ENT.Scale = 0.02
ENT.Value = ""

ENT.Status_None = 0
ENT.Status_Granted = 1
ENT.Status_Denied = 2

ENT.Command_Enter = 0
ENT.Command_Accept = 1
ENT.Command_Abort = 2

ENT.IsKeypad = true

AccessorFunc(ENT, "m_Password", "Password", FORCE_STRING)

function ENT:Initialize()
	self:SetModel(self.Model)

	if CLIENT then
		self.Mins = self:OBBMins()
		self.Maxs = self:OBBMaxs()

		self.Width2D, self.Height2D = (self.Maxs.y - self.Mins.y) / self.Scale , (self.Maxs.z - self.Mins.z) / self.Scale
	end

	if SERVER then
		self:PhysicsInit(SOLID_VPHYSICS)

		local phys = self:GetPhysicsObject()

		if IsValid(phys) then
			phys:Wake()
		end

		if WireLib then
			self.Outputs = Wire_CreateOutputs(self, {"Access Granted", "Access Denied"})
		end

		self:SetValue("")
		self:SetPassword("1337")

		if not self.KeypadData then
			self:SetData({
				Password = 1337,

				RepeatsGranted = 0,
				RepeatsDenied = 0,

				LengthGranted = 0,
				LengthDenied = 0,

				DelayGranted = 0,
				DelayDenied = 0,

				InitDelayGranted = 0,
				InitDelayDenied = 0,

				KeyGranted = 0,
				KeyDenied = 0,

				OutputOn = 0,
				OutputOff = 0,

				Secure = false,
				Owner = NULL
			})
		end

		self:Reset()
	end
end

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "Text" )

	self:NetworkVar( "Int", 0, "Status" )

	self:NetworkVar( "Bool", 0, "Secure" )
end

scripted_ents.Alias("keypad_wire", "keypad")

if SERVER then
	local function MakeKeypad(ply, data)
		if IsValid(ply) and not ply:CheckLimit("keypads") then return false end

		local keypad = ents.Create(data.Class)
		if not IsValid(keypad) then return false end

		duplicator.DoGeneric(keypad, data)
		keypad:Spawn()

		duplicator.DoGenericPhysics(keypad, ply, data)
		keypad:SetPlayer(ply)

		if IsValid(ply) then
			ply:AddCount("keypads", keypad)
			ply:AddCleanup("keypads", keypad)
		end

		return keypad
	end

	duplicator.RegisterEntityClass("keypad", MakeKeypad, "Data")
	duplicator.RegisterEntityClass("keypad_wire", MakeKeypad, "Data")
end

