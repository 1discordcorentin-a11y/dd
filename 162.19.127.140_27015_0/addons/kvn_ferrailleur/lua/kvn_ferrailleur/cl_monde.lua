-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_monde.lua








KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
F.Monde = F.Monde or {}
local M = F.Monde
local HF = F.Hud

local function hex(s, a) return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255) end
local CRAIE, ALERTE, SAUMON, LAGON, CIEL, AZUR = hex("F4F7F3"), hex("F06A5A"), hex("F8907F"), hex("7FE8DC"), hex("8CC8FF"), hex("3D8BFF")
local CONTOUR, GRIS, GRIS_CLAIR = hex("07111B"), hex("8FA9B0"), hex("B5C3C8")
local ORANGE, ORANGE_VIF = hex("FF9A5C"), hex("FF8A4C")
local FOND = Color(10, 31, 38, 230)



local function losange(x, y, r, c)
	draw.NoTexture()
	surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
	surface.DrawPoly({ { x = x, y = y - r - 3 }, { x = x + r + 3, y = y }, { x = x, y = y + r + 3 }, { x = x - r - 3, y = y } })
	surface.SetDrawColor(c.r, c.g, c.b, 255)
	surface.DrawPoly({ { x = x, y = y - r }, { x = x + r, y = y }, { x = x, y = y + r }, { x = x - r, y = y } })
end


local function pilule(H, k, x, y, mot, couleur, valeur)
	local wm = H.Largeur(mot, "titre", 16) * k
	local wv = valeur and (H.Largeur(valeur, "titre", 16) * k + 8 * k) or 0
	local w, h = wm + wv + 28 * k, 36 * k
	local px, py = x - w / 2, y - h / 2
	draw.RoundedBox(12 * k, px, py, w, h, FOND)
	local base = py + h / 2 + 6 * k
	H.Texte(mot, "titre", 16, px + 14 * k, base, couleur, 0, k)
	if valeur then H.Texte(valeur, "titre", 16, px + 14 * k + wm + 8 * k, base, CRAIE, 0, k) end
end


local function fleche(k, ang, couleur)
	local cx, cy = ScrW() / 2, ScrH() / 2
	local R = 380 * k
	local dx, dy = math.cos(ang), math.sin(ang)
	local x, y = cx + dx * R, cy + dy * R
	local px, py = -dy, dx
	local l, e = 18 * k, 12 * k
	draw.NoTexture()
	surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
	surface.DrawPoly({ { x = x + dx * (l + 4 * k), y = y + dy * (l + 4 * k) }, { x = x + px * (e + 4 * k), y = y + py * (e + 4 * k) },
		{ x = x - px * (e + 4 * k), y = y - py * (e + 4 * k) } })
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 255)
	surface.DrawPoly({ { x = x + dx * l, y = y + dy * l }, { x = x + px * e, y = y + py * e }, { x = x - px * e, y = y - py * e } })
end


local function repere(H, k, pos, mot, couleur, valeur, losangeC)
	local ecran = pos:ToScreen()
	local marge = 60 * k
	local devant = (pos - EyePos()):Dot(EyeAngles():Forward()) > 0
	if devant and ecran.visible and ecran.x > marge and ecran.x < ScrW() - marge and ecran.y > marge and ecran.y < ScrH() - marge then
		losange(ecran.x, ecran.y, 11 * k, losangeC or couleur)
		pilule(H, k, ecran.x, ecran.y - 40 * k, mot, couleur, valeur)
		return
	end
	local dx, dy = ecran.x - ScrW() / 2, ecran.y - ScrH() / 2
	if not devant then dx, dy = -dx, -dy end
	if dx == 0 and dy == 0 then dy = 1 end
	fleche(k, math.atan2(dy, dx), losangeC or couleur)
end


