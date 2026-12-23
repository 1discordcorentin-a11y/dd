-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_research_board.lua
-- LD Intranet · registre competences scientifiques (client)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local LDNet = _G.LDNet
local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.ResearchBoardCache = LD_Intranet.ResearchBoardCache or { entries = {}, domain = "all" }
LD_Intranet.ResearchBoardTVCache = LD_Intranet.ResearchBoardTVCache or { byDomain = {} }
local pendingHost
local meritRequestId = 0
local meritPending

net.Receive(LD_Intranet.NET_RESEARCH_BOARD, function()
	local op = net.ReadString() or ""
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len)
	if op == "sync" then
		LD_Intranet.ResearchBoardCache = {
			entries = tbl.entries or {},
			domain = tbl.domain or "all",
			domains = tbl.domains or {},
		}
		if IsValid(pendingHost) and pendingHost._rebuildResearchBoard
			and (pendingHost._hubPage == nil or pendingHost._hubPage == "research_board") then
			pendingHost._rebuildResearchBoard()
		end
	elseif op == "board" then
		LD_Intranet.ResearchBoardTVCache = tbl or { byDomain = {} }
	elseif op == "merit_result" then
		if not meritPending or tbl.requestId ~= meritPending.id then return end
		local finish = meritPending.finish
		meritPending = nil
		LDNet.Toast(tbl.message or "Résultat de l’attribution indisponible.", tbl.ok and "ok" or "err")
		finish(tbl.ok)
	end
end)

function LD_Intranet.RequestResearchBoard(domain)
	if not LD_Intranet.IsModuleEnabled("research_board") then return end
	net.Start(LD_Intranet.NET_RESEARCH_BOARD)
	net.WriteString("get")
	net.WriteString(domain or "all")
	net.SendToServer()
end

--[[
Bouton filtre domaine avec barre de couleur.
@param parent Panel
@param label string
@param col Color|nil
@param active boolean
@param onClick function
@return Panel
]]
local function domainFilterBtn(parent, label, col, active, onClick)
	local b = LDNet.Button(parent, label, active and "primary" or "ghost", onClick)
	b:Dock(LEFT)
	if col then
		b.PaintOver = function(_, w, h)
			surface.SetDrawColor(col.r, col.g, col.b, active and 230 or 110)
			surface.DrawRect(S(6), h - S(3), w - S(12), S(2))
		end
	end
	return b
end

