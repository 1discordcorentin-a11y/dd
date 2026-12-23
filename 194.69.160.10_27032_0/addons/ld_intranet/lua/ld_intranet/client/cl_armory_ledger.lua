-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_armory_ledger.lua
-- LD Intranet · armurerie ledger (client)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.ArmoryLedgerCache = LD_Intranet.ArmoryLedgerCache or { open = {}, canManage = false }
local pendingHost

net.Receive(LD_Intranet.NET_ARMORY_LEDGER, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len)
	LD_Intranet.ArmoryLedgerCache = {
		open = tbl.open or {},
		canManage = tbl.canManage == true,
	}
	if IsValid(pendingHost) and pendingHost._rebuildArmory
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "armory") then
		pendingHost._rebuildArmory()
	end
end)

function LD_Intranet.RequestArmoryLedger()
	if not LD_Intranet.IsModuleEnabled("armory_ledger") then return end
	net.Start(LD_Intranet.NET_ARMORY_LEDGER)
	net.WriteString("get")
	net.SendToServer()
end

--[[
Horodatage court HH:MM.
@param ts number
@return string
]]
local function fmtTime(ts)
	ts = tonumber(ts) or 0
	if ts <= 0 then return "—" end
	return os.date("%H:%M", ts) or "—"
end

function LD_Intranet.BuildArmoryLedgerTab(host)
	if not LD_Intranet.IsModuleEnabled("armory_ledger") then return end
	pendingHost = host
	LD_Intranet.RequestArmoryLedger()

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Armurerie",
			subtitle = "Toutes les armes encore sorties (site)",
		})
		local cache = LD_Intranet.ArmoryLedgerCache or {}
		LDNet.Section(page, "SORTIES OUVERTES")
		local list = cache.open or {}

		-- Dedup affichage par id
		local seen = {}
		local clean = {}
		for _, e in ipairs(list) do
			local id = tonumber(e.id) or 0
			local key = id > 0 and ("id:" .. id)
				or table.concat({ tostring(e.steamid or ""), tostring(e.weaponClass or ""), tostring(e.armoryId or ""), tostring(e.takenAt or 0) }, "|")
			if not seen[key] then
				seen[key] = true
				clean[#clean + 1] = e
			end
		end

		if #clean == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(56))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucune arme sortie.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return
		end

		for _, e in ipairs(clean) do
			local stolen = e.stolen == true
			local title = e.weaponLabel or e.weaponClass or "?"
			local who = stolen and "Arme volee" or (e.takenByName ~= "" and e.takenByName or "?")
			local sub = who .. " · " .. tostring(e.armoryId or "?") .. " · " .. fmtTime(e.takenAt)
			local rowH = cache.canManage and S(72) or S(48)
			local card = LDNet.Card(page)
			card:Dock(TOP)
			card:SetTall(rowH)
			card:DockMargin(0, 0, 0, Pad("tight"))
			local accent = stolen and (C.danger or Color(194, 59, 59)) or (C.teal or Color(72, 148, 148))
			card.PaintOver = function(_, w, h)
				surface.SetDrawColor(accent.r, accent.g, accent.b, 220)
				surface.DrawRect(0, 0, S(3), h)
				draw.SimpleText(title, "LDN.Body", S(14), S(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(sub, "LDN.Small", S(14), S(30), stolen and accent or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
			if cache.canManage then
				local b = LDNet.Button(card, "Marquer rendu", "secondary", function()
					net.Start(LD_Intranet.NET_ARMORY_LEDGER)
					net.WriteString("force_return")
					net.WriteUInt(e.id or 0, 16)
					net.SendToServer()
					LDNet.Toast("Check-out ferme", "ok")
				end)
				b:Dock(RIGHT)
				b:DockMargin(0, S(20), S(12), S(20))
				b:SetWide(S(130))
			end
		end
	end

	host._rebuildArmory = rebuild
	rebuild()
end

