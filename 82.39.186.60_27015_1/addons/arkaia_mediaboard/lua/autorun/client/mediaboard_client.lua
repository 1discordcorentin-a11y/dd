-- oink.industries
-- lua source: addons/arkaia_mediaboard/lua/autorun/client/mediaboard_client.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--[[---------------------------------------------------------------------------
	Arkaia Media Board -- client
	Reception reseau, menu de configuration, favoris.
-----------------------------------------------------------------------------]]

MediaBoard = MediaBoard or {}

local COL_BG   = Color(22, 24, 30, 252)
local COL_BG2  = Color(31, 34, 42)
local COL_BG3  = Color(40, 44, 54)
local COL_ACC  = Color(70, 130, 255)
local COL_TXT  = Color(228, 231, 238)
local COL_DIM  = Color(140, 148, 162)

----------------------------------------------------------------------
-- Reseau
----------------------------------------------------------------------

-- Les demandes d'etat passent par une file : le serveur limite le debit,
-- et un dupe peut faire apparaitre plusieurs ecrans dans le meme tick.
local reqQueue, reqPending = {}, {}

function MediaBoard.RequestState(ent)
	if not IsValid(ent) then return end
	local id = ent:EntIndex()
	if reqPending[id] then return end
	reqPending[id] = true
	reqQueue[#reqQueue + 1] = ent
end

timer.Create("MediaBoard.RequestFlush", 0.2, 0, function()
	local ent = table.remove(reqQueue, 1)
	while ent ~= nil and not IsValid(ent) do
		ent = table.remove(reqQueue, 1)
	end
	if not ent then return end

	reqPending[ent:EntIndex()] = nil
	net.Start("mb_request")
		net.WriteEntity(ent)
	net.SendToServer()
end)

net.Receive("mb_state", function()
	local ent = net.ReadEntity()
	local url = net.ReadString()
	if not IsValid(ent) then return end

	ent.MediaURL  = url or ""
	ent.LoadedKey = nil            -- force le rechargement du panneau
end)

net.Receive("mb_open", function()
	local ent = net.ReadEntity()
	if IsValid(ent) then MediaBoard.OpenMenu(ent) end
end)

net.Receive("mb_notify", function()
	local msg  = net.ReadString()
	local kind = net.ReadUInt(3)
	notification.AddLegacy(msg, kind, 5)
	chat.AddText(COL_ACC, "[Media Board] ", COL_TXT, msg)
	surface.PlaySound(kind == MediaBoard.NOTE_ERROR and "buttons/button10.wav" or "buttons/button15.wav")
end)

hook.Add("OnEntityCreated", "MediaBoard.AskState", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "sent_mediaboard" then return end
	timer.Simple(0.25, function()
		if IsValid(ent) then MediaBoard.RequestState(ent) end
	end)
end)

----------------------------------------------------------------------
-- Favoris (data/mediaboard_favoris.json)
----------------------------------------------------------------------

local FAV_FILE = "mediaboard_favoris.json"

function MediaBoard.LoadFavs()
	local raw = file.Read(FAV_FILE, "DATA")
	if not raw then return {} end
	local ok, tbl = pcall(util.JSONToTable, raw)
	if not ok or not istable(tbl) then return {} end
	return tbl
end

function MediaBoard.SaveFavs(tbl)
	file.Write(FAV_FILE, util.TableToJSON(tbl, true))
end

function MediaBoard.AddFav(name, url)
	local favs = MediaBoard.LoadFavs()
	for _, v in ipairs(favs) do
		if v.url == url then return favs end
	end
	table.insert(favs, { name = name, url = url })
	MediaBoard.SaveFavs(favs)
	return favs
end

----------------------------------------------------------------------
-- Helpers derma
----------------------------------------------------------------------

local function Flat(pnl, col, radius)
	pnl.Paint = function(s, w, h)
		draw.RoundedBox(radius or 4, 0, 0, w, h, col)
	end
end

local function Label(parent, text, col, font)
	local l = parent:Add("DLabel")
	l:SetText(text)
	l:SetFont(font or "DermaDefault")
	l:SetTextColor(col or COL_TXT)
	l:SizeToContents()
	return l
end

local function Button(parent, text, col)
	local b = parent:Add("DButton")
	b:SetText(text)
	b:SetTextColor(COL_TXT)
	b:SetTall(30)
	b.Paint = function(s, w, h)
		local c = col or COL_BG3
		if s:IsHovered() then
			c = Color(math.min(c.r + 30, 255), math.min(c.g + 30, 255), math.min(c.b + 30, 255))
		end
		draw.RoundedBox(4, 0, 0, w, h, c)
	end
	return b
end

----------------------------------------------------------------------
-- Menu
----------------------------------------------------------------------

----------------------------------------------------------------------
-- Catalogue des cours (relaye par le serveur, cle jamais exposee au client)
----------------------------------------------------------------------
MediaBoard.Cours = MediaBoard.Cours or {}
MediaBoard.CoursRecu = MediaBoard.CoursRecu or 0

net.Receive("mb_cours_list", function()
	local n = net.ReadUInt(8)
	local out = {}
	for i = 1, n do
		out[i] = {
			titre   = net.ReadString(),
			matiere = net.ReadString(),
			auteur  = net.ReadString(),
			url     = net.ReadString(),
			type    = net.ReadString(),
		}
	end
	MediaBoard.Cours = out
	MediaBoard.CoursRecu = CurTime()
	if MediaBoard.OnCours then MediaBoard.OnCours(out) end
end)

function MediaBoard.DemanderCours()
	net.Start("mb_cours_req")
	net.SendToServer()
end

function MediaBoard.OpenMenu(ent)
	if not IsValid(ent) then return end
	if IsValid(MediaBoard.Menu) then MediaBoard.Menu:Remove() end

	local frame = vgui.Create("DFrame")
	MediaBoard.Menu = frame
	frame:SetSize(760, 540)
	frame:Center()
	frame:SetTitle("")
	frame:SetDraggable(true)
	frame:ShowCloseButton(false)
	frame:MakePopup()
	frame.Paint = function(s, w, h)
		draw.RoundedBox(8, 0, 0, w, h, COL_BG)
		draw.RoundedBoxEx(8, 0, 0, w, 46, COL_BG2, true, true, false, false)
		draw.SimpleText("MEDIA BOARD", "DermaLarge", 18, 23, COL_TXT, 0, 1)
		draw.SimpleText("Imgur  /  YouTube  /  Canva  /  video  /  web",
			"DermaDefault", 232, 25, COL_DIM, 0, 1)
		surface.SetDrawColor(COL_ACC)
		surface.DrawRect(0, 46, w, 2)
	end

	local close = Button(frame, "X")
	close:SetSize(34, 26)
	close:SetPos(760 - 44, 10)
	close.DoClick = function() frame:Remove() end

	---------------------------------------------------------------
	-- Colonne gauche : reglages
	---------------------------------------------------------------
	local left = frame:Add("DPanel")
	left:SetPos(14, 58)
	left:SetSize(470, 468)
	Flat(left, COL_BG2, 6)

	local y = 12

	local lblURL = Label(left, "URL du media", COL_DIM)
	lblURL:SetPos(14, y)
	y = y + 20

	local entry = left:Add("DTextEntry")
	entry:SetPos(14, y)
	entry:SetSize(442, 30)
	entry:SetText(ent.MediaURL or "")
	entry:SetUpdateOnType(true)
	entry:SetPlaceholderText("https://imgur.com/...  |  https://youtu.be/...  |  canva.com/design/...")
	y = y + 38

	local lblDetect = Label(left, "", COL_ACC)
	lblDetect:SetPos(14, y)
	lblDetect:SetSize(442, 18)
	y = y + 26

	local function RefreshDetect()
		local url = string.Trim(entry:GetValue() or "")
		if url == "" then
			lblDetect:SetText("Vide -> ecran d'accueil")
			lblDetect:SetTextColor(COL_DIM)
			return
		end
		local t = MediaBoard.Detect(url)
		local host = MediaBoard.HostOf(url) or MediaBoard.HostOf("https://" .. url) or "?"
		lblDetect:SetText("Detecte : " .. MediaBoard.TypeName[t] .. "   (" .. host .. ")")
		lblDetect:SetTextColor(COL_ACC)
	end
	entry.OnChange = RefreshDetect
	RefreshDetect()

	-- type force
	Label(left, "Type", COL_DIM):SetPos(14, y)
	y = y + 20

	local cbType = left:Add("DComboBox")
	cbType:SetPos(14, y)
	cbType:SetSize(216, 26)
	for i = 0, 5 do
		cbType:AddChoice(MediaBoard.TypeName[i], i, ent:GetMediaType() == i)
	end
	if not cbType:GetSelected() then cbType:SetValue(MediaBoard.TypeName[0]) end

	-- resolution
	Label(left, "Qualite", COL_DIM):SetPos(244, y - 20)
	local cbRes = left:Add("DComboBox")
	cbRes:SetPos(240, y)
	cbRes:SetSize(216, 26)
	for i = 0, 3 do
		cbRes:AddChoice(MediaBoard.Resolutions[i][3], i, ent:GetRes() == i)
	end
	y = y + 38

	-- taille / modele de la plaque
	Label(left, "Taille de l'ecran", COL_DIM):SetPos(14, y)
	y = y + 20

	local cbModel = left:Add("DComboBox")
	cbModel:SetPos(14, y)
	cbModel:SetSize(442, 26)
	cbModel:AddChoice("-- ne pas changer --", 0, true)
	for i, m in ipairs(MediaBoard.Models) do
		cbModel:AddChoice(m.name, i, ent:GetModel() == m.model)
	end
	y = y + 38

	-- volume
	local sVol = left:Add("DNumSlider")
	sVol:SetPos(6, y)
	sVol:SetSize(450, 28)
	sVol:SetText("Volume")
	sVol:SetMin(0) sVol:SetMax(100) sVol:SetDecimals(0)
	sVol:SetValue(ent:GetMediaVolume())
	sVol.Label:SetTextColor(COL_TXT)
	y = y + 34

	local function Check(text, state, py)
		local c = left:Add("DCheckBoxLabel")
		c:SetPos(16, py)
		c:SetText(text)
		c:SetValue(state and true or false)
		c:SizeToContents()
		c.Label:SetTextColor(COL_TXT)
		return c
	end

	local cLoop   = Check("Lecture en boucle", ent:GetMediaLoop(), y)      y = y + 24
	local cDouble = Check("Afficher aussi au dos de la plaque", ent:GetDoubleSided(), y) y = y + 24
	local cPublic = Check("Tout le monde peut changer le media", ent:GetPublicEdit(), y) y = y + 32

	-- boutons d'action
	local bApply = Button(left, "Diffuser", COL_ACC)
	bApply:SetPos(14, y)
	bApply:SetSize(216, 34)

	local bFav = Button(left, "Ajouter aux favoris")
	bFav:SetPos(240, y)
	bFav:SetSize(216, 34)
	y = y + 42

	local bPlay   = Button(left, "Play")    bPlay:SetPos(14, y)  bPlay:SetSize(105, 30)
	local bPause  = Button(left, "Pause")   bPause:SetPos(127, y) bPause:SetSize(105, 30)
	local bSync   = Button(left, "Resync")  bSync:SetPos(240, y)  bSync:SetSize(105, 30)
	local bStop   = Button(left, "Stop")    bStop:SetPos(351, y)  bStop:SetSize(105, 30)
	y = y + 38

	local bRot = Button(left, "Pivoter l'ecran de 90 deg")
	bRot:SetPos(14, y)
	bRot:SetSize(442, 30)

	---------------------------------------------------------------
	-- Colonne droite : favoris
	---------------------------------------------------------------
	local right = frame:Add("DPanel")
	right:SetPos(494, 58)
	right:SetSize(252, 468)
	Flat(right, COL_BG2, 6)

	-- Cours deposes sur le hub : c'est l'usage principal en salle de classe, donc en haut.
	Label(right, "Cours Arkaia", COL_DIM):SetPos(12, 10)

	local coursList = right:Add("DListView")
	coursList:SetPos(10, 32)
	coursList:SetSize(232, 196)
	coursList:SetMultiSelect(false)
	coursList:AddColumn("Titre")
	coursList:AddColumn("Matiere"):SetFixedWidth(70)

	local coursData = {}
	local function RemplirCours(liste)
		coursData = liste or {}
		if not IsValid(coursList) then return end
		coursList:Clear()
		for i, c in ipairs(coursData) do
			local l = coursList:AddLine(c.titre or "(sans titre)", c.matiere or "")
			l.CoursIndex = i
		end
		if #coursData == 0 then
			local l = coursList:AddLine("Aucun cours publie", "")
			l.CoursIndex = nil
		end
	end
	RemplirCours(MediaBoard.Cours)
	MediaBoard.OnCours = function(liste) RemplirCours(liste) end
	frame.OnRemove = function() MediaBoard.OnCours = nil end
	MediaBoard.DemanderCours()

	coursList.OnRowSelected = function(_, _, line)
		local c = line and line.CoursIndex and coursData[line.CoursIndex]
		if not c then return end
		entry:SetText(c.url or "")
		-- Un fichier servi par le hub se lit en <video> : c'est le rendu FIABLE dans le
		-- navigateur de GMod (le lecteur YouTube, lui, casse sur l'erreur 153).
		if c.type == "video" then
			-- DComboBox n'expose pas de compteur d'options : les valeurs vivent dans .Data,
			-- remplie dans l'ordre des AddChoice. On y cherche le type video.
			for j, d in ipairs(cbType.Data or {}) do
				if tonumber(d) == MediaBoard.TYPE_VIDEO then
					cbType:ChooseOptionID(j)
					break
				end
			end
		end
		RefreshDetect()
	end

	local bCoursMaj = Button(right, "Actualiser les cours")
	bCoursMaj:SetPos(10, 232)
	bCoursMaj:SetSize(232, 24)
	bCoursMaj.DoClick = function() MediaBoard.DemanderCours() end

	Label(right, "Favoris", COL_DIM):SetPos(12, 266)

	local favList = right:Add("DListView")
	favList:SetPos(10, 288)
	favList:SetSize(232, 124)
	favList:SetMultiSelect(false)
	favList:AddColumn("Nom")

	local favs = {}
	local function RefreshFavs()
		favs = MediaBoard.LoadFavs()
		favList:Clear()
		for i, v in ipairs(favs) do
			local line = favList:AddLine(v.name or v.url)
			line.FavIndex = i
		end
	end
	RefreshFavs()

	favList.OnRowSelected = function(_, _, line)
		local f = favs[line.FavIndex]
		if f then
			entry:SetText(f.url)
			RefreshDetect()
		end
	end

	local bDelFav = Button(right, "Supprimer le favori")
	bDelFav:SetPos(10, 420)
	bDelFav:SetSize(232, 30)
	bDelFav.DoClick = function()
		local line = favList:GetSelectedLine()
		if not line then return end
		local row = favList:GetLine(line)
		if not row or not row.FavIndex then return end
		table.remove(favs, row.FavIndex)
		MediaBoard.SaveFavs(favs)
		RefreshFavs()
	end

	---------------------------------------------------------------
	-- Actions
	---------------------------------------------------------------
	local function SendSet()
		if not IsValid(ent) then frame:Remove() return end

		local mtype = tonumber(cbType:GetOptionData(cbType:GetSelectedID() or 1)) or 0
		local res   = tonumber(cbRes:GetOptionData(cbRes:GetSelectedID() or 1)) or MediaBoard.DefaultRes
		local mdl   = tonumber(cbModel:GetOptionData(cbModel:GetSelectedID() or 1)) or 0

		net.Start("mb_set")
			net.WriteEntity(ent)
			net.WriteString(string.Trim(entry:GetValue() or ""))
			net.WriteUInt(math.Clamp(mtype, 0, 5), 4)
			net.WriteUInt(math.Clamp(res, 0, 3), 2)
			net.WriteUInt(math.Clamp(math.Round(sVol:GetValue()), 0, 100), 7)
			net.WriteBool(cLoop:GetChecked())
			net.WriteBool(cDouble:GetChecked())
			net.WriteBool(cPublic:GetChecked())
			net.WriteUInt(math.Clamp(mdl, 0, 7), 3)
		net.SendToServer()
	end

	local function SendCmd(cmd)
		if not IsValid(ent) then frame:Remove() return end
		net.Start("mb_cmd")
			net.WriteEntity(ent)
			net.WriteUInt(cmd, 3)
		net.SendToServer()
	end

	bApply.DoClick = function() SendSet() end
	bPlay.DoClick  = function() SendCmd(MediaBoard.CMD_PLAY) end
	bPause.DoClick = function() SendCmd(MediaBoard.CMD_PAUSE) end
	bSync.DoClick  = function() SendCmd(MediaBoard.CMD_RESYNC) end
	bStop.DoClick  = function() SendCmd(MediaBoard.CMD_STOP) end
	bRot.DoClick   = function() SendCmd(MediaBoard.CMD_ROTATE) end

	bFav.DoClick = function()
		local url = string.Trim(entry:GetValue() or "")
		if url == "" then return end
		Derma_StringRequest("Favori", "Nom du favori :",
			string.sub(url, 1, 40), function(name)
				MediaBoard.AddFav(name ~= "" and name or url, url)
				RefreshFavs()
			end)
	end

	entry.OnEnter = function() SendSet() end
end

----------------------------------------------------------------------
-- Acces au menu : clic droit sur l'entite, ou commande console
----------------------------------------------------------------------

properties.Add("mediaboard_config", {
	MenuLabel = "Configurer l'ecran",
	Order     = 500,
	MenuIcon  = "icon16/television.png",

	Filter = function(self, ent, ply)
		if not IsValid(ent) or ent:GetClass() ~= "sent_mediaboard" then return false end
		return MediaBoard.CanEdit(ply, ent)
	end,

	Action = function(self, ent)
		MediaBoard.OpenMenu(ent)
	end,
})

-- Diagnostic : dit quelle version du code tourne et ce que l'ecran vise joue.
concommand.Add("mediaboard_debug", function()
	local test = MediaBoard.BuildYouTube("https://youtu.be/dQw4w9WgXcQ", 0, false)
	MsgN("[Media Board] version ", MediaBoard.Version)
	MsgN("  URL d'embed generee : ", test)
	if string.find(test, "enablejsapi", 1, true) then
		MsgN("  >>> ANCIEN CODE ENCORE CHARGE (enablejsapi present) : relance la map.")
	else
		MsgN("  >>> code a jour.")
	end

	local ent = LocalPlayer():GetEyeTrace().Entity
	if IsValid(ent) and ent:GetClass() == "sent_mediaboard" then
		MsgN("  Ecran vise : url=", tostring(ent.MediaURL),
			" type=", ent:GetMediaType(),
			" strategie YT=", tostring(ent.YTStage),
			" derniere URL=", tostring(ent.YTUrl))
	else
		MsgN("  (vise un Media Board pour voir son etat)")
	end
end)

-- Force une strategie YouTube precise sur l'ecran vise : mediaboard_ytstage 2
concommand.Add("mediaboard_ytstage", function(_, _, args)
	local ent = LocalPlayer():GetEyeTrace().Entity
	if not IsValid(ent) or ent:GetClass() ~= "sent_mediaboard" then
		MsgN("[Media Board] vise un Media Board.")
		return
	end
	if not ent.LoadYouTube or not ent.YTSource then
		MsgN("[Media Board] cet ecran ne joue pas de YouTube.")
		return
	end
	local stage = math.Clamp(tonumber(args[1]) or 1, 1, 4)
	MsgN("[Media Board] forcage strategie YouTube ", stage)
	ent:LoadYouTube(stage)
end)

concommand.Add("mediaboard_menu", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local ent = ply:GetEyeTrace().Entity
	if IsValid(ent) and ent:GetClass() == "sent_mediaboard" then
		MediaBoard.OpenMenu(ent)
	else
		chat.AddText(COL_ACC, "[Media Board] ", COL_TXT, "Vise un Media Board.")
	end
end)

