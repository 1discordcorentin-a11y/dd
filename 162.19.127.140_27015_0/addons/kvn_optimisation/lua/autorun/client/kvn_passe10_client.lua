-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe10_client.lua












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


K.p10Origine = K.p10Origine or {}
local ORIGINE = K.p10Origine









local function fastfood()
	if not istable(RFS) then
		note("p10_fastfood", false, "Realistic Fast Food absent")
		return
	end
	local t = hook.GetTable().PostDrawTranslucentRenderables or {}
	local actuel = t["RFS:DrawTool:Connection"]
	local vrai = ORIGINE[actuel] or actuel
	if not empreinte(vrai, "gmod_tool/stools/rfs_config.lua", 228, 257) then
		note("p10_fastfood", false, "crochet de l'outil du fast-food different de la version lue : laisse tel quel")
		return
	end
	local env = function(...)
		if (RFS.ToolSelections == nil or next(RFS.ToolSelections) ~= nil) or IsValid(RFS.CurrentSelection)
			or IsValid(RFS.ToolGunEnt) then
			return vrai(...)
		end
	end
	ORIGINE[env] = vrai
	hook.Add("PostDrawTranslucentRenderables", "RFS:DrawTool:Connection", env)
	note("p10_fastfood", true, "outil du fast-food : rien tant qu'aucune selection n'est en cours")
end












