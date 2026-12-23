-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/88-loterie.lua
















KAVEN.Loterie = KAVEN.Loterie or {}
local L = KAVEN.Loterie
local CH = KAVEN.Charte
local N = KAVEN.Net

local cvCarte = CreateClientConVar("kvn_loterie_carte", "1", true, false,
	"Loterie du maire : 1 la carte de Kaven, 0 la fenetre de DarkRP.")



local OR = CH.Etincelle
local ROUGE = CH.Alerte

local LARGEUR, HAUT_OUVERTE, HAUT_FIN = 360, 180, 140

local s = 1
local function S(v) return math.Round(v * s) end

local POLICES = {
	{ "KvnLoterie.Etiquette", "Kaven Texte Gras", 12, 1.251 },
	{ "KvnLoterie.Titre", "Kaven Titre", 25, 1.145 },
	{ "KvnLoterie.Source", "Kaven Texte Gras", 14, 1.251 },
	{ "KvnLoterie.Medaille", "Kaven Titre", 20, 1.145 },
	{ "KvnLoterie.Ligne", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnLoterie.LigneFort", "Kaven Texte Fort", 15, 1.251 },
	{ "KvnLoterie.Petit", "Kaven Texte Moyen", 13, 1.251 },
	{ "KvnLoterie.Touche", "Kaven Texte Gras", 13, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
	if IsValid(L.Panneau) then L.Panneau:Remove() end
end
polices()
hook.Add("OnScreenSizeChanged", "kaven_loterie_polices", function() polices() end)




local function argent(n)
	local t = tostring(math.max(0, math.floor(tonumber(n) or 0)))
	t = string.reverse(string.gsub(string.reverse(t), "(%d%d%d)", "%1 "))
	return string.Trim(t) .. " $"
end


local function tenir(texte, f, largeur)
	surface.SetFont(f)
	if surface.GetTextSize(texte) <= largeur then return texte end
	while #texte > 1 and surface.GetTextSize(texte .. "…") > largeur do
		texte = string.sub(texte, 1, utf8 and utf8.offset and (utf8.offset(texte, -1) or #texte) - 1 or #texte - 1)
	end
	return texte .. "…"
end







local function moi() return LocalPlayer() end
local function estMaire()
	local p = moi()
	return IsValid(p) and p.isMayor and p:isMayor() or false
end

function L.Visible()
	local t = RealTime()
	if L.Resultat then return t < L.Resultat end
	if L.Info and t < (L.Fin or 0) + 1.5 then return true end

	return L.Question ~= nil and t < (L.Question.t or 0) + 32
end

function L.Fermer()
	L.Info, L.Fin, L.Question, L.Reponse, L.Resultat, L.Debut = nil, nil, nil, nil, nil, nil
end

local function ouvrir()
	if not L.Debut then
		L.Debut = RealTime()
		local p = moi()
		if IsValid(p) then p:EmitSound("Town.d1_town_02_elevbell1", 100, 100) end
	end
end



local prendreTouche

function L.Jouer()
	local q = L.Question
	if not q or L.Reponse then return end
	L.Reponse = "envoyee"
	L.ReponseT = RealTime()
	if q.id ~= "demo" then RunConsoleCommand("ans", q.id, "1") end
	surface.PlaySound("garrysmod/ui_click.wav")
	prendreTouche(false)
end







L.DELAI_TOUCHE = 1
local AVANT = { "KvnMairie_Vote", "kvn_sondages", "kaven_manga" }


local function surTouche(ply, bind, presse, code)
	if not presse or not string.find(string.lower(bind), "gm_showspare1", 1, true) then return end
	local autres = (hook.GetTable() or {}).PlayerBindPress or {}
	for _, nom in ipairs(AVANT) do
		if isfunction(autres[nom]) and autres[nom](ply, bind, presse, code) then return true end
	end
	local q = L.Question
	if not q or q.fermee or L.Reponse or vgui.CursorVisible() then return end
	if RealTime() - (q.t or 0) < L.DELAI_TOUCHE then return end
	L.Jouer()
	return true
end

function prendreTouche(oui)
	if oui then hook.Add("PlayerBindPress", "kaven_loterie", surTouche)
	else hook.Remove("PlayerBindPress", "kaven_loterie") end
end
prendreTouche(false)

local function nomTouche()
	local t = input.LookupBinding("gm_showspare1", true)
	return t and string.upper(t) or "F3"
end



local function recu(d)
	if not cvCarte:GetBool() then return end
	if d.etat == "fin" then

		if not (L.Reponse == "inscrit" or d.toi or estMaire()) then
			prendreTouche(false)
			L.Fermer()
			return
		end
		L.Info = L.Info or {}
		for k, v in pairs(d) do L.Info[k] = v end
		L.Question = nil
		prendreTouche(false)
		L.Resultat = RealTime() + 7
		ouvrir()
		if d.toi then surface.PlaySound("garrysmod/save_load4.wav") end
		return
	end
	L.Resultat = nil
	L.Info = d
	L.Fin = RealTime() + (d.duree or 30)
	if d.etat == "compte" and d.toi then L.Reponse = "inscrit" end
	ouvrir()
end
N.Recevoir("kvn.loterie", recu)




function L.Question_(texte, id)
	if not cvCarte:GetBool() then return false end
	L.Resultat = nil
	L.Question = { id = id, texte = texte, t = RealTime() }
	L.Reponse = nil
	ouvrir()
	prendreTouche(true)
	return true
end



local function envelopper()
	local t = usermessage.GetTable and usermessage.GetTable()
	if not (t and t.DoQuestion and t.DoQuestion.Function) then return false end
	if not L.QuestionOriginale then L.QuestionOriginale = t.DoQuestion.Function end
	if not L.FermerOriginale and t.KillQuestionVGUI then L.FermerOriginale = t.KillQuestionVGUI.Function end
	local original = L.QuestionOriginale
	usermessage.Hook("DoQuestion", function(msg)
		local texte, id, delai = msg:ReadString(), msg:ReadString(), msg:ReadFloat()
		if string.sub(id, 1, 8) == "lottery_" then
			local ok, pris = pcall(L.Question_, texte, id)
			if ok and pris then return end
		end
		local i, vals = 0, { texte, id }
		original({ ReadString = function() i = i + 1 return vals[i] or "" end, ReadFloat = function() return delai end })
	end)

	local fermer = L.FermerOriginale
	if fermer then
		usermessage.Hook("KillQuestionVGUI", function(msg)
			local id = msg:ReadString()
			if L.Question and L.Question.id == id then
				prendreTouche(false)
				if not L.Reponse then L.Question.fermee = true end
				return
			end
			fermer({ ReadString = function() return id end })
		end)
	end
	return true
end
if not envelopper() then


	hook.Add("InitPostEntity", "kaven_loterie", function() envelopper() end)
end


local function casse(err)
	ErrorNoHalt("[KAVEN] loterie, carte : " .. tostring(err) .. "\n")
	L.Casse = true
	local q = L.Question
	prendreTouche(false)
	if IsValid(L.Panneau) then L.Panneau:SetVisible(false) end
	if q and not L.Reponse and q.id ~= "demo" and L.QuestionOriginale then
		local i, vals = 0, { q.texte, q.id }
		L.QuestionOriginale({ ReadString = function() i = i + 1 return vals[i] or "" end, ReadFloat = function() return math.max(1, (L.Fin or RealTime() + 20) - RealTime()) end })
	end
	L.Fermer()
end










local MARGE = 30
local OR_TEINTE = Color(255, 214, 128)

local function texte(t, police, x, y, c, alpha)
	surface.SetFont(police)
	surface.SetTextColor(c.r, c.g, c.b, 255 * alpha)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
	return (surface.GetTextSize(t))
end


local function ligne(liste, x, y, alpha)
	local cx = x
	for _, m in ipairs(liste) do cx = cx + texte(m[1], m[2], cx, y, m[3], alpha) end
	return cx - x
end



local ecranX, ecranY = 0, 0
local function titre(liste, x, y, alpha)
	local A, VC = KAVEN.Annonces, KAVEN.Annonces.VerreCouleurs
	local cx = x
	for _, m in ipairs(liste) do
		surface.SetFont("KvnLoterie.Titre")
		local l = surface.GetTextSize(m[1])
		surface.SetTextColor(VC.ombre.r, VC.ombre.g, VC.ombre.b, VC.ombre.a * alpha)
		surface.SetTextPos(math.Round(cx), math.Round(y + S(2)))
		surface.DrawText(m[1])
		if m[2] then A.VerreTexteDegrade(m[1], "KvnLoterie.Titre", cx, y, VC.orHaut, VC.orBas, ecranX, ecranY)
		else A.VerreTexteDegrade(m[1], "KvnLoterie.Titre", cx, y, VC.blancHaut, VC.blancBas, ecranX, ecranY) end
		cx = cx + l
	end
end


local function ligneAction(x, cy, w, alpha, reste)
	local VC = KAVEN.Annonces.VerreCouleurs
	local info = L.Info or {}
	local y = cy - S(10)
	if estMaire() and not L.Question then
		ligne({ { "Ta loterie tourne : tirage dans ", "KvnLoterie.Ligne", VC.doux }, { reste .. " s", "KvnLoterie.LigneFort", OR } }, x, y, alpha)
		return
	end
	if L.Reponse == "inscrit" then
		ligne({ { "Tu joues !", "KvnLoterie.LigneFort", VC.menthe },
			{ "  ·  tirage dans ", "KvnLoterie.Ligne", VC.doux }, { reste .. " s", "KvnLoterie.LigneFort", OR } }, x, y, alpha)
		return
	end
	if L.Reponse == "envoyee" then

		if RealTime() - (L.ReponseT or 0) > 2 then L.Reponse = "refusee" end
		ligne({ { "On t'inscrit…", "KvnLoterie.Ligne", VC.doux } }, x, y, alpha)
		return
	end
	if L.Reponse == "refusee" then
		ligne({ { "Pas inscrit : il faut ", "KvnLoterie.Ligne", VC.doux }, { argent(info.mise), "KvnLoterie.LigneFort", OR },
			{ " sur toi.", "KvnLoterie.Ligne", VC.doux } }, x, y, alpha)
		return
	end
	if not L.Question or L.Question.fermee then
		ligne({ { "Tirage dans ", "KvnLoterie.Ligne", VC.doux }, { reste .. " s", "KvnLoterie.LigneFort", OR } }, x, y, alpha)
		return
	end
	local kh = S(24)
	local wt = KAVEN.Annonces.VerreTouche(x, cy - kh / 2, nomTouche(), kh, "KvnLoterie.Touche")
	texte("Je joue", "KvnLoterie.LigneFort", x + wt + S(10), y, VC.texte, alpha)
	local fin = "sinon, laisse passer"
	surface.SetFont("KvnLoterie.Petit")
	local lp, hp = surface.GetTextSize(fin)
	texte(fin, "KvnLoterie.Petit", x + w - lp, cy - hp / 2, VC.faible, alpha)
end

local function dessiner(pnl, w, h)
	local A = KAVEN.Annonces
	if not (A and A.VerreFond and A.VerreCouleurs) then error("verre des annonces absent") end
	local VC = A.VerreCouleurs
	ecranX, ecranY = pnl:LocalToScreen(0, 0)
	local t = RealTime()
	local info = L.Info or {}
	local fin = L.Resultat ~= nil

	local entree = math.Clamp((t - (L.Debut or t)) / 0.3, 0, 1)
	local finT = fin and L.Resultat or ((L.Fin or t + 30) + 1.5)
	local alpha = math.min(entree, math.Clamp((finT - t) / 0.3, 0, 1))
	local ox = S(MARGE) - math.Round(S(24) * (1 - entree) ^ 3)
	local oy = S(MARGE)
	local cw = S(LARGEUR)
	local hauteur = S(fin and HAUT_FIN or HAUT_OUVERTE)


	local total = 30
	local reste = math.max(0, (L.Fin or t) - t)
	local fil = not fin and math.Clamp(reste / total, 0, 1) or nil

	surface.SetAlphaMultiplier(alpha)
	local tcx, tcy = ox + S(18) + S(22), oy + S(18) + S(22)
	A.VerreFond(ox, oy, cw, hauteur, false, fil, reste < 6 and ROUGE or OR)
	A.VerreTuile(tcx, tcy, S(44), OR, "ticket", true)

	local ix, px = ox + S(76), ox + S(18)
	texte(fin and "Loterie · le tirage" or "Loterie de la mairie", "KvnLoterie.Source", ix, oy + S(19), OR_TEINTE, 1)
	local maire = info.maire ~= nil and info.maire ~= "" and ("lancée par " .. info.maire) or "lancée par le maire"
	texte(tenir(maire, "KvnLoterie.Petit", cw - S(76) - S(18)), "KvnLoterie.Petit", ix, oy + S(39), VC.faible, 1)

	if fin then
		if info.gagnant == nil or info.gagnant == "" then
			titre({ { "Personne n'a joué" } }, px, oy + S(74), 1)
			ligne({ { "La cagnotte reste vide cette fois.", "KvnLoterie.Ligne", VC.doux } }, px, oy + S(108), 1)
		elseif info.toi then
			titre({ { "Tu gagnes " }, { argent(info.gain), true } }, px, oy + S(74), 1)
			ligne({ { "Dans ta poche. Fais attention en rentrant.", "KvnLoterie.LigneFort", VC.menthe } }, px, oy + S(108), 1)
		else
			titre({ { tenir(info.gagnant, "KvnLoterie.Titre", cw - S(36)) } }, px, oy + S(74), 1)
			ligne({ { "remporte ", "KvnLoterie.Ligne", VC.doux }, { argent(info.gain), "KvnLoterie.LigneFort", OR },
				{ "  ·  " .. (info.joueurs or 0) .. " joueurs", "KvnLoterie.Ligne", VC.doux } }, px, oy + S(108), 1)
		end
		surface.SetAlphaMultiplier(1)
		return
	end


	if info.mise then
		titre({ { "Ticket à " }, { argent(info.mise), true } }, px, oy + S(74), 1)
	else
		ligne({ { tenir(L.Question and L.Question.texte or "Loterie ouverte", "KvnLoterie.LigneFort", cw - S(36)), "KvnLoterie.LigneFort", VC.texte } },
			px, oy + S(80), 1)
	end
	local n = info.joueurs or 0
	ligne({ { "Cagnotte ", "KvnLoterie.Ligne", VC.doux }, { argent(n * (info.mise or 0)), "KvnLoterie.LigneFort", OR },
		{ "  ·  " .. n .. (n > 1 and " joueurs" or " joueur"), "KvnLoterie.Ligne", VC.doux } }, px, oy + S(108), 1)

	ligneAction(px, oy + S(150), cw - S(36), 1, math.ceil(reste))
	surface.SetAlphaMultiplier(1)
end

local function panneau()
	if IsValid(L.Panneau) then return L.Panneau end
	local p = vgui.Create("DPanel")
	p:SetPaintBackground(false)
	p:SetKeyboardInputEnabled(false)
	p:SetMouseInputEnabled(false)
	p:SetSize(S(LARGEUR) + 2 * S(MARGE), S(HAUT_OUVERTE) + 2 * S(MARGE))
	p:SetPos(S(24) - S(MARGE), math.Round(ScrH() / 2 - S(HAUT_OUVERTE) / 2) - S(MARGE))
	p.Paint = function(pnl, w, h)
		local ok, err = pcall(dessiner, pnl, w, h)
		surface.SetAlphaMultiplier(1)
		render.SetStencilEnable(false)
		render.SetScissorRect(0, 0, 0, 0, false)
		if not ok then casse(err) end
	end
	L.Panneau = p
	return p
end





L.RANG_ZONE = 40
local function placer(p)
	local Z = KAVEN.Zones
	local x, y = p:GetPos()
	p.kvnY0 = p.kvnY0 or y
	local w, h = p:GetSize()
	local ny = p.kvnY0
	if Z and Z.Sous then ny = Z.Sous("loterie", x, p.kvnY0, w, h, L.RANG_ZONE, S(8)) end
	ny = math.min(ny, ScrH() - h - S(8))
	if ny ~= y then p:SetPos(x, ny) end
	if Z and Z.Poser then Z.Poser("loterie", x, ny, w, h, L.RANG_ZONE) end
end
L.Placer = placer


timer.Create("kaven_loterie", 0.25, 0, function()
	if L.Casse then return end
	local voir = L.Visible() and not (gui.IsGameUIVisible and gui.IsGameUIVisible())
	if voir then
		local p = panneau()
		if not p:IsVisible() then p:SetVisible(true) end
		placer(p)
	else
		if IsValid(L.Panneau) and L.Panneau:IsVisible() then L.Panneau:SetVisible(false) end
		if not L.Visible() and (L.Info or L.Question or L.Resultat) then
			prendreTouche(false)
			L.Fermer()
		end
	end
end)




concommand.Add("kvn_loterie_demo", function()
	L.Casse = nil
	L.Fermer()
	recu({ etat = "ouverte", mise = 10000, joueurs = 0, duree = 30, maire = "Thomas White", gagnant = "", gain = 0, toi = false })
	L.Question_("Loterie ouverte. Tu participes pour 10 000 $ ?", "demo")
	for i = 1, 6 do
		timer.Simple(i * 2.5, function()
			if L.Info and L.Info.etat ~= "fin" then
				recu({ etat = "compte", mise = 10000, joueurs = i * 3, duree = math.max(0, 30 - i * 2.5), maire = "Thomas White",
					gagnant = "", gain = 0, toi = L.Reponse == "envoyee" })
			end
		end)
	end
	timer.Simple(30, function()
		recu({ etat = "fin", mise = 10000, joueurs = 18, duree = 0, maire = "Thomas White", gagnant = "Rico Dallas", gain = 180000, toi = false })
	end)
end)

