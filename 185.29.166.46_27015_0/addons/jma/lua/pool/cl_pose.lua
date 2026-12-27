-- oink.industries
-- lua source: addons/jma/lua/pool/cl_pose.lua
local M = POOLBAR
local F, C = M.F, M.C
local HUESO = "ValveBiped.Bip01_"

local function Partes(ply)
	local brazos, parte = {}, {}

	for _, letra in ipairs({"R", "L"}) do
		brazos[letra] = {}
		for i, nombre in ipairs({"UpperArm", "Forearm", "Hand"}) do
			local id = ply:LookupBone(HUESO .. letra .. "_" .. nombre)
			if (!id) then return false end
			brazos[letra][i] = {id = id, arrastra = {}}
			parte[id] = brazos[letra][i]
		end
	end

	if (ply:GetBoneParent(brazos.R[3].id) < 0) then return end

	for id = 0, ply:GetBoneCount() - 1 do
		local de = id
		while (de and de >= 0 and !parte[de]) do de = ply:GetBoneParent(de) end
		if (parte[de]) then table.insert(parte[de].arrastra, id) end
	end

	local lomo = ply:LookupBone(HUESO .. "Spine") or ply:LookupBone(HUESO .. "Spine1")
	local cabeza = ply:LookupBone(HUESO .. "Neck1") or ply:LookupBone(HUESO .. "Head1")
	brazos.lomo, brazos.torso, brazos.cabeza = lomo, {}, {}

	for id = 0, ply:GetBoneCount() - 1 do
		local de = id
		while (de and de >= 0) do
			if (de == lomo) then table.insert(brazos.torso, id) end
			if (de == cabeza) then table.insert(brazos.cabeza, id) end
			de = ply:GetBoneParent(de)
		end
	end

	return brazos
end

local function Marco(x, z, pos)
	local m = Matrix()
	m:SetTranslation(pos)
	m:SetAngles(x:AngleEx(z))
	return m
end

local function Brazo(ply, partes, pecho, k, pos, ang)
	local m = {}
	for i = 1, 3 do
		m[i] = ply:GetBoneMatrix(partes[i].id)
		if (!m[i]) then return end
	end

	local hombro, codo, mano = m[1]:GetTranslation(), m[2]:GetTranslation(), m[3]:GetTranslation()
	local a0 = m[3]:GetAngles()

	pos = LerpVector(k, mano, pos)
	ang = LerpVector(k, a0:Forward(), ang:Forward()):AngleEx(LerpVector(k, a0:Up(), ang:Up()))

	local a, b = hombro:Distance(codo), codo:Distance(mano)
	local dir = pos - hombro
	local d = math.Clamp(dir:Length(), math.abs(a - b) + .5, a + b - .3)
	dir:Normalize()
	pos = hombro + dir * d

	local afuera = (hombro - pecho):GetNormalized()
	local cae = LerpVector(k, (codo - (hombro + mano) * .5):GetNormalized(), Vector(afuera.x * .45, afuera.y * .45, -1))
	cae = (cae - dir * cae:Dot(dir)):GetNormalized()

	local x = (a * a - b * b + d * d) / (2 * d)
	codo = hombro + dir * x + cae * math.sqrt(math.max(a * a - x * x, 0))

	local brazo, ante = (codo - hombro):GetNormalized(), (pos - codo):GetNormalized()
	local bisagra = ante:Cross(brazo):GetNormalized()

	local up = ang:Up()
	up = (up - ante * up:Dot(ante)):GetNormalized()
	local giro = math.deg(math.atan2(bisagra:Cross(up):Dot(ante), bisagra:Dot(up)))
	local torcida = ante:AngleEx(bisagra)
	torcida:RotateAroundAxis(ante, giro * .5)

	local nuevas = {Marco(brazo, bisagra, hombro), Marco(ante, torcida:Up(), codo), Marco(ang:Forward(), ang:Up(), pos)}

	for i = 1, 3 do
		local vieja = Matrix()
		vieja:SetTranslation(m[i]:GetTranslation())
		vieja:SetAngles(m[i]:GetAngles())
		local mueve = nuevas[i] * vieja:GetInverseTR()

		for _, id in ipairs(partes[i].arrastra) do
			local hueso = ply:GetBoneMatrix(id)
			if (hueso) then ply:SetBoneMatrix(id, mueve * hueso) end
		end
	end
