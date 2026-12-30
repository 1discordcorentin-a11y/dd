-- oink.industries
-- lua source: addons/ark_auction/lua/ark_auction/cl_auction_panel.lua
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

--
-- Panel réactif ouvert à la touche E sur un tableau d'enchères.
--  • Hôte + tableau libre  → mise en jeu d'un objet (STAGE)
--  • Enchère en cours       → miser / passer (BID)  — lecture live des NetworkVars

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(18, 18, 22) }

ARK_AUCTION = ARK_AUCTION or {}

local Col = ARK_AUCTION.Col

local function Money()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:GetNWInt("CharacterMoney", 0) or 0
end

local function NextMinBid(board)
    if (board:GetBidCount() or 0) > 0 then
        return board:GetCurrentBid() + board:GetMinIncrement()
    end
    return board:GetStartPrice()
end

-- Bouton thème réutilisable.
local function ThemeButton(parent, label, colFill, colHover)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Enabled = true
    b.Paint = function(s, w, h)
        local base = s.Enabled and (s:IsHovered() and (colHover or Col.accent_hov) or (colFill or Col.accent)) or Col.text_dark
        draw.RoundedBox(10, 0, 0, w, h, base)
        draw.SimpleText(label, "ArkAuction_Button", w / 2, h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function b:SetEnabledState(v) self.Enabled = v end
    return b
end

local function LabeledEntry(parent, labelText, default, numeric)
    local pnl = vgui.Create("DPanel", parent)
    pnl:SetTall(58)
    pnl.Paint = function() end

    local lbl = vgui.Create("DLabel", pnl)
    lbl:Dock(TOP)
    lbl:SetTall(20)
    lbl:SetFont("ArkAuction_Label")
    lbl:SetTextColor(Col.text_dim)
    lbl:SetText(labelText)

    local entry = vgui.Create("DTextEntry", pnl)
    entry:Dock(FILL)
    entry:SetFont("ArkAuction_Body")
    entry:SetNumeric(numeric and true or false)
    entry:SetText(tostring(default))
    entry:SetPaintBackground(true)
    entry.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Col.card)
        draw.RoundedBox(8, 0, h - 2, w, 2, s:IsEditing() and Col.accent or Col.border)
        s:DrawTextEntryText(Col.text, Col.accent, Col.text)
    end
    pnl.Entry = entry
    return pnl, entry
end

-- Contrôle de taille du tableau (hôte / admin). Envoi throttlé au serveur.
local function AddScaleControl(frame, board, content)
    local wrap = vgui.Create("DPanel", content)
    wrap:Dock(TOP)
    wrap:SetTall(66)
    wrap:DockMargin(0, 8, 0, 0)
    wrap.Paint = function(_, w, h) draw.RoundedBox(12, 0, 0, w, h, Col.card) end

    local lbl = vgui.Create("DLabel", wrap)
    lbl:Dock(TOP)
    lbl:SetTall(22)
    lbl:DockMargin(14, 8, 14, 0)
    lbl:SetFont("ArkAuction_Label")
    lbl:SetTextColor(Col.text_dim)
    lbl:SetText("TAILLE DU TABLEAU  (physgun pour déplacer / tourner)")

    local sl = vgui.Create("DNumSlider", wrap)
    sl:Dock(FILL)
    sl:DockMargin(8, 0, 14, 6)
    sl:SetMin(ARK_AUCTION.Config.SCALE_MIN or 0.3)
    sl:SetMax(ARK_AUCTION.Config.SCALE_MAX or 8)
    sl:SetDecimals(1)
    sl:SetText("")
    if sl.Label then sl.Label:SetWide(1) end
    local cur = board:GetModelScale()
    if not cur or cur <= 0 then cur = 1 end
    sl:SetValue(cur)

    sl.NextSend = 0
    sl.OnValueChanged = function(_, val) sl.PendingVal = val end
    sl.Think = function()
        if sl.PendingVal ~= nil and CurTime() >= (sl.NextSend or 0) then
            sl.NextSend = CurTime() + 0.15
            local v = sl.PendingVal
            sl.PendingVal = nil
            net.Start("ArkAuction_SetScale")
                net.WriteEntity(board)
                net.WriteFloat(v)
            net.SendToServer()
        end
    end
    return wrap
