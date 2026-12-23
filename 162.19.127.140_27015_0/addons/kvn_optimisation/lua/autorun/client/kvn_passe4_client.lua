-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe4_client.lua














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

local FrameNumber, EyePos = FrameNumber, EyePos
local RIEN = function() end


local oeilImage, ox, oy, oz = -1, 0, 0, 0
local function oeil()
	local f = FrameNumber()
	if f ~= oeilImage then
		oeilImage = f
		local e = EyePos()
		ox, oy, oz = e.x, e.y, e.z
	end
	return f
end
K.Oeil = function() oeil() return ox, oy, oz end









local L = { installees = {}, versEnveloppe = {}, versOrigine = {}, n = 0 }
K.lointaines = L
local EXCLUS = { gmod_hands = true, predicted_viewmodel = true, env_skypaint = true, gmod_sky_editor = true }
local ecarts = setmetatable({}, { __mode = "k" })

local function origineAccueil(f)
	if not isfunction(f) then return nil end
	local i = debug.getinfo(f, "S")
	if not (i and i.short_src and string.find(i.short_src, "kvn_accueil/cl_optimisations.lua", 1, true)) then return nil end
	for k = 1, 12 do
		local nom, v = debug.getupvalue(f, k)
		if not nom then break end
		if nom == "orig" and isfunction(v) then return v end
	end
end

local function enveloppeDe(orig)
	local w = L.versEnveloppe[orig]
	if w then return w end
	w = function(self, flags)
		local f = oeil()
		local c = ecarts[self]
		if not c then
			local r = 3500 + self:BoundingRadius() * 30
			c = { r * r, 0, 0, 0, 0 }
			ecarts[self] = c
		end
		if f >= c[5] then
			c[5] = f + 20
			local p = self:GetPos()
			c[2], c[3], c[4] = p.x, p.y, p.z
		end
		local dx, dy, dz = c[2] - ox, c[3] - oy, c[4] - oz
		if dx * dx + dy * dy + dz * dz > c[1] then return end
		return orig(self, flags)
	end
	L.versEnveloppe[orig], L.versOrigine[w] = w, orig
	return w
end

local CLES = { "Draw", "DrawTranslucent" }

