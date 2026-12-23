-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe8_client.lua









if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end

local VRAI = K.passe8Vrai or {}
K.passe8Vrai = VRAI














local SIMPLES = CreateClientConVar("kaven_arc9_autres_simples", "1", true, false,
	"Mode performance : effets des tirs des autres joueurs simplifies (lumiere du tir, flammes hors du champ). 0 pour tout garder.")
K.arc9AutresSimples = SIMPLES:GetBool()
cvars.AddChangeCallback("kaven_arc9_autres_simples", function(_, _, v) K.arc9AutresSimples = tonumber(v) ~= 0 end, "kvn_passe8_client")

local function simplifier()
	return K.perfActif == true and K.arc9AutresSimples ~= false
end



local function autreHorsChamp(wpn)
	local owner = IsValid(wpn) and wpn:GetOwner()
	if not (IsValid(owner) and owner ~= LocalPlayer()) then return false, false end


	if owner.InVehicle and owner:InVehicle() then return true, false end
	local marque = K.client.arc9_armes_autres and K.client.arc9_armes_autres.ok
	return true, marque and RealTime() - (wpn.kvnVu or -10) > 0.3 or false
end

local sansLumiere = function() return nil end

K.p8Compteurs = K.p8Compteurs or { flammes = 0, horsChamp = 0, fumees = 0 }
local C = K.p8Compteurs






local function chercher(nom)
	local XC = KAVEN and KAVEN.CorrectifsAddons
	local cleX = "effet." .. nom
	local env = K.p8Env or {}
	K.p8Env = env
	for _, t in ipairs(effects.GetList() or {}) do
		local f = istable(t) and t.Init
		if isfunction(f) then
			if env[nom] and f == env[nom].fn then return t, env[nom].dessous, env[nom].original end
			if XC and XC.Enveloppes and f == XC.Enveloppes[cleX] then return t, f, XC.Origines[cleX] end
			if string.EndsWith(debug.getinfo(f, "S").short_src or "", "effects/" .. nom .. ".lua") then return t, f, f end
		end
	end
end

local function pasPrete(arme)
	return IsValid(arme) and not isfunction(arme.GetProcessedValue)
end

local function flammes()
	local faits = {}

	local m, dessous, original = chercher("arc9_muzzleeffect")
	if m and empreinte(original, "effects/arc9_muzzleeffect.lua", 6, 94) then
		local vrai = dessous
		local fn = function(self, data)
			local arme = data:GetEntity()


			if pasPrete(arme) then self:Remove() return end
			if not simplifier() then return vrai(self, data) end
			local autre, horsChamp = autreHorsChamp(arme)
			if not autre then return vrai(self, data) end
			if horsChamp then
				C.horsChamp = C.horsChamp + 1
				self:Remove()
				return
			end
			C.flammes = C.flammes + 1

			local DL = DynamicLight
			DynamicLight = sansLumiere
			local ok, err = pcall(vrai, self, data)
			DynamicLight = DL
			if not ok then error(err, 0) end
		end
		K.p8Env.arc9_muzzleeffect = { fn = fn, dessous = dessous, original = original }
		m.Init = fn
		faits[#faits + 1] = "flamme des autres sans lumiere, rien hors du champ"
	end

	local a, dessousA, originalA = chercher("arc9_aftershoteffect")
	if a and empreinte(originalA, "effects/arc9_aftershoteffect.lua", 1, 60) then
		local vrai = dessousA
		local fn = function(self, data)
			local arme = data:GetEntity()
			if pasPrete(arme) then self:Remove() return end
			if simplifier() then
				local autre, horsChamp = autreHorsChamp(arme)
				if autre and horsChamp then
					C.fumees = C.fumees + 1
					self:Remove()
					return
				end
			end
			return vrai(self, data)
		end
		K.p8Env.arc9_aftershoteffect = { fn = fn, dessous = dessousA, original = originalA }
		a.Init = fn
		faits[#faits + 1] = "fumee des autres hors du champ sautee"
	end
	note("p8_arc9_autres", #faits > 0, #faits > 0 and (table.concat(faits, ", ") .. " (mode performance)") or "effets ARC9 differents de la version lue")
end



local ORDRE = {
	{ "p8_arc9_autres", flammes },
}

local function appliquer()
	for _, c in ipairs(ORDRE) do
		local ok, err = pcall(c[2])
		if not ok then note(c[1], false, "erreur : " .. tostring(err)) end
	end
end
K.Passe8 = appliquer

hook.Add("InitPostEntity", "kvn_passe8_client", function()

	timer.Simple(0.2, appliquer)
end)
if IsValid(LocalPlayer()) then appliquer() end