end

local function Pecho(ply)
	local r, l = ply:LookupBone(HUESO .. "R_UpperArm"), ply:LookupBone(HUESO .. "L_UpperArm")
	r, l = r and ply:GetBoneMatrix(r), l and ply:GetBoneMatrix(l)
	if (!r or !l) then return end

	r, l = r:GetTranslation(), l:GetTranslation()
	local lado = r - l
	lado.z = 0

	return (r + l) * .5, vector_up:Cross(lado:GetNormalized()):AngleEx(vector_up)
end

local BOTS = {"Group01/male_07", "mossman"}
local pedido, elegido

local function ModeloBot(a)
	local pide = M.BOT:GetString()
	if (pide != pedido) then
		local ruta = player_manager.AllValidModels()[pide] or pide
		pedido, elegido = pide, ruta:EndsWith(".mdl") and file.Exists(ruta, "GAME") and ruta or nil
	end

	return elegido or "models/player/" .. BOTS[a] .. ".mdl"
end

local ESPERAS = {Vector(-26, -53, 0), Vector(26, -53, 0), Vector(-26, 53, 0), Vector(26, 53, 0), Vector(74, 0, 0), Vector(-74, 0, 0)}

local function Inclina(ent, huesos, eje, grados, centro)
	if (math.abs(grados) < .5) then return end

	local ang = Angle()
	ang:RotateAroundAxis(eje, grados)

	local mueve = Matrix()
	mueve:Translate(centro)
	mueve:Rotate(ang)
	mueve:Translate(-centro)

	for _, id in ipairs(huesos) do
		local hueso = ent:GetBoneMatrix(id)
		if (hueso) then ent:SetBoneMatrix(id, mueve * hueso) end
	end
end

local function Tirando(v, a)
	if (v.e.fase != "juega") then return false end
	if (v.sim) then return v.tiro.a == a and CurTime() < v.tiro.t0 + .55 end
	return v.e.turno == a and v.mira != nil
end

function C.Palo(v, a)
	local ent = v.actores[a]
	if (!v.e.s[a] or !IsValid(ent) or !ent.pos) then return end

	local panel = C.panel
	local propio = IsValid(panel) and C.vistas[panel.mesa:EntIndex()] == v and panel.a == a and (panel.ojos or panel.alto)
	if (propio and (panel.pone or !Tirando(v, a))) then return end

	local r = math.rad(ent.yaw)
	local fx, fy = math.cos(r), math.sin(r)
	local pie = ent.pos + Vector(fx * 9 + fy * 11, fy * 9 - fx * 11, ent.anda and 5 or 0)
	local quieto = pie + Vector(0, 0, M.TACO)

	if (!Tirando(v, a) and ent.k < .02) then return quieto, vector_up, 15 end

	local tip, dir = C.Apuntado(v)
	if (!tip or ent.lejos and ent.k > 0) then
		if (!ent.palo) then return quieto, vector_up, 15 end
		tip, dir = ent.palo[1], ent.palo[2]
	elseif (Tirando(v, a)) then
		ent.palo = {tip, dir}
	end

	local k = propio and 1 or C.Suave(ent.k)
	local s = math.Clamp((tip - ent.pos):Dot(Vector(dir.x, dir.y, 0)) - 3, 30, M.TACO - 4)
	if (k > .99) then return tip, dir, s end
	return LerpVector(k, quieto, tip), LerpVector(k, vector_up, dir):GetNormalized(), Lerp(k, 15, s)
end

