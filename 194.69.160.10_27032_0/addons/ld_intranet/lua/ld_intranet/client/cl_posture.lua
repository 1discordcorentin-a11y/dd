-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_posture.lua
-- LD Intranet · posture site (client) — embarque dans onglet Alertes
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.PostureCache = LD_Intranet.PostureCache or {
	zones = {}, canManage = false, manageZones = {},
}

-- Panneau posture a rafraichir (sous-arbre Alertes, pas tout le hub)
local pendingSection
local sendingZone = {} -- [zoneId] = true pendant envoi
local nextPostureRequest = 0

net.Receive(LD_Intranet.NET_POSTURE, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local data = net.ReadData(len)
	local tbl = LD_Intranet.NetUnpack(data, len)
	LD_Intranet.PostureCache = {
		zones = tbl.zones or {},
		canManage = tbl.canManage == true,
		manageZones = tbl.manageZones or {},
		syncedAt = CurTime(),
	}
	sendingZone = {}
	if IsValid(pendingSection) and pendingSection._rebuildPostureSection then
		pendingSection._rebuildPostureSection()
	end
end)

--[[
Demande sync posture.
@param maxAge number|nil age maximal du cache accepte
@return boolean requete envoyee
]]
function LD_Intranet.RequestPosture(maxAge)
	if not LD_Intranet.IsModuleEnabled("posture") then return false end
	local now = CurTime()
	local syncedAt = LD_Intranet.PostureCache.syncedAt
	if maxAge and syncedAt and now - syncedAt < maxAge then return false end
	if nextPostureRequest > now then return false end
	nextPostureRequest = now + 1
	net.Start(LD_Intranet.NET_POSTURE)
	net.WriteString("get")
	net.SendToServer()
	return true
end

--[[
Met a jour le cache local d'une zone (UI optimiste).
@param zoneId string
@param level string
]]
local function optimisticSet(zoneId, level)
	local zones = (LD_Intranet.PostureCache and LD_Intranet.PostureCache.zones) or {}
	for _, z in ipairs(zones) do
		if z.zone == zoneId then
			z.level = level
			return
		end
	end
end

