-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_stock.lua
-- LD Intranet · stocks (client)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.StockCache = LD_Intranet.StockCache or {
	items = {}, requests = {}, canManage = false, canRequest = false, budgetOpsPct = 0,
}
local pendingHost
local sending = false

net.Receive(LD_Intranet.NET_STOCK, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len)
	LD_Intranet.StockCache = {
		items = tbl.items or {},
		requests = tbl.requests or {},
		canManage = tbl.canManage == true,
		canRequest = tbl.canRequest == true,
		budgetOpsPct = tonumber(tbl.budgetOpsPct) or 0,
	}
	sending = false
	if IsValid(pendingHost) and pendingHost._rebuildStock
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "stock") then
		pendingHost._rebuildStock()
	end
end)

function LD_Intranet.RequestStock()
	if not LD_Intranet.IsModuleEnabled("stock") then return end
	net.Start(LD_Intranet.NET_STOCK)
	net.WriteString("get")
	net.SendToServer()
end

function LD_Intranet.BuildStockTab(host)
	if not LD_Intranet.IsModuleEnabled("stock") then return end
	pendingHost = host
	LD_Intranet.RequestStock()

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Logistique / Stocks",
			subtitle = "Inventaire site · part budget Ops "
				.. tostring((LD_Intranet.StockCache or {}).budgetOpsPct or 0) .. "%",
		})
		local cache = LD_Intranet.StockCache or {}

		LDNet.Section(page, "STOCK")
		for _, it in ipairs(cache.items or {}) do
			local sub = "SKU " .. (it.sku or "") .. " · min " .. tostring(it.minQty or 0)
			if it.low then sub = "BAS · " .. sub end
			local row = LDNet.ListRow(page, (it.label or "?") .. "  x" .. tostring(it.qty or 0), sub, function() end)
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, Pad("tight"))
			row:SetTall(S(48))
			if cache.canRequest then
				local actions = LDNet.Row(page, 28)
				actions:Dock(TOP)
				actions:DockMargin(0, 0, 0, Pad("tight"))
				local b = LDNet.Button(actions, "Demander 1", "secondary", function()
					if sending then return end
					sending = true
					net.Start(LD_Intranet.NET_STOCK)
					net.WriteString("request")
					net.WriteUInt(it.id or 0, 16)
					net.WriteUInt(1, 8)
					net.SendToServer()
					timer.Simple(1.5, function() sending = false end)
					LDNet.Toast("Demande envoyee", "ok")
				end)
				b:Dock(LEFT)
				b:SetWide(S(120))
			end
		end

		LDNet.Section(page, "DEMANDES")
		for _, r in ipairs(cache.requests or {}) do
			local sub = (r.status or "") .. " · " .. (r.byName or "")
			local row = LDNet.ListRow(page, (r.itemLabel or "?") .. " x" .. tostring(r.qty or 1), sub, function() end)
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, Pad("tight"))
			row:SetTall(S(44))
			if cache.canManage and r.status == "open" then
				local actions = LDNet.Row(page, 28)
				actions:Dock(TOP)
				actions:DockMargin(0, 0, 0, Pad("tight"))
				local ok = LDNet.Button(actions, "Approuver", "primary", function()
					net.Start(LD_Intranet.NET_STOCK)
					net.WriteString("resolve")
					net.WriteUInt(r.id or 0, 16)
					net.WriteBool(true)
					net.SendToServer()
				end)
				ok:Dock(LEFT)
				ok:SetWide(S(110))
				local no = LDNet.Button(actions, "Refuser", "ghost", function()
					net.Start(LD_Intranet.NET_STOCK)
					net.WriteString("resolve")
					net.WriteUInt(r.id or 0, 16)
					net.WriteBool(false)
					net.SendToServer()
				end)
				no:Dock(LEFT)
				no:SetWide(S(90))
				no:DockMargin(Pad("tight"), 0, 0, 0)
			end
		end
	end

	host._rebuildStock = rebuild
	rebuild()
end

