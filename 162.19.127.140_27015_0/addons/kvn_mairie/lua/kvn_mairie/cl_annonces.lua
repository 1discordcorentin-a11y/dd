-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_annonces.lua




KvnMairie = KvnMairie or {}
local H = KvnMairie.HUD

local DUREE = 8
local attente = {}
local courante


local STYLES = {
	dictature = { "Alerte", "g_couronne", "DICTATURE" },
	democratie = { "Sarcelle", "g_mairie", "DÉMOCRATIE" },
	destitue = { "Orange", "g_porte", "MAIRIE VACANTE" },
	vacance = { "Orange", "g_porte", "MAIRIE VACANTE" },
	braquage = { "Alerte", "g_perceuse", "BRAQUAGE" },
	coffre = { "Or", "g_sac", "TRÉSOR DE LA VILLE" },
	braquage_reussi = { "Alerte", "g_sac", "COFFRE VIDÉ" },
	braquage_rate = { "Sarcelle", "g_bouclier", "COFFRE INTACT" },
	annonce = { "Lagon", "g_mairie", "LE MAIRE ANNONCE" },
	info = { "Sarcelle", "g_mairie", "MAIRIE" },
}
local SONS = {
	dictature = "ambient/alarms/warningbell1.wav", braquage = "ambient/alarms/klaxon1.wav",
	destitue = "garrysmod/ui_return.wav", vacance = "garrysmod/ui_return.wav",
}

local function recevoirAnnonce(t)
	H.Recaler(t.maintenant)
	local genre = tostring(t.genre or "info")
	if genre == "regime" then genre = (tonumber(t.regime) == 2) and "dictature" or "democratie" end
	if genre == "braquage_fin" then genre = t.reussi and "braquage_reussi" or "braquage_rate" end
	local style = STYLES[genre] or STYLES.info
	attente[#attente + 1] = {
		couleur = H[style[1]], icone = style[2], label = t.label or style[3],
		titre = tostring(t.titre or ""), texte = t.texte and tostring(t.texte) or nil,
		son = SONS[genre], duree = tonumber(t.duree) or DUREE,
	}
	if #attente > 4 then table.remove(attente, 1) end
end

local function brancher()
	local R, OP = KvnMairie.Recevoir, KvnMairie.OP
	if not R or not OP then return false end
	R[OP.ANNONCE] = recevoirAnnonce
	return true
end
if not brancher() then timer.Simple(0, brancher) end



local function bandeau(a)
	local S = H.S
	local t = RealTime() - a.debut
	if t > a.duree then return false end


	local KA = KAVEN and KAVEN.Annonces
	if KA and KA.CarteVerre and KA.Verre then
		a.verre = a.verre or { couleur = a.couleur, source = KA.Phrase(a.label), titre = a.titre, ligne = a.texte, brut = true,
			direct = a.label == "BRAQUAGE",
			dessinIcone = function(cx, cy, taille, couleur) H.Icone(a.icone, cx - taille / 2, cy - taille / 2, taille, taille, couleur) end }
		KA.CarteVerre(a.verre, t, a.duree, S(26))
		return true
	end
	local entree = H.Rebond(t / 0.45)
	local alpha = math.Clamp((a.duree - t) / 0.4, 0, 1)
	surface.SetAlphaMultiplier(alpha)

	local lt = H.Largeur(a.titre, "KvnMairie.Titre24")
	local ld = a.texte and H.Largeur(a.texte, "KvnMairie.Moyen14") or 0
	local ll = H.LargeurEspacee(a.label, "KvnMairie.Label", S(2.2))
	local l = S(14) + S(52) + S(16) + math.max(lt, ld, ll) + S(26)
	local h = a.texte and S(80) or S(70)
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(S(26) - (1 - entree) * (h + S(40)))

	H.Ombre(x, y, l, h, S(24), 1.2)
	H.Boite(x, y, l, h, S(24), H.A(H.Encre, 240), H.A(a.couleur, 102), S(2))
	local mx, my, r = x + S(14) + S(26), y + h / 2, S(26)
	H.Disque(mx, my, r + S(3), H.Contour)
	H.Disque(mx, my, r, a.couleur)
	H.Icone(a.icone, mx - S(14), my - S(14), S(28), S(28), a.couleur == H.Or and H.Encre or H.Craie)

	local tx = x + S(14) + S(52) + S(16)
	local ty = y + (a.texte and S(12) or S(14))
	H.TexteEspace(a.label, "KvnMairie.Label", tx, ty, a.couleur, S(2.2))
	H.Texte(a.titre, "KvnMairie.Titre24", tx, ty + S(15), H.Craie)
	if a.texte then H.Texte(a.texte, "KvnMairie.Moyen14", tx, ty + S(15) + S(29), H.A(H.Craie, 184)) end

	surface.SetAlphaMultiplier(1)
	return true
