-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_direct.lua


















KvnCombat = KvnCombat or {}
local K = KvnCombat

local RT_L, RT_H = 640, 360
local ETAPES = { preparation = true, combat = true, fin = true }


local BUDGET_MS = 0.8
local HZ_MAX, HZ_MIN = 24, 8
local RELANCE_REGARDE = 10

local D = K.DirectCam or {}
K.DirectCam = D

local rt, mat
local function preparer()
	if rt then return true end
	rt = GetRenderTargetEx("kvn_combat_direct", RT_L, RT_H, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGB888)
	if not rt then return false end
	mat = CreateMaterial("kvn_combat_direct_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$ignorez"] = "1", ["$vertexcolor"] = "1",
	})
	return mat ~= nil
end



local function etape()
	local r = K.RingEtat
	if istable(r) and isstring(r.etat) then return r.etat end
	local e = K.Etat and K.Etat.combat
	return istable(e) and e.etat or nil
end

local function combat() return K.Etat and K.Etat.combat end


local function posCombattant(coin)
	local c = combat()
	local d = istable(c) and c[coin]
	local ent = istable(d) and tonumber(d.ent) and Entity(d.ent)
	if IsValid(ent) and not ent:IsDormant() and ent:Alive() then return ent:GetPos(), ent end
	local R = K.Ring()
	return R.coins[coin].pos, nil
end



local function amortir(a, b, dt, k) return a + (b - a) * (1 - math.exp(-dt * k)) end
local function amortirV(a, b, dt, k) return LerpVector(1 - math.exp(-dt * k), a, b) end

local HAUT = Vector(0, 0, 1)
local SUD_EST = Vector(0.7071, -0.7071, 0)


local function placer(R, centre, voulu)
	local mini, maxi = R.camera[1], R.camera[2]
	local p = Vector(math.Clamp(voulu.x, mini.x, maxi.x), math.Clamp(voulu.y, mini.y, maxi.y), math.Clamp(voulu.z, mini.z, maxi.z))
	local tr = util.TraceLine({ start = centre, endpos = p, mask = MASK_SOLID_BRUSHONLY })
	if tr.Hit then p = tr.HitPos + (centre - p):GetNormalized() * 10 end
	return p
end

local function planLarge(R, t)
	local c = R.centre + Vector(0, 0, 44)
	local a = math.rad(-45 + t * 9)
	local voulu = c + Vector(math.cos(a), math.sin(a), 0) * 235 + Vector(0, 0, 62)
	return placer(R, c, voulu), c, 62
end


local function profil(R, cote)
	local pr, er = posCombattant("rouge")
	local pb, eb = posCombattant("bleu")
	local centre = (pr + pb) * 0.5 + Vector(0, 0, 46)
	local axe = pb - pr
	axe.z = 0
	local ecart = axe:Length()
	if ecart < 1 then axe = Vector(1, 1, 0) ecart = 1 end
	axe:Normalize()
	local n = Vector(-axe.y, axe.x, 0)
	local score = n:Dot(SUD_EST)

	if not cote or (cote * score) < -0.3 then cote = score >= 0 and 1 or -1 end
	local dist = math.Clamp(ecart * 0.9 + 120, 150, 250)
	local voulu = centre + n * (cote * dist) + Vector(0, 0, 54)
	local place = placer(R, centre, voulu)
	local reel = math.max(60, place:Distance(centre))
	local demi = ecart * 0.5 + 40
	local fov = math.Clamp(math.deg(2 * math.atan(demi / reel)) * 1.45, 46, 78)
	return place, centre, fov, cote
end

local function vainqueur()
	local c = combat()
	local r = istable(c) and c.resultat
	return istable(r) and (r.vainqueur == "rouge" or r.vainqueur == "bleu") and r.vainqueur or nil
end


local function realiser(R, dt)
	local et = etape()
	local maintenant = RealTime()
	local coupe = false
	if et ~= D.etape then
		D.etape, D.debutEtape = et, maintenant
		coupe = true
	end
	local t = maintenant - (D.debutEtape or maintenant)
	local place, cible, fov
	if et == "preparation" then
		place, cible = planLarge(R, t)
		fov = 62
	elseif et == "fin" and vainqueur() then
		local pv = posCombattant(vainqueur())
		cible = pv + Vector(0, 0, 50)
		local depuis = D.pos or cible + Vector(160, -160, 40)
		local dir = (depuis - cible)
		dir.z = 0
		if dir:LengthSqr() < 1 then dir = Vector(1, -1, 0) end
		dir:Normalize()
		local recul = Lerp(math.Clamp(t / 3, 0, 1), 200, 125)
		place = placer(R, cible, cible + dir * recul + Vector(0, 0, 30))
		fov = Lerp(math.Clamp(t / 3, 0, 1), 60, 48)
	else
		local cote
		place, cible, fov, cote = profil(R, D.cote)
		if D.cote and cote ~= D.cote then coupe = true end
		D.cote = cote
	end
	if coupe or not D.pos then
		D.pos, D.cible, D.fov = place, cible, fov
	else
		D.pos = amortirV(D.pos, place, dt, 2.6)
		D.cible = amortirV(D.cible, cible, dt, 5)
		D.fov = amortir(D.fov, fov, dt, 2.2)
	end
end



local enRendu = false
local derniereImage, intervalle, coutMoyen = 0, 1 / HZ_MAX, 0

