-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_drone.lua









if SERVER then return end

local C = KvnPolice.Config
local D = C.Drone
local TABLETTE = D.tablette
local MODES = KvnPolice.DRONE_MODES
local VUS = KvnPolice.DronesVus or {}
KvnPolice.DronesVus = VUS

local Z = { fov = D.zoom.defaut }

local function tablette()
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	local w = p:GetActiveWeapon()
	if IsValid(w) and w:GetClass() == TABLETTE then return w end
end


local function pilote()
	local w = tablette()
	if w and w:GetPilote() then
		local e = w:GetDrone()
		if IsValid(e) and e.GetAbattu and not e:GetAbattu() then return e, w end
	end
end
KvnPolice.DronePilote = pilote

function KvnPolice.DroneZoom() return Z.fov end



local P = {}
local function polices()
	local k = math.max(0.7, math.min(ScrW() / 1920, ScrH() / 1080))
	local function f(nom, taille, poids, famille)
		surface.CreateFont(nom, { font = famille or "Kaven Texte Fort", size = math.floor(taille * k + 0.5),
			weight = poids or 400, antialias = true, extended = true })
		return nom
	end
	P.petit = f("KvnDrone_Petit", 17)
	P.moyen = f("KvnDrone_Moyen", 22)
	P.grand = f("KvnDrone_Grand", 34, 400, "Kaven Texte Gras")
	P.alerte = f("KvnDrone_Alerte", 28, 400, "Kaven Texte Gras")
	P.k = k
end
polices()
hook.Add("OnScreenSizeChanged", "kvn_drone", polices)



local VUE = { origin = Vector(), angles = Angle(), fov = 70, drawviewer = true, znear = 3 }
hook.Add("CalcView", "kvn_drone", function(ply)
	local e = pilote()
	if not e then return end
	local pos, ang = e:VueCamera()
	if not IsValid(e:GetCible()) then

		local yeux = ply:EyeAngles()
		ang.p = math.Clamp(yeux.p, -10, 90)
		ang.y = yeux.y
	end
	ang.r = 0
	VUE.origin, VUE.angles, VUE.fov = pos, ang, Z.fov
	return VUE
end)


hook.Add("PlayerBindPress", "kvn_drone", function(ply, bind, presse)
	if not pilote() then return end
	local haut = string.find(bind, "invprev", 1, true)
	local bas = string.find(bind, "invnext", 1, true)
	if not (haut or bas) then return end
	if presse then
		Z.fov = math.Clamp(haut and Z.fov / 1.18 or Z.fov * 1.18, D.zoom.min, D.zoom.max)
	end
	return true
end)


local CACHES = {
	CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
	CHudWeaponSelection = true, CHudDamageIndicator = true, CHudZoom = true, KvnPolice = true,
	DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_LocalPlayerHUD = true, DarkRP_Agenda = true,
	DarkRP_Hungermod = true, DarkRP_LockdownHUD = true,
}
hook.Add("HUDShouldDraw", "kvn_drone", function(nom)
	if CACHES[nom] and pilote() then return false end
end)




local rendu = { drone = nil, flux = false }

local NUIT = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0.05, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0.06, ["$pp_colour_contrast"] = 2.1, ["$pp_colour_colour"] = 0.12,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0.6, ["$pp_colour_mulb"] = 0,
}
local THERMIQUE = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1.15, ["$pp_colour_colour"] = 0,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local function modeRendu()
	local e = rendu.drone
	if IsValid(e) then return e:GetMode() end
	return 0
end


hook.Add("PreRender", "kvn_drone", function()
	if not rendu.flux then rendu.drone = pilote() end
end)

hook.Add("RenderScreenspaceEffects", "kvn_drone", function()
	local e = pilote()
	if not e then return end
	local m = e:GetMode()
	if m == 2 then DrawColorModify(NUIT) elseif m == 3 then DrawColorModify(THERMIQUE) end
end)


