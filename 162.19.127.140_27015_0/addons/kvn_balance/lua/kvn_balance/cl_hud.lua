-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_hud.lua













KvnBalance = KvnBalance or {}
local K = KvnBalance
K.Hud = K.Hud or {}
local HB = K.Hud

local function hex(s, a) return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255) end
local CRAIE, OR, LAGON, ALERTE = hex("F4F7F3"), hex("FFD166"), hex("7FE8DC"), hex("F06A5A")
local TURQUOISE, CONTOUR, PISTE = hex("22C9BE"), hex("07111B"), hex("05141B")
local FOND = Color(10, 31, 38, 230)
local CRAIE82 = Color(244, 247, 243, 209)

local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local MG = { 16, 10, 16, 30 }
local W, HC = 404, 96

local function outils()
	local H = KvnPolice and KvnPolice.Hud
	if H and H.Sprite and H.Poser and H.FondCarte and H.Texte and H.Largeur then return H end
	return nil
end

local function visible(H)
	if H.EstVisible ~= nil and H.Maintenant and RealTime() - H.Maintenant < 0.5 then return H.EstVisible end
	if not H.Visible then return true end
	local ok, v = pcall(H.Visible)
	return ok and v == true
end

local function mission()
	local M = K.Mission
	if not M or M.aucune then return nil end
	return M
end



local function dessinerCarte(ox, oy, u, d)
	local H = d.H
	H.FondCarte(ox, oy, W * u, HC * u, u, STYLE)

	if H.Boite then H.Boite(ox + 9 * u, oy + 15 * u, 5 * u, (HC - 30) * u, 2.5 * u, TURQUOISE) end
	local wPaie = H.Largeur(d.paie, "titre", 18)
	local place = W - 26 - 16 - wPaie - 12
	local titre = H.Tronquer and H.Tronquer(d.titre, "titre", 18, place) or d.titre
	H.Texte(titre, "titre", 18, ox + 26 * u, oy + 30 * u, CRAIE, 0, u)
	H.Texte(d.paie, "titre", 18, ox + (W - 16) * u, oy + 30 * u, OR, 2, u)
	if H.Cercle then H.Cercle(ox + 30.5 * u, oy + 51 * u, 4.5 * u, d.couleur) end
	local wTemps = d.temps and H.Largeur(d.temps, "titre", 17) or 0
	place = W - 42 - wTemps - 16
	local texte = H.Tronquer and H.Tronquer(d.statut, "fort", 16, place) or d.statut
	H.Texte(texte, "fort", 16, ox + 41 * u, oy + 57 * u, d.couleur, 0, u)
	if d.temps then H.Texte(d.temps, "titre", 17, ox + (W - 16) * u, oy + 57 * u, CRAIE, 2, u) end

	local n = math.max(1, d.n)
	local x0, x1, y, gap = 26, W - 16, 74, 6
	local w = (x1 - x0 - gap * (n - 1)) / n
	for i = 1, n do
		local c = i < d.i and LAGON or (i == d.i and CRAIE or PISTE)
		if H.Boite then
			H.Boite(ox + (x0 + (i - 1) * (w + gap)) * u, oy + y * u, w * u, 5 * u, 2.5 * u, c)
		else
			draw.RoundedBox(2, ox + (x0 + (i - 1) * (w + gap)) * u, oy + y * u, w * u, 5 * u, c)
		end
	end
end

local carteD = {}
local function carte(H)
	local M = mission()
	if not M or M.ferrailleur then return end
	local d = carteD
	d.H = H
	d.titre = M.titre or "Mission"
	d.paie = K.Argent(M.paie or 0)
	local etapes = M.etapes or {}
	d.n = #etapes
	d.i = math.Clamp(M.etape or 1, 1, math.max(1, d.n))
	d.statut = etapes[d.i] or d.titre
	d.couleur = LAGON
	local reste = (M.fin or 0) - CurTime()
	d.temps = M.fin and K.Duree(reste) or nil
	if reste < 60 then d.couleur = ALERTE end
	local cle = d.titre .. "|" .. d.paie .. "|" .. d.statut .. "|" .. (d.temps or "") .. "|" .. d.i .. "|" .. d.n .. "|" .. d.couleur.r
	local k = H.k
	local sp = H.Sprite("balance_carte", cle, 0, W, HC, MG, dessinerCarte, d)
	H.Poser(sp, 40 * k, 128 * k, 1)
end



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

local function distance(m)
	local s = math.floor(m * 0.0254 + 0.5)
	if s >= 1000 then return (string.gsub(string.format("%.1f km", s / 1000), "%.", ",")) end
	return s .. " m"