local function installerLointaines()
	local n = 0
	for classe, s in pairs(scripted_ents.GetList()) do
		local t = s.t
		if t then
			for _, cle in ipairs(CLES) do
				local f = rawget(t, cle)
				local o = origineAccueil(f)
				if o then t[cle] = o f = o end
				if isfunction(f) and f ~= RIEN and not L.versOrigine[f] and not EXCLUS[classe] and t.Type ~= "vehicle"
					and not (t.Base == "base_nextbot" and t.Kvn) and not rawget(t, "KvnSansEnveloppe") then
					t[cle] = enveloppeDe(f)
					L.installees[#L.installees + 1] = { t, cle, f }
					n = n + 1
				end
			end
		end
	end

	for _, ent in ipairs(ents.GetAll()) do
		local et = ent.IsScripted and ent:IsScripted() and ent:GetTable()
		if et and not EXCLUS[ent:GetClass()] then
			for _, cle in ipairs(CLES) do
				local f = rawget(et, cle)
				local o = origineAccueil(f) or f
				local w = o and L.versEnveloppe[o]
				if w then et[cle] = w elseif o ~= f then et[cle] = o end
			end
		end
	end
	L.n = n
	return n
end

local function retirerLointaines()
	for _, e in ipairs(L.installees) do
		if e[1][e[2]] == L.versEnveloppe[e[3]] then e[1][e[2]] = e[3] end
	end
	for _, ent in ipairs(ents.GetAll()) do
		local et = ent.IsScripted and ent:IsScripted() and ent:GetTable()
		if et then
			for _, cle in ipairs(CLES) do
				local o = L.versOrigine[rawget(et, cle)]
				if o then et[cle] = o end
			end
		end
	end
	L.installees = {}
end
L.Installer, L.Retirer = installerLointaines, retirerLointaines




local function brancherAccueil()
	local O = KvnAccueil and KvnAccueil.Opti
	if not (O and O.Etapes) then return false end
	local trouve = false
	for _, e in ipairs(O.Etapes) do



		if e.id == "lointaines" then
			trouve = true
			if not e.kvnPasse4 then
				e.kvnPasse4 = true
				e.debut = function()
					if O.Desactive and O.Desactive() then return end
					O.Lointaines = installerLointaines()
				end
			end
		end
	end
	if O.CouperLua and not O.kvnPasse4 then
		O.kvnPasse4 = true
		local couper = O.CouperLua
		O.CouperLua = function(...)
			retirerLointaines()
			return couper(...)
		end
	end
	return trouve
end
local accueilBranche = brancherAccueil()

local function lointaines()
	if not accueilBranche then accueilBranche = brancherAccueil() end


	local deja = false
	for _, s in pairs(scripted_ents.GetList()) do
		if s.t and (origineAccueil(rawget(s.t, "Draw")) or origineAccueil(rawget(s.t, "DrawTranslucent"))) then deja = true break end
	end
	if deja then installerLointaines() end
	note("lointaines", accueilBranche, accueilBranche and ("etape de l'accueil remplacee" .. (deja and ", " .. L.n .. " dessins convertis" or ""))
		or "kvn_accueil absent")
end











local function jambesRendu()
	local h = hook.GetTable().PostDrawTranslucentRenderables
	local Legs = g_Legs
	if not (h and h["GML:Render::Foot"] and Legs and Legs.DoFinalRender) then
		return note("jambes_rendu", false, "Gmod Legs absent")
	end
	local derniere = -1
	hook.Add("PostDrawTranslucentRenderables", "GML:Render::Foot", function(depth, sky)
		if depth or sky or GSHADER then return end
		if render.GetRenderTarget() ~= nil then return end
		local f = FrameNumber()
		if f == derniere then return end
		derniere = f
		local lp = LocalPlayer()
		if not IsValid(lp) or lp:InVehicle() then return end
		if lp:EyeAngles().p < 20 then return end
		Legs:DoFinalRender()
	end)
	note("jambes_rendu", true, "vue principale, une fois par image, en regardant vers le bas")
end









local function braquage()
	local I = AdvancedRobbery and AdvancedRobbery.Interaction
	local mt = I and getmetatable(I)
	local Classe
	if mt and mt.__call then
		for i = 1, 30 do
			local nom, val = debug.getupvalue(mt.__call, i)
			if not nom then break end
			if nom == "Interaction" then Classe = val break end
		end
	end
	if not (istable(Classe) and Classe.HUDPaint and Classe.InitializeHooks and Classe.Delete) then
		return note("braquage", false, "classe Interaction introuvable")
	end
	local actives, proches, nProches, prochain = {}, {}, 0, 0
	local origDelete = Classe.Delete
	Classe.InitializeHooks = function(self)
		self.Hooks = {}
		if self.AddHalo then

			self.Hooks["PreDrawHaloHook"] = true
			hook.Add("PreDrawHaloHook", tostring(self), function() self:PreDrawHaloHook() end)
		end
		actives[self] = true
	end
	Classe.Delete = function(self)
		actives[self] = nil
		return origDelete(self)
	end
	Classe.Remove = Classe.Delete
	local function reprendre(i)
		if istable(i) and getmetatable(i) == Classe then
			hook.Remove("HUDPaint", tostring(i))
			if i.Hooks then i.Hooks["HUDPaint"] = nil end
			actives[i] = true
		end
	end
	for _, e in ipairs(ents.GetAll()) do
		reprendre(e.GrabInteraction)
		reprendre(e.TakeInteraction)
		reprendre(e.TakeInteractionPolice)
	end
	hook.Add("HUDPaint", "kvn_braquage_interactions", function()
		local now = RealTime()
		if now >= prochain then
			prochain = now + 0.2
			nProches = 0
			local lp = LocalPlayer()
			local pos = IsValid(lp) and lp:GetPos()
			for i in pairs(actives) do
				local e = i.Entity
				if not IsValid(e) then
					i:Delete()
				elseif pos and e:GetPos():DistToSqr(pos) < (i.MaxInteractDistance or 22500) * 4 then
					nProches = nProches + 1
					proches[nProches] = i
				end
			end
			for k = #proches, nProches + 1, -1 do proches[k] = nil end
		end
		for k = 1, nProches do
			local i = proches[k]
			if actives[i] then i:HUDPaint() end
		end
	end)





	local h = hook.GetTable().PostDrawOpaqueRenderables
	local orig = h and h["PostDrawOpaqueRenderables.Jewelry"]
	local origCount = AdvancedRobbery_CountPolice
	local vitrines = false
	if orig and origCount then
		vitrines = true
		local proche, prochainV, memo, memoT = false, 0, 0, 0
		local function compteMemo()
			local t = RealTime()
			if t > memoT then memo, memoT = origCount(), t + 1 end
			return memo
		end
		hook.Add("PostDrawOpaqueRenderables", "PostDrawOpaqueRenderables.Jewelry", function(depth, sky, sky3d)
			if depth or sky3d then return end
			local t = RealTime()
			if t >= prochainV then
				prochainV, proche = t + 0.25, false
				local lp = LocalPlayer()
				local pos = IsValid(lp) and lp:GetPos()
				for _, v in pairs(Jewelry_Robbery and Jewelry_Robbery.ListGlass or {}) do
					if pos and IsValid(v) and v:GetPos():DistToSqr(pos) < 800 * 800 then proche = true break end
				end
			end
			if not proche then return end
			AdvancedRobbery_CountPolice = compteMemo
			local ok, err = pcall(orig, depth, sky3d == true, sky3d)
			AdvancedRobbery_CountPolice = origCount
			if not ok then ErrorNoHalt(tostring(err) .. "\n") end
		end)
	end
	note("braquage", true, "un crochet au lieu d'un par bijou" .. (vitrines and " ; vitrines a moins de 800 u" or ""))
end








local DOUBLE_RENDU = {
	ztm_buyermachine = true, ztm_manhole = true, ztm_trash = true, ztm_trashbag = true, ztm_recycled_block = true,
	zrms_ore = true, zrms_bar = true, zrms_basket = true, zrms_gravelcrate = true, zrms_minecart = true,
	zrms_mineentrance_base = true, zrms_resource = true, zrms_storagecrate = true,
	zmlab2_item_crate = true, zmlab2_item_meth = true, zmlab2_item_palette = true,
	zmlab2_machine_frezzer = true, zmlab2_npc = true, zrush_animbase = true,
	zfs_fruit = true, zfs_fruitbox = true, zfs_sweetener_base = true, zfs_topping = true,

}
local function concerne(classe)
	for _ = 1, 6 do
		if DOUBLE_RENDU[classe] then return true end
		local s = scripted_ents.GetStored(classe)
		classe = s and s.t and s.t.Base
		if not classe then return false end
	end
	return false
end
local function doubleRendu()
	local n = 0
	for classe in pairs(DOUBLE_RENDU) do
		local s = scripted_ents.GetStored(classe)
		if s and s.t then
			s.t.DrawTranslucent = RIEN
			n = n + 1
		end
	end


	for classe, s in pairs(scripted_ents.GetList()) do
		if s.t and not DOUBLE_RENDU[classe] and concerne(classe) and rawget(s.t, "DrawTranslucent") then
			s.t.DrawTranslucent = RIEN
		end
	end
	for _, e in ipairs(ents.GetAll()) do
		if e.IsScripted and e:IsScripted() and concerne(e:GetClass()) then e.DrawTranslucent = RIEN end
	end
	note("double_rendu", n > 0, n .. " classes Zero's dessinees une fois par image au lieu de deux")
end








local function trashman()
	if not (ztm and ztm.f and ztm.f.IsTrashman) then return note("trashman", false, "Trashman absent") end
	local cvUI = GetConVar("ztm_cl_vfx_drawui")
	local n = 0
	local function poser(classe, champs)
		local s = scripted_ents.GetStored(classe)
		if not (s and s.t) then return end
		for k, f in pairs(champs) do s.t[k] = f end
		for _, e in ipairs(ents.FindByClass(classe)) do
			for k, f in pairs(champs) do e[k] = f end
		end
		n = n + 1
	end

	local INFO, VISUELS = 300 * 300, 1000 * 1000
	for _, classe in ipairs({ "ztm_buyermachine", "ztm_trashburner", "ztm_recycler" }) do
		local s = scripted_ents.GetStored(classe)
		local origThink = s and s.t and s.t.Think
		local origDraw = s and s.t and s.t.Draw

		if origThink and s.t.kvnThinkOrig then origThink = s.t.kvnThinkOrig end
		if origThink then
			s.t.kvnThinkOrig = origThink
			local function think(self)
				local now = RealTime()

				local suivi = (self.RecycleStage or 0) ~= 0
					or (IsValid(self.csBlockModel) and not self.csBlockModel:GetNoDraw())
				if now < (self.kvnProchain or 0) and not suivi then
					self:SetNextClientThink(CurTime())
					return true
				end
				self.kvnProchain = now + 0.1
				local lp = LocalPlayer()
				if IsValid(lp) then
					local d = lp:GetPos():DistToSqr(self:GetPos())
					self.kvnInfo, self.kvnVisuels = d < INFO, d < VISUELS
				end
				return origThink(self)
			end
			local function draw(self)
				self:DrawModel()

				if self.UpdateVisuals and self.kvnVisuels then
					local t = CurTime()
					if self.LastDraw == nil then self.LastDraw = t end
					if self.LastDraw < t - 1 then self:UpdateVisuals() end
					self.LastDraw = t
				end
				if self.kvnInfo then self:DrawInfo() end
			end
			if origDraw then poser(classe, { Think = think, Draw = draw }) end
		end
	end

	poser("ztm_manhole", { Draw = function(self)
		self:DrawModel()
		if self.Closed == false and (self.LastTrash or 0) > 0 and cvUI and cvUI:GetInt() == 1 then
			local lp = LocalPlayer()
			if ztm.f.IsTrashman(lp) and lp:GetPos():DistToSqr(self:GetPos()) < 500 * 500 then self:DrawInfo() end
		end
	end })

	for classe, rayon in pairs({ ztm_trash = 500, ztm_trashbag = 300 }) do
		local r2 = rayon * rayon
		poser(classe, { Draw = function(self)
			self:DrawModel()
			if not cvUI or cvUI:GetInt() ~= 1 then return end
			local lp = LocalPlayer()
			if ztm.f.IsTrashman(lp) and lp:GetPos():DistToSqr(self:GetPos()) < r2 then self:DrawInfo() end
		end })
	end
	note("trashman", n > 0, n .. " classes : Think 10 Hz, Draw sans test de distance alloue")
end





local function sousEnveloppe(f, fichier)
	for _ = 1, 3 do
		local i = isfunction(f) and debug.getinfo(f, "S")
		if not (i and i.short_src and string.find(i.short_src, fichier, 1, true)) then return f end
		local dessous
		for k = 1, 30 do
			local n, v = debug.getupvalue(f, k)
			if not n then break end
			if (n == "orig" or n == "vrai") and isfunction(v) then dessous = v break end
		end
		if not dessous then return f end
		f = dessous
	end
	return f
end








local function etiquetteStaff()
	local h = hook.GetTable().PostDrawTranslucentRenderables
	local orig = h and sousEnveloppe(h.KvnStaff_Etiquette, "kvn_passe4_client.lua")
	if not isfunction(orig) then return note("staff_etiquette", false, "absent") end
	hook.Add("PostDrawTranslucentRenderables", "KvnStaff_Etiquette", function(profondeur, ciel)
		if profondeur or ciel or render.GetRenderTarget() ~= nil then return end
		return orig(profondeur, ciel)
	end)
	note("staff_etiquette", true, "vue principale seulement")
end






local function oilrushSuivi()
	local h = hook.GetTable().Think
	local orig = h and sousEnveloppe(h["ZRUSH.Think.VFX.UPDATER"], "kvn_correctifs_client.lua")
	orig = sousEnveloppe(orig, "kvn_passe4_client.lua")
	if not isfunction(orig) then return note("oilrush_suivi", false, "absent") end
	local u = {}
	for k = 1, 30 do
		local n, v = debug.getupvalue(orig, k)
		if not n then break end
		u[n] = v
	end
	local classes, active = u.zursh_pCheckEnts, u.active
	local cpu, vfx = u.ClientPropsUpdate, u.LoopedVFXUpdate
	if not (istable(classes) and istable(active) and isfunction(cpu) and isfunction(vfx)) then
		return note("oilrush_suivi", false, "fonctions internes introuvables")
	end
	local suivis = {}
	for _, e in ipairs(ents.GetAll()) do if classes[e:GetClass()] then suivis[e] = true end end
	hook.Add("OnEntityCreated", "kvn_zrush_suivi", function(e)
		timer.Simple(0, function() if IsValid(e) and classes[e:GetClass()] then suivis[e] = true end end)
	end)
	hook.Add("EntityRemoved", "kvn_zrush_suivi", function(e) suivis[e] = nil end)
	local prochain = 0
	local fn = function()
		local t = RealTime()
		if t < prochain then return end
		prochain = t + 0.2
		local maxVisDist = GetConVarNumber("zrush_cl_vfx_updatedistance")
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local pos = ply:GetPos()
		local d2 = maxVisDist * maxVisDist
		for ent in pairs(suivis) do
			if not IsValid(ent) then
				suivis[ent] = nil
			elseif ent:GetPos():DistToSqr(pos) <= d2 then
				local data = classes[ent:GetClass()]
				if data then
					if data.CLProp then cpu(ent) end
					if data.VFX then vfx(ent) end
				end
			end
		end

		for v in pairs(active) do
			if not IsValid(v) or not (v._zrushParticle or v._zrushUpdateClientProp) then
				active[v] = nil
			elseif v:GetPos():Distance(pos) > maxVisDist then
				if v._zrushParticle then
					v:StopAndDestroyParticles()
					v._zrushParticle = false
				end
				if v._zrushUpdateClientProp then v._zrushUpdateClientProp = false end
				active[v] = nil
			end
		end
	end

	local vrai = orig
	hook.Add("Think", "ZRUSH.Think.VFX.UPDATER", function() if vrai then return fn() end end)
	note("oilrush_suivi", true, "machines suivies, plus de recherche dans une sphere")
end




local function surlignageZyb()
	local h = hook.GetTable().PreDrawHalos
	if not (h and h.zyb_AddHalos and zyb and zyb.f and zyb.config) then return note("zyb_halo", false, "absent") end
	local liste, prochain = {}, -1
	hook.Add("PreDrawHalos", "zyb_AddHalos", function()
		if not zyb.config.UpgradeCleaning then return end
		if CurTime() > prochain then
			liste[1] = nil
			local lp = LocalPlayer()
			local e = lp:GetEyeTrace().Entity
			if IsValid(e) and e:GetClass() == "zyb_upgrade" and e:GetNoDraw() == false and e:GetIsDirty()
				and zyb.f.InDistance(lp:GetPos(), e:GetPos(), 200) then
				liste[1] = e
			end
			prochain = CurTime() + 0.1
		end
		if liste[1] then halo.Add(liste, HSVToColor(math.abs(math.sin(CurTime()) * 180), 1, 1), 5, 5, 5, true, true) end
	end)
	note("zyb_halo", true, "halo seulement quand un objet est vise")
end




local function bijouxThink()
	local s = scripted_ents.GetStored("advancedrobbery_base_theftable_entity")
	local orig = s and s.t and sousEnveloppe(s.t.Think, "kvn_passe4_client.lua")
	if not isfunction(orig) then return note("bijoux_think", false, "absent") end
	local function think(self)
		if self.IsAddToFilters then
			self:SetNextClientThink(CurTime() + 1)
			return true
		end
		return orig(self)
	end
	s.t.Think = think
	local n = 0
	for _, e in ipairs(ents.GetAll()) do
		if e.AddShowcaseToFilters and e.Think == orig then e.Think = think n = n + 1 end
	end
	note("bijoux_think", true, "une pensee par seconde une fois la vitrine filtree (" .. n .. " en ville)")
end




local function bouchesLointaines()
	if not (GAMEMODE and GAMEMODE.MouthMoveAnimation) then return note("bouches_lointaines", false, "absent") end
	local orig = sousEnveloppe(GAMEMODE.MouthMoveAnimation, "kvn_passe4_client.lua")
	local positions = setmetatable({}, { __mode = "k" })
	local fermees = setmetatable({}, { __mode = "k" })
	local LIMITE2 = 800 * 800
	function GAMEMODE:MouthMoveAnimation(ply)
		local f = oeil()
		local c = positions[ply]
		if not c or f >= c[4] then
			local p = ply:GetPos()
			c = c or {}
			c[1], c[2], c[3], c[4] = p.x, p.y, p.z, f + 15
			positions[ply] = c
		end
		local dx, dy, dz = c[1] - ox, c[2] - oy, c[3] - oz
		if dx * dx + dy * dy + dz * dz > LIMITE2 then
			if not fermees[ply] then
				fermees[ply] = true
				for i = 0, ply:GetFlexNum() - 1 do ply:SetFlexWeight(i, 0) end
			end
			return
		end
		fermees[ply] = nil
		return orig(self, ply)
	end
	note("bouches_lointaines", true, "bouche au repos au-dela de 800 unites")
end










local function capitalChargements()
	local m = KVN_MINUTEURS and KVN_MINUTEURS.KavenCapital_Chargements
	if not (m and isfunction(m.fn)) then return note("capital_chargements", false, "minuterie non capturee") end
	local charges = {}
	local function relever(e)
		if IsValid(e) and not e:IsPlayer() and e:GetNW2Int("kvn_kc_charge", 0) > 0 then charges[e] = true end
	end
	hook.Add("EntityNetworkedVarChanged", "kvn_kc_charges", function(e, nom, _, v)
		if nom ~= "kvn_kc_charge" or not IsValid(e) or e:IsPlayer() then return end
		if (tonumber(v) or 0) > 0 then charges[e] = true else charges[e] = nil end
	end)
	hook.Add("NotifyShouldTransmit", "kvn_kc_charges", function(e, oui)
		if oui then timer.Simple(0, function() relever(e) end) end
	end)
	hook.Add("EntityRemoved", "kvn_kc_charges", function(e) charges[e] = nil end)
	for _, e in ipairs(ents.GetAll()) do relever(e) end
	local liste = {}
	local function listeCharges()
		local n = 0
		for e in pairs(charges) do
			if IsValid(e) then n = n + 1 liste[n] = e else charges[e] = nil end
		end
		for i = #liste, n + 1, -1 do liste[i] = nil end
		return liste
	end
	local fn = m.fn
	timer.Create("KavenCapital_Chargements", m.delai or 0.5, 0, function()
		local vrai = ents.GetAll
		ents.GetAll = listeCharges
		local ok, err = pcall(fn)
		ents.GetAll = vrai
		if not ok then ErrorNoHalt("[KAVEN passe 4] Kaven Capital : " .. tostring(err) .. "\n") end
	end)
	note("capital_chargements", true, "vehicules charges suivis, plus de balayage de la ville")
end







local function urssafScelles()
	local m = KVN_MINUTEURS and KVN_MINUTEURS.KvnUrssaf_Scelles
	if not (m and isfunction(m.fn)) then return note("urssaf_scelles", false, "minuterie non capturee") end
	local arrivees = ents.GetAll()
	hook.Add("NotifyShouldTransmit", "kvn_urssaf_arrivees", function(e, oui)
		if oui then arrivees[#arrivees + 1] = e end
	end)


	local function lesArrivees()
		local l, vus, n = {}, {}, 0
		for _, e in ipairs(arrivees) do
			if not vus[e] and IsValid(e) then
				vus[e] = true
				n = n + 1
				l[n] = e
			end
		end
		arrivees = {}
		return l
	end
	local fn = m.fn
	timer.Create("KvnUrssaf_Scelles", m.delai or 1, 0, function()
		local vrai = ents.GetAll
		ents.GetAll = lesArrivees
		local ok, err = pcall(fn)
		ents.GetAll = vrai
		if not ok then ErrorNoHalt("[KAVEN passe 4] URSSAF : " .. tostring(err) .. "\n") end
	end)
	note("urssaf_scelles", true, "seules les entites arrivees dans le champ sont relues")
end















local VERSION_ACCUEIL = "2026-09-27"
local COOKIE_ACCUEIL = "kvn_accueil_vu"

local function prechaufferEnFond(O, modeles)
	if #modeles == 0 then return end
	local i = 0
	hook.Add("PostRender", "kvn_accueil_express", function()
		local limite = SysTime() + 0.0015
		while i < #modeles and SysTime() < limite do
			i = i + 1
			pcall(O.Prechauffer, modeles[i])
		end
		if i >= #modeles then
			hook.Remove("PostRender", "kvn_accueil_express")
			if O.FinPrechauffe then pcall(O.FinPrechauffe) end
		end
	end)
end

local function accueilExpressLancer()
	local O = KvnAccueil.Opti
	local etat, modeles, vus = {}, {}, {}
	local coupe = O.Desactive and O.Desactive()
	for _, e in ipairs(O.Etapes) do
		if not e.mesure and not (coupe and e.reglage) then

			if isfunction(e.debut) and e.id ~= "memoire" then
				local ok, err = pcall(e.debut, etat)
				if not ok then ErrorNoHalt("[KAVEN accueil express] " .. tostring(e.id) .. " : " .. tostring(err) .. "\n") end
			end
			if isfunction(e.liste) then
				local ok, l = pcall(e.liste)
				if ok and istable(l) then
					for _, m in ipairs(l) do
						if not vus[m] then vus[m] = true modeles[#modeles + 1] = m end
					end
				end
			end
		end
	end
	KvnAccueil.PremierFait = true
	prechaufferEnFond(O, modeles)
	net.Start("kvn_accueil_express")
	net.SendToServer()
	note("accueil_express", true, "joueur qui revient : ecran passe, " .. #modeles .. " modeles prechauffes en fond")
end

local function accueilExpress()
	local E, O = KvnAccueil and KvnAccueil.Ecran, KvnAccueil and KvnAccueil.Opti
	if not (E and E.Demarrer and O and O.Etapes and O.Prechauffer) then return note("accueil_express", false, "kvn_accueil absent") end
	if KvnAccueil.Lance then return note("accueil_express", false, "ecran deja lance pour cette connexion") end
	local function lancer()
		if KvnAccueil.Lance then return end
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		KvnAccueil.Lance = true
		if cookie.GetString(COOKIE_ACCUEIL, "") ~= VERSION_ACCUEIL then
			cookie.Set(COOKIE_ACCUEIL, VERSION_ACCUEIL)
			return E.Demarrer()
		end

		local debut = RealTime()
		timer.Create("kvn_accueil_express", 0.2, 0, function()
			local recu = not KvnPerso or KvnPerso.DonneesRecues == true
			if not recu and RealTime() - debut < 6 then return end
			timer.Remove("kvn_accueil_express")
			if KvnPerso and KvnPerso.Get and KvnPerso.Get() == nil then return E.Demarrer() end
			accueilExpressLancer()
		end)
	end


	hook.Add("InitPostEntity", "kvn_accueil", lancer)
	timer.Create("kvn_accueil_demarrage", 0.5, 0, function()
		if KvnAccueil.Lance then timer.Remove("kvn_accueil_demarrage") return end
		if IsValid(LocalPlayer()) then lancer() end
	end)
	note("accueil_express", true, "lanceur remplace (ecran complet a la premiere venue)")
end







local ACCUEIL_EXPRESS = false
if ACCUEIL_EXPRESS then
	local ok, err = pcall(accueilExpress)
	if not ok then note("accueil_express", false, "erreur : " .. tostring(err)) end
else
	note("accueil_express", false, "coupe : ecran complet a chaque arrivee")
end



local ORDRE = {
	{ "capital_chargements", capitalChargements },
	{ "urssaf_scelles", urssafScelles },
	{ "double_rendu", doubleRendu },
	{ "trashman", trashman },
	{ "lointaines", lointaines },
	{ "jambes_rendu", jambesRendu },
	{ "braquage", braquage },
	{ "staff_etiquette", etiquetteStaff },
	{ "oilrush_suivi", oilrushSuivi },
	{ "zyb_halo", surlignageZyb },
	{ "bijoux_think", bijouxThink },
}

local function appliquer()
	for _, c in ipairs(ORDRE) do
		local ok, err = pcall(c[2])
		if not ok then note(c[1], false, "erreur : " .. tostring(err)) end
	end
end
K.Passe4 = appliquer


local function bouchesPlusTard()
	local ok, err = pcall(bouchesLointaines)
	if not ok then note("bouches_lointaines", false, "erreur : " .. tostring(err)) end
end

hook.Add("InitPostEntity", "kvn_passe4_client", function()

	timer.Simple(0, appliquer)
	timer.Simple(3, bouchesPlusTard)
end)
if IsValid(LocalPlayer()) then
	appliquer()
	bouchesPlusTard()
end

