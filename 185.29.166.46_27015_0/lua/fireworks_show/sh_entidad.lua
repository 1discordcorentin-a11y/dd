-- oink.industries
-- lua source: lua/fireworks_show/sh_entidad.lua
local F = FUEGOS

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Author = "TEM4S"
ENT.Category = "Fireworks"
ENT.Spawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Estado")
	self:NetworkVar("Int", 1, "Fx")
	self:NetworkVar("Int", 2, "Tinte")
	self:NetworkVar("Int", 3, "Quedan")
	self:NetworkVar("Int", 4, "Programa")
	self:NetworkVar("Int", 5, "Espera")
	self:NetworkVar("Float", 0, "Desde")
	self:NetworkVar("Float", 1, "Cero")
	self:NetworkVar("Bool", 0, "Cerca")
	self:NetworkVar("Entity", 0, "De")
end

local CARGA = {bottle = 3, rocket = 1, mortar = 1, cake = 25, candle = 8, ultimate = 1}

if (SERVER) then
	function ENT:SpawnFunction(ply, tr, clase)
		if (!tr.Hit) then return end

		local ent = ents.Create(clase)
		ent:SetPos(tr.HitPos + tr.HitNormal * .5)
		ent:SetAngles(Angle(0, (ply:GetPos() - tr.HitPos):Angle().y, 0))
		ent:Spawn()
		ent:Activate()
		ent:SetDe(ply)

		return ent
	end

	function ENT:Initialize()
		self:SetModel(self.pieza.ruta)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetUseType(SIMPLE_USE)

		local fis = self:GetPhysicsObject()
		if (IsValid(fis)) then fis:Wake() end

		self:SetPrograma(2)
		self:SetEspera(2)
		self:SetCerca(true)
		self:SetFx(self.pieza.id == "cake" and 0 or self.pieza.fx and 2 or 0)
		self:Nueva()
	end

	function ENT:Nueva()
		self:SetEstado(F.APAGADA)
		self:SetDesde(0)
		self:SetCero(0)
		self:SetQuedan(CARGA[self.pieza.id] or 1)
		self.cola, self.fin, self.usos = nil, nil, 0
	end

	function ENT:OnDuplicated()
		self:Nueva()
	end

	function ENT:PostEntityPaste(ply)
		self:Nueva()
		if (IsValid(ply)) then self:SetDe(ply) end
	end

	function ENT:Use(ply)
		if (!IsValid(ply) or !ply:IsPlayer()) then return end

		local id = self.pieza.id
		if (id == "sparklers") then
			if (ply:HasWeapon("fireworks_sparkler")) then ply:SelectWeapon("fireworks_sparkler") return end
			ply:Give("fireworks_sparkler")
			ply:SelectWeapon("fireworks_sparkler")
			self.usos = self.usos + 1
			if (!F.Reusable() and self.usos >= F.Config.SparklerUses) then self:Remove() end
			return
		end

		if (id == "show" or ply:KeyDown(IN_SPEED) and (ix or !self.pieza.sincolor)) then
			if (F.Manda(ply, self) and (id == "show" or self:GetEstado() == F.APAGADA)) then F.Abre(ply, self) end
			return
		end

		if (F.Config.AnyoneCanLight or F.Manda(ply, self)) then self:Prender(ply) end
	end

	function ENT:Prender()
		if (self:GetEstado() != F.APAGADA or !self.pieza.espera) then return end
		self:SetEstado(F.MECHA)
		self:SetDesde(CurTime())
		self:NextThink(CurTime())
	end

	function ENT:OnTakeDamage(d)
		self:TakePhysicsDamage(d)
		if (d:IsDamageType(DMG_BURN) or d:IsExplosionDamage()) then self:Prender() end
	end

	function ENT:Arranca()
		self:SetEstado(F.ARDE)
		self:SetDesde(CurTime())
		self.cola, self.fin = {}, CurTime() + self.pieza.dura
		local hace = F.ARRANCA[self.pieza.id]
		if (hace) then hace(self, function(t, que) self.cola[#self.cola + 1] = {CurTime() + t, que} end) end
	end

	function ENT:Cuenta(espera)
		self:Para()
		self:SetEstado(F.MECHA)
		self:SetCero(CurTime() + espera)
		self.cola = {}
		for _, x in ipairs(F.Programa(self)) do self.cola[#self.cola + 1] = {self:GetCero() + math.max(x[1], 0), x[2]} end
		self.fin = self:GetCero() + F.PROGRAMAS[self:GetPrograma()][2]

		if (!self:GetCerca()) then return end
		local n = 0
		for _, ent in ipairs(ents.FindInSphere(self:GetPos(), F.CERCA)) do
			if (ent.pieza and ent.pieza.espera and ent:GetDe() == self:GetDe()) then
				local t = self:GetCero() + n * 2.2
				self.cola[#self.cola + 1] = {t, function() if (IsValid(ent)) then ent:Prender() end end}
				n = n + 1
			end
		end
	end

	function ENT:Para()
		self.cola, self.fin = nil, nil
		self:SetCero(0)
		self:SetEstado(F.APAGADA)
	end

	function ENT:Think()
		local e, ahora = self:GetEstado(), CurTime()
		self:NextThink(ahora + (e == F.APAGADA and .25 or .03))

		if (self.pieza.id == "show") then
			if (e == F.MECHA and ahora >= self:GetCero()) then self:SetEstado(F.ARDE) end
		elseif (e == F.MECHA and ahora >= self:GetDesde() + self.pieza.espera) then
			self:Arranca()
		end

		local cola = self.cola
		if (cola) then
			for i = #cola, 1, -1 do
				if (ahora >= cola[i][1]) then
					local que = cola[i][2]
					table.remove(cola, i)
					que()
				end
			end
		end

		if (self.fin and ahora > self.fin) then
			if (self.pieza.fija) then
				self:Para()
			elseif (e == F.ARDE) then
				self:SetEstado(F.GASTADA)
				self.fin = ahora + (F.Reusable() and 2.5 or 10)
			elseif (F.Reusable()) then
				self:Nueva()
			else
				self:Remove()
			end
		end

		return true
	end
end

for _, d in ipairs(F.PIEZAS) do
	local e = table.Copy(ENT)
	e.PrintName, e.pieza = d.nombre, d
	if (CLIENT) then F.C.Vestir(e) end
	scripted_ents.Register(e, d.clase)
end

