-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/external/cl_ins2_sightanims.lua
TFA.INS2 = TFA.INS2 or {}

-- SUNSET PERF 22/12/2026 : l'accessoire et ses deux animations (repos, visee) sont gardes tant que les stats de l'arme n'ont pas
-- change ; avant, 5 stats et 2 recherches d'animation par image, plus un calcul complet de la visee (wep:IronSights()). Une arme sans viseur anime ne coute plus qu'une comparaison.
local GetTable = FindMetaTable("Entity").GetTable

local function Reglages(wep, wep2, s, t)
	s.gen, s.fin, s.element = wep2.SunsetStatsL, t + 0.5, nil

	local nom = wep2.GetStatL(wep, "INS2_SightVElement")
	if not nom then return end

	local chemin = "ViewModelElements." .. nom
	if not wep2.GetStatL(wep, chemin) then return end

	local repos, visee = wep2.GetStatL(wep, chemin .. ".ins2_sightanim_idle"), wep2.GetStatL(wep, chemin .. ".ins2_sightanim_iron")
	local elements = wep2.GetStatRawL(wep, "ViewModelElements")

	if repos and visee and elements then
		s.element, s.repos, s.visee = elements[nom], repos, visee
	end
end

local function AnimateSight(wep)
	local wep2 = GetTable(wep)
	local s, t = wep2.SunsetViseurAnime, RealTime()

	if not s then
		s = {}
		wep2.SunsetViseurAnime = s
	end

	if s.gen ~= wep2.SunsetStatsL or t >= s.fin then
		Reglages(wep, wep2, s, t)
	end

	local element = s.element
	if not element then return end

	local ent = element.curmodel
	if not IsValid(ent) then return end

	if s.ent ~= ent or s.nomRepos ~= s.repos or s.nomVisee ~= s.visee then
		s.ent, s.nomRepos, s.nomVisee = ent, s.repos, s.visee
		s.seqRepos, s.seqVisee = ent:LookupSequence(s.repos), ent:LookupSequence(s.visee)
	end

	if s.seqRepos == -1 or s.seqVisee == -1 then return end

	-- la premiere valeur de wep:IronSights() : le bouton de visee tenu, meme pendant une course ou un rearmement
	local visee = wep2.GetIronSightsRaw(wep)

	if TFA.Enum.ReloadStatus[wep2.GetStatus(wep)] and wep2.GetStatL(wep, "IronSightsReloadLock") then
		visee = wep2.GetIronSightsOldFinal(wep)
	end

	local seq = visee and s.seqVisee or s.seqRepos

	if ent:GetSequence() ~= seq then
		ent:ResetSequence(seq)
	end

	ent:FrameAdvance()
end

TFA.INS2.AnimateSight = AnimateSight

hook.Add("PostDrawViewModel", "TFA_INS2_AnimateSights", function(vm, ply, wep)
	if not IsValid(wep) or not GetTable(wep).IsTFAWeapon then return end

	AnimateSight(wep)
end)

--[[
	To use these animations on your sight, you need to add "ins2_sightanim_idle" and "ins2_sightanim_iron" sequence names to your VElement and add its name to the "INS2_SightVElement" value in WeaponTable.
	
	Example WeaponTable:
	ATTACHMENT.WeaponTable = {
		["ViewModelElements"] = {
			["sight_eotech"] = {
				["active"] = true,
				["ins2_sightanim_idle"] = "idle", -- sight idle animation (unscoped)
				["ins2_sightanim_iron"] = "zoom", -- sight zoom animation - starts playing right when player aims down sights
			},
		},
		["INS2_SightVElement"] = "sight_eotech", -- the name of the VElement
	}
]]
