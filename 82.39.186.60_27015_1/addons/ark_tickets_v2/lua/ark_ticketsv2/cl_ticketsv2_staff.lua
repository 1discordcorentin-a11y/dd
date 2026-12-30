-- oink.industries
-- lua source: addons/ark_tickets_v2/lua/ark_ticketsv2/cl_ticketsv2_staff.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Tickets V2 — panel STAFF (C-menu, comme le WOS). UI via ARK_TICKETS2.UI.

if not CLIENT then return end

ARK_TICKETS2 = ARK_TICKETS2 or {}
local C  = ARK_TICKETS2.Config
local UI = ARK_TICKETS2.UI
-- Mise a l'echelle de l'ecran, definie dans cl_ticketsv2_ui.lua : toute la
-- geometrie de ce fichier passe par elle, sinon les polices agrandies
-- deborderaient de boites restees en pixels fixes.
local S  = UI.S

local function IsStaff()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    if ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted then return ARK_STAFF.IsStaffOrWhitelisted(lp) end
    if ARK_TICKET and ARK_TICKET.IsStaff then return ARK_TICKET.IsStaff(lp) end
    return lp:IsAdmin() or lp:IsSuperAdmin()
end

-- Couleurs creees une fois (zero allocation par image dans un Paint).
local _statusCol, _prioCol = {}, {}
local function statusColor(status)
    local col = _statusCol[status]
    if col then return col end
    local c = C.StatusColor[status] or { 140, 140, 150 }
    col = Color(c[1], c[2], c[3])
    _statusCol[status] = col
    return col
end
local function PrioCouleur(prio)
    local col = _prioCol[prio]
    if col then return col end
    local c = C.PriorityColor[prio] or { 200, 200, 200 }
    col = Color(c[1], c[2], c[3])
    _prioCol[prio] = col
    return col
end

-- Decisions du bot, en clair dans le journal du ticket.
local DECISIONS = {
    resolve        = { "Résolu par le bot", UI.Col.good },
    ask            = { "Question au joueur", UI.Col.accent },
    escalate       = { "Passé au staff", UI.Col.warn },
    close          = { "Fermé par le bot", UI.Col.muted },
    resolve_failed = { "Action refusée", UI.Col.bad },
}

