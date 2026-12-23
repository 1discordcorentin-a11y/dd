-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_cosmetiques.lua

















KvnCosm.Client = KvnCosm.Client or {}
local CL = KvnCosm.Client

local band = bit.band
local PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local DEUX_PASSES = STUDIO_TWOPASS or 8
local TRANSPARENCE = STUDIO_TRANSPARENCY or 0x80000000
local PERIODE = 0.2

local etats = setmetatable({}, { __mode = "k" })
local proches = {}
KvnCosm.Etats = etats

local function etat(ply, id)
	local t = etats[ply]
	if not t then t = {} etats[ply] = t end
	local e = t[id]
	if not e then e = {} t[id] = e end
	return e
end
KvnCosm.Etat = etat


local function visible(ply)
	if ply:GetNoDraw() or ply:GetRenderMode() == RENDERMODE_NONE or ply:GetMaterial() ~= "" then return false end
	local _, _, _, a = ply:GetColor4Part()
	return a > 0
end
KvnCosm.Visible = visible





local dejaVu = setmetatable({}, { __mode = "k" })

local function dessiner(ply, flags)
	local l = proches[ply]
	if not l then return end
	if flags then
		if band(flags, PROFONDEUR) ~= 0 then return end
		if band(flags, DEUX_PASSES) ~= 0 and band(flags, TRANSPARENCE) ~= 0 then return end
	end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local f, o = FrameNumber(), EyePos()
	local v = dejaVu[ply]
	if not v then v = {} dejaVu[ply] = v end
	if v[1] == f and v[2] == o.x and v[3] == o.y and v[4] == o.z then return end
	v[1], v[2], v[3], v[4] = f, o.x, o.y, o.z
	for i = 1, #l do
		local c = l[i]
		c[1].dessiner(ply, c[2])
	end
end





KvnCosm.Mannequins = KvnCosm.Mannequins or {}
KvnCosm.DessinerPorteur = dessiner


local function relever(ply, oeil, yeux)
	if ply:IsDormant() or not ply:Alive() or ply:GetObserverMode() ~= OBS_MODE_NONE then return false end
	local portes = KvnCosm.Portes(ply)
	if not next(portes) or not visible(ply) then return false end
	local p = ply:GetPos()
	local l
	for id in pairs(portes) do
		local def = CL[id]
		if def and def.dessiner then
			local d2 = (def.distance or 1500) ^ 2
			if p:DistToSqr(oeil) < d2 or p:DistToSqr(yeux) < d2 then
				l = l or {}
				l[#l + 1] = { def, etat(ply, id) }
			end
		end
	end
	if not l then return false end
	proches[ply] = l
	return true
end

local branche = false
local function releve()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local oeil, yeux = EyePos(), moi:EyePos()
	for p in pairs(proches) do proches[p] = nil end
	local n = 0
	for _, ply in player.Iterator() do
		if relever(ply, oeil, yeux) then n = n + 1 end
	end
	for m in pairs(KvnCosm.Mannequins) do
		if IsValid(m) then relever(m, oeil, yeux) else KvnCosm.Mannequins[m] = nil end
	end
	if n > 0 and not branche then
		hook.Add("PostPlayerDraw", "KvnCosm_Dessin", dessiner)
		branche = true
	elseif n == 0 and branche then
		hook.Remove("PostPlayerDraw", "KvnCosm_Dessin")
		branche = false
	end
end
timer.Create("KvnCosm_Releve", PERIODE, 0, releve)


hook.Add("PostDrawPlayerHands", "KvnCosm_Mains", function(hands, vm, ply, arme)
	if not IsValid(ply) then return end
	local portes = KvnCosm.Portes(ply)
	if not next(portes) then return end
	for id in pairs(portes) do
		local def = CL[id]
		if def and def.mains then def.mains(hands, ply, etat(ply, id), arme) end
	end
end)





hook.Add("CreateClientsideRagdoll", "KvnCosm_Ragdoll", function(ent, rag)
	if not IsValid(ent) or not KvnCosm.EstPorteur(ent) or not IsValid(rag) then return end
	local portes = KvnCosm.Portes(ent)
	if not next(portes) then return end


	local liste = {}
	for id in pairs(portes) do
		local def = CL[id]
		if def and def.ragdoll then liste[#liste + 1] = { id, etat(ent, id) } end
	end
	if #liste == 0 then return end
	local avant = rag.RenderOverride
	rag.RenderOverride = function(self, flags)
		if avant then avant(self, flags) else self:DrawModel(flags) end
		if flags and band(flags, PROFONDEUR) ~= 0 then return end
		if EyePos():DistToSqr(self:GetPos()) > 1500 * 1500 then return end
		for i = 1, #liste do
			local def = CL[liste[i][1]]
			if def and def.ragdoll then def.ragdoll(self, ent, liste[i][2]) end
		end
	end
end)

