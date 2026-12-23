-- oink.industries
-- lua source: addons/deceive/lua/deceive/cl_interface.lua
if IsValid(deceive.GUI) then deceive.GUI:Remove() end

local openTimer = "deceive.interface.open"
timer.Remove(openTimer)

local cmd = deceive.Config and deceive.Config.UndisguiseCommand or "undisguise"
local L = deceive.Translate
local LDUI

local crateClass = "sent_disguise_crate"
-- Lit le booléen réseau de la caisse, même avant le chargement de son script client.
local function isCrateExhausted(crate)
	if crate.GetExhausted then return crate:GetExhausted() end
	return crate:GetDTBool(0)
end

-- Libellés disponibles même si le client a encore les anciens fichiers de langue.
local menuFallback = {
	disguise_ui_window_title = { "Déguisement", "Disguise" },
	disguise_ui_select_preview = { "Choisis une tenue ou un joueur pour afficher l’aperçu.", "Choose a uniform or a player to see the preview." },
	disguise_ui_preview_unavailable = { "Aperçu indisponible.", "Preview unavailable." },
	disguise_ui_no_uniforms = { "Aucun uniforme disponible.", "No uniforms available." },
	disguise_ui_no_players = { "Aucun joueur éligible connecté.", "No eligible players are online." },
}

-- Lit un libellé récent (key : string) et replie sa traduction si elle manque.
local function menuText(key)
	local value = L(key, true)
	if value then return value end

	local language = deceive.Language and deceive.Language:GetString():upper() or "FR"
	return menuFallback[key][language == "FR" and 1 or 2]
end

local PANEL = {}

-- Crée un libellé de la palette LDUI (parent : Panel, font : string, color : Color).
local function addLabel(parent, font, color, value)
	local label = vgui.Create("DLabel", parent)
	label:SetFont(font)
	label:SetTextColor(color)
	label:SetText(value or "")
	return label
end

function PANEL:Init()
	local s, c = LDUI.S, LDUI.C

	self.Actions = vgui.Create("EditablePanel", self)
	self.Actions:Dock(BOTTOM)
	self.Actions:DockMargin(0, s(12), 0, 0)
	self.Actions:SetTall(s(42))

	self.Apply = LDUI.Button(self.Actions, L"disguise_ui_action", "primary", function()
		self:ApplySelection()
	end)
	self.Apply:Dock(RIGHT)
	self.Apply:SetWide(s(170))
	self.Apply:SetEnabled(false)

	local hint = string.format(L"disguise_ui_undisguise1", cmd)
	local help = addLabel(self.Actions, "LD.Small", c.muted, hint)
	help:Dock(FILL)
	help:DockMargin(0, 0, s(10), 0)
	help:SetWrap(true)
	help:SetTooltip(hint .. "\n" .. string.format(L"disguise_ui_undisguise2", cmd))

	self.Body = vgui.Create("EditablePanel", self)
	self.Body:Dock(FILL)

	self.Catalog = vgui.Create("EditablePanel", self.Body)
	self.Tabs = LDUI.Segmented(self.Catalog, { L"disguise_ui_uniforms", L"disguise_ui_players" }, function(index)
		self:SetUniformMode(index == 1)
	end)
	self.Tabs:Dock(TOP)
	self.Tabs:DockMargin(0, 0, 0, s(8))
	self.Tabs:SetTall(s(36))

	self.Scroll = vgui.Create("DScrollPanel", self.Catalog)
	self.Scroll:Dock(FILL)
	LDUI.StyleScroll(self.Scroll)

	self.Empty = addLabel(self.Catalog, "LD.Body", c.muted)
	self.Empty:Dock(FILL)
	self.Empty:SetWrap(true)
	self.Empty:SetContentAlignment(5)

	self.Detail = LDUI.Card(self.Body)
	self.Detail:DockPadding(s(12), s(10), s(12), s(12))
	self.Title = addLabel(self.Detail, "LD.Headline", c.text)
	self.Title:Dock(TOP)
	self.Title:SetTall(s(29))

	self.Subtitle = addLabel(self.Detail, "LD.Small", c.muted)
	self.Subtitle:Dock(TOP)
	self.Subtitle:SetTall(s(22))

	self.Facts = addLabel(self.Detail, "LD.Small", c.muted)
	self.Facts:Dock(BOTTOM)
	self.Facts:SetTall(s(55))
	self.Facts:SetWrap(true)

	self.PreviewArea = vgui.Create("EditablePanel", self.Detail)
	self.PreviewArea:Dock(FILL)
	self.PreviewArea:DockMargin(0, s(5), 0, s(5))
	self.PreviewArea.Paint = function(_, w, h)
		LDUI.PaintBevel(0, 0, w, h, s(8), c.inset, c.border)
	end

	self.Preview = vgui.Create("DModelPanel", self.PreviewArea)
	self.Preview:Dock(FILL)
	self.Preview:SetFOV(34)
	self.Preview.LayoutEntity = function() end
	self.Preview.PerformLayout = function(panel, w, h)
		local model = panel:GetEntity()
		if not IsValid(model) or w <= 0 or h <= 0 then return end
		local mins, maxs = model:GetRenderBounds()
		local center = (mins + maxs) * 0.5
		local size = maxs - mins
		local aspect = math.max(w / h, 0.25)
		local distance = math.max(size.z, math.max(size.x, size.y) / aspect, 32) * 1.9
		panel:SetLookAt(center)
		panel:SetCamPos(center + Vector(distance, 0, distance * 0.07))
	end

	self.PreviewEmpty = addLabel(self.PreviewArea, "LD.Body", c.muted, menuText("disguise_ui_select_preview"))
	self.PreviewEmpty:Dock(FILL)
	self.PreviewEmpty:SetWrap(true)
	self.PreviewEmpty:SetContentAlignment(5)

	local menu = self
	self.Body.PerformLayout = function(_, w, h)
		local gap = s(12)
		if w >= s(670) then
			local listWidth = math.floor((w - gap) * 0.53)
			menu.Catalog:SetPos(0, 0)
			menu.Catalog:SetSize(listWidth, h)
			menu.Detail:SetPos(listWidth + gap, 0)
			menu.Detail:SetSize(w - listWidth - gap, h)
		else
			local listHeight = math.floor((h - gap) * 0.48)
			menu.Catalog:SetPos(0, 0)
			menu.Catalog:SetSize(w, listHeight)
			menu.Detail:SetPos(0, listHeight + gap)
			menu.Detail:SetSize(w, h - listHeight - gap)
		end
	end
