-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/shared/sh_net.lua
-- LD_Docs · network contract
LD_Docs = LD_Docs or {}

LD_Docs.NET = "ld_docs_v1"

-- ops (4-bit: 0-15)
LD_Docs.OP_SYNC        = 0 -- s→c hub payload (rules/news/tips/quotes)
LD_Docs.OP_REQ         = 1 -- c→s request hub sync
LD_Docs.OP_SAVE_RULES  = 2 -- c→s save rules doc
LD_Docs.OP_NEWS_UPSERT = 3 -- c→s create/update news
LD_Docs.OP_NEWS_DELETE = 4 -- c→s delete news id
LD_Docs.OP_TIPS_UPSERT = 5 -- c→s create/update tip
LD_Docs.OP_TIPS_DELETE = 6 -- c→s delete tip id
LD_Docs.OP_QUOTES_SAVE = 7 -- c→s replace quotes list
LD_Docs.OP_UPSERT      = 8 -- c→s generic document upsert
LD_Docs.OP_DELETE      = 9 -- c→s generic delete (kind + id)
LD_Docs.OP_LIST_REQ    = 10 -- c→s request kind list
LD_Docs.OP_LIST        = 11 -- s→c kind list payload
LD_Docs.OP_SUBMIT      = 12 -- c→s submit for review
LD_Docs.OP_APPROVE     = 13 -- c→s approve current step
LD_Docs.OP_REJECT      = 14 -- c→s reject

function LD_Docs.EncodePayload(tbl)
	local json = util.TableToJSON(tbl or {}) or "{}"
	local comp = util.Compress(json)
	if not comp then return nil, 0 end
	return comp, #comp
end

function LD_Docs.DecodePayload(data)
	if not data or data == "" then return nil end
	local raw = util.Decompress(data)
	if not raw or raw == "" then return nil end
	return util.JSONToTable(raw)
end

