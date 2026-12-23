-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/71-presse.lua



























local P = KAVEN.Presse



P.Articles = P.Articles or {}
local A = P.Articles

local function maj() hook.Run("KavenPresseMaj") end
local TURQ_CHAT, BLANC_CHAT = Color(34, 201, 190), Color(244, 247, 243)

local function ranger()
	table.sort(A, function(x, y) return x.id > y.id end)
	for i = #A, P.Visibles + 1, -1 do A[i] = nil end
end

local function propre(a)
	if not istable(a) or not tonumber(a.id) then return nil end
	return {
		id = tonumber(a.id), titre = tostring(a.titre or ""), texte = tostring(a.texte or ""),
		auteur = tostring(a.auteur or ""), date = tonumber(a.date) or 0, sid = tostring(a.sid or ""),
	}
end

local morceaux = {}
net.Receive(P.Net.liste, function()
	local i, total = net.ReadUInt(4), net.ReadUInt(4)
	local n = net.ReadUInt(16)
	local data = net.ReadData(n)
	if i == 1 then morceaux = {} end
	morceaux[i] = data
	if i < total then return end
	local brut = util.Decompress(table.concat(morceaux), 2000000)
	morceaux = {}
	local l = brut and util.JSONToTable(brut)
	if not istable(l) then return end
	for k in pairs(A) do A[k] = nil end
	for _, a in ipairs(l) do
		local b = propre(a)
		if b then A[#A + 1] = b end
	end
	ranger()
	maj()
end)

net.Receive(P.Net.nouveau, function()
	local frais = net.ReadBool()
	local a = { id = net.ReadUInt(32), titre = net.ReadString(), texte = net.ReadString(), auteur = net.ReadString(), sid = net.ReadString(), date = net.ReadUInt(32) }
	for _, b in ipairs(A) do if b.id == a.id then return end end
	A[#A + 1] = a
	ranger()
	maj()
	if not frais then return end

	local ecoute = hook.GetTable().KavenPresseNouveau
	if not ecoute or table.IsEmpty(ecoute) then
		if chat and chat.AddText then chat.AddText(TURQ_CHAT, "La Presse · ", BLANC_CHAT, a.titre .. " (" .. a.auteur .. ")") end
		return
	end
	hook.Run("KavenPresseNouveau", a)
end)

net.Receive(P.Net.retire, function()
	local id = net.ReadUInt(32)
	for i = #A, 1, -1 do if A[i].id == id then table.remove(A, i) end end
	P.Votes[id], P.MesVotes[id] = nil, nil
	maj()
end)




P.Votes = P.Votes or {}
P.MesVotes = P.MesVotes or {}
net.Receive(P.Net.votes, function()
	local avecMien = net.ReadBool()
	local n = net.ReadUInt(6)
	local ids = {}
	for i = 1, n do
		local id, l, d = net.ReadUInt(32), net.ReadUInt(16), net.ReadUInt(16)
		P.Votes[id] = { l = l, d = d }
		if avecMien then
			local m = net.ReadUInt(2)
			P.MesVotes[id] = m == 1 and 1 or m == 2 and -1 or nil
		end
		ids[i] = id
	end
	hook.Run("KavenPresseVotes", ids)
end)

local function envoyer(action, ecrire)
	net.Start(P.Net.cmd)
	net.WriteUInt(action, 3)
	if ecrire then ecrire() end
	net.SendToServer()
end


function P.PeutSupprimer(a)
	local ply = LocalPlayer()
	if not (istable(a) and IsValid(ply)) then return false end
	return (a.sid ~= "" and a.sid == ply:SteamID64()) or P.EstStaff(ply)
end

function P.Supprimer(id)
	id = math.floor(tonumber(id) or 0)
	if id <= 0 then return end
	envoyer(P.Actions.supprimer, function() net.WriteUInt(id, 32) end)
end


function P.PeutVoter(a)
	local ply = LocalPlayer()
	if not (istable(a) and IsValid(ply)) then return false end
	return a.sid == "" or a.sid ~= ply:SteamID64()
end



function P.Voter(id, vote)
	id = math.floor(tonumber(id) or 0)
	vote = tonumber(vote) or 0
	if id <= 0 or (vote ~= 1 and vote ~= -1 and vote ~= 0) then return end
	local v = P.Votes[id] or { l = 0, d = 0 }
	local avant = P.MesVotes[id] or 0
	if avant == 1 then v.l = math.max(0, v.l - 1) elseif avant == -1 then v.d = math.max(0, v.d - 1) end
	if vote == 1 then v.l = v.l + 1 elseif vote == -1 then v.d = v.d + 1 end
	P.Votes[id] = v
	P.MesVotes[id] = vote ~= 0 and vote or nil
	envoyer(P.Actions.voter, function()
		net.WriteUInt(id, 32)
		net.WriteUInt(vote == 1 and 1 or vote == -1 and 2 or 0, 2)
	end)
end


P.Lus = P.Lus or {}
function P.MarquerLu(id) if id then P.Lus[id] = true end end
function P.NonLus()
	local n = 0
	for _, a in ipairs(A) do if not P.Lus[a.id] then n = n + 1 end end
	return n
end


local function demanderListe() envoyer(P.Actions.liste) end
hook.Add("InitPostEntity", "kaven_presse", function() timer.Simple(3, demanderListe) end)
if IsValid(LocalPlayer()) then timer.Simple(1, demanderListe) end




local NUIT, ENCRE, COLONNE, CONTOUR = Color(10, 31, 38), Color(15, 42, 51), Color(13, 37, 45), Color(6, 24, 31)
local LAGON, TURQ, CRAIE, SAUMON = Color(127, 232, 220), Color(34, 201, 190), Color(244, 247, 243), Color(248, 144, 127)
local BORD, BORD_DOUX, BORD_FIN = Color(127, 232, 220, 72), Color(127, 232, 220, 41), Color(127, 232, 220, 36)
local CRAIE_F, CRAIE_TF, CRAIE_MF = Color(244, 247, 243, 153), Color(244, 247, 243, 97), Color(244, 247, 243, 140)
local SAUMON_BORD, TURQ_HAUT, SURVOL = Color(240, 106, 90, 115), Color(127, 232, 220, 120), Color(255, 255, 255, 16)
local GRIS_FOND, GRIS_BORD, GRIS_TEXTE = Color(22, 52, 62), Color(244, 247, 243, 36), Color(244, 247, 243, 115)
local VOILE, BEZEL, BEZEL_BORD = Color(3, 10, 13, 170), Color(7, 17, 21), Color(46, 84, 92)
local SELECTION, BARRE, SURVOL_FERMER = Color(127, 232, 220, 90), Color(127, 232, 220, 70), Color(40, 30, 32)

local echelle, polices = 1, nil
local function F(nom) return "KvnPresse." .. nom end
local function u(v) return math.floor(v * echelle + 0.5) end


local function preparerPolices()
	local s = math.Clamp(math.min(ScrW() * 0.84 / 968, ScrH() * 0.84 / 648), 0.5, 2)
	if polices == s then return end
	polices, echelle = s, s

	local function titre(nom, css) surface.CreateFont(F(nom), { font = "Kaven Titre", size = math.floor(css * 1.145 * s), weight = 400, antialias = true, extended = true }) end
	local function texte(nom, css, famille) surface.CreateFont(F(nom), { font = famille, size = math.floor(css * 1.251 * s), weight = 400, antialias = true, extended = true }) end
	titre("Entete", 26) titre("Bouton", 19) titre("Section", 19)
	texte("Sous", 15, "Kaven Texte Moyen") texte("Libelle", 15, "Kaven Texte Fort") texte("Compte", 14, "Kaven Texte Moyen")
	texte("ChampTitre", 19, "Kaven Texte Fort") texte("ChampTexte", 16, "Kaven Texte") texte("Info", 14, "Kaven Texte Moyen")
	texte("Nb", 14, "Kaven Texte Fort") texte("Carte", 15, "Kaven Texte Fort") texte("Date", 13, "Kaven Texte Moyen")
	texte("PetitBouton", 13, "Kaven Texte Fort")
end









local function sansDernier(d)
	local i = #d
	while i > 1 do
		local c = string.byte(d, i)
		if c < 0x80 or c >= 0xC0 then break end
		i = i - 1
	end
	return string.sub(d, 1, i - 1)
end

local function debutApres(v, n)
	local k = 0
	for i = 1, #v do
		local c = string.byte(v, i)
		if c < 0x80 or c >= 0xC0 then
			k = k + 1
			if k > n then return i end
		end
	end
end
local function rogner(d, largeur, toujours)
	if not toujours and surface.GetTextSize(d) <= largeur then return d end
	while d ~= "" and surface.GetTextSize(d .. "…") > largeur do d = sansDernier(d) end
	return d .. "…"
end
local function couper(texte, police, largeur, max)
	surface.SetFont(police)
	local mots = {}
	for mot in string.gmatch(texte, "%S+") do mots[#mots + 1] = mot end
	local lignes, ligne, i = {}, "", 1
	while i <= #mots do
		local essai = ligne == "" and mots[i] or (ligne .. " " .. mots[i])
		if ligne == "" or surface.GetTextSize(essai) <= largeur then
			ligne, i = essai, i + 1
		else
			lignes[#lignes + 1] = ligne
			ligne = ""
			if #lignes == max then break end
		end
	end
	local deborde = i <= #mots
	if ligne ~= "" then
		if #lignes < max then lignes[#lignes + 1] = ligne else deborde = true end
	end

	for k = 1, #lignes do lignes[k] = rogner(lignes[k], largeur, deborde and k == #lignes) end
	return lignes
end


local function compte(n, max) return n .. " / " .. (max >= 1000 and (math.floor(max / 1000) .. " " .. string.format("%03d", max % 1000)) or max) end


local function petitBouton(parent, texte, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.kvnTexte = texte
	surface.SetFont(F("PetitBouton"))
	local lw = surface.GetTextSize("Confirmer")
	b:SetSize(lw + u(26), u(28))
	b.Paint = function(self, w, h)
		local confirme = self.kvnConfirmerA and RealTime() < self.kvnConfirmerA
		draw.RoundedBox(u(10), 0, 0, w, h, confirme and SAUMON or SAUMON_BORD)
		draw.RoundedBox(u(8), u(2), u(2), w - u(4), h - u(4), confirme and SAUMON or ENCRE)
		if self:IsHovered() then draw.RoundedBox(u(8), u(2), u(2), w - u(4), h - u(4), SURVOL) end
		draw.SimpleText(confirme and "Confirmer" or self.kvnTexte, F("PetitBouton"), w / 2, h / 2, confirme and ENCRE or SAUMON, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function(self)
		if self.kvnConfirmerA and RealTime() < self.kvnConfirmerA then
			self.kvnConfirmerA = nil
			surface.PlaySound("garrysmod/ui_click.wav")
			rappel()
		else
			self.kvnConfirmerA = RealTime() + 3
			surface.PlaySound("garrysmod/ui_hover.wav")
		end
	end
	return b
end


local function boutonFermer(parent, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(u(38), u(38))
	b.Paint = function(self, w, h)
		draw.RoundedBox(u(12), 0, 0, w, h, SAUMON_BORD)
		draw.RoundedBox(u(10), u(2), u(2), w - u(4), h - u(4), self:IsHovered() and SURVOL_FERMER or ENCRE)
		draw.NoTexture()
		surface.SetDrawColor(SAUMON)
		local l, e = u(16), math.max(2, u(2.6))
		surface.DrawTexturedRectRotated(w / 2, h / 2, l, e, 45)
		surface.DrawTexturedRectRotated(w / 2, h / 2, l, e, -45)
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_return.wav") rappel() end
	return b
end

local function barreDiscrete(scroll)
	local vb = scroll:GetVBar()
	vb:SetWide(u(6))
	if vb.SetHideButtons then vb:SetHideButtons(true) end
	vb.Paint = function() end
	vb.btnGrip.Paint = function(_, w, h) draw.RoundedBox(u(3), 0, 0, w, h, BARRE) end
end


local function carte(parent, a, largeur, avecAuteur)
	local lignes = couper(a.titre, F("Carte"), largeur - u(28), 2)
	local hl = u(20)
	local h = u(12) + #lignes * hl + u(8) + u(28) + u(12)
	local quand = P.Date(a.date)
	if avecAuteur then quand = a.auteur .. " · " .. quand end
	local c = vgui.Create("DPanel", parent)
	c:Dock(TOP)
	c:DockMargin(0, 0, u(6), u(10))
	c:SetTall(h)
	c.Paint = function(self, w, hh)
		draw.RoundedBox(u(16), 0, 0, w, hh, BORD_DOUX)
		draw.RoundedBox(u(14), u(2), u(2), w - u(4), hh - u(4), ENCRE)
		for i = 1, #lignes do draw.SimpleText(lignes[i], F("Carte"), u(14), u(12) + (i - 1) * hl, CRAIE) end
		draw.SimpleText(quand, F("Date"), u(14), hh - u(12) - u(14), CRAIE_F, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local id = a.id
	local b = petitBouton(c, "Supprimer", function() P.Supprimer(id) end)
	c.PerformLayout = function(self, w, hh) b:SetPos(w - u(12) - b:GetWide(), hh - u(12) - b:GetTall()) end
	return c
end






local fond = {}
local function preparerFond()
	local w, h = math.ceil(ScrW() / 4), math.ceil(ScrH() / 4)
	local nom = "kvn_presse_fond_" .. w .. "x" .. h
	fond.rt = GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGB888)
	fond.mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = fond.rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	fond.jeu = fond.jeu or CreateMaterial("kvn_presse_ecran_jeu", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB" })
	fond.taille = nom
end

local function photographier()
	if not fond.rt or fond.taille ~= ("kvn_presse_fond_" .. math.ceil(ScrW() / 4) .. "x" .. math.ceil(ScrH() / 4)) then preparerFond() end
	render.UpdateScreenEffectTexture()
	render.PushRenderTarget(fond.rt)
		cam.Start2D()
			surface.SetMaterial(fond.jeu)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(0, 0, fond.rt:Width(), fond.rt:Height())
		cam.End2D()
	render.PopRenderTarget()
	render.BlurRenderTarget(fond.rt, 3, 3, 2)
	fond.pret = true
end



local T = P.Tab or {}
P.Tab = T

function P.Ouverte() return IsValid(T.cadre) and T.ouvert == true end

local construireMesArticles


local function majInfo()
	if not P.Ouverte() then return end
	local maintenant = RealTime()
	local msg = T.message
	if msg and maintenant < T.messageFin then
		T.info, T.infoCouleur = msg, T.messageOk and LAGON or SAUMON
	elseif T.attenteFin and CurTime() < T.attenteFin then
		local m = math.ceil((T.attenteFin - CurTime()) / 60)
		T.info, T.infoCouleur = "Prochain article dans " .. m .. " min", SAUMON
	elseif T.envoiA and maintenant - T.envoiA < 5 then
		T.info, T.infoCouleur = "Envoi…", CRAIE_F
	elseif (T.nTitre or 0) >= P.TitreMin and (T.nTexte or 0) >= P.TexteMin then
		T.info, T.infoCouleur = "Ton article part sur le téléphone de toute la ville.", CRAIE_F
	else
		T.info, T.infoCouleur = "Un titre et un texte, puis Publier.", CRAIE_F
	end
	if IsValid(T.publier) then
		T.publier.kvnOk = (T.nTitre or 0) >= P.TitreMin and (T.nTexte or 0) >= P.TexteMin
			and not (T.attenteFin and CurTime() < T.attenteFin)
			and not (T.envoiA and maintenant - T.envoiA < 5)
	end
end


local function champ(parent, x, y, w, h, police, max, multiligne, indication, cle)
	local boite = vgui.Create("DPanel", parent)
	boite:SetPos(u(x), u(y))
	boite:SetSize(u(w), u(h))
	local e = vgui.Create("DTextEntry", boite)
	e:Dock(FILL)
	if multiligne then e:DockMargin(u(12), u(10), u(4), u(10)) else e:DockMargin(u(12), 0, u(12), 0) end
	e:SetFont(police)
	e:SetMultiline(multiligne)
	if multiligne then e:SetVerticalScrollbarEnabled(true) end
	e:SetPaintBackground(false)
	e:SetTextColor(CRAIE)
	e:SetCursorColor(LAGON)
	e:SetHighlightColor(SELECTION)
	e.kvnN, e.kvnVide = 0, true
	T["n" .. cle], T["compte" .. cle] = 0, compte(0, max)

	e.AllowInput = function(self) if self.kvnN >= max then return true end end
	e.OnChange = function(self)
		local v = self:GetValue()
		local n = utf8.len(v) or #v
		if n > max then
			local fin = debutApres(v, max)
			if fin then v = string.sub(v, 1, fin - 1) end
			self:SetText(v)
			self:SetCaretPos(utf8.len(v) or #v)
			n = max
		end
		self.kvnN, self.kvnVide = n, n == 0
		T["n" .. cle], T["compte" .. cle] = n, compte(n, max)
		T["plein" .. cle] = n >= max
		majInfo()
	end
	e.Paint = function(self) self:DrawTextEntryText(CRAIE, SELECTION, LAGON) end
	local ix, iy = u(14), multiligne and u(11) or nil
	boite.Paint = function(self, bw, bh)
		local focus = e:HasFocus()
		draw.RoundedBox(u(14), 0, 0, bw, bh, focus and LAGON or BORD)
		draw.RoundedBox(u(12), u(2), u(2), bw - u(4), bh - u(4), ENCRE)
		if e.kvnVide then
			if iy then draw.SimpleText(indication, police, ix, iy, CRAIE_TF)
			else draw.SimpleText(indication, police, ix, bh / 2, CRAIE_TF, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end
	end
	return e
end

local function retirerCrochets()
	hook.Remove("RenderScreenspaceEffects", "kvn_presse_fond")
	hook.Remove("RenderScene", "kvn_presse_fond")
	hook.Remove("player_hurt", "kvn_presse_coup")
end

function P.FermerTablette()
	if not IsValid(T.cadre) then T.ouvert = false retirerCrochets() return end
	if not T.ouvert then return end
	T.ouvert, T.opaque = false, false
	T.fermetureA = RealTime()
	T.cadre:SetMouseInputEnabled(false)
	T.cadre:SetKeyboardInputEnabled(false)
	surface.PlaySound("garrysmod/ui_hover.wav")
	local cadre = T.cadre
	timer.Simple(0.16, function()
		if IsValid(cadre) and not T.ouvert then cadre:Remove() end
		if not P.Ouverte() then retirerCrochets() end
	end)
end

function P.OuvrirTablette()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	if not P.EstJournaliste(ply) then return end
	if P.Ouverte() then return end
	if IsValid(T.cadre) then T.cadre:Remove() end
	preparerPolices()
	T.ouvert, T.opaque, T.fondPret = true, false, false
	T.ouvertA, T.fermetureA = RealTime(), nil
	T.message, T.envoiA = nil, nil
	fond.pret = false
	T.photo = true

	hook.Add("RenderScreenspaceEffects", "kvn_presse_fond", function()
		if T.photo then T.photo = false photographier() end
	end)
	hook.Add("RenderScene", "kvn_presse_fond", function()
		if T.ouvert and T.opaque and fond.pret then
			render.Clear(0, 0, 0, 255, true, true)
			return true
		end
	end)

	gameevent.Listen("player_hurt")
	hook.Add("player_hurt", "kvn_presse_coup", function(d)
		if P.Ouverte() and IsValid(LocalPlayer()) and d.userid == LocalPlayer():UserID() then P.FermerTablette() end
	end)

	local c = vgui.Create("EditablePanel")
	T.cadre = c
	c:SetPos(0, 0)
	c:SetSize(ScrW(), ScrH())
	c.Paint = function(self, w, h)
		local a = math.Clamp((RealTime() - T.ouvertA) / 0.16, 0, 1)
		if T.fermetureA then a = 1 - math.Clamp((RealTime() - T.fermetureA) / 0.14, 0, 1) end
		T.opaque = T.ouvert and a >= 1
		if fond.pret then
			surface.SetMaterial(fond.mat)
			surface.SetDrawColor(255, 255, 255, 255 * a)
			surface.DrawTexturedRect(0, 0, w, h)
		end
		surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, VOILE.a * a)
		surface.DrawRect(0, 0, w, h)
	end

	c.Think = function(self)
		local t = RealTime()
		if (self.kvnProchain or 0) > t then return end
		self.kvnProchain = t + 0.5
		local p = LocalPlayer()
		if not IsValid(p) or not p:Alive() or not P.EstJournaliste(p) then P.FermerTablette() return end
		majInfo()
	end


	local W, H = u(968), u(648)
	local tab = vgui.Create("EditablePanel", c)
	tab:SetSize(W, H)
	tab:Center()
	local nom = ply:Nick()
	local sous = "Journaliste · " .. nom
	tab.Paint = function(self, w, h)
		draw.RoundedBox(u(34), 0, u(6), w, h - u(6), CONTOUR)
		draw.RoundedBox(u(34), 0, 0, w, h - u(6), BEZEL_BORD)
		draw.RoundedBox(u(32), u(2), u(2), w - u(4), h - u(10), BEZEL)
		local ox, oy = u(20), u(20) - u(3)
		draw.RoundedBox(u(12), ox, oy, u(928), u(608), NUIT)

		draw.RoundedBoxEx(u(12), ox, oy, u(928), u(64), ENCRE, true, true, false, false)
		surface.SetDrawColor(BORD_DOUX)
		surface.DrawRect(ox, oy + u(64), u(928), u(2))
		draw.SimpleText("La Presse", F("Entete"), ox + u(24), oy + u(32), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sous, F("Sous"), ox + u(24) + T.largeurTitre + u(14), oy + u(33), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local gx, gd = ox + u(24), ox + u(598)
		draw.SimpleText("Titre", F("Libelle"), gx, oy + u(92), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T.compteTitre, F("Compte"), gd, oy + u(92), T.pleinTitre and SAUMON or CRAIE_F, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Texte", F("Libelle"), gx, oy + u(182), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T.compteTexte, F("Compte"), gd, oy + u(182), T.pleinTexte and SAUMON or CRAIE_F, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T.info or "", F("Info"), gx, oy + u(563), T.infoCouleur or CRAIE_F, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local cx = ox + u(620)
		draw.RoundedBoxEx(u(12), cx, oy + u(66), u(308), u(542), COLONNE, false, false, false, true)
		surface.SetDrawColor(BORD_FIN)
		surface.DrawRect(cx, oy + u(66), u(2), u(542))
		draw.SimpleText("Mes articles", F("Section"), cx + u(18), oy + u(94), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T.nbMes or "0", F("Nb"), cx + u(18) + T.largeurSection + u(10), oy + u(95), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if T.mesVide then draw.SimpleText("Tes articles apparaîtront ici.", F("Info"), cx + u(20), oy + u(132), CRAIE_MF, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end
	surface.SetFont(F("Entete"))
	T.largeurTitre = surface.GetTextSize("La Presse")
	surface.SetFont(F("Section"))
	T.largeurSection = surface.GetTextSize("Mes articles")
	local ox, oy = 20, 17

	local fermer = boutonFermer(tab, function() P.FermerTablette() end)
	fermer:SetPos(u(ox + 928 - 20 - 38), u(oy + 13))

	T.titre = champ(tab, ox + 24, oy + 108, 574, 50, F("ChampTitre"), P.TitreMax, false, "Ce qui s'est passé, en une ligne", "Titre")
	T.texte = champ(tab, ox + 24, oy + 198, 574, 328, F("ChampTexte"), P.TexteMax, true, "Qui, quoi, où, quand. Raconte.", "Texte")
	T.titre.OnEnter = function() if IsValid(T.texte) then T.texte:RequestFocus() end end


	local b = vgui.Create("DButton", tab)
	T.publier = b
	b:SetText("")
	surface.SetFont(F("Bouton"))
	b:SetSize(surface.GetTextSize("Publier") + u(60), u(54))
	b:SetPos(u(ox + 598) - b:GetWide(), u(oy + 538) - u(2))
	b.Paint = function(self, w, h)
		local o = u(4)
		if self.kvnOk then
			local enfonce = self:IsDown()
			local dy = enfonce and o or 0
			if not enfonce then draw.RoundedBox(u(16), 0, o, w, h - o, CONTOUR) end
			draw.RoundedBox(u(16), 0, dy, w, h - o, TURQ)
			draw.RoundedBoxEx(u(16), 0, dy, w, math.floor((h - o) / 2), TURQ_HAUT, true, true, false, false)
			if self:IsHovered() then draw.RoundedBox(u(16), 0, dy, w, h - o, SURVOL) end
			draw.SimpleText("Publier", F("Bouton"), w / 2, dy + (h - o) / 2, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(u(16), 0, 0, w, h - o, GRIS_BORD)
			draw.RoundedBox(u(14), u(2), u(2), w - u(4), h - o - u(4), GRIS_FOND)
			draw.SimpleText("Publier", F("Bouton"), w / 2, (h - o) / 2, GRIS_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function(self)
		if not self.kvnOk then surface.PlaySound("buttons/button10.wav") return end
		local titre, texte = T.titre:GetValue(), T.texte:GetValue()
		T.envoiA, T.message = RealTime(), nil
		envoyer(P.Actions.publier, function() net.WriteString(titre) net.WriteString(texte) end)
		surface.PlaySound("garrysmod/ui_click.wav")
		majInfo()
	end


	local liste = vgui.Create("DScrollPanel", tab)
	T.liste = liste
	liste:SetPos(u(ox + 638), u(oy + 116))
	liste:SetSize(u(278), u(608 - 116 - 14))
	barreDiscrete(liste)
	construireMesArticles()

	c:MakePopup()
	c:SetKeyboardInputEnabled(true)
	T.titre:RequestFocus()
	majInfo()
	envoyer(P.Actions.etat)
	surface.PlaySound("garrysmod/ui_return.wav")
end

construireMesArticles = function()
	if not (P.Ouverte() and IsValid(T.liste)) then return end
	local ply = LocalPlayer()
	local moi = IsValid(ply) and ply:SteamID64() or ""
	T.liste:Clear()
	local n = 0
	for _, a in ipairs(A) do
		if a.sid == moi and moi ~= "" then
			n = n + 1
			carte(T.liste, a, u(278) - u(12), false)
		end
	end
	T.nbMes, T.mesVide = tostring(n), n == 0
end


net.Receive(P.Net.reponse, function()
	local code = net.ReadUInt(3)
	local message = net.ReadString()
	local attente = net.ReadUInt(16)

	if code ~= P.Reponses.supprime then T.attenteFin = attente > 0 and (CurTime() + attente) or nil end
	if code == P.Reponses.publie or code == P.Reponses.refuse then T.envoiA = nil end
	if code == P.Reponses.publie and P.Ouverte() then
		if IsValid(T.titre) then T.titre:SetText("") T.titre:OnChange() end
		if IsValid(T.texte) then T.texte:SetText("") T.texte:OnChange() end
	end
	if message ~= "" and P.Ouverte() and code ~= P.Reponses.supprime then
		T.message, T.messageOk, T.messageFin = message, code ~= P.Reponses.refuse, RealTime() + 6
	end
	majInfo()
end)



local staffFen
local construireStaff

construireStaff = function()
	if not IsValid(staffFen) then return end
	local l = staffFen.liste
	l:Clear()
	for _, a in ipairs(A) do carte(l, a, l:GetWide() - u(12), true) end
	staffFen.vide = #A == 0
end

concommand.Add("kaven_presse_staff", function()
	if not P.EstStaff(LocalPlayer()) then return end
	preparerPolices()
	if IsValid(staffFen) then staffFen:MakePopup() return end
	local f = vgui.Create("EditablePanel")
	staffFen = f
	f:SetSize(u(460), math.min(u(640), ScrH() - 40))
	f:Center()
	f:MakePopup()
	f.Paint = function(self, w, h)
		draw.RoundedBox(u(24), 0, u(6), w, h - u(6), CONTOUR)
		draw.RoundedBox(u(24), 0, 0, w, h - u(6), BORD)
		draw.RoundedBox(u(22), u(2), u(2), w - u(4), h - u(10), NUIT)
		draw.SimpleText("La Presse", F("Entete"), u(22), u(36), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Tous les articles", F("Sous"), u(22), u(66), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if self.vide then draw.SimpleText("Aucun article pour l'instant.", F("Info"), u(22), u(110), CRAIE_MF, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end
	local x = boutonFermer(f, function() f:Remove() end)
	x:SetPos(f:GetWide() - u(22) - x:GetWide(), u(18))
	local l = vgui.Create("DScrollPanel", f)
	l:SetPos(u(20), u(92))
	l:SetSize(f:GetWide() - u(34), f:GetTall() - u(92) - u(20))
	barreDiscrete(l)
	f.liste = l
	construireStaff()
end)


hook.Add("KavenPresseMaj", "kaven_presse_vues", function()
	construireMesArticles()
	construireStaff()
end)



hook.Add("OnPauseMenuShow", "kaven_presse", function()
	if P.Ouverte() then
		P.FermerTablette()
		return false
	end
	if IsValid(staffFen) then
		staffFen:Remove()
		return false
	end
end)


hook.Add("OnScreenSizeChanged", "kaven_presse", function()
	if IsValid(T.cadre) then T.cadre:Remove() end
	T.ouvert = false
	retirerCrochets()
	if IsValid(staffFen) then staffFen:Remove() end
	polices = nil
	fond.rt = nil
end)


concommand.Add("kaven_presse", function() P.OuvrirTablette() end)







local E3 = P.Ecran3D or {}
P.Ecran3D = E3
local RTW, RTH = 928, 608

local function peindreEcran()
	hook.Remove("PreRender", "kvn_presse_ecran")
	if not E3.rt then
		E3.rt = GetRenderTargetEx("kvn_presse_ecran3d", RTW, RTH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 16), 0, IMAGE_FORMAT_RGBA8888)
		E3.mat = CreateMaterial("kvn_presse_ecran3d_mat", "UnlitGeneric", { ["$basetexture"] = E3.rt:GetName() })
		surface.CreateFont("KvnPresse.E3Titre", { font = "Kaven Titre", size = math.floor(92 * 1.145), weight = 400, antialias = true, extended = true })
		surface.CreateFont("KvnPresse.E3Texte", { font = "Kaven Texte Moyen", size = math.floor(30 * 1.251), weight = 400, antialias = true, extended = true })
	end
	render.PushRenderTarget(E3.rt)
		render.Clear(NUIT.r, NUIT.g, NUIT.b, 255)
		cam.Start2D()
			surface.SetDrawColor(ENCRE)
			surface.DrawRect(0, 0, RTW, 120)
			surface.SetDrawColor(BORD_DOUX)
			surface.DrawRect(0, 120, RTW, 4)
			draw.SimpleText("La Presse", "KvnPresse.E3Titre", RTW / 2, 300, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Clic gauche : écrire un article", "KvnPresse.E3Texte", RTW / 2, 410, LAGON, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End2D()
	render.PopRenderTarget()
	E3.peintA = RealTime()
end



local function maillageEcran()
	if E3.maillage then return E3.maillage end
	local MM = 1 / 25.4
	local EL = 268.6 * MM
	local EH = EL * 608 / 928
	local ER = 17 * MM - (281.6 * MM - EL) / 2
	local KC3 = KavenCapital and KavenCapital.Tablette3D
	local z = ((KC3 and KC3.E) or 5.1 * MM) / 2 + 0.006
	local pts = {}
	for _, c in ipairs({ { EL / 2, EH / 2, 0 }, { -EL / 2, EH / 2, 90 }, { -EL / 2, -EH / 2, 180 }, { EL / 2, -EH / 2, 270 } }) do
		local sx = (c[3] == 0 or c[3] == 270) and -1 or 1
		local sy = (c[3] == 0 or c[3] == 90) and -1 or 1
		local ox, oy = c[1] + sx * ER, c[2] + sy * ER
		for i = 0, 8 do
			local a = math.rad(c[3] + 90 * i / 8)
			pts[#pts + 1] = { ox + math.cos(a) * ER, oy + math.sin(a) * ER }
		end
	end
	local function v(x, y)
		return { pos = Vector(x, y, z), normal = Vector(0, 0, 1), u = (x + EL / 2) / EL, v = (EH / 2 - y) / EH, color = color_white }
	end
	local tris = {}


	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		tris[#tris + 1] = v(0, 0)
		tris[#tris + 1] = v(b[1], b[2])
		tris[#tris + 1] = v(a[1], a[2])
	end
	local m = Mesh()
	m:BuildFromTriangles(tris)
	E3.maillage = m
	return m
end

local function detenteur(o)
	local cle = o and o.cle
	if cle == "vue" then return LocalPlayer() end
	if isentity(cle) and IsValid(cle) and cle:IsPlayer() then return cle end
	return nil
end


P.Origines = P.Origines or {}
local O = P.Origines

local AIDE, AIDE_OMBRE = Color(244, 247, 243), Color(7, 17, 21)
local aidePolice

function P.Intercepter()
	local KC = KavenCapital
	if not KC or O.branche then return end
	if not (KC.OuvrirTablette and KC.FermerTablette and KC.TabletteOuverte) then return end
	O.branche = true
	O.Ouvrir, O.Fermer, O.Ouverte = KC.OuvrirTablette, KC.FermerTablette, KC.TabletteOuverte

	KC.OuvrirTablette = function(ecran)
		if P.EstJournaliste(LocalPlayer()) then return P.OuvrirTablette() end
		return O.Ouvrir(ecran)
	end
	KC.FermerTablette = function(...)
		if P.Ouverte() then P.FermerTablette() end
		return O.Fermer(...)
	end
	KC.TabletteOuverte = function(...)
		if P.Ouverte() then return true end
		return O.Ouverte(...)
	end

	local T3 = KC.Tablette3D
	if T3 and T3.AideHUD and not O.Aide then
		O.Aide = T3.AideHUD
		T3.AideHUD = function(w)
			if not P.EstJournaliste(LocalPlayer()) then return O.Aide(w) end
			local PP = T3.P
			if not PP or PP.etat ~= "bas" or not PP.aideA then return end
			local a = math.Clamp(1 - (RealTime() - PP.aideA - 6) / 1.5, 0, 1)
			if a <= 0 then return end
			if not aidePolice then
				aidePolice = true
				surface.CreateFont("KvnPresse.Aide", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 18)), weight = 400, antialias = true, extended = true })
			end
			AIDE.a, AIDE_OMBRE.a = 215 * a, 170 * a
			draw.SimpleTextOutlined("Clic gauche : écrire un article", "KvnPresse.Aide", ScrW() / 2, ScrH() - 74, AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, AIDE_OMBRE)
		end
	end
	if T3 and T3.Dessiner and not O.Dessiner then
		O.Dessiner = T3.Dessiner
		T3.Dessiner = function(m, o)
			local ply = o and (o.ecran == "proprio" or o.ecran == "neutre") and detenteur(o)
			if not (ply and P.EstJournaliste(ply)) then return O.Dessiner(m, o) end


			if E3.peintA then
				cam.PushModelMatrix(m, true)
					render.SetMaterial(E3.mat)
					maillageEcran():Draw()
				cam.PopModelMatrix()
			end
			if not E3.demande and RealTime() - (E3.peintA or -100) >= 30 then
				E3.demande = true
				hook.Add("PreRender", "kvn_presse_ecran", function() E3.demande = nil peindreEcran() end)
			end
			local ecran = o.ecran
			o.ecran = "noir"
			O.Dessiner(m, o)
			o.ecran = ecran
		end
	end
end

P.Intercepter()


hook.Add("InitPostEntity", "kaven_presse_tablette", function() P.Intercepter() end)

