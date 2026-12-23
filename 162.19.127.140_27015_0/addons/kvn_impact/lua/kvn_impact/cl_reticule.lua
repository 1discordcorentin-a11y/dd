-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_reticule.lua

















local I = KvnImpact
local C = I.Config
local CO = C.Couleurs
local CR = C.Reticule
local R = I.R
local D = I.D

I.ReticuleActif = false




local familles = {}
function I.FamilleArme(arme)
	local c = arme:GetClass()
	local f = familles[c]
	if f then return f end
	local base = isstring(arme.Base) and arme.Base or ""
	if arme.ARC9 then f = "arc9"
	elseif arme.IsTFAWeapon then f = "tfa"
	elseif string.sub(base, 1, 5) == "bobs_" or string.sub(c, 1, 4) == "m9k_" then f = "m9k"
	elseif CR.hl2[c] then f = "hl2"
	else f = "autre" end
	familles[c] = f
	return f
end

local function outil(c)
	if CR.outils[c] then return true end
	for _, m in ipairs(CR.outilsMotifs) do
		if string.find(c, m) then return true end
	end
	return false
end

local combat = {}


function I.ArmeDeCombat(w)
	local c = w:GetClass()
	local v = combat[c]
	if v ~= nil then return v end
	local base = isstring(w.Base) and w.Base or ""
	if outil(c) then v = false
	elseif w.ARC9 or w.IsTFAWeapon or CR.hl2[c] then v = true
	elseif string.sub(base, 1, 5) == "bobs_" or string.sub(c, 1, 4) == "m9k_" or string.sub(c, 1, 5) == "csgo_" then v = true
	elseif I.Lame(w, c) then v = true
	elseif istable(w.Primary) and (tonumber(w.Primary.Damage) or 0) > 0 then v = true
	else v = false end
	combat[c] = v
	return v
end







local SANS_RETICULE = { weapon_vape = true }
local AVEC_RETICULE = { kvn_menottes = true, weapon_kidnapper = true }
local outilsVises = {}

function I.ReticuleOutil(w)
	local c = w:GetClass()
	local v = outilsVises[c]
	if v ~= nil then return v end
	if AVEC_RETICULE[c] then v = true
	elseif w.DrawCrosshair == false then v = false
	else
		v = true
		for debut in pairs(SANS_RETICULE) do
			if string.StartWith(c, debut) then v = false break end
		end
	end
	outilsVises[c] = v
	return v
end



local cvFov = GetConVar("fov_desired")


local function visee(moi, w)
	local fam = I.FamilleArme(w)
	if fam == "arc9" then
		if (w.GetCustomize and w:GetCustomize()) or (w.GetInspecting and w:GetInspecting()) then return 1 end
		if w.GetSightDelta then return w:GetSightDelta() or 0 end
		return (w.GetInSights and w:GetInSights()) and 1 or 0
	elseif fam == "tfa" then
		local p = w.GetIronSightsProgress and w:GetIronSightsProgress() or 0
		if w.GetInspectingProgress then p = math.max(p, w:GetInspectingProgress() or 0) end
		return p
	elseif fam == "m9k" then
		return (w.GetIronsights and w:GetIronsights()) and 1 or 0
	end

	local fov = moi:GetFOV()
	if fov > 0 and cvFov and fov < cvFov:GetFloat() * 0.85 then return 1 end
	return 0
end






local function envelopper(w)
	if w.kvnImpRet then return end
	w.kvnImpRet = true
	local origine = w.DoDrawCrosshair
	w.DoDrawCrosshair = function(self, x, y)
		if R.actif and R.reticule and I.ReticuleActif then return true end
		if origine then return origine(self, x, y) end
	end
end


hook.Add("HUDShouldDraw", "kvn_impact_reticule", function(nom)
	if nom == "CHudCrosshair" and R.actif and R.reticule and I.ReticuleActif then return false end
end)




local function taireReticuleOutils()
	local T = hook.GetTable().HUDPaint
	local f = T and T.kaven_reticule_outils
	if not f or f == I.ReticuleOutilsTaiseux then return end
	local origine = f
	I.ReticuleOutilsTaiseux = function()
		if I.ReticuleActif then return end
		origine()
	end
	hook.Add("HUDPaint", "kaven_reticule_outils", I.ReticuleOutilsTaiseux)