local REFAIRE = 20
local function growop()
	if not (istable(zgo2) and istable(zgo2.Pot) and istable(zgo2.Plant)) then
		note("p10_growop", false, "GrowOP 2 absent")
		return
	end
	local faits = {}

	local vraiPot = ORIGINE[zgo2.Pot.PreDraw] or zgo2.Pot.PreDraw
	if empreinte(vraiPot, "zgo2/pot/cl_pot.lua", 156, 183) then
		local refaitA = {}
		local env = function()
			if not LocalPlayer().zgo2_Initialized then return end
			local oeil, angles, t = EyePos(), EyeAngles(), RealTime()
			for ent in pairs(zgo2.Pot.List) do
				if IsValid(ent) and ent.m_Initialized then
					if zclib.util.IsInsideViewCone(ent:GetPos(), oeil, angles, 1000, 2000) == false then
						ent.UpdateMaterials = nil
					elseif not ent.UpdateMaterials then
						ent.UpdateMaterials = true
						local PotData = zgo2.Pot.GetData(ent:GetPotID())
						if PotData then
							if ent.kvnPotID ~= ent:GetPotID() or t - (refaitA[PotData] or -1e9) > REFAIRE then
								zgo2.Pot.RebuildMaterial(PotData)
								refaitA[PotData] = t
							end
							ent.kvnPotID = ent:GetPotID()
							zgo2.Pot.ApplyMaterial(ent, PotData)
						end
					end
				end
			end
		end
		ORIGINE[env] = vraiPot
		zgo2.Pot.PreDraw = env
		faits[#faits + 1] = "pots"
	end

	local vraiJiggle = ORIGINE[zgo2.Plant.Jiggle] or zgo2.Plant.Jiggle
	if empreinte(vraiJiggle, "zgo2/plant/cl_plant.lua", 138, 161) then
		local env = function(ent)
			if (ent.JiggleStrength or 0) <= 0 and ent.kvnAuRepos then return end
			vraiJiggle(ent)
			ent.kvnAuRepos = (ent.JiggleStrength or 0) <= 0
		end
		ORIGINE[env] = vraiJiggle
		zgo2.Plant.Jiggle = env
		faits[#faits + 1] = "repos des plantes"
	end
	note("p10_growop", #faits > 0, #faits > 0 and ("GrowOP 2 : " .. table.concat(faits, ", ") .. " sans travail refait pour rien")
		or "GrowOP 2 different de la version lue : laisse tel quel")
end








local function smartsnap()
	local t = hook.GetTable().HUDPaintBackground or {}
	local actuel = t.SmartsnapPaintHUD
	local vrai = ORIGINE[actuel] or actuel
	if not empreinte(vrai, "autorun/smartsnap.lua", 471, 644) then
		note("p10_smartsnap", false, "SmartSnap absent ou change : laisse tel quel")
		return
	end
	local avant = true
	local env = function(...)
		local ply = LocalPlayer()
		local w = IsValid(ply) and ply:GetActiveWeapon()
		local c = IsValid(w) and w:GetClass() or ""
		local outil = c == "gmod_tool" or (c ~= "weapon_physgun" and GetConVarNumber("snap_alltools") ~= 0)
		if outil or avant then
			avant = outil
			return vrai(...)
		end
	end
	ORIGINE[env] = vrai
	hook.Add("HUDPaintBackground", "SmartsnapPaintHUD", env)
	note("p10_smartsnap", true, "SmartSnap : plus de visee a chaque image sans l'outil en main")
end








local vu = setmetatable({}, { __mode = "k" })
local activite = setmetatable({}, { __mode = "k" })
local function cache(ply)
	return ply ~= LocalPlayer() and (vu[ply] or 0) < FrameNumber() - 3 and not ply:InVehicle()
end
local function animations()
	local G = GAMEMODE
	if not G then return note("p10_animations", false, "gamemode absent") end
	hook.Add("PrePlayerDraw", "kvn_p10_vu", function(ply) vu[ply] = FrameNumber() end)
	local vraiUpdate = ORIGINE[G.UpdateAnimation] or G.UpdateAnimation
	local vraiCalc = ORIGINE[G.CalcMainActivity] or G.CalcMainActivity
	if not (isfunction(vraiUpdate) and isfunction(vraiCalc)) then return note("p10_animations", false, "fonctions absentes") end
	local envUpdate = function(self, ply, ...)
		if cache(ply) and activite[ply] then return end
		return vraiUpdate(self, ply, ...)
	end
	local envCalc = function(self, ply, ...)
		local a = activite[ply]
		if a and cache(ply) then return a[1], a[2] end
		local ideal, seq = vraiCalc(self, ply, ...)
		a = a or {}
		a[1], a[2] = ideal, seq
		activite[ply] = a
		return ideal, seq
	end
	ORIGINE[envUpdate], ORIGINE[envCalc] = vraiUpdate, vraiCalc
	G.UpdateAnimation, G.CalcMainActivity = envUpdate, envCalc
	note("p10_animations", true, "animations des joueurs hors de vue gardees jusqu'a ce qu'ils soient dessines")
end








local function gmodentity()
	local st = scripted_ents.GetStored("base_gmodentity")
	local base = st and st.t
	local vrai = base and (ORIGINE[base.Think] or base.Think)
	if not empreinte(vrai, "entities/base_gmodentity.lua", 50, 60) then
		return note("p10_gmodentity", false, "base_gmodentity differente de la version lue : laissee telle quelle")
	end
	local env = function(self)
		local t = RealTime()
		if (self.kvnTexteT or 0) < t then
			self.kvnTexteT = t + 0.5
			self.kvnTexte = self:GetOverlayText() ~= ""
		end
		if self.kvnTexte then return vrai(self) end
	end
	ORIGINE[env] = vrai
	local n = 0
	for classe in pairs(scripted_ents.GetList()) do
		local s = scripted_ents.GetStored(classe)
		if s and s.t and (s.t.Think == vrai or s.t.Think == base.Think) then s.t.Think = env n = n + 1 end
	end
	for _, e in ipairs(ents.GetAll()) do
		if IsValid(e) and e.Think == vrai then e.Think = env end
	end
	note("p10_gmodentity", true, string.format("%d classes : plus de visee a chaque image sans texte d'info", n))
end











local AIG_POST = {

	["Cuffs DrawGag"] = { "autorun/sh_handcuffs.lua", 492, 533, function(_, _, e) return e.menotte end },
	["DarkRP_ChatIndicator"] = { "chatindicator/cl_init.lua", 1, 38, function(p) return p:IsTyping() or p.indicator ~= nil end },
	["KavenCapital_CaisseDansLesBras"] = { "kaven_capital/cl_monde.lua", 173, 184, function(_, _, e) return e.caisse end },
	["KvnFx_PapiersEnMain"] = { "weapons/kvn_papiers.lua", 124, 130, function(_, c) return c == "kvn_papiers" end },
	["KvnHackerPC_EnMain"] = { "pc/cl_pc.lua", 483, 514, function(_, c) return c == "kvn_hacker_pc" end },
	["KvnTel_EnMain"] = { "kvn_tel/cl_telephone.lua", 761, 771, function(_, c) return c == "kvn_telephone" end },
	["Winemaking_PostPlayerDraw"] = { "client/hooks.lua", 114, 155, function(p, _, e) return e.seau or p.eGrapeBucket ~= nil end },
	["a.zclib.PostPlayerDraw.zgo2.Bong.DrawTexture.cl"] = { "bong/cl_bong.lua", 191, 191, function(_, c) return c == "zgo2_bong" end },
	["a.zclib.PostPlayerDraw.zgo2_Backpack_draw.cl"] = { "backpack/cl_backpack.lua", 20, 20, function(p, _, e) return e.sac or p.zgo2_backpack ~= nil end },

	["KvnPolice_Menottes"] = { "kvn_police/cl_menottes.lua", 947, 969, function(_, _, e) return e.menottes end },
}
local AIG_PRE = {
	["Glide.ManipulatePlayerBones"] = { "glide/sh_anims.lua", 140, 153, function(p) return p:InVehicle() or p.GlideHasPose end },
	["TFACleanupProjectedTextures"] = { "modules/cl_tfa_projtex.lua", 23, 35, function(p, _, e) return e.tfa or IsValid(p.TFAFlashlightGun) or IsValid(p.TFALaserDot) end },
}


K.p10Pris = K.p10Pris or { PostPlayerDraw = {}, PrePlayerDraw = {} }
local pris = K.p10Pris
local etats = setmetatable({}, { __mode = "k" })
local function etatDe(p)
	local e = etats[p]
	local t = RealTime()
	if e and e.t > t then return e end
	e = e or {}
	e.t = t + 0.25
	e.menotte = IsValid(p:GetWeapon("weapon_handcuffed"))
	e.menottes = (KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(p)) == true
	e.caisse = p:GetNWInt("kcap_charge", 0) > 0
	e.seau = p.GetGrapeBucket ~= nil and p:GetGrapeBucket() and true or false
	e.sac = p:HasWeapon("zgo2_backpack")
	local w = p:GetActiveWeapon()
	e.tfa = IsValid(w) and w.IsTFAWeapon == true
	etats[p] = e
	return e
end








local parImage = setmetatable({}, { __mode = "k" })
local function classeEtEtat(p)
	local f = FrameNumber()
	local m = parImage[p]
	if m and m[1] == f then return m[2], m[3] end
	local w = p:GetActiveWeapon()
	local c = IsValid(w) and w:GetClass() or ""
	local e = etatDe(p)
	if not m then m = {} parImage[p] = m end
	m[1], m[2], m[3] = f, c, e
	return c, e
end
local ordre = { PostPlayerDraw = {}, PrePlayerDraw = {} }
local function refaireOrdre()
	for ev, o in pairs(ordre) do
		for i = #o, 1, -1 do o[i] = nil end
		for _, x in pairs(pris[ev] or {}) do o[#o + 1] = x end
	end
end
local function aiguiller(liste, p, ...)
	local c, e = classeEtEtat(p)
	for i = 1, #liste do
		local x = liste[i]
		if x[2](p, c, e) then x[1](p, ...) end
	end
end




local function prendre()
	local faits = 0
	local tout = hook.GetTable()
	for ev, table_ in pairs({ PostPlayerDraw = AIG_POST, PrePlayerDraw = AIG_PRE }) do
		local t = tout[ev] or {}
		for nom, d in pairs(table_) do
			local f = t[nom]
			if f and empreinte(f, d[1], d[2], d[3]) then
				pris[ev][nom] = { f, d[4] }
				hook.Remove(ev, nom)
				faits = faits + 1
			end
		end
	end
	refaireOrdre()
	return faits
end
local function aiguilleur()
	local n = prendre()
	hook.Add("PostPlayerDraw", "kvn_p10_aiguilleur", function(p, ...) aiguiller(ordre.PostPlayerDraw, p, ...) end)

	hook.Remove("PrePlayerDraw", "kvn_p10_vu")
	hook.Add("PrePlayerDraw", "kvn_p10_aiguilleur", function(p, ...)


		if K.p11Sauter and K.p11Sauter(p) then return true end
		vu[p] = FrameNumber()
		aiguiller(ordre.PrePlayerDraw, p, ...)
	end)
	timer.Create("kvn_p10_aiguilleur", 5, 0, function() pcall(prendre) end)
	local total = 0
	for _, l in pairs(pris) do for _ in pairs(l) do total = total + 1 end end
	note("p10_aiguilleur", total > 0, string.format("%d crochets de dessin des joueurs passent par un seul aiguilleur (%d repris)", total, n))
end



local function appliquer()
	for _, c in ipairs({ { "p10_fastfood", fastfood }, { "p10_growop", growop },
		{ "p10_smartsnap", smartsnap }, { "p10_animations", animations }, { "p10_gmodentity", gmodentity },
		{ "p10_aiguilleur", aiguilleur } }) do
		local ok, err = pcall(c[2])
		if not ok then note(c[1], false, "erreur : " .. tostring(err)) end
	end
end
K.Passe10 = appliquer


hook.Add("InitPostEntity", "kvn_passe10_client", function()
	timer.Simple(2, appliquer)
	timer.Simple(20, appliquer)
end)
if IsValid(LocalPlayer()) then appliquer() end

