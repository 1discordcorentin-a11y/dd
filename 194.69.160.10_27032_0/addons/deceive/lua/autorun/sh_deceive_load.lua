-- oink.industries
-- lua source: addons/deceive/lua/autorun/sh_deceive_load.lua

AddCSLuaFile("deceive/sh_main.lua")

if SERVER then
	include("deceive/sh_main.lua")
	return
end

local crateClass = "sent_disguise_crate"
local crateOverlayJobs = { classed = true, classedc = true, insurection = true }
local crates = {}
local nextCrateScan = 0

-- Affiche le repère à portée et en vue directe pour les métiers autorisés.
hook.Add("HUDPaint", "Deceive.DisguiseCrateOverlay", function()
	local ply = LocalPlayer()
	local ui = rawget(_G, "LDUI")
	if not IsValid(ply) or not ply:Alive() or not ui or not ui.PaintBevel then return end

	local api = rawget(_G, "deceive")
	local getTeam = api and api.PLAYER and api.PLAYER.Team
	local teamID = getTeam and getTeam(ply) or ply:Team()
	local job = RPExtraTeams and RPExtraTeams[teamID]
	if not job or not crateOverlayJobs[job.command] then return end

	local now = RealTime()
	if now >= nextCrateScan then
		nextCrateScan = now + 0.25
		crates = ents.FindByClass(crateClass)
	end

	local eyes = ply:EyePos()
	local s, c = ui.S, ui.C
	local width, height = s(212), s(52)
	for _, crate in ipairs(crates) do
		if IsValid(crate) and not crate:IsDormant() and not crate:GetDTBool(0)
			and eyes:DistToSqr(crate:GetPos()) <= 320 * 320 then
			local center = crate:OBBCenter()
			local anchor = crate:LocalToWorld(Vector(center.x, center.y, crate:OBBMaxs().z)) + Vector(0, 0, 8)
			local screen = anchor:ToScreen()
			if screen.visible and screen.x > 0 and screen.x < ScrW() and screen.y > 0 and screen.y < ScrH() then
				local trace = util.TraceLine({ start = eyes, endpos = anchor, filter = ply })
				if not trace.Hit or trace.Entity == crate then
					local x, y = screen.x - width * 0.5, screen.y - height
					ui.PaintBevel(x, y, width, height, s(7), c.inset, c.border)
					draw.SimpleText("Caisse de déguisement", "LD.Subhead", screen.x, y + s(8), c.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
					draw.SimpleText("[E] Se déguiser", "LD.Small", screen.x, y + s(29), c.classD, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				end
			end
		end
	end
end)

-- Initialise le client si le chargement de la carte n'a pas déjà créé son interface.
local function ensureClientInterface()
	local api = rawget(_G, "deceive")
	if not api or not api.Load then
		include("deceive/sh_main.lua")
		api = rawget(_G, "deceive")
	end
	if api and api.Load and not api.OpenInterface then api.Load() end
	if api and api.OpenInterface then return api end
end

hook.Add("InitPostEntity", "Deceive.ClientInterface", function()
	pcall(ensureClientInterface)
end)

include("deceive/sh_main.lua")

-- Reçoit les ouvertures de la caisse, de la mallette et des autres vestiaires.
-- Ce récepteur est disponible même si aucune interface Deceive n'a encore été ouverte.
net.Receive("deceive.interface", function()
	local index = net.ReadUInt(32)
	local ok, api = pcall(ensureClientInterface)
	if ok and api then
		api.OpenInterface(index)
	else
		notification.AddLegacy("Le menu de déguisement n’a pas pu être chargé.", NOTIFY_ERROR, 5)
	end
end)

-- Renvoie le métier apparent d'un joueur pour l'affichage du menu TAB.
local function displayedTeam(ply)
	local deceive = rawget(_G, "deceive")
	if not deceive or not deceive.Config or not deceive.Config.FakeJob then return end

	local index = ply.Deceive_UniformTeam or ply.Disguised_Team
	local job = index and RPExtraTeams and RPExtraTeams[index]
	if job then return index, job end
end

-- Raccorde les points d'affichage Onyx lorsque le menu TAB est disponible.
local function install()
	local onyx = rawget(_G, "onyx")
	local scoreboard = onyx and onyx.scoreboard
	local column = scoreboard and scoreboard.columns and scoreboard.columns.team
	local list = vgui.GetControlTable("onyx.Scoreboard.PlayerList")
	if not column or not list then return false end
	local row = vgui.GetControlTable("onyx.Scoreboard.PlayerLine")
	local changed = false

	if not column.LDDeceive then
		local getValue, getColor = column.getValue, column.getColor
		column.getValue = function(ply)
			return displayedTeam(ply) or getValue(ply)
		end
		column.getColor = function(ply)
			local index = displayedTeam(ply)
			if index then return scoreboard.ConvertTeamColor(team.GetColor(index)) end
			return getColor(ply)
		end
		column.LDDeceive = true
		changed = true
	end

	if not list.LDDeceive then
		local fetchCategory = list.FetchCategory
		list.FetchCategory = function(self, ply)
			local index, job = displayedTeam(ply)
			if not index then return fetchCategory(self, ply) end
			if scoreboard:GetOptionValue("group_teams") and job.category then return job.category end
			return team.GetName(index), team.GetColor(index)
		end
		list.LDDeceive = true
		changed = true
	end

	if row and not row.LDDeceive then
		local setupPlayer = row.SetupPlayer
		row.SetupPlayer = function(self, ply)
			setupPlayer(self, ply)
			local index = displayedTeam(ply)
			if not index then return end

			local color = team.GetColor(index)
			local accent = scoreboard.ConvertTeamColor(color)
			self.colorGradient = ColorAlpha(onyx.LerpColor(0.5, color, color_black), 40)
			self.stripeColor = ColorAlpha(accent, 255)
			self.avatar.color = accent
		end
		row.LDDeceive = true
		changed = true
	end

	return changed
end

-- Recharge la liste ouverte et réapplique la recherche et le tri après sa reconstruction.
local function refresh(frame)
	local list = IsValid(frame) and IsValid(frame.container) and frame.container.content
	if not IsValid(list) or not list.LDDeceive or not IsValid(list.list) then return end

	for _, category in ipairs(list.list:GetItems()) do category:Remove() end
	list.players = {}
	list:LoadPlayers()

	if list.LDDeceiveRefreshing then return end
	local think = list.Think
	list.LDDeceiveRefreshing = true
	list.Think = function(self)
		think(self)
		if self.queue and #self.queue > 0 then return end

		self.Think = think
		self.LDDeceiveRefreshing = nil
		local column = self.currentColumn
		if IsValid(column) then
			for index, candidate in ipairs(self.columns.columns) do
				if candidate == column then
					column.ascending = not column.ascending
					self:SortByColumn(index, column)
					break
				end
			end
		end

		local search = self.search:GetValue()
		if search and search ~= "" then self.search:OnValueChange(search) end
	end
end

-- Retrouve la fenêtre du scoreboard Onyx actuellement affichée.
local function getOpenFrame()
	local onyx = rawget(_G, "onyx")
	local scoreboard = onyx and onyx.scoreboard
	if scoreboard then return scoreboard.Frame end
end

-- Raccorde aussi la liste déjà ouverte lors d'un rechargement Lua.
local function installOpenFrame(frame)
	if not install() or not IsValid(frame) or not IsValid(frame.container) then return end

	local list = frame.container.content
	local proto = vgui.GetControlTable("onyx.Scoreboard.PlayerList")
	if not IsValid(list) or not proto then return end

	list.FetchCategory = proto.FetchCategory
	list.LDDeceive = proto.LDDeceive
	refresh(frame)
end

installOpenFrame(getOpenFrame())
hook.Add("InitPostEntity", "LD.DeceiveScoreboard", function() installOpenFrame(getOpenFrame()) end)
hook.Add("onyx.scoreboard.OnOpened", "LD.DeceiveScoreboard", installOpenFrame)
hook.Add("DeceiveDisplayedJobChanged", "LD.DeceiveScoreboard", function()
	refresh(getOpenFrame())
end)