local function cestElle(H, k, veh)
	local mn, mx = veh:OBBMins(), veh:OBBMaxs()
	local oeil, avant = EyePos(), EyeAngles():Forward()
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for i = 0, 7 do
		local c = veh:LocalToWorld(Vector(bit.band(i, 1) > 0 and mx.x or mn.x, bit.band(i, 2) > 0 and mx.y or mn.y,
			bit.band(i, 4) > 0 and mx.z or mn.z))

		if (c - oeil):Dot(avant) <= 1 then return end
		local e = c:ToScreen()
		x0, y0, x1, y1 = math.min(x0, e.x), math.min(y0, e.y), math.max(x1, e.x), math.max(y1, e.y)
	end
	if x1 - x0 < 8 or y1 - y0 < 8 or x1 < 0 or y1 < 0 or x0 > ScrW() or y0 > ScrH() then return end
	local m = 10 * k
	x0, y0, x1, y1 = x0 - m, y0 - m, x1 + m, y1 + m
	local L = math.min(34 * k, (x1 - x0) / 3, (y1 - y0) / 3)
	local ep = math.max(2, math.floor(4 * k + 0.5))
	draw.NoTexture()
	surface.SetDrawColor(ORANGE_VIF.r, ORANGE_VIF.g, ORANGE_VIF.b, 255)
	surface.DrawRect(x0, y0, L, ep) surface.DrawRect(x0, y0, ep, L)
	surface.DrawRect(x1 - L, y0, L, ep) surface.DrawRect(x1 - ep, y0, ep, L)
	surface.DrawRect(x0, y1 - ep, L, ep) surface.DrawRect(x0, y1 - L, ep, L)
	surface.DrawRect(x1 - L, y1 - ep, L, ep) surface.DrawRect(x1 - ep, y1 - L, ep, L)

	local mot = "C'EST ELLE"
	local w = H.Largeur(mot, "titre", 22) * k + 58 * k
	local h = 44 * k
	local x, y = (x0 + x1) / 2 - w / 2, y0 - h - 12 * k
	draw.RoundedBox(14 * k, x, y + 4 * k, w, h, CONTOUR)
	draw.RoundedBox(14 * k, x, y, w, h, CONTOUR)
	draw.RoundedBox(12 * k, x + 3 * k, y + 3 * k, w - 6 * k, h - 6 * k, ORANGE_VIF)
	local mat = HF.Icone and HF.Icone("cible")
	if mat then
		surface.SetMaterial(mat)
		surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
		surface.DrawTexturedRect(x + 14 * k, y + h / 2 - 11 * k, 22 * k, 22 * k)
	end
	H.Texte(mot, "titre", 22, x + 44 * k, y + h / 2 + 8 * k, CONTOUR, 0, k)
end



local broyeurs, broyeursT = {}, 0
local function broyeurProche(moi)
	if broyeursT < RealTime() then
		broyeurs = ents.FindByClass("kvn_broyeur")
		broyeursT = RealTime() + 2
	end
	for _, b in ipairs(broyeurs) do
		if IsValid(b) and b:GetPos():DistToSqr(moi:GetPos()) < 420 * 420 then return b end
	end
end

local function indications(H, moi, c)
	if not H.IndiceContexte or moi:InVehicle() then return end
	if c.broyage then return end
	if (c.phase or 1) == 5 and broyeurProche(moi) then
		H.IndiceContexte("[E] Lancer le broyeur")
		return
	end
	local veh = F.Cible
	if not IsValid(veh) or moi:GetPos():DistToSqr(veh:GetPos()) > 190 * 190 then return end
	if c.traceur == "actif" then
		if c.arrachage then
			H.IndiceContexte("[R] Arracher le traceur · " .. math.max(0, math.ceil((c.arracher or 6) - (CurTime() - c.arrachage))) .. " s")
		else
			H.IndiceContexte("[R] Maintiens : arracher le traceur")
		end
	elseif not c.crochete then
		H.IndiceContexte("[E] Forcer la portière")
	elseif not c.demarre then
		H.IndiceContexte("[E] Monter au volant")
	end
end



function M.Dessiner(H, maintenant)
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local k = H.k
	local c = F.Contrat()
	if c then
		local phase = c.phase or 1
		local veh = F.Cible
		if IsValid(veh) and not moi:InVehicle() and phase <= 4 then
			cestElle(H, k, veh)
		elseif phase <= 2 and F.Signal and F.Signal.centre then
			local S = F.Signal
			local d = moi:GetPos() - S.centre
			d.z = 0
			local pos = S.centre + Vector(0, 0, 40)
			if d:Length() <= S.r then
				repere(H, k, pos, "DANS LA ZONE", LAGON, nil, ORANGE_VIF)
			else
				repere(H, k, pos, "ZONE", ORANGE, F.Metres(d:Length() - S.r), ORANGE_VIF)
			end
		end
		indications(H, moi, c)
	end

	local V = F.Victime
	if V and V.pos then
		if V.perdu and V.perdu < maintenant then
			F.Victime = nil
		else
			local pos = V.pos + Vector(0, 0, 50)
			if V.perdu then
				repere(H, k, pos, "DERNIÈRE POSITION", GRIS_CLAIR, nil, GRIS)
			else
				repere(H, k, pos, "TA VOITURE", SAUMON, F.Metres(moi:GetPos():Distance(V.pos)), ALERTE)
			end
		end
	end

	for id, tr in pairs(F.Traces) do
		if tr.perdu and tr.perdu < maintenant then
			F.Traces[id] = nil
		elseif tr.pos then
			local pos = tr.pos + Vector(0, 0, 50)
			if tr.perdu then
				repere(H, k, pos, "SIGNAL PERDU", GRIS_CLAIR, nil, GRIS)
			else
				repere(H, k, pos, "VOITURE VOLÉE", CIEL, F.Metres(moi:GetPos():Distance(tr.pos)), AZUR)
			end
		end
	end
end

