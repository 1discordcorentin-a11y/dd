-- oink.industries
-- lua source: addons/jma/lua/blackjack/cl_pose.lua
local C = BLACKJACK.C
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

local DURA = {tira = .7, junta = .9, destapa = .8, pide = .7, planta = .8}

local function Metas(v, a)
	local g = v.gesto[a]
	local k = g and (CurTime() - g.t) / DURA[g.tipo]
	if (k and (k < 0 or k > 1)) then g = nil end

	local onda = g and math.sin(k * math.pi) ^ .7

	if (a == 0) then
		local x = v.cx or 0
		local der, izq = Vector(x + 7.5, -18.5, 34.4), Vector(x - 7.5, -18.5, 34.4)
		local mira1, mira2 = Vector(x + 3, 0, 29), Vector(x - 3, 0, 29)

		if (v.saca) then
			local u = math.Clamp((CurTime() - v.saca.t) / v.saca.dura, 0, 1)
			local lejos = v.saca.p1 - BLACKJACK.ZAPATO
			lejos.z = 0
			local suelta = BLACKJACK.ZAPATO + lejos:GetNormalized() * math.min(lejos:Length(), 9) + Vector(0, 0, 1.6)
			izq = LerpVector(math.sin(math.min(u * 1.25, 1) * math.pi * .5), BLACKJACK.ZAPATO + Vector(1, 0, 1.6), suelta)
			mira2 = izq + Vector(1, 12, -3)
		elseif (v.junta and CurTime() - v.junta < .7) then
			local s = math.sin((CurTime() - v.junta) / .7 * math.pi)
			der = LerpVector(s, der, BLACKJACK.DESCARTE + Vector(-5, 0, 4))
			izq = LerpVector(s, izq, Vector(x - 4, -8, 33))
		elseif (g and g.tipo == "destapa") then
			der = LerpVector(onda, der, g.pos + Vector(1.5, -3, 2.2))
		elseif (g) then
			der, izq = LerpVector(onda, der, Vector(x + 4, -7, 33.6)), LerpVector(onda, izq, Vector(x - 5, -7, 33.6))
		end

		return der, izq, mira1, mira2
	end

	local der, izq = BLACKJACK.Lugar(a, 41.4, 7, 34.3), BLACKJACK.Lugar(a, 41.2, -7, 34.3)

	if (g and g.tipo == "tira") then
		der = LerpVector(onda, der, BLACKJACK.Lugar(a, 32.7, 4, 33.4))
	elseif (g and g.tipo == "pide") then
		der = LerpVector(onda, der, BLACKJACK.Lugar(a, 32.7, 5, 31.6 + math.abs(math.sin(k * math.pi * 3)) * 1.6))
	elseif (g) then
		der = LerpVector(onda, der, BLACKJACK.Lugar(a, 32.7, 5 + math.sin(k * math.pi * 4) * 3, 33.2))
	end

	return der, izq, BLACKJACK.Lugar(a, 22.2, 3.5, 29), BLACKJACK.Lugar(a, 22.2, -3.5, 29)
end

local function De(ent)
	if (ent.blackjack) then return ent.blackjack[1], ent.blackjack[2] end
	return BLACKJACK.Mesa(ent)
end

local function Huesos(ent)
	local mesa, a = De(ent)
	local v = IsValid(mesa) and C.vistas[mesa:EntIndex()]
	local partes = ent.blackjackDe == ent:GetModel() and ent.blackjackPartes
	if (!v or !partes) then return end

	local pecho, frente = Pecho(ent)
	if (!pecho) then return end

	local der, izq, mira1, mira2 = Metas(v, a)
	local lado = frente:Right()

	for letra, x in pairs({R = {der, mira1, 1}, L = {izq, mira2, 1}}) do
		local pos, hacia = mesa:LocalToWorld(x[1]), mesa:LocalToWorld(x[2])
		Brazo(ent, partes[letra], pecho, 1, pos, (hacia - pos):GetNormalized():AngleEx(lado * x[3]))
	end
end

function C.Posar(ent, v)
	if (ent.blackjackDe != ent:GetModel()) then
		ent.blackjackPartes = Partes(ent)
		ent.blackjackDe = ent.blackjackPartes != nil and ent:GetModel() or nil
	end

	if (!ent.blackjackPose and ent.blackjackPartes) then ent.blackjackPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

timer.Create("blackjack_pose", .1, 0, function()
	if (!next(C.vistas)) then return end

	for _, ply in ipairs(player.GetAll()) do
		if (ply:GetNWBool("blackjack_sentado") and ply:Alive() and !ply:IsDormant()) then
			C.Posar(ply)
		elseif (ply.blackjackPose) then
			ply:RemoveCallback("BuildBonePositions", ply.blackjackPose)
			ply.blackjackPose = nil
		end
	end
end)

