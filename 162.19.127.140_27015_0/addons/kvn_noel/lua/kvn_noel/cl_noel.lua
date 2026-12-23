-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_noel.lua










local N = KVN_NOEL


if N.Retirer and N.Pose then N.Retirer() end

N.Origine = N.Origine or {}
N.Pose = false
N.CielPose = nil
N.Mesure = N.Mesure or {}

local FACES = { "rt", "lf", "bk", "ft", "up", "dn" }
local NEIGE = { neige_sol = true, neige_toit = true, neige_herbe = true, neige_terre = true, bord = true }
local UN = Vector(1, 1, 1)
local ZERO = Vector(0, 0, 0)
local CIEL = GetConVar("sv_skyname")




local function origine(nom, m)
	local o = N.Origine[nom]
	if not o then
		o = { mat = m, v = {} }
		N.Origine[nom] = o
	end
	return o
end

local LIRE = {
	tex = function(m, k) return m:GetTexture(k) end,
	mat4 = function(m, k) return m:GetMatrix(k) end,
	vec = function(m, k) return m:GetVector(k) end,
	float = function(m, k) return m:GetFloat(k) end,
	int = function(m, k) return m:GetInt(k) end,
}
local ECRIRE = {
	tex = function(m, k, v) m:SetTexture(k, v) end,
	mat4 = function(m, k, v) m:SetMatrix(k, v) end,
	vec = function(m, k, v) m:SetVector(k, v) end,
	float = function(m, k, v) m:SetFloat(k, v) end,
	int = function(m, k, v) m:SetInt(k, v) end,
}

local function garder(o, m, k, typ)
	if o.v[k] ~= nil then return end
	local def = k == "$flags" or m:GetString(k) ~= nil
	local val = def and LIRE[typ](m, k) or nil
	if def and val == nil and typ == "tex" then val = m:GetString(k) end
	o.v[k] = { typ = typ, def = def and val ~= nil, val = val }
end

local function poser(o, m, k, typ, val)
	garder(o, m, k, typ)
	ECRIRE[typ](m, k, val)
end



local presentes = {}
local function presente(tex)
	if not tex then return false end
	local p = presentes[tex]
	if p == nil then
		p = file.Exists("materials/" .. tex .. ".vtf", "GAME")
		presentes[tex] = p
	end
	return p
end


local function echelle(es, et, f)
	local mx = Matrix()
	mx:Scale(Vector(es * f, et * f, 1))
	return mx
end



local function famille(nom, typ)
	if not NEIGE[typ] or not N.Neige then return nil end
	for motif, f in pairs(N.NeigeMatieres or {}) do
		if string.find(nom, motif, 1, true) and N.Neige[f] then return N.Neige[f] end
	end
	return N.Neige[typ]
end

function N.Poser()
	if N.Pose then return end
	local t0 = SysTime()
	local nb, manquantes = 0, 0
	local doubler = N.DoubleTrottoir and not Material(N.DoubleTrottoir):IsError()


	local types = {}
	for _, s in ipairs(N.Surfaces or {}) do
		local typ = s[3]
		if typ == "trottoir" then typ = doubler and "neige_sol" or "route" end
		local t = types[s[1]] or {}
		t[#t + 1] = typ
		types[s[1]] = t
	end

	for _, s in ipairs(N.Surfaces or {}) do
		local nom, couche, typ, tex, es, et, bump, wvt, teinte = s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9]
		if typ == "trottoir" then
			if doubler then typ, tex = "neige_sol", "kaven/noel/neige_sol" else typ = "route" end
		end
		local fam = famille(nom, typ)
		if fam then tex = fam.tex end
		local normale = fam and presente(fam.n) and fam.n or N.Normale
		local m = Material(nom)
		local contenu = presente(tex) and not (NEIGE[typ] and bump and not presente(normale))
		if couche == 2 and not m:IsError() and m:GetString("$basetexture2") == nil then



		elseif not m:IsError() and not contenu then
			manquantes = manquantes + 1
		elseif not m:IsError() then
			local o = origine(nom, m)
			local deux = couche == 2
			poser(o, m, deux and "$basetexture2" or "$basetexture", "tex", tex)
			if NEIGE[typ] then


				local f = 512 / (fam and fam.repet or 512)
				if es and et then
					local mx = echelle(es, et, f)
					poser(o, m, deux and "$basetexturetransform2" or "$basetexturetransform", "mat4", mx)
					if bump then poser(o, m, deux and "$bumptransform2" or "$bumptransform", "mat4", mx) end
				end



				if bump then poser(o, m, deux and "$bumpmap2" or "$bumpmap", "tex", normale) end

				if m:GetString("$color") then poser(o, m, "$color", "vec", UN) end


				local toutNeige = not wvt or #types[nom] >= 2
				for _, t in ipairs(types[nom]) do
					if not NEIGE[t] then toutNeige = false end
				end
				if toutNeige then
					if m:GetString("$envmap") then poser(o, m, "$envmaptint", "vec", ZERO) end

					if m:GetString("$detail") then poser(o, m, "$detailblendfactor", "float", 0) end
				end
			end
			if teinte then poser(o, m, "$color", "vec", UN) end
			nb = nb + 1
		end
	end


	for _, s in ipairs(N.Modeles or {}) do
		local m = Material(s[1])
		if not m:IsError() and not presente(s[2]) then
			manquantes = manquantes + 1
		elseif not m:IsError() then
			local o = origine(s[1], m)
			poser(o, m, "$basetexture", "tex", s[2])
			if s[3] then poser(o, m, "$color2", "vec", UN) end
			nb = nb + 1
		end
	end

	N.Pose = true
	N.PoserCiel()
	N.Mesure = { ms = (SysTime() - t0) * 1000, matieres = nb, manquantes = manquantes,
		trottoirs = doubler and "neige" or "mouillés" }
	MsgN(string.format("[KAVEN] Noël : neige posée sur %d matières en %.1f ms (%d sautées faute de contenu, trottoirs %s)",
		nb, N.Mesure.ms, manquantes, N.Mesure.trottoirs))