local function rendre()
	local R = K.Ring()
	if not R or not preparer() then return end
	local maintenant = RealTime()
	if maintenant - derniereImage < intervalle then return end
	local dt = math.min(maintenant - derniereImage, 0.1)
	derniereImage = maintenant
	realiser(R, dt)

	local ang = (D.cible - D.pos):Angle()
	local debut = SysTime()
	enRendu = true
	render.PushRenderTarget(rt)
	local ok, err = pcall(render.RenderView, {
		origin = D.pos, angles = ang, fov = D.fov, aspect = RT_L / RT_H,
		x = 0, y = 0, w = RT_L, h = RT_H,
		drawhud = false, drawviewmodel = false, drawmonitors = false,


		dopostprocess = false, bloomtone = false,
		znear = 4, zfar = 2400,
	})
	render.PopRenderTarget()
	enRendu = false
	if not ok then
		D.erreurs = (D.erreurs or 0) + 1
		if D.erreurs == 1 then ErrorNoHalt("[Kaven Combat] direct : " .. tostring(err) .. "\n") end
		return
	end

	local ms = (SysTime() - debut) * 1000
	coutMoyen = coutMoyen * 0.9 + ms * 0.1
	local fps = 1 / math.max(FrameTime(), 1 / 300)
	local hz = math.Clamp(BUDGET_MS * fps / math.max(coutMoyen, 0.05), HZ_MIN, HZ_MAX)
	intervalle = 1 / hz
	D.hz, D.cout = hz, coutMoyen
end


local function dessinerJoueur()
	if enRendu then return true end
end

local function dessinerSousPage(x, y, w, h)
	local r = K.VideoRect
	if not (D.actif and mat and istable(r)) then return end
	local l, t, lw, lh = tonumber(r.x), tonumber(r.y), tonumber(r.l), tonumber(r.h)
	if not (l and t and lw and lh) or lw <= 0 or lh <= 0 then return end

	local k = h / 844
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(math.floor(x + l * k + 0.5), math.floor(y + t * k + 0.5), math.floor(lw * k + 0.5), math.floor(lh * k + 0.5))
end



local function pageLevee()
	local T = KvnTel
	if not T then return false end
	if T.PageLevee then return T.PageLevee() == true end
	local E = T.Etat
	return istable(E) and E.leve == true and (E.t or 0) >= 0.999 and E.panneauVisible == true
end

local function appliActive()
	local T = KvnTel
	if not T then return nil end
	if T.AppliActive then return T.AppliActive() end
	return istable(T.Etat) and T.Etat.appli or nil
end

local function envoyerRegarde(actif)
	if K.Envoyer and K.OP and K.OP.REGARDE then K.Envoyer(K.OP.REGARDE, { actif = actif }) end
end

local function prevenirPage(actif)
	if KvnTel and KvnTel.VersPage then KvnTel.VersPage("combat_video", { actif = actif }) end
end

local function allumer()
	if D.actif then return end
	D.actif = true
	D.pos, D.etape, D.cote = nil, nil, nil
	derniereImage, intervalle, coutMoyen = 0, 1 / HZ_MAX, 0
	hook.Add("PreRender", "KvnCombat_Direct", rendre)
	hook.Add("KvnTel_SousPage", "KvnCombat_Direct", dessinerSousPage)
	hook.Add("ShouldDrawLocalPlayer", "KvnCombat_Direct", dessinerJoueur)
	prevenirPage(true)
	envoyerRegarde(true)
	D.regardeA = RealTime()
end

local function eteindre()
	if not D.actif then return end
	D.actif = false
	hook.Remove("PreRender", "KvnCombat_Direct")
	hook.Remove("KvnTel_SousPage", "KvnCombat_Direct")
	hook.Remove("ShouldDrawLocalPlayer", "KvnCombat_Direct")
	prevenirPage(false)
	envoyerRegarde(false)
end

local function surveiller()
	local doit = K.Ring() ~= nil and ETAPES[etape() or ""] == true and pageLevee() and appliActive() == "combat"
		and istable(K.VideoRect)
	if doit then
		allumer()
		if RealTime() - (D.regardeA or 0) > RELANCE_REGARDE then
			D.regardeA = RealTime()
			envoyerRegarde(true)
		end
	else
		eteindre()
	end
end



local function cloche(nom)
	if not K.JouerSon then return end
	local R = K.Ring()
	local p = LocalPlayer()
	if R and IsValid(p) and K.DansBoite(p:GetPos(), R.salle) then
		K.JouerSon(nom, R.centre + Vector(0, 0, 90), 1)
	elseif D.actif then
		K.JouerSon(nom, nil, 0.55)
	end
end

local derniereEtape
local function sonnerSiBesoin()
	local et = etape()
	if et == derniereEtape then return end
	local avant = derniereEtape
	derniereEtape = et
	if et == "combat" and avant == "preparation" then cloche("gong")
	elseif et == "fin" and avant == "combat" then cloche("fin") end
end


local function suivreEtape()
	sonnerSiBesoin()
	if ETAPES[etape() or ""] then
		if not timer.Exists("KvnCombat_Direct") then timer.Create("KvnCombat_Direct", 0.2, 0, surveiller) end
		surveiller()
	else
		timer.Remove("KvnCombat_Direct")
		eteindre()
	end
end

hook.Add("KvnCombat_Ring", "KvnCombat_Direct", function() suivreEtape() end)
hook.Add("KvnCombat_Etat", "KvnCombat_Direct", function() suivreEtape() end)


concommand.Add("kvn_combat_direct_info", function()
	MsgC(Color(240, 106, 90), "[Kaven Combat] ", color_white, string.format("direct %s, %.0f images/s, %.2f ms par rendu, étape %s, vidéo %s\n",
		D.actif and "allumé" or "éteint", D.hz or 0, D.cout or 0, tostring(etape()), istable(K.VideoRect) and "à l'écran" or "cachée"))
end)

