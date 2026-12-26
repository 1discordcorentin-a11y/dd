-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/sh_antichars.lua
-- LBDH Canons : les canons antichars ne font que du tir direct (sa demande du 05/11).
--
--  * plus d'artillerie : pas de jumelles (IsPairable), pas de point désigné (CustomEyeTrace, refusé par
--    limule_ww2_artillery_computer/server/sv_artillery_security.lua), pas de calculateur (CFG.Exclude) ;
--  * plus de « garde-fou » de tir rapproché : gred_emp_base/init.lua FireCannon l'ignore si LBDH_Antichar ;
--  * obus réalistes : banc du serveur de test (05/11), obus tirés à 300 m :
--      - la traînée du moteur dépend de la masse physique de l'obus. Gredwitch (base_shell PostLaunch) ne l'annule
--        (coefficient ≈ 0) que si l'inertie dépasse la vitesse initiale : la PaK 43 gardait 996 m/s à 300 m, mais
--        l'APCBC de la PaK 40 (6,8 kg) y arrivait à 342 m/s au lieu de 790 (46 mm percés au lieu de 150) et son
--        APCR à 248 m/s (24 mm). Les obus des antichars volent donc sans traînée, comme le voulait Gredwitch
--        (vrais obus : 3 à 5 % de vitesse perdue à 300 m, négligeable aux distances du serveur) ;
--      - la PaK 36 et le 37 mm M3 n'avaient QUE de l'explosif : ajout des obus perforants d'époque
--        (3,7 cm Pzgr. et Pzgr. 40 ; 37 mm M51 APCBC), la PaK 97/38 reçoit sa charge creuse (Gr. 38/97 Hl/C).
-- Le reste (perforation, dégâts, rechargement) suit la formule Gredwitch par calibre, inchangée.

local C = LBDH_CANONS

C.ANTICHARS = {
	gred_emp_panpito_pak36_37 = true,
	gred_emp_panpito_pakt_47 = true,
	gred_emp_panpito_pak38_50 = true,
	gred_emp_panpito_pak40_75 = true,
	gred_emp_panpito_pak9738_75 = true,
	gred_emp_panpito_pak43_88 = true,
	gred_emp_panpito_m3_37 = true,
	gred_emp_panpito_m1_57 = true,
	gred_emp_panpito_m5_m1_76 = true,
	gred_emp_panpito_m5_m6_76 = true,
	gred_emp_panpito_m1a1_90 = true,
}

-- Obus ajoutés (insérés avant le fumigène) et corrigés. Données d'époque, à vitesse initiale réelle.
local AJOUTS = {
	gred_emp_panpito_pak36_37 = {
		-- 3,7 cm Pzgr. (0,685 kg, 745 m/s) et Pzgr. 40 à noyau dur (0,368 kg, 1020 m/s)
		{ Caliber = 37, ShellType = "AP", MuzzleVelocity = 745, Mass = 0.685, TNTEquivalent = 0.0459, Normalization = 4, TracerColor = "white" },
		{ Caliber = 37, ShellType = "APCR", MuzzleVelocity = 1020, Mass = 0.368, Normalization = 1.5, CoreMass = 1.69, TracerColor = "white" },
	},
	gred_emp_panpito_m3_37 = {
		-- 37 mm M51 APCBC (0,87 kg, 884 m/s)
		{ Caliber = 37, ShellType = "APCBC", MuzzleVelocity = 884, Mass = 0.87, Normalization = 4, TracerColor = "white" },
	},
	gred_emp_panpito_pak9738_75 = {
		-- 7,5 cm Gr. 38/97 Hl/C, charge creuse (≈ 90 mm à toute distance)
		{ Caliber = 75, ShellType = "HEAT", MuzzleVelocity = 450, Mass = 4.4, LinearPenetration = 90, TNTEquivalent = 0.8721, TracerColor = "white" },
	},
}
-- Obus explosif du M3 recopié de la PaK 36 : vraies valeurs du 37 mm M63 (0,73 kg, 792 m/s).
local CORRECTIONS = {
	gred_emp_panpito_m3_37 = { HE = { MuzzleVelocity = 792, Mass = 0.73 } },
}

-- Obus d'antichar : sans traînée, quelle que soit sa masse (voir en tête).
local function PostLaunchAntichar(self, phys)
	if IsValid(phys) then
		phys:EnableDrag(false)
		phys:SetInertia(self.Inertia)
		phys:SetMaterial("metal")
	end
	self:SetBodygroup(0, 1)
end
C.PostLaunchAntichar = PostLaunchAntichar

local function rappel(obus)
	obus.LBDH_Antichar = true
	obus.PostLaunch = function(self, phys) return (C.PostLaunchAntichar or PostLaunchAntichar)(self, phys) end
end

local function pasDePairage() return false end

local function patcherMunitions(classe, munitions)
	if not istable(munitions) then return end
	for _, a in ipairs(AJOUTS[classe] or {}) do
		local deja = false
		for _, m in ipairs(munitions) do
			if m.ShellType == a.ShellType and m.Caliber == a.Caliber then deja = true break end
		end
		if not deja then
			local pos = #munitions + 1
			for i, m in ipairs(munitions) do
				if m.ShellType == "Smoke" then pos = i break end
			end
			table.insert(munitions, pos, table.Copy(a))
		end
	end
	for _, m in ipairs(munitions) do
		for champ, valeur in pairs((CORRECTIONS[classe] or {})[m.ShellType] or {}) do m[champ] = valeur end
		if m.ShellType ~= "Smoke" then m.CallBack = rappel end
	end
end

local function patcher(ENT, classe)
	if not istable(ENT) or not C.ANTICHARS[classe] then return end
	ENT.LBDH_Antichar = true
	ENT.IsPairable = pasDePairage
	patcherMunitions(classe, ENT.AmmunitionTypes)
end

hook.Add("PreRegisterSENT", "lbdh_canons_antichars", function(ENT, classe)
	patcher(ENT, classe)
end)

-- chargement à chaud : classes déjà enregistrées, puis pièces déjà posées (copie des champs de la classe)
for classe in pairs(C.ANTICHARS) do
	local st = scripted_ents.GetStored(classe)
	if st then patcher(st.t, classe) end
end
for _, e in ents.Iterator() do
	if IsValid(e) and C.ANTICHARS[e:GetClass()] then
		patcher(e:GetTable(), e:GetClass())
		e.CustomEyeTrace = nil
		e.CustomEyeTraceHitPos = nil
	end
end