end




local proches = {}
local function distanceA(ply, classe)
	local c = proches[classe]
	if not c then c = { prochain = 0 } proches[classe] = c end
	if RealTime() < c.prochain then return c.dist end
	c.prochain = RealTime() + 0.5
	local mieux
	for _, e in ipairs(ents.FindByClass(classe)) do
		local d = e:GetPos():Distance(ply:GetPos())
		if not mieux or d < mieux then mieux = d end
	end
	c.dist = mieux
	return mieux
end

local function pastilleSac(ply)
	local montant = ply:GetNWInt("kvn_sac", 0)
	if montant <= 0 then return end
	local arme = ply:GetActiveWeapon()
	local enMain = IsValid(arme) and arme:GetClass() == "kvn_mairie_sac"
	local S = H.S


	local butin = ply:GetNWInt("kvn_sac_o", 0) == (KvnMairie.Config.OrigineBanque or 3)
	local d = distanceA(ply, butin and "kvn_mairie_receleur" or "kvn_mairie_guichet")
	local morceaux = {
		{ butin and "Butin de la banque" or "Sac de billets", "KvnMairie.Moyen14", H.A(H.Craie, 184) },
		{ H.Euros(montant), "KvnMairie.Titre17", H.Or },
	}
	if butin then
		local m = d and math.Round(d * 0.01905)
		morceaux[#morceaux + 1] = { "sep" }
		morceaux[#morceaux + 1] = { (m and m < 4) and "Receleur juste là"
			or ("Apporte-le au receleur du port" .. (m and (", à " .. m .. " m") or "")), "KvnMairie.Fort14", H.Craie }
	elseif d then
		local m = math.Round(d * 0.01905)
		morceaux[#morceaux + 1] = { "sep" }
		morceaux[#morceaux + 1] = { m < 4 and "Guichet juste là" or ("Banque à " .. m .. " m"), "KvnMairie.Fort14", H.Craie }
	end
	if enMain then morceaux[#morceaux + 1] = { "puce", "Clic droit : poser" } end

	local l = S(10) + S(30) + S(12)
	for i, m in ipairs(morceaux) do
		if m[1] == "sep" then m.l = S(1)
		elseif m[1] == "puce" then m.l = H.Largeur(m[2], "KvnMairie.Fort13") + S(24)
		else m.l = H.Largeur(m[1], m[2]) end
		l = l + m.l + (i < #morceaux and S(12) or 0)
	end
	l = l + S(8)
	local h = S(46)
	local x, y = math.Round(ScrW() / 2 - l / 2), math.Round(ScrH() - S(34) - h)
	H.Boite(x, y, l, h, h / 2, H.A(H.Encre, 230), H.A(H.Or, 77), S(2))
	H.Disque(x + S(10) + S(15), y + h / 2, S(15), H.Or)
	H.Icone("g_sac", x + S(10) + S(6), y + h / 2 - S(9), S(18), S(18), H.Encre)
	local cx = x + S(10) + S(30) + S(12)
	for i, m in ipairs(morceaux) do
		if m[1] == "sep" then
			surface.SetDrawColor(244, 247, 243, 41)
			surface.DrawRect(cx, y + h / 2 - S(9), math.max(1, S(1)), S(18))
		elseif m[1] == "puce" then
			H.Boite(cx, y + (h - S(30)) / 2, m.l, S(30), S(15), H.A(H.Craie, 20))
			H.Texte(m[2], "KvnMairie.Fort13", cx + S(12), y + h / 2 - S(8), H.A(H.Craie, 191))
		else
			local dy = m[2] == "KvnMairie.Titre17" and S(10) or S(9)
			H.Texte(m[1], m[2], cx, y + h / 2 - dy, m[3])
		end
		cx = cx + m.l + (i < #morceaux and S(12) or 0)
	end
end



hook.Add("HUDPaint", "KvnMairie_Annonces", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local E = KvnMairie.Election
	local voteEnCours = E and (E.phase == "vote" or E.resultat)
	if not courante and #attente > 0 and not voteEnCours then
		courante = table.remove(attente, 1)
		courante.debut = RealTime()
		if courante.son then surface.PlaySound(courante.son) end
	end
	if courante and not bandeau(courante) then courante = nil end
	if ply:Alive() then pastilleSac(ply) end
end)

