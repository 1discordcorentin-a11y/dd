-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_moment.lua

























KvnTueur = KvnTueur or {}

local NBSP = "\194\160"
local PAS = 40
local moment


local T0 = 0.12
local COMPLET = { compte = 1.0, etoiles = 1.20, ecart = 0.12, pose = 0.8 }
local TEMOIN = { compte = 0.6, etoiles = 0.72, ecart = 0.08, pose = 0.4 }
local T_GRADE = 2.05
local CHUTE = 0.32
local SORTIE = 0.35
local POSE = 0.4
local LIBELLE = "Contrat exécuté"




local ETOILE = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAADZElEQVR42u2by0tUcRTHPz4jS4seSIo9oMhFyRAJhkWLQCeKIAKFJMc2s3JRtIikZf+GKyEIjDYuqoXQA1sYVOCiSEjSikBJHR8ZY6fFHGGQ23jnzn38Zu498GOuc2fO75zv77yvUyYihJnKCTlFAEQABEstwNkgBagMGIAEUAe8DkqAsgCzQBUwDWwHDgArYXOBi0C9WsDVMMaARNZ1b9hcYB/wDajWv/8Ch4CZsFhAT5byG3L0hskC3gGxTe99AprDYAExC+UBjgNtYQAg4fBeSbhAlQa//f+5P681we9StYBLOZQH2A1cKWUXuFmgixS1C9Rr6Vu1xefWgSbgR6lZQI8N5QEqgBulaAEftP21QxPAyVKygFN5KA9wAjhdSgAkfPoOfg1EKoGdQK328zWawjaua/V+ja4eB3tcB+Z0TrACLAEpvV7VmmHjOqX3027FgFbgvvbqdVmK7dLXasykPwrKQhY4i7oeAOP5BMHLwJCebDHTvGaVESdZ4CjwRINSMdIEmWnTpNMgOAmcAYaLUPlhlX2y0CywBHQBd7VKM53WVdYuld3VQqgDeAjsNVT5Oc0ez72sBA9rXIgZpvx79fcprwuhKaBdM4QpNKQyTeFTJbhCZoh520nx4SKlVYZepw9W3GiGzgOPtN31k34C3cALE7rBJuCxVpB+0DhwTecLRjRD08A5YNAH5Qd1r2lXuImI22tAvKMBt+X1oh1OeXj6qWKYB3R4CECH6SOxbVqN7fAIgGWtQtdMtYB2D5VHebeb7AJxH7JA3GQAOn0AoNPUGNBA5rmfH9QIfDfNApyY5prDGj5uogvkm6Lekpn9x4BXgaVDlyqqChGZtVnNrYrIPRGpzPp+uYjcEpFlmzxmdc+CZXcLgDabgr8RkeYcfI6JyKhNXm0mlcJxG/ODO2T+LfZjjs99Bi4A/TbmeXGTXGAsx0m91JPNl+eRLaxhzBQX2CMiaQsBUyLSr/7tlHeZiCRFZMGCf1r3DhyAbgvhRvUE3bKwgyLyzGKfbhNiQHZKWgSS6sdfXEyxX9Xnk7qHe+nQhdOZ0dN4qieFx6tRREZ0z5mgXaBFRH6JSJ8Pim9efbp3SyF8Cu0FWrUm96sHsOoJGqweexfDDyaIfjMUARABEAEQARABEAEQARAk/QP8/RN1L1zBsgAAAABJRU5ErkJggg=="
local matEtoile
local function imageEtoile()
	if matEtoile == nil then
		local P = KvnTueur.Polices
		matEtoile = P and P.Image and P.Image("etoile", ETOILE, "smooth mips") or false
	end
	return matEtoile or nil
end

local SOMMETS = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 1, v = 0 }, { x = 0, y = 0, u = 1, v = 1 },
	{ x = 0, y = 0, u = 0, v = 1 } }

local BASE, TRI = {}, {}
local function triangles()
	if BASE[1] then return end
	local pts = {}
	for i = 0, 9 do
		local ang = math.rad(-90 + i * 36)
		local rr = i % 2 == 0 and 1 or 0.42
		pts[i + 1] = { math.cos(ang) * rr, math.sin(ang) * rr }
	end
	for i = 1, 10 do
		local a, b = pts[i], pts[i % 10 + 1]
		BASE[i] = { { x = 0, y = 0 }, { x = a[1], y = a[2] }, { x = b[1], y = b[2] } }
		TRI[i] = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
	end
