-- oink.industries
-- lua source: addons/jma/lua/last_card/cl_pose.lua
local L = LASTCARD
local C = L.C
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

local DURA = {juega = .7, roba = .8, grita = 1.5}

local function Metas(v, a, tiene, propio)
	local g = !propio and v.gesto[a] or nil
	local k = g and (CurTime() - g.t) / DURA[g.tipo]
	if (k and (k < 0 or k > 1)) then g = nil end

	local onda = g and math.sin(k * math.pi) ^ .7
	local der, izq = L.Lugar(a, 34.5, 7, 33.4), L.Lugar(a, 34.5, -7, 33.4)
	local mira = L.Lugar(a, 14, -3.5, 29)

	if (tiene) then izq, mira = L.Lugar(a, 38.6, -3.6, 35.6), L.Lugar(a, 33, -1, 41) end

	if (g and g.tipo == "juega") then
		der = LerpVector(onda, der, L.Lugar(a, 25, 2, 36))
	elseif (g and g.tipo == "roba") then
		der = LerpVector(onda, der, L.Lugar(a, 25, 0, 34.5))
	elseif (g) then
		der = LerpVector(onda, der, L.Lugar(a, 40, 9, 58))
	end

	return der, izq, L.Lugar(a, 14, 3.5, 29), mira
end

local function De(ent)
	if (ent.lastcard) then return ent.lastcard[1], ent.lastcard[2] end
	return LASTCARD.Mesa(ent)
end

local function Huesos(ent)
	local mesa, a = De(ent)
	local v = IsValid(mesa) and C.vistas[mesa:EntIndex()]
	local partes = ent.lastcardDe == ent:GetModel() and ent.lastcardPartes
	if (!v or !partes) then return end

	local pecho, frente = Pecho(ent)
	if (!pecho) then return end

	local propio = a == v.yo and C.Abierta(mesa)
	local tiene = (v.n[a] or 0) > 0 and v.e.fase != "sala" and !v.gane and !propio
	local der, izq, mira1, mira2 = Metas(v, a, tiene, propio)
	local lado = frente:Right()

	for letra, x in pairs({R = {der, mira1, 1}, L = {izq, mira2, 1}}) do
		local pos, hacia = mesa:LocalToWorld(x[1]), mesa:LocalToWorld(x[2])
		Brazo(ent, partes[letra], pecho, 1, pos, (hacia - pos):GetNormalized():AngleEx(lado * x[3]))
	end
end

function C.Posar(ent, v)
	if (ent.lastcardDe != ent:GetModel()) then
		ent.lastcardPartes = Partes(ent)
		ent.lastcardDe = ent.lastcardPartes != nil and ent:GetModel() or nil
	end

	if (!ent.lastcardPose and ent.lastcardPartes) then ent.lastcardPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

timer.Create("lastcard_pose", .1, 0, function()
	if (!next(C.vistas)) then return end

	for _, ply in ipairs(player.GetAll()) do
		if (ply:GetNWBool("lastcard_sentado") and ply:Alive() and !ply:IsDormant()) then
			C.Posar(ply)
		elseif (ply.lastcardPose) then
			ply:RemoveCallback("BuildBonePositions", ply.lastcardPose)
			ply.lastcardPose = nil
		end
	end
end)

