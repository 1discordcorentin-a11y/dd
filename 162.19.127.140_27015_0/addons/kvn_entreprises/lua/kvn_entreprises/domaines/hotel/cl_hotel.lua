-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/hotel/cl_hotel.lua












KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Hotel = E.Hotel or {}
local HO = E.Hotel
local CM = E.Commandes

local CROCHETS = { { "PostDrawTranslucentRenderables", "KvnEnt_Hot" }, { "DrawOverlay", "KvnEnt_Hot" }, { "Think", "KvnEnt_Hot" },
	{ "PostDrawOpaqueRenderables", "KvnEnt_HotChariot" }, { "EntityNetworkedVarChanged", "KvnEnt_HotChariot" },
	{ "Think", "KvnEnt_HotOffice" } }
for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
if HO.cl then
	for _, m in pairs(HO.cl.csm or {}) do if IsValid(m) then m:Remove() end end
	for _, x in ipairs(HO.cl.emetteurs or {}) do if x.em then x.em:Finish() end end
end
HO.cl = { decors = {}, emetteurs = {}, pourboires = {}, csm = {}, pousseurs = {} }
local S = HO.cl
local floor, max, Clamp = math.floor, math.max, math.Clamp



local COUL = {
	fond = Color(15, 42, 51, 232), fondP = Color(15, 42, 51, 150), creme = Color(244, 240, 230), creme66 = Color(244, 240, 230, 168),
	creme46 = Color(244, 240, 230, 117), or_ = Color(245, 195, 74), sarcelle = Color(34, 201, 190), sarcelleP = Color(34, 201, 190, 60),
	jaune = Color(255, 209, 102), corail = Color(240, 106, 90), vert = Color(120, 220, 120), vertP = Color(120, 220, 120, 70),
	papier = Color(248, 245, 236), encre = Color(38, 40, 46), encre66 = Color(38, 40, 46, 150), laiton = Color(196, 160, 92),
	noir = Color(0, 0, 0, 255), ombre = Color(0, 0, 0, 200), blanc = Color(255, 255, 255), argent = Color(206, 208, 212),
}
HO.COUL = COUL
local POL = { gros = "KvnEnt.HotS.Gros", moyen = "KvnEnt.HotS.Moyen", petit = "KvnEnt.HotS.Petit", ticket = "KvnEnt.HotS.Ticket",
	ticketT = "KvnEnt.HotS.TicketT", sol = "KvnEnt.HotS.Sol", or_ = "KvnEnt.HotS.Or" }