end

-- Met à jour l'aperçu et le bouton pour la sélection (ID de métier, joueur ou nil).
function PANEL:Select(candidate)
	local entry = self.Candidates[candidate]
	self.Selected = entry and candidate or nil
	self.Apply:SetEnabled(entry ~= nil)
	self.Preview:SetVisible(false)
	self.PreviewEmpty:SetVisible(true)
	self.Facts:SetVisible(false)
	self.Title:SetVisible(entry ~= nil)
	self.Subtitle:SetVisible(entry ~= nil)

	if not entry then
		local preview = self.Preview:GetEntity()
		if IsValid(preview) then preview:Remove() end
		self.Preview:SetEntity(nil)
		self.PreviewEmpty:SetText(menuText("disguise_ui_select_preview"))
		return
	end

	local job = entry.job
	local player = not self.UniformMode and candidate or nil
	local model = self.UniformMode and entry.model or player:GetModel()
	self.Title:SetText(entry.title)
	self.Title:SetTooltip(entry.title)
	self.Subtitle:SetText(entry.subtitle)
	self.Subtitle:SetTooltip(entry.subtitle)
	self.Preview:SetModel(model or "")
	local preview = self.Preview:GetEntity()
	if IsValid(preview) then
		preview:SetAngles(Angle(0, 25, 0))
		if self.UniformMode then
			deceive.ApplyUniformAppearance(preview, job)
		else
			preview.GetPlayerColor = function()
				return IsValid(player) and player:GetPlayerColor() or Vector(1, 1, 1)
			end
		end
		self.Preview:SetVisible(true)
		self.PreviewEmpty:SetVisible(false)
		self.Preview:InvalidateLayout(true)
	else
		self.PreviewEmpty:SetText(menuText("disguise_ui_preview_unavailable"))
	end

	if player then
		local yes, no = L"disguise_ui_yes", L"disguise_ui_no"
		self.Facts:SetText(table.concat({
			L"disguise_ui_info_gunlicensed" .. " " .. (player:getDarkRPVar("HasGunlicense", true) and yes or no),
			L"disguise_ui_info_wanted" .. " " .. (player:getDarkRPVar("wanted", true) and yes or no),
			L"disguise_ui_info_arrested" .. " " .. (player:getDarkRPVar("Arrested", true) and yes or no),
		}, "\n"))
		self.Facts:SetVisible(true)
	end
end

