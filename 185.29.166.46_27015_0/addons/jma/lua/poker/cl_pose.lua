-- oink.industries
-- lua source: addons/jma/lua/poker/cl_pose.lua
local C = POKER.C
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

local DURA = {tira = .7, golpea = .6, muestra = .9, reparte = .26, junta = .8}

local function Metas(v, a)
	local g = v.gesto[a]
	local k = g and (CurTime() - g.t) / DURA[g.tipo]
	if (k and (k < 0 or k > 1)) then g = nil end

	local onda = g and math.sin(k * math.pi) ^ .7

	if (a == 0) then
		local der, izq = Vector(5, -27.5, 34), Vector(-12.5, -26, 34)

		if (g and g.tipo == "reparte") then
			local va = g.hacia - Vector(-8, -26, 30)
			der = LerpVector(onda, Vector(-9.5, -24.5, 33.6), Vector(-8, -26, 33.2) + va:GetNormalized() * math.min(va:Length(), 13))
		elseif (g and g.tipo == "junta") then
			local va = g.hacia - Vector(6, -28, 30)
			der = LerpVector(onda, der, Vector(6, -28, 33) + va:GetNormalized() * math.min(va:Length(), 13))
			izq = LerpVector(onda, izq, izq + Vector(5, 6, .4))
		end

		return der, izq, Vector(0, 0, 29), Vector(-7, -6, 29)
	end

	local der, izq = POKER.Lugar(a, 33.2, 7, 34.3), POKER.Lugar(a, 33, -7, 34.3)

	if (g and g.tipo == "tira") then
		der = LerpVector(onda, der, POKER.Lugar(a, 24.5, 4, 33.4))
	elseif (g and g.tipo == "golpea") then
		der = LerpVector(math.min(k * 5, (1 - k) * 4, 1), der, POKER.Lugar(a, 28, 5, 32 + 2.4 * math.abs(math.cos(k * math.pi * 2.6))))
	elseif (g and g.tipo == "muestra") then
		der, izq = LerpVector(onda, der, POKER.Lugar(a, 26.5, 1.6, 32.8)), LerpVector(onda, izq, POKER.Lugar(a, 26.5, -4, 32.8))
	end

	return der, izq, POKER.Lugar(a, 14, 3.5, 29), POKER.Lugar(a, 14, -3.5, 29)
end

local function De(ent)
	if (ent.poker) then return ent.poker[1], ent.poker[2] end
	return POKER.Mesa(ent)
end

local function Huesos(ent)
	local mesa, a = De(ent)
	local v = IsValid(mesa) and C.vistas[mesa:EntIndex()]
	local partes = ent.pokerDe == ent:GetModel() and ent.pokerPartes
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
	if (ent.pokerDe != ent:GetModel()) then
		ent.pokerPartes = Partes(ent)
		ent.pokerDe = ent.pokerPartes != nil and ent:GetModel() or nil
	end

	if (!ent.pokerPose and ent.pokerPartes) then ent.pokerPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

timer.Create("poker_pose", .1, 0, function()
	if (!next(C.vistas)) then return end

	for _, ply in ipairs(player.GetAll()) do
		if (ply:GetNWBool("poker_sentado") and ply:Alive() and !ply:IsDormant()) then
			C.Posar(ply)
		elseif (ply.pokerPose) then
			ply:RemoveCallback("BuildBonePositions", ply.pokerPose)
			ply.pokerPose = nil
		end
	end
end)