--[[
Puce domaine coloree (label + grade).
@param parent Panel
@param domainId string
@param level number
]]
local function domainChip(parent, domainId, level)
	local info = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(domainId)
	local label = (info and info.label) or tostring(domainId or "?")
	local col = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(domainId)
		or Color(140, 148, 160)
	local text = label .. " G" .. tostring(level or 0)
	surface.SetFont("LDN.Small")
	local tw = surface.GetTextSize(text)
	local chip = vgui.Create("DPanel", parent)
	chip:Dock(LEFT)
	chip:SetWide(math.max(S(72), tw + S(16)))
	chip:DockMargin(0, 0, Pad("tight"), 0)
	chip.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, Color(col.r, col.g, col.b, 28))
		surface.SetDrawColor(col.r, col.g, col.b, 160)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(col.r, col.g, col.b, 220)
		surface.DrawRect(0, 0, S(3), h)
		draw.SimpleText(text, "LDN.Small", S(10), h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	return chip
end

-- Formulaire d'attribution au mérite, accessible depuis le registre.
-- @param host Panel
-- @param scope string domaine autorisé ou "all"
-- @param back function retour au registre
local function openMeritForm(host, scope, back)
	host._rebuildResearchBoard = nil
	host:Clear()
	local page = LDNet.Page(host, {
		title = "Attribuer de l’XP au mérite",
		subtitle = "Récompenser la contribution d’un scientifique à la recherche.",
	})
	local backBtn = LDNet.Button(page, "Retour aux domaines", "ghost", back)
	backBtn:Dock(TOP)
	backBtn:SetTall(S(36))

	local filter = LD_Intranet.ResearchBoardCache.domain
	local selectedDomain = scope ~= "all" and scope
		or (LD_Intranet.IsResearchDomain(filter) and filter or "bio")
	LDNet.Section(page, "DOMAINE")
	local domains = LDNet.Row(page, 36)
	local buttons = {}
	for _, d in ipairs(LD_Intranet.ResearchDomains) do
		if scope == "all" or scope == d.id then
			local btn = LDNet.Button(domains, d.label, d.id == selectedDomain and "primary" or "ghost", function()
				selectedDomain = d.id
				for id, b in pairs(buttons) do
					b._variant = id == selectedDomain and "primary" or "ghost"
				end
			end)
			btn:Dock(LEFT)
			btn:SetWide(S(96))
			btn:DockMargin(0, 0, Pad("tight"), 0)
			buttons[d.id] = btn
		end
	end

	LDNet.Section(page, "BÉNÉFICIAIRE")
	local targets = vgui.Create("DScrollPanel", page)
	targets:Dock(TOP)
	targets:SetTall(S(168))
	LDNet.StyleScroll(targets)
	local candidates = {}
	for _, p in ipairs(player.GetAll()) do
		if LD_Intranet.CanReceiveResearchMerit(LocalPlayer(), p) then
			candidates[#candidates + 1] = p
		end
	end
	table.sort(candidates, function(a, b) return a:Nick() < b:Nick() end)
	local selected, selectedRow
	for _, p in ipairs(candidates) do
		local job = RPExtraTeams and RPExtraTeams[p:Team()]
		local row = LDNet.ListRow(targets, p:Nick(), job and job.name or "Scientifique", function(btn)
			if IsValid(selectedRow) then selectedRow._selected = false end
			selected, selectedRow = p, btn
			btn._selected = true
		end)
		row:Dock(TOP)
		row:SetTall(S(46))
		row:DockMargin(0, 0, 0, Pad("tight"))
	end
	if #candidates == 0 then
		local empty = vgui.Create("DLabel", targets)
		empty:Dock(TOP)
		empty:SetTall(S(46))
		empty:SetFont("LDN.Body")
		empty:SetTextColor(C.muted)
		empty:SetText("Aucun autre scientifique connecté.")
	end

	LDNet.Section(page, "RÉCOMPENSE")
	local amountIn = LDNet.Input(page, "Quantité d’XP")
	amountIn:Dock(TOP)
	amountIn:SetTall(S(40))
	amountIn:DockMargin(0, 0, 0, Pad("tight"))
	amountIn.Entry:SetNumeric(true)
	local reasonIn = LDNet.Input(page, "Motif de la récompense")
	reasonIn:Dock(TOP)
	reasonIn:SetTall(S(40))
	reasonIn:DockMargin(0, 0, 0, Pad("gap"))

	local submit = LDNet.Button(page, "Attribuer l’XP", "primary", function(btn)
		if meritPending then return end
		local amount = tonumber(amountIn.Entry:GetValue())
		local reason = string.Trim(reasonIn.Entry:GetValue())
		local info = LD_Intranet.GetResearchDomain(selectedDomain)
		if not LD_Intranet.CanReceiveResearchMerit(LocalPlayer(), selected) then
			LDNet.Toast("Sélectionnez un scientifique connecté.", "warn")
			return
		end
		if not amount or amount < 1 or amount > 65535 or amount % 1 ~= 0 then
			LDNet.Toast("Saisissez une quantité entière d’XP entre 1 et 65 535.", "warn")
			return
		end
		if reason == "" or #reason > 200 or string.find(reason, "%c") then
			LDNet.Toast("Renseignez un motif court et valide.", "warn")
			return
		end
		if not info then return end
		local sid = selected:SteamID64()
		local name = LDNet.Truncate(selected:Nick(), "LDN.Body", S(360))
		LDNet.Confirm(host, "Confirmer l’attribution",
			string.format("%s\n+%d XP · %s", name, amount, info.label), function()
				if not IsValid(btn) or meritPending then return end
				meritRequestId = (meritRequestId + 1) % 4294967296
				local requestId = meritRequestId
				btn:SetEnabled(false)
				meritPending = {
					id = requestId,
					finish = function(ok)
						if not IsValid(btn) then return end
						btn:SetEnabled(true)
						if ok then back() end
					end,
				}
				net.Start(LD_Intranet.NET_RESEARCH_BOARD)
				net.WriteString("merit")
				net.WriteUInt(requestId, 32)
				net.WriteString(sid)
				net.WriteString(info.id)
				net.WriteUInt(amount, 16)
				net.WriteString(reason)
				net.SendToServer()
				timer.Simple(8, function()
					if not meritPending or meritPending.id ~= requestId then return end
					meritPending = nil
					if IsValid(btn) then btn:SetEnabled(true) end
					LDNet.Toast("Aucune réponse du serveur. Vérifiez le registre.", "warn")
				end)
			end)
	end)
	submit:Dock(TOP)
	submit:SetTall(S(42))
	submit:SetEnabled(#candidates > 0)
end

function LD_Intranet.BuildResearchBoardTab(host)
	if not LD_Intranet.IsModuleEnabled("research_board") then return end
	pendingHost = host
	LD_Intranet.RequestResearchBoard("all")

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Domaines de spécialité",
			subtitle = "Personnel scientifique du site",
		})
		local cache = LD_Intranet.ResearchBoardCache or {}
		local scope = LD_Intranet.GetResearchMeritScope(LocalPlayer())
		if scope then
			local merit = LDNet.Button(page, "Attribuer de l’XP au mérite", "primary", function()
				openMeritForm(host, scope, function()
					host._rebuildResearchBoard = rebuild
					rebuild()
					LD_Intranet.RequestResearchBoard(cache.domain or "all")
				end)
			end)
			merit:Dock(TOP)
			merit:SetTall(S(40))
			merit:DockMargin(0, 0, 0, Pad("gap"))
		end
		local filter = LDNet.Row(page, 36)
		local bAll = domainFilterBtn(filter, "Tous", nil, cache.domain == "all", function()
			LD_Intranet.RequestResearchBoard("all")
		end)
		bAll:SetWide(S(64))

		for _, d in ipairs(LD_Intranet.ResearchDomains or {}) do
			local col = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(d.id)
			local b = domainFilterBtn(filter, d.label, col, cache.domain == d.id, function()
				LD_Intranet.RequestResearchBoard(d.id)
			end)
			b:SetWide(S(90))
			b:DockMargin(Pad("tight"), 0, 0, 0)
		end

		local isAll = (cache.domain or "all") == "all"
		LDNet.Section(page, isAll and "PERSONNEL PAR PROFIL" or "CLASSEMENT")
		local entries = cache.entries or {}
		if #entries == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(56))
			empty:DockMargin(0, 0, 0, Pad("tight"))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucun profil de competence enregistre.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		elseif isAll then
			for _, e in ipairs(entries) do
				local domains = e.domains or {}
				local card = LDNet.Card(page)
				card:Dock(TOP)
				card:SetTall(S(64))
				card:DockMargin(0, 0, 0, Pad("tight"))
				local name = e.name or "?"
				local maxLvl = tonumber(e.maxLevel) or 0
				card.PaintOver = function(_, w, h)
					draw.SimpleText(name, "LDN.Body", S(14), S(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					draw.SimpleText("max G" .. tostring(maxLvl), "LDN.Small", w - S(14), S(12), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
				end
				local chips = vgui.Create("DPanel", card)
				chips:Dock(BOTTOM)
				chips:SetTall(S(26))
				chips:DockMargin(S(12), 0, S(12), S(8))
				chips.Paint = function() end
				for _, d in ipairs(domains) do
					domainChip(chips, d.domain, d.level)
				end
			end
		else
			local domCol = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(cache.domain)
				or Color(140, 148, 160)
			for i, e in ipairs(entries) do
				local sub = (e.domainLabel or cache.domain or "") .. " · grade " .. tostring(e.level or 0)
				local row = LDNet.ListRow(page, tostring(i) .. ". " .. (e.name or "?"), sub, function() end)
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, Pad("tight"))
				row:SetTall(S(44))
				row.PaintOver = function(_, w, h)
					surface.SetDrawColor(domCol.r, domCol.g, domCol.b, 220)
					surface.DrawRect(0, 0, S(3), h)
				end
			end
		end
	end

	host._rebuildResearchBoard = rebuild
	rebuild()
end

