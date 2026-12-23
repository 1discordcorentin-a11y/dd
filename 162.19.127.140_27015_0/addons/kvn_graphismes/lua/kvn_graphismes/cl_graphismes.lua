-- oink.industries
-- lua source: addons/kvn_graphismes/lua/kvn_graphismes/cl_graphismes.lua




















local C = KvnGraphismes.Config
local LUT = KvnGraphismes.LUT

local etat = {
	fichier = nil,
	ms = 0,
	erreur = nil,
	suspensions = {},
	suspendu = false,
	bascule = 0,
	mode = nil,
	entite = false,
	rappels = {},
}
KvnGraphismes.Etat = etat






local function reglageEffectif()
	local p = table.Copy(KvnGraphismes.Reglages[C.Reglage])
	local hdr = render.GetHDREnabled()
	etat.hdr = hdr
	if hdr and p.hdr then
		for k, v in pairs(p.hdr) do p[k] = v end
	end
	p.hdr = nil
	return p
end

do
	local ok, err = pcall(function()
		local nomA, chemin = KvnGraphismes.Fichier("a")
		local nomB = KvnGraphismes.Fichier("b")
		file.CreateDir(C.Dossier)
		local p = reglageEffectif()
		local cle = LUT.Empreinte(p)
		local fiche = C.Dossier .. "/table.txt"
		local taille = LUT.TAILLE * LUT.TAILLE * LUT.TAILLE * 3
		if file.Size(nomA, "DATA") ~= taille or file.Size(nomB, "DATA") ~= taille or file.Read(fiche, "DATA") ~= nomA .. "\n" .. cle then
			local t0 = SysTime()
			local donnees = LUT.Fabriquer(p)
			file.Write(nomA, donnees)
			file.Write(nomB, donnees)
			etat.ms = math.max(1, math.Round((SysTime() - t0) * 1000))
			if file.Size(nomA, "DATA") ~= taille or file.Size(nomB, "DATA") ~= taille then error("écriture de data/" .. nomA .. " impossible") end
			file.Write(fiche, nomA .. "\n" .. cle)
		end

		for _, f in ipairs(file.Find(C.Dossier .. "/*.dat", "DATA") or {}) do
			local n = C.Dossier .. "/" .. f
			if n ~= nomA and n ~= nomB then file.Delete(n) end
		end
		etat.fichier = chemin
	end)
	if not ok then
		etat.erreur = tostring(err)
		ErrorNoHalt("[KAVEN] Graphismes : " .. etat.erreur .. "\n")
	end
end




local REPLI = C.Repli
local function dessinerRepli()
	DrawColorModify(REPLI)
end




function KvnGraphismes.DessinerRepli()
	if etat.mode == "repli" and REPLI and not etat.suspendu then DrawColorModify(REPLI) end
end

local cvCC = GetConVar("mat_colorcorrection")
local function modeVoulu()
	if etat.fichier and cvCC and cvCC:GetBool() then return "moteur" end
	return "repli"
end












local ambiances = {}
local AMB = { actif = false, mul = false, rel = false, mr = 255, mg = 255, mb = 255, rr = 0, rg = 0, rb = 0 }
etat.ambiance = AMB
local appliquer

local function borneAmb(x, a, b, defaut)
	if type(x) ~= "number" or x ~= x then return defaut end
	return math.Clamp(x, a, b)
end

local function recomposer()
	local gr, gg, gb, lr, lg, lb = 1, 1, 1, 0, 0, 0
	for _, t in pairs(ambiances) do
		gr, gg, gb = gr * t[1], gg * t[2], gb * t[3]
		lr, lg, lb = 1 - (1 - lr) * (1 - t[4]), 1 - (1 - lg) * (1 - t[5]), 1 - (1 - lb) * (1 - t[6])
	end
	local f = math.floor
	AMB.mr, AMB.mg, AMB.mb = f(gr * 255 + 0.5), f(gg * 255 + 0.5), f(gb * 255 + 0.5)
	AMB.rr, AMB.rg, AMB.rb = f(lr * 255 + 0.5), f(lg * 255 + 0.5), f(lb * 255 + 0.5)
	AMB.mul = AMB.mr < 255 or AMB.mg < 255 or AMB.mb < 255
	AMB.rel = AMB.rr > 0 or AMB.rg > 0 or AMB.rb > 0
	local actif = AMB.mul or AMB.rel
	if actif ~= AMB.actif then
		AMB.actif = actif
		if appliquer then appliquer() end
	end
end

