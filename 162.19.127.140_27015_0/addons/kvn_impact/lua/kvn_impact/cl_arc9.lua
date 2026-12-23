-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_arc9.lua







local I = KvnImpact
local R = I.R


function I.ArmeAFeuArc9(arme)
	if not IsValid(arme) or not arme.ARC9 then return false end
	local c = arme:GetClass()
	return not (string.find(c, "knife", 1, true) or string.find(c, "nade", 1, true) or arme.PrimaryBash or arme.Throwable)
end








local imageVue, enMain = -1, false
local function armeEnMain()
	local f = FrameNumber()
	if f == imageVue then return enMain end
	imageVue = f
	local ply = LocalPlayer()
	enMain = IsValid(ply) and ply:Alive() and not ply:InVehicle() and I.ArmeAFeuArc9(ply:GetActiveWeapon()) and true or false
	return enMain
end

local SIMPLE_TP = {
	CalcView = "SimpleTP.Camera.View",
	ShouldDrawLocalPlayer = "SimpleTP.ShouldDraw",
	HUDShouldDraw = "SimpleTP.HUDShouldDraw",
	HUDPaint = "SimpleTP.HUDPaint",
}
I.EnveloppesTP = I.EnveloppesTP or {}
local function envelopperTroisiemePersonne()
	local t = hook.GetTable()
	for evenement, nom in pairs(SIMPLE_TP) do
		local f = t[evenement] and t[evenement][nom]
		if f and f ~= I.EnveloppesTP[evenement] then
			local origine = f
			local e = function(...)
				if armeEnMain() then return end
				return origine(...)
			end
			I.EnveloppesTP[evenement] = e
			hook.Add(evenement, nom, e)
		end
	end
	if ARC9 and ARC9.ShouldThirdPerson and not ARC9.kvnTP then
		local origine = ARC9.ShouldThirdPerson
		ARC9.ShouldThirdPerson = function(...)
			if armeEnMain() then return false end
			return origine(...)
		end
		ARC9.kvnTP = true
	end
end







local cvReticule = GetConVar("arc9_cross_enable")
hook.Add("HUDPaint", "kvn_impact_reticule_arc9", function()
	if R.actif and R.reticule and I.ReticuleActif then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or ply:ShouldDrawLocalPlayer() then return end
	if vgui.CursorVisible() or gui.IsGameUIVisible() then return end
	local arme = ply:GetActiveWeapon()
	if not I.ArmeAFeuArc9(arme) or not isfunction(arme.DoDrawCrosshair) then return end
	if arme.GetCustomize and arme:GetCustomize() then return end
	if cvReticule and not cvReticule:GetBool() then return end
	if hook.Run("HUDShouldDraw", "CHudCrosshair") ~= false then return end
	local ok, err = pcall(arme.DoDrawCrosshair, arme, ScrW() / 2, ScrH() / 2)
	if not ok and not I.ErreurReticuleArc9 then
		I.ErreurReticuleArc9 = true
		ErrorNoHalt("[kvn_impact] reticule d'ARC9 : " .. tostring(err) .. "\n")
	end
end)



local DISCRET = { version = 1, taille = 0.8, branches = 0.75, opacite = 200 }
local function reticuleDiscret()
	if cookie.GetNumber("kvn_gf_reticule", 0) >= DISCRET.version then return end
	local reglages = { arc9_cross_size_mult = DISCRET.taille, arc9_cross_size_prong = DISCRET.branches, arc9_cross_a = DISCRET.opacite }
	for nom, v in pairs(reglages) do
		if GetConVar(nom) then RunConsoleCommand(nom, tostring(v)) end
	end
	cookie.Set("kvn_gf_reticule", tostring(DISCRET.version))
end




local function francais()
	local cv = GetConVar("arc9_language")
	if not cv or not ARC9 or not ARC9.LoadLanguages then return end
	if cv:GetString() ~= "fr" then
		RunConsoleCommand("arc9_language", "fr")

		timer.Simple(0.5, function()
			ARC9:LoadLanguages()
			if ARC9.Regen then ARC9.Regen() end
		end)
	end
end






local VENDEUR = { "arc9_go_ak47", "arc9_go_awp", "arc9_go_deagle", "arc9_go_elite_single", "arc9_go_famas",
	"arc9_go_glock", "arc9_go_m4a1", "arc9_go_mac10", "arc9_go_mp7", "arc9_go_mp9", "arc9_go_nova", "arc9_go_sawedoff",
	"arc9_go_scout", "arc9_go_usp", "arc9_go_xm1014" }
local SONS = { "ShootSound", "ShootSoundSilenced", "LayerSound", "DistantShootSound", "DistantShootSoundSilenced",
	"ShootSoundIndoor", "DistantShootSoundIndoor", "DryFireSound", "EnterSightsSound", "ExitSightsSound", "FiremodeSound" }

local function precacheSon(s)
	if isstring(s) then
		local props = sound.GetProperties(s)
		if props then
			local f = props.sound
			if istable(f) then for _, x in ipairs(f) do util.PrecacheSound(x) end elseif isstring(f) then util.PrecacheSound(f) end
		else
			util.PrecacheSound(s)
		end
	elseif istable(s) then
		for _, x in ipairs(s) do precacheSon(x) end
	end
end

local function precharger()
	for i, classe in ipairs(VENDEUR) do
		timer.Simple(i * 0.4, function()
			local t = weapons.Get(classe)
			if not t then return end
			for _, m in ipairs({ t.ViewModel, t.WorldModel }) do
				if isstring(m) and m ~= "" then util.PrecacheModel(m) end
			end
			for _, champ in ipairs(SONS) do precacheSon(t[champ]) end
		end)
	end
end



hook.Add("InitPostEntity", "kvn_impact_arc9", function()
	timer.Simple(2, envelopperTroisiemePersonne)
	timer.Simple(10, envelopperTroisiemePersonne)
	timer.Simple(3, francais)
	timer.Simple(4, reticuleDiscret)
	timer.Simple(20, precharger)
end)

