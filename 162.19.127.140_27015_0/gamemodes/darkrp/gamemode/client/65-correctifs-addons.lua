-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/65-correctifs-addons.lua








KAVEN.CorrectifsAddons = KAVEN.CorrectifsAddons or { Origines = {}, Enveloppes = {} }
local X = KAVEN.CorrectifsAddons



X.Registre = X.Registre or setmetatable({}, { __mode = "k" })
function X.Dessous(f)
	local r = f ~= nil and X.Registre[f]
	return r and r.dessous or nil
end

local function envelopper(cle, tbl, champ, fabrique)
	if not istable(tbl) or not isfunction(tbl[champ]) then return false end
	local actuel = tbl[champ]

	if actuel == X.Enveloppes[cle] and not X.Registre[actuel] then actuel = X.Origines[cle] end
	for _ = 1, 16 do
		local r = X.Registre[actuel]
		if not (r and r.cle == cle) then break end
		actuel = r.dessous
	end
	local nouveau = fabrique(actuel)
	X.Registre[nouveau] = { cle = cle, dessous = actuel }
	X.Origines[cle], X.Enveloppes[cle] = actuel, nouveau
	tbl[champ] = nouveau
	return true
end




local function poserSurLesInstances(classe, cle, champ, cible)
	local f = X.Enveloppes[cle]
	if not f then return end
	for _, ent in ipairs(ents.FindByClass(classe)) do
		local t = cible and cible(ent) or ent
		if istable(t) and isfunction(t[champ]) then t[champ] = f end
	end
end










local DEFAUTS_SVMOD = {
	Lights = { DrawProjectedLights = true, DrawShadows = false, DisableBlinkersOnTurn = true },
	Damage = { DrawSmoke = true },
	Sounds = { Horn = 1, Siren = 1 },
}

local function completerSVMod()
	if not (istable(SVMOD) and istable(SVMOD.CFG)) then return false end
	for groupe, valeurs in pairs(DEFAUTS_SVMOD) do
		if not istable(SVMOD.CFG[groupe]) then SVMOD.CFG[groupe] = {} end
		local cfg = SVMOD.CFG[groupe]
		for cle, defaut in pairs(valeurs) do
			if type(cfg[cle]) ~= type(defaut) then cfg[cle] = defaut end
		end
	end
	return true
end

function X.SVMod()
	if not istable(SVMOD) then return false end

	envelopper("svmod.Load", SVMOD, "Load", function(orig)
		return function(self, ...)
			local r = orig(self, ...)
			completerSVMod()
			return r
		end
	end)
	return completerSVMod()
end







function X.Gpee()
	local w = weapons.GetStored("weapon_gpee")
	if not w then return false end
	return envelopper("gpee.throw_attack", w, "throw_attack", function(orig)
		local son
		for i = 1, 30 do
			local nom, valeur = debug.getupvalue(orig, i)
			if not nom then break end
			if nom == "ShootSound" then son = valeur end
		end
		return function(self)
			if son and IsValid(self) then self:EmitSound(son) end
		end
	end)
end







function X.OutilBraquage()
	local outil = weapons.GetStored("gmod_tool")
	outil = outil and outil.Tool and outil.Tool.advrobbery
	if not outil then return false end
	return envelopper("advrobbery.Holster", outil, "Holster", function(orig)
		return function(self, ...)
			local arme = isfunction(self.GetWeapon) and self:GetWeapon() or nil
			if IsValid(arme) and not istable(arme.ToolPreview) then arme.ToolPreview = {} end
			return orig(self, ...)
		end
	end)
end






function X.Raffinerie()
	local stock = scripted_ents.GetStored("zrms_refiner")
	if not (stock and stock.t) then return false end
	return envelopper("zrms_refiner.DrawInfo", stock.t, "DrawInfo", function(orig)
		return function(self, ...)
			if self.State ~= 0 and self.State ~= 1 and self.State ~= 2 then return end
			return orig(self, ...)
		end
	end)
end





















local RECEPTIONS = {
	{ "zrush_updatemachinesound_net", "'UpdateSoundInfo'" },
	{ "zrush_machinecrate_addmodules_net", "'AddModules_cl'" },
	{ "decals.update", "'SetDecal'" },
	{ "zrush_openmachineui_net", "local 'owner'" },
	{ "zrush_updatemachineui_net", "local 'owner'" },
}
X.Ignorees = X.Ignorees or {}