end
hook.Add("Initialize", "kvn_impact_reticule_outils", function() timer.Simple(0, taireReticuleOutils) end)
hook.Add("InitPostEntity", "kvn_impact_reticule_outils", taireReticuleOutils)
taireReticuleOutils()




local function parite(v, ref)
	local n = math.max(1, math.Round(v))
	if (ref - n) % 2 ~= 0 then
		local bas, haut = n - 1, n + 1
		n = (bas >= 1 and math.abs(v - bas) <= math.abs(v - haut)) and bas or haut
	end
	return n
end

local formes = {}
for i, f in ipairs(CR.formes) do formes[i] = f[1] end



local caches = {}
function I.GeometrieReticule(W, H, s, forme)
	local cle = W .. "," .. H .. "," .. s .. "," .. forme
	local G = caches[cle]
	if G then return G end
	G = { forme = forme, rects = {} }
	local ep = CR.epaisseur * s
	local tw, th = parite(ep, W), parite(ep, H)
	local g = math.max(1, math.Round(CR.ecart * s))
	local l = math.max(2, math.Round(CR.branche * s))
	G.o = math.max(1, math.Round(CR.contour * s))
	local rr = G.rects
	if forme == "croix" or forme == "croixpoint" then
		local yh, xv = (H - th) / 2, (W - tw) / 2
		local xd, xg = math.ceil(W / 2 + g), math.floor(W / 2 - g)
		local yb, yt = math.ceil(H / 2 + g), math.floor(H / 2 - g)
		rr[#rr + 1] = { xd, yh, l, th }
		rr[#rr + 1] = { xg - l, yh, l, th }
		rr[#rr + 1] = { xv, yb, tw, l }
		rr[#rr + 1] = { xv, yt - l, tw, l }
		G.rayon = g + l
	end
	if forme == "croixpoint" or forme == "point" or forme == "cercle" then
		local k = forme == "point" and 1.6 or 1
		local pw, ph = parite(CR.point * s * k, W), parite(CR.point * s * k, H)
		rr[#rr + 1] = { (W - pw) / 2, (H - ph) / 2, pw, ph }
		G.rayon = G.rayon or (pw / 2 + 2 * s)
	end
	if forme == "cercle" then
		G.r, G.ep = CR.cercle * s, math.max(1.2, ep * 0.85)
		G.rayon = G.r + G.ep / 2
	end

	G.rayon = G.rayon or 8 * s
	caches[cle] = G
	return G
end


local function dessiner(G, dx, dy, coul, a, W, H)
	local o = G.o
	local e = CO.encreProfond
	draw.NoTexture()
	if G.r then

		local cote, mat = D.AnneauDoux(G.r, G.ep + 2 * o)
		local cote2, mat2 = D.AnneauDoux(G.r, G.ep)
		if mat and mat2 then
			surface.SetDrawColor(e.r, e.g, e.b, CR.contourAlpha * a / 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect(math.Round(W / 2 - cote / 2 + dx), math.Round(H / 2 - cote / 2 + dy), cote, cote)
			surface.SetDrawColor(coul.r, coul.g, coul.b, a)
			surface.SetMaterial(mat2)
			surface.DrawTexturedRect(math.Round(W / 2 - cote2 / 2 + dx), math.Round(H / 2 - cote2 / 2 + dy), cote2, cote2)
		else
			surface.SetDrawColor(e.r, e.g, e.b, CR.contourAlpha * a / 255)
			D.Anneau(W / 2 + dx, H / 2 + dy, G.r, G.ep + 2 * o)
			surface.SetDrawColor(coul.r, coul.g, coul.b, a)
			D.Anneau(W / 2 + dx, H / 2 + dy, G.r, G.ep)
		end
		draw.NoTexture()
	end
	surface.SetDrawColor(e.r, e.g, e.b, CR.contourAlpha * a / 255)
	for _, r in ipairs(G.rects) do surface.DrawRect(r[1] + dx - o, r[2] + dy - o, r[3] + 2 * o, r[4] + 2 * o) end
	surface.SetDrawColor(coul.r, coul.g, coul.b, a)
	for _, r in ipairs(G.rects) do surface.DrawRect(r[1] + dx, r[2] + dy, r[3], r[4]) end
end


function I.ReglageReticule(H)
	local forme = formes[R.reticule_forme or 1] or "croixpoint"
	local t = CR.tailles[R.reticule_taille or 2] or CR.tailles[2]
	local c = CR.couleurs[R.reticule_couleur or 1] or CR.couleurs[1]
	return forme, (H or ScrH()) / 1080 * t[1], c[2]
end


function I.PrechargerReticule()
	local forme, s = I.ReglageReticule()
	if forme ~= "cercle" then return end
	local G = I.GeometrieReticule(ScrW(), ScrH(), s, forme)
	D.AnneauDoux(G.r, G.ep + 2 * G.o)
	D.AnneauDoux(G.r, G.ep)
end
for _, nom in ipairs({ "kvn_impact_reticule_forme", "kvn_impact_reticule_taille" }) do
	cvars.AddChangeCallback(nom, function() timer.Simple(0, function() I.PrechargerReticule() end) end, "kvn_impact_cercle")
end


function I.DessinerReticule(cx, cy, forme, s, coul, a)
	local G = I.GeometrieReticule(cx * 2, cy * 2, s, forme)
	dessiner(G, 0, 0, coul, a or 255, cx * 2, cy * 2)
end



local centre = { image = -1, x = 0, y = 0, dx = 0, dy = 0 }
local trace = { mask = MASK_SHOT }



function I.CentreReticule()
	local n = FrameNumber()
	if centre.image == n then return centre.x, centre.y, centre.dx, centre.dy end
	centre.image = n
	local W, H = ScrW(), ScrH()
	local dx, dy = 0, 0
	local moi = LocalPlayer()
	if IsValid(moi) and moi:Alive() and moi:ShouldDrawLocalPlayer() then
		trace.start = moi:EyePos()
		trace.endpos = trace.start + moi:GetAimVector() * 32768
		trace.filter = moi
		local p = util.TraceLine(trace).HitPos:ToScreen()
		dx, dy = math.Round(math.Clamp(p.x - W / 2, -W / 2, W / 2)), math.Round(math.Clamp(p.y - H / 2, -H / 2, H / 2))
	end
	centre.x, centre.y, centre.dx, centre.dy = W / 2 + dx, H / 2 + dy, dx, dy
	return centre.x, centre.y, dx, dy
end




local function partieDuDefi(moi)
	local V = KAVEN and KAVEN.Visee
	if not (V and V.Present and V.Phase) then return false end
	local ok, present = pcall(V.Present)
	if not ok or not present then return false end
	local ok2, phase = pcall(V.Phase, moi)
	return ok2 and (phase == "decompte" or phase == "tir")
end

local montre = 0

I.Couche("reticule", 45, function()
	local actif = false
	local moi = LocalPlayer()
	local w = IsValid(moi) and moi:GetActiveWeapon()
	if R.reticule and IsValid(w) and moi:Alive() and not moi:InVehicle() and moi:GetObserverMode() == OBS_MODE_NONE
		and (I.ArmeDeCombat(w) or I.ReticuleOutil(w)) and not partieDuDefi(moi) and hook.Run("KvnImpactReticule", w) ~= false then
		actif = true
		envelopper(w)
	end
	I.ReticuleActif = actif
	if not actif then montre = 0 return end

	if vgui.CursorVisible() or gui.IsGameUIVisible() then return end
	local v = math.Clamp(visee(moi, w) * 1.7, 0, 1)
	local cible = 1 - v
	montre = (cible < montre) and cible or math.min(cible, montre + RealFrameTime() * 12)
	if montre <= 0.01 then return end
	local W, H = ScrW(), ScrH()
	local forme, s, coul = I.ReglageReticule(H)
	local G = I.GeometrieReticule(W, H, s, forme)
	I.RayonReticule = G.rayon
	local _, _, dx, dy = I.CentreReticule()
	dessiner(G, dx, dy, coul, 255 * montre, W, H)
end)