local function Huesos(ent)
	local mesa, a = ent.pool[1], ent.pool[2]
	local v = IsValid(mesa) and C.vistas[mesa:EntIndex()]
	local partes = ent.poolDe == ent:GetModel() and ent.poolPartes
	if (!v or !partes or !ent.pos) then return end

	local tip, dir, agarra = C.Palo(v, a)
	if (!tip) then return end

	local k = C.Suave(ent.k)
	local yaw = mesa:GetAngles().y + ent.yaw
	local frente, lado = Angle(0, yaw, 0):Forward(), Angle(0, yaw, 0):Right()
	local lomo = partes.lomo and ent:GetBoneMatrix(partes.lomo)

	if (k > .01 and lomo) then
		local eje = vector_up:Cross(frente)
		Inclina(ent, partes.torso, eje, 68 * k, lomo:GetTranslation())
		local cuello = partes.cabeza[1] and ent:GetBoneMatrix(partes.cabeza[1])
		if (cuello) then Inclina(ent, partes.cabeza, eje, -56 * k, cuello:GetTranslation()) end
	end

	local pecho = Pecho(ent)
	if (!pecho) then return end

	local d = mesa:LocalToWorldAngles(dir:Angle()):Forward()
	local mano = mesa:LocalToWorld(tip - dir * agarra)
	local abajo = LerpVector(k, frente, -vector_up):GetNormalized()
	local atras = LerpVector(k, -vector_up, d):GetNormalized()
	Brazo(ent, partes.R, pecho, 1, mano - abajo * 3.6 + lado * (1 - k) * 1.2, abajo:AngleEx(atras))

	if (k < .05) then return end

	local hombro = ent:GetBoneMatrix(partes.L[1].id):GetTranslation()
	local punta = mesa:LocalToWorld(tip)
	local lejos = (punta - hombro):Dot(d)
	local puente = 9
	local plano = Vector(d.x, d.y, 0):GetNormalized()

	for s = 9, 44 do
		puente = s
		if ((punta - d * (s + 4)):Distance(hombro) < 21) then break end
	end

	local pos = tip - dir * puente
	local piso = math.abs(pos.x) > F.L + 1.5 or math.abs(pos.y) > F.W + 1.5
	pos.z = math.max(math.min(pos.z - .7, M.ALTO + (piso and 3.4 or 2.2)), M.ALTO + (piso and 3.2 or 1.5))
	Brazo(ent, partes.L, pecho, k, mesa:LocalToWorld(pos) - plano * 4.6 + vector_up * .9 - lado * .6, (plano - vector_up * .12):GetNormalized():AngleEx(lado))
end

local function Posar(ent)
	if (ent.poolDe != ent:GetModel()) then
		ent.poolPartes = Partes(ent)
		ent.poolDe = ent.poolPartes != nil and ent:GetModel() or nil
	end
	if (!ent.poolPose and ent.poolPartes) then ent.poolPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

local function Actor(v, mesa, a, s)
	local ply = s.ent > 0 and Entity(s.ent)
	local modelo = s.maquina and ModeloBot(a) or IsValid(ply) and ply:GetModel()
	local ent = v.actores[a]

	if (IsValid(ent) and (!modelo or ent.modelo == modelo)) then return ent end
	if (!modelo) then return end
	SafeRemoveEntity(ent)

	ent = ClientsideModel(modelo, RENDERGROUP_OPAQUE)
	if (!IsValid(ent)) then return end

	ent.modelo = modelo
	ent:ResetSequence(math.max(ent:SelectWeightedSequence(ACT_IDLE), 0))
	ent.pool, ent.k, ent.pos, ent.yaw = {mesa, a}, 0, M.Espera(a), a == 1 and 90 or -90
	if (IsValid(ply)) then
		ent:SetSkin(ply:GetSkin())
		for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
		for i, m in ipairs(ply:GetMaterials()) do ent:SetSubMaterial(i - 1, ply:GetSubMaterial(i - 1)) end
		local color = ply:GetPlayerColor()
		ent.GetPlayerColor = function() return color end
	else
		ent.GetPlayerColor = function() return Vector(.35, .12, .1) end
	end
	ent:CreateShadow()
	v.actores[a] = ent
	return ent
end

local function Destino(v, a, ent)
	if (Tirando(v, a)) then
		local b = v.sim and M.Lee(v.tiro.antes)[0] or v.bolas[0]
		if (!b) then return ent.pos end
		local r = math.rad(v.ang or 0)
		return M.Pies(b[1], b[2], math.cos(r), math.sin(r)), v.ang
	end
	if (v.e.fase != "juega") then return M.Espera(a) end
	if (v.sim and v.tiro.a == a) then return ent.pos end

	local otro = v.actores[3 - a]
	if (!IsValid(otro) or !otro.pos) then return ent.espera or M.Espera(a) end
	local meta = otro.meta or otro.pos

	local panel = C.panel
	local ojo = IsValid(panel) and panel.base and panel.modo == "ancho" and Angle(0, panel.base, 0):Forward() * -84

	if (!ent.espera or ent.espera:Distance(meta) < 46 or ojo and ent.espera:Distance(ojo) < 48) then
		local mejor, nota
		for _, p in ipairs(ESPERAS) do
			local n = math.min(p:Distance(meta), 85) - p:Distance(ent.pos) * .25 - (ojo and math.max(70 - p:Distance(ojo), 0) * 2 or 0)
			if (!nota or n > nota) then mejor, nota = p, n end
		end
		ent.espera = mejor
	end
	return ent.espera
