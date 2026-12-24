-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_scp_fiche.lua
-- LD Intranet · fiches SCP wiki-first (client) — lecteur DHTML in-game
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local LDNet = _G.LDNet
local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.ScpFicheCache = LD_Intranet.ScpFicheCache or {
	catalog = {}, canManage = false, canEditMeta = false, clearance = 0,
}
local pendingHost
local viewerOpen = false

net.Receive(LD_Intranet.NET_SCP_FICHE, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len)
	LD_Intranet.ScpFicheCache = {
		catalog = tbl.catalog or {},
		canManage = tbl.canManage == true,
		canEditMeta = tbl.canEditMeta == true,
		clearance = tonumber(tbl.clearance) or 0,
	}
	if viewerOpen then return end
	if IsValid(pendingHost) and pendingHost._rebuildScpFiche
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "scp_fiche") then
		pendingHost._rebuildScpFiche()
	end
end)

function LD_Intranet.RequestScpFiche()
	if not LD_Intranet.IsModuleEnabled("scp_fiche") then return end
	net.Start(LD_Intranet.NET_SCP_FICHE)
	net.WriteString("get")
	net.SendToServer()
end

--[[
Construit un document autonome à partir du contenu d'une page Wikidot.
@param body string HTML téléchargé
@param url string URL d'origine (base des liens et des images)
@return string|nil
]]
local function buildWikiDocument(body, url)
	-- Les scripts et les feuilles de style du site nécessitent son contexte web.
	body = body:gsub("<!%-%-.-%-%->", "")
		:gsub("<script%f[%s>].-</script%s*>", "")
		:gsub("<style%f[%s>].-</style%s*>", "")
		:gsub("<link%f[%s>][^>]*>", "")
		:gsub("<iframe%f[%s>].-</iframe%s*>", "")

	local lower = body:lower()
	local _, start = lower:find("<div%f[%s>][^>]-[%s]id%s*=%s*['\"]page%-content['\"][^>]*>")
	if not start then return nil end

	-- Le contenu de la fiche peut contenir plusieurs div imbriquées.
	local depth, pos = 1, start + 1
	local last
	while depth > 0 do
		local first, nextPos, closing = lower:find("<(/?)div%f[%s>][^>]*>", pos)
		if not first then return nil end
		depth = depth + (closing == "/" and -1 or 1)
		last = first
		pos = nextPos + 1
	end
	if not last then return nil end
	local content = body:sub(start + 1, last - 1)
	if not content:match("%S") then return nil end

	local escapedUrl = url:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	return [[<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
	<meta http-equiv="Content-Security-Policy" content="script-src 'none'; object-src 'none'; frame-src 'none'; style-src 'unsafe-inline'">
	<base href="]] .. escapedUrl .. [[">
	<style>
		body { background: #f5f4f1; color: #24292c; padding: 20px; margin: 0;
			font: 16px/1.6 Arial, sans-serif; overflow-wrap: break-word; }
		img { max-width: 100%; height: auto; }
		a { color: #17666b; }
		table { max-width: 100%; border-collapse: collapse; }
		td, th { padding: 6px; border: 1px solid #b5babc; }
		blockquote { padding: 8px 16px; margin: 12px 0; border-left: 3px solid #17666b; }
		.scp-image-block { max-width: 100%; }
		.collapsible-block-unfolded, .collapsible-block-content { display: block !important; }
		.collapsible-block-folded, .collapsible-block-unfolded-link { display: none !important; }
	</style></head><body>]] .. content .. "</body></html>"
end

--[[
Ouvre la fiche wiki dans un panneau DHTML embarque.
@param host Panel
@param entry table
@param url string
@param onBack function
]]
local function openWikiViewer(host, entry, url, onBack)
	if not IsValid(host) then return end
	host:Clear()
	viewerOpen = true

	local wrap = vgui.Create("DPanel", host)
	wrap:Dock(FILL)
	wrap.Paint = function() end

	local head = vgui.Create("DPanel", wrap)
	head:Dock(TOP)
	head:SetTall(S(44))
	head:DockMargin(0, 0, 0, Pad("tight"))
	head.Paint = function(_, w, h)
		draw.SimpleText(entry.label or entry.code or "Fiche SCP", "LDN.Subhead", S(8), S(4), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Document confidentiel · lecteur A.R.O.S.", "LDN.Caption", S(8), S(26), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local tools = LDNet.Row(wrap, 36)
	tools:Dock(TOP)
	tools:DockMargin(0, 0, 0, Pad("tight"))
	local back = LDNet.Button(tools, "Retour", "secondary", function()
		viewerOpen = false
		if onBack then onBack() end
	end)
	back:Dock(LEFT)
	back:SetWide(S(100))

	local browser = LDNet.Button(tools, "Navigateur", "secondary", function()
		gui.OpenURL(url)
	end)
	browser:Dock(RIGHT)
	browser:SetWide(S(116))

	local loadDocument
	local retry = LDNet.Button(tools, "Réessayer", "secondary", function()
		loadDocument()
	end)
	retry:Dock(RIGHT)
	retry:SetWide(S(106))
	retry:DockMargin(0, 0, Pad("tight"), 0)

	local status = vgui.Create("DLabel", tools)
	status:Dock(FILL)
	status:DockMargin(Pad("gap"), 0, 0, 0)
	status:SetFont("LDN.Caption")
	status:SetTextColor(C.muted)
	status:SetText("Chargement…")

	local frame = LDNet.Card(wrap)
	frame:Dock(FILL)

	-- Steam HTTP récupère le document sans dépendre du moteur web intégré.
	loadDocument = function()
		if not IsValid(frame) then return end
		frame:Clear()
		local loading = LDNet.EmptyState(frame, "Chargement de la fiche…")
		retry:SetEnabled(false)
		status:SetText("Chargement…")

		local pending = true
		local direct = false
		local httpError
		local function createReader()
			frame:Clear()
			local html = vgui.Create("DHTML", frame)
			html:Dock(FILL)
			html:DockMargin(S(4), S(4), S(4), S(4))
			html:SetMouseInputEnabled(true)
			html:SetKeyboardInputEnabled(true)
			html:SetAllowLua(false)
			return html
		end

		local function finish(message)
			if not IsValid(frame) or not pending then return end
			pending = false
			status:SetText(message)
			retry:SetEnabled(true)
		end

		local function showError(message)
			finish(message)
			frame:Clear()
			LDNet.EmptyState(frame, "Impossible de charger la fiche",
				"Réessayez ou ouvrez le document dans le navigateur.")
		end

		-- Les pages hors Wikidot ou indisponibles par HTTP restent accessibles en navigation directe.
		local function loadDirect()
			if not IsValid(frame) or not pending or direct then return end
			direct = true
			local reader = createReader()
			status:SetText("Connexion directe…")
			reader.OnDocumentReady = function(_, loadedUrl)
				if isstring(loadedUrl) and loadedUrl:match("^https?://") then
					finish("Document chargé")
				end
			end
			reader.OnFinishLoadingDocument = reader.OnDocumentReady
			timer.Simple(0, function()
				if IsValid(reader) then reader:OpenURL(url) end
			end)
			timer.Simple(12, function()
				if IsValid(reader) and pending then
					showError(httpError or "Chargement impossible")
				end
			end)
		end

		if not url:match("^https?://") then
			browser:SetEnabled(false)
			showError("Adresse wiki invalide")
			return
		end

		local queued = HTTP({
			url = url,
			method = "GET",
			timeout = 12,
			headers = { ["Accept-Language"] = "fr" },
			success = function(code, body)
				if not IsValid(loading) or not pending or direct then return end
				if code < 200 or code >= 300 then
					httpError = "Réponse HTTP : " .. tostring(code)
					loadDirect()
					return
				end
				local document = body and buildWikiDocument(body, url)
				if not document then
					httpError = "Contenu de la fiche introuvable"
					loadDirect()
					return
				end
				local reader = createReader()
				-- Permet de lire le texte pendant le chargement des images distantes.
				reader.Paint = function() end
				timer.Simple(0, function()
					if not IsValid(reader) then return end
					reader.OnDocumentReady = function()
						finish("Document chargé")
					end
					reader:SetHTML(document)
				end)
				timer.Simple(8, function()
					if not IsValid(reader) or not pending then return end
					httpError = "Affichage de la fiche impossible"
					loadDirect()
				end)
			end,
			failed = function()
				if not IsValid(loading) then return end
				httpError = "Connexion HTTP impossible"
				loadDirect()
			end,
		})
		if not queued then
			httpError = "Requête HTTP indisponible"
			loadDirect()
		end
		timer.Simple(12, function()
			if not IsValid(loading) then return end
			httpError = "Délai HTTP dépassé"
			loadDirect()
		end)
	end

	loadDocument()

	wrap.OnRemove = function()
		viewerOpen = false
	end
end

function LD_Intranet.BuildScpFicheTab(host)
	if not LD_Intranet.IsModuleEnabled("scp_fiche") then return end
	pendingHost = host
	viewerOpen = false
	LD_Intranet.RequestScpFiche()

	local function rebuild()
		if not IsValid(host) then return end
		viewerOpen = false
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Fiches SCP",
			subtitle = "Catalogue · lecteur intégré (accréditation "
				.. tostring((LD_Intranet.ScpFicheCache or {}).clearance or 0) .. ")",
		})
		local cache = LD_Intranet.ScpFicheCache or {}
		local draftAcc = 3

		if cache.canManage then
			LDNet.Section(page, cache.canEditMeta and "AJOUTER OU MODIFIER" or "AJOUTER UNE FICHE")
			local row = LDNet.Row(page, 40)
			local codeIn = LDNet.Input(row, "Code (914)")
			codeIn:Dock(LEFT)
			codeIn:SetWide(S(90))
			codeIn:DockMargin(0, 0, Pad("tight"), 0)
			local labelIn = LDNet.Input(row, "Label")
			labelIn:Dock(FILL)
			labelIn:DockMargin(0, 0, Pad("tight"), 0)

			local accLabel
			if cache.canEditMeta then
				accLabel = vgui.Create("DLabel", row)
				accLabel:Dock(RIGHT)
				accLabel:SetWide(S(56))
				accLabel:SetContentAlignment(5)
				accLabel:SetFont("LDN.Caption")
				accLabel:SetTextColor(C.text)
				accLabel:SetText("Acc " .. tostring(draftAcc))
				local plus = LDNet.Button(row, "+", "ghost", function()
					draftAcc = math.min(5, draftAcc + 1)
					if IsValid(accLabel) then accLabel:SetText("Acc " .. tostring(draftAcc)) end
				end)
				plus:Dock(RIGHT)
				plus:SetWide(S(32))
				plus:DockMargin(2, 0, 0, 0)
				local minus = LDNet.Button(row, "-", "ghost", function()
					draftAcc = math.max(0, draftAcc - 1)
					if IsValid(accLabel) then accLabel:SetText("Acc " .. tostring(draftAcc)) end
				end)
				minus:Dock(RIGHT)
				minus:SetWide(S(32))
				-- order: FILL label, then Acc, -, + docked RIGHT in reverse
			end

			local save = LDNet.Button(row, "Sauver", "primary", function()
				local code = string.Trim(codeIn.Entry:GetText() or "")
				if code == "" then return end
				net.Start(LD_Intranet.NET_SCP_FICHE)
				net.WriteString("upsert")
				net.WriteString(code)
				net.WriteString(string.Trim(labelIn.Entry:GetText() or ""))
				net.WriteUInt(cache.canEditMeta and draftAcc or 3, 4)
				net.WriteString("")
				net.WriteString("")
				net.SendToServer()
				LDNet.Toast("Catalogue mis à jour", "ok")
			end)
			save:Dock(RIGHT)
			save:SetWide(S(84))
			save:DockMargin(Pad("tight"), 0, 0, 0)
		end

		LDNet.Section(page, "CATALOGUE")
		for _, e in ipairs(cache.catalog or {}) do
			local sub = "Accréditation " .. tostring(e.minClearance or 0)
			if e.objectClass and e.objectClass ~= "" then sub = e.objectClass .. " · " .. sub end
			local row = LDNet.ListRow(page, e.label or e.code or "?", sub, function()
				if not e.canOpen then
					LDNet.Toast("Accréditation insuffisante", "err")
					return
				end
				local url = e.wikiUrl or ""
				if url == "" then
					url = LD_Intranet.ResolveScpWikiUrl(e.code, "")
				end
				openWikiViewer(host, e, url, rebuild)
			end)
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, Pad("tight"))
			row:SetTall(S(48))

			if cache.canEditMeta then
				local actions = LDNet.Row(page, 32)
				actions:Dock(TOP)
				actions:DockMargin(0, 0, 0, Pad("tight"))

				local cur = tonumber(e.minClearance) or 0
				local accTxt = vgui.Create("DLabel", actions)
				accTxt:Dock(LEFT)
				accTxt:SetWide(S(70))
				accTxt:SetContentAlignment(4)
				accTxt:SetFont("LDN.Caption")
				accTxt:SetTextColor(C.muted)
				accTxt:SetText("Acc " .. tostring(cur))

				local function sendAcc(n)
					n = math.Clamp(n, 0, 5)
					net.Start(LD_Intranet.NET_SCP_FICHE)
					net.WriteString("set_clearance")
					net.WriteUInt(e.id or 0, 16)
					net.WriteUInt(n, 4)
					net.SendToServer()
					LDNet.Toast("Accréditation mise à jour", "ok")
				end

				local minus = LDNet.Button(actions, "Acc -", "ghost", function()
					sendAcc(cur - 1)
				end)
				minus:Dock(LEFT)
				minus:SetWide(S(64))
				minus:DockMargin(Pad("tight"), 0, 0, 0)

				local plus = LDNet.Button(actions, "Acc +", "ghost", function()
					sendAcc(cur + 1)
				end)
				plus:Dock(LEFT)
				plus:SetWide(S(64))
				plus:DockMargin(2, 0, 0, 0)

				local del = LDNet.Button(actions, "Supprimer", "secondary", function()
					local root = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host
					if LDNet.Confirm then
						LDNet.Confirm(root, "Supprimer cette fiche ?", tostring(e.label or e.code or ""), function()
							net.Start(LD_Intranet.NET_SCP_FICHE)
							net.WriteString("delete")
							net.WriteUInt(e.id or 0, 16)
							net.SendToServer()
							LDNet.Toast("Fiche supprimée", "ok")
						end)
					else
						net.Start(LD_Intranet.NET_SCP_FICHE)
						net.WriteString("delete")
						net.WriteUInt(e.id or 0, 16)
						net.SendToServer()
						LDNet.Toast("Fiche supprimée", "ok")
					end
				end)
				del:Dock(RIGHT)
				del:SetWide(S(110))
			end
		end
	end

	host._rebuildScpFiche = rebuild
	rebuild()
end

