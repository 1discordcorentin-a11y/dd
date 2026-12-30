-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_menu.lua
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

-- Menus Keisatsu : poste (dossiers / effectif / détenus / amendes),
-- menu terrain (!police), proposition d'amende à la cible, et onglet
-- Police du bureau des Kages (ShowPoliceView, appelé par cl_village_ui).

local UI = ARK_POLICE_UI

local postFrame     = nil
local currentFaction = nil
local currentView   = "cases"

-- Caches réseau + callbacks de vue (pattern cl_village_ui).
local _forceData, _forceCb   = nil, nil
local _detaineesCb = nil     -- vue Cellules : callback DEDIE (cf. plus bas)
local _membersData, _membersCb = nil, nil
local _casesData, _casesCb   = nil, nil
local _caseDetail, _caseCb   = nil, nil
local _finesData, _finesCb   = nil, nil
local _debtsData, _debtsCb   = nil, nil
local BuildFinesView   -- vue Amendes + impayés, définie plus bas
local _bureauData, _bureauCb = nil, nil

ARK_BIGNET.Receive("ArkPolice_ForceList", function(tbl)
    _forceData = tbl or {}
    if _forceCb then _forceCb() end
end)
-- Reponse legere de l'onglet Cellules : on ne remplace QUE les detenus, pour ne
-- pas effacer un effectif deja recu. Callback DEDIE : sur _forceCb, une reponse
-- arrivant apres bascule sur l'onglet Effectif reconstruirait cette vue-la (et
-- son scroll partirait avec).
ARK_BIGNET.Receive("ArkPolice_Detainees", function(tbl)
    _forceData = _forceData or {}
    _forceData.detainees = (tbl and tbl.detainees) or {}
    if _detaineesCb then _detaineesCb() end
end)
local activePicker = nil   -- fenêtre de sélection de personnage ouverte

ARK_BIGNET.Receive("ArkPolice_Members", function(tbl)
    _membersData = tbl or {}
    if IsValid(activePicker) then
        activePicker:SetResults(_membersData.candidates or {})
    end
    if _membersCb then _membersCb() end
end)
ARK_BIGNET.Receive("ArkPolice_CasesList", function(tbl)
    _casesData = tbl or {}
    if _casesCb then _casesCb() end
end)
ARK_BIGNET.Receive("ArkPolice_CaseData", function(tbl)
    _caseDetail = tbl or {}
    if _caseCb then _caseCb() end
end)
ARK_BIGNET.Receive("ArkPolice_FinesLog", function(tbl)
    _finesData = tbl or {}
    if _finesCb then _finesCb() end
end)
ARK_BIGNET.Receive("ArkPolice_BureauData", function(tbl)
    _bureauData = tbl or {}
    if _bureauCb then _bureauCb() end
end)

-- ── Barème d'amendes du village ────────────────────────────────────────────
-- Liste de longueur variable avec des libellés libres : elle a son propre canal
-- plutôt que la trame positionnelle d'ArkPolice_Perms, où le moindre décalage
-- entre les deux bouts décale tout le reste.
local _scaleCb = nil

ARK_BIGNET.Receive("ArkPolice_FineScale", function(tbl)
    if not tbl or not tbl.faction then return end
    ARK_POLICE.FineScale[tbl.faction] = tbl.motifs or {}
    -- Le droit d'éditer est décidé serveur : la capacité village « police » ne
    -- vit que là-bas. On garde la faction avec, sinon un droit hérité d'un
    -- ancien personnage survivrait à un changement de village.
    ARK_POLICE.ScaleEdit = { faction = tbl.faction, can = tbl.canEdit == true }
    if _scaleCb then _scaleCb() end
end)

function ARK_POLICE.CanEditScale(faction)
    local s = ARK_POLICE.ScaleEdit
    return s and s.faction == faction and s.can or false
end

function ARK_POLICE.RequestScale()
    net.Start("ArkPolice_FineScaleReq")
    net.SendToServer()
end

-- ── Grille des pouvoirs reçue du serveur ───────────────────────────────────
-- Sert UNIQUEMENT à masquer/griser des boutons : chaque action est revalidée
-- serveur, un client qui mentirait sur sa grille n'obtiendrait rien.
local _permsCb = nil

net.Receive("ArkPolice_Perms", function()
    local faction = net.ReadString()
    local grid = {}
    for _, r in ipairs(ARK_POLICE_CONFIG.Ranks) do
        grid[r.key] = {}
        for _, c in ipairs(ARK_POLICE_CONFIG.Capabilities) do
            grid[r.key][c.key] = net.ReadBool()
        end
    end
    ARK_POLICE.Perms[faction] = grid
    -- Droit d'editer la grille, decide par le serveur (Chef Keisatsu ou haut
    -- commandement du village). Garde la faction : un droit herite d'un
    -- ancien personnage ne doit pas survivre a un changement de village.
    ARK_POLICE.PermsEdit = { faction = faction, can = net.ReadBool() }
    ARK_POLICE.Commission[faction] = net.ReadUInt(7)
    ARK_POLICE.Settings[faction] = ARK_POLICE.Settings[faction] or {}
    for _, t in ipairs(ARK_POLICE_CONFIG.Tunables) do
        ARK_POLICE.Settings[faction][t.key] = net.ReadUInt(20)
    end
    if _permsCb then _permsCb() end
end)

-- Le serveur a-t-il accorde l'edition de la grille pour ce village ?
function ARK_POLICE.CanEditPerms(faction)
    local pe = ARK_POLICE.PermsEdit
    return pe ~= nil and pe.can == true and pe.faction == faction
end

-- La touche « sortir / ranger les menottes » est déclarée dans le menu des
-- binds du serveur (ARK_KEYBINDINGS.Binds, id "police_cuffs", C par défaut) :
-- le joueur la remappe comme n'importe quelle autre action.
concommand.Add("ark_police_cuffs", function()
    if not ARK_POLICE.IsOfficer(LocalPlayer()) then return end
    net.Start("ArkPolice_ToggleCuffs") net.SendToServer()
end)

local function MyRankLabel()
    local r = ARK_POLICE.GetRank(LocalPlayer())
    return ARK_POLICE_CONFIG.RankLabel[r] or "—"
end

local function FmtDate(t)
    t = tonumber(t) or 0
    if t <= 0 then return "—" end
    return os.date("%d/%m %H:%M", t)
end

-- Libellé + couleur par issue d'une amende.
local FINE_STATUS = {
    paid     = "Payée",
    unpaid   = "Impayée",
    refused  = "Refusée",
    expired  = "Ignorée",
    waived   = "Annulée",
    nochest  = "Non encaissée",
}
local FINE_COL = {
    paid    = UI.SUCCESS,
    unpaid  = UI.DANGER,
    refused = UI.DANGER,
    expired = UI.TEXT_DIM,
    waived  = UI.TEXT_DIM,
    nochest = UI.GOLD,
}