-- Ajoute une ligne du catalogue (entry : fiche d'affichage, key : ID ou joueur).
function PANEL:AddCandidateRow(key, entry)
	local s, c = LDUI.S, LDUI.C
	local row = self.Scroll:Add("DButton")
	row:Dock(TOP)
	row:DockMargin(0, 0, s(5), s(6))
	row:SetTall(s(50))
	row:SetText("")
	row:SetCursor("hand")
	row:SetTooltip(entry.title .. "\n" .. entry.subtitle)
	row.DoClick = function() self:Select(key) end
	row.Paint = function(panel, w, h)
		local selected = self.Selected == key
		local hover = panel:IsHovered()
		LDUI.PaintBevel(0, 0, w, h, s(6), hover and c.raised or c.card, selected and c.redFocus or c.border)
		surface.SetDrawColor(selected and c.red or entry.job.color or c.borderHover)
		surface.DrawRect(s(1), s(12), s(3), h - s(21))

		if panel.TextWidth ~= w then
			panel.TextWidth = w
			panel.Title = LDUI.Truncate(entry.title, "LD.Subhead", w - s(24))
			panel.Subtitle = LDUI.Truncate(entry.subtitle, "LD.Small", w - s(24))
		end
		draw.SimpleText(panel.Title, "LD.Subhead", s(13), s(6), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(panel.Subtitle, "LD.Small", s(13), s(26), c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

-- Actualise les lignes lorsqu'un métier, un nom ou un joueur disponible change.
function PANEL:RefreshList(force)
	local entries, ordered = {}, {}
	local function add(key, job, title, subtitle, model)
		entries[key] = { job = job, title = title, subtitle = subtitle, model = model }
		ordered[#ordered + 1] = key
	end

	if self.UniformMode then
		for teamID in pairs(RPExtraTeams or {}) do
			local job, model = deceive.GetUniform(teamID)
			if job then add(teamID, job, job.name, job.category or "", model) end
		end
	else
		local me = LocalPlayer()
		for _, player in ipairs(player.GetAll()) do
			if player ~= me then
				local job = deceive.GetRealJob(player)
				if deceive.IsJobAllowed(job, deceive.Config.NoDisguiseIntoJobs) then
					add(player, job, player:Nick(true), job.name)
				end
			end
		end
	end

	local previous = self.Candidates
	if not force and previous and #ordered == self.CandidateCount then
		local changed = false
		for key, entry in pairs(entries) do
			local old = previous[key]
			if not old or old.job ~= entry.job or old.title ~= entry.title or old.subtitle ~= entry.subtitle
				or old.model ~= entry.model then
				changed = true
				break
			end
		end
		if not changed then return end
	end

	table.sort(ordered, function(a, b)
		local first, second = entries[a], entries[b]
		if first.title == second.title then return first.subtitle < second.subtitle end
		return first.title:lower() < second.title:lower()
	end)

	self.Candidates = entries
	self.CandidateCount = #ordered
	self.Scroll:Clear()
	for _, key in ipairs(ordered) do self:AddCandidateRow(key, entries[key]) end
	self.Scroll:SetVisible(#ordered > 0)
	self.Empty:SetVisible(#ordered == 0)
	self.Empty:SetText(menuText(self.UniformMode and "disguise_ui_no_uniforms" or "disguise_ui_no_players"))
	self:Select(self.Selected)
end

-- Sélectionne le catalogue d'uniformes (true) ou la liste des joueurs (false).
function PANEL:SetUniformMode(mode)
	if self.UniformMode == mode then return end
	self.UniformMode = mode
	self.Tabs._active = mode and 1 or 2
	self.Selected = nil
	self:RefreshList(true)
end

-- Valide la sélection et envoie les mêmes identifiants au serveur qu'avant.
function PANEL:ApplySelection()
	if not IsValid(self.Source) then self.Frame:Remove() return end

	local channel, selection
	if self.UniformMode then
		if not self.Selected or not deceive.GetUniform(self.Selected) then
			notification.AddLegacy(L"disguise_ui_invalid_uniform", NOTIFY_ERROR, 5)
			self:RefreshList(true)
			return
		end
		channel, selection = "deceive.uniform", self.Selected
	else
		local player = self.Selected
		local job = IsValid(player) and deceive.GetRealJob(player)
		if not job or not deceive.IsJobAllowed(job, deceive.Config.NoDisguiseIntoJobs) then
			notification.AddLegacy(L"disguise_ui_invalid_target", NOTIFY_ERROR, 5)
			self:RefreshList(true)
			return
		end
		channel, selection = "deceive.interface", player:UserID()
	end

	self.Apply:SetEnabled(false)
	net.Start(channel)
		net.WriteUInt(selection, 32)
		net.WriteUInt(self.Source:EntIndex(), 32)
	net.SendToServer()
	self.Frame:Close()
end

function PANEL:Think()
	if not self.Source or self.Frame._closing then return end

	local me = LocalPlayer()
	if not IsValid(self.Source) or not IsValid(me) or not me:Alive() then
		self.Frame:Remove()
		return
	end

	local class = self.Source:GetClass()
	local briefcase = class == "swep_disguise_briefcase"
	local now = RealTime()
	if (briefcase and (me:GetActiveWeapon() ~= self.Source or me:InVehicle()))
		or (class == crateClass and isCrateExhausted(self.Source))
		or (not briefcase and now >= self.OpenedAt + 0.25 and not deceive.IsInDisguiseRange(me, self.Source)) then
		self.Frame:Remove()
		return
	end
	if (self.NextListRefresh or 0) <= now then
		self.NextListRefresh = now + 0.5
		self:RefreshList()
	end
end

vgui.Register("deceive.interface", PANEL, "EditablePanel")

-- Affiche le vestiaire LDUI pour l'entité source et restaure le choix après un redimensionnement.
local function openDisguiseMenu(ent, savedMode, savedSelection)
	LDUI = rawget(_G, "LDUI")
	if not LDUI or not LDUI.Frame then return false end

	local frame = deceive.GUI
	if IsValid(frame) and (frame.Entity ~= ent or frame._closing) then frame:Remove() end
	if not IsValid(frame) then
		local scale = ScrH() / 1080
		local maxWidth = math.min(1120, math.floor(ScrW() / scale) - 32)
		frame = LDUI.Frame({
			title = menuText("disguise_ui_window_title"),
			overline = "DECEIVE",
			bevel = true,
			footerH = 0,
			wFrac = 0.57,
			hFrac = 0.66,
			minW = math.min(780, maxWidth),
			maxW = maxWidth,
			minH = 530,
			maxH = 760,
			noOpenAnim = savedMode ~= nil,
		})
		if not IsValid(frame) then return false end
		deceive.GUI = frame
		frame.Entity = ent
		frame.Menu = vgui.Create("deceive.interface", frame._content)
		if not IsValid(frame.Menu) then frame:Remove() return false end
		frame.Menu:Dock(FILL)
		frame.Menu.Frame = frame
		frame.Menu.Source = ent
		frame.Menu.OpenedAt = RealTime()

		local supportsUniform = deceive.SupportsUniforms(ent:GetClass()) and deceive.Config.FakeModel
		frame.Menu.Tabs:SetVisible(supportsUniform)
		frame.Menu:SetUniformMode(supportsUniform == true and savedMode ~= false)
		if savedSelection then frame.Menu:Select(savedSelection) end
	else
		frame.Menu.OpenedAt = RealTime()
		frame:MakePopup()
		frame:MoveToFront()
	end

	if ent:GetClass() == "bodyman_closet" and BODYMAN and IsValid(BODYMAN.Menu) then
		BODYMAN.Menu:Remove()
	end
	return true
end

hook.Add("OnScreenSizeChanged", "deceive.interface.resize", function()
	local frame = deceive.GUI
	if not IsValid(frame) or frame._closing or not IsValid(frame.Entity) or not IsValid(frame.Menu) then return end
	local source, mode, selection = frame.Entity, frame.Menu.UniformMode, frame.Menu.Selected
	timer.Simple(0, function()
		if deceive.GUI ~= frame or not IsValid(frame) or frame._closing or not IsValid(source) then return end
		frame:Remove()
		openDisguiseMenu(source, mode, selection)
	end)
end)



-- Ouvre Deceive à partir d'un index réseau et appelle le secours éventuel en cas d'échec.
function deceive.OpenInterface(index, fallback)
	local function failed(reason)
		if fallback then
			fallback(reason)
		else
			notification.AddLegacy(L"disguise_ui_source_unavailable", NOTIFY_ERROR, 5)
		end
	end

	local function open(source)
		local ok, shown = pcall(openDisguiseMenu, source)
		if ok and shown then return end
		if IsValid(deceive.GUI) then deceive.GUI:Remove() end
		failed(ok and "Le panneau Deceive n’a pas pu être créé." or tostring(shown))
	end

	timer.Remove(openTimer)
	local ent = Entity(index)
	if IsValid(ent) then open(ent) return end

	-- L'ordre d'ouverture peut arriver avant la réplication de l'entité source.
	local attemptsLeft = 10
	timer.Create(openTimer, 0.1, attemptsLeft, function()
		local source = Entity(index)
		if IsValid(source) then
			timer.Remove(openTimer)
			open(source)
			return
		end
		attemptsLeft = attemptsLeft - 1
		if attemptsLeft == 0 then
			failed("L’armoire n’est pas disponible côté client.")
		end
	end)
end

net.Receive("deceive.notify", function()
	local str = net.ReadString()
	local typ = net.ReadUInt(8)
	local time = net.ReadUInt(8)
	local extra = net.ReadTable()
	local template = L(str, true)
	local message = template and string.format(template, unpack(extra)) or str
	notification.AddLegacy(message, typ, time)
end)

concommand.Add(cmd, function()
	-- lazy but should do the trick nicely
	RunConsoleCommand("say", "/" .. cmd)
end)

