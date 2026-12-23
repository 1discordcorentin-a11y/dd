-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/cl_vue.lua















local K = KvnCarte
local C = K.Config
local OP = K.OP

local vue
local attente = 0


local kV = math.min(ScrW() / 1920, ScrH() / 1080)
local function px(v) return math.Round(v * kV) end
surface.CreateFont("KvnCarte.VueEtiq", { font = "Kaven Texte Gras", size = math.max(11, math.Round(13 * kV * 1.251)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCarte.VueNom", { font = "Kaven Texte Gras", size = math.max(16, math.Round(22 * kV * 1.251)), weight = 400, antialias = true, extended = true })

local ENTREE, SORTIE = 0.55, 0.35
local FOV = 40
local ENCRE0, ENCRE2, CREME = Color(6, 24, 30), Color(15, 42, 51), Color(244, 247, 243)
local SARCELLE, BLEU_POLICE = Color(34, 201, 190), Color(91, 155, 232)


local function easeOutBack(x, s)
	s = s or 1.2
	return 1 + (s + 1) * (x - 1) ^ 3 + s * (x - 1) ^ 2
end
local function easeIn(x) return x * x * x end


local function largeur() return math.floor(math.Clamp(580 * kV, 400, 1000)) end

local function fermer()
	if vue and not vue.fin then vue.fin = RealTime() end
end

local matOmbre, matVoile


local function espace(t, police, x, y, esp, col)
	surface.SetFont(police)
	local cx = x
	for _, code in utf8.codes(t) do
		local ch = utf8.char(code)
		local w = surface.GetTextSize(ch)
		if col then draw.SimpleText(ch, police, cx, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		cx = cx + w + esp
	end
	return cx - x - esp
end

local function dessiner()
	if not vue then hook.Remove("HUDPaint", "KvnCarte_Vue") return end
	local t = RealTime()
	local e = t - vue.debut
	local de = vue.de

	if not vue.fin then
		local loin = not IsValid(de) or not de:Alive() or de:GetPos():DistToSqr(LocalPlayer():GetPos()) > C.DistanceVue ^ 2
		if e > C.DureeVue + (vue.police and 3 or 0) or (loin and not vue.police) then fermer() end
	end
	local sortie = vue.fin and math.Clamp((t - vue.fin) / SORTIE, 0, 1) or 0
	if sortie >= 1 then vue = nil hook.Remove("HUDPaint", "KvnCarte_Vue") return end
	local entree = math.Clamp(e / ENTREE, 0, 1)
	local k = easeOutBack(entree)
	local ks = easeIn(sortie)
	local a = math.Clamp(entree * 1.6, 0, 1) * (1 - ks)
	if a <= 0 then return end

	local W, H = ScrW(), ScrH()
	local w = largeur()
	local hc = w * K.Modele.H / K.Modele.L

	local dyPx = (1 - k) * H * 0.55 + ks * H * 0.6
	local cy = H * 0.704


	if matVoile then
		surface.SetMaterial(matVoile)
		surface.SetDrawColor(6, 24, 30, 77 * a)
		surface.DrawTexturedRect(0, px(560), W, H - px(560))
	end
	if matOmbre then
		surface.SetMaterial(matOmbre)
		surface.SetDrawColor(6, 24, 30, 128 * a)
		surface.DrawTexturedRect(W / 2 - px(450), px(810) - px(170) + dyPx, px(900), px(340))
	end


	local oeil, ang = EyePos(), EyeAngles()
	local tanf = math.tan(math.rad(FOV / 2))
	local D = K.Modele.L * W / (2 * w * tanf)
	local parPx = 2 * D * tanf / W
	local dy = (H / 2 - cy - dyPx) * parPx
	local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
	local c = oeil + F * D + U * dy
	local m = Matrix()
	m:SetUnpacked(Rt.x, U.x, -F.x, c.x, Rt.y, U.y, -F.y, c.y, Rt.z, U.z, -F.z, c.z, 0, 0, 0, 1)


	local lacet = Lerp(k, 38, -6) + math.sin(t * 1.1) * 4.5 * entree + ks * 18
	local tangage = Lerp(k, -24, 4) + math.sin(t * 0.8 + 1.1) * 3 * entree - ks * 20
	local roulis = Lerp(k, -12, -1.5) + math.sin(t * 0.6) * 0.8 - ks * 8
	m:Rotate(Angle(lacet, 0, 0))
	m:Rotate(Angle(0, 0, -tangage))
	m:Rotate(Angle(0, roulis, 0))

	cam.Start3D(oeil, ang, FOV, 0, 0, W, H, 1, 400)
		render.ClearDepth(false)
		K.Modele.Dessiner(m, {
			recto = { tex = vue.tex.recto, u1 = vue.tex.u1, v1 = vue.tex.v1 },
			posLumiere = oeil,
			oeil = oeil,
			holo = vue.film,
		})
	cam.End3D()


	local etiq = vue.etiq or (vue.police and "CARTE D'IDENTITÉ DE" or "MONTRÉE PAR")
	local esp = 2.5 * kV
	local w1 = espace(etiq, "KvnCarte.VueEtiq", 0, 0, esp)
	surface.SetFont("KvnCarte.VueNom")
	local w2 = surface.GetTextSize(vue.nom)
	local pad, gap, bh = px(22), px(12), px(48)
	local c3 = math.max(1, px(3))
	local bw = pad * 2 + w1 + gap + w2
	local bx = math.Round(W / 2 - bw / 2)
	local by = math.Round(cy - hc / 2 - px(25) + dyPx)


	if vue.gn then by = math.Round(cy - hc / 2 - bh - px(12) + dyPx) end
	draw.RoundedBox(px(24), bx, by + px(5), bw, bh, Color(6, 24, 30, 140 * a))
	draw.RoundedBox(px(24), bx, by, bw, bh, Color(ENCRE0.r, ENCRE0.g, ENCRE0.b, 255 * a))
	draw.RoundedBox(px(24) - c3, bx + c3, by + c3, bw - c3 * 2, bh - c3 * 2, Color(ENCRE2.r, ENCRE2.g, ENCRE2.b, 255 * a))
	local ce = (vue.police or vue.gn) and BLEU_POLICE or SARCELLE
	espace(etiq, "KvnCarte.VueEtiq", bx + pad, by + bh / 2 + px(1), esp, Color(ce.r, ce.g, ce.b, 255 * a))
	draw.SimpleText(vue.nom, "KvnCarte.VueNom", bx + pad + w1 + gap, by + bh / 2, Color(CREME.r, CREME.g, CREME.b, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end



local function texteGN(etiq, grade, nom)
	local fixe = px(22) * 2 + espace(etiq, "KvnCarte.VueEtiq", 0, 0, 2.5 * kV) + px(12)
	local max = ScrW() * 0.9 - fixe
	surface.SetFont("KvnCarte.VueNom")
	local texte = string.Trim(grade .. " " .. nom)
	if surface.GetTextSize(texte) <= max then return texte end
	local lettres = {}
	for _, code in utf8.codes(nom) do lettres[#lettres + 1] = utf8.char(code) end
	for n = #lettres - 1, 0, -1 do
		texte = string.Trim(grade .. " " .. string.TrimRight(table.concat(lettres, "", 1, n)) .. "…")
		surface.SetFont("KvnCarte.VueNom")
		if surface.GetTextSize(texte) <= max then return texte end
	end
	return grade
end

K.Recevoir[OP.VUE] = function(t)
	if type(t.carte) ~= "table" then return end
	attente = attente + 1
	local n = attente
	local de = Entity(tonumber(t.de) or 0)
	local nom = KvnCarte.Tronquer(tostring(t.nom or (IsValid(de) and de:Nick()) or "Quelqu'un"), 32)
	local gn = t.gn == true
	local etiq
	if gn then
		etiq = KvnCarte.Tronquer(tostring(t.etiq or "GENDARMERIE"), 40)
		nom = texteGN(etiq, KvnCarte.Tronquer(tostring(t.grade or ""), 48), KvnCarte.Tronquer(tostring(t.nom or ""), 48))
	end
	K.FabriquerVue(t.carte, t.photo, largeur(), function(res)
		if not res or n ~= attente then return end
		vue = { tex = res, de = de, nom = nom, etiq = etiq, gn = gn, debut = RealTime(), police = t.police == true, film = K.Modele.FilmDe(t.carte) }
		if matOmbre == nil then

			K.Modele.Materiaux()
			local m = Material("../data/kvn_carte/t_ombre.png", "smooth")
			matOmbre = (m and not m:IsError()) and m or false
			local g = Material("gui/gradient_up")
			matVoile = (g and not g:IsError()) and g or false
		end
		hook.Add("HUDPaint", "KvnCarte_Vue", dessiner)
		surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
	end)
end

K.FermerVue = fermer