end


local function etoile(cx, cy, k, s, c, a)
	if a <= 0 then return end
	local N = KvnTueur.Natif
	local m = imageEtoile()
	if m then
		local d = 8 * s * k
		SOMMETS[1].x, SOMMETS[1].y = cx - d, cy - d
		SOMMETS[2].x, SOMMETS[2].y = cx + d, cy - d
		SOMMETS[3].x, SOMMETS[3].y = cx + d, cy + d
		SOMMETS[4].x, SOMMETS[4].y = cx - d, cy + d
		surface.SetMaterial(m)
		surface.SetDrawColor(N.A(c, a))
		surface.DrawPoly(SOMMETS)
		return
	end
	triangles()
	local r = 7 * s * k
	draw.NoTexture()
	surface.SetDrawColor(N.A(c, a))
	for i = 1, 10 do
		local t, b = TRI[i], BASE[i]
		for j = 1, 3 do t[j].x, t[j].y = cx + b[j].x * r, cy + b[j].y * r end
		surface.DrawPoly(t)
	end
end



local function sonner(nom, pitch, volume)
	local ply = LocalPlayer()
	if IsValid(ply) then ply:EmitSound(nom, 75, pitch, volume, CHAN_STATIC) end
end

local function texteGrade(g) return "Nouveau grade" .. NBSP .. "·" .. NBSP .. g end

hook.Add("KvnTueur_Poussee", "KvnTueur_Moment", function(nom, d)
	if nom ~= "execute" or not istable(d) then return end
	local Tab = KvnTueur.Tab
	if Tab and Tab.Etat and Tab.Etat() ~= "ferme" then return end
	local total = math.max(0, math.floor((tonumber(d.montant) or 0) + (tonumber(d.bonus) or 0)))
	local textes = {}
	for i = 0, PAS do

		local v = i == PAS and total or math.min(total, math.floor(total * i / PAS / 10 + 0.5) * 10)
		textes[i] = "+" .. NBSP .. KvnTueur.Dollars(v)
	end
	local grade = isstring(d.grade) and d.grade ~= "" and texteGrade(d.grade) or nil
	local etoiles = math.Clamp(math.floor(tonumber(d.etoiles) or 0), 0, 5)
	local r = (d.pnj == true and not grade) and TEMOIN or COMPLET
	local duree
	if grade then
		duree = T_GRADE + 0.3 + r.pose + SORTIE
	elseif r == TEMOIN then

		duree = r.etoiles + math.max(0, etoiles - 1) * r.ecart + (etoiles > 0 and CHUTE or 0) + r.pose + SORTIE
	else
		duree = r.etoiles + 4 * r.ecart + CHUTE + r.pose + SORTIE
	end
	moment = {
		debut = RealTime(), duree = duree, rythme = r, textes = textes, etoiles = etoiles, grade = grade,
		sonne = {}, pose = nil, police = nil, droite = 0,
	}
	sonner("ambient/levels/labs/coinslot1.wav", 100, 0.55)
end)





local pret = false
local function preparer()
	local P, N = KvnTueur.Polices, KvnTueur.Natif
	if pret or not (P and P.Chauffer and N and N.OPT_NEON and N.ChaufferPoint) then return end
	pret = true
	local montant = "+" .. NBSP .. "0123456789 $"
	P.Chauffer("sans", 56, 300, nil, montant)
	P.Chauffer("sans", 56, 300, N.OPT_NEON, montant)
	local grades = texteGrade("")
	for _, g in ipairs(KvnTueur.Config and KvnTueur.Config.Grades or {}) do grades = grades .. " " .. g.nom end
	P.Chauffer("sans", 15, 400, nil, LIBELLE .. " " .. grades)
	P.Chauffer("sans", 15, 400, N.OPT_NEON, grades)
	N.ChaufferPoint(5)
	P.ChaufferImage(imageEtoile())
end

