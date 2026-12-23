-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/91b-createurs.lua


















KAVEN.Createurs = KAVEN.Createurs or {}
local CR = KAVEN.Createurs
local N = KAVEN.Net

CR.Touche = KEY_F11





function CR.Ouvrir(source)
	local BJ, B = KAVEN.BoutiqueJeu, KAVEN.Boutique
	CR.DerniereSource = source
	if BJ and BJ.Actif and BJ.Actif() and BJ.Ouvrir then return BJ.Ouvrir({}, CR.Source or "createurs") end
	if B and B.OuvrirNavigateur then B.OuvrirNavigateur({}, CR.Source or "createurs") end
end


function CR.Ouvert()
	local BJ = KAVEN.BoutiqueJeu
	return (BJ and BJ.Ouvert and BJ.Ouvert() and BJ.Lieu and BJ.Lieu() == "createurs") == true
end





local chatOuvert = false
hook.Add("StartChat", "kaven_createurs", function() chatOuvert = true end)
hook.Add("FinishChat", "kaven_createurs", function() chatOuvert = false end)


local function enTrainDeTaper()
	if chatOuvert then return true end
	local cb = scb and scb.chatbox
	if IsValid(cb) and cb.hidden == false then return true end
	if gui.IsConsoleVisible and gui.IsConsoleVisible() then return true end

	local BJ = KAVEN.BoutiqueJeu
	if BJ and BJ.Saisie and BJ.Saisie() then return true end
	local focus = vgui.GetKeyboardFocus()
	return IsValid(focus) and focus:GetClassName() == "TextEntry"
end

local appuye = false
hook.Add("Think", "kaven_createurs_touche", function()
	local bas = input.IsKeyDown(CR.Touche)
	if bas and not appuye and not gui.IsGameUIVisible() and not enTrainDeTaper() then
		local BJ = KAVEN.BoutiqueJeu
		if BJ and BJ.Ouvert and BJ.Ouvert() then

			if CR.Ouvert() then BJ.Fermer() else CR.Ouvrir("touche") end
			surface.PlaySound("buttons/button14.wav")
		elseif not vgui.CursorVisible() then

			CR.Ouvrir("touche")
			surface.PlaySound("buttons/button14.wav")
		end
	end
	appuye = bas
end)


N.Recevoir("kvn.createurs.ouvrir", function(d) CR.Ouvrir(d.source ~= "" and d.source or "commande") end)



CR.Recus = CR.Recus or {}

N.Recevoir("kvn.createurs.moment", function(d)
	if CR.Recus[d.id] then return end
	CR.Recus[d.id] = true
	local m = {
		id = d.id, genre = d.genre, vues = d.vues or 0, kristaux = d.kristaux or 0, bonus = d.bonus or 0,
		palier = d.palier or 0, videos = d.videos or 0, total = d.total or 0, jaime = d.jaime or 0, requis = d.requis or 0,
		raison = d.raison or "", texte = d.texte or "", recu = RealTime(),
	}
	local T = CR.Textes
	m.textes = T and T.Moment and T.Moment(m)
	if not m.textes then return end
	local D = CR.Dessin
	if D and D.Montrer then
		D.Montrer(m)
	else

		notification.AddLegacy(m.textes.chat or (string.gsub(m.textes.petit or "", "\n", " ")), NOTIFY_GENERIC, 8)
		surface.PlaySound("garrysmod/save_load4.wav")
		CR.Vu(m)
	end
end)


function CR.Vu(m)
	if m.vuDit then return end
	m.vuDit = true
	N.Envoyer("kvn.createurs.vu", { id = m.id })
	local t = m.textes and m.textes.chat
	if t and t ~= "" then
		local C = KAVEN.Charte or {}
		chat.AddText(C.Turquoise or Color(34, 201, 190), "Créateurs KAVEN · ", C.Craie or color_white, t)
	end
end



local function auSalon()
	local T, p = KAVEN.Terminal, LocalPlayer()
	return T and T.EstAFK and IsValid(p) and T.EstAFK(p) or false
