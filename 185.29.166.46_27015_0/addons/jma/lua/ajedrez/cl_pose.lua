-- oink.industries
-- lua source: addons/jma/lua/ajedrez/cl_pose.lua
local M = AJEDREZ
local C = M.C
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

	local lomo = ply:LookupBone(HUESO .. "Spine1") or ply:LookupBone(HUESO .. "Spine2")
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

local function Agarra(a, pos, alto)
	local atras = M.Lugar(a, 1, 0, 0)
	return pos + atras * 3.6 + Vector(0, 0, alto * .7 + 3.1), pos + Vector(0, 0, alto * .62)
end

local function Tramos(v, n)
	local t = {}
	if (n.saca) then t[#t + 1] = {n.saca[1], n.saca[2], "saca", M.ALTOS[n.come % 8]} end
	t[#t + 1] = {n.va[1], n.va[2], "va", M.ALTOS[n.x % 8]}
	if (n.gira) then t[#t + 1] = {n.gira[1], n.gira[2], "gira", M.ALTOS[4]} end
	table.sort(t, function(p, q) return p[1] < q[1] end)
	return t
end

local function Mano(v, a, der, mira)
	local ply = LocalPlayer()
	local mesa, mio = M.Mesa(ply)
	if (mio == a and C.vistas[mesa:EntIndex()] == v) then
		local s, pos = C.Arrastra(v)
		if (s) then return Agarra(a, pos, M.ALTOS[v.pos.b[s] % 8]) end
	end

	local n = v.anda
	if (n and n.quien != a) then n = nil end
	if (!n) then
		local u = v.ultima and v.ultima[a]
		local k = u and (CurTime() - u[1]) / .34
		if (!k or k > 1) then return der, mira end
		k = C.Suave(k)
		return LerpVector(k, u[2], der) + Vector(0, 0, math.sin(k * math.pi) * 1.5), LerpVector(k, u[3], mira)
	end

	local ahora = CurTime() - n.t
	local pos, hacia, t0 = der, mira, 0

	for _, t in ipairs(Tramos(v, n)) do
		if (ahora < t[1]) then
			local p, q = Agarra(a, C.Lleva(v, n, t[3], t[1]), t[4])
			local k = C.Suave((ahora - t0) / math.max(t[1] - t0, .01))
			pos, hacia = LerpVector(k, pos, p) + Vector(0, 0, math.sin(k * math.pi) * 2.2), LerpVector(k, hacia, q)
			break
		end

		pos, hacia = Agarra(a, C.Lleva(v, n, t[3], math.min(ahora, t[2])), t[4])
		t0 = t[2]
		if (ahora < t[2]) then break end
	end

	v.ultima = v.ultima or {}
	v.ultima[a] = {CurTime(), pos, hacia}
	return pos, hacia
end

local function Metas(v, a)
	local der, izq = M.Lugar(a, 17.4, 7.5, 32.2), M.Lugar(a, 17.4, -7.5, 32.2)
	local mira1, mira2 = M.Lugar(a, 4, 5, 28.5), M.Lugar(a, 4, -5, 28.5)

	der, mira1 = Mano(v, a, der, mira1)

	local va = (CurTime() - v.aprieta[a]) / .42
	if (va > 0 and va < 1) then
		local k, boton = math.sin(va * math.pi) ^ .8, M.BOTON[a] - Vector(1.9, 0, 0)
		local pos = boton + M.Lugar(a, 4, 0, 2.2 + math.abs(va - .45) * 4)
		if (a == 1) then
			izq, mira2 = LerpVector(k, izq, pos), LerpVector(k, mira2, boton)
		else
			der, mira1 = LerpVector(k, der, pos), LerpVector(k, mira1, boton)
		end
	end

	return der, izq, mira1, mira2
end

local function Inclina(ent, partes, pecho, frente, lejos)
	local grados = math.Clamp((lejos - 19) * 3.1, 0, 60)
	local m = partes.lomo and ent:GetBoneMatrix(partes.lomo)
	if (!m or grados < .5) then return end

	local eje = vector_up:Cross(frente)
	local ang = Angle()
	ang:RotateAroundAxis(eje, grados)

	local p = m:GetTranslation()
	local mueve = Matrix()
	mueve:Translate(p)
	mueve:Rotate(ang)
	mueve:Translate(-p)

	for _, id in ipairs(partes.torso) do
		local hueso = ent:GetBoneMatrix(id)
		if (hueso) then ent:SetBoneMatrix(id, mueve * hueso) end
	end
end

local function Esconde(ent, partes)
	for _, id in ipairs(partes.cabeza) do
		local hueso = ent:GetBoneMatrix(id)
		if (hueso) then
			hueso:Scale(Vector(.01, .01, .01))
			ent:SetBoneMatrix(id, hueso)
		end
	end
end

local function De(ent)
	if (ent.ajedrez) then return ent.ajedrez[1], ent.ajedrez[2] end
	return AJEDREZ.Mesa(ent)
end

local function Huesos(ent)
	local mesa, a = De(ent)
	local v = IsValid(mesa) and C.vistas[mesa:EntIndex()]
	local partes = ent.ajedrezDe == ent:GetModel() and ent.ajedrezPartes
	if (!v or !partes) then return end

	local pecho, frente = Pecho(ent)
	if (!pecho) then return end

	local der, izq, mira1, mira2 = Metas(v, a)
	local hombros = {}
	for i, letra in ipairs({"R", "L"}) do hombros[i] = ent:GetBoneMatrix(partes[letra][1].id):GetTranslation() end
	local propio = ent == LocalPlayer() and IsValid(C.panel) and pecho:Distance(C.camara.pos) < 34
	local va, vb = mesa:LocalToWorld(der) - hombros[1], mesa:LocalToWorld(izq) - hombros[2]
	local lejos = math.max(va:Length(), vb:Length())
	local hacia = va:Length() > vb:Length() and va or vb
	hacia.z = 0

	Inclina(ent, partes, pecho, (frente:Forward() + hacia:GetNormalized() * 4):GetNormalized(), propio and math.min(lejos, 25) or lejos)
	if (propio) then Esconde(ent, partes) end
	pecho = Pecho(ent)

	local lado = frente:Right()

	for letra, x in pairs({R = {der, mira1, 1}, L = {izq, mira2, 1}}) do
		local pos, hacia = mesa:LocalToWorld(x[1]), mesa:LocalToWorld(x[2])
		Brazo(ent, partes[letra], pecho, 1, pos, (hacia - pos):GetNormalized():AngleEx(lado * x[3]))
	end
end

function C.Posar(ent, v)
	if (ent.ajedrezDe != ent:GetModel()) then
		ent.ajedrezPartes = Partes(ent)
		ent.ajedrezDe = ent.ajedrezPartes != nil and ent:GetModel() or nil
	end

	if (!ent.ajedrezPose and ent.ajedrezPartes) then ent.ajedrezPose = ent:AddCallback("BuildBonePositions", Huesos) end
end

timer.Create("ajedrez_pose", .1, 0, function()
	if (!next(C.vistas)) then return end

	for _, ply in ipairs(player.GetAll()) do
		if (ply:GetNWBool("ajedrez_sentado") and ply:Alive() and !ply:IsDormant()) then
			C.Posar(ply)
		elseif (ply.ajedrezPose) then
			ply:RemoveCallback("BuildBonePositions", ply.ajedrezPose)
			ply.ajedrezPose = nil
		end
	end
end)