HO.POL = POL
surface.CreateFont(POL.gros, { font = "Kaven Texte Fort", size = 56, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.moyen, { font = "Kaven Texte Fort", size = 32, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.petit, { font = "Kaven Texte Moyen", size = 26, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.ticket, { font = "Kaven Texte Moyen", size = 30, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.ticketT, { font = "Kaven Texte Fort", size = 34, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.sol, { font = "Kaven Texte Fort", size = 72, weight = 500, antialias = true, extended = true })
surface.CreateFont(POL.or_, { font = "Kaven Texte Fort", size = 48, weight = 500, antialias = true, extended = true })

local MAT_LUEUR = Material("sprites/light_glow02_add")
local MAT_BLANC = Material("models/debug/debugwhite")
local ANG, POS, POS2, HAUT = Angle(), Vector(), Vector(), Vector(0, 0, 1)
local VUE = 700 * 700
local LITS = { "1 lit", "2 lits", "Lit double", "Grand lit" }
local LITS_LONG = { "lit simple", "lits jumeaux", "lit double", "lit king size" }




local function mur(pos, lacet, echelle)
	ANG:SetUnpacked(0, lacet + 90, 90)
	cam.Start3D2D(pos, ANG, echelle)
end


local function face(pos, echelle)
	ANG:SetUnpacked(0, EyeAngles().y - 90, 90)
	cam.Start3D2D(pos, ANG, echelle)
end

local function texteOmbre(t, police, x, y, c, ax, ay)
	draw.SimpleText(t, police, x + 2, y + 2, COUL.ombre, ax, ay)
	draw.SimpleText(t, police, x, y, c, ax, ay)
end


local function coche(x, y, t, c)
	surface.SetDrawColor(c)
	for i = 0, 2 do
		surface.DrawLine(x, y + t * 0.5 + i, x + t * 0.35, y + t * 0.85 + i)
		surface.DrawLine(x + t * 0.35, y + t * 0.85 + i, x + t, y + t * 0.1 + i)
	end
end



local D = HO.DECOR or {}
local DESSIN = {}





local ECH_CARTE, ECH_CARTE_VISEE = 0.07, 0.05
DESSIN[D.CLE or 1] = function(d, vise)
	local libre = bit.band(d.a, 8) ~= 0
	local mer, suite, rotonde = bit.band(d.a, 1) ~= 0, bit.band(d.a, 2) ~= 0, bit.band(d.a, 4) ~= 0

	if bit.band(d.a, 16) ~= 0 then
		POS:Set(d.pos)
		local f = math.rad(d.lacet)
		POS.x, POS.y = POS.x + math.cos(f) * 0.6, POS.y + math.sin(f) * 0.6
		mur(POS, d.lacet, ECH_CARTE)
			draw.RoundedBox(10, -70, -24, 140, 86, COUL.fondP)
			draw.SimpleText(d.texte, POL.moyen, 0, -2, COUL.creme46, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Direction", POL.petit, 0, 36, COUL.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
		return
	end
	if not d.lignes then
		d.ligne2 = (mer and "Mer" or "Jardin") .. " · " .. (LITS[d.b] or "")
		local etage = math.floor((tonumber(d.texte) or 0) / 100)
		local l = { "Vue " .. (mer and "mer" or "jardin"), LITS_LONG[d.b] or "", (etage == 1 and "1er" or (etage .. "e")) .. " étage" }
		if suite then l[#l + 1] = "Suite" end
		if rotonde then l[#l + 1] = "Rotonde" end
		d.lignes = table.concat(l, " · ")


		d.ligne3 = (etage == 1 and "1er" or (etage .. "e")) .. " étage" .. (suite and " · Suite" or (rotonde and " · Rotonde" or ""))
		d.titre = "Chambre " .. d.texte
	end
	POS:Set(d.pos)
	local f = math.rad(d.lacet)
	POS.x, POS.y = POS.x + math.cos(f) * 0.6, POS.y + math.sin(f) * 0.6
	if vise and libre then
		mur(POS, d.lacet, ECH_CARTE_VISEE)
		surface.SetFont(POL.moyen)
		local w = max(260, (surface.GetTextSize(d.lignes)) + 48)
		draw.RoundedBox(14, -w / 2, -200, w, 130, COUL.fond)
		draw.RoundedBox(2, -w / 2 + 16, -198, w - 32, 3, COUL.jaune)
		draw.SimpleText(d.titre, POL.moyen, 0, -160, COUL.jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(d.lignes, POL.moyen, 0, -110, COUL.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
	if not d.w then
		surface.SetFont(POL.petit)
		d.w = max(140, (surface.GetTextSize(d.ligne2)) + 28, (surface.GetTextSize(d.ligne3)) + 28)
	end
	mur(POS, d.lacet, ECH_CARTE)
		draw.RoundedBox(10, -d.w / 2, -24, d.w, (libre and d.ligne3 ~= "") and 116 or 86, libre and COUL.fond or COUL.fondP)
		draw.SimpleText(d.texte, POL.moyen, 0, -2, libre and (vise and COUL.jaune or COUL.or_) or COUL.creme46, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(libre and d.ligne2 or "Occupée", POL.petit, 0, 36, libre and COUL.creme or COUL.creme46, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if libre and d.ligne3 ~= "" then draw.SimpleText(d.ligne3, POL.petit, 0, 68, COUL.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	cam.End3D2D()
end


DESSIN[D.TICKET or 2] = function(d)
	if not d.lignes then d.lignes = {} for l in string.gmatch(d.sous .. "|", "([^|]*)|") do if l ~= "" then d.lignes[#d.lignes + 1] = l end end end
	local n = #d.lignes

	local dnd = bit.band(d.b, 2) ~= 0
	local h = 96 + n * 46 + (dnd and 50 or 0)
	mur(d.pos, d.lacet, 0.045)
		draw.RoundedBox(4, -150, 0, 300, h, COUL.papier)
		if dnd then
			draw.SimpleText("NE PAS DÉRANGER", POL.ticket, 0, h - 52, COUL.corail, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Plateau à la porte", POL.petit, 0, h - 22, COUL.corail, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText("ROOM SERVICE", POL.petit, 0, 22, COUL.encre66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(d.texte, POL.ticketT, 0, 56, COUL.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(COUL.encre66)
		surface.DrawRect(-130, 80, 260, 1)
		for i, l in ipairs(d.lignes) do
			local fait = bit.band(d.a, 2 ^ (i - 1)) ~= 0
			local y = 84 + (i - 1) * 46
			local allergie = bit.band(d.b, 1) ~= 0 and string.find(l, "noix", 1, true)
			if fait then coche(-126, y + 10, 22, COUL.sarcelle) else
				surface.SetDrawColor(COUL.encre66)
				surface.DrawOutlinedRect(-126, y + 10, 22, 22)
			end
			draw.SimpleText(l, POL.ticket, -92, y + 21, allergie and COUL.corail or (fait and COUL.encre66 or COUL.encre), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end


DESSIN[D.ASCENSEUR or 3] = function(d)
	POS:Set(d.pos)
	POS.z = POS.z + 14
	local f = math.rad(d.lacet)
	POS.x, POS.y = POS.x + math.cos(f) * 1, POS.y + math.sin(f) * 1
	mur(POS, d.lacet, 0.04)
		draw.RoundedBox(10, -150, -46, 300, 92, COUL.fond)
		draw.RoundedBox(2, -134, -44, 268, 3, COUL.laiton)
		draw.SimpleText("ASCENSEUR DE SERVICE", POL.petit, 0, -12, COUL.laiton, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(d.a == 0 and "Rez-de-chaussée" or (d.a == 1 and "1er étage" or (d.a .. "e étage")), POL.petit, 0, 20, COUL.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end


DESSIN[D.PORTE or 4] = function(d)
	POS:Set(d.pos)
	render.SetMaterial(MAT_LUEUR)
	render.DrawSprite(POS, 34, 22, COUL.sarcelleP)
	local f = math.rad(d.lacet)
	POS.x, POS.y = POS.x + math.cos(f) * 0.8, POS.y + math.sin(f) * 0.8
	mur(POS, d.lacet, 0.05)
		draw.RoundedBox(12, -90, -44, 180, 88, COUL.fond)
		draw.RoundedBox(2, -74, -42, 148, 3, COUL.sarcelle)
		draw.SimpleText(d.texte, POL.gros, 0, 2, COUL.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()

	if bit.band(d.b, 1) ~= 0 then
		POS.z = POS.z - 8.5
		mur(POS, d.lacet, 0.05)
			draw.RoundedBox(10, -130, -30, 260, 60, COUL.corail)
			draw.SimpleText("NE PAS DÉRANGER", POL.petit, 0, 0, COUL.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


local function voitureSur(d)
	local best, bd
	for _, v in ipairs(ents.FindInSphere(d.pos, 220)) do
		if IsValid(v) and v:IsVehicle() then
			local dd = v:GetPos():DistToSqr(d.pos)
			if not bd or dd < bd then best, bd = v, dd end
		end
	end
	return best
end

DESSIN[D.PLACE or 5] = function(d)
	local now = RealTime()
	if not d.t or now - d.t > 0.2 then
		d.t = now
		d.veh = voitureSur(d)
		d.etat, d.raison = 0, ""
		local K = KvnEntreprises.Config.Hotel.jeu.exigeant
		if IsValid(d.veh) then
			local lacetClasse = KvnEntreprises.Config.Modeles.hotel.voiturier.lacet_classe or -90
			local ok, dist, ang = HO.Garee(d.veh:GetPos(), d.veh:GetAngles().y - lacetClasse, { pos = d.pos, lacet = d.lacet }, K.rayon_place, K.angle_place)
			if dist < d.a * 4 then
				d.etat = ok and 2 or 1
				d.raison = ok and (IsValid(d.veh:GetDriver()) and "Parfait : descends" or "Garée") or
					(ang > K.angle_place and "Redresse-la" or "Avance au centre")
			end
		end
	end
	local L, l = d.a * 4, d.b * 4
	local c = d.etat == 2 and COUL.vert or (d.etat == 1 and COUL.jaune or COUL.sarcelle)
	render.SetMaterial(MAT_BLANC)
	local f = math.rad(d.lacet)
	local fx, fy = math.cos(f), math.sin(f)
	local rx, ry = math.sin(f), -math.cos(f)
	local z = d.pos.z + 1.5

	POS:SetUnpacked(d.pos.x + rx * l / 2, d.pos.y + ry * l / 2, z) render.DrawQuadEasy(POS, HAUT, 4, L, c, d.lacet + 90)
	POS:SetUnpacked(d.pos.x - rx * l / 2, d.pos.y - ry * l / 2, z) render.DrawQuadEasy(POS, HAUT, 4, L, c, d.lacet + 90)
	POS:SetUnpacked(d.pos.x + fx * L / 2, d.pos.y + fy * L / 2, z) render.DrawQuadEasy(POS, HAUT, l, 4, c, d.lacet + 90)
	POS:SetUnpacked(d.pos.x - fx * L / 2, d.pos.y - fy * L / 2, z) render.DrawQuadEasy(POS, HAUT, l, 4, c, d.lacet + 90)

	POS:SetUnpacked(d.pos.x - fx * (L / 2 - 30), d.pos.y - fy * (L / 2 - 30), z + 0.2)
	ANG:SetUnpacked(0, d.lacet - 90, 0)
	cam.Start3D2D(POS, ANG, 0.25)
		draw.SimpleText(d.texte, POL.sol, 0, 0, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
	if d.etat > 0 then
		POS2:SetUnpacked(d.pos.x, d.pos.y, d.pos.z + 92)
		face(POS2, 0.08)
			surface.SetFont(POL.moyen)
			local w = surface.GetTextSize(d.raison)
			draw.RoundedBox(14, -w / 2 - 24, -28, w + 48, 56, COUL.fond)
			draw.SimpleText(d.raison, POL.moyen, 0, 0, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


DESSIN[D.ETIQUETTE or 7] = function(d)
	if EyePos():DistToSqr(d.pos) > 260 * 260 then return end

	face(d.pos, 0.042)
		surface.SetFont(POL.petit)
		local w = surface.GetTextSize(d.texte)
		draw.RoundedBox(10, -w / 2 - 16, -20, w + 32, 40, COUL.fond)
		draw.SimpleText(d.texte, POL.petit, 0, 0, COUL.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end



DESSIN[D.INFOS or 9] = function(d)
	if not d.lignes then
		d.lignes = {}
		for l in string.gmatch((d.sous or "") .. "|", "([^|]*)|") do if l ~= "" then d.lignes[#d.lignes + 1] = l end end
		surface.SetFont(POL.petit)
		local w = 0
		for _, l in ipairs(d.lignes) do w = max(w, (surface.GetTextSize(l))) end
		d.w = max(300, w + 48)
	end
	local h = 70 + #d.lignes * 36
	mur(d.pos, d.lacet, 0.045)
		draw.RoundedBox(10, -d.w / 2, -h, d.w, h, COUL.fond)
		draw.RoundedBox(2, -d.w / 2 + 16, -h + 2, d.w - 32, 3, COUL.laiton)
		draw.SimpleText(d.texte, POL.petit, 0, -h + 32, COUL.laiton, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		for i, l in ipairs(d.lignes) do
			draw.SimpleText(l, POL.petit, -d.w / 2 + 24, -h + 46 + i * 36 - 18, COUL.creme, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end




DESSIN[D.PLATEAU or 10] = function(d)
	ANG:SetUnpacked(0, d.lacet, 0)
	POS:Set(d.pos)
	POS.z = POS.z + 0.25
	cam.Start3D2D(POS, ANG, 0.1)
		draw.RoundedBox(60, -90, -65, 180, 130, COUL.laiton)
		draw.RoundedBox(52, -82, -57, 164, 114, COUL.argent)
	cam.End3D2D()
end


DESSIN[D.REGISTRE or 8] = function(d)
	POS:Set(d.pos)
	POS.z = POS.z + 13
	face(POS, 0.04)
		draw.RoundedBox(10, -170, -30, 340, 60, COUL.fond)
		draw.SimpleText(d.texte, POL.petit, 0, -8, COUL.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(d.sous, POL.petit, 0, 16, COUL.creme66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end



local MAT_VAPEUR = "particle/smokesprites_0001"
local function emettre(x, now)
	if not x.em then return end
	if now >= x.prochain then
		x.prochain = now + (x.force == 3 and 0.12 or (x.force == 2 and 0.05 or 0.09))
		local p = x.em:Add(x.force == 3 and "sprites/light_glow02_add" or MAT_VAPEUR, x.pos)
		if p then
			if x.force == 3 then
				p:SetDieTime(0.25) p:SetStartAlpha(220) p:SetEndAlpha(0) p:SetStartSize(2.2) p:SetEndSize(1)
				p:SetColor(255, 170, 60) p:SetVelocity(Vector(0, 0, 6))
			else
				p:SetDieTime(1.4) p:SetStartAlpha(x.force == 2 and 70 or 40) p:SetEndAlpha(0) p:SetStartSize(2) p:SetEndSize(x.force == 2 and 12 or 7)
				p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.6, 0.6)) p:SetColor(245, 245, 245)
				p:SetVelocity(Vector(math.Rand(-2, 2), math.Rand(-2, 2), math.Rand(8, 14))) p:SetAirResistance(20)
			end
		end
	end
end

local function penser()
	local now = RealTime()
	for i = #S.emetteurs, 1, -1 do
		local x = S.emetteurs[i]
		if now >= x.fin then
			if x.em then x.em:Finish() end
			table.remove(S.emetteurs, i)
		elseif EyePos():DistToSqr(x.pos) < 800 * 800 then
			emettre(x, now)
		end
	end
	if #S.emetteurs == 0 then hook.Remove("Think", "KvnEnt_Hot") end
end

local function vapeur(pos, duree, force)
	for i = #S.emetteurs, 1, -1 do
		local x = S.emetteurs[i]
		if x.pos:DistToSqr(pos) < 16 * 16 and x.force == force then
			if x.em then x.em:Finish() end
			table.remove(S.emetteurs, i)
		end
	end
	if duree > 0 then
		S.emetteurs[#S.emetteurs + 1] = { pos = pos, fin = RealTime() + duree, force = force, prochain = 0, em = ParticleEmitter(pos) }
		hook.Add("Think", "KvnEnt_Hot", penser)
	end
end
HO.VapeurCl = vapeur

local function dessinerPourboires(now)
	for i = #S.pourboires, 1, -1 do
		local x = S.pourboires[i]
		local p = (now - x.t) / 1.6
		if p >= 1 then table.remove(S.pourboires, i) else
			local a = p < 0.15 and p / 0.15 or (p > 0.7 and (1 - p) / 0.3 or 1)
			POS:SetUnpacked(x.pos.x, x.pos.y, x.pos.z + p * 18)
			render.SetMaterial(MAT_LUEUR)
			for k = 1, 6 do
				local ang = k * 1.047 + now * 2
				POS2:SetUnpacked(POS.x + math.cos(ang) * 9, POS.y + math.sin(ang) * 9, POS.z + math.sin(now * 5 + k) * 2)
				render.DrawSprite(POS2, 4, 4, COUL.or_)
			end
			face(POS, 0.07)
				surface.SetAlphaMultiplier(a)
				texteOmbre(x.texte, POL.or_, 0, 0, COUL.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetAlphaMultiplier(1)
			cam.End3D2D()
		end
	end
end



local function cleVisee()
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end
	local o, dir = ply:EyePos(), ply:GetAimVector()
	local best, bt
	for _, d in ipairs(S.decors) do
		if d.g == D.CLE then
			local ok, t = CM.Viser(o, dir, d.pos, 7, 110)
			if ok and (not bt or t < bt) then best, bt = d, t end
		end
	end
	return best
end

local function monde(profondeur, ciel)
	if ciel then return end
	local now = RealTime()
	if #S.decors > 0 then
		local vise = cleVisee()
		local eye = EyePos()
		for _, d in ipairs(S.decors) do
			local f = DESSIN[d.g]
			if f and (d.g == D.PLACE or eye:DistToSqr(d.pos) < VUE) then f(d, d == vise) end
		end
	end
	if #S.pourboires > 0 then dessinerPourboires(now) end
	if #S.decors == 0 and #S.pourboires == 0 then hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Hot") end
end

local function rafraichir()
	if #S.decors > 0 or #S.pourboires > 0 then hook.Add("PostDrawTranslucentRenderables", "KvnEnt_Hot", monde)
	else hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Hot") end
end



local function fondu()
	local f = S.fondu
	if not f then hook.Remove("DrawOverlay", "KvnEnt_Hot") return end
	local t = RealTime() - f.t0

	local moi = LocalPlayer()
	if t >= f.duree or (IsValid(moi) and not moi:Alive()) then S.fondu = nil hook.Remove("DrawOverlay", "KvnEnt_Hot") return end
	local a
	if t < f.noir then a = t / f.noir
	elseif t > f.duree - 0.35 then a = (f.duree - t) / 0.35
	else a = 1 end
	surface.SetDrawColor(0, 0, 0, floor(Clamp(a, 0, 1) * 255))
	surface.DrawRect(0, 0, ScrW(), ScrH())
end



local LECT = {}
LECT[HO.OP.SCENE] = function()
	local id = net.ReadUInt(16)
	local n = net.ReadUInt(5)
	local l = {}
	for i = 1, n do
		l[i] = { g = net.ReadUInt(4), pos = net.ReadVector(), lacet = net.ReadFloat(), texte = net.ReadString(), sous = net.ReadString(),
			a = net.ReadUInt(8), b = net.ReadUInt(8), ent = net.ReadUInt(13) }
	end
	S.id = id
	S.decors = l
end
LECT[HO.OP.FONDU] = function()
	local duree, noir = net.ReadFloat(), net.ReadFloat()
	S.fondu = { t0 = RealTime(), duree = duree, noir = noir }
	hook.Add("DrawOverlay", "KvnEnt_Hot", fondu)
end
LECT[HO.OP.VAPEUR] = function()
	local pos, duree, force = net.ReadVector(), net.ReadFloat(), net.ReadUInt(2)
	vapeur(pos, duree, force)
end
LECT[HO.OP.POURBOIRE] = function()
	local pos, texte = net.ReadVector(), net.ReadString()
	S.pourboires[#S.pourboires + 1] = { pos = pos, texte = texte, t = RealTime() }
end
LECT[HO.OP.DISCOURS] = function()
	local nom, theme, phrase, ok = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadBool()
	if chat and chat.AddText then
		chat.AddText(COUL.or_, "[" .. theme .. "] ", COUL.creme, nom .. " : ", COUL.blanc, "« " .. phrase .. " »")
		chat.AddText(COUL.creme66, ok and "La salle applaudit." or "Quelques applaudissements polis.")
	end
end
LECT[HO.OP.VIDE] = function()
	S.decors = {}
	S.fondu = nil
	hook.Remove("DrawOverlay", "KvnEnt_Hot")
	for _, x in ipairs(S.emetteurs) do if x.em then x.em:Finish() end end
	S.emetteurs = {}
	hook.Remove("Think", "KvnEnt_Hot")
end

net.Receive(HO.NET, function()
	local op = net.ReadUInt(3)
	local f = LECT[op]
	if f then f() end
	rafraichir()
end)





local function csm(cle, liste)
	local m = S.csm[cle]
	if not IsValid(m) then
		m = ClientsideModel(E.Modele(liste, true), RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		S.csm[cle] = m
	end
	return m
end

local CHA = Angle()



HO.CHARIOT_VUE = { devant = 44, devant_moi = 58, droite_moi = 14 }
local function dessinerChariots()
	local M = KvnEntreprises.Config.Modeles.hotel
	local moi = LocalPlayer()
	for p, n in pairs(S.pousseurs) do


		if not IsValid(p) then S.pousseurs[p] = nil

		elseif p:Alive() and EyePos():DistToSqr(p:GetPos()) < 1500 * 1500 and not (HO.Cache and HO.Cache(moi, p)) then
			local y = p:EyeAngles().y
			local r = math.rad(y)
			local base = p:GetPos()
			local premiere = p == moi and not (isfunction(p.ShouldDrawLocalPlayer) and p:ShouldDrawLocalPlayer())
			local devant = premiere and HO.CHARIOT_VUE.devant_moi or HO.CHARIOT_VUE.devant
			local dr = premiere and HO.CHARIOT_VUE.droite_moi or 0
			POS:SetUnpacked(base.x + math.cos(r) * devant + math.sin(r) * dr, base.y + math.sin(r) * devant - math.cos(r) * dr, base.z)
			CHA:SetUnpacked(0, y + 90, 0)
			local c = csm("chariot", M.chariot)
			if IsValid(c) then c:SetPos(POS) c:SetAngles(CHA) c:SetupBones() c:DrawModel() end
			local tripo = IsValid(c) and c:GetModel() == M.chariot[1]
			local v = csm(n > 10 and "plateau" or "valise", n > 10 and M.plateau or M.valise)
			if IsValid(v) then
				local k = n > 10 and n - 10 or n
				for i = 1, k do
					local lat, av, z = HO.PlaceValise(i, tripo)
					local a = math.rad(y + 90)
					POS2:SetUnpacked(POS.x + math.sin(a) * lat + math.cos(a) * av, POS.y - math.cos(a) * lat + math.sin(a) * av, POS.z + z)
					v:SetPos(POS2)
					v:SetAngles(CHA)
					v:SetSkin(n > 10 and 0 or (i - 1) % 3)
					v:SetupBones()
					v:DrawModel()
				end
			end
		end
	end
	if not next(S.pousseurs) then hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_HotChariot") end
end

hook.Add("EntityNetworkedVarChanged", "KvnEnt_HotChariot", function(ent, nom, _, nouveau)
	if nom ~= "kvn_hot_chariot" or not IsValid(ent) or not ent:IsPlayer() then return end
	S.pousseurs[ent] = (tonumber(nouveau) or 0) > 0 and tonumber(nouveau) or nil
	if next(S.pousseurs) then hook.Add("PostDrawOpaqueRenderables", "KvnEnt_HotChariot", dessinerChariots)
	else hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_HotChariot") end
end)

for _, p in ipairs(player.GetAll()) do
	local n = p.GetNW2Int and p:GetNW2Int("kvn_hot_chariot", 0) or 0
	if n > 0 then S.pousseurs[p] = n end
end
if next(S.pousseurs) then hook.Add("PostDrawOpaqueRenderables", "KvnEnt_HotChariot", dessinerChariots) end







local CARTES_CH = {}
function HO.CartePorte(e)
	if not (IsValid(e) and isfunction(e.GetPos)) then return nil end
	if isfunction(e.isDoor) and not e:isDoor() then return nil end
	local ch = HO.ChambreClientePres(isfunction(e.WorldSpaceCenter) and e:WorldSpaceCenter() or e:GetPos(), 48)
	if not ch then return nil end
	if CM and CM.cl and CM.cl.m then return false end
	local d = CARTES_CH[ch.numero]
	if not d then
		d = { accent = COUL.laiton, etiquette = "Client du palace", titre = "Chambre " .. ch.numero,
			lignes = { "Hôtel Castelmar : un client y loge" } }
		CARTES_CH[ch.numero] = d
	end
	return d
end
if E.Instances then
	E.Instances.CartesPortes = E.Instances.CartesPortes or {}
	E.Instances.CartesPortes.hotel = HO.CartePorte
end









HO.OFFICE = { x0 = 7944, y0 = -6636, x1 = 8012, y1 = -6508, lumiere = Vector(7978, -6572, 0), haut = 92 }
HO.LAQUE = {
	["models/props_wasteland/kitchen_shelf001a.mdl"] = { mat = "models/debug/debugwhite", coul = Color(236, 236, 232) },
	["models/props_c17/furnituredrawer002a.mdl"] = { mat = "models/debug/debugwhite", coul = Color(244, 242, 236) },
	["models/props_c17/furnituredrawer001a.mdl"] = { mat = "models/debug/debugwhite", coul = Color(244, 242, 236) },
}
local OF = HO.OFFICE
local function dansOffice(p) return p.x >= OF.x0 and p.x <= OF.x1 and p.y >= OF.y0 and p.y <= OF.y1 end
HO.DansOffice = dansOffice


function HO.LaquerOffice()
	local objets = CM and CM.cl and CM.cl.objets
	if not objets then return 0 end
	local n = 0
	for _, o in pairs(objets) do
		local l = HO.LAQUE[o.modele]
		local c = o.csm
		if l and IsValid(c) and dansOffice(c:GetPos()) then
			if o.kvnLaque ~= c then c:SetMaterial(l.mat) o.kvnLaque = c end
			c:SetColor(l.coul)
			n = n + 1
		end
	end
	return n
end

local LUMIERE = Vector()
local function eclairer()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local p = ply:GetPos()
	if not dansOffice(p) then hook.Remove("Think", "KvnEnt_HotOffice") return end
	HO.LaquerOffice()
	local etage = HO.EtageDe and HO.EtageDe(p.z) or 0
	local z = (E.Config.Hotel.etages[etage] or E.Config.Hotel.etages[0])
	LUMIERE:SetUnpacked(OF.lumiere.x, OF.lumiere.y, z + OF.haut)
	local d = DynamicLight(53190)
	if d then
		d.pos = LUMIERE
		d.r, d.g, d.b = 255, 236, 205
		d.brightness = 1.4
		d.decay = 600
		d.size = 230
		d.dietime = CurTime() + 0.2
	end
end


timer.Create("KvnEnt_HotOffice", 0.5, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if dansOffice(ply:GetPos()) then hook.Add("Think", "KvnEnt_HotOffice", eclairer) end
end)