local function myID()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:SteamID() or ""
end
local function myName()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:Nick() or "moi"  -- nom Steam (coherent avec l'analytics)
end
local function isMine(t) return t.assigned_staff and t.assigned_staff ~= "" and t.assigned_staff == myID() end
local function isUnclaimed(t) return not t.assigned_staff or t.assigned_staff == "" end

local staffTickets = {}
local closedTickets = {}
local selectedId
local filter    = "todo"     -- todo | mine | all | closed
local rightMode = "detail"   -- detail | analytics | search
local listScrollRef, detailRef
local renderList, renderDetail, renderSearch
local lastListSig            -- signature de la liste active (anti-rebuild inutile)

-- ── Recensement / notes ──────────────────────────────────────────────────────
local searchResults   = {}   -- resultats du dernier recensement
local searchQuery     = ""   -- derniere requete (restauree au retour)
local cameFromSearch  = false -- detail ouvert depuis la recherche -> bouton retour
local notesCache      = {}   -- ticket_id -> liste de notes staff
local notesContainerRef      -- panel des notes du ticket detaille (maj async)

-- Maj locale optimiste (feedback instantane avant le refresh serveur).
local function localSet(id, fields)
    for _, t in ipairs(staffTickets) do
        if t.ticket_id == id then for k, v in pairs(fields) do t[k] = v end return end
    end
end
local function localRemove(id)
    for i, t in ipairs(staffTickets) do
        if t.ticket_id == id then table.remove(staffTickets, i) return end
    end
end

local function sendAction(id, action, data)
    net.Start("ARK_T2_StaffAction")
        net.WriteUInt(id, 32) net.WriteString(action) net.WriteString(data or "")
    net.SendToServer()
end

-- ── Detail d'un ticket ───────────────────────────────────────────────────────
renderDetail = function(right, t)
    if not IsValid(right) then return end
    right:Clear()
    if not t then
        local l = right:Add("DLabel") l:Dock(FILL) l:SetContentAlignment(5)
        l:SetText("Selectionne un ticket a gauche.") l:SetTextColor(UI.Col.muted) l:SetFont("ARK_T2S_H")
        return
    end
    local cat = C.GetCategory(t.category) or { label = t.category }

    -- Bouton retour si le detail a ete ouvert depuis le recensement.
    if cameFromSearch then
        local back = UI.Button(right, "\226\151\128 Retour au recensement", "ghost", function()
            rightMode = "search"
            renderSearch(detailRef)
        end, true)
        back:Dock(TOP) back:SetTall(S(34)) back:DockMargin(S(0), S(0), S(0), S(8))
    end

    -- textes de l'en-tete figes a l'ouverture (rien n'est recalcule par image)
    local titre = "#" .. t.ticket_id .. "  " .. cat.label
    local sub = "Demandeur : " .. tostring(t.author_name) .. "   ·   " .. os.date("%d/%m %H:%M", t.created_at or 0)
    if t.assigned_staff_name and t.assigned_staff_name ~= "" then
        sub = sub .. "   ·   pris par " .. t.assigned_staff_name
    end
    local prio = tostring(t.priority or "")
    local prioTxt, prioCol
    if C.PriorityValid and C.PriorityValid[prio] then
        prioTxt = "Priorité : " .. string.upper(C.PriorityLabel[prio] or prio)
        prioCol = PrioCouleur(prio)
    end
    local head = right:Add("DPanel")
    head:Dock(TOP) head:SetTall(S(70))
    head.Paint = function(_, w, h)
        draw.SimpleText(titre, "ARK_T2S_H", 0, S(4), UI.Col.ink)
        draw.SimpleText(sub, "ARK_T2S_Small", 0, S(40), UI.Col.muted)
        UI.StatusPill(t.status, w, S(4), true, true)
        -- Priorite (barème IA) sous la pastille de statut.
        if prioTxt then draw.SimpleText(prioTxt, "ARK_T2S_Small", w, S(40), prioCol, TEXT_ALIGN_RIGHT) end
        surface.SetDrawColor(UI.Col.stroke) surface.DrawRect(0, h - 1, w, 1)
    end

    -- Barre d'action (bas).
    local bar = right:Add("DPanel")
    bar:Dock(BOTTOM) bar:SetTall(S(46)) bar:DockMargin(S(0), S(10), S(0), S(0))
    bar.Paint = function() end
    local respBox = right:Add("DTextEntry")
    respBox:Dock(BOTTOM) respBox:SetTall(S(84)) respBox:DockMargin(S(0), S(10), S(0), S(0))
    respBox:SetMultiline(true) respBox:SetFont("ARK_T2S_Txt") respBox:SetTextColor(UI.Col.ink)
    respBox:SetCursorColor(UI.Col.accent)
    respBox:SetPlaceholderText("Message au joueur / texte de resolution...")
    respBox._f = 0
    respBox.Paint = function(s, w, h)
        s._f = UI.Anim(s._f, s:HasFocus() and 1 or 0, 12)
        draw.RoundedBox(8, 0, 0, w, h, UI.Lerp(s._f, UI.Col.field, UI.Col.fieldH))
        s:DrawTextEntryText(UI.Col.ink, UI.Col.accent, UI.Col.ink)
        local uw = w * s._f
        surface.SetDrawColor(UI.Col.accent) surface.DrawRect((w - uw) / 2, h - 2, uw, 2)
    end

    -- Ferme/resout -> retire le ticket LOCALEMENT tout de suite.
    local function closeLocal()
        localRemove(t.ticket_id)
        selectedId = nil
        renderList()
        renderDetail(detailRef, nil)
    end

    local defs = {
        { "Claim", "ghost", function()
            sendAction(t.ticket_id, "claim")
            localSet(t.ticket_id, { assigned_staff = myID(), assigned_staff_name = myName() })
            t.assigned_staff = myID() t.assigned_staff_name = myName()
            renderList() renderDetail(detailRef, t)
        end },
        { "Zone staff", "ghost", function() sendAction(t.ticket_id, "bring") end },
        { "Repondre", "warn", function() sendAction(t.ticket_id, "respond", respBox:GetValue()) end },
        { "Resoudre", "success", function() sendAction(t.ticket_id, "resolve", respBox:GetValue()) closeLocal() end },
        { "Fermer", "danger", function() sendAction(t.ticket_id, "close", respBox:GetValue()) closeLocal() end },
    }
    local btns = {}
    for _, d in ipairs(defs) do btns[#btns + 1] = UI.Button(bar, d[1], d[2], d[3], true) end
    bar.PerformLayout = function(_, w, h)
        local n = #btns
        local gap = S(8)
        local bw = (w - (n - 1) * gap) / n
        for i, b in ipairs(btns) do b:SetPos((i - 1) * (bw + gap), 0) b:SetSize(bw, h) end
    end

    -- Contenu scrollable (milieu).
    local scroll = right:Add("DScrollPanel") scroll:Dock(FILL) scroll:DockMargin(S(0), S(8), S(0), S(6))
    UI.SkinScroll(scroll)
    local function section(title)
        local l = scroll:Add("DLabel") l:Dock(TOP) l:DockMargin(S(0), S(14), S(0), S(6))
        l:SetText(string.upper(title)) l:SetFont("ARK_T2S_TxtB") l:SetTextColor(UI.Col.accent)
        l:SizeToContentsY()
    end
    local function line(text, col, retrait)
        local l = scroll:Add("DLabel") l:Dock(TOP) l:DockMargin(retrait and S(18) or S(0), S(0), S(8), S(4))
        l:SetText(text) l:SetFont("ARK_T2S_Small") l:SetTextColor(col or UI.Col.ink2)
        l:SetWrap(true) l:SetAutoStretchVertical(true)
    end

    section("Formulaire")
    for _, f in ipairs(cat.form or {}) do
        local v = istable(t.form_data) and t.form_data[f.key]
        if v and v ~= "" then line(f.label .. " : " .. tostring(v), UI.Col.ink) end
    end
    if t.body and t.body ~= "" then line("Message : " .. t.body, UI.Col.ink) end

    -- Journal du bot en clair : la decision en toutes lettres, puis la question,
    -- la raison et le resultat en retrait (avant : « [ask] conf=0.9 » en 13 px).
    section("Journal du bot")
    if istable(t.ai_log) and #t.ai_log > 0 then
        for _, e in ipairs(t.ai_log) do
            local d = DECISIONS[e.decision] or { tostring(e.decision), UI.Col.ink2 }
            local conf = tonumber(e.confidence)
            local entete = os.date("%H:%M", tonumber(e.ts) or 0) .. "   " .. d[1]
                .. (conf and string.format("   ·   confiance %d %%", math.floor(conf * 100 + 0.5)) or "")
                .. (e.action and ("   ·   " .. e.action) or "")
            line(entete, d[2])
            if e.question then line("Question : " .. e.question, UI.Col.ink2, true) end
            if e.reason then line("Raison : " .. e.reason, UI.Col.muted, true) end
            if e.result then line("Résultat : " .. e.result, UI.Col.muted, true) end
        end
    else
        line("Aucune analyse du bot.", UI.Col.muted)
    end
    if t.resolution and t.resolution ~= "" then
        section("Résolution") line(t.resolution, UI.Col.good)
    end

    -- ── Notes equipe (staff, invisibles au joueur) ──────────────────────────
    section("Notes de l'équipe (staff)")
    local notesBox = scroll:Add("DPanel")
    notesBox:Dock(TOP) notesBox:DockMargin(S(0), S(2), S(0), S(4))
    notesBox.Paint = function() end
    notesBox.Populate = function(_, listP)
        if not IsValid(notesBox) then return end
        notesBox:Clear()
        listP = listP or {}
        if #listP == 0 then
            local l = notesBox:Add("DLabel") l:Dock(TOP) l:SetTall(S(26))
            l:SetText("Aucune note pour l'instant.") l:SetFont("ARK_T2S_Small") l:SetTextColor(UI.Col.muted)
        else
            for _, nt in ipairs(listP) do
                local rk = string.lower(tostring(nt.staff_rank or ""))
                local isGerant = (rk == "superadmin" or rk == "fondateur")
                local hdr = notesBox:Add("DLabel") hdr:Dock(TOP) hdr:DockMargin(S(0), S(8), S(0), S(2))
                hdr:SetFont("ARK_T2S_Mini") hdr:SetTextColor(isGerant and UI.Col.accent or UI.Col.good)
                hdr:SetTall(S(22))
                hdr:SetText(os.date("%d/%m %H:%M", nt.created_at or 0) .. "  \194\183  "
                    .. tostring(nt.staff_name) .. (isGerant and "  [Gerant]" or ""))
                local bl = notesBox:Add("DLabel") bl:Dock(TOP) bl:DockMargin(S(0), S(0), S(8), S(4))
                bl:SetFont("ARK_T2S_Small") bl:SetTextColor(UI.Col.ink2)
                bl:SetText(tostring(nt.body or "")) bl:SetWrap(true) bl:SetAutoStretchVertical(true)
            end
        end
        notesBox:InvalidateLayout(true)
        notesBox:SizeToChildren(false, true)
        notesBox:InvalidateParent(true)
        -- Re-mesure differee : les labels wrappes calculent leur hauteur au
        -- prochain layout ; on reajuste la hauteur du conteneur une frame apres.
        timer.Simple(0, function()
            if IsValid(notesBox) then
                notesBox:SizeToChildren(false, true)
                notesBox:InvalidateParent(true)
            end
        end)
    end
    notesContainerRef = notesBox
    notesBox:Populate(notesCache[t.ticket_id])
    net.Start("ARK_T2_Notes_Req") net.WriteUInt(t.ticket_id, 32) net.SendToServer()

    -- Champ d'ajout de note (Entree ou bouton).
    local addRow = scroll:Add("DPanel")
    addRow:Dock(TOP) addRow:SetTall(S(42)) addRow:DockMargin(S(0), S(6), S(8), S(12))
    addRow.Paint = function() end
    local noteEntry
    local function submitNote()
        if not IsValid(noteEntry) then return end
        local v = string.Trim(noteEntry:GetValue() or "")
        if v == "" then return end
        net.Start("ARK_T2_AddNote") net.WriteUInt(t.ticket_id, 32)
            net.WriteString(string.sub(v, 1, 500)) net.SendToServer()
        noteEntry:SetText("")
    end
    local addBtn = UI.Button(addRow, "Noter", "primary", function() submitNote() end, true)
    addBtn:Dock(RIGHT) addBtn:SetWide(S(120)) addBtn:DockMargin(S(8), S(0), S(0), S(0))
    noteEntry = addRow:Add("DTextEntry")
    noteEntry:Dock(FILL)
    noteEntry:SetFont("ARK_T2S_Small") noteEntry:SetTextColor(UI.Col.ink)
    noteEntry:SetCursorColor(UI.Col.accent)
    noteEntry:SetPlaceholderText("Ajouter une note interne (visible staff)...")
    noteEntry:SetTextInset(S(10), 0)
    noteEntry.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, UI.Col.field)
        s:DrawTextEntryText(UI.Col.ink, UI.Col.accent, UI.Col.ink)
    end
    noteEntry.OnEnter = function() submitNote() end
end

-- ── Liste (gauche) : filtree + groupee par categorie ─────────────────────────
local function addCard(t)
    local b = listScrollRef:Add("DButton")
    b:Dock(TOP) b:DockMargin(S(0), S(0), S(0), S(8)) b:SetTall(S(76)) b:SetText("")
    b._h = 0
    -- textes figes a la creation de la carte (la liste est reconstruite a chaque changement)
    local prio = tostring(t.priority or "")
    local prioValid = C.PriorityValid and C.PriorityValid[prio]
    local prioTxt = prioValid and prio ~= "low" and string.upper(C.PriorityLabel[prio] or prio) or nil
    local titre = "#" .. t.ticket_id .. "  " .. tostring(t.author_name)
    -- 2e ligne : la pastille de statut, puis qui l'a traite (tickets clos)
    local ligne
    if t.status == "closed" or t.status == "resolved" then
        local who = (t.resolved_by == "ai") and "le bot"
            or (t.assigned_staff_name and t.assigned_staff_name ~= "" and t.assigned_staff_name or "staff")
        local res = (t.resolution and t.resolution ~= "") and (" — " .. t.resolution) or ""
        ligne = string.sub("par " .. who .. res, 1, 34)
    end
    b.Paint = function(s, w, h)
        local sel = (t.ticket_id == selectedId)
        s._h = UI.Anim(s._h, (s:IsHovered() or sel) and 1 or 0, 12)
        draw.RoundedBox(10, 0, 0, w, h, UI.Lerp(s._h, UI.Col.card, UI.Col.cardH))
        -- Barre d'accent : priorite urgente prime (rouge), sinon en-charge/statut.
        local barCol = (prioValid and prio == "urgent") and PrioCouleur("urgent")
            or (isMine(t) and UI.Col.accent or statusColor(t.status))
        draw.RoundedBoxEx(10, 0, 0, sel and S(5) or S(4), h, barCol, true, false, true, false)
        draw.SimpleText(titre, "ARK_T2S_TxtB", S(16), S(10), UI.Col.ink)
        local y2 = S(42)
        local pw = UI.StatusPill(t.status, S(16), y2, false, true)
        if ligne then
            draw.SimpleText(ligne, "ARK_T2S_Small", S(16) + pw + S(10), y2 + S(13), UI.Col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        -- Badge priorite (bas-droite) — masque 'low' pour reduire le bruit.
        if prioTxt then
            draw.SimpleText(prioTxt, "ARK_T2S_Mini", w - S(14), y2 + S(13), PrioCouleur(prio), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        elseif isMine(t) then
            draw.SimpleText("en charge", "ARK_T2S_Mini", w - S(14), y2 + S(13), UI.Col.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function()
        selectedId = t.ticket_id
        rightMode = "detail"
        cameFromSearch = false
        net.Start("ARK_T2_GetTicket") net.WriteUInt(t.ticket_id, 32) net.SendToServer()
    end
end

local function addSection(catDef, n)
    local cc = catDef.color or { 150, 150, 150 }
    local col = Color(cc[1], cc[2], cc[3])
    local label, nb = string.upper(catDef.label), tostring(n)
    local hdr = listScrollRef:Add("DPanel")
    hdr:Dock(TOP) hdr:DockMargin(S(0), S(10), S(0), S(6)) hdr:SetTall(S(28))
    hdr.Paint = function(_, w, h)
        draw.SimpleText(label, "ARK_T2S_Mini", S(2), h / 2 - 1, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(nb, "ARK_T2S_Mini", w - S(4), h / 2 - 1, UI.Col.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(UI.Col.stroke) surface.DrawRect(0, h - 1, w, 1)
    end
end

renderList = function()
    if not IsValid(listScrollRef) then return end
    listScrollRef:Clear()

    local source = (filter == "closed") and closedTickets or staffTickets
    local vis = {}
    for _, t in ipairs(source) do
        local ok = (filter == "all") or (filter == "closed")
            or (filter == "todo" and isUnclaimed(t))
            or (filter == "mine" and isMine(t))
        if ok then vis[#vis + 1] = t end
    end

    if #vis == 0 then
        local l = listScrollRef:Add("DLabel") l:Dock(TOP) l:SetTall(S(60)) l:SetContentAlignment(5)
        l:SetText("Aucun ticket ici.") l:SetTextColor(UI.Col.muted) l:SetFont("ARK_T2S_Txt")
        return
    end

    -- Groupe par categorie, dans l'ordre de la config.
    for _, catDef in ipairs(C.Categories) do
        local group = {}
        for _, t in ipairs(vis) do if t.category == catDef.id then group[#group + 1] = t end end
        if #group > 0 then
            addSection(catDef, #group)
            for _, t in ipairs(group) do addCard(t) end
        end
    end
end

-- ── Analytics ────────────────────────────────────────────────────────────────
local function fmtDur(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    if sec < 60 then return sec .. "s" end
    local m = math.floor(sec / 60)
    if m < 60 then return m .. "m " .. (sec % 60) .. "s" end
    return math.floor(m / 60) .. "h " .. (m % 60) .. "m"
end

local function renderAnalytics(right, data)
    if not IsValid(right) then return end
    right:Clear()
    data = data or {}
    local h = right:Add("DLabel") h:Dock(TOP) h:SetTall(S(36))
    h:SetText("Implication staff & bot — " .. (data.days or 7) .. " derniers jours")
    h:SetFont("ARK_T2S_H") h:SetTextColor(UI.Col.ink)

    local total = data.total or 0
    local g = right:Add("DLabel") g:Dock(TOP) g:SetTall(S(28))
    g:SetText(string.format("Total : %d   ·   Résolus : %d   ·   Fermés : %d   ·   par le bot : %d (%d%%)",
        total, data.resolved or 0, data.closed or 0, data.by_ai or 0,
        total > 0 and math.floor((data.by_ai or 0) / total * 100) or 0))
    g:SetFont("ARK_T2S_Small") g:SetTextColor(UI.Col.muted)

    -- colonnes : a l'echelle de l'ecran (elles etaient en pixels fixes)
    local COL1, COL2, COL3 = S(400), S(290), S(150)
    local headRow = right:Add("DPanel") headRow:Dock(TOP) headRow:SetTall(S(28)) headRow:DockMargin(S(0), S(10), S(0), S(6))
    headRow.Paint = function(_, w, hh)
        draw.SimpleText("Résolu par", "ARK_T2S_Mini", S(14), hh / 2, UI.Col.muted, 0, 1)
        draw.SimpleText("Résolus", "ARK_T2S_Mini", w - COL1, hh / 2, UI.Col.muted, 0, 1)
        draw.SimpleText("1re réponse", "ARK_T2S_Mini", w - COL2, hh / 2, UI.Col.muted, 0, 1)
        draw.SimpleText("Résolution", "ARK_T2S_Mini", w - COL3, hh / 2, UI.Col.muted, 0, 1)
    end
    local sc = right:Add("DScrollPanel") sc:Dock(FILL)
    UI.SkinScroll(sc)
    if #(data.by_resolver or {}) == 0 then
        local l = sc:Add("DLabel") l:Dock(TOP) l:SetTall(S(48))
        l:SetText("Aucune donnée sur la période.") l:SetTextColor(UI.Col.muted) l:SetFont("ARK_T2S_Txt")
    end
    for _, r in ipairs(data.by_resolver or {}) do
        local isAI = (r.who == "ai")
        local rk = string.lower(tostring(r.rank or ""))
        local isGerant = (rk == "superadmin" or rk == "fondateur")
        local sid = tostring(r.steamid or "")
        local row = sc:Add("DButton") row:Dock(TOP) row:SetTall(S(60)) row:DockMargin(S(0), S(0), S(8), S(6))
        row:SetText("")
        row.DoClick = function()
            if sid ~= "" then
                SetClipboardText(sid)
                UI.Toast("SteamID copie", sid, UI.Col.good)
            end
        end
        local nom = (isAI and "Le bot des tickets" or tostring(r.name)) .. (isGerant and "  \194\183  Gérant" or "")
        local sous = (not isAI and sid ~= "") and (sid .. "   (clic = copier)") or nil
        local nb, rep, res = tostring(r.resolved), fmtDur(r.avg_response), fmtDur(r.avg_resolution)
        local barCol = isAI and UI.Col.accent or (isGerant and UI.Col.warn or UI.Col.good)
        row.Paint = function(_, w, hh)
            draw.RoundedBox(8, 0, 0, w, hh, UI.Col.card)
            draw.RoundedBoxEx(8, 0, 0, S(4), hh, barCol, true, false, true, false)
            draw.SimpleText(nom, "ARK_T2S_TxtB", S(14), sous and S(8) or hh / 2, isAI and UI.Col.accent or UI.Col.ink, 0, sous and 0 or 1)
            if sous then draw.SimpleText(sous, "ARK_T2S_Mini", S(14), S(34), UI.Col.muted, 0, 0) end
            draw.SimpleText(nb, "ARK_T2S_TxtB", w - COL1, hh / 2, UI.Col.good, 0, 1)
            draw.SimpleText(rep, "ARK_T2S_Small", w - COL2, hh / 2, UI.Col.ink2, 0, 1)
            draw.SimpleText(res, "ARK_T2S_Small", w - COL3, hh / 2, UI.Col.ink2, 0, 1)
        end
    end
end

-- ── Recensement : recherche de tickets par pseudo / SteamID ─────────────────
local function histStaffLabel(t)
    if t.resolved_by == "ai" then return "le bot" end
    if t.assigned_staff_name and t.assigned_staff_name ~= "" then return t.assigned_staff_name end
    return "-"
end

renderSearch = function(right)
    if not IsValid(right) then return end
    right:Clear()

    local head = right:Add("DPanel") head:Dock(TOP) head:SetTall(S(36))
    head.Paint = function(_, w, h)
        draw.SimpleText("Recensement des tickets", "ARK_T2S_H", 0, S(2), UI.Col.ink)
    end

    -- Barre de recherche (champ + bouton).
    local sbar = right:Add("DPanel") sbar:Dock(TOP) sbar:SetTall(S(46)) sbar:DockMargin(S(0), S(10), S(0), S(8))
    sbar.Paint = function() end
    local entry
    local function doSearch()
        if not IsValid(entry) then return end
        local q = string.Trim(entry:GetValue() or "")
        if q == "" then return end
        searchQuery = q
        net.Start("ARK_T2_Search_Req") net.WriteString(string.sub(q, 1, 64)) net.SendToServer()
    end
    local goBtn = UI.Button(sbar, "Chercher", "primary", function() doSearch() end, true)
    goBtn:Dock(RIGHT) goBtn:SetWide(S(150)) goBtn:DockMargin(S(8), S(0), S(0), S(0))
    entry = sbar:Add("DTextEntry")
    entry:Dock(FILL)
    entry:SetFont("ARK_T2S_Txt") entry:SetTextColor(UI.Col.ink) entry:SetCursorColor(UI.Col.accent)
    entry:SetPlaceholderText("Pseudo RP ou SteamID (STEAM_0:...)")
    entry:SetText(searchQuery or "")
    entry:SetTextInset(S(12), 0)
    entry.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, UI.Col.field)
        s:DrawTextEntryText(UI.Col.ink, UI.Col.accent, UI.Col.ink)
    end
    entry.OnEnter = function() doSearch() end

    -- Compteurs (total / ouverts / resolus / fermes) sur les resultats.
    local nopen, nres, nclo = 0, 0, 0
    for _, t in ipairs(searchResults) do
        if t.status == "resolved" then nres = nres + 1
        elseif t.status == "closed" then nclo = nclo + 1
        else nopen = nopen + 1 end
    end
    local counters = right:Add("DLabel") counters:Dock(TOP) counters:SetTall(S(28))
    counters:SetFont("ARK_T2S_Small") counters:SetTextColor(UI.Col.muted)
    -- LIMIT 50 cote serveur : signale la troncature pour ne pas laisser croire
    -- que le recensement est complet (surtout sur une recherche par pseudo large).
    local capNote = (#searchResults >= 50) and "   \194\183   50 max affiches \226\128\148 affine la recherche" or ""
    counters:SetText(string.format("%d ticket(s)   \194\183   %d ouvert(s)   \194\183   %d resolu(s)   \194\183   %d ferme(s)%s",
        #searchResults, nopen, nres, nclo, capNote))

    -- Resultats.
    local sc = right:Add("DScrollPanel") sc:Dock(FILL) sc:DockMargin(S(0), S(6), S(0), S(0))
    UI.SkinScroll(sc)
    if #searchResults == 0 then
        local l = sc:Add("DLabel") l:Dock(TOP) l:SetTall(S(48))
        l:SetText(searchQuery == "" and "Entre un pseudo ou un SteamID puis Chercher."
            or "Aucun ticket pour cette recherche.")
        l:SetTextColor(UI.Col.muted) l:SetFont("ARK_T2S_Txt")
        return
    end

    for _, t in ipairs(searchResults) do
        local cat = C.GetCategory(t.category) or { label = t.category }
        local b = sc:Add("DButton") b:Dock(TOP) b:DockMargin(S(0), S(0), S(8), S(8)) b:SetTall(S(90)) b:SetText("")
        b._h = 0
        local titre = "#" .. t.ticket_id .. "  " .. tostring(t.author_name) .. "   \194\183   " .. (cat.label or "")
        local motif = tostring(t.body or "")
        if motif == "" then motif = tostring(t.resolution or "") end
        local ligne = string.sub(os.date("%d/%m/%Y %H:%M", t.created_at or 0) .. "   \194\183   " .. motif, 1, 90)
        local pris = "pris par " .. histStaffLabel(t)
        b.Paint = function(s, w, h)
            s._h = UI.Anim(s._h, s:IsHovered() and 1 or 0, 12)
            draw.RoundedBox(10, 0, 0, w, h, UI.Lerp(s._h, UI.Col.card, UI.Col.cardH))
            draw.RoundedBoxEx(10, 0, 0, S(4), h, statusColor(t.status), true, false, true, false)
            draw.SimpleText(titre, "ARK_T2S_TxtB", S(16), S(10), UI.Col.ink)
            draw.SimpleText(ligne, "ARK_T2S_Small", S(16), S(38), UI.Col.muted)
            draw.SimpleText(pris, "ARK_T2S_Mini", S(16), S(64), UI.Col.ink2)
            UI.StatusPill(t.status, w - S(14), S(10), true, true)
        end
        b.DoClick = function()
            selectedId = t.ticket_id
            rightMode = "detail"
            cameFromSearch = true
            net.Start("ARK_T2_GetTicket") net.WriteUInt(t.ticket_id, 32) net.SendToServer()
        end
    end
end

-- ── Fenetre ──────────────────────────────────────────────────────────────────
function ARK_TICKETS2.OpenStaff()
    if not IsStaff() then return end
    if IsValid(ARK_TICKETS2._staffFrame) then ARK_TICKETS2._staffFrame:Remove() end
    filter, rightMode, selectedId, lastListSig = "todo", "detail", nil, nil

    -- FENETRE A LA TAILLE DE L'ECRAN (03/11/2026) : 972 x 648 en 1080p, un
    -- timbre-poste pour un ecran qu'on lit des heures. 1500 x 920 en 1080p,
    -- jamais plus de 86 % de l'ecran.
    local fr, body = UI.Frame("Tickets Arkaïa — Staff",
        "Gestion et suivi des demandes en direct",
        math.min(math.floor(ScrW() * 0.86), S(1500)), math.min(math.floor(ScrH() * 0.88), S(920)), true)
    ARK_TICKETS2._staffFrame = fr

    local left = body:Add("DPanel")
    left:Dock(LEFT) left:SetWide(S(470)) left:DockMargin(S(0), S(0), S(14), S(0))
    left.Paint = function(_, w, h) draw.RoundedBox(12, 0, 0, w, h, UI.Col.header) end

    -- Ligne : Rafraichir + Analytics.
    local topbar = left:Add("DPanel")
    topbar:Dock(TOP) topbar:DockMargin(S(12), S(12), S(12), S(8)) topbar:SetTall(S(42))
    topbar.Paint = function() end
    local refresh = UI.Button(topbar, "Rafraîchir", "ghost", function()
        net.Start("ARK_T2_StaffList_Req") net.SendToServer()
    end, true)
    local searchBtn = UI.Button(topbar, "Recensement", "ghost", function()
        rightMode = "search"
        renderSearch(detailRef)
    end, true)
    local analytics = UI.Button(topbar, "Analytics", "primary", function()
        rightMode = "analytics"
        net.Start("ARK_T2_Analytics_Req") net.WriteUInt(7, 8) net.SendToServer()
    end, true)
    topbar.PerformLayout = function(_, w, h)
        local gap = S(8)
        local bw = (w - gap * 2) / 3
        refresh:SetPos(S(0), S(0)) refresh:SetSize(bw, h)
        searchBtn:SetPos(bw + gap, S(0)) searchBtn:SetSize(bw, h)
        analytics:SetPos((bw + gap) * 2, 0) analytics:SetSize(bw, h)
    end

    -- Filtres.
    local filterBar = UI.SegTabs(left, {
        { label = "À traiter", cb = function() filter = "todo" renderList() end },
        { label = "À moi",     cb = function() filter = "mine" renderList() end },
        { label = "Tous",      cb = function() filter = "all"  renderList() end },
        { label = "Fermés",    cb = function()
            filter = "closed"
            net.Start("ARK_T2_ClosedList_Req") net.SendToServer()
            renderList()
        end },
    }, true)
    filterBar:Dock(TOP) filterBar:DockMargin(S(12), S(0), S(12), S(8)) filterBar:SetTall(S(42))

    listScrollRef = left:Add("DScrollPanel") listScrollRef:Dock(FILL) listScrollRef:DockMargin(S(12), S(0), S(10), S(12))
    UI.SkinScroll(listScrollRef)

    local right = body:Add("DPanel")
    right:Dock(FILL) right.Paint = function(_, w, h) draw.RoundedBox(12, 0, 0, w, h, UI.Col.header) end
    local pad = right:Add("DPanel") pad:Dock(FILL) pad:DockMargin(S(20), S(16), S(20), S(16)) pad.Paint = function() end
    detailRef = pad
    renderDetail(pad, nil)

    net.Start("ARK_T2_StaffList_Req") net.SendToServer()

    -- Auto-refresh toutes les 5s tant que le panel est ouvert.
    fr.live = true
    timer.Create("ARK_T2_StaffAuto", 5, 0, function()
        if not IsValid(fr) then timer.Remove("ARK_T2_StaffAuto") return end
        net.Start("ARK_T2_StaffList_Req") net.SendToServer()
    end)
    fr.OnRemove = function() timer.Remove("ARK_T2_StaffAuto") end
end

-- ── Net ──────────────────────────────────────────────────────────────────────
local function listSig(rows)
    local p = {}
    for _, t in ipairs(rows) do
        p[#p + 1] = t.ticket_id .. ":" .. (t.status or "") .. ":" .. (t.assigned_staff or "")
    end
    return table.concat(p, "|")
end

ARK_BIGNET.Receive("ARK_T2_StaffList", function(rows)
    rows = rows or {}
    local sig = listSig(rows)
    local changed = (sig ~= lastListSig)
    lastListSig = sig
    staffTickets = rows
    -- Ne rebuild QUE si la liste a change (sinon flicker + perte de saisie). Et
    -- pas pendant la vue "Fermes" (elle a sa propre source).
    if changed and filter ~= "closed" then renderList() end
    -- Detail : on ne re-fetch JAMAIS ici (ca ecraserait un texte en cours de
    -- saisie). On vide seulement si le ticket ouvert a quitte la liste active.
    if rightMode == "detail" and filter ~= "closed" and selectedId and IsValid(detailRef)
        and not cameFromSearch then  -- un detail ouvert depuis le recensement n'est pas dans la liste active
        local present = false
        for _, t in ipairs(staffTickets) do
            if t.ticket_id == selectedId then present = true break end
        end
        if not present then
            selectedId = nil
            renderDetail(detailRef, nil)
        end
    end
end)

ARK_BIGNET.Receive("ARK_T2_ClosedList", function(rows)
    closedTickets = rows or {}
    for _, t in ipairs(closedTickets) do t.ticket_id = tonumber(t.ticket_id) end
    if filter == "closed" then renderList() end
end)

-- Demande de liste debouncee : sur un nouveau ticket, StaffRefresh ET
-- StaffPing arrivent quasi ensemble => sans coalescence, 2 StaffList_Req
-- => 2 query DB + 2 WriteTable serveur pour le meme evenement. Fenetre 0.3s.
local function requestStaffList()
    if not IsValid(ARK_TICKETS2._staffFrame) then return end
    timer.Create("ARK_T2_StaffListReq_Debounce", 0.3, 1, function()
        if IsValid(ARK_TICKETS2._staffFrame) then
            net.Start("ARK_T2_StaffList_Req") net.SendToServer()
        end
    end)
end

-- Un autre staff (ou l'IA) a modifie un ticket -> rafraichir ma liste.
net.Receive("ARK_T2_StaffRefresh", function()
    requestStaffList()
end)

ARK_BIGNET.Receive("ARK_T2_GetTicket", function(t)
    if istable(t) and rightMode == "detail" and IsValid(detailRef) and t.ticket_id == selectedId then
        renderDetail(detailRef, t)
    end
end)

net.Receive("ARK_T2_StaffPing", function()
    local id     = net.ReadUInt(32)
    local cat    = net.ReadString()
    local author = net.ReadString()
    if not IsStaff() then return end
    surface.PlaySound("buttons/button17.wav")
    local catDef = C.GetCategory(cat)
    local col = (catDef and catDef.color) and Color(catDef.color[1], catDef.color[2], catDef.color[3]) or UI.Col.warn
    -- Pop-up haut-gauche pour TOUT le staff (comme les autres systemes).
    UI.Toast("Nouveau ticket #" .. id, ((catDef and catDef.label) or cat) .. "  ·  " .. author, col)
    if IsValid(ARK_TICKETS2._staffFrame) then
        net.Start("ARK_T2_StaffList_Req") net.SendToServer()
    end
end)

net.Receive("ARK_T2_Analytics", function()
    local data = net.ReadTable()
    if rightMode == "analytics" and IsValid(detailRef) then renderAnalytics(detailRef, data) end
end)

ARK_BIGNET.Receive("ARK_T2_Search", function(rows)
    searchResults = rows or {}
    for _, t in ipairs(searchResults) do
        t.ticket_id  = tonumber(t.ticket_id)
        t.created_at = tonumber(t.created_at) or 0
    end
    if rightMode == "search" and IsValid(detailRef) then renderSearch(detailRef) end
end)

net.Receive("ARK_T2_Notes", function()
    local id   = net.ReadUInt(32)
    local list = net.ReadTable() or {}
    for _, nt in ipairs(list) do nt.created_at = tonumber(nt.created_at) or 0 end
    notesCache[id] = list
    if id == selectedId and rightMode == "detail"
        and IsValid(notesContainerRef) and notesContainerRef.Populate then
        notesContainerRef:Populate(list)
    end
end)

-- Recompense recue apres avoir resolu un ticket (gemmes selon le temps de reponse).
net.Receive("ARK_T2_Reward", function()
    local amount = net.ReadUInt(16)
    local dt     = net.ReadUInt(32)
    local secs = dt < 60 and (dt .. "s") or (math.floor(dt / 60) .. "m " .. (dt % 60) .. "s")
    surface.PlaySound("garrysmod/save_load1.wav")
    -- Jaunes depuis le 16/09 (sources gratuites) : le dire, sinon le staff
    -- regarde son solde bleu et croit n'avoir rien recu.
    UI.Toast("+" .. amount .. " gemmes jaunes", "Ticket resolu · reponse en " .. secs, UI.Col.good)
end)

-- Ticket resolu sans gemmes : la raison, au lieu du silence.
net.Receive("ARK_T2_RewardRefus", function()
    local id = net.ReadUInt(32)
    local motif = net.ReadString()
    UI.Toast("Pas de gemmes · #" .. id, motif, UI.Col.warn or UI.Col.accent)
end)

-- ── Bouton C-menu (comme le WOS) ─────────────────────────────────────────────
list.Add("DesktopWindows", {
    title = "Tickets Arkaia",
    icon  = "icon16/report.png",
    init  = function()
        if not IsStaff() then return end
        ARK_TICKETS2.OpenStaff()
    end,
})

