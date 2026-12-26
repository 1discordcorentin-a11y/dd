-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/sh_patch.lua
-- LBDH Canons : installation de la surcharge sur gred_emp_base (pack Gredwitch intact).
--
-- Modèle : limule_ww2_artillery_computer/lua/artillery_computer/client/cl_keys.lua:56-125.
--  * la classe stockée reçoit des TRAMPOLINES stables (C.T) qui appellent la fonction LBDH
--    courante : un rechargement à chaud de cl_tir.lua / sv_recharge.lua prend effet sans
--    repatcher, et l'identité du trampoline sert de garde contre le double enveloppement ;
--  * l'original est gardé SUR la classe (LBDH_Orig*), une seule fois ;
--  * PreRegisterSENT pour le démarrage à froid (les entités s'enregistrent après les autorun),
--    GetStored pour le chargement à chaud, puis les instances déjà posées, qui portent leur
--    propre copie des méthodes (scripted_ents.Get) ;
--  * aucune fonction branchée sur un hook ne renvoie de valeur (renvoyer false dans
--    PreRegisterSENT annulerait l'enregistrement de gred_emp_base).

local C = LBDH_CANONS
local BASE = "gred_emp_base"

C.T = C.T or {}
local T = C.T

-- Trampoline : la fonction LBDH courante, ou à défaut l'ORIGINAL Gredwitch. Si cl_tir.lua ou
-- sv_recharge.lua n'a pas pu se charger (erreur, fichier absent), la pièce tire et recharge
-- comme avant au lieu de lever une erreur à chaque coup.
local function trampoline(nomLBDH, champOrig)
	return function(self, ...)
		local f = LBDH_CANONS and LBDH_CANONS[nomLBDH]
		if f then return f(self, ...) end
		local o = self[champOrig]
		if o then return o(self, ...) end
	end
end

if CLIENT then
	T.OnShootCL = T.OnShootCL or trampoline("OnShootCL", "LBDH_OrigOnShoot")
	T.ReloadSoundsCL = T.ReloadSoundsCL or trampoline("ReloadSoundsCL", "LBDH_OrigReloadSoundsCL")
	T.ViewCL = T.ViewCL or trampoline("ViewCL", "LBDH_OrigView")   -- coup de recul dans la vue du servant
else
	T.ReloadSoundsSV = T.ReloadSoundsSV or trampoline("ReloadSoundsSV", "LBDH_OrigReloadSoundsSV")
	T.PreFireSV = T.PreFireSV or trampoline("PreFireSV", "LBDH_OrigPreFire")
	T.ShootAnglesSV = T.ShootAnglesSV or trampoline("ShootAnglesSV", "LBDH_OrigShootAngles")

	-- 27/10 (« les deux pièces sont pas liées ») : le bipied des mortiers Panpito fait partie du tube (forge) ; gred_emp lève le
	-- tube d'un mortier de la moitié du regard, ce qui décollait le bipied du sol. L'élévation visuelle reste celle du
	-- modèle (pose de repos Panpito), seule la traverse suit. Le tir n'en dépend pas : FireMortar vise le point regardé.
	function C.ShootAnglesSV(self, ...)
		local ang = self.LBDH_OrigShootAngles and self.LBDH_OrigShootAngles(self, ...)
		if ang and self.EmplacementType == "Mortar" then
			local p = C.Profil(self)
			if p and p.tube_fige then ang.p = 0 end
		end
		return ang
	end
end

-- Méthodes enveloppées, par realm : { nom de la méthode, champ de l'original, trampoline }
local function methodes()
	if CLIENT then
		return {
			{ "OnShoot", "LBDH_OrigOnShoot", T.OnShootCL },
			{ "ReloadSounds", "LBDH_OrigReloadSoundsCL", T.ReloadSoundsCL },
			{ "View", "LBDH_OrigView", T.ViewCL },
		}
	end
	return {
		{ "ReloadSounds", "LBDH_OrigReloadSoundsSV", T.ReloadSoundsSV },
		{ "PreFire", "LBDH_OrigPreFire", T.PreFireSV },
		{ "GetShootAngles", "LBDH_OrigShootAngles", T.ShootAnglesSV },
	}
end

local function patcherClasse(ENT)
	if not istable(ENT) then return end
	for _, m in ipairs(methodes()) do
		local nom, champ, tramp = m[1], m[2], m[3]
		local actuelle = ENT[nom]
		if actuelle ~= tramp and isfunction(actuelle) then
			ENT[champ] = actuelle
			ENT[nom] = tramp
		end
	end
	ENT.LBDH_Patch = C.VERSION
end

-- Vrai si la classe hérite la méthode de gred_emp_base sans la redéfinir (sinon on n'y touche pas).
local function herite(classe, nom)
	local garde = 0
	while classe and classe ~= BASE and garde < 8 do
		local st = scripted_ents.GetStored(classe)
		if not st or not istable(st.t) then return false end
		if rawget(st.t, nom) ~= nil then return false end
		classe = st.t.Base or st.Base
		garde = garde + 1
	end
	return classe == BASE
end

-- Pose les trampolines sur les pièces déjà créées, puis rejoue ReloadSounds.
function C.PatcherInstances(rechargerSons)
	local st = scripted_ents.GetStored(BASE)
	local base = st and st.t
	if not istable(base) then return end
	for _, e in ents.Iterator() do
		if IsValid(e) and e.IsEmplacement == true then
			local classe = e:GetClass()
			for _, m in ipairs(methodes()) do
				local nom, champ, tramp = m[1], m[2], m[3]
				if e[nom] ~= tramp and isfunction(base[champ]) and herite(classe, nom) then
					e[champ] = base[champ]
					e[nom] = tramp
				end
			end
			if rechargerSons ~= false and e.Initialized and isfunction(e.ReloadSounds) then
				local ok, err = pcall(e.ReloadSounds, e)
				if not ok then ErrorNoHalt("[lbdh_canons] ReloadSounds " .. tostring(classe) .. " : " .. tostring(err) .. "\n") end
			end
		end
	end
end

function C.Installer()
	local st = scripted_ents.GetStored(BASE)
	if st and istable(st.t) then
		patcherClasse(st.t)
		C.PatcherInstances(true)
	end
end

hook.Add("PreRegisterSENT", "lbdh_canons_fx", function(ENT, classe)
	if classe == BASE then patcherClasse(ENT) end
end)

-- Chargement à chaud (fichier rechargé, ou addon arrivé après gred_emp_base) : tout de suite.
C.Installer()

