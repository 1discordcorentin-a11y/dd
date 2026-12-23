-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_hud.lua









local E = KvnEtoile
local C = E.Config
local T = E.T
local L = E.Lieux
local D = E.D



local function dansCasino(pos)
	return E.Dans(pos, L.casino.salle) or E.Dans(pos, L.casino.piece_caisse)
end

local function surToit(pos) return L.toit and E.Dans(pos, L.toit.zone) end


local function objectifBraqueur(moi, m)
	local et = E.Etat
	if m.rendu then return T.obj_rendu, nil end
	if m.abord then return T.obj_abord, nil end
	if et.phase == "equipe" then return T.obj_equipe, nil end
	if et.phase == "approche" then return T.obj_approche, L.casino.centre end
	if et.phase ~= "casse" then return nil, nil end
	local pos = moi:GetPos()
	local A = L.ascenseur or {}
	if not et.caisse then
		if et.bouclageA and CurTime() < et.bouclageA + 1 then return T.obj_bouclage, L.casino.porte_caisse end
		return T.obj_caisse, L.casino.porte_caisse
	end
	local l = et.lance or {}
	local h = et.helico or {}
	if l.etat ~= 3 or not et.ouvertureA or CurTime() < et.ouvertureA + C.Ouverture then
		if dansCasino(pos) then return T.obj_ascenseur, A.casino and A.casino.porte.pos + Vector(0, 0, 50) end
		if l.etat == 0 then return T.obj_lance, L.coffre.lance.pos end
		if l.etat == 1 then return T.obj_lance_brule, L.coffre.lance.pos end
		if l.etat == 2 then return T.obj_surchauffe, L.coffre.lance.pos end
		return T.obj_ouverture, nil
	end
	local escalier = L.escalier and ((L.escalier.reel and L.escalier.haut) or L.escalier.bas)
	if h.etat == "pose" or h.etat == "approche" then
		if surToit(pos) then return T.obj_helico, L.toit.aire.pos + Vector(0, 0, 60) end
		return T.obj_toit, escalier and escalier.pos + Vector(0, 0, 50)
	end
	return (h.etat == "absent" and h.appel) and T.obj_butin_appel or T.obj_butin, nil
end




local avantHelico = false
hook.Add("Think", "KvnEtoile_AppelHelico", function()
	local et = E.Etat
	local h = et.helico
	local moi = LocalPlayer()
	local appui = et.phase == "casse" and istable(h) and h.etat == "absent" and h.appel == true and IsValid(moi)
		and E.Equipier(moi) ~= nil and not moi:InVehicle() and input.IsKeyDown(C.ToucheHelico)
		and not IsValid(vgui.GetKeyboardFocus()) and not gui.IsGameUIVisible() and not moi:IsTyping()
	if appui and not avantHelico then E.Action("helico_appeler") end
	avantHelico = appui == true
end)

local function objectifPolice()
	local et = E.Etat
	if et.phase ~= "casse" then return nil, nil end
	local h = et.helico or {}

	if (h.etat == "approche" or h.etat == "pose") and E.Page and E.Page.ToitPolice then return E.Page.ToitPolice(LocalPlayer()) end
	if et.assautA and CurTime() >= et.assautA and not et.assautDonne then return T.pol_assaut, L.casino.centre end
	return T.pol_alerte, L.casino.centre
end