-- ═══════════════════════════════════════════════════════════════════════════
-- VUE DOSSIERS
-- ═══════════════════════════════════════════════════════════════════════════
local function ShowCaseDetail(parent, faction, caseId)
    parent:Clear()
    local RSX, RSY = UI.RSX, UI.RSY

    _caseDetail = nil
    _caseCb = nil

    local back = UI.MakeButton(parent, "← Retour aux dossiers", UI.CARD_BG, UI.CARD_HOVER)
    back:Dock(TOP)
    back:SetTall(RSY(36))
    back:DockMargin(0, 0, 0, RSY(10))
    back.DoClick = function()
        if IsValid(postFrame) then postFrame.RefreshContent() end
    end

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local actionBar = vgui.Create("DPanel", parent)
    actionBar:Dock(BOTTOM)
    actionBar:SetTall(RSY(120))
    actionBar:DockMargin(0, RSY(10), 0, 0)
    actionBar.Paint = function(self, w, h) UI.Draw(10, 0, 0, w, h, UI.PANEL_INNER) end

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()
        actionBar:Clear()

        if not _caseDetail or not _caseDetail.case then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkPolice_Body")
            l:SetTextColor(UI.TEXT_DIM); l:SetText("Chargement du dossier...")
            return
        end

        local c = _caseDetail.case
        local status = tostring(c.status or "open")
        local stCol = UI.StatusColor[status] or UI.TEXT_GRAY
        local stLabel = ARK_POLICE_CONFIG.CaseStatusLabel[status] or status

        -- Libellés figés jusqu'au prochain Build (le dossier vient d'un snapshot).
        local headTitle = "DOSSIER N°" .. tostring(c.case_id) .. " — " .. tostring(c.title or "")
        local headSuspect = "Suspect déclaré : " .. tostring(c.suspect_name or "Inconnu")
        local headMeta = "Déposé par " .. tostring(c.created_by_name or "?") .. " · " .. FmtDate(c.created_at)
            .. (tonumber(c.assigned_char) and tonumber(c.assigned_char) > 0
                and (" · Enquêteur : " .. tostring(c.assigned_name or "?")) or " · Non assigné")

        local head = scroll:Add("DPanel")
        head:Dock(TOP); head:SetTall(RSY(96)); head:DockMargin(0, 0, RSX(6), RSY(10))
        head.Paint = function(self, w, h)
            UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
            UI.Draw(10, 0, 0, RSX(4), h, stCol, UI.NO_TR + UI.NO_BR)
            draw.SimpleText(headTitle, "ArkPolice_Name",
                RSX(18), RSY(20), UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(headSuspect, "ArkPolice_Body",
                RSX(18), RSY(46), UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(headMeta,
                "ArkPolice_Small", RSX(18), RSY(72), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            UI.DrawPill(stLabel, "ArkPolice_Small", w - RSX(14), RSY(14), stCol, true)
        end

        for _, e in ipairs(_caseDetail.entries or {}) do
            local typeLabel = ARK_POLICE_CONFIG.EntryTypes[e.etype] or e.etype
            local typeTxt = typeLabel:upper()
            local metaTxt = tostring(e.author_name or "?") .. " · " .. FmtDate(e.created_at)
            local card = scroll:Add("DPanel")
            card:Dock(TOP); card:DockMargin(0, 0, RSX(6), RSY(8))
            card.Paint = function(self, w, h)
                UI.Draw(10, 0, 0, w, h, UI.PANEL_INNER)
                draw.SimpleText(typeTxt, "ArkPolice_Small", RSX(14), RSY(14), UI.ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(metaTxt,
                    "ArkPolice_Small", w - RSX(14), RSY(14), UI.TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            local body = vgui.Create("DLabel", card)
            body:SetFont("ArkPolice_Body")
            body:SetTextColor(UI.TEXT_WHITE)
            body:SetWrap(true)
            body:SetAutoStretchVertical(true)
            body:SetText(tostring(e.content or ""))
            body:Dock(TOP)
            body:DockMargin(RSX(14), RSY(28), RSX(14), RSY(10))
            card.PerformLayout = function(self)
                self:SetTall(RSY(34) + body:GetTall() + RSY(12))
            end
        end

        -- ── Barre d'actions ─────────────────────────────────────────
        local lp = LocalPlayer()
        local closed = (status == "solved" or status == "dismissed")

        local entryType = "note"
        local typeBtn = UI.MakeButton(actionBar, "Type : Note d'enquête", UI.CARD_BG, UI.CARD_HOVER, "ArkPolice_Small")
        typeBtn:SetPos(RSX(12), RSY(10)); typeBtn:SetSize(RSX(220), RSY(32))
        typeBtn.DoClick = function()
            local m = DermaMenu()
            for _, t in ipairs({ "note", "temoignage", "preuve", "interrogatoire" }) do
                m:AddOption(ARK_POLICE_CONFIG.EntryTypes[t], function()
                    entryType = t
                    typeBtn.drawText = "Type : " .. ARK_POLICE_CONFIG.EntryTypes[t]
                end)
            end
            m:Open()
        end

        local entryPnl, entry = UI.MakeEntry(actionBar, "Ajouter un élément au dossier...", false)
        entryPnl:SetPos(RSX(244), RSY(10))

        local send = UI.MakeButton(actionBar, "Verser", UI.ACCENT, UI.ACCENT_HOVER, "ArkPolice_Small")
        actionBar.PerformLayout = function(self, w)
            entryPnl:SetSize(w - RSX(244) - RSX(152), RSY(32))
            send:SetPos(w - RSX(140), RSY(10)); send:SetSize(RSX(128), RSY(32))
        end
        send.DoClick = function()
            local txt = string.Trim(entry:GetValue() or "")
            if txt == "" or closed then return end
            net.Start("ArkPolice_CaseEntry")
                net.WriteUInt(c.case_id, 32)
                net.WriteString(entryType)
                net.WriteString(string.sub(txt, 1, 700))
            net.SendToServer()
            entry:SetValue("")
            timer.Simple(0.5, function()
                if IsValid(postFrame) and currentView == "cases" then
                    net.Start("ArkPolice_CaseReq") net.WriteUInt(c.case_id, 32) net.SendToServer()
                end
            end)
        end

        -- Ligne 2 : assignation + statuts.
        local y2 = RSY(56)
        local assign = UI.MakeButton(actionBar, "Prendre l'enquête", UI.INFO, UI.ACCENT_HOVER, "ArkPolice_Small")
        assign:SetPos(RSX(12), y2); assign:SetSize(RSX(180), RSY(32))
        assign:SetEnabled(not closed)
        assign.DoClick = function()
            net.Start("ArkPolice_CaseAssign") net.WriteUInt(c.case_id, 32) net.SendToServer()
        end

        if ARK_POLICE.Can(lp, "case_close") then
            local function StatusBtn(x, label, newStatus, col, colH)
                local b = UI.MakeButton(actionBar, label, col, colH, "ArkPolice_Small")
                b:SetPos(x, y2); b:SetSize(RSX(160), RSY(32))
                b.DoClick = function()
                    net.Start("ArkPolice_CaseStatus")
                        net.WriteUInt(c.case_id, 32)
                        net.WriteString(newStatus)
                    net.SendToServer()
                    timer.Simple(0.5, function()
                        if IsValid(postFrame) then
                            net.Start("ArkPolice_CaseReq") net.WriteUInt(c.case_id, 32) net.SendToServer()
                        end
                    end)
                end
                return b
            end
            if closed then
                StatusBtn(RSX(204), "Rouvrir", "investigating", UI.CARD_BG, UI.CARD_HOVER)
            else
                StatusBtn(RSX(204), "Résolu", "solved", UI.SUCCESS, UI.SUCCESS_HOVER)
                StatusBtn(RSX(376), "Classer sans suite", "dismissed", UI.DANGER, UI.DANGER_HOVER)
            end
        end
    end

    _caseCb = Build
    net.Start("ArkPolice_CaseReq") net.WriteUInt(caseId, 32) net.SendToServer()
    Build()
end

local function ShowCasesView(parent, faction)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(36)); title:DockMargin(RSX(4), 0, 0, RSY(8))
        title:SetFont("ArkPolice_Big"); title:SetTextColor(UI.TEXT_WHITE)
        title:SetText("DOSSIERS D'ENQUÊTE — " .. tostring(faction):upper())

        local cases = _casesData and _casesData.cases or nil
        if not cases then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36))
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Chargement...")
            return
        end
        if #cases == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM)
            l:SetText("Aucun dossier. Les plaintes déposées à l'accueil apparaîtront ici.")
            return
        end

        for _, c in ipairs(cases) do
            local status = tostring(c.status or "open")
            local stCol = UI.StatusColor[status] or UI.TEXT_GRAY
            local stLabel = ARK_POLICE_CONFIG.CaseStatusLabel[status] or status
            -- Libellés figés jusqu'au prochain Build (liste issue d'un snapshot).
            local titleTxt = "N°" .. tostring(c.case_id) .. " · " .. tostring(c.title or "")
            local subTxt = "Suspect : " .. tostring(c.suspect_name or "Inconnu")
                .. " · " .. tostring(c.entry_count or 0) .. " élément(s)"
                .. ((tonumber(c.assigned_char) or 0) > 0 and (" · " .. tostring(c.assigned_name or "")) or "")
            local btn = scroll:Add("DButton")
            btn:Dock(TOP); btn:SetTall(RSY(72)); btn:DockMargin(0, 0, RSX(6), RSY(8))
            btn:SetText(""); btn:SetCursor("hand"); btn._anim = 0
            local lerp = UI.NewLerp()
            btn.Paint = function(self, w, h)
                self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
                UI.Draw(10, 0, 0, w, h, lerp(self._anim, UI.CARD_BG, UI.CARD_HOVER))
                UI.Draw(10, 0, 0, RSX(4), h, stCol, UI.NO_TR + UI.NO_BR)
                draw.SimpleText(titleTxt, "ArkPolice_Name",
                    RSX(18), h / 2 - RSY(13), UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(subTxt,
                    "ArkPolice_Small", RSX(18), h / 2 + RSY(14), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                UI.DrawPill(stLabel, "ArkPolice_Small", w - RSX(14), h / 2 - RSY(12), stCol, true)
            end
            btn.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                ShowCaseDetail(parent, faction, tonumber(c.case_id))
            end
        end
    end

    _casesCb = Build
    _casesData = nil
    net.Start("ArkPolice_CasesReq") net.SendToServer()
    Build()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VUE EFFECTIF (+ recrutement)
-- ═══════════════════════════════════════════════════════════════════════════

-- Fenêtre de recrutement : recherche serveur sur les personnages vivants du
-- village (les persos d'animation et les morts sont exclus côté SQL).
function OpenRecruitPicker(faction)
    activePicker = UI.PickMember({
        title = "RECRUTER — KEISATSU",
        subtitle = tostring(faction),
        onSearch = function(text)
            net.Start("ArkPolice_MembersReq")
                net.WriteString(string.sub(text or "", 1, 32))
                net.WriteBool(false)   -- depuis le poste
            net.SendToServer()
        end,
        onPick = function(charId, name)
            net.Start("ArkPolice_Recruit")
                net.WriteUInt(charId, 32)
            net.SendToServer()
            timer.Simple(0.6, function()
                if IsValid(postFrame) and currentView == "force" then
                    net.Start("ArkPolice_ForceReq") net.SendToServer()
                end
            end)
        end,
    })
end

local function ShowForceView(parent, faction)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local lp = LocalPlayer()
    local canManage = ARK_POLICE.Can(lp, "manage")
    local canRecruit = ARK_POLICE.Can(lp, "recruit")

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(36)); title:DockMargin(RSX(4), 0, 0, RSY(8))
        title:SetFont("ArkPolice_Big"); title:SetTextColor(UI.TEXT_WHITE)
        title:SetText("EFFECTIF KEISATSU — " .. tostring(faction):upper())

        local force = _forceData and _forceData.force or nil
        if not force then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36))
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Chargement...")
            return
        end

        for _, m in ipairs(force) do
            local rank = tostring(m.police_rank or "recrue")
            local rCol = UI.RankColor[rank] or UI.TEXT_GRAY
            -- Libellés figés jusqu'au prochain Build (effectif issu d'un snapshot).
            local nameTxt = tostring(m.ark_firstname or "?")
            local gradeTxt = ARK_GetGradeLabel and ARK_GetGradeLabel(m.ark_grade) or tostring(m.ark_grade or "")
            local rankTxt = ARK_POLICE_CONFIG.RankLabel[rank] or rank
            local row = scroll:Add("DPanel")
            row:Dock(TOP); row:SetTall(RSY(58)); row:DockMargin(0, 0, RSX(6), RSY(8))
            row.Paint = function(self, w, h)
                UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
                draw.SimpleText(nameTxt, "ArkPolice_Name", RSX(16), h / 2 - RSY(11),
                    UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(gradeTxt,
                    "ArkPolice_Small", RSX(16), h / 2 + RSY(13), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                UI.DrawPill(rankTxt, "ArkPolice_Small",
                    w - (canManage and RSX(140) or RSX(14)), h / 2 - RSY(12), rCol, true)
            end
            if canManage and rank ~= "chef" then
                local manage = UI.MakeButton(row, "Gérer", UI.PANEL_INNER, UI.CARD_HOVER, "ArkPolice_Small")
                manage:SetSize(RSX(110), RSY(32))
                row.PerformLayout = function(self, w, h)
                    manage:SetPos(w - RSX(122), h / 2 - RSY(16))
                end
                manage.DoClick = function()
                    local menu = DermaMenu()
                    for _, r in ipairs({ "recrue", "officier", "lieutenant" }) do
                        if r ~= rank then
                            menu:AddOption("Passer " .. ARK_POLICE_CONFIG.RankLabel[r], function()
                                net.Start("ArkPolice_SetRank")
                                    net.WriteUInt(tonumber(m.ark_char_id) or 0, 32)
                                    net.WriteString(r)
                                net.SendToServer()
                            end)
                        end
                    end
                    menu:AddSpacer()
                    menu:AddOption("Renvoyer de la police", function()
                        Derma_Query("Renvoyer " .. tostring(m.ark_firstname) .. " de la Keisatsu ?", "KEISATSU",
                            "RENVOYER", function()
                                net.Start("ArkPolice_Kick")
                                    net.WriteUInt(tonumber(m.ark_char_id) or 0, 32)
                                net.SendToServer()
                            end, "ANNULER")
                    end)
                    menu:Open()
                end
            end
        end

        -- ── Recrutement ─────────────────────────────────────────────
        if canRecruit then
            local sec = scroll:Add("DLabel")
            sec:Dock(TOP); sec:SetTall(RSY(32)); sec:DockMargin(RSX(4), RSY(14), 0, RSY(6))
            sec:SetFont("ArkPolice_Section"); sec:SetTextColor(UI.ACCENT)
            sec:SetText("Recruter un ninja du village")

            -- Sélection dans une fenêtre dédiée : un village compte des
            -- centaines de personnages, une liste déroulante est inexploitable.
            local recruitBtn = UI.MakeButton(scroll, "＋  RECRUTER UN NINJA", UI.ACCENT, UI.ACCENT_HOVER)
            recruitBtn:Dock(TOP); recruitBtn:SetTall(RSY(46)); recruitBtn:DockMargin(0, 0, RSX(6), RSY(6))
            recruitBtn.DoClick = function()
                OpenRecruitPicker(faction)
            end
        end
    end

    _forceCb = Build
    _membersCb = Build
    _forceData = nil
    _membersData = nil   -- sinon les candidats d'une recherche passée réapparaissent
    net.Start("ArkPolice_ForceReq") net.SendToServer()
    Build()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VUE DÉTENUS
-- ═══════════════════════════════════════════════════════════════════════════
local function ShowDetaineesView(parent, faction)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local canCustody = ARK_POLICE.Can(LocalPlayer(), "custody")
    local builtAt = 0

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()
        builtAt = CurTime()

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(36)); title:DockMargin(RSX(4), 0, 0, RSY(8))
        title:SetFont("ArkPolice_Big"); title:SetTextColor(UI.TEXT_WHITE)
        title:SetText("CELLULES — GARDE À VUE")

        local hint = scroll:Add("DLabel")
        hint:Dock(TOP); hint:SetTall(RSY(24)); hint:DockMargin(RSX(4), 0, 0, RSY(10))
        hint:SetFont("ArkPolice_Small"); hint:SetTextColor(UI.TEXT_DIM)
        hint:SetText("Un suspect menotté vous suit automatiquement. Amenez-le au poste, puis placez-le en cellule via !police. Libération automatique.")

        local det = _forceData and _forceData.detainees or nil
        if not det then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36))
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Chargement...")
            return
        end
        if #det == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Aucun détenu.")
            return
        end

        for _, d in ipairs(det) do
            local nameTxt = tostring(d.name or "?")
            local cellTxt = "Cellule " .. tostring(d.cell) .. " · "
            local baseRemaining = tonumber(d.remaining) or 0
            local row = scroll:Add("DPanel")
            row:Dock(TOP); row:SetTall(RSY(54)); row:DockMargin(0, 0, RSX(6), RSY(8))
            row.Paint = function(self, w, h)
                UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
                draw.SimpleText(nameTxt, "ArkPolice_Name", RSX(16), h / 2 - RSY(11),
                    UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local remaining = math.max(0, baseRemaining - math.floor(CurTime() - builtAt))
                -- Le compte à rebours ne bouge qu'une fois par seconde : on ne
                -- reconstruit la chaîne qu'au changement de seconde.
                local sec = math.floor(remaining)
                if self._sec ~= sec then
                    self._sec = sec
                    self._txt = cellTxt ..
                        string.format("%d:%02d restants", math.floor(remaining / 60), remaining % 60)
                end
                draw.SimpleText(self._txt,
                    "ArkPolice_Small", RSX(16), h / 2 + RSY(13), UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if canCustody then
                local rel = UI.MakeButton(row, "Libérer", UI.SUCCESS, UI.SUCCESS_HOVER, "ArkPolice_Small")
                rel:SetSize(RSX(110), RSY(32))
                row.PerformLayout = function(self, w, h)
                    rel:SetPos(w - RSX(122), h / 2 - RSY(16))
                end
                rel.DoClick = function()
                    net.Start("ArkPolice_Release")
                        net.WriteUInt(tonumber(d.charId) or 0, 32)
                    net.SendToServer()
                    timer.Simple(0.5, function()
                        if IsValid(postFrame) and currentView == "detainees" then
                            net.Start("ArkPolice_DetaineesReq") net.SendToServer()
                        end
                    end)
                end
            end
        end
    end

    _detaineesCb = Build
    _forceData = nil
    -- Detenus seuls : cette vue n'a pas besoin de l'effectif, donc pas de la DB.
    net.Start("ArkPolice_DetaineesReq") net.SendToServer()
    Build()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VUE ACCÈS — le chef règle qui peut faire quoi dans sa police
-- ═══════════════════════════════════════════════════════════════════════════
-- ── Formulaire d'un motif du barème ────────────────────────────────────────
-- `motif` nil = création. La clé technique n'est jamais saisie : elle se déduit
-- du libellé et s'affiche en clair, parce que c'est elle qui sera gravée dans
-- les amendes émises et qu'un chef doit pouvoir la reconnaître plus tard.
-- Le serveur la renormalise de toute façon, et revalide tout le reste.

-- Miroir exact de NormKey côté serveur : ce qui s'affiche ici doit être ce qui
-- sera enregistré, sinon l'aperçu ment.
local function MotifKeyFromLabel(s)
    s = string.lower(string.Trim(tostring(s or "")))
    s = string.gsub(s, "[^a-z0-9_]", "_")
    s = string.gsub(s, "_+", "_")
    s = string.gsub(s, "^_+", "")
    s = string.gsub(s, "_+$", "")
    return string.sub(s, 1, ARK_POLICE_CONFIG.FineKeyMaxLen)
end

function ARK_POLICE_OpenMotifForm(faction, motif)
    local RSX, RSY = UI.RSX, UI.RSY
    local fr, content = UI.Frame(motif and "MODIFIER LE MOTIF" or "NOUVEAU MOTIF",
        motif and motif.label or "Barème du village", RSX(560), RSY(430))

    local function Section(txt)
        local l = vgui.Create("DLabel", content)
        l:Dock(TOP); l:SetTall(RSY(26)); l:DockMargin(RSX(4), RSY(2), 0, RSY(2))
        l:SetFont("ArkPolice_Section"); l:SetTextColor(UI.ACCENT); l:SetText(txt)
        return l
    end

    Section("Libellé")
    local lblPnl, lblEntry = UI.MakeEntry(content, "Ex. : Trouble à l'ordre public", false)
    lblPnl:Dock(TOP); lblPnl:SetTall(RSY(42)); lblPnl:DockMargin(0, 0, RSX(6), RSY(2))
    lblEntry:SetValue(motif and motif.label or "")

    local keyHint = vgui.Create("DLabel", content)
    keyHint:Dock(TOP); keyHint:SetTall(RSY(24)); keyHint:DockMargin(RSX(4), 0, RSX(6), RSY(6))
    keyHint:SetFont("ArkPolice_Small"); keyHint:SetTextColor(UI.TEXT_DIM)

    local function MajCle()
        if motif then
            -- Clé figée : la changer orphelinerait toutes les amendes déjà
            -- émises sous ce motif.
            keyHint:SetText("Référence : " .. motif.key .. " (fixée à la création)")
        else
            local k = MotifKeyFromLabel(lblEntry:GetValue())
            keyHint:SetText("Référence : " .. (k ~= "" and k or "—"))
        end
    end
    MajCle()
    lblEntry.OnChange = MajCle

    Section("Montant minimum")
    local minPnl, minEntry = UI.MakeEntry(content, "0", false)
    minPnl:Dock(TOP); minPnl:SetTall(RSY(42)); minPnl:DockMargin(0, 0, RSX(6), RSY(6))
    minEntry:SetNumeric(true)
    minEntry:SetValue(tostring(motif and motif.min or 50))

    Section("Montant maximum")
    local maxPnl, maxEntry = UI.MakeEntry(content, "0", false)
    maxPnl:Dock(TOP); maxPnl:SetTall(RSY(42)); maxPnl:DockMargin(0, 0, RSX(6), RSY(6))
    maxEntry:SetNumeric(true)
    maxEntry:SetValue(tostring(motif and motif.max or 300))

    local hint = vgui.Create("DLabel", content)
    hint:Dock(TOP); hint:SetTall(RSY(52)); hint:DockMargin(RSX(4), RSY(2), RSX(6), 0)
    hint:SetFont("ArkPolice_Small"); hint:SetTextColor(UI.TEXT_DIM); hint:SetWrap(true)
    hint:SetText("L'agent choisira librement un montant entre ces deux bornes. Plafond du serveur : "
        .. ARK_POLICE_CONFIG.FineAmountHardMax .. " ryos.")

    local save = UI.MakeButton(content, "ENREGISTRER", UI.ACCENT, UI.ACCENT_HOVER)
    save:Dock(BOTTOM); save:SetTall(RSY(46)); save:DockMargin(0, RSY(8), RSX(6), 0)
    save.DoClick = function()
        local label = string.Trim(lblEntry:GetValue() or "")
        if label == "" then
            notification.AddLegacy("Donnez un libellé au motif.", NOTIFY_ERROR, 4)
            return
        end

        local key = motif and motif.key or MotifKeyFromLabel(label)
        if key == "" then
            notification.AddLegacy("Ce libellé ne donne aucune référence exploitable.", NOTIFY_ERROR, 4)
            return
        end

        local hardMax = ARK_POLICE_CONFIG.FineAmountHardMax
        local minA = math.Clamp(math.floor(tonumber(minEntry:GetValue()) or 0), 0, hardMax)
        local maxA = math.Clamp(math.floor(tonumber(maxEntry:GetValue()) or 0), 0, hardMax)
        if maxA < minA then maxA = minA end

        net.Start("ArkPolice_SetFineMotif")
            net.WriteString(key)
            net.WriteString(string.sub(label, 1, ARK_POLICE_CONFIG.FineLabelMaxLen))
            net.WriteUInt(minA, 20)
            net.WriteUInt(maxA, 20)
        net.SendToServer()

        if IsValid(fr) then fr:Close() end
    end
end

local function ShowAccessView(parent, faction)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local caps = ARK_POLICE_CONFIG.Capabilities

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        -- Relu a chaque construction : le droit arrive par le reseau, souvent
        -- APRES le premier affichage. Le chef le tient de sa capacite "access"
        -- (verrouillee), le haut commandement du village de son bureau.
        local canEdit = ARK_POLICE.Can(LocalPlayer(), "access")
            or ARK_POLICE.CanEditPerms(faction)

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(38)); title:DockMargin(RSX(4), 0, 0, RSY(2))
        title:SetFont("ArkPolice_Big"); title:SetTextColor(UI.TEXT_WHITE)
        title:SetText("ADMINISTRATION DE LA KEISATSU")

        -- ── Prime sur amende ────────────────────────────────────────────
        local maxPct = ARK_POLICE.CommissionCap()
        local step = ARK_POLICE_CONFIG.CommissionStep or 5

        local primeHead = scroll:Add("DLabel")
        primeHead:Dock(TOP); primeHead:SetTall(RSY(34)); primeHead:DockMargin(RSX(4), RSY(4), 0, RSY(4))
        primeHead:SetFont("ArkPolice_Section"); primeHead:SetTextColor(UI.GOLD)
        primeHead:SetText("PRIME DE VERBALISATION")

        local prime = scroll:Add("DPanel")
        prime:Dock(TOP); prime:SetTall(RSY(96)); prime:DockMargin(0, 0, RSX(6), RSY(6))
        prime.Paint = function(self, w, h)
            UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)

            local pct = ARK_POLICE.GetCommission(faction)
            draw.SimpleText(pct .. " %", "ArkPolice_Big", w / 2, RSY(30),
                pct > 0 and UI.GOLD or UI.TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local txt = pct > 0
                and ("Sur une amende de 500 ryos : " .. math.floor(500 * pct / 100)
                    .. " pour l'agent, " .. (500 - math.floor(500 * pct / 100)) .. " pour le coffre du village.")
                or "Aucune prime : la totalité des amendes part au coffre du village."
            draw.SimpleText(txt, "ArkPolice_Small", w / 2, RSY(58),
                UI.TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if canEdit then
                draw.SimpleText("Plafond " .. maxPct .. " %", "ArkPolice_Small", w - RSX(14), RSY(16),
                    UI.TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        if canEdit then
            local function Bump(delta)
                local pct = math.Clamp(ARK_POLICE.GetCommission(faction) + delta, 0, maxPct)
                if pct == ARK_POLICE.GetCommission(faction) then return end
                net.Start("ArkPolice_SetCommission")
                    net.WriteUInt(pct, 7)
                net.SendToServer()
            end

            local minus = UI.MakeButton(prime, "−" .. step .. " %", UI.CARD_BG, UI.CARD_HOVER)
            minus:SetSize(RSX(120), RSY(38))
            minus.DoClick = function() Bump(-step) end

            local plus = UI.MakeButton(prime, "+" .. step .. " %", UI.CARD_BG, UI.CARD_HOVER)
            plus:SetSize(RSX(120), RSY(38))
            plus.DoClick = function() Bump(step) end

            -- Placement au layout, pas dans un Think : la largeur du panneau
            -- n'est connue qu'apres le dock du parent.
            prime.PerformLayout = function(self, w, h)
                minus:SetPos(RSX(18), h - RSY(48))
                plus:SetPos(w - RSX(18) - plus:GetWide(), h - RSY(48))
            end
        end

        -- ── Délais et limites ───────────────────────────────────────────
        -- Ouvert au pouvoir "settings" (lieutenant et chef par défaut) : un
        -- lieutenant règle le terrain sans pouvoir toucher aux accès ni à
        -- l'argent.
        local canTune = canEdit or ARK_POLICE.Can(LocalPlayer(), "settings")

        local tuneHead = scroll:Add("DLabel")
        tuneHead:Dock(TOP); tuneHead:SetTall(RSY(34)); tuneHead:DockMargin(RSX(4), RSY(10), 0, 0)
        tuneHead:SetFont("ArkPolice_Section"); tuneHead:SetTextColor(UI.ACCENT)
        tuneHead:SetText("DÉLAIS ET LIMITES")

        local tuneSub = scroll:Add("DLabel")
        tuneSub:Dock(TOP); tuneSub:SetTall(RSY(28)); tuneSub:DockMargin(RSX(4), 0, RSX(6), RSY(4))
        tuneSub:SetFont("ArkPolice_Small"); tuneSub:SetTextColor(UI.TEXT_DIM); tuneSub:SetWrap(true)
        tuneSub:SetText(canTune and "Réglé pour tout le village, applicable immédiatement."
            or "Lecture seule — réservé aux gradés qui ont le pouvoir de régler les délais.")

        for _, t in ipairs(ARK_POLICE_CONFIG.Tunables) do
            local card = scroll:Add("DPanel")
            card:Dock(TOP); card:SetTall(RSY(74)); card:DockMargin(0, 0, RSX(6), RSY(4))
            card.Paint = function(self, w, h)
                UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)
                draw.SimpleText(t.label, "ArkPolice_Body", RSX(16), RSY(22),
                    UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(t.desc or "", "ArkPolice_Small", RSX(16), RSY(48),
                    UI.TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                local v = ARK_POLICE.GetTunable(faction, t.key)
                local txt = (t.key == "fine_target_cd" and v == 0)
                    and "aucun délai" or (v .. (t.unit ~= "" and (" " .. t.unit) or ""))
                draw.SimpleText(txt, "ArkPolice_Section",
                    w - RSX(canTune and 200 or 20), h / 2, UI.GOLD,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            if canTune then
                local function Bump(delta)
                    local v = math.Clamp(ARK_POLICE.GetTunable(faction, t.key) + delta, t.min, t.max)
                    if v == ARK_POLICE.GetTunable(faction, t.key) then return end
                    net.Start("ArkPolice_SetTunable")
                        net.WriteString(t.key)
                        net.WriteUInt(v, 20)
                    net.SendToServer()
                end

                local minus = UI.MakeButton(card, "−", UI.CARD_BG, UI.CARD_HOVER)
                minus:SetSize(RSX(72), RSY(38))
                minus.DoClick = function() Bump(-t.step) end

                local plus = UI.MakeButton(card, "+", UI.CARD_BG, UI.CARD_HOVER)
                plus:SetSize(RSX(72), RSY(38))
                plus.DoClick = function() Bump(t.step) end

                card.PerformLayout = function(self, w, h)
                    minus:SetPos(w - RSX(166), h / 2 - RSY(19))
                    plus:SetPos(w - RSX(88), h / 2 - RSY(19))
                end
            end
        end

        -- ── Barème des amendes ──────────────────────────────────────────
        -- Le village fixe ses propres motifs et ses propres prix. Le serveur
        -- revalide tout : ce qui est affiché ici n'est qu'un confort.
        local canScale = ARK_POLICE.CanEditScale(faction)
        local motifs = ARK_POLICE.GetMotifs(faction)

        local scaleHead = scroll:Add("DLabel")
        scaleHead:Dock(TOP); scaleHead:SetTall(RSY(34)); scaleHead:DockMargin(RSX(4), RSY(10), 0, 0)
        scaleHead:SetFont("ArkPolice_Section"); scaleHead:SetTextColor(UI.ACCENT)
        scaleHead:SetText("BARÈME DES AMENDES")

        local scaleSub = scroll:Add("DLabel")
        scaleSub:Dock(TOP); scaleSub:SetTall(RSY(30)); scaleSub:DockMargin(RSX(4), 0, RSX(6), RSY(4))
        scaleSub:SetFont("ArkPolice_Small"); scaleSub:SetTextColor(UI.TEXT_DIM); scaleSub:SetWrap(true)
        scaleSub:SetText(canScale
            and ("Vos motifs et vos fourchettes de prix. L'agent choisit le montant DANS la fourchette. Plafond du serveur : "
                 .. ARK_POLICE_CONFIG.FineAmountHardMax .. " ryos.")
            or "Lecture seule — seuls le Chef Keisatsu et le bureau des Kages fixent le barème.")

        if #motifs == 0 then
            local vide = scroll:Add("DPanel")
            vide:Dock(TOP); vide:SetTall(RSY(52)); vide:DockMargin(0, 0, RSX(6), RSY(4))
            vide.Paint = function(self, w, h)
                UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)
                draw.SimpleText("Aucun motif : personne ne peut verbaliser.", "ArkPolice_Small",
                    RSX(16), h / 2, UI.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        for _, mo in ipairs(motifs) do
            local card = scroll:Add("DPanel")
            card:Dock(TOP); card:SetTall(RSY(66)); card:DockMargin(0, 0, RSX(6), RSY(4))
            -- Texte figé à la construction : le Paint ne compose plus rien.
            local prixTxt = mo.min .. " – " .. mo.max .. " ryos"
            card.Paint = function(self, w, h)
                UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)
                draw.SimpleText(mo.label, "ArkPolice_Body", RSX(16), RSY(22),
                    UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(mo.key, "ArkPolice_Small", RSX(16), RSY(46),
                    UI.TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(prixTxt, "ArkPolice_Section",
                    w - RSX(canScale and 264 or 20), h / 2, UI.GOLD,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            if canScale then
                local edit = UI.MakeButton(card, "MODIFIER", UI.CARD_BG, UI.CARD_HOVER, "ArkPolice_Small")
                edit:SetSize(RSX(118), RSY(36))
                edit.DoClick = function() ARK_POLICE_OpenMotifForm(faction, mo) end

                local del = UI.MakeButton(card, "RETIRER", UI.CARD_BG, UI.DANGER, "ArkPolice_Small")
                del:SetSize(RSX(110), RSY(36))
                del.DoClick = function()
                    Derma_Query("Retirer « " .. mo.label .. " » du barème ?\n" ..
                        "Les amendes déjà émises sous ce motif restent lisibles.",
                        "KEISATSU", "RETIRER", function()
                            net.Start("ArkPolice_DelFineMotif")
                                net.WriteString(mo.key)
                            net.SendToServer()
                        end, "ANNULER")
                end

                -- Placement dans PerformLayout : la largeur du panneau docké
                -- n'est pas encore connue au moment du remplissage.
                card.PerformLayout = function(self, w, h)
                    edit:SetPos(w - RSX(250), h / 2 - RSY(18))
                    del:SetPos(w - RSX(126), h / 2 - RSY(18))
                end
            end
        end

        if canScale then
            local add = UI.MakeButton(scroll, "+  NOUVEAU MOTIF", UI.ACCENT, UI.ACCENT_HOVER)
            add:Dock(TOP); add:SetTall(RSY(42)); add:DockMargin(0, RSY(2), RSX(6), RSY(6))
            add.DoClick = function()
                if #motifs >= ARK_POLICE_CONFIG.FineMotifMax then
                    notification.AddLegacy("Barème plein : " ..
                        ARK_POLICE_CONFIG.FineMotifMax .. " motifs au maximum.", NOTIFY_ERROR, 4)
                    return
                end
                ARK_POLICE_OpenMotifForm(faction, nil)
            end
        end

        -- ── Pouvoirs ────────────────────────────────────────────────────
        local permHead = scroll:Add("DLabel")
        permHead:Dock(TOP); permHead:SetTall(RSY(34)); permHead:DockMargin(RSX(4), RSY(10), 0, 0)
        permHead:SetFont("ArkPolice_Section"); permHead:SetTextColor(UI.ACCENT)
        permHead:SetText("POUVOIRS — QUI PEUT FAIRE QUOI")

        local sub = scroll:Add("DLabel")
        sub:Dock(TOP); sub:SetTall(RSY(30)); sub:DockMargin(RSX(4), 0, RSX(6), RSY(4))
        sub:SetFont("ArkPolice_Small"); sub:SetTextColor(UI.TEXT_DIM); sub:SetWrap(true)
        sub:SetText(canEdit and "Cochez pour accorder un pouvoir à un rang. Les cases dorées sont verrouillées : le chef les garde toujours."
            or "Lecture seule — seuls le Chef Keisatsu et le bureau des Kages règlent les accès.")

        -- Une carte par rang, une ligne par pouvoir : plus lisible qu'une
        -- grille dense, et ça reste juste à l'écran quel que soit le nombre.
        for _, r in ipairs(ARK_POLICE_CONFIG.Ranks) do
            local rank = r.key
            local head = scroll:Add("DLabel")
            head:Dock(TOP); head:SetTall(RSY(34)); head:DockMargin(RSX(4), RSY(8), 0, RSY(4))
            head:SetFont("ArkPolice_Section"); head:SetTextColor(UI.RankColor[rank] or UI.ACCENT)
            head:SetText(r.label)

            for _, c in ipairs(caps) do
                local cap = c.key
                local locked = (ARK_POLICE_CONFIG.LockedPerms[rank] or {})[cap] == true
                local row = scroll:Add("DButton")
                row:Dock(TOP); row:SetTall(RSY(40)); row:DockMargin(0, 0, RSX(6), RSY(4))
                row:SetText(""); row:SetCursor((canEdit and not locked) and "hand" or "arrow")
                row.Paint = function(self, w, h)
                    local on = locked or ARK_POLICE.RankHasPerm(faction, rank, cap)
                    UI.Draw(8, 0, 0, w, h, self:IsHovered() and UI.CARD_HOVER or UI.PANEL_INNER)
                    draw.SimpleText(c.label, "ArkPolice_Body", RSX(16), h / 2,
                        on and UI.TEXT_WHITE or UI.TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                    local box = RSY(24)
                    local bx, by = w - RSX(20) - box, h / 2 - box / 2
                    local col = locked and UI.GOLD or (on and UI.SUCCESS or UI.INPUT_BG)
                    UI.Draw(6, bx, by, box, box, col)
                    UI.Out(6, bx, by, box, box, UI.BORDER, 1)
                    if on then
                        surface.SetDrawColor(UI.TEXT_WHITE)
                        surface.DrawLine(bx + box * 0.24, by + box * 0.52, bx + box * 0.44, by + box * 0.74)
                        surface.DrawLine(bx + box * 0.44, by + box * 0.74, bx + box * 0.78, by + box * 0.28)
                    end
                end
                row.DoClick = function()
                    if not canEdit or locked then return end
                    local cur = ARK_POLICE.RankHasPerm(faction, rank, cap)
                    net.Start("ArkPolice_SetPerm")
                        net.WriteString(rank)
                        net.WriteString(cap)
                        net.WriteBool(not cur)
                    net.SendToServer()
                end
            end
        end
    end

    _permsCb = Build
    -- Le barème arrive par son propre canal : il faut le demander, et
    -- reconstruire la vue quand il tombe (souvent après le premier affichage).
    _scaleCb = Build
    net.Start("ArkPolice_PermsReq") net.SendToServer()
    ARK_POLICE.RequestScale()
    Build()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- MENU DU POSTE
-- ═══════════════════════════════════════════════════════════════════════════
local function OpenPostMenu(faction)
    if IsValid(postFrame) then postFrame:Remove() end
    currentFaction = faction
    currentView = "cases"

    local RSX, RSY = UI.RSX, UI.RSY
    local fw, fh = RSX(1290), RSY(790)
    local fr, content = UI.Frame("KEISATSU — POSTE DE " .. tostring(faction):upper(),
        MyRankLabel(), fw, fh)
    postFrame = fr

    local sidebarW = RSX(196)
    local sidebar = vgui.Create("EditablePanel", content)
    sidebar:Dock(LEFT)
    sidebar:SetWide(sidebarW)
    sidebar.Paint = function(self, w, h) UI.Draw(12, 0, 0, w, h, UI.PANEL_INNER) end

    local view = vgui.Create("EditablePanel", content)
    view:Dock(FILL)
    view:DockMargin(RSX(14), 0, 0, 0)

    fr.RefreshContent = function()
        if not IsValid(view) then return end
        view:Clear()
        _forceCb, _membersCb, _casesCb, _caseCb, _finesCb, _debtsCb, _permsCb = nil, nil, nil, nil, nil, nil, nil
        _detaineesCb = nil
        _scaleCb = nil
        if currentView == "cases" then
            ShowCasesView(view, faction)
        elseif currentView == "force" then
            ShowForceView(view, faction)
        elseif currentView == "detainees" then
            ShowDetaineesView(view, faction)
        elseif currentView == "access" then
            ShowAccessView(view, faction)
        else
            BuildFinesView(view)
        end
    end

    local NAV = {
        { name = "cases",     label = "Dossiers" },
        { name = "force",     label = "Effectif" },
        { name = "detainees", label = "Cellules" },
        { name = "fines",     label = "Amendes" },
        -- Réglage des pouvoirs : le Chef Keisatsu, et le haut commandement du
        -- village s'il vient au poste (même grille qu'au bureau des Kages).
        { name = "access",    label = "Réglages", access = true },
    }
    local navY = RSY(12)
    for _, def in ipairs(NAV) do
        local nm, lbl = def.name, def.label
        -- Onglet conditionné à un pouvoir : on ne l'affiche pas du tout,
        -- plutôt que de laisser un onglet mort.
        if def.access and not (ARK_POLICE.Can(LocalPlayer(), "access")
            or ARK_POLICE.Can(LocalPlayer(), "settings")
            or ARK_POLICE.Can(LocalPlayer(), "fine_scale")
            or ARK_POLICE.CanEditPerms(faction)) then continue end

        local b = vgui.Create("DButton", sidebar)
        b:SetPos(RSX(10), navY); b:SetSize(sidebarW - RSX(20), RSY(46))
        navY = navY + RSY(52)
        b:SetText(""); b:SetCursor("hand"); b._anim = 0
        local lerp = UI.NewLerp()
        b.Paint = function(self, w, h)
            local active = currentView == nm
            self._anim = Lerp(FrameTime() * 12, self._anim, (active or self:IsHovered()) and 1 or 0)
            UI.Draw(8, 0, 0, w, h, active and UI.ACCENT or lerp(self._anim, UI.CARD_BG, UI.CARD_HOVER))
            if active then UI.Draw(8, 0, 0, RSX(3), h, UI.GOLD, UI.NO_TR + UI.NO_BR) end
            draw.SimpleText(lbl, "ArkPolice_Button", RSX(18), h / 2,
                active and UI.PANEL_BG or UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            if currentView == nm then return end
            currentView = nm
            fr.RefreshContent()
        end
    end

    -- Prise / fin de service en bas de la sidebar.
    local dutyBtn = UI.MakeButton(sidebar, "", UI.CARD_BG, UI.ACCENT)
    dutyBtn:SetSize(sidebarW - RSX(20), RSY(46))
    dutyBtn:SetPos(RSX(10), content:GetTall() - RSY(46) - RSY(12))
    dutyBtn.Think = function(self)
        self.drawText = ARK_POLICE.OnDuty(LocalPlayer()) and "FIN DE SERVICE" or "PRENDRE SON SERVICE"
    end
    dutyBtn.DoClick = function()
        net.Start("ArkPolice_Duty")
            net.WriteBool(not ARK_POLICE.OnDuty(LocalPlayer()))
        net.SendToServer()
    end

    fr.RefreshContent()
end

net.Receive("ArkPolice_OpenPost", function()
    OpenPostMenu(net.ReadString())
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- MENU TERRAIN (!police)
-- ═══════════════════════════════════════════════════════════════════════════
local fieldFrame = nil

local function OpenFieldMenu()
    if IsValid(fieldFrame) then fieldFrame:Remove() end
    local RSX, RSY = UI.RSX, UI.RSY
    local fw, fh = RSX(560), RSY(660)
    local fr, content = UI.Frame("KEISATSU — TERRAIN", MyRankLabel(), fw, fh)
    fieldFrame = fr

    local scroll = vgui.Create("DScrollPanel", content)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local lp = LocalPlayer()
    local myPos = lp:GetPos()

    local nearby = {}
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p:Alive() and p:GetNWInt("CharacterId", 0) > 0 and ARK_MenuPeutMontrer(p)
            and p:GetPos():DistToSqr(myPos) < 90000 then   -- 300 HU
            nearby[#nearby + 1] = p
        end
    end

    local hint = scroll:Add("DLabel")
    hint:Dock(TOP); hint:SetTall(RSY(40)); hint:DockMargin(RSX(4), 0, RSX(4), RSY(8))
    hint:SetFont("ArkPolice_Small"); hint:SetTextColor(UI.TEXT_DIM); hint:SetWrap(true)
    hint:SetText("Ninjas à portée (300 HU). Amende : la cible choisit de payer ou refuser. Cellule : cible menottée, au poste uniquement.")

    if #nearby == 0 then
        local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), 0, 0, 0)
        l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Personne à portée.")
    end

    local selMotif = ARK_POLICE_CONFIG.FineMotifs[1]

    for _, target in ipairs(nearby) do
        local cuffed = target:GetNWBool("Ark_Cuffed", false)
        local card = scroll:Add("DPanel")
        card:Dock(TOP); card:SetTall(RSY(118)); card:DockMargin(0, 0, RSX(6), RSY(8))
        card.Paint = function(self, w, h)
            UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
            if not IsValid(target) then return end
            draw.SimpleText(target:GetNWString("CharacterName", "?"), "ArkPolice_Name", RSX(16), RSY(20),
                UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if cuffed then
                UI.DrawPill("MENOTTÉ", "ArkPolice_Small", w - RSX(14), RSY(8), UI.GOLD, true)
            end
        end

        local motifBtn = UI.MakeButton(card, "Motif : " .. selMotif.label, UI.PANEL_INNER, UI.CARD_HOVER, "ArkPolice_Small")
        motifBtn:SetPos(RSX(16), RSY(40)); motifBtn:SetSize(RSX(280), RSY(30))
        local myMotif = selMotif
        motifBtn.DoClick = function()
            local m = DermaMenu()
            for _, mo in ipairs(ARK_POLICE_CONFIG.FineMotifs) do
                m:AddOption(mo.label .. " (" .. mo.min .. "-" .. mo.max .. ")", function()
                    myMotif = mo
                    motifBtn.drawText = "Motif : " .. mo.label
                end)
            end
            m:Open()
        end

        local amountPnl, amountEntry = UI.MakeEntry(card, "Montant (ryos)", false)
        amountPnl:SetPos(RSX(306), RSY(40)); amountPnl:SetSize(RSX(120), RSY(30))
        amountEntry:SetNumeric(true)

        local fineBtn = UI.MakeButton(card, "AMENDE", UI.ACCENT, UI.ACCENT_HOVER, "ArkPolice_Small")
        fineBtn:SetPos(RSX(16), RSY(78)); fineBtn:SetSize(RSX(200), RSY(30))
        fineBtn.DoClick = function()
            if not IsValid(target) then return end
            if not ARK_MenuPeutMontrer(target) then
                ARK_SendNotification("Keisatsu", "Cible trop éloignée.", "error")
                return
            end
            local amount = tonumber(amountEntry:GetValue()) or myMotif.min
            net.Start("ArkPolice_Fine")
                net.WriteEntity(target)
                net.WriteString(myMotif.key)
                net.WriteUInt(math.Clamp(math.floor(amount), 0, 1000000), 32)
            net.SendToServer()
        end

        local gavBtn = UI.MakeButton(card, "EN CELLULE (5 min)", cuffed and UI.DANGER or UI.PANEL_INNER,
            cuffed and UI.DANGER_HOVER or UI.PANEL_INNER, "ArkPolice_Small")
        gavBtn:SetPos(RSX(226), RSY(78)); gavBtn:SetSize(RSX(200), RSY(30))
        gavBtn.DoClick = function()
            if not IsValid(target) then return end
            if not ARK_MenuPeutMontrer(target) then
                ARK_SendNotification("Keisatsu", "Cible trop éloignée.", "error")
                return
            end
            local m = DermaMenu()
            for _, mins in ipairs({ 2, 5, 10 }) do
                m:AddOption(mins .. " minutes", function()
                    net.Start("ArkPolice_GAV")
                        net.WriteEntity(target)
                        net.WriteUInt(mins * 60, 16)
                    net.SendToServer()
                end)
            end
            m:Open()
        end
    end
end

net.Receive("ArkPolice_OpenField", function()
    OpenFieldMenu()
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- CALEPIN : verbaliser une cible visée
-- ═══════════════════════════════════════════════════════════════════════════
function ARK_POLICE_OpenFineForm(target)
    if not IsValid(target) or not target:IsPlayer() then return end
    local lp = LocalPlayer()
    if not ARK_POLICE.Can(lp, "fine") then
        notification.AddLegacy("Vous n'avez pas le droit de verbaliser.", NOTIFY_ERROR, 4)
        return
    end

    local RSX, RSY = UI.RSX, UI.RSY
    local fr, content = UI.Frame("VERBALISER", target:GetNWString("CharacterName", target:Nick()),
        RSX(560), RSY(430))

    -- Barème du village de l'agent, pas la config : le chef Keisatsu fixe ses
    -- propres motifs et ses propres prix. Le serveur revalide de toute façon.
    local faction = lp:GetNWString("CharacterFaction", "")
    local motifs = ARK_POLICE.GetMotifs(faction)
    local motif = motifs[1]

    if not motif then
        notification.AddLegacy("Le barème de votre village est vide.", NOTIFY_ERROR, 5)
        if IsValid(fr) then fr:Close() end
        return
    end

    local lbl = vgui.Create("DLabel", content)
    lbl:Dock(TOP); lbl:SetTall(RSY(28)); lbl:DockMargin(RSX(4), 0, 0, RSY(4))
    lbl:SetFont("ArkPolice_Section"); lbl:SetTextColor(UI.ACCENT); lbl:SetText("Motif")

    local motifBtn = UI.MakeButton(content, "", UI.CARD_BG, UI.CARD_HOVER)
    motifBtn:Dock(TOP); motifBtn:SetTall(RSY(44)); motifBtn:DockMargin(0, 0, RSX(6), RSY(10))
    motifBtn.drawText = motif.label .. "  (" .. motif.min .. " – " .. motif.max .. " ryos)"

    local amountLbl = vgui.Create("DLabel", content)
    amountLbl:Dock(TOP); amountLbl:SetTall(RSY(28)); amountLbl:DockMargin(RSX(4), 0, 0, RSY(4))
    amountLbl:SetFont("ArkPolice_Section"); amountLbl:SetTextColor(UI.ACCENT); amountLbl:SetText("Montant")

    local amountPnl, amountEntry = UI.MakeEntry(content, "Montant en ryos", false)
    amountPnl:Dock(TOP); amountPnl:SetTall(RSY(44)); amountPnl:DockMargin(0, 0, RSX(6), RSY(6))
    amountEntry:SetNumeric(true)
    amountEntry:SetValue(tostring(motif.min))

    -- Part qui reviendra a l'agent, recalculee a la frappe : il sait ce qu'il
    -- touche avant d'emettre. Le serveur refait le calcul a l'encaissement.
    local cut = vgui.Create("DLabel", content)
    cut:Dock(TOP); cut:SetTall(RSY(26)); cut:DockMargin(RSX(4), 0, RSX(6), RSY(4))
    cut:SetFont("ArkPolice_Small"); cut:SetTextColor(UI.GOLD)
    cut.Think = function(self)
        -- Rien ne change tant que la saisie, le motif et le taux sont les memes :
        -- on sort avant tout calcul et tout SetText.
        local raw = amountEntry:GetValue()
        local pct = ARK_POLICE.GetCommission(faction)
        if self._raw == raw and self._pct == pct and self._motif == motif then return end
        self._raw, self._pct, self._motif = raw, pct, motif

        if pct <= 0 then self:SetText("") return end
        -- Meme clamp que send.DoClick : sinon taper 9999 sur un motif plafonne
        -- a 300 annoncerait une prime que l'agent ne touchera jamais.
        local amount = math.Clamp(math.floor(tonumber(raw) or motif.min),
            motif.min, motif.max)
        local mine = ARK_POLICE.SplitFine(amount, faction)
        self:SetText("Prime de verbalisation : " .. mine .. " ryos (" .. pct .. " %) si elle est payée.")
    end

    local hint = vgui.Create("DLabel", content)
    hint:Dock(TOP); hint:SetTall(RSY(46)); hint:DockMargin(RSX(4), 0, RSX(6), 0)
    hint:SetFont("ArkPolice_Small"); hint:SetTextColor(UI.TEXT_DIM); hint:SetWrap(true)
    hint:SetText("La cible choisit de payer ou de refuser. Un refus inscrit la somme au registre des impayés.")

    motifBtn.DoClick = function()
        local m = DermaMenu()
        for _, mo in ipairs(ARK_POLICE.GetMotifs(faction)) do
            m:AddOption(mo.label .. "  (" .. mo.min .. " – " .. mo.max .. ")", function()
                motif = mo
                motifBtn.drawText = mo.label .. "  (" .. mo.min .. " – " .. mo.max .. " ryos)"
                amountEntry:SetValue(tostring(mo.min))
            end)
        end
        m:Open()
    end

    local send = UI.MakeButton(content, "ÉMETTRE L'AMENDE", UI.ACCENT, UI.ACCENT_HOVER)
    send:Dock(BOTTOM); send:SetTall(RSY(48)); send:DockMargin(0, RSY(8), RSX(6), 0)
    send.DoClick = function()
        if not IsValid(target) then if IsValid(fr) then fr:Close() end return end
        local amount = math.Clamp(math.floor(tonumber(amountEntry:GetValue()) or motif.min), motif.min, motif.max)
        net.Start("ArkPolice_Fine")
            net.WriteEntity(target)
            net.WriteString(motif.key)
            net.WriteUInt(amount, 32)
        net.SendToServer()
        if IsValid(fr) then fr:Close() end
    end
end

-- E sur un joueur avec les menottes en main : le serveur nous designe la cible.
net.Receive("ArkPolice_OpenFineOn", function()
    local target = net.ReadEntity()
    if IsValid(target) and target:IsPlayer() then
        ARK_POLICE_OpenFineForm(target)
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- CALEPIN : registre (impayés + historique)
-- ═══════════════════════════════════════════════════════════════════════════
ARK_BIGNET.Receive("ArkPolice_Debts", function(tbl)
    _debtsData = tbl or {}
    if _debtsCb then _debtsCb() end
end)

-- Vue partagée par le calepin et l'onglet Amendes du poste.
BuildFinesView = function(parent)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local lp = LocalPlayer()
    local canRelance = ARK_POLICE.Can(lp, "debt")
    local canWaive   = ARK_POLICE.Can(lp, "waive")
    -- Village du lecteur : les libellés de motif viennent de SON barème, avec
    -- repli sur le barème par défaut puis sur la clé brute pour une amende dont
    -- le motif a depuis été retiré.
    local myFaction  = lp:GetNWString("CharacterFaction", "")

    local function Header(text, col)
        local l = scroll:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(32)); l:DockMargin(RSX(4), RSY(6), 0, RSY(6))
        l:SetFont("ArkPolice_Section"); l:SetTextColor(col or UI.ACCENT); l:SetText(text)
    end

    local function Empty(text)
        local l = scroll:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(32)); l:DockMargin(RSX(4), 0, 0, RSY(4))
        l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText(text)
    end

    local function Refresh()
        net.Start("ArkPolice_DebtsReq") net.SendToServer()
        net.Start("ArkPolice_FinesReq") net.SendToServer()
    end

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        -- ── Impayés ─────────────────────────────────────────────
        Header("AMENDES IMPAYÉES", UI.DANGER)
        local debts = _debtsData and _debtsData.debts or nil
        if not debts then
            Empty("Chargement...")
        elseif #debts == 0 then
            Empty("Aucune amende impayée. Tout est réglé.")
        else
            -- Total dû par personne, pour voir d'un coup d'œil les mauvais payeurs.
            local totals, order = {}, {}
            for _, d in ipairs(debts) do
                local k = tostring(d.target_name or "?")
                if not totals[k] then totals[k] = 0 order[#order + 1] = k end
                totals[k] = totals[k] + (tonumber(d.amount) or 0)
            end
            local sum = scroll:Add("DLabel")
            sum:Dock(TOP); sum:SetTall(RSY(30)); sum:DockMargin(RSX(4), 0, 0, RSY(6))
            sum:SetFont("ArkPolice_Body"); sum:SetTextColor(UI.GOLD)
            local parts = {}
            for _, k in ipairs(order) do parts[#parts + 1] = k .. " : " .. totals[k] .. " ryos" end
            sum:SetText("Doivent encore — " .. table.concat(parts, "  ·  "))

            for _, d in ipairs(debts) do
                -- Libellés figés jusqu'au prochain Build (registre issu d'un snapshot).
                local nameTxt = tostring(d.target_name or "?")
                local metaTxt = ARK_POLICE.MotifLabel(myFaction, tostring(d.motif)) .. " · par " ..
                    tostring(d.officer_name or "?") .. " · " .. FmtDate(d.created_at)
                local amountTxt = tostring(d.amount) .. " ryos"
                local row = scroll:Add("DPanel")
                row:Dock(TOP); row:SetTall(RSY(58)); row:DockMargin(0, 0, RSX(6), RSY(6))
                row.Paint = function(self, w, h)
                    UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
                    UI.Draw(10, 0, 0, RSX(3), h, UI.DANGER, UI.NO_TR + UI.NO_BR)
                    draw.SimpleText(nameTxt, "ArkPolice_Name", RSX(16), h / 2 - RSY(11),
                        UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(metaTxt,
                        "ArkPolice_Small", RSX(16), h / 2 + RSY(13), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(amountTxt, "ArkPolice_Name",
                        w - RSX(16) - (canRelance and RSX(230) or 0), h / 2,
                        UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end

                local fineId = tonumber(d.fine_id) or 0
                if canRelance then
                    local relance = UI.MakeButton(row, "Relancer", UI.INFO, UI.ACCENT_HOVER, "ArkPolice_Small")
                    relance:SetSize(RSX(110), RSY(34))
                    local waive
                    if canWaive then
                        waive = UI.MakeButton(row, "Annuler", UI.CARD_BG, UI.DANGER, "ArkPolice_Small")
                        waive:SetSize(RSX(100), RSY(34))
                    end
                    row.PerformLayout = function(self, w, h)
                        relance:SetPos(w - RSX(120) - (waive and RSX(106) or 0), h / 2 - RSY(17))
                        if waive then waive:SetPos(w - RSX(110), h / 2 - RSY(17)) end
                    end
                    relance.DoClick = function()
                        net.Start("ArkPolice_DebtAction")
                            net.WriteUInt(fineId, 32) net.WriteString("relance")
                        net.SendToServer()
                    end
                    if waive then
                        waive.DoClick = function()
                            Derma_Query("Annuler cette amende de " .. tostring(d.amount) .. " ryos ?", "KEISATSU",
                                "ANNULER L'AMENDE", function()
                                    net.Start("ArkPolice_DebtAction")
                                        net.WriteUInt(fineId, 32) net.WriteString("waive")
                                    net.SendToServer()
                                    timer.Simple(0.5, Refresh)
                                end, "RETOUR")
                        end
                    end
                end
            end
        end

        -- ── Historique ──────────────────────────────────────────
        Header("HISTORIQUE")
        local fines = _finesData and _finesData.fines or nil
        if not fines then
            Empty("Chargement...")
        elseif #fines == 0 then
            Empty("Aucune amende enregistrée.")
        else
            for _, f in ipairs(fines) do
                local st = tostring(f.status or "paid")
                -- Libellés figés jusqu'au prochain Build (historique issu d'un snapshot).
                local whoTxt = tostring(f.officer_name or "?") .. " → " .. tostring(f.target_name or "?")
                local metaTxt = ARK_POLICE.MotifLabel(myFaction, tostring(f.motif)) .. " · " .. FmtDate(f.created_at)
                local amountTxt = tostring(f.amount or 0) .. " ryos"
                local stTxt = FINE_STATUS[st] or st
                local stCol = FINE_COL[st] or UI.TEXT_GRAY
                local row = scroll:Add("DPanel")
                row:Dock(TOP); row:SetTall(RSY(52)); row:DockMargin(0, 0, RSX(6), RSY(6))
                row.Paint = function(self, w, h)
                    UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)
                    draw.SimpleText(whoTxt,
                        "ArkPolice_Body", RSX(14), h / 2 - RSY(10), UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(metaTxt,
                        "ArkPolice_Small", RSX(14), h / 2 + RSY(12), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(amountTxt, "ArkPolice_Name", w - RSX(130), h / 2,
                        UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    UI.DrawPill(stTxt, "ArkPolice_Small", w - RSX(14), h / 2 - RSY(12),
                        stCol, true)
                end
            end
        end
    end

    _debtsCb = Build
    _finesCb = Build
    _debtsData, _finesData = nil, nil
    Refresh()
    Build()
    return scroll
end

function ARK_POLICE_OpenFineBook()
    local lp = LocalPlayer()
    if not ARK_POLICE.IsOfficer(lp) then return end
    local RSX, RSY = UI.RSX, UI.RSY
    local fr, content = UI.Frame("CALEPIN — AMENDES", MyRankLabel(), RSX(900), RSY(720))
    BuildFinesView(content)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- RELANCE D'UNE AMENDE IMPAYÉE (côté débiteur)
-- ═══════════════════════════════════════════════════════════════════════════
net.Receive("ArkPolice_DebtPrompt", function()
    local _ = net.ReadUInt(32)
    local motifLabel = net.ReadString()
    local amount = net.ReadUInt(32)

    Derma_Query(
        string.format("La Keisatsu vous réclame une amende impayée :\n%s — %d ryos.\n\nRégler maintenant ?",
            motifLabel, amount),
        "KEISATSU — AMENDE IMPAYÉE",
        "RÉGLER (" .. amount .. " ryos)", function()
            net.Start("ArkPolice_DebtAnswer") net.WriteBool(true) net.SendToServer()
        end,
        "REFUSER", function()
            net.Start("ArkPolice_DebtAnswer") net.WriteBool(false) net.SendToServer()
        end)
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- PROPOSITION D'AMENDE (côté cible) — Derma_Query est déjà stylisé ARK.
-- ═══════════════════════════════════════════════════════════════════════════
net.Receive("ArkPolice_FinePrompt", function()
    local officerName = net.ReadString()
    local motifLabel = net.ReadString()
    local amount = net.ReadUInt(32)

    Derma_Query(
        string.format("%s vous verbalise :\n%s — %d ryos.\n\nPayer l'amende ?", officerName, motifLabel, amount),
        "KEISATSU — AMENDE",
        "PAYER (" .. amount .. " ryos)", function()
            net.Start("ArkPolice_FineAnswer") net.WriteBool(true) net.SendToServer()
        end,
        "REFUSER", function()
            net.Start("ArkPolice_FineAnswer") net.WriteBool(false) net.SendToServer()
        end)
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET POLICE DU BUREAU DES KAGES (appelé par cl_village_ui)
-- ═══════════════════════════════════════════════════════════════════════════
function ShowPoliceView(parent, faction)
    local RSX, RSY = UI.RSX, UI.RSY
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    if not ARK_POLICE_CONFIG or not (faction == "Konoha" or faction == "Kiri") then
        local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(40)); l:DockMargin(RSX(4), RSY(8), 0, 0)
        l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM)
        l:SetText("Aucun poste de police configuré pour ce village.")
        return
    end

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(40)); title:DockMargin(RSX(4), RSY(2), 0, RSY(6))
        title:SetFont("ArkPolice_Big"); title:SetTextColor(UI.TEXT_WHITE)
        title:SetText("KEISATSU — " .. tostring(faction):upper())

        if not _bureauData then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Chargement...")
            return
        end

        if _bureauData.denied then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(60)); l:DockMargin(RSX(4), 0, RSX(4), 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetWrap(true)
            l:SetText("Accès réservé : la capacité « Gérer la police » se règle dans l'onglet Accès du bureau.")
            return
        end

        local force = _bureauData.force or {}
        local stats = _bureauData.stats or {}
        local chief = nil
        for _, m in ipairs(force) do
            if m.police_rank == "chef" then chief = m break end
        end

        -- ── Carte chef ───────────────────────────────────────────────
        local chiefCard = scroll:Add("DPanel")
        chiefCard:Dock(TOP); chiefCard:SetTall(RSY(74)); chiefCard:DockMargin(0, 0, RSX(6), RSY(12))
        chiefCard.Paint = function(self, w, h)
            UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
            UI.Draw(10, 0, 0, RSX(4), h, UI.GOLD, UI.NO_TR + UI.NO_BR)
            draw.SimpleText("CHEF KEISATSU", "ArkPolice_Small", RSX(18), RSY(18), UI.ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(chief and tostring(chief.ark_firstname) or "Aucun chef nommé", "ArkPolice_Name",
                RSX(18), RSY(46), chief and UI.TEXT_WHITE or UI.TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local nameBtn = UI.MakeButton(chiefCard, chief and "REMPLACER" or "NOMMER UN CHEF", UI.ACCENT, UI.ACCENT_HOVER, "ArkPolice_Small")
        nameBtn:SetSize(RSX(170), RSY(34))
        local revokeBtn
        if chief then
            revokeBtn = UI.MakeButton(chiefCard, "RÉVOQUER", UI.DANGER, UI.DANGER_HOVER, "ArkPolice_Small")
            revokeBtn:SetSize(RSX(130), RSY(34))
        end
        chiefCard.PerformLayout = function(self, w, h)
            nameBtn:SetPos(w - RSX(182) - (revokeBtn and RSX(142) or 0), h / 2 - RSY(17))
            if revokeBtn then revokeBtn:SetPos(w - RSX(142), h / 2 - RSY(17)) end
        end
        nameBtn.DoClick = function()
            -- Policiers déjà en poste proposés en tête (promotion interne), le
            -- reste du village via la recherche serveur.
            local inService = {}
            for _, mem in ipairs(force) do
                if mem.police_rank ~= "chef" then
                    inService[#inService + 1] = {
                        charId = tonumber(mem.ark_char_id) or 0,
                        name   = tostring(mem.ark_firstname or "?"),
                        sub    = ARK_POLICE_CONFIG.RankLabel[mem.police_rank] or "?",
                    }
                end
            end

            activePicker = UI.PickMember({
                title        = "NOMMER UN CHEF KEISATSU",
                subtitle     = tostring(faction),
                localTitle   = "Policiers en poste",
                localEntries = inService,
                onSearch = function(text)
                    net.Start("ArkPolice_MembersReq")
                        net.WriteString(string.sub(text or "", 1, 32))
                        net.WriteBool(true)   -- depuis le bureau des Kages
                    net.SendToServer()
                end,
                onPick = function(charId, name)
                    Derma_Query("Nommer " .. name .. " Chef Keisatsu de " .. faction .. " ?", "KEISATSU",
                        "NOMMER", function()
                            net.Start("ArkPolice_SetChief")
                                net.WriteString(faction)
                                net.WriteUInt(charId, 32)
                            net.SendToServer()
                            timer.Simple(0.6, function()
                                if IsValid(scroll) then
                                    net.Start("ArkPolice_BureauReq") net.WriteString(faction) net.SendToServer()
                                end
                            end)
                        end, "ANNULER")
                end,
            })
        end
        if revokeBtn then
            revokeBtn.DoClick = function()
                Derma_Query("Relever le Chef Keisatsu de ses fonctions ?", "KEISATSU",
                    "RÉVOQUER", function()
                        net.Start("ArkPolice_SetChief")
                            net.WriteString(faction)
                            net.WriteUInt(0, 32)
                        net.SendToServer()
                        timer.Simple(0.6, function()
                            if IsValid(scroll) then
                                net.Start("ArkPolice_BureauReq") net.WriteString(faction) net.SendToServer()
                            end
                        end)
                    end, "ANNULER")
            end
        end

        -- ── Stats ────────────────────────────────────────────────────
        local cards = scroll:Add("DPanel")
        cards:Dock(TOP); cards:SetTall(RSY(94)); cards:DockMargin(0, 0, RSX(6), RSY(14))
        cards.Paint = function() end
        local function StatCard(value, label, col)
            local c = vgui.Create("DPanel", cards)
            c.Paint = function(self, w, h)
                UI.Draw(10, 0, 0, w, h, UI.CARD_BG)
                UI.Draw(10, 0, 0, w, RSY(3), col, UI.NO_BL + UI.NO_BR)
                draw.SimpleText(value, "ArkPolice_Quota", RSX(16), h / 2 - RSY(8), UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(label, "ArkPolice_Small", RSX(16), h / 2 + RSY(20), UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            return c
        end
        local n = function(v) return tostring(tonumber(v) or 0) end
        local c1 = StatCard(tostring(#force), "POLICIERS", UI.ACCENT)
        local c2 = StatCard(n(stats.cases_open), "ENQUÊTES EN COURS", UI.INFO)
        local c3 = StatCard(n(stats.cases_solved) .. " / " .. n(stats.cases_dismissed), "RÉSOLUES / CLASSÉES", UI.SUCCESS)
        local c4 = StatCard(n(stats.fines_total) .. " ryos", "AMENDES ENCAISSÉES (" .. n(stats.fines_paid) .. ")", UI.GOLD)
        cards.PerformLayout = function(self, w, h)
            local gap = RSX(10); local cw = (w - gap * 3) / 4
            c1:SetPos(0, 0); c1:SetSize(cw, h)
            c2:SetPos(cw + gap, 0); c2:SetSize(cw, h)
            c3:SetPos((cw + gap) * 2, 0); c3:SetSize(cw, h)
            c4:SetPos((cw + gap) * 3, 0); c4:SetSize(cw, h)
        end

        local sub = scroll:Add("DLabel")
        sub:Dock(TOP); sub:SetTall(RSY(24)); sub:DockMargin(RSX(4), 0, 0, RSY(6))
        sub:SetFont("ArkPolice_Small"); sub:SetTextColor(UI.TEXT_DIM)
        -- Le taux n'arrive que par ArkPolice_Perms, et cette vue ne le demandait
        -- jamais : un Kage non policier lisait donc toujours « 0 % ». On le
        -- demande, et le libellé se réécrit quand la réponse arrive.
        net.Start("ArkPolice_PermsReq") net.SendToServer()

        local function StatsLine()
            local pct = ARK_POLICE.GetCommission(faction)
            return n(stats.fines_refused) .. " amende(s) refusée(s) · " .. n(stats.gav_count) .. " garde(s) à vue"
                .. " · L'argent des amendes part dans le coffre KEISATSU du village"
                .. (pct > 0 and (", prime des agents déduite (" .. pct .. " %).") or ".")
        end
        sub:SetText(StatsLine())
        sub._pct = ARK_POLICE.GetCommission(faction)
        sub.Think = function(self)
            local pct = ARK_POLICE.GetCommission(faction)
            if pct == self._pct then return end
            self._pct = pct
            self:SetText(StatsLine())
        end

        -- ── Accès : qui, dans la police, a le droit de faire quoi ────
        -- Le bureau des Kages garde la main dessus, en plus du Chef Keisatsu.
        local accessBtn = UI.MakeButton(scroll, "ADMINISTRER LA POLICE DU VILLAGE",
            UI.CARD_BG, UI.ACCENT)
        accessBtn:Dock(TOP); accessBtn:SetTall(RSY(48)); accessBtn:DockMargin(0, RSY(6), RSX(6), RSY(4))
        accessBtn.DoClick = function()
            local fr, content = UI.Frame("ADMINISTRATION KEISATSU", tostring(faction),
                RSX(760), RSY(820))
            ShowAccessView(content, faction)
        end

        local accessHint = scroll:Add("DLabel")
        accessHint:Dock(TOP); accessHint:SetTall(RSY(26)); accessHint:DockMargin(RSX(4), 0, RSX(6), RSY(8))
        accessHint:SetFont("ArkPolice_Small"); accessHint:SetTextColor(UI.TEXT_DIM)
        accessHint:SetText("Prime des agents sur les amendes, délais de verbalisation, et les pouvoirs rang par rang.")

        -- ── Effectif (lecture seule) ─────────────────────────────────
        local sec = scroll:Add("DLabel")
        sec:Dock(TOP); sec:SetTall(RSY(30)); sec:DockMargin(RSX(4), RSY(6), 0, RSY(6))
        sec:SetFont("ArkPolice_Section"); sec:SetTextColor(UI.ACCENT)
        sec:SetText("Effectif")

        if #force == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(30)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM)
            l:SetText("Aucun policier. Nommez un chef : il recrutera au poste.")
        end
        for _, m in ipairs(force) do
            local rank = tostring(m.police_rank or "recrue")
            -- Libellés figés jusqu'au prochain Build (effectif issu d'un snapshot).
            local nameTxt = tostring(m.ark_firstname or "?")
            local rankTxt = ARK_POLICE_CONFIG.RankLabel[rank] or rank
            local rankCol = UI.RankColor[rank] or UI.TEXT_GRAY
            local row = scroll:Add("DPanel")
            row:Dock(TOP); row:SetTall(RSY(42)); row:DockMargin(0, 0, RSX(6), RSY(6))
            row.Paint = function(self, w, h)
                UI.Draw(8, 0, 0, w, h, UI.PANEL_INNER)
                draw.SimpleText(nameTxt, "ArkPolice_Body", RSX(14), h / 2,
                    UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                UI.DrawPill(rankTxt, "ArkPolice_Small",
                    w - RSX(14), h / 2 - RSY(12), rankCol, true)
            end
        end
    end

    _bureauCb = Build
    _bureauData = nil
    net.Start("ArkPolice_BureauReq") net.WriteString(faction) net.SendToServer()
    Build()
end