end




function N.CielVoulu()
	return N.Pose and CIEL:GetString() == N.CielCarte
end

function N.PoserCiel()
	if not N.CielVoulu() or N.CielPose then return end
	for _, f in ipairs(FACES) do
		if not presente(N.Ciel .. f) then return end
	end
	for _, f in ipairs(FACES) do
		local nom = "skybox/" .. N.CielCarte .. f
		local m = Material(nom)
		if not m:IsError() then poser(origine(nom, m), m, "$basetexture", "tex", N.Ciel .. f) end
	end
	N.CielPose = N.CielCarte
end

local function rendre(nom)
	local o = N.Origine[nom]
	if not o then return end
	local m = o.mat
	local indefini = false
	for k, s in pairs(o.v) do
		if s.def then
			ECRIRE[s.typ](m, k, s.val)
		elseif m.SetUndefined then
			m:SetUndefined(k)
			indefini = true
		elseif s.typ == "mat4" then
			m:SetMatrix(k, Matrix())
		end
	end


	if indefini then m:Recompute() end
	N.Origine[nom] = nil
end

function N.RetirerCiel()
	if not N.CielPose then return end
	for _, f in ipairs(FACES) do rendre("skybox/" .. N.CielPose .. f) end
	N.CielPose = nil
end


function N.Retirer()
	local t0 = SysTime()
	N.RetirerCiel()
	local n = 0
	for nom in pairs(N.Origine) do
		rendre(nom)
		n = n + 1
	end
	N.Origine = {}
	N.Pose = false
	MsgN(string.format("[KAVEN] Noël : ville rendue telle quelle (%d matières) en %.1f ms", n, (SysTime() - t0) * 1000))
end


local brume = false

local function verifier()
	local voulu = N.CV:GetBool() and N.CarteOk()
	if voulu and not N.Pose then
		N.Poser()
	elseif not voulu and N.Pose then
		N.Retirer()
	end

	if N.Pose then
		if N.CielPose and CIEL:GetString() ~= N.CielPose then N.RetirerCiel() end
		if not N.CielPose then N.PoserCiel() end
	end
	local purge = KvnPurge and KvnPurge.Actif and KvnPurge.Actif()
	brume = N.Pose and N.CielPose ~= nil and not purge
	N.Ambiance = brume
end

local function demarrer()
	verifier()
	timer.Create("kvn_noel", 2, 0, verifier)
end
hook.Add("InitPostEntity", "kvn_noel", demarrer)
if IsValid(LocalPlayer()) then demarrer() end




local B = N.Brouillard
local function brouillard(echelle)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(B.debut * echelle)
	render.FogEnd(B.fin * echelle)
	render.FogMaxDensity(B.densite)
	render.FogColor(B.r, B.g, B.b)
	return true
end
hook.Add("SetupWorldFog", "kvn_noel", function() if brume then return brouillard(1) end end)
hook.Add("SetupSkyboxFog", "kvn_noel", function(echelle) if brume then return brouillard(echelle) end end)



N.EtalonnageActif = N.EtalonnageActif ~= false
hook.Add("RenderScreenspaceEffects", "kvn_noel", function()
	if brume and N.EtalonnageActif and N.Etalonnage then DrawColorModify(N.Etalonnage) end
end)

