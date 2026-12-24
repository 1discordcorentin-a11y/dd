-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/client/cl_cache.lua
-- LD_Docs · client cache + outbound net (hub legacy + generic kinds)
if not CLIENT then return end

LD_Docs = LD_Docs or {}

LD_Docs._rules = LD_Docs._rules or nil
LD_Docs._news = LD_Docs._news or {}
LD_Docs._tips = LD_Docs._tips or {}
LD_Docs._quotes = LD_Docs._quotes or {}
LD_Docs._byKind = LD_Docs._byKind or {}
LD_Docs._synced = LD_Docs._synced or false

function LD_Docs.GetRules()
	return LD_Docs._rules
end

function LD_Docs.GetNews()
	return LD_Docs.SanitizeNewsList(LD_Docs._news or {})
end

function LD_Docs.GetTips()
	return LD_Docs.SanitizeNewsList(LD_Docs._tips or {})
end

function LD_Docs.GetQuotes()
	return LD_Docs._quotes or {}
end

function LD_Docs.GetNewsById(id)
	for _, it in ipairs(LD_Docs._news or {}) do
		if it.id == id then return it end
	end
end

function LD_Docs.GetTipById(id)
	for _, it in ipairs(LD_Docs._tips or {}) do
		if it.id == id then return it end
	end
end

--[[ List(kind, filter?) -> documents from client cache ]]
function LD_Docs.List(kind, filter)
	kind = tostring(kind or "")
	local list = LD_Docs._byKind[kind] or {}
	if not filter then return list end
	local out = {}
	for _, d in ipairs(list) do
		local ok = true
		if filter.owner and d.owner ~= filter.owner then ok = false end
		if filter.status and d.status ~= filter.status then ok = false end
		if filter.theme and d.theme ~= filter.theme then ok = false end
		if ok then out[#out + 1] = d end
	end
	return out
end

function LD_Docs.Get(id)
	id = tostring(id or "")
	for _, list in pairs(LD_Docs._byKind) do
		for _, d in ipairs(list) do
			if d.id == id then return d end
		end
	end
	if LD_Docs._rules and LD_Docs._rules.id == id then return LD_Docs._rules end
end

function LD_Docs.ApplySync(payload)
	if not istable(payload) then return end
	if payload.rules then
		LD_Docs._rules = LD_Docs.SanitizeDocument(payload.rules)
	end
	if payload.news then
		LD_Docs._news = LD_Docs.SanitizeNewsList(payload.news)
	end
	if payload.tips then
		LD_Docs._tips = LD_Docs.SanitizeNewsList(payload.tips)
	end
	if payload.quotes then
		LD_Docs._quotes = LD_Docs.SanitizeQuotesList(payload.quotes)
	end
	LD_Docs._synced = true
	hook.Run("LD_Docs.Synced")
end

function LD_Docs.ApplyList(payload)
	if not istable(payload) then return end
	local kind = tostring(payload.kind or "")
	if kind == "" then return end
	local items = {}
	for _, d in ipairs(payload.items or {}) do
		local s = LD_Docs.SanitizeDocument(d)
		if s then items[#items + 1] = s end
	end
	LD_Docs._byKind[kind] = items
	hook.Run("LD_Docs.ListSynced", kind)
	hook.Run("LD_Docs.Synced")
end

function LD_Docs.RequestSync()
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_REQ, 4)
	net.SendToServer()
end

--[[ RequestList(kind, filter?) ]]
function LD_Docs.RequestList(kind, filter)
	kind = tostring(kind or "")
	if kind == "" then return end
	local body = { kind = kind }
	if istable(filter) then
		body.owner = filter.owner
		body.status = filter.status
		body.theme = filter.theme
	end
	local comp, len = LD_Docs.EncodePayload(body)
	if not comp or len < 1 then return end
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_LIST_REQ, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
end

--[[ Create(kind, title, opts?) -> doc (local); call Save to persist ]]
function LD_Docs.Create(kind, title, opts)
	opts = opts or {}
	local kdef = LD_Docs.GetKind(kind)
	local doc
	if kdef and kdef.template then
		doc = kdef.template()
	end
	doc = LD_Docs.SanitizeDocument(doc) or LD_Docs.NewDocument(kind, title, opts)
	doc.kind = tostring(kind)
	doc.title = tostring(title or doc.title)
	doc.status = "draft"
	if opts.theme then doc.theme = tostring(opts.theme) end
	if opts.clearance then doc.clearance = tonumber(opts.clearance) or 0 end
	local lp = LocalPlayer()
	if IsValid(lp) then
		doc.owner = lp:SteamID64() or ""
		doc.author = lp:Nick()
	end
	return doc
end

function LD_Docs.Save(doc)
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return false end
	local comp, len = LD_Docs.EncodePayload(doc)
	if not comp or len < 1 then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_UPSERT, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
	return true
end

function LD_Docs.Delete(kind, id)
	kind = tostring(kind or "")
	id = tostring(id or "")
	if kind == "" or id == "" then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_DELETE, 4)
	net.WriteString(kind)
	net.WriteString(id)
	net.SendToServer()
	return true
