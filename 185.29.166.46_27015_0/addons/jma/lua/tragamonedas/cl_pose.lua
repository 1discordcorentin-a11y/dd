-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/cl_pose.lua
local C = TRAGA.C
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

	brazos.eje, brazos.torso = ply:LookupBone(HUESO .. "Spine1"), {}

	for id = 0, ply:GetBoneCount() - 1 do
		local de = id
		while (de >= 0 and de != brazos.eje) do de = ply:GetBoneParent(de) end
		if (brazos.eje and de == brazos.eje) then table.insert(brazos.torso, id) end

		de = id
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

local function Inclina(ply, partes, mesa, pos)
	local eje = partes.eje and ply:GetBoneMatrix(partes.eje)
	local r, codo, mano = ply:GetBoneMatrix(partes.R[1].id), ply:GetBoneMatrix(partes.R[2].id), ply:GetBoneMatrix(partes.R[3].id)
	if (!eje or !r or !codo or !mano) then return end

	local base, hombro = eje:GetTranslation(), r:GetTranslation()
	local largo = hombro:Distance(codo:GetTranslation()) + codo:GetTranslation():Distance(mano:GetTranslation()) - 1
	local giro

	for grados = 0, 32, .5 do
		giro = Angle()
		giro:RotateAroundAxis(mesa:GetForward(), -grados)
		local brazo = hombro - base
		brazo:Rotate(giro)
		if ((base + brazo):DistToSqr(pos) <= largo * largo) then break end
	end

	local mueve = Matrix()
	mueve:Translate(base)
	mueve:Rotate(giro)
	mueve:Translate(-base)

	for _, id in ipairs(partes.torso) do
		local hueso = ply:GetBoneMatrix(id)
		if (hueso) then ply:SetBoneMatrix(id, mueve * hueso) end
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

local function Huesos(ent)
	local mesa = TRAGA.Mesa(ent)
	local v = mesa and C.vistas[mesa:EntIndex()]
	local partes = ent.tragaDe == ent:GetModel() and ent.tragaPartes
	if (!v or !partes) then return end

	local bocha = C.Bocha(v)
	Inclina(ent, partes, mesa, mesa:LocalToWorld(bocha + Vector(-.6, -3.6, -.6)))

	local pecho, frente = Pecho(ent)
	if (!pecho) then return end

	local lado = frente:Right()

	for letra, x in pairs({R = {bocha + Vector(-.6, -3.6, -.6), bocha + Vector(0, 4, -1.5)}, L = {Vector(-9, -16.6, 33.4), Vector(-6.5, -4, 32)}}) do
		local pos, hacia = mesa:LocalToWorld(x[1]), mesa:LocalToWorld(x[2])
		Brazo(ent, partes[letra], pecho, 1, pos, (hacia - pos):GetNormalized():AngleEx(lado))
	end
end

function C.Posar(ent)
	if (ent.tragaDe != ent:GetModel()) then
		ent.tragaPartes = Partes(ent)
		ent.tragaDe = ent.tragaPartes != nil and ent:GetModel() or nil
	end

	if (!ent.tragaPose and ent.tragaPartes) then ent.tragaPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

timer.Create("traga_pose", .1, 0, function()
	if (!next(C.vistas)) then return end

	for _, ply in ipairs(player.GetAll()) do
		if (ply:GetNWBool("traga_sentado") and ply:Alive() and !ply:IsDormant()) then
			C.Posar(ply)
		elseif (ply.tragaPose) then
			ply:RemoveCallback("BuildBonePositions", ply.tragaPose)
			ply.tragaPose = nil
		end
	end
end)