local CHAUDS, chaudsT = {}, 0
local function releverChauds(e)
	if chaudsT > RealTime() then return end
	chaudsT = RealTime() + 0.25
	for i = #CHAUDS, 1, -1 do CHAUDS[i] = nil end
	local pos = e:GetPos()

	for _, p in player.Iterator() do
		if not p:IsBot() and p:Alive() and not p:IsDormant() and p:GetPos():DistToSqr(pos) < 4500 * 4500 then CHAUDS[#CHAUDS + 1] = p end
	end
	for _, x in ipairs(ents.FindInSphere(pos, 3500)) do
		if (x:IsNPC() or x:IsVehicle()) and not x:IsDormant() then CHAUDS[#CHAUDS + 1] = x end
	end
end

local VOILE = Color(16, 20, 26, 205)
hook.Add("PostDrawOpaqueRenderables", "kvn_drone", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or modeRendu() ~= 3 then return end

	cam.Start2D()
	surface.SetDrawColor(VOILE)
	surface.DrawRect(0, 0, ScrW() * 2, ScrH() * 2)
	cam.End2D()
end)

local BLANC = Material("models/debug/debugwhite")
hook.Add("PostDrawTranslucentRenderables", "kvn_drone_thermique", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or modeRendu() ~= 3 then return end
	local e = rendu.drone
	releverChauds(e)

	render.SuppressEngineLighting(true)
	render.MaterialOverride(BLANC)
	render.DepthRange(0, 0.9995)
	for _, x in ipairs(CHAUDS) do
		if IsValid(x) and not x:GetNoDraw() then
			local v = x:IsVehicle() and 0.62 or 0.97
			render.SetColorModulation(v, v, v)
			x:DrawModel()
		end
	end
	render.DepthRange(0, 1)
	render.MaterialOverride(nil)
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
end)



local RT = GetRenderTargetEx("kvn_drone_flux", 1024, 512, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
	bit.bor(4, 8), 0, IMAGE_FORMAT_RGB888)
local MAT_FLUX = CreateMaterial("kvn_drone_flux", "UnlitGeneric", {
	["$basetexture"] = RT:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1,
})
local fluxT, fluxPret = 0, false
local VUE_FLUX = { origin = Vector(), angles = Angle(), x = 0, y = 0, w = 1024, h = 512, fov = 74, drawviewmodel = false,
	drawhud = false, drawmonitors = false, znear = 3, aspect = 2 }

hook.Add("RenderScene", "kvn_drone_flux", function()
	local w = tablette()
	if not w or w:GetPilote() then fluxPret = false return end
	local e = w:GetFlux()
	if not (IsValid(e) and not e:GetAbattu()) then fluxPret = false return end
	local t = RealTime()
	if t < fluxT then return end
	fluxT = t + 1 / D.flux.images
	local pos, ang = e:VueCamera()
	ang.r = 0
	VUE_FLUX.origin, VUE_FLUX.angles = pos, ang
	rendu.drone, rendu.flux = e, true
	render.PushRenderTarget(RT)
	render.Clear(0, 0, 0, 255, true, true)
	render.RenderView(VUE_FLUX)
	render.PopRenderTarget()
	rendu.drone, rendu.flux = nil, false
	fluxPret = true
end)



local BLANC_T, OMBRE, ROUGE, ORANGE, VERT = Color(240, 244, 246), Color(0, 0, 0, 170), Color(235, 64, 52),
	Color(255, 176, 32), Color(92, 220, 120)
local GRIS_T = Color(240, 244, 246, 150)
local FOND = Color(8, 10, 12, 150)
local CADRE = Color(14, 16, 19)

local function texte(t, police, x, y, c, ax, ay)
	draw.SimpleText(t, police, x + 1, y + 1, OMBRE, ax, ay)
	draw.SimpleText(t, police, x, y, c or BLANC_T, ax, ay)
end

local function ligne(x1, y1, x2, y2, c)
	surface.SetDrawColor(OMBRE)
	surface.DrawLine(x1 + 1, y1 + 1, x2 + 1, y2 + 1)
	surface.SetDrawColor(c or BLANC_T)
	surface.DrawLine(x1, y1, x2, y2)
end

local function coins(x, y, w, h, l, c)
	ligne(x, y, x + l, y, c) ligne(x, y, x, y + l, c)
	ligne(x + w, y, x + w - l, y, c) ligne(x + w, y, x + w, y + l, c)
	ligne(x, y + h, x + l, y + h, c) ligne(x, y + h, x, y + h - l, c)
	ligne(x + w, y + h, x + w - l, y + h, c) ligne(x + w, y + h, x + w, y + h - l, c)
end


local cache = {}
local function fmt(cle, valeur, f)
	local c = cache[cle]
	if c and c.v == valeur then return c.t end
	c = c or {}
	c.v, c.t = valeur, f(valeur)
	cache[cle] = c
	return c.t
end


local F = {
	cap = function(n) return string.format("%03d°", n) end,
	rec = function(n) return string.format("REC  %02d:%02d:%02d", n / 3600, (n / 60) % 60, n % 60) end,
	pct = function(n) return n .. " %" end,
	m = function(n) return n .. " m" end,
	ms = function(n) return n .. " m/s" end,
	zoom = function(n) return "x" .. n end,
	tang = function(n) return "NACELLE " .. n .. "°" end,
	verrou = function(n) return "VERROU  ·  " .. n .. " m" end,
	etat = function(n) return "Drone en vol  ·  batterie " .. n .. " %" end,
	date = function() return os.date("%d/%m/%Y  %H:%M") end,
}

local CAPS = { [0] = "N", [45] = "NE", [90] = "E", [135] = "SE", [180] = "S", [225] = "SO", [270] = "O", [315] = "NO" }


local function cap(cx, y, largeur, lacet)
	local k = P.k
	local cap0 = (90 - lacet) % 360
	local pas = largeur / 90
	for d = math.floor(cap0 - 45), math.ceil(cap0 + 45) do
		local dd = d % 360
		if dd % 5 == 0 then
			local x = cx + (d - cap0) * pas
			local grand = dd % 45 == 0
			ligne(x, y, x, y + (grand and 12 or 6) * k, grand and BLANC_T or GRIS_T)
			if grand then texte(CAPS[dd], P.petit, x, y + 15 * k, BLANC_T, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
		end
	end
	local v = math.floor(cap0 + 0.5) % 360
	texte(fmt("cap", v, F.cap), P.moyen, cx, y - 6 * k, BLANC_T,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	ligne(cx, y - 4 * k, cx, y + 16 * k, ORANGE)
end

local solCache, solT = 0, 0
local function hauteurSol(e)
	if solT > RealTime() then return solCache end
	solT = RealTime() + 0.1
	local pos = e:GetPos()
	local tr = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 6000), filter = e, mask = MASK_SOLID_BRUSHONLY })
	solCache = pos.z - tr.HitPos.z
	return solCache
end

local debutVol = setmetatable({}, { __mode = "k" })

local function ligneG(gx, gy, i, cle, nom, val, f, accent)
	local k = P.k
	texte(nom, P.petit, gx, gy + i * 34 * k, GRIS_T)
	texte(fmt(cle, val, f), P.moyen, gx + 44 * k, gy + i * 34 * k - 3 * k, accent)
end


local function ecranVol(e, x, y, w, h, complet)
	local k = P.k
	local m = 26 * k
	local mode = e:GetMode()
	local accent = mode == 2 and VERT or BLANC_T

	coins(x + m, y + m, w - 2 * m, h - 2 * m, 46 * k, GRIS_T)


	texte("PSIG  ·  DRONE", P.moyen, x + m + 16 * k, y + m + 12 * k, BLANC_T)
	debutVol[e] = debutVol[e] or CurTime()
	local s = math.floor(CurTime() - debutVol[e])
	if (CurTime() % 1) < 0.6 then
		draw.RoundedBox(6 * k, x + m + 16 * k, y + m + 48 * k, 12 * k, 12 * k, ROUGE)
	end
	texte(fmt("rec", s, F.rec), P.petit, x + m + 36 * k, y + m + 44 * k, BLANC_T)


	local b = math.floor(e:GetBatterie() + 0.5)
	local cb = b <= D.batterieAlerte and ROUGE or BLANC_T
	local bx, by = x + w - m - 16 * k, y + m + 12 * k
	texte(fmt("bat", b, F.pct), P.moyen, bx, by, cb, TEXT_ALIGN_RIGHT)
	local lx = bx - 110 * k
	surface.SetDrawColor(cb)
	surface.DrawOutlinedRect(lx, by + 5 * k, 30 * k, 14 * k, 1)
	surface.DrawRect(lx + 30 * k, by + 9 * k, 3 * k, 6 * k)
	surface.DrawRect(lx + 2 * k, by + 7 * k, math.max(0, 26 * k * b / 100), 10 * k)
	local liaison = e:GetLiaison()
	local barres = liaison == 1 and 4 or liaison == 2 and 2 or 0
	for i = 1, 4 do
		surface.SetDrawColor(i <= barres and (liaison == 2 and ORANGE or BLANC_T) or GRIS_T)
		local hh = (4 + i * 4) * k
		surface.DrawRect(lx - 60 * k + i * 8 * k, by + 20 * k - hh, 5 * k, hh)
	end
	texte("RC", P.petit, lx - 62 * k, by + 4 * k, GRIS_T, TEXT_ALIGN_RIGHT)


	local _, ang = e:VueCamera()
	if complet and not IsValid(e:GetCible()) then ang = LocalPlayer():EyeAngles() end
	cap(x + w / 2, y + m + 44 * k, math.min(520 * k, w * 0.4), ang.y)


	local cx, cy = x + w / 2, y + h / 2
	local g, l = 9 * k, 22 * k
	ligne(cx - g - l, cy, cx - g, cy) ligne(cx + g, cy, cx + g + l, cy)
	ligne(cx, cy - g - l, cx, cy - g) ligne(cx, cy + g, cx, cy + g + l)


	local v = e:GetVelocity()
	local hs = math.floor(math.sqrt(v.x * v.x + v.y * v.y) / 52.5 * 10 + 0.5) / 10
	local vs = math.floor(v.z / 52.5 * 10 + 0.5) / 10
	local hsol = math.floor(hauteurSol(e) / 52.5 * 10 + 0.5) / 10
	local pil = e:GetPilote()
	local dist = IsValid(pil) and math.floor(pil:GetPos():Distance(e:GetPos()) / 52.5 + 0.5) or 0
	local gx, gy = x + m + 16 * k, cy - 70 * k
	ligneG(gx, gy, 0, "h", "H", hsol, F.m, accent)
	ligneG(gx, gy, 1, "hs", "HS", hs, F.ms, accent)
	ligneG(gx, gy, 2, "vs", "VS", vs, F.ms, accent)
	ligneG(gx, gy, 3, "d", "D", dist, F.m, accent)


	local dx = x + w - m - 16 * k
	local nomMode = MODES[mode] or "JOUR"
	surface.SetFont(P.moyen)
	local tw, th = surface.GetTextSize(nomMode)
	draw.RoundedBox(4 * k, dx - tw - 20 * k, cy - 74 * k, tw + 20 * k, th + 6 * k, FOND)
	texte(nomMode, P.moyen, dx - 10 * k, cy - 71 * k, mode == 3 and ORANGE or accent, TEXT_ALIGN_RIGHT)
	local zoom = complet and math.floor(75 / Z.fov * 10 + 0.5) / 10 or 1
	texte(fmt("zoom", zoom, F.zoom), P.moyen, dx, cy - 30 * k, accent, TEXT_ALIGN_RIGHT)
	local t = math.floor(-ang.p + 0.5)
	texte(fmt("tang", t, F.tang), P.petit, dx, cy + 6 * k, GRIS_T, TEXT_ALIGN_RIGHT)


	local cible = e:GetCible()
	if IsValid(cible) then
		local centre = cible:WorldSpaceCenter()
		local ecran = complet and centre:ToScreen()
		local ex, ey = cx, cy
		if ecran and ecran.visible then ex, ey = ecran.x, ecran.y end
		local tc = 46 * k
		coins(ex - tc, ey - tc * 1.4, tc * 2, tc * 2.8, 12 * k, ORANGE)
		local dc = math.floor(centre:Distance(e:GetPos()) / 52.5 + 0.5)
		texte(fmt("dc", dc, F.verrou), P.petit, ex, ey + tc * 1.4 + 8 * k, ORANGE,
			TEXT_ALIGN_CENTER)
	end


	local alerte
	if liaison >= 3 then alerte = "LIAISON PERDUE  ·  RETOUR AUTOMATIQUE"
	elseif b <= 0 then alerte = "BATTERIE VIDE  ·  ATTERRISSAGE"
	elseif liaison == 2 then alerte = "LIAISON FAIBLE"
	elseif b <= D.batterieAlerte then alerte = "BATTERIE FAIBLE" end
	if alerte and (CurTime() % 1) < 0.7 then
		texte(alerte, P.alerte, cx, cy + 120 * k, liaison >= 3 and ROUGE or ORANGE, TEXT_ALIGN_CENTER)
	end


	local bas = y + h - m - 18 * k
	if complet then
		texte("ZQSD  déplacer   ·   Espace / Ctrl  monter, descendre   ·   Maj  rapide   ·   Molette  zoom   ·   "
			.. "Clic droit  mode   ·   R  verrou   ·   Clic gauche  lâcher", P.petit, cx, bas, GRIS_T, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_BOTTOM)
	end
	texte(fmt("date", math.floor(os.time() / 30), F.date), P.petit, x + m + 16 * k, bas, GRIS_T, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end


local function hudPilote(e)
	ecranVol(e, 0, 0, ScrW(), ScrH(), true)
end


local function hudTablette(w)
	local k = P.k
	local e = w:GetFlux()
	local L = math.floor(ScrW() * 0.56)
	local H = math.floor(L * 9 / 16)
	local x, y = math.floor((ScrW() - L) / 2), math.floor(ScrH() - H - 70 * k)
	local bord = 14 * k
	if IsValid(e) and not e:GetAbattu() then
		draw.RoundedBox(18 * k, x - bord, y - bord, L + 2 * bord, H + 2 * bord, CADRE)
		if fluxPret then
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(MAT_FLUX)

			local u = (1 - (16 / 9) / 2) / 2
			surface.DrawTexturedRectUV(x, y, L, H, u, 0, 1 - u, 1)
			if e:GetMode() == 2 then
				surface.SetDrawColor(40, 255, 90, 40)
				surface.DrawRect(x, y, L, H)
			elseif e:GetMode() == 3 then
				surface.SetDrawColor(200, 200, 200, 26)
				surface.DrawRect(x, y, L, H)
			end
		else
			surface.SetDrawColor(0, 0, 0, 255)
			surface.DrawRect(x, y, L, H)
			texte("Connexion à l'image…", P.moyen, x + L / 2, y + H / 2, GRIS_T, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		ecranVol(e, x, y, L, H, false)
		texte("Clic  fermer   ·   R  drone suivant", P.petit, ScrW() / 2, y + H + bord + 10 * k, BLANC_T, TEXT_ALIGN_CENTER)
		return
	end

	local lw, lh = 520 * k, 96 * k
	local bx, by = (ScrW() - lw) / 2, ScrH() - lh - 70 * k
	draw.RoundedBox(12 * k, bx, by, lw, lh, FOND)
	local mien = w:GetDrone()
	local p = LocalPlayer()

	local psig = (KvnPolice.EstPSIG and KvnPolice.EstPSIG(p)) or (KvnPolice.EstGIGN and KvnPolice.EstGIGN(p)) or false
	local titre, aide
	if psig and IsValid(mien) then
		titre = fmt("etat", math.floor(mien:GetBatterie()), F.etat)
		aide = "Clic gauche  reprendre les commandes   ·   R  rappeler"
	elseif psig then
		titre = "Drone rangé dans la tablette"
		aide = "Clic gauche  déployer   ·   Clic droit  regarder un autre drone"
	else
		titre = "Tablette de la gendarmerie"
		aide = "Clic  regarder l'image d'un drone en vol"
	end
	texte(titre, P.moyen, bx + 22 * k, by + 18 * k, BLANC_T)
	texte(aide, P.petit, bx + 22 * k, by + 56 * k, GRIS_T)
end

function KvnPolice.DroneHUDTablette(w)
	local e = pilote()
	if e then return hudPilote(e) end
	hudTablette(w)
end

