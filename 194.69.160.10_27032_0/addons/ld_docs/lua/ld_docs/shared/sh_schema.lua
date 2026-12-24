-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/shared/sh_schema.lua
-- LD_Docs · schema blocks / documents / news / workflow fields
LD_Docs = LD_Docs or {}

LD_Docs.BLOCK_TYPES = {
	heading = true,
	paragraph = true,
	bullet = true,
	divider = true,
	callout = true,
	image = true,
}

LD_Docs.MAX_IMAGE_URL = 512

LD_Docs.ALIGNS = {
	left = true,
	center = true,
	right = true,
	justify = true,
}

LD_Docs.CALLOUT_TONES = {
	info = true,
	warn = true,
	err = true,
	ok = true,
}

LD_Docs.STATUSES = {
	draft = true,
	pending = true,
	approved = true,
	rejected = true,
}

LD_Docs.MAX_CLEARANCE = 6

local function uid(prefix)
	return (prefix or "id") .. "_" .. string.format("%x", math.floor(SysTime() * 1000) % 0xFFFFFFF)
		.. "_" .. string.format("%x", math.random(0, 0xFFFF))
end

function LD_Docs.NewId(prefix)
	return uid(prefix)
end

--[[
LD_Docs.NormalizeImageUrl — pages Imgur (gallery/album) -> CDN i.imgur.com direct.
Le fetch n'accepte que PNG/JPEG ; une page HTML galerie = "Image indisponible".
@param url string
@return string
]]
function LD_Docs.NormalizeImageUrl(url)
	url = string.Trim(tostring(url or ""))
	if url == "" then return "" end

	local frag = string.match(url, "#([%w]+)")
	local bare = string.match(url, "^([^#?]+)") or url
	bare = string.gsub(bare, "/+$", "")

	local host, path = string.match(bare, "^https?://([^/]+)(/.*)$")
	if not host then return bare end
	host = string.lower(host)
	path = path or "/"

	local function imgurCdn(id)
		if not id or not string.match(id, "^[%w]+$") then return nil end
		if #id < 5 or #id > 10 then return nil end
		return "https://i.imgur.com/" .. id .. ".jpg"
	end

	if host == "i.imgur.com" then
		local id = string.match(path, "^/([%w]+)%.[Jj][Pp][Ee]?[Gg]$")
			or string.match(path, "^/([%w]+)%.[Pp][Nn][Gg]$")
			or string.match(path, "^/([%w]+)%.[Gg][Ii][Ff]$")
			or string.match(path, "^/([%w]+)%.[Ww][Ee][Bb][Pp]$")
			or string.match(path, "^/([%w]+)$")
		return imgurCdn(id) or bare
	end

	if host == "imgur.com" or host == "www.imgur.com" or host == "m.imgur.com" then
		-- Deep-link galerie : …/gallery/slug#ImageId
		if frag then
			local cdn = imgurCdn(frag)
			if cdn then return cdn end
		end
		local id = string.match(path, "^/gallery/.-%-([%w]+)$")
			or string.match(path, "^/a/([%w]+)$")
			or string.match(path, "^/t/[^/]+/([%w]+)$")
			or string.match(path, "^/([%w]+)%.[Jj][Pp][Ee]?[Gg]$")
			or string.match(path, "^/([%w]+)%.[Pp][Nn][Gg]$")
			or string.match(path, "^/([%w]+)$")
		local cdn = imgurCdn(id)
		if cdn then return cdn end
	end

	return bare
end

--[[
LD_Docs.SanitizeImageUrl — http(s) only, longueur bornee ; normalise Imgur.
@param url string?
@return string
]]
function LD_Docs.SanitizeImageUrl(url)
	url = string.Trim(tostring(url or ""))
	if url == "" then return "" end
	local lower = string.lower(url)
	if not string.match(lower, "^https?://") then return "" end
	if string.find(lower, "javascript:", 1, true) then return "" end
	if string.find(lower, "data:", 1, true) then return "" end
	-- Normaliser avant truncate : le #ImageId Imgur est en fin d'URL
	url = LD_Docs.NormalizeImageUrl(url)
	local maxLen = LD_Docs.MAX_IMAGE_URL or 512
	if #url > maxLen then url = string.sub(url, 1, maxLen) end
	return url