end

local function Anda(v, a, ent, dt, pega)
	local meta, mira = Destino(v, a, ent)
	ent.meta = meta
	if (Tirando(v, a)) then ent.espera = nil end

	local falta = ent.pos:Distance(meta)
	if (pega) then
		ent.pos, ent.yaw, ent.k, ent.anda, ent.lejos = meta, mira or ent.yaw, 1, false, false
		return
	end

	local t0, fuera0 = M.Borde(ent.pos.x, ent.pos.y)
	local t1, fuera1 = M.Borde(meta.x, meta.y)
	local vuelta = (t1 - t0 + M.VUELTA / 2) % M.VUELTA - M.VUELTA / 2
	local largo = math.max(math.abs(vuelta), falta)
	local paso = (largo > 130 and 150 or 92) * dt

	ent.lejos = falta > 12
	ent.anda = falta > (ent.anda and 1 or 4) and !(ent.lejos and ent.k > .15)
	if (ent.anda) then
		local va
		if (math.abs(vuelta) < 14 or falta < 16) then
			va = meta
		else
			va = M.EnBorde(t0 + math.Clamp(vuelta, -12, 12), math.max(Lerp(.2, fuera0, fuera1), 9))
		end
		local dir = va - ent.pos
		local d = dir:Length()
		if (d > .01) then
			ent.pos = ent.pos + dir / d * math.min(paso, d)
			if (falta > 6) then ent.yaw = math.ApproachAngle(ent.yaw, dir:Angle().y, dt * 420) end
		end
	end
	if (!ent.anda and !ent.lejos or falta <= 6) then ent.yaw = math.ApproachAngle(ent.yaw, mira or (-ent.pos):Angle().y, dt * 260) end

	ent.k = math.Approach(ent.k, Tirando(v, a) and falta < 5 and 1 or 0, dt * 2.4)
end

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	local lejos = EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS or mesa:IsDormant()
	local ya = CurTime()
	local dt = math.Clamp(ya - (v.antes or ya), 0, .1)
	v.antes = ya
	local panel = C.panel

	for a = 1, 2 do
		local s = v.e.s[a]
		if (lejos or !s or s.ido) then
			SafeRemoveEntity(v.actores[a])
			v.actores[a] = nil
		else
			local ent = Actor(v, mesa, a, s)
			if (IsValid(ent)) then
				local propio = IsValid(panel) and panel.mesa == mesa and panel.a == a and (panel.ojos or panel.alto)
				Anda(v, a, ent, dt, propio and Tirando(v, a))

				ent:SetPos(mesa:LocalToWorld(ent.pos))
				ent:SetAngles(Angle(0, mesa:GetAngles().y + ent.yaw, 0))

				local sec = ent:LookupSequence(ent.anda and "walk_all" or "idle_all_01")
				if (sec > 0 and ent:GetSequence() != sec) then ent:ResetSequence(sec) end
				ent:SetPoseParameter("move_x", ent.anda and 1 or 0)
				ent:SetPoseParameter("move_y", 0)
				ent:FrameAdvance(dt)
				ent:SetEyeTarget(mesa:LocalToWorld(Vector(0, 0, M.ALTO)))
				ent:SetNoDraw(propio and true or false)
				Posar(ent)
			end
		end
	end

	if (!lejos) then C.Alumbra(mesa, v) end
end

hook.Add("PrePlayerDraw", "pool_bar", function(ply)
	if (ply:GetNWBool("pool_sentado") and M.Mesa(ply)) then
		ply:DrawShadow(false)
		ply.poolSombra = true
		return true
	elseif (ply.poolSombra) then
		ply:DrawShadow(true)
		ply.poolSombra = nil
	end
end)