function KvnGraphismes.Ambiance(cle, gr, gg, gb, lr, lg, lb)
	cle = cle or "?"
	local t = ambiances[cle]
	if gr == nil then
		if t then
			ambiances[cle] = nil
			recomposer()
		end
		return
	end
	gr, gg, gb = borneAmb(gr, 0, 1, 1), borneAmb(gg, 0, 1, 1), borneAmb(gb, 0, 1, 1)
	lr, lg, lb = borneAmb(lr, 0, 0.25, 0), borneAmb(lg, 0, 0.25, 0), borneAmb(lb, 0, 0.25, 0)
	if not t then
		t = { 1, 1, 1, 0, 0, 0 }
		ambiances[cle] = t
	elseif t[1] == gr and t[2] == gg and t[3] == gb and t[4] == lr and t[5] == lg and t[6] == lb then
		return
	end
	t[1], t[2], t[3], t[4], t[5], t[6] = gr, gg, gb, lr, lg, lb
	recomposer()
end

local CAM2D = { type = "2D" }
local function dessinerAmbiance()
	local W, H = ScrW(), ScrH()
	cam.Start(CAM2D)
	if AMB.mul then
		render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
		surface.SetDrawColor(AMB.mr, AMB.mg, AMB.mb, 255)
		surface.DrawRect(0, 0, W, H)
	end
	if AMB.rel then
		render.OverrideBlend(true, BLEND_ONE_MINUS_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
		surface.SetDrawColor(AMB.rr, AMB.rg, AMB.rb, 255)
		surface.DrawRect(0, 0, W, H)
	end
	render.OverrideBlend(false)
	cam.End2D()
end



local repliDessine, ambianceDessinee = false, false
local function dessinerEcran()
	if repliDessine then dessinerRepli() end
	if ambianceDessinee then dessinerAmbiance() end
end


function appliquer()
	local mode = modeVoulu()
	etat.mode = mode

	local cv = GetConVar("mat_colcorrection_disableentities")
	local voulu = (etat.suspendu or mode ~= "moteur") and "1" or "0"
	if cv and cv:GetString() ~= voulu then RunConsoleCommand("mat_colcorrection_disableentities", voulu) end
	repliDessine = mode == "repli" and REPLI ~= nil and not etat.suspendu
	ambianceDessinee = AMB.actif and not etat.suspendu
	if repliDessine or ambianceDessinee then
		hook.Add("RenderScreenspaceEffects", "kvn_graphismes_repli", dessinerEcran)
	else
		hook.Remove("RenderScreenspaceEffects", "kvn_graphismes_repli")
	end
end


local function surveillerRappels()
	hook.Add("Think", "kvn_graphismes_rappels", function()
		if FrameNumber() < etat.bascule then return end
		hook.Remove("Think", "kvn_graphismes_rappels")
		local r = etat.rappels
		etat.rappels = {}
		for _, f in ipairs(r) do
			local ok, err = pcall(f)
			if not ok then ErrorNoHalt("[KAVEN] Graphismes, rappel : " .. tostring(err) .. "\n") end
		end
	end)
end

function KvnGraphismes.Suspendre(cle, oui, rappel)
	etat.suspensions[cle or "?"] = oui and true or nil
	local avant = etat.suspendu
	etat.suspendu = next(etat.suspensions) ~= nil
	if etat.suspendu ~= avant then

		etat.bascule = FrameNumber() + 2
		appliquer()
	end
	if rappel then
		if FrameNumber() >= etat.bascule then
			rappel()
		else
			etat.rappels[#etat.rappels + 1] = rappel
			surveillerRappels()
		end
	end
end

function KvnGraphismes.Actif()
	local suspendu = etat.suspendu
	if FrameNumber() < etat.bascule then suspendu = not suspendu end
	if suspendu then return false end
	if etat.mode == "moteur" then return GetGlobalString("kvn_graphismes", "") ~= "" end
	return REPLI ~= nil
end

local function verifier()


	etat.entite = GetGlobalString("kvn_graphismes", "") ~= ""
	if modeVoulu() ~= etat.mode then appliquer() end
end

timer.Create("kvn_graphismes", 2, 0, verifier)
appliquer()

hook.Add("InitPostEntity", "kvn_graphismes", function()
	verifier()

	timer.Simple(6, function()
		verifier()
		net.Start("kvn_graphismes")
		net.WriteString(etat.erreur and "erreur" or (etat.mode or "?"))
		net.WriteUInt(cvCC and cvCC:GetInt() or 3, 2)
		net.WriteUInt(math.Clamp(etat.ms, 0, 65535), 16)
		net.WriteBool(render.GetHDREnabled())
		net.SendToServer()
	end)
end)


hook.Add("ShutDown", "kvn_graphismes", function()
	RunConsoleCommand("mat_colcorrection_disableentities", "0")
end)


concommand.Add("kvn_graphismes_comparer", function()
	if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then return end
	local oui = not etat.suspensions.comparer
	KvnGraphismes.Suspendre("comparer", oui)
	chat.AddText(Color(34, 201, 190), "[KAVEN] ", Color(244, 247, 243), oui and "Graphismes coupés (image d'origine)." or "Graphismes rétablis.")
end)

