-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_chat.lua








local K = KvnChat
local D, C, E, L = K.D, K.C, K.Emojis, K.Lignes
local MSG = K.Messages

K.Origine = K.Origine or {
	AddText = chat.AddText, AddNonParsedText = chat.AddNonParsedText, Open = chat.Open, Close = chat.Close,
	GetChatBoxPos = chat.GetChatBoxPos, GetChatBoxSize = chat.GetChatBoxSize,
}
local O = K.Origine






local geo, sale = {}, true
for _, nom in ipairs({ "kvn_chat_x", "kvn_chat_bas", "kvn_chat_l", "kvn_chat_h" }) do
	cvars.AddChangeCallback(nom, function() sale = true end, "kvn_chat_geo")
end
function K.Geometrie()
	local RG = K.Reglages
	local sw, sh = ScrW(), ScrH()
	if not sale and geo.sw == sw and geo.sh == sh and geo.gen == D.Gen then return geo end
	sale = false
	geo.sw, geo.sh, geo.gen = sw, sh, D.Gen
	local k = D.k
	local w = math.Clamp(math.Round(RG.l:GetFloat() * sw), math.Round(340 * k), math.Round(sw * 0.6))
	local h = math.Clamp(math.Round(RG.h:GetFloat() * sh), math.Round(190 * k), math.Round(sh * 0.8))
	local x = math.Clamp(math.Round(RG.x:GetFloat() * sw), 0, sw - w)
	local bas = math.Clamp(math.Round(RG.bas:GetFloat() * sh), h, sh)
	geo.x, geo.y, geo.w, geo.h = x, bas - h, w, h
	geo.entete = math.Round(32 * k)
	geo.saisie = math.Round(40 * k)
	geo.marge = math.Round(14 * k)
	geo.pied = math.Round(10 * k)

	geo.mx, geo.my = x + geo.marge, geo.y + geo.entete
	geo.mw = w - 2 * geo.marge
	geo.mh = h - geo.entete - geo.saisie - geo.pied - math.Round(6 * k)
	return geo
end




local glisse = { h = 0, t = 0 }
local DUREE_GLISSE = 0.16

function K.Glissement(maintenant)
	if glisse.h == 0 then return 0 end
	local f = (maintenant - glisse.t) / DUREE_GLISSE
	if f >= 1 then glisse.h = 0 return 0 end
	f = 1 - (1 - f) * (1 - f)
	return glisse.h * (1 - f)
end


function K.Nouveau(m, repete)
	local g = K.Geometrie()
	local mise = L.Mise(m, g.mw)
	if not repete then
		local maintenant = RealTime()
		glisse.h = K.Glissement(maintenant) + mise.h
		glisse.t = maintenant
	end
	if K.Fenetre and K.Fenetre.Nouveau then K.Fenetre.Nouveau(m, mise, repete) end
end