end

local function repere(H)
	local M = mission()
	local c = M and M.cible
	if not c then return end
	local pos = Vector(c.x, c.y, c.z)
	local e = (c.e or 0) > 0 and Entity(c.e)
	if IsValid(e) then
		local h = e:IsPlayer() and 90 or (e:IsVehicle() and 70 or 30)
		pos = e:GetPos() + Vector(0, 0, h)
	end
	local moi = LocalPlayer()
	local d = moi:GetPos():Distance(pos)

	if M.ferrailleur and d < 600 then return end
	local k = H.k
	local ecran = pos:ToScreen()
	local marge = 60 * k
	local devant = (pos - EyePos()):Dot(EyeAngles():Forward()) > 0
	if devant and ecran.visible and ecran.x > marge and ecran.x < ScrW() - marge and ecran.y > marge and ecran.y < ScrH() - marge then
		losange(ecran.x, ecran.y, 11 * k, LAGON)
		pilule(H, k, ecran.x, ecran.y - 40 * k, c.mot or "ICI", LAGON, distance(d))
		return
	end


	local dx, dy = ecran.x - ScrW() / 2, ecran.y - ScrH() / 2
	if not devant then dx, dy = -dx, -dy end
	local n = math.sqrt(dx * dx + dy * dy)
	if n < 1 then dx, dy, n = 0, 1, 1 end
	dx, dy = dx / n, dy / n
	local hw, hh = ScrW() / 2 - 150 * k, ScrH() / 2 - 190 * k
	local t = math.min(math.abs(dx) > 1e-3 and hw / math.abs(dx) or math.huge, math.abs(dy) > 1e-3 and hh / math.abs(dy) or math.huge)
	pilule(H, k, ScrW() / 2 + dx * t, ScrH() / 2 + dy * t, c.mot or "ICI", LAGON, distance(d))
end



local BLOC, SEP = 98, 3

local function dessinerBas(ox, oy, u, m)
	local H = m.H
	local st = { r = 22, contour = 3, ombre = 6, douceY = 20, douceFlou = 40, douceA = 0.4 }
	H.FondCarte(ox, oy, m.w * u, m.h * u, u, st)
	local ix, iy, ih, ir = ox + 3 * u, oy + 3 * u, (m.h - 6) * u, 19 * u
	if H.Boite and H.BoiteDegrade then
		H.Boite(ix, iy, BLOC * u + ir, ih, ir, TURQUOISE)
		H.BoiteDegrade(ix + BLOC * u, iy, ir + 2 * u, ih, 0, H.C and H.C.fondHaut or Color(27, 69, 83), H.C and H.C.fondBas or Color(21, 58, 70))
		H.Boite(ix + BLOC * u, iy, SEP * u, ih, 0, CONTOUR)
	end

	local cx, cy = ix + BLOC / 2 * u, oy + m.h / 2 * u
	draw.NoTexture()
	for i, dx in ipairs({ -9, 9 }) do
		local x = cx + dx * u
		surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
		draw.RoundedBox(8 * u, x - 7 * u, cy - 17 * u, 14 * u, 14 * u, CONTOUR)
		draw.RoundedBox(10 * u, x - 12 * u, cy + 1 * u, 24 * u, 17 * u, CONTOUR)
	end
	local tx = ix + (BLOC + SEP + 20) * u
	H.Texte(m.titre, "titre", 26, tx, oy + 45 * u, CRAIE, 0, u)
	local x, base = tx, oy + 76 * u
	if m.touche then
		local wl = H.Largeur(m.touche, "titre", 15)
		local kw, kh = (wl + 18) * u, 27 * u
		local ky = base - 20 * u
		if H.Boite then
			H.Boite(x + 2 * u, ky + 3 * u, kw, kh, 8 * u, Color(180, 140, 50))
			H.Boite(x + 2 * u, ky, kw, kh, 8 * u, OR)
		end
		H.Texte(m.touche, "titre", 15, x + 2 * u + kw / 2, ky + 19.5 * u, CONTOUR, 1, u)
		x = x + kw + 10 * u
	end
	H.Texte(m.ligne, "fort", 18, x, base, CRAIE82, 0, u)
end

