-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_base2.lua




local W = KvnWildfire
local C = W.Config

local BRAISE = Color(255, 90, 31)
local OR = Color(255, 209, 102)
local ENCRE = Color(39, 27, 24, 232)
local CREME = Color(255, 243, 228)
local GRIS = Color(210, 196, 186)
local METRES = 0.01905

local function panneau(x, y, w, h, a)
	draw.RoundedBox(10, x, y, w, h, Color(ENCRE.r, ENCRE.g, ENCRE.b, ENCRE.a * (a or 1)))
	surface.SetDrawColor(BRAISE.r, BRAISE.g, BRAISE.b, 160 * (a or 1))
	surface.DrawOutlinedRect(x, y, w, h, 2)
end

local function txt(t, police, x, y, col, ax, ay)
	draw.SimpleTextOutlined(t, police, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP, 2, ENCRE)
end




local function repere(pos, titre, couleur, image)
	local me = LocalPlayer()
	local sp = pos:ToScreen()
	local sw, sh = ScrW(), ScrH()
	local x, y = sp.x, sp.y
	local dedans = sp.visible and x > 40 and x < sw - 40 and y > 40 and y < sh - 40
	if not dedans then

		local v = (pos - EyePos()):GetNormalized()
		local f, r = EyeAngles():Forward(), EyeAngles():Right()
		local dx, dy = v:Dot(r), -v:Dot(EyeAngles():Up())
		if v:Dot(f) < 0 and math.abs(dx) < 0.2 then dx = dx < 0 and -1 or 1 end
		local a = math.atan2(dy, dx)
		x = sw / 2 + math.cos(a) * (sw / 2 - 60)
		y = sh / 2 + math.sin(a) * (sh / 2 - 60)
	end
	local d = math.floor(me:GetPos():Distance(pos) * METRES)
	local m = image and W.Mat and W.Mat(image)
	if m then

		surface.SetMaterial(m)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x - 25, y - 55, 50, 55)
		txt(titre, "kvn_wf_petit", x, y - 60, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	else
		draw.RoundedBox(8, x - 6, y - 6, 12, 12, couleur)
		txt(titre, "kvn_wf_petit", x, y - 10, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
	txt(d .. " m", "kvn_wf_petit", x, y + 6, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function reperes()
	if W.Phase() ~= W.FEU and W.Phase() ~= W.FINALE then return end
	local me = LocalPlayer()

	for _, e in ipairs(ents.FindByClass("kvn_wf_largage")) do
		if IsValid(e) and not e:GetNW2Bool("kvn_ouverte", false) then
			local pos = e.Position and e:Position() or e:GetPos()
			repere(pos + Vector(0, 0, 60), "LARGAGE PHÉNIX", BRAISE, "repere_largage")

			local o = e:GetNW2Entity("kvn_ouvreur")
			if o == me then
				local k = math.Clamp((CurTime() - e:GetNW2Float("kvn_debut", CurTime())) / C.LargageOuverture, 0, 1)
				local sw, sh = ScrW(), ScrH()
				panneau(sw / 2 - 160, sh * 0.62, 320, 54)
				txt("Ouverture du largage…", "kvn_wf_texte", sw / 2, sh * 0.62 + 6, CREME, TEXT_ALIGN_CENTER)
				draw.RoundedBox(4, sw / 2 - 140, sh * 0.62 + 36, 280, 8, Color(80, 40, 30))
				draw.RoundedBox(4, sw / 2 - 140, sh * 0.62 + 36, 280 * k, 8, BRAISE)
			elseif me:GetPos():DistToSqr(e:GetPos()) < 140 * 140 and e:GetNW2Float("kvn_atterrit", 0) <= CurTime() then
				txt("Maintiens E", "kvn_wf_gros", ScrW() / 2, ScrH() * 0.62, OR, TEXT_ALIGN_CENTER)
			end
		elseif IsValid(e) and e:GetNW2Bool("kvn_ouverte", false) and me:GetPos():DistToSqr(e:GetPos()) < 140 * 140 then
			txt("E : prends une arme (" .. e:GetNW2Int("kvn_reste", 0) .. " restantes)", "kvn_wf_texte", ScrW() / 2, ScrH() * 0.62, OR, TEXT_ALIGN_CENTER)
		end
	end

	local roi = GetGlobal2Entity("kvn_wf_roi")
	if W.Phase() == W.FEU and IsValid(roi) and roi ~= me and roi:Alive() then
		local pos = roi:GetPos() + Vector(0, 0, 92)
		local sp = pos:ToScreen()
		local cou = W.Mat and W.Mat("couronne")
		if sp.visible then
			local dist = me:GetPos():Distance(roi:GetPos())
			local t = math.Clamp(70 - dist / 60, 28, 64)
			if cou then
				surface.SetMaterial(cou)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(sp.x - t / 2, sp.y - t, t, t)
			end
			txt("ROI DU FEU", "kvn_wf_petit", sp.x, sp.y - t - 2, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		end
	end

	if me:Alive() and W.Joue(me) then
		local c, r = W.Cercle()
		local d = c and W.Profondeur(me:GetPos())
		if d and d > -400 then
			local vers = Vector(c.x, c.y, me:GetPos().z) - me:GetPos()
			local a = math.rad(EyeAngles().y - vers:Angle().y)
			local sw, sh = ScrW(), ScrH()
			local cx, cy = sw / 2, sh * 0.5 - 120
			local fl = W.Mat and W.Mat("fleche_feu")
			if fl then

				surface.SetMaterial(fl)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRectRotated(cx, cy, 72, 72, -math.deg(a))
			else
				local ux, uy = math.sin(a), -math.cos(a)
				surface.SetDrawColor(BRAISE)
				draw.NoTexture()
				surface.DrawPoly({
					{ x = cx + ux * 34, y = cy + uy * 34 },
					{ x = cx - uy * 16 - ux * 10, y = cy + ux * 16 - uy * 10 },
					{ x = cx + uy * 16 - ux * 10, y = cy - ux * 16 - uy * 10 },
				})
			end
		end
	end
end



local NOMS_OFFRE = { gilet_moyen = "Gilet moyen" }
local function nomOffre(id)
	if NOMS_OFFRE[id] then return NOMS_OFFRE[id] end
	local P = KAVEN and KAVEN.Perm and KAVEN.Perm.Noms
	return (P and P[id]) or string.upper(id)
end

local function carteMort()
	local m = W.MaMort
	local me = LocalPlayer()
	if not m or me:Alive() or CurTime() - m.t > 30 then return end
	local sw, sh = ScrW(), ScrH()
	local w, h = 520, m.offre ~= "" and 170 or 92
	local x, y = sw / 2 - w / 2, sh * 0.16
	panneau(x, y, w, h)
	local qui = m.tueur ~= "" and ("Tué par " .. m.tueur) or "Mort dans le feu"
	txt(qui, "kvn_wf_gros", sw / 2, y + 10, CREME, TEXT_ALIGN_CENTER)
	if m.arme ~= "" then
		txt(m.arme .. (m.skin ~= "" and (" · " .. m.skin) or ""), "kvn_wf_texte", sw / 2, y + 48, OR, TEXT_ALIGN_CENTER)
	end
	if m.finale then
		txt("Éliminé de la finale : tu regardes la suite.", "kvn_wf_petit", sw / 2, y + 72, GRIS, TEXT_ALIGN_CENTER)
	elseif m.offre ~= "" then
		local nom = nomOffre(m.offre)
		draw.RoundedBox(8, x + 16, y + 86, w - 32, 70, Color(70, 28, 16, 230))

		local phrase = m.offre:find("gilet", 1, true) and (nom .. " à vie : tu reviens protégé à chaque réapparition.")
			or (nom .. " à vie : tu reviens avec à chaque réapparition.")
		txt(phrase, "kvn_wf_texte", sw / 2, y + 96, CREME, TEXT_ALIGN_CENTER)
		txt("F7 · la boutique", "kvn_wf_gros", sw / 2, y + 122, OR, TEXT_ALIGN_CENTER)
	end
end



local function spectateur()
	local me = LocalPlayer()
	if (W.Phase() ~= W.FINALE and W.Phase() ~= W.QUALIF) or me:GetObserverMode() == OBS_MODE_NONE then return end
	local cible = me:GetObserverTarget()
	local sw, sh = ScrW(), ScrH()
	panneau(sw / 2 - 260, sh - 120, 520, 84)
	txt("Tu regardes : " .. (IsValid(cible) and cible:Nick() or "la finale"), "kvn_wf_gros", sw / 2, sh - 112, CREME, TEXT_ALIGN_CENTER)
	txt("Clic gauche / droit : changer de joueur · Espace : la vue", "kvn_wf_petit", sw / 2, sh - 72, GRIS, TEXT_ALIGN_CENTER)
end



local REGLES = {
	"18 h : le feu encercle la ville. Reste dans le cercle.",
	"Fais un max de kills : les 20 meilleurs vont en finale.",
	"Finale : mêmes armes pour tous, une seule vie.",
	"Les 3 derniers debout gagnent 50 €, 20 € et 10 €.",
}
local function regles()
	if not W.Regles or CurTime() - W.Regles > 14 then return end
	local k = math.Clamp((CurTime() - W.Regles) / 0.25, 0, 1) * math.Clamp((W.Regles + 14 - CurTime()) / 0.5, 0, 1)
	local sw, sh = ScrW(), ScrH()
	local w, h = 640, 300
	local x, y = sw / 2 - w / 2, sh * 0.22
	panneau(x, y, w, h, k)
	txt("WILDFIRE · COMMENT ÇA MARCHE", "kvn_wf_gros", sw / 2, y + 14, Color(OR.r, OR.g, OR.b, 255 * k), TEXT_ALIGN_CENTER)
	for i, l in ipairs(REGLES) do
		txt(i .. ".  " .. l, "kvn_wf_texte", x + 30, y + 52 + i * 36, Color(CREME.r, CREME.g, CREME.b, 255 * k))
	end
	txt("Après chaque réapparition : " .. C.Protection .. " s où personne ne peut te toucher, et tu ne peux pas tirer.", "kvn_wf_petit", sw / 2, y + h - 52, Color(GRIS.r, GRIS.g, GRIS.b, 255 * k), TEXT_ALIGN_CENTER)
	txt("Anti-triche en mode event : une preuve = ban définitif.", "kvn_wf_petit", sw / 2, y + h - 28, Color(BRAISE.r, BRAISE.g, BRAISE.b, 255 * k), TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "kvn_wildfire_base2", function()
	if W.Ecrans.hud then return end
	if W.Phase() == W.RIEN then return end
	reperes()
	carteMort()
	spectateur()
	regles()
end)


hook.Add("HUDPaint", "kvn_wildfire_gain", function()
	if W.Ecrans.hud then return end
	local g = W.DernierGain
	if not g or CurTime() - g.t > 2.2 then return end
	local k = 1 - math.Clamp((CurTime() - g.t - 1.6) / 0.6, 0, 1)
	local t = "+" .. W.Argent(g.argent) .. (g.kristaux > 0 and ("  ·  +" .. g.kristaux .. " Kristaux") or "") .. (g.roi and "  ·  ROI ABATTU" or "")
	txt(t, "kvn_wf_texte", ScrW() / 2, ScrH() / 2 + 40 - (CurTime() - g.t) * 12, Color(OR.r, OR.g, OR.b, 255 * k), TEXT_ALIGN_CENTER)
end)



hook.Add("DrawDeathNotice", "kvn_wildfire", function()
	if W.Phase() >= W.FEU and W.Phase() <= W.RESULTATS then return false end
end)