--[[
Construit le bloc posture dans un conteneur (sans Clear du hub parent).
@param section Panel
]]
local function fillPostureSection(section)
	if not IsValid(section) then return end
	section:Clear()

	LDNet.Section(section, "POSTURE DU SITE")

	local cache = LD_Intranet.PostureCache or {}
	local zones = cache.zones or {}
	local manageZones = cache.manageZones or {}

	-- Grille 2x3 colonnes (cartes un peu plus hautes : blurb + desc niveau)
	local colW = S(158)
	local rowH = S(148)
	local gap = Pad("tight")
	local perRow = 3
	local rowsNeeded = math.ceil(math.max(1, #zones) / perRow)
	local grid = vgui.Create("DPanel", section)
	grid:Dock(TOP)
	grid:SetTall(rowsNeeded * (rowH + gap))
	grid:DockMargin(0, 0, 0, Pad("gap"))
	grid.Paint = function() end

	for i, z in ipairs(zones) do
		local col = ((i - 1) % perRow)
		local row = math.floor((i - 1) / perRow)
		local zInfo = LD_Intranet.GetPostureZoneInfo and LD_Intranet.GetPostureZoneInfo(z.zone)
		local zoneLabel = (zInfo and zInfo.label) or tostring(z.zone or "?")
		local zoneBlurb = (zInfo and zInfo.blurb) or ""
		local lvlLabel, _, lvlDesc = LD_Intranet.GetPostureLevelInfo(z.level)
		local colLevel = LD_Intranet.GetPostureLevelColor(z.level)
		local canEdit = manageZones[z.zone] == true
		local busy = sendingZone[z.zone] == true

		local card = LDNet.Card(grid)
		card:SetPos(col * (colW + gap), row * (rowH + gap))
		card:SetSize(colW, rowH)
		card.PaintOver = function(_, w, h)
			surface.SetDrawColor(colLevel.r, colLevel.g, colLevel.b, 255)
			surface.DrawRect(0, S(8), S(3), h - S(16))
			draw.SimpleText(zoneLabel, "LDN.CaptionB", S(12), S(6), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if zoneBlurb ~= "" then
				draw.SimpleText(
					LDNet.Truncate(zoneBlurb, "LDN.Caption", w - S(24)),
					"LDN.Caption", S(12), S(24), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
			end
			draw.SimpleText(lvlLabel, "LDN.Body", S(12), S(44), colLevel, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if lvlDesc and lvlDesc ~= "" then
				draw.SimpleText(
					LDNet.Truncate(lvlDesc, "LDN.Caption", w - S(24)),
					"LDN.Caption", S(12), S(64), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
			end
		end

		if canEdit then
			local btnRow = vgui.Create("DPanel", card)
			btnRow:Dock(BOTTOM)
			btnRow:SetTall(S(48))
			btnRow:DockMargin(S(6), 0, S(6), S(6))
			btnRow.Paint = function() end
			local short = { green = "V", yellow = "J", orange = "O", red = "R" }
			for _, lv in ipairs(LD_Intranet.PostureLevels or {}) do
				local selected = z.level == lv.id
				local b = LDNet.Button(btnRow, short[lv.id] or lv.label, selected and "primary" or "ghost", function()
					if busy or sendingZone[z.zone] then return end
					if z.level == lv.id then return end
					sendingZone[z.zone] = true
					optimisticSet(z.zone, lv.id)
					if IsValid(section) and section._rebuildPostureSection then
						section._rebuildPostureSection()
					end
					net.Start(LD_Intranet.NET_POSTURE)
					net.WriteString("set")
					net.WriteString(z.zone or "")
					net.WriteString(lv.id)
					net.WriteString(z.note or "")
					net.SendToServer()
					timer.Create("LD_Intranet.PostureUnlock." .. tostring(z.zone), 1.2, 1, function()
						sendingZone[z.zone] = nil
					end)
				end)
				b:Dock(LEFT)
				b:SetWide(S(32))
				b:DockMargin(0, 0, 2, 0)
				if busy then b:SetEnabled(false) end
			end
		end
	end

	if #zones == 0 then
		local empty = LDNet.Card(section)
		empty:Dock(TOP)
		empty:SetTall(S(40))
		empty:DockMargin(0, 0, 0, Pad("gap"))
		empty.PaintOver = function(_, w, h)
			draw.SimpleText("Chargement posture…", "LDN.Caption", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

--[[
Insere le bloc posture dans une page Alertes (entre alerte courante et historique).
@param page Panel  LDNet.Page
]]
function LD_Intranet.BuildPostureSection(page)
	if not LD_Intranet.IsModuleEnabled("posture") then return end
	if not IsValid(page) then return end

	local section = vgui.Create("DPanel", page)
	section:Dock(TOP)
	section:DockMargin(0, 0, 0, 0)
	section.Paint = function() end
	-- hauteur estimee 2 rangees + section title
	section:SetTall(S(28) + 2 * (S(148) + Pad("tight")) + Pad("gap"))

	pendingSection = section
	section._rebuildPostureSection = function()
		if not IsValid(section) then return end
		fillPostureSection(section)
		-- retaille selon contenu
		local kids = section:GetChildren()
		local h = 0
		for _, c in ipairs(kids) do
			if IsValid(c) then
				local _, top, _, bot = 0, 0, 0, 0
				if c.GetDockMargin then
					local l, t, r, b = c:GetDockMargin()
					top, bot = t or 0, b or 0
				end
				h = h + c:GetTall() + top + bot
			end
		end
		section:SetTall(math.max(S(40), h))
	end

	LD_Intranet.RequestPosture()
	section._rebuildPostureSection()
end

--[[
Compat: ancien onglet dedie (redirige vers section si appele).
@param host Panel
]]
function LD_Intranet.BuildPostureTab(host)
	if not IsValid(host) then return end
	host:Clear()
	local page = LDNet.Page(host, {
		title = "Posture du site",
		subtitle = "Voir aussi l'onglet Alertes",
	})
	LD_Intranet.BuildPostureSection(page)
end