end

-- ── Vue MISE (bidder) ──────────────────────────────────────────

local function BuildBidView(frame, board, content)
    local isOwner = tostring(ARK_AUCTION.LocalCharID()) == board:GetBoardOwner()

    -- Carte objet
    local itemID = board:GetItemID()
    local cfg = ArkItemConfig and ArkItemConfig[itemID]

    local top = vgui.Create("DPanel", content)
    top:Dock(TOP)
    top:SetTall(170)
    top:DockMargin(0, 0, 0, 14)
    top.Paint = function(_, w, h)
        draw.RoundedBox(12, 0, 0, w, h, Col.card)
        draw.RoundedBox(12, 0, 0, 5, h, ARK_AUCTION.RarityColor(itemID))
    end

    local icon = ARK_AUCTION.CreateIcon(top, itemID, 150)
    if IsValid(icon) then
        icon:SetParent(top)
        icon:SetPos(16, 10)
    end

    local info = vgui.Create("DPanel", top)
    info:SetPos(185, 22)
    info:SetSize(frame:GetWide() - 260, 130)
    info.Paint = function(_, w, h)
        local nm = (cfg and cfg.name) or itemID
        local amt = board:GetAmount() or 1
        draw.SimpleText(amt > 1 and (nm .. "  x" .. amt) or nm, "ArkAuction_ItemName", 0, 4, Col.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if cfg and cfg.rarity then
            draw.SimpleText(string.upper(cfg.rarity), "ArkAuction_Small", 0, 36, ARK_AUCTION.RarityColor(itemID), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        if cfg and cfg.description then
            draw.DrawText(string.sub(cfg.description, 1, 120), "ArkAuction_Small", 0, 60, Col.text_dim, TEXT_ALIGN_LEFT)
        end
    end

    -- Bloc mise actuelle + timer (live)
    local live = vgui.Create("DPanel", content)
    live:Dock(TOP)
    live:SetTall(150)
    live:DockMargin(0, 0, 0, 14)
    live.MaxRem = math.max(1, (board:GetEndsAt() or 0) - CurTime())
    live.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, Col.panel)

        draw.SimpleText("MISE ACTUELLE", "ArkAuction_Label", 24, 18, Col.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(ARK_AUCTION.FormatPrice(board:GetCurrentBid()) .. " ₽", "ArkAuction_Bid", 24, 40, Col.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local leader = board:GetTopBidderName()
        if leader ~= "" and (board:GetBidCount() or 0) > 0 then
            draw.SimpleText("Meneur : " .. leader, "ArkAuction_Body", 24, 96, Col.success, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        else
            draw.SimpleText("Aucune mise — départ " .. ARK_AUCTION.FormatPrice(board:GetStartPrice()) .. " ₽", "ArkAuction_Body", 24, 96, Col.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        -- Timer à droite
        local rem = math.max(0, (board:GetEndsAt() or 0) - CurTime())
        if rem > s.MaxRem then s.MaxRem = rem end
        local urgent = rem <= (ARK_AUCTION.Config.ANTI_SNIPE_WINDOW or 12)
        draw.SimpleText("TEMPS RESTANT", "ArkAuction_Label", w - 24, 18, Col.text_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        draw.SimpleText(ARK_AUCTION.FormatClock(rem), "ArkAuction_Clock", w - 24, 40, urgent and Col.danger or Col.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        local barY, barH = h - 26, 12
        draw.RoundedBox(6, 24, barY, w - 48, barH, Col.card)
        local frac = math.Clamp(rem / math.max(1, s.MaxRem), 0, 1)
        if frac > 0 then
            draw.RoundedBox(6, 24, barY, math.max(barH, (w - 48) * frac), barH, urgent and Col.danger or Col.accent)
        end
    end

    if isOwner then
        -- L'hôte ne mise pas. Il peut annuler si aucune mise.
        local note = vgui.Create("DLabel", content)
        note:Dock(TOP)
        note:SetTall(40)
        note:SetFont("ArkAuction_Body")
        note:SetTextColor(Col.text_dim)
        note:SetContentAlignment(5)
        note:SetText("Vous êtes l'hôte de cette enchère.")

        local cancel = ThemeButton(content, "TERMINER L'ENCHÈRE (rendre l'objet)", Col.danger, Color(255, 120, 120))
        cancel:Dock(TOP)
        cancel:SetTall(52)
        cancel:DockMargin(0, 8, 0, 0)
        cancel.DoClick = function()
            -- Met fin direct : rembourse le meneur éventuel, rend l'objet, garde
            -- le tableau.
            net.Start("ArkAuction_Cancel")
                net.WriteEntity(board)
            net.SendToServer()
        end

        -- Retirer le tableau = met fin ET supprime l'entité (rembourse le meneur,
        -- rend l'objet).
        local remove = ThemeButton(content, "RETIRER LE TABLEAU", Col.card, Col.card_hover)
        remove:Dock(TOP)
        remove:SetTall(46)
        remove:DockMargin(0, 8, 0, 0)
        remove.DoClick = function()
            net.Start("ArkAuction_RemoveBoard")
                net.WriteEntity(board)
            net.SendToServer()
            if IsValid(frame) then frame:Close() end
        end

        AddScaleControl(frame, board, content)
    else
        -- Contrôles de mise
        local ctrl = vgui.Create("DPanel", content)
        ctrl:Dock(TOP)
        ctrl:SetTall(120)
        ctrl.Paint = function(_, w, h)
            draw.RoundedBox(12, 0, 0, w, h, Col.card)
        end

        local row = vgui.Create("DPanel", ctrl)
        row:Dock(TOP)
        row:SetTall(64)
        row:DockMargin(16, 14, 16, 6)
        row.Paint = function() end

        local minus = ThemeButton(row, "−", Col.panel, Col.card_hover)
        minus:Dock(LEFT)
        minus:SetWide(60)

        local entry = vgui.Create("DTextEntry", row)
        entry:Dock(FILL)
        entry:DockMargin(10, 0, 10, 0)
        entry:SetFont("ArkAuction_Bid")
        entry:SetNumeric(true)
        entry:SetText(tostring(NextMinBid(board)))
        entry.UserEdited = false
        entry.OnValueChange = function() entry.UserEdited = true end
        entry.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Col.panel)
            s:DrawTextEntryText(Col.text, Col.accent, Col.text)
            draw.SimpleText("₽", "ArkAuction_Sub", w - 16, h / 2, Col.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        frame.BidEntry = entry

        local plus = ThemeButton(row, "+", Col.panel, Col.card_hover)
        plus:Dock(RIGHT)
        plus:SetWide(60)

        local function clampVal(v)
            v = math.floor(tonumber(v) or 0)
            return math.Clamp(v, 0, ARK_AUCTION.Config.MAX_BID or 10000000)
        end
        minus.DoClick = function()
            entry.UserEdited = true
            entry:SetText(tostring(clampVal((tonumber(entry:GetValue()) or 0) - board:GetMinIncrement())))
        end
        plus.DoClick = function()
            entry.UserEdited = true
            entry:SetText(tostring(clampVal((tonumber(entry:GetValue()) or 0) + board:GetMinIncrement())))
        end

        local bid = ThemeButton(ctrl, "MISER", Col.accent, Col.accent_hov)
        bid:Dock(BOTTOM)
        bid:SetTall(46)
        bid:DockMargin(16, 0, 16, 14)
        bid.Paint = function(s, w, h)
            local amount = math.floor(tonumber(entry:GetValue()) or 0)
            local minB = NextMinBid(board)
            local ok = amount >= minB and amount <= Money()
            local base = ok and (s:IsHovered() and Col.accent_hov or Col.accent) or Col.text_dark
            draw.RoundedBox(10, 0, 0, w, h, base)
            local txt = "MISER " .. ARK_AUCTION.FormatPrice(amount) .. " ₽"
            if amount > Money() then txt = "FONDS INSUFFISANTS"
            elseif amount < minB then txt = "MIN " .. ARK_AUCTION.FormatPrice(minB) .. " ₽" end
            draw.SimpleText(txt, "ArkAuction_Button", w / 2, h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        bid.DoClick = function()
            local amount = math.floor(tonumber(entry:GetValue()) or 0)
            local minB = NextMinBid(board)
            if amount < minB then ARK_AUCTION.Toast("Mise minimale : " .. ARK_AUCTION.FormatPrice(minB) .. " ₽", false) return end
            if amount > Money() then ARK_AUCTION.Toast("Fonds insuffisants.", false) return end
            net.Start("ArkAuction_PlaceBid")
                net.WriteEntity(board)
                net.WriteUInt(amount, 32)
            net.SendToServer()
        end
    end

    -- Historique des mises (live)
    local feedTitle = vgui.Create("DLabel", content)
    feedTitle:Dock(TOP)
    feedTitle:DockMargin(2, 14, 0, 4)
    feedTitle:SetFont("ArkAuction_Label")
    feedTitle:SetTextColor(Col.text_dim)
    feedTitle:SetText("DERNIÈRES MISES")

    local feed = vgui.Create("DPanel", content)
    feed:Dock(TOP)
    feed:SetTall(150)
    feed.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, Col.card)
        local list = ARK_AUCTION.Feed[board:EntIndex()] or {}
        if #list == 0 then
            draw.SimpleText("Aucune mise pour le moment.", "ArkAuction_Body", w / 2, h / 2, Col.text_dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local y = 12
            for i = 1, math.min(#list, 6) do
                local e = list[i]
                local a = (i == 1) and Col.accent or Col.text
                draw.SimpleText(e.name, "ArkAuction_Body", 18, y, a, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(ARK_AUCTION.FormatPrice(e.amount) .. " ₽", "ArkAuction_Body", w - 18, y, a, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                y = y + 22
            end
        end
    end
end

-- ── Vue MISE EN JEU (hôte, tableau libre) ──────────────────────

local function GetLocalBag()
    if ArkInventory and ArkInventory.GetBag then
        return ArkInventory.GetBag() or {}
    end
    return {}
end

local function BuildStageView(frame, board, content)
    frame.SelSlot = nil
    frame.SelItem = nil
    frame.SelMaxQty = 1
    frame.DurIdx = 3

    -- Titre du tableau (gros titre affiché sur le tableau, live).
    local tbar = vgui.Create("DPanel", content)
    tbar:Dock(TOP)
    tbar:SetTall(74)
    tbar:DockMargin(0, 0, 0, 10)
    tbar.Paint = function() end

    local titleLbl = vgui.Create("DLabel", tbar)
    titleLbl:Dock(TOP)
    titleLbl:SetTall(22)
    titleLbl:SetFont("ArkAuction_Label")
    titleLbl:SetTextColor(Col.text_dim)
    titleLbl:SetText("TITRE DU TABLEAU (affiché en grand)")

    local titleEntry = vgui.Create("DTextEntry", tbar)
    titleEntry:Dock(FILL)
    titleEntry:DockMargin(0, 4, 0, 0)
    titleEntry:SetFont("ArkAuction_Sub")
    titleEntry:SetText(board:GetTitle() or "")
    titleEntry:SetPlaceholderText("HÔTEL DES VENTES")
    titleEntry:SetUpdateOnType(true)
    titleEntry:SetPaintBackground(true)
    titleEntry.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Col.card)
        draw.RoundedBox(8, 0, h - 3, w, 3, s:IsEditing() and Col.accent or Col.border)
        s:DrawTextEntryText(Col.text, Col.accent, Col.text)
    end
    titleEntry.NextSend = 0
    local function SendTitle(v)
        v = string.sub(v or "", 1, ARK_AUCTION.Config.TITLE_MAX_LEN or 28)
        net.Start("ArkAuction_SetTitle")
            net.WriteEntity(board)
            net.WriteString(v)
        net.SendToServer()
    end
    titleEntry.OnValueChange = function(_, val)
        titleEntry.Pending = val or ""
    end
    titleEntry.OnEnter = function(s) SendTitle(s:GetValue()) end
    titleEntry.Think = function(s)
        if s.Pending ~= nil and CurTime() >= (s.NextSend or 0) then
            s.NextSend = CurTime() + 0.25
            local v = s.Pending
            s.Pending = nil
            SendTitle(v)
        end
    end

    local hint = vgui.Create("DLabel", content)
    hint:Dock(TOP)
    hint:SetTall(28)
    hint:SetFont("ArkAuction_Body")
    hint:SetTextColor(Col.text_dim)
    hint:SetText("Choisissez un objet de votre inventaire à mettre aux enchères :")

    -- Grille d'objets (scroll)
    local scroll = vgui.Create("DScrollPanel", content)
    scroll:Dock(TOP)
    scroll:SetTall(230)
    scroll:DockMargin(0, 6, 0, 10)
    scroll.Paint = function(_, w, h) draw.RoundedBox(12, 0, 0, w, h, Col.card) end

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:DockMargin(8, 8, 8, 8)
    layout:SetSpaceX(8)
    layout:SetSpaceY(8)

    local cards = {}
    local bag = GetLocalBag()
    local any = false
    for slot, data in pairs(bag) do
        if data and data.item then
            local itemID = data.item
            local cfg = ArkItemConfig and ArkItemConfig[itemID]
            local tradeable = cfg and not cfg.boutique
            if tradeable then
                any = true
                local card = layout:Add("DPanel")
                card:SetSize(96, 108)
                card.Paint = function(s, w, h)
                    local sel = frame.SelSlot == slot
                    draw.RoundedBox(8, 0, 0, w, h, sel and Col.card_sel or (s:IsHovered() and Col.card_hover or Col.panel))
                    if sel then draw.RoundedBox(8, 0, 0, w, 3, Col.accent) end
                    draw.SimpleText((cfg and cfg.name or itemID):sub(1, 12), "ArkAuction_Small", w / 2, h - 20, Col.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    if (data.qty or 1) > 1 then
                        draw.SimpleText("x" .. data.qty, "ArkAuction_Small", w - 8, 8, Col.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                    end
                end
                local ic = ARK_AUCTION.CreateIcon(card, itemID, 72)
                if IsValid(ic) then ic:SetParent(card) ic:SetPos(12, 6) ic:SetMouseInputEnabled(false) end
                local btn = vgui.Create("DButton", card)
                btn:SetText("")
                btn.Paint = function() end
                btn:Dock(FILL)
                btn.DoClick = function()
                    frame.SelSlot = slot
                    frame.SelItem = itemID
                    frame.SelMaxQty = data.qty or 1
                    surface.PlaySound("buttons/button15.wav")
                    if frame.QtyEntry then
                        frame.QtyEntry:SetText("1")
                        frame.QtyEntry:SetEnabled((data.qty or 1) > 1)
                    end
                end
                cards[slot] = card
            end
        end
    end

    if not any then
        local empty = vgui.Create("DLabel", scroll)
        empty:Dock(FILL)
        empty:SetFont("ArkAuction_Body")
        empty:SetTextColor(Col.text_dark)
        empty:SetContentAlignment(5)
        empty:SetText("Aucun objet échangeable dans votre inventaire.")
    end

    -- Paramètres
    local params = vgui.Create("DPanel", content)
    params:Dock(TOP)
    params:SetTall(150)
    params:DockMargin(0, 0, 0, 10)
    params.Paint = function(_, w, h) draw.RoundedBox(12, 0, 0, w, h, Col.card) end

    local grid = vgui.Create("DPanel", params)
    grid:Dock(FILL)
    grid:DockMargin(14, 12, 14, 12)
    grid.Paint = function() end

    local colL = vgui.Create("DPanel", grid) colL:Dock(LEFT) colL:SetWide(frame:GetWide() * 0.31) colL.Paint = function() end
    local colM = vgui.Create("DPanel", grid) colM:Dock(LEFT) colM:SetWide(frame:GetWide() * 0.31) colM:DockMargin(14, 0, 0, 0) colM.Paint = function() end
    local colR = vgui.Create("DPanel", grid) colR:Dock(FILL) colR:DockMargin(14, 0, 0, 0) colR.Paint = function() end

    local _, priceEntry = LabeledEntry(colL, "PRIX DE DÉPART (₽)", ARK_AUCTION.Config.MIN_START_PRICE, true)
    priceEntry:GetParent():Dock(TOP)
    local _, incEntry = LabeledEntry(colM, "INCRÉMENT MIN (₽)", ARK_AUCTION.Config.DEFAULT_INCREMENT, true)
    incEntry:GetParent():Dock(TOP)

    local _, qtyEntry = LabeledEntry(colR, "QUANTITÉ", 1, true)
    qtyEntry:GetParent():Dock(TOP)
    qtyEntry:SetEnabled(false)
    frame.QtyEntry = qtyEntry

    -- Durée (boutons segmentés)
    local durTitle = vgui.Create("DLabel", params)
    durTitle:SetPos(14, 96)
    durTitle:SetSize(200, 18)
    durTitle:SetFont("ArkAuction_Label")
    durTitle:SetTextColor(Col.text_dim)
    durTitle:SetText("DURÉE")

    local durBar = vgui.Create("DPanel", params)
    durBar:SetPos(14, 116)
    durBar:SetSize(frame:GetWide() - 60, 30)
    durBar.Paint = function() end
    for i, d in ipairs(ARK_AUCTION.Config.Durations) do
        local db = vgui.Create("DButton", durBar)
        db:Dock(LEFT)
        db:SetWide(96)
        db:DockMargin(0, 0, 6, 0)
        db:SetText("")
        db.Paint = function(s, w, h)
            local sel = frame.DurIdx == i
            draw.RoundedBox(6, 0, 0, w, h, sel and Col.accent or (s:IsHovered() and Col.card_hover or Col.panel))
            draw.SimpleText(d.label, "ArkAuction_Small", w / 2, h / 2, sel and Color(18, 18, 22) or Col.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        db.DoClick = function() frame.DurIdx = i end
    end

    -- Taille du tableau (redimensionnable à tout moment par l'hôte)
    AddScaleControl(frame, board, content)

    -- Boutons bas
    local start = ThemeButton(content, "DÉMARRER L'ENCHÈRE", Col.success, Color(140, 235, 170))
    start:Dock(TOP)
    start:SetTall(52)
    start.DoClick = function()
        if not frame.SelSlot then ARK_AUCTION.Toast("Sélectionnez d'abord un objet.", false) return end
        local price = math.floor(tonumber(priceEntry:GetValue()) or 0)
        local inc   = math.floor(tonumber(incEntry:GetValue()) or 0)
        local qty   = math.floor(tonumber(qtyEntry:GetValue()) or 1)
        qty = math.Clamp(qty, 1, frame.SelMaxQty or 1)
        if price < ARK_AUCTION.Config.MIN_START_PRICE then ARK_AUCTION.Toast("Prix de départ min : " .. ARK_AUCTION.FormatPrice(ARK_AUCTION.Config.MIN_START_PRICE) .. " ₽", false) return end

        net.Start("ArkAuction_Create")
            net.WriteEntity(board)
            net.WriteUInt(frame.SelSlot, 16)
            net.WriteUInt(qty, 16)
            net.WriteUInt(price, 32)
            net.WriteUInt(frame.DurIdx, 8)
            net.WriteUInt(inc, 32)
        net.SendToServer()
    end

    local remove = vgui.Create("DButton", content)
    remove:Dock(TOP)
    remove:SetTall(34)
    remove:DockMargin(0, 8, 0, 0)
    remove:SetText("")
    remove.Paint = function(s, w, h)
        draw.SimpleText("Retirer ce tableau", "ArkAuction_Small", w / 2, h / 2, s:IsHovered() and Col.danger or Col.text_dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    remove.DoClick = function()
        net.Start("ArkAuction_RemoveBoard")
            net.WriteEntity(board)
        net.SendToServer()
        if IsValid(frame) then frame:Close() end
    end
end

-- ── Fabrique de panel ──────────────────────────────────────────

function ARK_AUCTION.OpenPanel(board)
    if not IsValid(board) then return end
    if IsValid(ARK_AUCTION.Panel) then ARK_AUCTION.Panel:Remove() end

    local S = ARK_AUCTION.FontScale or 1
    local W = math.min(ScrW() * 0.5, math.Round(760 * S))
    local H = math.min(ScrH() * 0.85, math.Round(820 * S))

    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.15, 0)
    frame.Board = board
    frame.LastState = -1

    ARK_AUCTION.Panel = frame

    frame.Paint = function(_, w, h)
        draw.RoundedBox(16, 0, 0, w, h, Col.bg)
        draw.RoundedBox(16, 0, 0, w, 64, Col.panel)
        draw.SimpleText("HÔTEL DES VENTES", "ArkAuction_Title", 24, 20, Col.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local owner = board:GetOwnerName()
        if owner ~= "" then
            draw.SimpleText("Tableau de " .. owner, "ArkAuction_Small", 24, 44, Col.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        -- Pilule ryōs
        local m = ARK_AUCTION.FormatPrice(Money()) .. " ₽"
        surface.SetFont("ArkAuction_Sub")
        local tw = surface.GetTextSize(m)
        draw.RoundedBox(8, w - tw - 74, 16, tw + 34, 32, Col.card)
        draw.SimpleText(m, "ArkAuction_Sub", w - 50, 32, Col.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", frame)
    close:SetSize(34, 34)
    close:SetPos(W - 44, 15)
    close:SetText("")
    close.Paint = function(s, w, h)
        draw.SimpleText("✕", "ArkAuction_Sub", w / 2, h / 2, s:IsHovered() and Col.danger or Col.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() frame:Close() end

    local body = vgui.Create("DPanel", frame)
    body:SetPos(20, 76)
    body:SetSize(W - 40, H - 96)
    body.Paint = function() end
    frame.Body = body

    frame.Rebuild = function()
        body:Clear()
        frame.BidEntry = nil
        frame.QtyEntry = nil

        local content = vgui.Create("DScrollPanel", body)
        content:Dock(FILL)
        content.Paint = function() end
        -- padding wrapper via inner dock margins on children

        local state = board:GetState()
        local isOwner = tostring(ARK_AUCTION.LocalCharID()) == board:GetBoardOwner()

        if state == ARK_AUCTION.STATE_LIVE or state == ARK_AUCTION.STATE_REGISTER then
            BuildBidView(frame, board, content)
        elseif state == ARK_AUCTION.STATE_IDLE and isOwner then
            BuildStageView(frame, board, content)
        elseif state == ARK_AUCTION.STATE_IDLE then
            local lbl = vgui.Create("DLabel", content)
            lbl:Dock(FILL)
            lbl:SetFont("ArkAuction_Sub")
            lbl:SetTextColor(Col.text_dim)
            lbl:SetContentAlignment(5)
            lbl:SetText("Aucune enchère en cours sur ce tableau.")
        else -- RESULT
            local lbl = vgui.Create("DLabel", content)
            lbl:Dock(FILL)
            lbl:SetFont("ArkAuction_Sub")
            lbl:SetTextColor(Col.text_dim)
            lbl:SetContentAlignment(5)
            lbl:SetText("Enchère terminée — voir le tableau.")
        end
    end

    frame.LastState = board:GetState()
    frame:Rebuild()

    frame.Think = function()
        if not IsValid(board) then frame:Close() return end
        local lp = LocalPlayer()
        if not IsValid(lp) then frame:Close() return end
        -- Un inscrit peut ouvrir le montant précis à distance (paddle) : on
        -- ferme seulement au-delà de la portée de mise, sinon près du tableau.
        local closeDist = ARK_AUCTION.MyPaddles and ARK_AUCTION.MyPaddles[board]
            and (ARK_AUCTION.Config.BID_MAX_DISTANCE or 4500)
            or ((ARK_AUCTION.Config.USE_DISTANCE or 200) + 80)
        if board:GetPos():DistToSqr(lp:GetPos()) > closeDist * closeDist then frame:Close() return end

        if board:GetState() ~= frame.LastState then
            frame.LastState = board:GetState()
            frame:Rebuild()
        end
    end

    frame.OnRemove = function()
        if ARK_AUCTION.Panel == frame then ARK_AUCTION.Panel = nil end
    end
end

-- Rafraîchit la vue live (nouvelle mise). Les labels lisent déjà les
-- NetworkVars en Paint ; on ne reconstruit que si nécessaire.
function ARK_AUCTION.RefreshPanel(board)
    local frame = ARK_AUCTION.Panel
    if not IsValid(frame) or frame.Board ~= board then return end
    -- Le feed et les montants sont peints en live ; rien à reconstruire.
    -- On réaligne juste le champ de mise si l'utilisateur n'a pas édité.
    if IsValid(frame.BidEntry) and not frame.BidEntry.UserEdited then
        frame.BidEntry:SetText(tostring(NextMinBid(board)))
    end
end