end

--[[ NewBlock(btype, opts) -> block
  opts: id, text, level, tone, url, clearance, bold, align
  image: url = lien https, text = legende optionnelle
  bullet: text multi-ligne = une puce par ligne
]]
function LD_Docs.NewBlock(btype, opts)
	opts = opts or {}
	btype = tostring(btype or "paragraph")
	if not LD_Docs.BLOCK_TYPES[btype] then btype = "paragraph" end
	local clr = tonumber(opts.clearance) or 0
	if clr < 0 then clr = 0 end
	if clr > LD_Docs.MAX_CLEARANCE then clr = LD_Docs.MAX_CLEARANCE end
	local align = tostring(opts.align or "left")
	if not LD_Docs.ALIGNS[align] then align = "left" end
	local b = {
		id = opts.id or uid("b"),
		type = btype,
		text = tostring(opts.text or ""),
		level = tonumber(opts.level) or 1,
		tone = opts.tone or "info",
		url = LD_Docs.SanitizeImageUrl(opts.url),
		clearance = clr,
		bold = opts.bold and true or false,
		align = align,
	}
	if b.level < 1 then b.level = 1 end
	if b.level > 2 then b.level = 2 end
	if not LD_Docs.CALLOUT_TONES[b.tone] then b.tone = "info" end
	if btype ~= "image" then
		b.url = ""
	end
	return b
end

--[[ NewDocument(kind, title, opts) -> document ]]
function LD_Docs.NewDocument(kind, title, opts)
	opts = opts or {}
	local clr = tonumber(opts.clearance) or 0
	if clr < 0 then clr = 0 end
	if clr > LD_Docs.MAX_CLEARANCE then clr = LD_Docs.MAX_CLEARANCE end
	return {
		id = opts.id or uid("doc"),
		kind = tostring(kind or "doc"),
		title = tostring(title or "Document"),
		owner = tostring(opts.owner or ""),
		author = tostring(opts.author or ""),
		theme = tostring(opts.theme or ""),
		status = tostring(opts.status or "draft"),
		workflowStep = tostring(opts.workflowStep or ""),
		clearance = clr,
		pinned = opts.pinned and true or false,
		publishedAt = tonumber(opts.publishedAt) or 0,
		updatedAt = os.time(),
		updatedBy = tostring(opts.updatedBy or ""),
		history = istable(opts.history) and opts.history or {},
		blocks = {
			LD_Docs.NewBlock("heading", { text = title or "Document", level = 1 }),
			LD_Docs.NewBlock("paragraph", { text = "" }),
		},
	}
end

function LD_Docs.NewNewsItem(title)
	return {
		id = uid("news"),
		title = tostring(title or "Nouveauté"),
		author = "",
		publishedAt = os.time(),
		pinned = false,
		blocks = {
			LD_Docs.NewBlock("paragraph", { text = "" }),
		},
	}
end

function LD_Docs.SanitizeBlock(b)
	if not istable(b) then return nil end
	-- meta retire : migrer vers paragraphe "cle: valeur"
	if tostring(b.type or "") == "meta" then
		local k, v = tostring(b.key or ""), tostring(b.value or "")
		local text = k ~= "" and (k .. ": " .. v) or v
		return LD_Docs.NewBlock("paragraph", {
			id = b.id,
			text = text,
			clearance = b.clearance,
			bold = b.bold,
			align = b.align,
		})
	end
	return LD_Docs.NewBlock(b.type, b)
end

local function sanitizeHistory(list)
	local out = {}
	if not istable(list) then return out end
	for _, h in ipairs(list) do
		if istable(h) then
			out[#out + 1] = {
				at = tonumber(h.at) or 0,
				by = tostring(h.by or ""),
				action = tostring(h.action or ""),
				note = tostring(h.note or ""),
			}
		end
		if #out >= 32 then break end
	end
	return out
end