local function versConsole(args)

	args[#args + 1] = "\n"
	MsgC(unpack(args))
end

local function estCouleur(v)
	return istable(v) and isnumber(v.r) and isnumber(v.g) and isnumber(v.b)
end


local function ajouterTexte(analyser, ...)
	local n = select("#", ...)
	local args = { ... }
	local pieces, console = {}, {}
	local couleur = C.Craie
	for i = 1, n do
		local v = args[i]
		if estCouleur(v) then
			couleur = D.Lisible(v)
			console[#console + 1] = v
		elseif isstring(v) or isnumber(v) then
			v = tostring(v)
			if analyser then L.TexteSimple(pieces, v, couleur) else pieces[#pieces + 1] = { k = "t", t = v, c = couleur } end
			console[#console + 1] = v
		elseif IsEntity(v) then
			if IsValid(v) and v:IsPlayer() then
				local c = team.GetColor(v:Team())
				pieces[#pieces + 1] = { k = "t", t = v:Nick(), c = D.Lisible(c), f = "nom", joueur = v }
				console[#console + 1] = c
				console[#console + 1] = v:Nick()
			else
				local t = IsValid(v) and v:GetClass() or (v == game.GetWorld() and "Console" or "NULL")
				pieces[#pieces + 1] = { k = "t", t = t, c = couleur }
				console[#console + 1] = t
			end
		elseif v ~= nil then
			pieces[#pieces + 1] = { k = "t", t = tostring(v), c = couleur }
		end
	end
	versConsole(console)
	if #pieces > 0 then L.Ajouter(pieces) end
end

function chat.AddText(...) ajouterTexte(true, ...) end
function chat.AddNonParsedText(...) ajouterTexte(false, ...) end







function K.Etiquette(ply)
	local g = K.Grade(ply)

	if g then return { t = g.nom, c = D.Lisible(g.couleur or C.LagonClair), chemin = g.badgeChat or g.badge } end
	local V = KAVEN and KAVEN.VIP
	if V and V.Palier then
		local ok, carte = pcall(V.Palier, ply)
		if ok and carte == "Carte Black" then return { t = "Black", c = C.Iris[4], fx = "arc", chemin = "data:e_carte_black" } end
		if ok and carte == "Carte Platine" then return { t = "Platine", c = C.Platine, chemin = "data:e_carte_platine" } end
		if ok and carte == "Carte Gold" then return { t = "Gold", c = C.Gold, chemin = "data:e_carte_gold" } end
	end
	local v = K.GradeVip(ply)
	if v then return { t = v.nom, c = D.Lisible(v.couleur or C.LagonClair), chemin = v.badge } end
	return nil
end




local CANAUX = {
	hrp = { "HRP", Color(78, 168, 240) }, ooc = { "HRP", Color(78, 168, 240) },
	pm = { "MP", Color(255, 122, 198) }, mp = { "MP", Color(255, 122, 198) },
	chuchotement = { "CHUCHOTE", Color(150, 172, 178) }, whisper = { "CHUCHOTE", Color(150, 172, 178) },
	cri = { "CRIE", Color(255, 154, 90) }, yell = { "CRIE", Color(255, 154, 90) },
	groupe = { "GROUPE", Color(102, 214, 128) }, group = { "GROUPE", Color(102, 214, 128) },
	["annonce officielle"] = { "OFFICIEL", Color(255, 209, 102) },
	annonce = { "ANNONCE", Color(255, 209, 102) }, advert = { "ANNONCE", Color(255, 209, 102) },
	demande = { "DEMANDE", Color(240, 106, 90) },
	["rétrogradation"] = { "RÉTROGRADATION", Color(240, 106, 90) },
}
local radios = {}
local function canalDe(prefixe)
	local lab, reste = string.match(prefixe, "^%((.-)%)%s*(.*)$")
	if not lab then lab, reste = string.match(prefixe, "^%[(.-)%]%s*(.*)$") end
	if not lab or lab == "" then return nil, prefixe end
	local cle = string.lower(lab)
	local c = CANAUX[cle]
	if not c then
		local n = string.match(cle, "^radio%s*(%d+)$")
		if n then
			c = radios[n] or { "RADIO " .. n, C.Lagon }
			radios[n] = c
		end
	end

	if not c then
		c = { lab, C.CraieFaible }
		CANAUX[cle] = c
	end
	return c, (reste ~= "" and reste or prefixe)
end
K.CanalDe = canalDe


function K.Mentionne(texte)
	local moi = LocalPlayer()
	if not IsValid(moi) then return false end
	local t = string.lower(texte)
	local nom = string.lower(moi:Nick())
	if #nom >= 3 and string.find(t, nom, 1, true) then return true end
	local premier = string.match(nom, "^[^%s]+")
	return premier ~= nil and #premier >= 4 and premier ~= nom and string.find(t, premier, 1, true) ~= nil
end

local recu = {}



local EQUIPE = { "ÉQUIPE", Color(102, 214, 128) }
local MORT = { "MORT", Color(240, 106, 90) }



local function qui(pieces, ply)
	if not ply:IsBot() then pieces[#pieces + 1] = { k = "a", sid = ply:SteamID64() } end
	local tag = K.Etiquette(ply)
	if tag then
		if tag.chemin then pieces[#pieces + 1] = { k = "i", chemin = tag.chemin } end
		pieces[#pieces + 1] = { k = "r", t = tag.t, c = tag.c, fx = tag.fx }
	end
end

function K.MessageJoueur(ply, texte, equipe, mort, prefixe, col1, col2)
	texte = tostring(texte or "")
	local valide = IsValid(ply) and ply:IsPlayer() and not recu.sansJoueur
	local pieces = {}
	local nom = (isstring(prefixe) and prefixe ~= "") and prefixe or (valide and ply:Nick()) or "Console"
	local canal
	canal, nom = canalDe(nom)
	if not canal and equipe then canal = EQUIPE end
	if canal then pieces[#pieces + 1] = { k = "c", t = canal[1], c = canal[2] } end
	if mort then pieces[#pieces + 1] = { k = "c", t = MORT[1], c = MORT[2] } end
	if valide then qui(pieces, ply) end
	local cn = D.Lisible((estCouleur(col1) and col1) or (valide and team.GetColor(ply:Team())) or C.LagonClair)
	pieces[#pieces + 1] = { k = "t", t = nom, c = cn, f = "nom", joueur = valide and ply or nil }

	local droits = { couleurs = valide and K.PeutCouleurs(ply), gif = valide and K.PeutGif(ply) }
	local gif, gd, gf = K.Gif.Lire(texte)
	local corps = texte
	if gif then corps = string.Trim(string.sub(texte, 1, gd - 1) .. string.sub(texte, gf + 1)) end

	if corps ~= "" or not (gif and droits.gif) then pieces[#pieces + 1] = { k = "t", t = ": ", c = C.CraieDouce } end

	local ct = C.Craie
	if estCouleur(col2) and not (col2.r == 255 and col2.g == 255 and col2.b == 255) then ct = D.Lisible(col2) end
	L.Analyser(corps, ct, droits, pieces)
	if gif and droits.gif then pieces[#pieces + 1] = { k = "g", code = gif, joueur = ply } end

	L.Ajouter(pieces, {
		joueur = valide and ply or nil, sid = valide and ply:SteamID64() or nil, nom = nom,
		mention = valide and ply ~= LocalPlayer() and K.Mentionne(corps),
		brut = (canal and ("[" .. canal[1] .. "] ") or "") .. nom .. ": " .. corps
			.. ((gif and droits.gif) and (corps ~= "" and " " or "") .. "[GIF]" or ""),
	})
	versConsole({ cn, nom, C.Craie, ": " .. texte })
end





local function surChat(_, ply, texte, equipe, mort, prefixe, col1, col2)
	K.MessageJoueur(ply, texte, equipe, mort, prefixe, col1, col2)
	return true
end

local function surTexte(_, _, _, texte, genre)

	if genre == "joinleave" or genre == "namechange" then return true end

	if genre == "darkrp" then return false end
	if isstring(texte) and texte ~= "" then L.Ajouter({ { k = "t", t = texte, c = C.CraieDouce } }) MsgN(texte) end
	return true
end





local function recevoirDarkRP()
	local col1 = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
	local prefixe = net.ReadString()
	local ent = net.ReadEntity()
	local valide = IsValid(ent)
	local ply = valide and ent or LocalPlayer()
	if not IsValid(ply) then return end
	if prefixe == "" then
		prefixe = ply:Nick()
		if prefixe == "" then prefixe = ply:SteamName() end
	end
	local col2 = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
	local texte = net.ReadString()
	if texte ~= "" then
		recu.sansJoueur = not valide
		local ok, montre = pcall(hook.Call, "OnPlayerChat", GAMEMODE, ply, texte, false, not ply:Alive(), prefixe, col1, col2)
		recu.sansJoueur = nil

		if not ok then ErrorNoHalt("[KAVEN] chat : " .. tostring(montre) .. "\n") end
		if not ok or montre ~= true then ajouterTexte(false, col1, prefixe, col2, ": " .. texte) end
	else

		local montre = hook.Call("ChatText", GAMEMODE, "0", prefixe, prefixe, "darkrp")
		if montre ~= true then
			if valide then K.Action(ply, prefixe, col1) else ajouterTexte(false, col1, prefixe) end
		end
	end
	chat.PlaySound()
end


function K.Action(ply, texte, couleur)
	local pieces = {}
	if not ply:IsBot() then pieces[#pieces + 1] = { k = "a", sid = ply:SteamID64() } end
	local nom = ply:Nick()
	local reste = texte
	if nom ~= "" and string.sub(texte, 1, #nom) == nom then
		reste = string.sub(texte, #nom + 1)
		pieces[#pieces + 1] = { k = "t", t = nom, c = D.Lisible(estCouleur(couleur) and couleur or team.GetColor(ply:Team())), f = "nom", joueur = ply }
	end
	pieces[#pieces + 1] = { k = "t", t = reste, c = C.CraieDouce, f = "action" }
	L.Ajouter(pieces, { joueur = ply, sid = ply:SteamID64(), nom = nom, brut = texte })
	versConsole({ estCouleur(couleur) and couleur or C.Craie, texte })
end

function K.Brancher()
	local gm = GAMEMODE or GM
	if gm then
		gm.OnPlayerChat = surChat
		gm.ChatText = surTexte
	end
	if net.Receivers and net.Receivers["darkrp_chat"] then net.Receive("DarkRP_Chat", recevoirDarkRP) end
end
hook.Add("PostGamemodeLoaded", "kvn_chat", K.Brancher)


hook.Add("InitPostEntity", "kvn_chat_scb", function()
	if scb then MsgC(C.Corail, "[KAVEN] chat : la boite de chat SCB est encore installee, elle doit etre retiree.\n") end
end)
hook.Add("InitPostEntity", "kvn_chat", K.Brancher)
hook.Add("OnReloaded", "kvn_chat", K.Brancher)
K.Brancher()





hook.Add("HUDShouldDraw", "kvn_chat", function(nom)
	if nom == "CHudChat" or nom == "DarkRP_ChatReceivers" then return false end
end)



local TOUCHES = { messagemode = false, say = false, messagemode2 = true, say_team = true }
hook.Add("PlayerBindPress", "kvn_chat", function(_, bind, presse)
	local equipe = TOUCHES[bind]
	if equipe == nil then return end
	if presse then K.Ouvrir(equipe) end
	return true
end)

function K.Ouvert()
	return K.Fenetre ~= nil and K.Fenetre.Ouverte ~= nil and K.Fenetre.Ouverte()
end


function K.Ouvrir(equipe)
	if K.Ouvert() then return end
	if hook.Run("StartChat", equipe == true) == true then return end
	if K.Fenetre then K.Fenetre.Ouvrir(equipe == true) end
end

function K.Fermer()
	if not K.Ouvert() then return end
	K.Fenetre.Fermer()
	hook.Run("FinishChat")
end

function chat.Open(mode) K.Ouvrir(tonumber(mode) ~= 1) end
function chat.Close() K.Fermer() end
function chat.GetChatBoxPos()
	local g = K.Geometrie()
	return g.x, g.y
end
function chat.GetChatBoxSize()
	local g = K.Geometrie()
	return g.w, g.h
end

if O.Close then pcall(O.Close) end











K.Masques = K.Masques or {}
function K.Masquer(cle, oui)
	if oui then
		if not K.Masques[cle] then K.Masques[cle] = RealTime() end
		return
	end
	local depuis = K.Masques[cle]
	if not depuis then return end
	K.Masques[cle] = nil
	if next(K.Masques) then return end
	local maintenant = RealTime()
	for i = #MSG, math.max(1, #MSG - 40), -1 do
		local m = MSG[i]
		if m.t0 + m.duree > depuis then m.t0 = m.t0 + (maintenant - math.max(m.t0, depuis)) end
	end
end

hook.Add("HUDPaint", "kvn_chat", function()

	local cache = hook.Run("HUDShouldDraw", "KvnChat") == false
	if cache or K.Masques.hud then K.Masquer("hud", cache) end
	if K.Ouvert() or #MSG == 0 or next(K.Masques) then return end
	local g = K.Geometrie()
	local maintenant = RealTime()
	local y = g.my + g.mh + K.Glissement(maintenant)
	for i = #MSG, math.max(1, #MSG - 40), -1 do
		local m = MSG[i]
		local a = L.Opacite(m, maintenant)
		if a > 0 then
			local mise = L.Mise(m, g.mw)
			y = y - mise.h
			if y < g.y then break end
			L.Dessiner(m, g.mx, y, a, true)
		end
	end
end)





function K.Ligne(morceaux, o)
	o = o or {}
	local pieces, couleur = {}, C.Craie
	for _, m in ipairs(morceaux) do
		if estCouleur(m) then couleur = D.Lisible(m)
		elseif isstring(m) then L.TexteSimple(pieces, m, couleur)
		elseif istable(m) and m.emoji then
			if E.Existe(m.emoji) then pieces[#pieces + 1] = { k = "e", nom = m.emoji } end
		elseif istable(m) and m.t then
			pieces[#pieces + 1] = { k = "t", t = m.t, c = m.c and D.Lisible(m.c) or couleur, fx = m.arc and "arc" or nil,
				f = m.gras and "nom" or nil }
		end
	end
	if #pieces == 0 then return end
	L.Ajouter(pieces, { duree = o.duree })
	MsgN(o.console or L.Brut(pieces))
end


function K.EmojiExiste(nom) return E.Existe(nom) end


function K.Largeur() return K.Geometrie().mw end