local function grandChiffre(cx, y, libelle, reste, police)
	local rouge = libelle == T.gc_assaut or libelle == T.gc_assaut_go
	local couleur = rouge and D.Rouge or D.Or
	if reste and reste < 10 and reste > 0 then couleur = D.Pulse(couleur, D.Blanc, 10) end
	local chrono = libelle == T.gc_assaut_go and "" or E.Chrono(reste)
	local fL = D.Police("titre", police and 22 or 24)
	local fC = D.Police("titre", police and 50 or 64)
	surface.SetFont(fL)
	local wl = surface.GetTextSize(libelle)
	surface.SetFont(fC)
	local wc, hc = surface.GetTextSize(chrono)
	local w = math.max(wl, wc) + D.S(56)
	local h = D.S(police and 92 or 112)
	D.Panneau(cx - w / 2, y, w, h, couleur)
	D.Texte(libelle, fL, cx, y + D.S(14), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
	if chrono ~= "" then D.Texte(chrono, fC, cx, y + h - D.S(10), couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
	return y + h
end

local function ligneObjectif(cx, y, texte, couleur)
	local f = D.Police("fort", 21)
	surface.SetFont(f)
	local w, h = surface.GetTextSize(texte)
	local pad = D.S(16)
	draw.RoundedBox(D.S(10), cx - w / 2 - pad + D.S(3), y + D.S(3), w + pad * 2, h + D.S(12), D.Encre)
	draw.RoundedBox(D.S(10), cx - w / 2 - pad, y, w + pad * 2, h + D.S(12), Color(D.Fond2.r, D.Fond2.g, D.Fond2.b, 235))
	draw.SimpleText(texte, f, cx, y + D.S(6), couleur or D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function repere(pos, couleur, texte, sansDistance)
	if not pos then return end
	local moi = LocalPlayer()
	local ecran = pos:ToScreen()
	local w, h = ScrW(), ScrH()
	local marge = D.S(60)
	local x, y = ecran.x, ecran.y
	local dedans = ecran.visible and x > marge and x < w - marge and y > marge and y < h - marge
	if not dedans then

		local dir = (pos - moi:EyePos()):GetNormalized()
		local yaw = math.rad(math.AngleDifference(dir:Angle().y, moi:EyeAngles().y))
		x = w / 2 - math.sin(yaw) * (w / 2 - marge)
		y = math.Clamp(h / 2 - math.cos(yaw) * (h / 2 - marge) * (ecran.visible and 1 or -1), marge, h - marge)
		x = math.Clamp(x, marge, w - marge)
	end
	local r = D.S(12)
	draw.RoundedBox(r, x - r + D.S(2), y - r + D.S(2), r * 2, r * 2, D.Encre)
	draw.RoundedBox(r, x - r, y - r, r * 2, r * 2, couleur or D.Or)
	draw.RoundedBox(r / 2, x - r / 2, y - r / 2, r, r, D.Encre)
	if sansDistance and not texte then return end
	local dist = math.floor(moi:GetPos():Distance(pos) * 0.01905)
	D.Texte((texte and (texte .. (sansDistance and "" or " · ")) or "") .. (sansDistance and "" or (dist .. " m")), D.Police("fort", 16),
		x, y + r + D.S(4), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
end

local function sac(cx, y, moi)
	local v = moi:GetNW2Int("KvnEtoileSac", 0)
	local n = moi:GetNW2Int("KvnEtoilePieces", 0)
	local etoile = moi:GetNW2Bool("KvnEtoileEtoile", false)
	if v <= 0 and not etoile then return end
	local w, h = D.S(300), D.S(78)
	local x = cx - w / 2
	D.Panneau(x, y, w, h, D.Or)
	D.Texte("TON SAC", D.Police("titre", 16), x + D.S(18), y + D.S(14), D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, D.S(2))
	D.Texte(E.Argent(v), D.Police("titre", 30), x + D.S(18), y + h - D.S(10), D.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	local cs = D.S(12)
	for i = 1, C.PiecesMax do
		local px = x + w - D.S(18) - (C.PiecesMax - i + 1) * (cs + D.S(4))
		draw.RoundedBox(D.S(3), px, y + D.S(18), cs, cs, i <= n and D.Or or Color(7, 17, 27, 200))
	end
	if etoile then
		D.Texte("★ L'ÉTOILE", D.Police("titre", 16), x + w - D.S(18), y + h - D.S(12), D.Or, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, D.S(2))
	elseif n > 0 then
		D.Texte(math.floor((1 - E.Facteur(moi)) * 100 + 0.5) .. " % plus lent", D.Police("texte", 15), x + w - D.S(18),
			y + h - D.S(12), D.Gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 0)
	end
end

local function equipe(x, y)
	local liste = E.Etat.equipe or {}
	if #liste == 0 then return end
	local lh = D.S(40)
	local w = D.S(250)
	local h = D.S(44) + #liste * lh
	D.Panneau(x, y, w, h, D.Or)
	D.Texte("L'ÉQUIPE", D.Police("titre", 16), x + D.S(16), y + D.S(12), D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, D.S(2))
	for i, m in ipairs(liste) do
		local ly = y + D.S(40) + (i - 1) * lh
		local hors = m.hors or not m.vivant
		local c = D.CouleurMasque(m.masque)
		local r = D.S(13)
		draw.RoundedBox(r, x + D.S(16), ly + D.S(6), r * 2, r * 2, hors and D.Gris or c)
		local etat = (not m.vivant and "à terre") or (m.rendu and "rendu") or (m.hors == "menotte" and "menotté")
			or (m.abord and "à bord") or ((m.sac or 0) + (m.etoileVal or 0) > 0 and E.Argent((m.sac or 0) + (m.etoileVal or 0))) or ""
		draw.SimpleText(m.nom or "?", D.Police("fort", 17), x + D.S(52), ly + D.S(4), hors and D.Gris or D.Blanc)
		draw.SimpleText(etat, D.Police("texte", 14), x + D.S(52), ly + D.S(22), (m.abord and D.Vert) or (hors and D.Rouge) or D.Or)
	end
end

local function invite(cx, cy, moi)
	local texte = moi:GetNW2String("KvnEtoileInvite", "")
	local refus = moi:GetNW2String("KvnEtoileRefus", "")
	if texte == "" and refus == "" then return end
	local f = moi:GetNW2Float("KvnEtoileProgres", 0)
	local y = cy + D.S(70)
	if texte ~= "" then
		local rayon = D.S(22)
		D.Anneau(cx, y, rayon, D.S(5), f, D.Or)
		draw.SimpleText("E", D.Police("titre", 18), cx, y, D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		D.Texte(texte, D.Police("fort", 20), cx, y + rayon + D.S(8), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
	end
	if refus ~= "" then
		D.Texte(refus, D.Police("fort", 18), cx, y + D.S(64), D.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
	end
end

local function pastilleVille(cx, y)
	local libelle, reste = E.GrandChiffre()
	local texte = T.ville_alerte .. (libelle and ("  ·  " .. libelle .. (libelle ~= T.gc_assaut_go and (" " .. E.Chrono(reste)) or "")) or "")
	local f = D.Police("titre", 17)
	surface.SetFont(f)
	local w, h = surface.GetTextSize(texte)
	local pad = D.S(14)
	draw.RoundedBox(D.S(9), cx - w / 2 - pad + D.S(3), y + D.S(3), w + pad * 2, h + D.S(10), D.Encre)
	draw.RoundedBox(D.S(9), cx - w / 2 - pad, y, w + pad * 2, h + D.S(10), D.RougeSombre)
	draw.SimpleText(texte, f, cx, y + D.S(5), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end



E.HUDCache = false

hook.Add("HUDPaint", "KvnEtoile_HUD", function()
	local moi = LocalPlayer()
	if not IsValid(moi) or E.HUDCache then return end
	local et = E.Etat
	if (E.PageActive and E.PageActive()) then

		local role = E.MonRole()
		local ou
		if role == "braqueur" then ou = select(2, E.Page.Objectif(moi, et, "braqueur"))
		elseif role == "police" and et.phase == "casse" then ou = select(2, E.Page.Objectif(moi, et, "police")) end
		if ou and moi:GetNW2String("KvnEtoileInvite", "") == "" then repere(ou, role == "police" and D.Bleu or D.Or, nil, true) end
		local gps = E.PageGPS
		if gps and CurTime() < gps.fin then repere(gps.pos, D.Bleu, "L'Étoile", true) end
		return
	end
	local w, h = ScrW(), ScrH()
	local cx = w / 2
	local role = E.MonRole()

	if role == "braqueur" and (et.phase == "equipe" or et.phase == "approche" or et.phase == "casse") then
		local m = E.Equipier(moi)
		local libelle, reste = E.GrandChiffre()
		local y = D.S(28)
		if et.phase == "approche" then libelle, reste = "ENTREZ DANS", math.max(0, (et.finPhase or 0) - CurTime()) end
		if et.phase == "equipe" then libelle, reste = "LE CERVEAU ATTEND", math.max(0, (et.finPhase or 0) - CurTime()) end
		if libelle then y = grandChiffre(cx, y, libelle, reste) + D.S(14) end
		local obj, ou = objectifBraqueur(moi, m)
		if obj then ligneObjectif(cx, y, obj, (et.lance and et.lance.etat == 2 and obj == T.obj_surchauffe) and D.Rouge or nil) end
		if ou then repere(ou, D.Or) end
		sac(cx, h - D.S(200), moi)
		equipe(D.S(24), h * 0.3)
		invite(cx, h / 2, moi)
		return
	end

	if et.phase ~= "casse" then
		invite(cx, h / 2, moi)
		return
	end

	if role == "police" then
		local libelle, reste = E.GrandChiffre()
		local y = D.S(28)
		if libelle then y = grandChiffre(cx, y, libelle, reste, true) + D.S(12) end
		local obj, ou = objectifPolice()
		if obj then ligneObjectif(cx, y, obj, D.Bleu) end
		if ou then repere(ou, D.Bleu, "L'Étoile") end
		invite(cx, h / 2, moi)
		return
	end


	invite(cx, h / 2, moi)
end)



local volants = {}

E.SurMoment.prise = function(t)
	E.Son(E.EstOr(t.genre) and "lingot" or "billets", t.pos and Vector(t.pos.x, t.pos.y, t.pos.z) or nil, 70)
	if t.pos and LocalPlayer():GetPos():DistToSqr(Vector(t.pos.x, t.pos.y, t.pos.z)) < 250 * 250 then
		volants[#volants + 1] = { texte = "+" .. E.Argent(t.valeur), a = CurTime() }
	end
end

hook.Add("HUDPaint", "KvnEtoile_Volants", function()
	if #volants == 0 or E.HUDCache then return end
	if (E.PageActive and E.PageActive()) then volants = {} return end
	local cx, cy = ScrW() / 2, ScrH() / 2
	for i = #volants, 1, -1 do
		local v = volants[i]
		local f = (CurTime() - v.a) / 1.4
		if f >= 1 then
			table.remove(volants, i)
		else
			local a = 255 * (1 - f * f)
			D.Texte(v.texte, D.Police("titre", 30), cx + D.S(60), cy - D.S(30) - f * D.S(70), Color(D.Or.r, D.Or.g, D.Or.b, a),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, D.S(3))
		end
	end
end)

