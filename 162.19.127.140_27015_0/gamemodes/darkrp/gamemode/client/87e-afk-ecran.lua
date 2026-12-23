-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87e-afk-ecran.lua


























local N = KAVEN.Net
local D = KAVEN.AFKDessin
local E = KAVEN.AFKEcran or {}
KAVEN.AFKEcran = E


if IsValid(E.Panneau) then E.Panneau:Remove() end
E.Panneau, E.Ouvert, E.JeuOuvert = nil, false, false
E.Etat, E.Recu, E.Evenement, E.Message = E.Etat, E.Recu, nil, nil

local SONS = CreateClientConVar("kvn_afk_sons", "1", true, false, "Écran AFK : les sons (paie, jackpot, Snake)", 0, 1)



local function config()
	if E.Cfg then return E.Cfg end
	local A = KAVEN.AFK or {}
	local paliers = {}
	for _, p in ipairs(A.Paliers or { { 0, 1 } }) do paliers[#paliers + 1] = { t = p[1], m = p[2] } end
	local V = KAVEN.VIP
	E.Cfg = {
		gain = A.Gain or 12750,
		intervalle = A.Intervalle or 900,
		heuresMax = math.floor((A.MinutesParJour or 720) / 60),
		kristauxParHeure = V and V.Kristaux and V.Kristaux.AfkParHeure or 15,
		paliers = paliers,
	}
	return E.Cfg
end




local SON = {
	paie = { "garrysmod/content_downloaded.wav", 100, 0.5 },
	jackpot = { "garrysmod/save_load4.wav", 100, 0.7 },
	kristal = { "garrysmod/ui_return.wav", 110, 0.5 },
	manger = { "buttons/blip1.wav", 130, 0.3 },
	perdu = { "buttons/button10.wav", 80, 0.3 },
	record = { "garrysmod/save_load1.wav", 100, 0.6 },
	clic = { "garrysmod/ui_click.wav", 100, 0.45 },
}
local function jouer(nom)
	local s = SON[nom]
	local lp = LocalPlayer()
	if not (s and SONS:GetBool() and IsValid(lp)) then return end
	lp:EmitSound(s[1], 0, s[2], s[3], CHAN_AUTO)
end
E.Jouer = jouer



local S = KAVEN.AFKSerpent
S.Son = jouer
S.Envoyer = function(op, score)
	N.Envoyer("kvn.afk.serpent", { op = op, score = math.Clamp(math.floor(score or 0), 0, 1000) })
end



local function evenement(genre, texte)
	E.Evenement = { genre = genre, texte = texte, debut = RealTime(), fin = RealTime() + 4 }
end

local function message(texte)
	if not texte or texte == "" then return end
	local fin = RealTime() + math.Clamp(#texte * 0.07, 4, 9)
	E.Message = { texte = texte, debut = RealTime(), fin = fin }
	E.Attente = false
end
E.Dire = message



local function zoneSous(mx, my)
	local V = KAVEN.AFKVues
	local x, y = (mx - D.ox) / D.k, (my - D.oy) / D.k
	local zones = E.JeuOuvert and { "fermerJeu" } or { "sons", "revenir", "jouer" }
	for _, nom in ipairs(zones) do
		local z = V.Zones[nom]
		if x >= z[1] and x <= z[1] + z[3] and y >= z[2] and y <= z[2] + z[4] then return nom end
	end
	return nil
end

local ACTIONS = {
	sons = function()
		RunConsoleCommand("kvn_afk_sons", SONS:GetBool() and "0" or "1")
		E.SonsOn = not SONS:GetBool()
	end,
	revenir = function()
		if E.Attente then return end
		E.Attente = true
		timer.Create("kaven_afk_ecran_attente", 2.5, 1, function() E.Attente = false end)
		N.Envoyer("kvn.afk.quitter", {})
	end,
	jouer = function() E.JeuOuvert = true end,
	fermerJeu = function()
		S.Arreter()
		E.JeuOuvert = false
	end,
}

E.Actions = ACTIONS



local function creer()
	if IsValid(E.Panneau) then return end
	D.Mesurer()
	local p = vgui.Create("EditablePanel")
	E.Panneau = p
	p:SetPos(0, 0)
	p:SetSize(ScrW(), ScrH())

	p:MakePopup()
	p:SetKeyboardInputEnabled(false)
	p:SetMouseInputEnabled(true)
	E.Ouverture, E.Fermeture = RealTime(), nil
	E.SonsOn = SONS:GetBool()

	p.Think = function(self)
		local mx, my = gui.MousePos()
		local z = zoneSous(mx, my)
		if z ~= E.Survol then
			E.Survol = z
			self:SetCursor(z and "hand" or "arrow")
		end
	end
	p.OnMousePressed = function(_, bouton)
		if bouton ~= MOUSE_LEFT then return end
		E.Appui = zoneSous(gui.MousePos())
	end
	p.OnMouseReleased = function(_, bouton)
		if bouton ~= MOUSE_LEFT then return end
		local z = zoneSous(gui.MousePos())
		local appui = E.Appui
		E.Appui = nil

		if z and z == appui and ACTIONS[z] then
			jouer("clic")
			ACTIONS[z]()
		end
	end

	p.Paint = function(self, w, h)

		local t = RealTime()
		if E.Fermeture then
			D.Fondu = 1 - math.Clamp((t - E.Fermeture) / 0.2, 0, 1)
		else
			D.Fondu = D.Sortie((t - E.Ouverture) / 0.25)
		end


		local V = KAVEN.AFKVues
		local fondu = D.Fondu
		D.Fondu = 1
		V.Fond(w, h, not E.JeuOuvert, t - (E.Ouverture or t) + (E.VueDepart or 0) * V.DUREE)
		D.Fondu = fondu
		local ok, err = pcall(V.Ecran, E, config())
		if not ok and not E.ErreurDessin then E.ErreurDessin = true ErrorNoHalt("[KAVEN] écran AFK : " .. tostring(err) .. "\n") end
		if E.JeuOuvert then
			S.Tick()
			ok, err = pcall(V.Jeu, E)
			if not ok and not E.ErreurJeu then E.ErreurJeu = true ErrorNoHalt("[KAVEN] Snake : " .. tostring(err) .. "\n") end
		end
		D.Fondu = 1
	end



	p.PaintOver = function()
		if E.JeuOuvert then return end
		local tab = hook.GetTable().HUDPaint
		local f = tab and tab.kvn_chat
		if f then
			local ok, err = pcall(f)
			if not ok and not E.ErreurChat then E.ErreurChat = true MsgN("[KAVEN] écran AFK, chat : " .. tostring(err)) end
		end
	end
end




local REFUSEES = { ["+menu"] = true, ["+menu_context"] = true, gm_showhelp = true, gm_showteam = true, gm_showspare1 = true,
	gm_showspare2 = true, noclip = true, ["+use"] = true, ["impulse 100"] = true, ["+zoom"] = true }


local TOUCHES = {
	{ "h", { KEY_UP, KEY_Z, KEY_W } }, { "b", { KEY_DOWN, KEY_S } },
	{ "g", { KEY_LEFT, KEY_Q, KEY_A } }, { "d", { KEY_RIGHT, KEY_D } }, { "espace", { KEY_SPACE } },
}
local tenues = {}

local function clavierLibre()
	if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() then return false end
	if KvnChat and KvnChat.Ouvert and KvnChat.Ouvert() then return false end
	return true
end





local function brancherVue()
	hook.Add("RenderScene", "kaven_afk_ecran", function()
		if not IsValid(E.Panneau) then return end
		render.Clear(D.LUT[D.P.fond.r], D.LUT[D.P.fond.g], D.LUT[D.P.fond.b], 255, true, true)
		return true
	end)
end


local function debrancherVue()
	hook.Remove("RenderScene", "kaven_afk_ecran")
end

local function brancher()
	brancherVue()

	hook.Add("HUDShouldDraw", "kaven_afk_ecran", function() return false end)
	hook.Add("PlayerBindPress", "kaven_afk_ecran", function(_, bind)
		if REFUSEES[string.lower(bind or "")] then return true end
	end)
	hook.Add("Think", "kaven_afk_ecran", function()
		if not E.JeuOuvert then
			if next(tenues) then tenues = {} end
			return
		end
		local libre = clavierLibre()
		for _, t in ipairs(TOUCHES) do
			local bas = false
			if libre then for _, k in ipairs(t[2]) do if input.IsKeyDown(k) then bas = true break end end end
			if bas and not tenues[t[1]] then S.Touche(t[1]) end
			tenues[t[1]] = bas or nil
		end
	end)

	timer.Create("kaven_afk_ecran_menus", 0.25, 0, function()
		local M = KAVEN.Menus
		if not (M and M.Ouverts) then return end
		for nom in pairs(M.Ouverts("tab")) do
			for _, m in ipairs(M.Liste or {}) do
				if m.nom == nom then pcall(m.fermer) end
			end
		end
	end)








	E.NotifsDepuis = RealTime()
	timer.Create("kaven_afk_ecran_notifs", 0.1, 0, function()
		local NF = KvnNotif
		local pile = NF and NF.Pile
		if not (istable(pile) and E.NotifsDepuis) then return end
		for i = #pile, 1, -1 do
			local n = pile[i]
			if istable(n) and (tonumber(n.ne) or 0) >= E.NotifsDepuis then
				if (n.genre == "erreur" or n.genre == "attention") and n.texte then message(tostring(n.texte)) end
				table.remove(pile, i)
			end
		end
	end)
end

local function debrancher()
	hook.Remove("HUDShouldDraw", "kaven_afk_ecran")
	hook.Remove("PlayerBindPress", "kaven_afk_ecran")
	hook.Remove("Think", "kaven_afk_ecran")
	timer.Remove("kaven_afk_ecran_menus")
	timer.Remove("kaven_afk_ecran_notifs")
	E.NotifsDepuis = nil
	tenues = {}
end

function E.Ouvrir()
	timer.Remove("kaven_afk_ecran_fin")
	if E.Ouvert and IsValid(E.Panneau) and not E.Fermeture then return end
	E.Ouvert = true
	local M = KAVEN.Menus
	if M and M.FermerAutres then M.FermerAutres("afk") end
	if IsValid(E.Panneau) then E.Fermeture = nil E.Ouverture = RealTime() else creer() end

	E.VueDepart = math.random(0, #KAVEN.AFKVues.FONDS - 1)
	brancher()
end

function E.Fermer()
	if not E.Ouvert then return end
	E.Ouvert, E.Attente = false, false
	if E.JeuOuvert then S.Arreter() end
	E.JeuOuvert = false
	debrancher()
	E.Fermeture = RealTime()

	timer.Create("kaven_afk_ecran_fin", 0.22, 1, function()
		if not E.Ouvert and IsValid(E.Panneau) then E.Panneau:Remove() E.Panneau = nil end
		if not E.Ouvert then debrancherVue() end
		E.Etat, E.Evenement, E.Message = nil, nil, nil
	end)
end


hook.Add("OnScreenSizeChanged", "kaven_afk_ecran", function()
	D.Mesurer()
	if IsValid(E.Panneau) then E.Panneau:SetSize(ScrW(), ScrH()) end
end)



N.Recevoir("kvn.afk.etat", function(d)
	if d.actif then
		E.Etat, E.Recu = d, RealTime()
		KAVEN.AFKVues.Sale = true
		E.Ouvrir()
	else
		E.Fermer()
	end
end)

N.Recevoir("kvn.afk.evt", function(d)
	if not E.Ouvert then return end
	if d.op == 1 then
		if d.jackpot then evenement("jackpot", "Jackpot ×5  +" .. KAVEN.AFKVues.argent(d.a or 0))
		else evenement("paie", "+" .. KAVEN.AFKVues.argent(d.a or 0)) end
		jouer(d.jackpot and "jackpot" or "paie")
	elseif d.op == 3 then
		evenement("kristal", "+" .. (d.a or 0) .. " Kristaux")
		jouer("kristal")
	elseif d.op == 4 or d.op == 5 then
		message(d.texte)
	end
end)

N.RecevoirBrut("kvn.afk.classement", function()
	local c = { record = net.ReadUInt(10), semaine = net.ReadUInt(10), rang = net.ReadUInt(12), liste = {} }
	for i = 1, net.ReadUInt(4) do
		c.liste[i] = { nom = net.ReadString(), score = net.ReadUInt(10), moi = net.ReadBool() }
	end
	E.Classement = c
	if c.record > (S.Record or 0) then S.Record = c.record end
end)




E.Avant = E.Avant or {}
N.RecevoirBrut("kvn.afk.metiers", function()
	local t = {}
	for _ = 1, net.ReadUInt(8) do
		local idx, equipe = net.ReadUInt(13), net.ReadUInt(10)
		t[idx] = equipe
	end
	E.Avant = t
end)


local A = KAVEN.AFK or {}
KAVEN.AFK = A
function A.MetierVu(p)
	if not IsValid(p) then return nil end
	if TEAM_AFK and p:Team() == TEAM_AFK then
		local avant = E.Avant[p:EntIndex()]
		local t = avant and RPExtraTeams and RPExtraTeams[avant]
		if t then return t end
	end
	return p.getJobTable and p:getJobTable() or nil
end

