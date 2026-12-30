-- oink.industries
-- lua source: addons/ark_tickets_v2/lua/ark_ticketsv2/cl_ticketsv2_player.lua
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

-- Tickets V2 — page joueur (creation + suivi). UI via ARK_TICKETS2.UI.

if not CLIENT then return end

ARK_TICKETS2 = ARK_TICKETS2 or {}
local C  = ARK_TICKETS2.Config
local UI = ARK_TICKETS2.UI
-- Mise a l'echelle de l'ecran, definie dans cl_ticketsv2_ui.lua : toute la
-- geometrie de ce fichier passe par elle, sinon les polices agrandies
-- deborderaient de boites restees en pixels fixes.
local S  = UI.S

local myScrollRef
local lastMineSig  -- signature des tickets affiches (anti-rebuild inutile)

local function refreshMine()
    net.Start("ARK_T2_MyTickets_Req") net.SendToServer()
end

local function mineSig(tickets)
    local p = {}
    for _, t in ipairs(tickets or {}) do
        p[#p + 1] = t.ticket_id .. ":" .. (t.status or "") .. ":"
            .. ((istable(t.ai_state) and t.ai_state.pending_question) or "") .. ":" .. (t.resolution or "")
    end
    return table.concat(p, "|")
end

-- ── Vue formulaire d'une categorie ───────────────────────────────────────────
local function showForm(container, cat, onSent)
    container:Clear()

    local back = UI.Button(container, "< Retour", "ghost", function()
        if container.ShowCategories then container.ShowCategories() end
    end)
    back:Dock(TOP) back:SetTall(S(28)) back:DockMargin(S(0), S(0), S(0), S(8))
    back:SetWide(S(110))

    local title = container:Add("DLabel")
    title:Dock(TOP) title:SetTall(S(26)) title:SetText(cat.label)
    title:SetFont("ARK_T2_H") title:SetTextColor(UI.Col.ink)

    local hint = container:Add("DLabel")
    hint:Dock(TOP) hint:SetTall(S(18))
    hint:SetText("Remplis les champs, l'IA traite ta demande immediatement.")
    hint:SetFont("ARK_T2_Small") hint:SetTextColor(UI.Col.muted)

    local send = UI.Button(container, "Envoyer le ticket", "primary")
    send:Dock(BOTTOM) send:SetTall(S(42)) send:DockMargin(S(0), S(12), S(0), S(0))

    local scroll = container:Add("DScrollPanel")
    scroll:Dock(FILL) scroll:DockMargin(S(0), S(4), S(0), S(0))
    UI.SkinScroll(scroll)

    local inputs = {}
    for _, field in ipairs(cat.form or {}) do
        inputs[field.key] = UI.Field(scroll, field)
    end

    send.DoClick = function()
        local form = {}
        for key, inp in pairs(inputs) do form[key] = inp.GetVal() end
        net.Start("ARK_T2_Create")
            net.WriteString(cat.id)
            net.WriteString("")
            net.WriteTable(form)
        net.SendToServer()
        send:SetDisabled(true) send:SetLabel("Envoi en cours...")
        if onSent then onSent() end
    end
end

-- ── Vue selection de categorie ───────────────────────────────────────────────
local function showCategories(container, onSelect)
    container:Clear()

    local intro = container:Add("DLabel")
    intro:Dock(TOP) intro:SetTall(S(22))
    intro:SetText("Quel est le sujet de ta demande ?")
    intro:SetFont("ARK_T2_TxtB") intro:SetTextColor(UI.Col.ink2)

    local scroll = container:Add("DScrollPanel")
    scroll:Dock(FILL) scroll:DockMargin(S(0), S(8), S(0), S(0))
    UI.SkinScroll(scroll)

    for _, cat in ipairs(C.Categories) do
        UI.CategoryCard(scroll, cat, onSelect)
    end
end

-- ── Vue "Mes tickets" ────────────────────────────────────────────────────────
local function renderMine(scroll, tickets)
    if not IsValid(scroll) then return end
    scroll:Clear()
    if not tickets or #tickets == 0 then
        local l = scroll:Add("DLabel")
        l:Dock(TOP) l:SetTall(S(80)) l:SetText("Aucun ticket pour le moment.")
        l:SetContentAlignment(5) l:SetFont("ARK_T2_Txt") l:SetTextColor(UI.Col.muted)
        return
    end
    for _, t in ipairs(tickets) do
        local cat = C.GetCategory(t.category) or { label = t.category }
        local pending = istable(t.ai_state) and t.ai_state.pending_question
        local card = scroll:Add("DPanel")
        card:Dock(TOP) card:DockMargin(S(0), S(0), S(0), S(10))
        card:SetTall(pending and S(128) or S(78))
        card.Paint = function(_, w, h)
            draw.RoundedBox(12, 0, 0, w, h, UI.Col.card)
            draw.SimpleText("#" .. t.ticket_id .. "  " .. cat.label, "ARK_T2_TxtB", 16, 14, UI.Col.ink)
            local res = t.resolution or pending or ""
            if res ~= "" then
                draw.SimpleText(string.sub(res, 1, 78), "ARK_T2_Small", 16, 38, UI.Col.ink2)
            end
            UI.StatusPill(t.status, w - 14, 14, true)
        end

        if pending then
            local ans = card:Add("DTextEntry")
            ans:SetPos(S(16), S(82)) ans:SetTall(S(32))
            ans:SetFont("ARK_T2_Txt") ans:SetTextColor(UI.Col.ink)
            ans:SetCursorColor(UI.Col.accent)
            ans:SetPlaceholderText("Reponds a l'assistant...")
            ans._f = 0
            ans.Paint = function(s, w, h)
                s._f = UI.Anim(s._f, s:HasFocus() and 1 or 0, 12)
                draw.RoundedBox(8, 0, 0, w, h, UI.Lerp(s._f, UI.Col.field, UI.Col.fieldH))
                s:DrawTextEntryText(UI.Col.ink, UI.Col.accent, UI.Col.ink)
                local uw = w * s._f
                surface.SetDrawColor(UI.Col.accent) surface.DrawRect((w - uw) / 2, h - 2, uw, 2)
            end
            local sbtn = UI.Button(card, "Repondre", "primary", function(b)
                net.Start("ARK_T2_Answer") net.WriteUInt(t.ticket_id, 32)
                    net.WriteString(ans:GetValue() or "") net.SendToServer()
                b:SetDisabled(true) b:SetLabel("Envoye")
            end)
            sbtn:SetPos(S(0), S(82)) sbtn:SetTall(S(32))
            card.PerformLayout = function(_, w)
                ans:SetPos(S(16), S(82)) ans:SetWide(w - S(130))
                sbtn:SetPos(w - S(106), S(82)) sbtn:SetWide(S(90))
            end
        end
    end
end

-- ── Fenetre principale ───────────────────────────────────────────────────────
function ARK_TICKETS2.OpenPlayer()
    if IsValid(ARK_TICKETS2._playerFrame) then ARK_TICKETS2._playerFrame:Remove() end
    lastMineSig = nil

    local fr, body = UI.Frame("Assistance Arkaïa",
        "Un assistant IA traite ta demande en direct", S(580), S(604))
    ARK_TICKETS2._playerFrame = fr

    -- Ordre de docking : TOP (tabs) AVANT le FILL (content), sinon le FILL
    -- reserve tout l'espace et recouvre les tabs.
    local newTab, mineTab

    local tabs = UI.SegTabs(body, {
        { label = "Nouveau ticket", cb = function()
            if IsValid(newTab) then newTab:SetVisible(true) end
            if IsValid(mineTab) then mineTab:SetVisible(false) end
        end },
        { label = "Mes tickets", cb = function()
            if IsValid(newTab) then newTab:SetVisible(false) end
            if IsValid(mineTab) then mineTab:SetVisible(true) end
            refreshMine()
        end },
    })
    tabs:Dock(TOP) tabs:SetTall(S(40)) tabs:DockMargin(S(0), S(0), S(0), S(12))

    local content = body:Add("DPanel")
    content:Dock(FILL) content.Paint = function() end

    newTab = content:Add("DPanel") newTab:Dock(FILL) newTab.Paint = function() end
    mineTab = content:Add("DPanel") mineTab:Dock(FILL) mineTab.Paint = function() end
    mineTab:SetVisible(false)
    local mineScroll = mineTab:Add("DScrollPanel") mineScroll:Dock(FILL)
    UI.SkinScroll(mineScroll)
    myScrollRef = mineScroll

    local function goCategories()
        showCategories(newTab, function(cat)
            showForm(newTab, cat, function()
                tabs.active = 2
                newTab:SetVisible(false) mineTab:SetVisible(true)
                refreshMine()
                goCategories() -- reset le formulaire pour la prochaine ouverture
            end)
        end)
    end
    newTab.ShowCategories = goCategories
    goCategories()

    -- Auto-refresh : rafraichit "Mes tickets" tant que la fenetre est ouverte et
    -- que l'onglet est visible. 15s (au lieu de 5s) : les events ARK_T2_Created /
    -- ARK_T2_Update couvrent les transitions, le poll n'est qu'un filet.
    fr.live = true
    timer.Create("ARK_T2_PlayerAuto", 15, 0, function()
        if not IsValid(fr) then timer.Remove("ARK_T2_PlayerAuto") return end
        if IsValid(mineTab) and mineTab:IsVisible() then refreshMine() end
    end)
    fr.OnRemove = function() timer.Remove("ARK_T2_PlayerAuto") end
end

-- ── Pop-up de resultat (fermeture / resolution expliquee au joueur) ──────────
function ARK_TICKETS2.ShowResult(id, kind, message)
    if IsValid(ARK_TICKETS2._resultFrame) then ARK_TICKETS2._resultFrame:Remove() end
    local resolved = (kind == "resolved")
    local col   = resolved and UI.Col.good or UI.Col.bad
    local head  = resolved and ("Ton ticket #" .. id .. " a ete resolu")
        or ("Ton ticket #" .. id .. " a ete ferme")

    local fr, body = UI.Frame("Assistance Arkaïa", "Reponse de l'assistant", S(480), S(300))
    ARK_TICKETS2._resultFrame = fr

    local badge = body:Add("DPanel")
    badge:Dock(TOP) badge:SetTall(S(34))
    badge.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 4, w, h - 4, Color(col.r, col.g, col.b, 40))
        draw.RoundedBoxEx(8, 0, 4, 4, h - 4, col, true, false, true, false)
        draw.SimpleText(head, "ARK_T2_TxtB", 14, h / 2 + 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local ok = UI.Button(body, "Compris", "primary", function() fr:Close() end)
    ok:Dock(BOTTOM) ok:SetTall(S(40))

    local scroll = body:Add("DScrollPanel") scroll:Dock(FILL) scroll:DockMargin(S(0), S(10), S(0), S(10))
    UI.SkinScroll(scroll)
    local msg = scroll:Add("DLabel") msg:Dock(TOP)
    msg:SetText((message and message ~= "") and message or "Aucune explication fournie.")
    msg:SetFont("ARK_T2_Txt") msg:SetTextColor(UI.Col.ink2)
    msg:SetWrap(true) msg:SetAutoStretchVertical(true)
end

-- ── Net ──────────────────────────────────────────────────────────────────────
net.Receive("ARK_T2_Created", function()
    local ok = net.ReadBool()
    local msg = net.ReadString()
    if ok then
        chat.AddText(UI.Col.good, "[Assistance] ", UI.Col.ink,
            "Ticket #" .. msg .. " ouvert. L'assistant analyse ta demande.")
    else
        chat.AddText(UI.Col.bad, "[Assistance] ", UI.Col.ink, msg)
    end
    if IsValid(myScrollRef) then refreshMine() end
end)

ARK_BIGNET.Receive("ARK_T2_MyTickets", function(rows)
    rows = rows or {}
    -- Ne rebuild QUE si la liste a change -> pas de flicker, la saisie en cours
    -- (reponse a l'IA) n'est pas effacee par le rafraichissement automatique.
    local sig = mineSig(rows)
    if sig == lastMineSig then return end
    lastMineSig = sig
    if IsValid(myScrollRef) then renderMine(myScrollRef, rows) end
end)

net.Receive("ARK_T2_Update", function()
    local id     = net.ReadUInt(32)
    local kind   = net.ReadString()
    local status = net.ReadString()
    local msg    = net.ReadString()
    if kind == "closed" or kind == "resolved" then
        -- Fermeture / resolution : belle pop-up qui EXPLIQUE au joueur (surtout
        -- pour les fermetures IA), au lieu d'une simple ligne de chat.
        surface.PlaySound(kind == "resolved" and "garrysmod/save_load1.wav" or "buttons/button10.wav")
        ARK_TICKETS2.ShowResult(id, kind, msg)
    else
        local label = ({
            question      = "L'assistant a une question sur ton ticket #" .. id,
            staff_message = "Un membre du staff a repondu a ton ticket #" .. id,
            escalated     = "Ton ticket #" .. id .. " est pris en charge par le staff",
        })[kind] or ("Mise a jour du ticket #" .. id)
        surface.PlaySound("buttons/button15.wav")
        chat.AddText(UI.Col.accent, "[Assistance] ", UI.Col.ink, label .. (msg ~= "" and (" : " .. msg) or ""))
    end
    if IsValid(myScrollRef) then refreshMine() end
end)

net.Receive("ARK_T2_OpenPlayer", function() ARK_TICKETS2.OpenPlayer() end)

concommand.Add("ark_ticket", function() ARK_TICKETS2.OpenPlayer() end)
concommand.Add("ark_assistance", function() ARK_TICKETS2.OpenPlayer() end)