local function signalerIgnoree(nom, err)
	local n = (X.Ignorees[nom] or 0) + 1
	X.Ignorees[nom] = n

	if n == 1 then
		MsgN("[KAVEN] correctif " .. nom .. " : entite pas prete, message laisse ("
			.. string.match(err, "^[^\n]*") .. ")")
	end
end

local function protegerReception(nom, motif)
	return envelopper("net." .. nom, net.Receivers, nom, function(orig)
		return function(len, ply)
			local ok, err = xpcall(orig, debug.traceback, len, ply)
			if ok then return end
			err = tostring(err)
			if string.find(err, motif, 1, true) then signalerIgnoree(nom, err) return end
			ErrorNoHalt(err .. "\n")
		end
	end)
end

function X.Receptions()
	if not istable(net.Receivers) then return false end
	local n = 0
	for _, r in ipairs(RECEPTIONS) do
		if protegerReception(r[1], r[2]) then n = n + 1 end
	end
	return n > 0
end








function X.ModuleOilRush()
	local stock = scripted_ents.GetStored("zrush_module")
	if not (stock and stock.t) then return false end
	return envelopper("zrush_module.Draw_MainInfo", stock.t, "Draw_MainInfo", function(orig)
		return function(self, ...)
			if not self:GetAttachment(1) then return end
			return orig(self, ...)
		end
	end)
end








function X.Generateur()
	local stock = scripted_ents.GetStored("ch_bitminer_power_generator")
	if not (stock and stock.t) then return false end
	return envelopper("ch_generateur.Think", stock.t, "Think", function(orig)
		return function(self, ...)
			local t = CurTime()
			if isnumber(self.EmitTime) and self.EmitTime < t and isfunction(self.GetPowerOn) and self:GetPowerOn()
				and (not self.ExhaustPos or not self:GetAttachment(1)) then
				self.EmitTime = t + 1
			end
			return orig(self, ...)
		end
	end)
end










local metaEntite = FindMetaTable("Entity")
local tournerOs
local function tournerOsSur(ent, os, ...)
	if os == nil then return end
	return tournerOs(ent, os, ...)
end

function X.Sanchez()
	local crochets = hook.GetTable().Think
	local actuel = crochets and crochets.RealisticFixBonesanchez
	if not isfunction(actuel) then return false end
	if actuel == X.Enveloppes["sanchez.Think"] then return true end
	local orig = actuel




	local presentes, prochainRegard = false, 0


	local nouveau = function(...)
		local t = RealTime()
		if t >= prochainRegard then
			prochainRegard = t + 0.5
			presentes = false
			for _, v in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
				if v.GetVehicleClass and v:GetVehicleClass() == "realistic_bike_sanchez" then presentes = true break end
			end
		end
		if not presentes then return end
		tournerOs = metaEntite.ManipulateBoneAngles
		metaEntite.ManipulateBoneAngles = tournerOsSur
		local ok, err = xpcall(orig, debug.traceback, ...)
		metaEntite.ManipulateBoneAngles = tournerOs
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
	end
	X.Origines["sanchez.Think"], X.Enveloppes["sanchez.Think"] = orig, nouveau

	hook.Add("Think", "RealisticFixBonesanchez", nouveau)
	return true
end












local function effetEnregistre(fichier, cle)
	if not (istable(effects) and isfunction(effects.GetList)) then return nil end
	for _, t in ipairs(effects.GetList()) do
		local init = istable(t) and t.Init
		if isfunction(init) and (init == X.Enveloppes[cle]
			or string.EndsWith(debug.getinfo(init, "S").short_src or "", fichier)) then
			return t
		end
	end
end

local function effetArc9(nom)
	local cle = "effet." .. nom
	return envelopper(cle, effetEnregistre("effects/" .. nom .. ".lua", cle), "Init", function(orig)
		return function(self, data)
			local arme = data:GetEntity()
			if IsValid(arme) and not isfunction(arme.GetProcessedValue) then self:Remove() return end
			return orig(self, data)
		end
	end)
end

function X.EffetsArc9()
	local tir = effetArc9("arc9_muzzleeffect")
	local fumee = effetArc9("arc9_aftershoteffect")
	return tir or fumee
end












local function effacerSiVide(chemin)

	if file.Size(chemin, "DATA") == 0 then
		file.Delete(chemin)
		MsgN("[KAVEN] correctif : fichier vide efface, data/" .. chemin)
		return true
	end
	return false
end