end

local function sendWorkflow(op, id, note)
	local comp, len = LD_Docs.EncodePayload({ id = id, note = note or "" })
	if not comp or len < 1 then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(op, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
	return true
end

function LD_Docs.Submit(id)
	return sendWorkflow(LD_Docs.OP_SUBMIT, id, "")
end

function LD_Docs.Approve(id, note)
	return sendWorkflow(LD_Docs.OP_APPROVE, id, note)
end

function LD_Docs.Reject(id, note)
	return sendWorkflow(LD_Docs.OP_REJECT, id, note)
end

function LD_Docs.SaveRules(doc)
	if not LD_Docs.IsEditor() then return false end
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return false end
	local comp, len = LD_Docs.EncodePayload(doc)
	if not comp or len < 1 then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_SAVE_RULES, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
	return true
end

local function sendFeedUpsert(op, item)
	if not LD_Docs.IsEditor() then return false end
	item = LD_Docs.SanitizeNewsItem(item)
	if not item then return false end
	local comp, len = LD_Docs.EncodePayload(item)
	if not comp or len < 1 then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(op, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
	return true
end

local function sendFeedDelete(op, id)
	if not LD_Docs.IsEditor() then return false end
	if not id or id == "" then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(op, 4)
	net.WriteString(id)
	net.SendToServer()
	return true
end

function LD_Docs.UpsertNews(item)
	return sendFeedUpsert(LD_Docs.OP_NEWS_UPSERT, item)
end

function LD_Docs.DeleteNews(id)
	return sendFeedDelete(LD_Docs.OP_NEWS_DELETE, id)
end

function LD_Docs.UpsertTip(item)
	return sendFeedUpsert(LD_Docs.OP_TIPS_UPSERT, item)
end

function LD_Docs.DeleteTip(id)
	return sendFeedDelete(LD_Docs.OP_TIPS_DELETE, id)
end

function LD_Docs.SaveQuotes(list)
	if not LD_Docs.IsEditor() then return false end
	list = LD_Docs.SanitizeQuotesList(list)
	local comp, len = LD_Docs.EncodePayload({ items = list })
	if not comp or len < 1 then return false end
	net.Start(LD_Docs.NET)
	net.WriteUInt(LD_Docs.OP_QUOTES_SAVE, 4)
	net.WriteUInt(len, 32)
	net.WriteData(comp, len)
	net.SendToServer()
	return true
end

net.Receive(LD_Docs.NET, function()
	local op = net.ReadUInt(4)
	if op == LD_Docs.OP_SYNC then
		local len = net.ReadUInt(32)
		if len < 1 or len > 2 * 1024 * 1024 then return end
		LD_Docs.ApplySync(LD_Docs.DecodePayload(net.ReadData(len)))
		return
	end
	if op == LD_Docs.OP_LIST then
		local len = net.ReadUInt(32)
		if len < 1 or len > 2 * 1024 * 1024 then return end
		LD_Docs.ApplyList(LD_Docs.DecodePayload(net.ReadData(len)))
		return
	end
end)

hook.Add("InitPostEntity", "LD_Docs.Req", function()
	timer.Simple(1, function()
		LD_Docs.RequestSync()
	end)
end)