end

N.Recevoir("kvn.createurs.annonce", function(d)

	local cv = GetConVar("kvn_annonces")
	if cv and not cv:GetBool() then return end
	if auSalon() then return end
	local D = CR.Dessin
	if D and D.Annoncer then D.Annoncer(d) end
end)





local EXEMPLES = {
	gain = { genre = "gain", kristaux = 400, palier = 5000, vues = 5000, total = 1000, videos = 1, texte = "L'URSSAF contrôle le commissariat sur Gmod" },
	tranche = { genre = "gain", kristaux = 200, vues = 3000, total = 600, videos = 1, texte = "L'URSSAF contrôle le commissariat sur Gmod" },
	bonus = { genre = "gain", kristaux = 500, bonus = 300, palier = 1000, vues = 1000, total = 200, videos = 1, texte = "Le GIGN débarque en plein braquage" },
	gros = { genre = "gain", kristaux = 400, palier = 10000, vues = 10000, total = 2000, videos = 1, texte = "L'URSSAF contrôle le commissariat sur Gmod" },
	somme = { genre = "gain", kristaux = 1400, palier = 5000, videos = 4 },
	liaison = { genre = "liaison" },
	premiere = { genre = "premiere", videos = 1 },
	video = { genre = "video", videos = 1 },
	palier = { genre = "palier", palier = 25000, vues = 25600, videos = 1 },
	record = { genre = "record", vues = 82300 },
	attente = { genre = "attente", vues = 2700, jaime = 19, raison = "ratio" },
}
local ORDRE = { "gain", "tranche", "bonus", "gros", "liaison", "video", "attente" }
local idDemo = 2000000000

concommand.Add("kvn_createurs_demo", function(_, _, args)
	local liste = args[1] and { args[1] } or ORDRE
	for _, g in ipairs(liste) do
		local e = EXEMPLES[g]
		if e then
			idDemo = idDemo + 1
			local m = table.Copy(e)
			m.id, m.recu, m.demo = idDemo, RealTime(), true
			for _, k in ipairs({ "vues", "kristaux", "bonus", "palier", "videos", "total", "jaime" }) do m[k] = m[k] or 0 end
			m.texte, m.raison = m.texte or "", m.raison or ""
			m.textes = CR.Textes and CR.Textes.Moment(m)
			if m.textes and CR.Dessin and CR.Dessin.Montrer then CR.Dessin.Montrer(m) end
		end
	end
end)

local ANNONCES = {
	annonce = { genre = "palier", nom = "Sacha Koval", vues = 10000, avant = 5000, kristaux = 2000 },
	mega = { genre = "palier", nom = "Sacha Koval", vues = 100000, avant = 50000, kristaux = 20000 },
	rappel = { genre = "rappel", variante = 2, nombre = 4 },
	record = { genre = "record", nom = "Kevin_du_92", vues = 82300 },
	liaison = { genre = "liaison", nom = "Enzo Marchal" },
	liaisons = { genre = "liaisons", nom = "Enzo Marchal", nombre = 2 },
	premiere = { genre = "premiere", nom = "Lina Moreau" },
	top = { genre = "rappel", variante = 11, nom = "Kevin_du_92", vues = 82300 },
}

concommand.Add("kvn_createurs_demo_annonce", function(_, _, args)
	local d = table.Copy(ANNONCES[args[1] or "annonce"] or ANNONCES.annonce)
	d.variante, d.nom, d.handle = d.variante or 0, d.nom or "", d.handle or ""
	d.vues, d.nombre, d.kristaux, d.avant = d.vues or 0, d.nombre or 0, d.kristaux or 0, d.avant or 0
	d.kpt, d.vpt, d.bk, d.bv = 200, 1000, 300, 1000

	local p = LocalPlayer()
	d.compte = IsValid(p) and p:SteamID64() or ""
	if tonumber(args[2]) then d.variante = tonumber(args[2]) end
	if CR.Dessin and CR.Dessin.Annoncer then CR.Dessin.Annoncer(d, true) end
end)