local function fichesSVMod()
	local n = 0
	for _, veh in ipairs(SVMOD:GetVehicleList() or {}) do
		local m = veh.Model
		if isstring(m) then
			local bas = string.lower(m)
			if effacerSiVide("svmod/" .. string.Replace(bas, "/", "_") .. ".txt") then n = n + 1 end
			if m ~= bas and effacerSiVide("svmod/" .. string.Replace(m, "/", "_") .. ".txt") then n = n + 1 end
		end
	end
	return n
end
X.NettoyerFichesSVMod = fichesSVMod

function X.FichesSVMod()
	if not (istable(SVMOD) and isfunction(SVMOD.GetVehicleList)) then return false end
	local pose = false
	for _, champ in ipairs({ "Data_Update", "Data_Load" }) do
		pose = envelopper("svmod." .. champ, SVMOD, champ, function(orig)
			return function(self, ...)
				pcall(fichesSVMod)
				return orig(self, ...)
			end
		end) or pose
	end
	return pose
end

function X.FichiersVides()
	local n = 0

	for _, f in ipairs(file.Find("svmod/client_*.txt", "DATA") or {}) do
		if effacerSiVide("svmod/" .. f) then n = n + 1 end
	end
	return n > 0
end










function X.ConcessionSansOption()
	if not (istable(RCD) and isfunction(RCD.MainMenu)) then return false end
	return envelopper("rcd.MainMenu", RCD, "MainMenu", function(orig)
		return function(customize, ...)
			if customize and not istable(RCD.customization) then RCD.customization = {} end
			return orig(customize, ...)
		end
	end)
end








function X.ArcsBricks()
	return envelopper("surface.DrawArc", surface, "DrawArc", function(orig)
		return function(arc, ...)
			if not istable(arc) then return orig(arc, ...) end
			for _, t in ipairs(arc) do
				if t[1] and t[2] and t[3] then surface.DrawPoly(t) end
			end
		end
	end)
end








function X.EtagereBitminers()
	local stock = scripted_ents.GetStored("ch_bitminer_shelf")
	if not (stock and stock.t) then return false end



	return envelopper("ch_etagere.DrawTranslucent", stock.t, "DrawTranslucent", function(orig)
		return function(self, ...)
			local t = RealTime()
			if (self.kvnAtt1T or 0) < t then self.kvnAtt1T, self.kvnAtt1 = t + 1, self:GetAttachment(1) ~= nil end
			if not self.kvnAtt1 then self:DrawModel() return end
			return orig(self, ...)
		end
	end)
end









local visee = { image = -1, ent = nil }
function X.KeypadsCurseur()
	local stock = scripted_ents.GetStored("keypad")
	if not (stock and stock.t) then return false end
	return envelopper("keypad.CalculateCursorPos", stock.t, "CalculateCursorPos", function(orig)
		return function(self, ...)
			local f = FrameNumber()
			if visee.image ~= f then
				visee.image = f
				local ply = LocalPlayer()
				if IsValid(ply) then
					local oeil = ply:EyePos()
					visee.ent = util.TraceLine({ start = oeil, endpos = oeil + ply:GetAimVector() * 65, filter = ply }).Entity
				else
					visee.ent = nil
				end
			end
			if visee.ent ~= self then return 0, 0 end
			return orig(self, ...)
		end
	end)
end









local zImage, zPos = -1, nil
local function zPosJoueur(lp)
	local f = FrameNumber()
	if f ~= zImage then zImage, zPos = f, lp:GetPos() end
	return zPos
end
local function zPosMachine(ent)
	local t = RealTime()
	if not ent.kvnZPosT or t >= ent.kvnZPosT then ent.kvnZPosT, ent.kvnZPos = t + 0.25, ent:GetPos() end
	return ent.kvnZPos
end
local function sonEnBoucle(orig)
	return function(ent, soundfile, shouldplay)
		local lp = LocalPlayer()
		if not (IsValid(lp) and IsValid(ent)) then return orig(ent, soundfile, shouldplay) end
		if shouldplay and zPosJoueur(lp):DistToSqr(zPosMachine(ent)) < 250000 then
			if ent.Sounds == nil then ent.Sounds = {} end
			if ent.Sounds[soundfile] == nil then ent.Sounds[soundfile] = CreateSound(ent, soundfile) end
			if ent.Sounds[soundfile]:IsPlaying() == false then
				ent.Sounds[soundfile]:Play()
				ent.Sounds[soundfile]:ChangeVolume(1, 0)
			end
		else
			if ent.Sounds == nil then ent.Sounds = {} end
			if ent.Sounds[soundfile] ~= nil and ent.Sounds[soundfile]:IsPlaying() == true then
				ent.Sounds[soundfile]:ChangeVolume(0, 0)
				ent.Sounds[soundfile]:Stop()
				ent.Sounds[soundfile] = nil
			end
		end
	end
