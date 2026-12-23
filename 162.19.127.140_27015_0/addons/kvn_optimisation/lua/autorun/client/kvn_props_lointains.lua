-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_props_lointains.lua






























if SERVER then
	AddCSLuaFile()
	return
end

local ACTIF = CreateClientConVar("kvn_props_lointains", "0", false, false,
	"Ne plus dessiner les props des autres joueurs au-dela d'environ 150 m (1 : oui ; eteint par defaut).")

local CACHER, MONTRER = 6000, 5600
local CACHER2, MONTRER2 = CACHER * CACHER, MONTRER * MONTRER
local FONDU_S = 0.6
local TOUR_IMAGES = 30
local POS_S, PROPRIO_S = 8, 15

local VISIBLE, EFFACE, CACHE, REVIENT = 0, 1, 2, 3



KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local PL = KAVEN_CORRECTIFS.propsLointains or { liste = {}, rang = {}, etat = setmetatable({}, { __mode = "k" }), fondus = {} }
KAVEN_CORRECTIFS.propsLointains = PL
local liste, rang = PL.liste, PL.rang
local etat = PL.etat
local fondus = PL.fondus
local curseur = 1
local ox, oy, oz = 0, 0, 0
local moi = ""

local function vide() end

local function ajouter(ent)
	if rang[ent] then return end
	liste[#liste + 1] = ent
	rang[ent] = #liste
end

local function oter(ent)
	local i = rang[ent]
	if not i then return end
	local n = #liste
	local dernier = liste[n]
	liste[i] = dernier
	rang[dernier] = i
	liste[n] = nil
	rang[ent] = nil
	fondus[ent] = nil
end



local function aUnAutre(ent)
	local sid = ent:GetNWString("gPOwner", "")
	return sid ~= "" and sid ~= moi and (string.sub(sid, 1, 6) == "STEAM_" or sid == "BOT")
end


local function remettre(ent, c)
	if c.mode0 then

		local col = ent:GetColor()
		local nous = c.col
		if not nous or (col.r == nous.r and col.g == nous.g and col.b == nous.b and col.a == nous.a) then
			ent:SetColor(c.col0)
		end
		if ent:GetRenderMode() == c.modeNous then ent:SetRenderMode(c.mode0) end
		c.mode0, c.col0, c.modeNous = nil, nil, nil
	end
	if ent.RenderOverride == vide then ent.RenderOverride = c.ro0 end
	c.ro0 = nil
end



local function debutFondu(ent, c)
	if not c.mode0 then
		c.mode0 = ent:GetRenderMode()
		c.col0 = ent:GetColor()
		c.modeNous = c.mode0 == RENDERMODE_NORMAL and RENDERMODE_TRANSCOLOR or c.mode0
		if c.modeNous ~= c.mode0 then ent:SetRenderMode(c.modeNous) end
	end
	c.col = c.col or Color(255, 255, 255, 255)
	c.t0 = RealTime()
	fondus[ent] = true
end

local function alpha(ent, c, f)
	local col, c0 = c.col, c.col0
	col.r, col.g, col.b, col.a = c0.r, c0.g, c0.b, math.floor(c0.a * f + 0.5)
	ent:SetColor(col)
end

local function cacher(ent, c)
	c.e = CACHE
	fondus[ent] = nil
	remettre(ent, c)
	if ent.RenderOverride ~= vide then
		c.ro0 = ent.RenderOverride
		ent.RenderOverride = vide
	end
	ent:SetNoDraw(true)
	c.parNous = true
end

local function montrer(ent, c)
	c.e = VISIBLE
	fondus[ent] = nil
	remettre(ent, c)
	if c.parNous then ent:SetNoDraw(false) end
	c.parNous = nil
end

local function revoir(ent, c, maintenant)
	local d2 = (c.x - ox) ^ 2 + (c.y - oy) ^ 2 + (c.z - oz) ^ 2
	local e = c.e
	if e == VISIBLE then

		if d2 > CACHER2 and not ent:GetNoDraw() then
			c.e = EFFACE
			debutFondu(ent, c)
		end
	elseif e == CACHE then
		if d2 < MONTRER2 then
			c.e = REVIENT
			if ent.RenderOverride == vide then ent.RenderOverride = c.ro0 end
			c.ro0 = nil
			debutFondu(ent, c)
			alpha(ent, c, 0)
			if c.parNous then ent:SetNoDraw(false) end
			c.parNous = nil
		elseif not ent:GetNoDraw() then
			ent:SetNoDraw(true)
		end
	elseif e == EFFACE then
		fondus[ent] = true
		if d2 < MONTRER2 then
			c.e = REVIENT
			c.t0 = maintenant - FONDU_S * (1 - math.Clamp((maintenant - c.t0) / FONDU_S, 0, 1))
		end
	elseif e == REVIENT then
		fondus[ent] = true
		if d2 > CACHER2 then
			c.e = EFFACE
			c.t0 = maintenant - FONDU_S * (1 - math.Clamp((maintenant - c.t0) / FONDU_S, 0, 1))
		end
	end
end

local function toutRemettre()
	for _, ent in ipairs(liste) do
		local c = etat[ent]
		if IsValid(ent) and c and c.e ~= VISIBLE then montrer(ent, c) end
	end
	for k in pairs(fondus) do fondus[k] = nil end
end

local function tranche()
	if not ACTIF:GetBool() then
		if liste.actif then toutRemettre() liste.actif = false end
		return
	end
	liste.actif = true


	local lp = LocalPlayer()
	local w = IsValid(lp) and lp:GetActiveWeapon()
	if IsValid(w) and ((w.ARC9 and w.GetInSights and w:GetInSights())
		or (w.IsTFAWeapon and w.GetIronSights and w:GetIronSights())) then
		if not liste.vise then toutRemettre() liste.vise = true end
		return
	end
	liste.vise = nil
	local n = #liste
	if n == 0 then return end


	ox, oy, oz = MainEyePos():Unpack()
	local maintenant = RealTime()
	local k = math.max(8, math.ceil(n / TOUR_IMAGES))
	for _ = 1, k do
		if curseur > #liste then curseur = 1 end
		local ent = liste[curseur]
		if not ent then break end
		if not IsValid(ent) then
			oter(ent)
		else
			curseur = curseur + 1
			local c = etat[ent]
			if not c then
				c = { e = VISIBLE, x = 0, y = 0, z = 0, tPos = 0, tProprio = 0, autre = false }
				etat[ent] = c
			end
			if maintenant >= c.tProprio then
				c.tProprio = maintenant + PROPRIO_S
				c.autre = aUnAutre(ent) and not IsValid(ent:GetParent())
			end
			if not c.autre then
				if c.e ~= VISIBLE then montrer(ent, c) end
			else
				if maintenant >= c.tPos then



					c.tPos = maintenant + (c.e == CACHE and 2 or POS_S) + (curseur % 17) * 0.05
					c.x, c.y, c.z = ent:GetPos():Unpack()
				end
				revoir(ent, c, maintenant)
			end
		end
	end

	for ent in pairs(fondus) do
		local c = etat[ent]
		if not IsValid(ent) or not c then
			fondus[ent] = nil
		else
			local f = math.Clamp((maintenant - c.t0) / FONDU_S, 0, 1)
			if c.e == EFFACE then
				if f >= 1 then cacher(ent, c) else alpha(ent, c, 1 - f) end
			elseif c.e == REVIENT then
				if f >= 1 then montrer(ent, c) else alpha(ent, c, f) end
			else
				fondus[ent] = nil
			end
		end
	end
end

hook.Add("Think", "kvn_props_lointains", tranche)


hook.Remove("RenderScene", "kvn_props_lointains")

hook.Add("OnEntityCreated", "kvn_props_lointains", function(ent)
	if IsValid(ent) and ent:GetClass() == "prop_physics" then ajouter(ent) end
end)
hook.Add("EntityRemoved", "kvn_props_lointains", function(ent) oter(ent) end)



hook.Add("NotifyShouldTransmit", "kvn_props_lointains", function(ent, transmis)
	if not transmis then return end
	local c = etat[ent]
	if c and c.e == CACHE and IsValid(ent) then
		ent:SetNoDraw(true)
		timer.Simple(0, function()
			if IsValid(ent) and c.e == CACHE then ent:SetNoDraw(true) end
		end)
	end
end)

hook.Add("InitPostEntity", "kvn_props_lointains", function()
	local lp = LocalPlayer()
	moi = IsValid(lp) and lp:SteamID() or ""
	for _, ent in ipairs(ents.FindByClass("prop_physics")) do ajouter(ent) end
end)
if IsValid(LocalPlayer()) then
	moi = LocalPlayer():SteamID()
	for _, ent in ipairs(ents.FindByClass("prop_physics")) do ajouter(ent) end
end

concommand.Add("kvn_props_lointains_etat", function()
	local n, autres, caches, fond = #liste, 0, 0, 0
	for _, ent in ipairs(liste) do
		local c = etat[ent]
		if c and c.autre then autres = autres + 1 end
		if c and c.e == CACHE then caches = caches + 1 end
	end
	for _ in pairs(fondus) do fond = fond + 1 end
	MsgN(string.format("[KAVEN] props lointains : %d prop_physics suivis, %d a d'autres joueurs, %d caches (au-dela de %d u), %d en fondu%s",
		n, autres, caches, CACHER, fond, ACTIF:GetBool() and "" or " (ETEINT : kvn_props_lointains 1 pour l'allumer)"))
end)

