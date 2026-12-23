-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/58e-kristaux-staff.lua













local KS = KAVEN.KristauxStaff
local N = KAVEN.Net
local CH = KAVEN.Charte
if not (KS and N) then return end

local ENCRE = Color(15, 42, 51)
local CONTOUR = Color(6, 24, 30)
local OMBRE = Color(6, 24, 30, 140)
local CREUX = Color(7, 17, 27)
local OR, LAGON, CRAIE, FAIBLE = CH.Etincelle, Color(127, 232, 220), CH.Craie, CH.CraieFaible
local PAUSE = Color(255, 159, 67)

local etat, recu, eclat = nil, 0, nil

N.Recevoir("kvn.staff.kristaux", function(d)
	etat, recu = d, RealTime()
	if (d.evt or 0) > 0 then eclat = { n = d.evt, t = RealTime() } end
end)

local function e() return math.Clamp(ScrH() / 1080, 0.7, 2) end


local function dans(s)
	s = math.max(0, math.ceil(s))
	if s >= 60 then return math.ceil(s / 60) .. " min" end
	return s .. " s"
end

local function nombre(n)
	local s = tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return s
end

local function majuscules(t)
	return (string.upper(t):gsub("é", "É"):gsub("è", "È"):gsub("ê", "Ê"))
end

local hud = GetConVar("cl_drawhud")

hook.Add("HUDPaint", "kaven_kristaux_staff", function()
	if not (etat and etat.actif) then return end
	local ply = LocalPlayer()
	if not (IsValid(ply) and TEAM_STAFF and ply:Team() == TEAM_STAFF) then return end
	if hud and not hud:GetBool() then return end
	local s = e()
	local function S(v) return v * s end
	local W, H = S(288), S(88)
	local x = ScrW() - S(24) - W
	local y = S(184)
	local Z = KAVEN.Zones
	if Z and Z.Sous then y = Z.Sous("kvn_staff_kristaux", x, y, W, H, Z.RANG and Z.RANG.staff or 18, S(12)) end
	if Z and Z.Poser then Z.Poser("kvn_staff_kristaux", x, y, W, H, Z.RANG and Z.RANG.staff or 18) end

	local maintenant = RealTime()
	local age = eclat and (maintenant - eclat.t) or 99

	draw.RoundedBox(S(18), x, y + S(5), W, H, OMBRE)
	local lueur = age < 1.2 and (1 - age / 1.2) or 0
	draw.RoundedBox(S(18), x, y, W, H, lueur > 0 and Color(CONTOUR.r + (OR.r - CONTOUR.r) * lueur, CONTOUR.g + (OR.g - CONTOUR.g) * lueur,
		CONTOUR.b + (OR.b - CONTOUR.b) * lueur) or CONTOUR)
	draw.RoundedBox(S(15), x + S(3), y + S(3), W - S(6), H - S(6), ENCRE)


	local K = KAVEN.Credits
	local hk = S(50)
	if K and K.Kristal then K.Kristal(x + S(16), y + (H - hk) / 2, hk) end
	local tx = x + S(16) + hk * 200 / 240 + S(14)
	local droite = x + W - S(16)

	local semaine = (etat.parSemaine or 0) > 0 and (etat.parHeure or 0) == 0

	draw.SimpleText(majuscules(etat.grade or ""), "F4.Ti13", tx, y + S(19), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(semaine and (nombre(etat.parSemaine) .. " / sem.") or (nombre(etat.parHeure) .. " / h"), "F4.Ti16", droite, y + S(19), OR,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


	local part, couleur
	if semaine then
		part, couleur = math.Clamp((etat.avancee or 0) / 1000, 0, 1), LAGON
	else
		local sec = (etat.secondes or 0) + (etat.pause and 0 or (maintenant - recu))
		part, couleur = math.Clamp(sec / 3600, 0, 1), etat.pause and Color(244, 247, 243, 70) or OR
	end
	local bx, by, bw, bh = tx, y + S(36), droite - tx, S(13)
	draw.RoundedBox(bh / 2, bx, by, bw, bh, CREUX)
	if part > 0 then draw.RoundedBox(bh / 2, bx, by, math.max(bh, bw * part), bh, couleur) end

	if part > 0 and not etat.pause then
		draw.RoundedBox(bh / 4, bx + S(4), by + S(2), math.max(0, bw * part - S(8)), S(3), Color(255, 255, 255, 60))
	end


	local ligne, couleurLigne
	if semaine then

		ligne = etat.recu and (nombre(etat.parSemaine) .. " reçus · les prochains lundi") or (nombre(etat.parSemaine) .. " Kristaux arrivent…")
		couleurLigne = etat.recu and Color(155, 225, 93) or CRAIE
	elseif etat.pause then

		ligne, couleurLigne = "En pause : prends un ticket", PAUSE
	else
		local sec = (etat.secondes or 0) + (maintenant - recu)
		ligne, couleurLigne = "+" .. nombre(etat.parHeure) .. " Kristaux dans " .. dans(3600 - sec), CRAIE
	end
	draw.SimpleText(ligne, "F4.F14", tx, y + S(66), couleurLigne, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


	if age < 1.6 then
		local k = age / 1.6
		local a = 255 * (1 - k * k)
		draw.SimpleTextOutlined("+" .. nombre(eclat.n), "F4.Ti23", droite - S(10), y - S(6) - S(26) * k, Color(OR.r, OR.g, OR.b, a),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 2, Color(7, 17, 27, a))
	end
end)

