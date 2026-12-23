-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/35-voix-mode.lua





















local KV = KAVEN.Voix

KAVEN.VoixMode = KAVEN.VoixMode or {}
local VMO = KAVEN.VoixMode

local CONVAR = "kvn_voix_mode_touche"
local cvTouche = CreateClientConVar(CONVAR, tostring(KEY_K), true, false,
	"Touche qui change le mode de la voix : chuchoter, parler, crier (K par defaut)")



function VMO.Touche()
	local v = cvTouche:GetInt()
	return (v and v > 0) and v or KEY_K
end

local function nomTouche(code)
	return string.upper(input.GetKeyName(code) or "K")
end


local function clavierLibre()
	return not (gui.IsGameUIVisible() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()))
end


hook.Add("PlayerButtonDown", "kaven_voix_mode", function(ply, code)
	if code ~= VMO.Touche() or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if ply:InVehicle() or not clavierLibre() then return end
	RunConsoleCommand("kvn_voix_mode", "suivant")
end)






local enfoncee = false
hook.Add("Think", "kaven_voix_mode_vehicule", function()
	local moi = LocalPlayer()
	if not (IsValid(moi) and moi:InVehicle()) then enfoncee = false return end
	local bas = input.IsButtonDown(VMO.Touche())
	if bas and not enfoncee and clavierLibre() then RunConsoleCommand("kvn_voix_mode", "suivant") end
	enfoncee = bas
end)










local COULEURS = { [1] = Color(176, 160, 255), [2] = Color(34, 201, 190), [3] = Color(255, 122, 89) }
local POINTS = 64
local OUVERTURE, TENUE, DUREE = 0.35, 1.4, 2.2
local LARGEUR, HALO = 16, 40
local RELIEF = 0.05
local matAnneau
local anneau
local modeVu
local couleurAnneau, couleurHalo = Color(255, 255, 255), Color(255, 255, 255)

local pts, hauteurs, cosinus, sinus = {}, {}, {}, {}
for i = 0, POINTS do
	local a = i / POINTS * math.pi * 2
	cosinus[i], sinus[i], pts[i], hauteurs[i] = math.cos(a), math.sin(a), Vector(), 0
end
local releve = -1
local tr = { mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector() }

local function materiau()
	if matAnneau then return matAnneau end
	matAnneau = Material("trails/laser")
	if matAnneau:IsError() then matAnneau = Material("sprites/physbeama") end
	return matAnneau
end

local function sortie(t) return 1 - (1 - t) ^ 3 end


local function relever(centre, r)
	for i = 0, POINTS do
		local x, y = centre.x + cosinus[i] * r, centre.y + sinus[i] * r
		tr.start:SetUnpacked(x, y, centre.z + 72)
		tr.endpos:SetUnpacked(x, y, centre.z - 160)
		local res = util.TraceLine(tr)
		hauteurs[i] = (res.Hit and not res.StartSolid) and (res.HitPos.z - centre.z) or 0
	end
end


hook.Add("PostDrawTranslucentRenderables", "kaven_voix_anneau", function(_, skybox)
	if skybox then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local mode = KV.ModeDe(moi)
	if modeVu ~= nil and mode ~= modeVu and moi:Alive() then
		anneau = { t0 = RealTime(), couleur = COULEURS[mode] or COULEURS[2], r = KV.Portee(moi) }
		releve = -1
	end
	modeVu = mode
	if not anneau then return end
	local maintenant = RealTime()
	local t = maintenant - anneau.t0
	if t >= DUREE or not moi:Alive() then anneau = nil return end
	local k = sortie(math.Clamp(t / OUVERTURE, 0, 1))
	local a = t < TENUE and 1 or (1 - (t - TENUE) / (DUREE - TENUE))
	local centre = moi:GetPos()
	local r = anneau.r
	if maintenant - releve >= RELIEF then
		releve = maintenant
		relever(centre, r)
	end
	local rk = r * k
	for i = 0, POINTS do
		pts[i]:SetUnpacked(centre.x + cosinus[i] * rk, centre.y + sinus[i] * rk, centre.z + hauteurs[i] * k + 4)
	end
	local c = anneau.couleur
	couleurHalo.r, couleurHalo.g, couleurHalo.b, couleurHalo.a = c.r, c.g, c.b, 70 * a
	couleurAnneau.r, couleurAnneau.g, couleurAnneau.b, couleurAnneau.a = c.r, c.g, c.b, 255 * a
	render.SetMaterial(materiau())

	render.StartBeam(POINTS + 1)
	for i = 0, POINTS do render.AddBeam(pts[i], HALO, i / POINTS * 8, couleurHalo) end
	render.EndBeam()
	render.StartBeam(POINTS + 1)
	for i = 0, POINTS do render.AddBeam(pts[i], LARGEUR, i / POINTS * 8, couleurAnneau) end
	render.EndBeam()
end)

concommand.Add("kaven_voix_mode_etat", function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local d, m = KV.Portee(moi)
	print(string.format("[KAVEN] ta voix : %s (on commence a t'entendre a %d u, jusqu'a %d u) · touche : %s",
		KV.Modes[KV.ModeDe(moi)].nom, d, d + m, nomTouche(VMO.Touche())))
end, nil, "Le mode de ta voix (chuchoter, parler, crier), sa portee et la touche pour changer")