hook.Add("KvnTueur_Poussee", "KvnTueur_MomentPret", function(nom)
	if nom == "tueur" then preparer() end
end)
hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_Moment", function()
	pret = false
	if moment then moment.police = nil end
	if KvnTueur.EstTueur and KvnTueur.EstTueur(LocalPlayer()) then preparer() end
end)



local function sortie(x) return 1 - (1 - math.Clamp(x, 0, 1)) ^ 3 end

hook.Add("HUDPaint", "KvnTueur_Moment", function()
	if not moment or not KvnTueur.Police then return end
	local t = RealTime() - moment.debut
	if t > moment.duree then moment = nil return end
	local N, T, P = KvnTueur.Natif, KvnTueur.Teinte, KvnTueur.Police
	local r = moment.rythme
	local s = N.Echelle()

	local a = sortie(t / 0.25) * math.Clamp((moment.duree - t) / SORTIE, 0, 1)
	local l = math.Round(440 * s)
	local h = math.Round((moment.grade and 176 or 146) * s)
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(ScrH() * 0.70 + (1 - sortie(t / 0.25)) * 10 * s)
	N.Verre(x, y, l, h, a, math.Round(20 * s), T.Or)
	local cx = x + l / 2


	local f1 = P("sans", 15, 400)
	local fm = P("sans", 56, 300)
	if moment.police ~= fm then

		moment.police = fm
		surface.SetFont(f1)
		moment.l1 = surface.GetTextSize(LIBELLE)
		surface.SetFont(fm)
		moment.droite = surface.GetTextSize(moment.textes[PAS]) / 2
	end
	local pt, ec = math.max(4, math.Round(5 * s)), math.Round(9 * s)
	local ligne1 = y + math.Round(28 * s)
	local gx = math.Round(cx - (moment.l1 + pt + ec) / 2)
	N.Point(gx + pt / 2, ligne1, 5, T.Menthe, a)
	N.Texte(LIBELLE, f1, gx + pt + ec, ligne1, T.Menthe, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)


	local i = math.floor(math.ease.OutExpo(math.Clamp((t - T0) / r.compte, 0, 1)) * PAS + 0.5)
	if i >= PAS and not moment.pose then
		moment.pose = t
		sonner("buttons/button14.wav", 135, 0.22)
	end
	local force = 0.4
	if moment.pose then

		local q = (t - moment.pose) / POSE
		force = q < 0.15 and 0.4 * (1 + 0.6 * sortie(q / 0.15)) or 0.4 * (1.6 - 0.64 * sortie((q - 0.15) / 0.85))
	end
	N.Neon(moment.textes[math.Clamp(i, 0, PAS)], "sans", 56, 300, math.Round(cx + moment.droite), y + math.Round(72 * s),
		T.Or, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, a, force)


	local pas = math.Round(22 * s)
	local ex = cx - pas * 2
	local ey = y + math.Round(116 * s)
	for k = 1, 5 do
		local ek = ex + (k - 1) * pas
		if k <= moment.etoiles then
			local q = math.Clamp((t - (r.etoiles + (k - 1) * r.ecart)) / CHUTE, 0, 1)
			if q > 0 and not moment.sonne[k] then
				moment.sonne[k] = true
				sonner("buttons/blip1.wav", 112 + k * 9, 0.16)
			end
			if q < 1 then etoile(ek, ey, 1, s, T.Ivoire, a * 0.16 * (1 - q)) end
			if q > 0 then
				local e = math.ease.OutBack(q)
				etoile(ek, ey - (1 - e) * 12 * s, 1.25 - 0.25 * e, s, T.Ivoire, a * q)
			end
		else
			etoile(ek, ey, 1, s, T.Ivoire, a * 0.16)
		end
	end


	if moment.grade then
		local q = sortie((t - T_GRADE) / 0.3)
		if q > 0 and not moment.sonne.grade then
			moment.sonne.grade = true
			sonner("items/suitchargeok1.wav", 108, 0.3)
		end
		if q > 0 then
			N.Neon(moment.grade, "sans", 15, 400, cx, y + math.Round(150 * s) + (1 - q) * 6 * s, T.Menthe, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER, a * q, 0.4)
		end
	end
end)