end
function X.ZerosMachines()
	local fait = false
	if zyb and istable(zyb.f) then
		fait = envelopper("zyb.LoopedSound", zyb.f, "LoopedSound", sonEnBoucle) or fait
	end
	return fait
end








local dessinerPoly
local function dessinerPolySur(points)
	if istable(points) and #points < 3 then return end
	return dessinerPoly(points)
end

function X.ArcBraquage()
	local appel = istable(AdvancedRobbery) and istable(AdvancedRobbery.Interaction) and getmetatable(AdvancedRobbery.Interaction)
	local nouveau = istable(appel) and appel.__call
	if not isfunction(nouveau) then return false end
	local Interaction
	for i = 1, 30 do
		local nom, valeur = debug.getupvalue(nouveau, i)
		if not nom then break end
		if nom == "Interaction" then Interaction = valeur break end
	end
	return envelopper("advrobbery.DrawAction", Interaction, "DrawAction", function(orig)
		return function(self, ...)
			dessinerPoly = surface.DrawPoly
			surface.DrawPoly = dessinerPolySur
			local ok, err = xpcall(orig, debug.traceback, self, ...)
			surface.DrawPoly = dessinerPoly
			if not ok then ErrorNoHalt(tostring(err) .. "\n") end
		end
	end)
end







function X.Broyeuse()
	local c = istable(zgo2) and zgo2.Clipper
	return envelopper("zgo2.Clipper.OnDraw", c, "OnDraw", function(orig)
		return function(...)
			tournerOs = metaEntite.ManipulateBoneAngles
			metaEntite.ManipulateBoneAngles = tournerOsSur
			local ok, err = xpcall(orig, debug.traceback, ...)
			metaEntite.ManipulateBoneAngles = tournerOs
			if not ok then ErrorNoHalt(tostring(err) .. "\n") end
		end
	end)
end



function X.Appliquer()

	for nom, f in pairs({ SVMod = X.SVMod, Gpee = X.Gpee, OutilBraquage = X.OutilBraquage, Raffinerie = X.Raffinerie,
		Receptions = X.Receptions, ModuleOilRush = X.ModuleOilRush, Generateur = X.Generateur, Sanchez = X.Sanchez,
		EffetsArc9 = X.EffetsArc9, ConcessionSansOption = X.ConcessionSansOption, FichesSVMod = X.FichesSVMod,
		ArcsBricks = X.ArcsBricks, EtagereBitminers = X.EtagereBitminers, KeypadsCurseur = X.KeypadsCurseur,
		ZerosMachines = X.ZerosMachines, ArcBraquage = X.ArcBraquage, Broyeuse = X.Broyeuse }) do
		local ok, err = pcall(f)
		if not ok then ErrorNoHalt("[KAVEN] correctif " .. nom .. " : " .. tostring(err) .. "\n") end
	end
	poserSurLesInstances("weapon_gpee", "gpee.throw_attack", "throw_attack")
	poserSurLesInstances("zrms_refiner", "zrms_refiner.DrawInfo", "DrawInfo")
	poserSurLesInstances("gmod_tool", "advrobbery.Holster", "Holster",
		function(ent) return ent.Tool and ent.Tool.advrobbery end)
	poserSurLesInstances("zrush_module", "zrush_module.Draw_MainInfo", "Draw_MainInfo")
	poserSurLesInstances("ch_bitminer_power_generator", "ch_generateur.Think", "Think")
	poserSurLesInstances("ch_bitminer_shelf", "ch_etagere.DrawTranslucent", "DrawTranslucent")
	poserSurLesInstances("keypad", "keypad.CalculateCursorPos", "CalculateCursorPos")
end



pcall(X.Receptions)



pcall(X.FichiersVides)
pcall(X.FichesSVMod)



hook.Add("InitPostEntity", "kaven_correctifs_addons", function()



	pcall(X.Receptions)



	timer.Simple(0, X.Appliquer)
	timer.Simple(5, X.Appliquer)
	timer.Simple(30, X.Appliquer)
end)