local basD = {}
local function bas(H)
	local inv = K.Invite
	local M = K.Mission
	local m = basD
	m.H = H
	local frac
	if inv and CurTime() <= inv.fin and not (K.Page and K.Page.Ouvert and K.Page.Ouvert()) then
		local reste = math.max(0, math.ceil(inv.fin - CurTime()))
		m.titre = inv.nom .. " prend une mission"
		m.touche = "E"
		m.ligne = "Rejoindre · " .. reste .. " s"
		frac = math.Clamp((inv.fin - CurTime()) / math.max(1, inv.duree or 15), 0, 1)
	elseif M and M.aucune and M.attente then
		m.titre = "Tu es avec " .. (M.attente.chef or "ton chef")
		m.touche = nil
		m.ligne = "Il choisit la mission. Reste près de La Balance."
	else
		if inv and CurTime() > inv.fin then K.Invite = nil end
		return
	end
	m.w = math.Clamp(math.max(H.Largeur(m.titre, "titre", 26), H.Largeur(m.ligne, "fort", 18) + (m.touche and 40 or 0)) + BLOC + SEP + 50, 520, 900)
	m.h = 100
	local k = H.k
	local cle = m.titre .. "|" .. (m.touche or "") .. "|" .. m.ligne .. "|" .. m.w
	local sp = H.Sprite("balance_bas", cle, 0, m.w, m.h, { 16, 10, 16, 44 }, dessinerBas, m)
	local y0 = 790
	H.Poser(sp, (960 - m.w / 2) * k, y0 * k, 1)
	if frac then
		local bx, by, bw, bh = (960 - m.w / 2 + BLOC + SEP + 20) * k, (y0 + 88) * k, (m.w - BLOC - SEP - 50) * k, math.max(2, 4 * k)
		draw.RoundedBox(bh / 2, bx, by, bw, bh, PISTE)
		if frac > 0 then draw.RoundedBox(bh / 2, bx, by, math.max(bh, bw * frac), bh, LAGON) end
	end
	H.BasVisible = true
	H.BasHaut = 790
end



surface.CreateFont("KvnBal.Repli", { font = "Kaven Texte Fort", size = math.max(14, math.Round(ScrH() / 1080 * 20)), weight = 400, extended = true })
local function repli()
	local M = mission()
	local k = ScrH() / 1080
	if M and not M.ferrailleur then
		local etape = (M.etapes or {})[M.etape or 1] or ""
		draw.RoundedBox(12, 40 * k, 128 * k, W * k, 64 * k, Color(15, 42, 51, 235))
		draw.SimpleText((M.titre or "") .. " · " .. K.Argent(M.paie or 0), "KvnBal.Repli", 54 * k, 142 * k, CRAIE)
		draw.SimpleText(etape .. " · " .. K.Duree((M.fin or 0) - CurTime()), "KvnBal.Repli", 54 * k, 166 * k, LAGON)
	end
	local inv = K.Invite
	if inv and CurTime() <= inv.fin then
		draw.SimpleText(inv.nom .. " prend une mission · E : rejoindre (" .. math.ceil(inv.fin - CurTime()) .. " s)", "KvnBal.Repli",
			ScrW() / 2, 820 * k, CRAIE, TEXT_ALIGN_CENTER)
	end
end



local function aDessiner()
	if mission() then return true end
	if K.Invite then return true end
	if K.Mission and K.Mission.attente then return true end
	return false
end

local erreurs = {}
local function erreur(nom, err)
	if (erreurs[nom] or 0) > RealTime() then return end
	erreurs[nom] = RealTime() + 10
	ErrorNoHalt("[Kaven Balance] HUD (" .. nom .. ") : " .. tostring(err) .. "\n")
end

local actif, retrait = false, false
local function dessiner()
	local H = outils()

	if K.Camera and K.Camera.Active and K.Camera.Active() then

	elseif not H then
		repli()
	elseif visible(H) then
		render.PushFilterMag(TEXFILTER.LINEAR)
		render.PushFilterMin(TEXFILTER.LINEAR)

		local ok, err = true, nil
		if not (K.Page and K.Page.SuiviActif and K.Page.SuiviActif()) then
			ok, err = pcall(carte, H)
			if not ok then erreur("carte", err) end
		end
		ok, err = pcall(repere, H)
		if not ok then erreur("repere", err) end
		ok, err = pcall(bas, H)
		if not ok then erreur("bas", err) end
		render.PopFilterMin()
		render.PopFilterMag()
	end
	if not aDessiner() and not retrait then
		retrait = true
		timer.Simple(0, function()
			retrait = false
			HB.MajCrochet()
		end)
	end
end

function HB.MajCrochet()
	local b = aDessiner()
	if b == actif then return end
	actif = b
	if b then
		hook.Add("HUDPaint", "KvnBalance_HUD", dessiner)
	else
		hook.Remove("HUDPaint", "KvnBalance_HUD")
	end
end

if K.Mission and not K.Mission.aucune then timer.Simple(0, HB.MajCrochet) end