--[[ SanitizeDocument(doc) -> document|nil ]]
function LD_Docs.SanitizeDocument(doc)
	if not istable(doc) then return nil end
	local status = tostring(doc.status or "draft")
	if not LD_Docs.STATUSES[status] then status = "draft" end
	local clr = tonumber(doc.clearance) or 0
	if clr < 0 then clr = 0 end
	if clr > LD_Docs.MAX_CLEARANCE then clr = LD_Docs.MAX_CLEARANCE end
	local out = {
		id = tostring(doc.id or uid("doc")),
		kind = tostring(doc.kind or "doc"),
		title = tostring(doc.title or "Document"),
		owner = tostring(doc.owner or ""),
		author = tostring(doc.author or ""),
		theme = tostring(doc.theme or ""),
		status = status,
		workflowStep = tostring(doc.workflowStep or ""),
		clearance = clr,
		pinned = doc.pinned and true or false,
		publishedAt = tonumber(doc.publishedAt) or 0,
		updatedAt = tonumber(doc.updatedAt) or os.time(),
		updatedBy = tostring(doc.updatedBy or ""),
		history = sanitizeHistory(doc.history),
		blocks = {},
	}
	for _, b in ipairs(doc.blocks or {}) do
		local sb = LD_Docs.SanitizeBlock(b)
		if sb then out.blocks[#out.blocks + 1] = sb end
	end
	if #out.blocks < 1 then
		out.blocks[1] = LD_Docs.NewBlock("paragraph", { text = "" })
	end
	return out
end

function LD_Docs.SanitizeNewsItem(it)
	if not istable(it) then return nil end
	local out = {
		id = tostring(it.id or uid("news")),
		title = tostring(it.title or "Nouveauté"),
		author = tostring(it.author or ""),
		publishedAt = tonumber(it.publishedAt) or os.time(),
		pinned = it.pinned and true or false,
		blocks = {},
	}
	for _, b in ipairs(it.blocks or {}) do
		local sb = LD_Docs.SanitizeBlock(b)
		if sb then out.blocks[#out.blocks + 1] = sb end
	end
	if #out.blocks < 1 then
		out.blocks[1] = LD_Docs.NewBlock("paragraph", { text = "" })
	end
	return out
end

function LD_Docs.SanitizeNewsList(list)
	local out = {}
	if not istable(list) then return out end
	for _, it in ipairs(list) do
		local s = LD_Docs.SanitizeNewsItem(it)
		if s then out[#out + 1] = s end
	end
	table.sort(out, function(a, b)
		local ta, tb = tonumber(a.publishedAt) or 0, tonumber(b.publishedAt) or 0
		if ta ~= tb then return ta > tb end
		return tostring(a.id or "") > tostring(b.id or "")
	end)
	return out
end

--[[ Date/heure affichage docs ]]
function LD_Docs.FormatPublishedAt(ts)
	ts = tonumber(ts)
	if not ts then return "" end
	return os.date("%d/%m/%Y %H:%M", ts)
end

function LD_Docs.DefaultRules()
	return LD_Docs.SanitizeDocument({
		id = "rules_site",
		kind = "rules",
		title = "Règles du site",
		status = "approved",
		updatedAt = os.time(),
		updatedBy = "system",
		blocks = {
			{ type = "heading", text = "Règles LockDown", level = 1 },
			{ type = "paragraph", text = "Respectez le staff, le lore SCP et les consignes de secteur." },
			{ type = "heading", text = "Comportement", level = 2 },
			{
				type = "bullet",
				text = "Pas de RDM / Freekill hors contexte.\nPas de meta-gaming abusif.\nRestez dans votre rôle et votre zone.",
			},
			{ type = "callout", text = "Le non-respect peut entraîner un avertissement.", tone = "warn" },
			{ type = "divider" },
			{ type = "paragraph", text = "version: 1.0", align = "right" },
		},
	})
end

function LD_Docs.DefaultNews()
	return LD_Docs.SanitizeNewsList({
		{
			id = "news_welcome",
			title = "Bienvenue sur LockDown",
			author = "system",
			publishedAt = os.time(),
			pinned = true,
			blocks = {
				{ type = "paragraph", text = "Le terminal site est en ligne. Consultez les règles et les nouveautés régulièrement." },
			},
		},
	})
end

function LD_Docs.DefaultTips()
	return LD_Docs.SanitizeNewsList({
		{
			id = "tip_f4",
			title = "Ouvrir le terminal",
			author = "system",
			publishedAt = os.time(),
			pinned = true,
			blocks = {
				{ type = "paragraph", text = "Appuyez sur F4 pour ouvrir ou fermer le terminal site." },
				{ type = "bullet", text = "Esc ferme aussi la fenêtre." },
			},
		},
		{
			id = "tip_rules",
			title = "Lire les règles",
			author = "system",
			publishedAt = os.time(),
			pinned = false,
			blocks = {
				{ type = "paragraph", text = "L'onglet Règles regroupe les consignes du serveur. Relisez-les après une maj." },
			},
		},
	})
end

function LD_Docs.NewQuote(text)
	return {
		id = LD_Docs.NewId("quote"),
		text = tostring(text or ""),
		active = true,
	}
end

function LD_Docs.SanitizeQuote(q)
	if not istable(q) then return nil end
	local text = tostring(q.text or "")
	if text == "" then return nil end
	return {
		id = tostring(q.id or LD_Docs.NewId("quote")),
		text = text,
		active = q.active ~= false,
	}
end

function LD_Docs.SanitizeQuotesList(list)
	local out = {}
	if not istable(list) then return out end
	for _, q in ipairs(list) do
		local s = LD_Docs.SanitizeQuote(q)
		if s then out[#out + 1] = s end
	end
	return out
end

function LD_Docs.DefaultQuotes()
	return LD_Docs.SanitizeQuotesList({
		{ id = "q1", text = "Respectez le lore et votre rôle — le site vous observe.", active = true },
		{ id = "q2", text = "En cas de doute : radio Sécurité, puis votre supérieur.", active = true },
		{ id = "q3", text = "Les brèches se gèrent en équipe. Ne courez pas seul vers l'anomalie.", active = true },
	})
end

--[[ Pick quote of the day among active entries (stable per calendar day) ]]
function LD_Docs.GetQuoteOfDay(list)
	list = list or {}
	local active = {}
	for _, q in ipairs(list) do
		if q.active ~= false and q.text and q.text ~= "" then
			active[#active + 1] = q
		end
	end
	if #active < 1 then return nil end
	local day = tonumber(os.date("%j")) or 1
	local year = tonumber(os.date("%Y")) or 0
	local idx = ((day + year * 10) % #active) + 1
	return active[idx]
end

function LD_Docs.IsEditor(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	if not IsValid(ply) then return false end
	if ply.HasPermission and ply:HasPermission("LD_Docs_Edit") then return true end
	if CAMI and CAMI.PlayerHasAccess then
		local ok = CAMI.PlayerHasAccess(ply, "LD_Docs_Edit", nil, nil, { Fallback = "superadmin" })
		if ok then return true end
	end
	if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
	local ug = string.lower(ply:GetUserGroup() or "")
	return ug == "superadmin"
end

--[[ NewsItem <-> Document helpers for unified store ]]
function LD_Docs.NewsToDocument(item, kind)
	item = LD_Docs.SanitizeNewsItem(item)
	if not item then return nil end
	return LD_Docs.SanitizeDocument({
		id = item.id,
		kind = kind or "news",
		title = item.title,
		author = item.author,
		owner = "",
		status = "approved",
		publishedAt = item.publishedAt,
		pinned = item.pinned,
		updatedAt = item.publishedAt,
		updatedBy = item.author,
		blocks = item.blocks,
	})
end

function LD_Docs.DocumentToNews(doc)
	doc = LD_Docs.SanitizeDocument(doc)
	if not doc then return nil end
	return LD_Docs.SanitizeNewsItem({
		id = doc.id,
		title = doc.title,
		author = doc.author ~= "" and doc.author or doc.updatedBy,
		publishedAt = (doc.publishedAt and doc.publishedAt > 0) and doc.publishedAt or doc.updatedAt,
		pinned = doc.pinned,
		blocks = doc.blocks,
	})
end

