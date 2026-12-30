-- oink.industries
-- lua source: addons/ark_auction/lua/ark_auction/cl_auction_net.lua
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

ARK_AUCTION = ARK_AUCTION or {}
ARK_AUCTION.Feed      = ARK_AUCTION.Feed or {}      -- [entIndex] = { {name, amount, t}, ... }
ARK_AUCTION.Toasts    = ARK_AUCTION.Toasts or {}
ARK_AUCTION.MyPaddles = ARK_AUCTION.MyPaddles or {} -- [board] = true si inscrit

local MAX_FEED = 6

-- ── Toasts client (retour de mise) ─────────────────────────────

function ARK_AUCTION.Toast(msg, ok)
    table.insert(ARK_AUCTION.Toasts, 1, {
        msg  = msg or "",
        ok   = ok and true or false,
        born = CurTime(),
        life = 4.5,
    })
    for i = #ARK_AUCTION.Toasts, 6, -1 do
        ARK_AUCTION.Toasts[i] = nil
    end
end

-- ── Réception réseau ───────────────────────────────────────────

-- E sur le tableau : l'hôte ouvre le panneau ; sinon on s'inscrit (phase
-- inscription) ou on ouvre le paddle (mises).
net.Receive("ArkAuction_OpenUI", function()
    local board = net.ReadEntity()
    if not IsValid(board) then return end

    local isOwner = tostring(ARK_AUCTION.LocalCharID()) == board:GetBoardOwner()
    local state = board:GetState()

    if isOwner then
        if ARK_AUCTION.OpenPanel then ARK_AUCTION.OpenPanel(board) end
        return
    end

    if state == ARK_AUCTION.STATE_REGISTER then
        net.Start("ArkAuction_Register")
            net.WriteEntity(board)
        net.SendToServer()
    elseif state == ARK_AUCTION.STATE_LIVE then
        if ARK_AUCTION.MyPaddles[board] then
            ARK_AUCTION.Toast("Vous êtes déjà inscrit (paddle actif).", true)
        else
            ARK_AUCTION.Toast("Inscriptions fermées pour cette enchère.", false)
        end
    else
        ARK_AUCTION.Toast("Aucune enchère en cours.", false)
    end
end)

net.Receive("ArkAuction_Registered", function()
    local board = net.ReadEntity()
    local reg   = net.ReadBool()
    if not IsValid(board) then return end
    ARK_AUCTION.MyPaddles[board] = reg or nil
    if reg then
        ARK_AUCTION.Toast("Inscrit à l'enchère — paddle activé.", true)
        surface.PlaySound("buttons/button14.wav")
    end
end)

net.Receive("ArkAuction_Participants", function()
    local board = net.ReadEntity()
    local n = net.ReadUInt(8)
    local list = {}
    for i = 1, n do
        local sid  = net.ReadString()
        local name = net.ReadString()
        list[i] = { sid = sid, name = name }
    end
    if IsValid(board) then board.Participants = list end
end)

net.Receive("ArkAuction_Response", function()
    local ok  = net.ReadBool()
    local msg = net.ReadString()
    ARK_AUCTION.Toast(msg, ok)
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
end)

net.Receive("ArkAuction_BidFeed", function()
    local board  = net.ReadEntity()
    local name   = net.ReadString()
    local amount = net.ReadUInt(32)
    if not IsValid(board) then return end

    local idx = board:EntIndex()
    ARK_AUCTION.Feed[idx] = ARK_AUCTION.Feed[idx] or {}
    table.insert(ARK_AUCTION.Feed[idx], 1, { name = name, amount = amount, t = CurTime() })
    for i = #ARK_AUCTION.Feed[idx], MAX_FEED + 1, -1 do
        ARK_AUCTION.Feed[idx][i] = nil
    end

    if board.PulseBid then board:PulseBid() end
    surface.PlaySound("buttons/button15.wav")

    -- Flash du paddle si on est inscrit à ce tableau.
    if ARK_AUCTION.MyPaddles[board] then
        ARK_AUCTION.PaddleFlash = ARK_AUCTION.PaddleFlash or {}
        ARK_AUCTION.PaddleFlash[board] = CurTime() + 0.55
    end

    if ARK_AUCTION.RefreshPanel then ARK_AUCTION.RefreshPanel(board) end
end)

net.Receive("ArkAuction_Settled", function()
    local board  = net.ReadEntity()
    local winner = net.ReadString()
    local amount = net.ReadUInt(32)
    local sold   = net.ReadBool()
    if not IsValid(board) then return end

    if sold then
        ARK_AUCTION.Toast(winner .. " remporte l'enchère — " .. ARK_AUCTION.FormatPrice(amount) .. " ₽", true)
        surface.PlaySound("buttons/button3.wav")
    end
    ARK_AUCTION.Feed[board:EntIndex()] = nil

    if board.PulseBid then board:PulseBid() end
end)

-- ── HUD : prompt quand on regarde un tableau ───────────────────

local _aimBoard = NULL
local _nextBoardScan = 0
-- Sans tableau sur la map (presque toujours), le balayage s'arrete ; la creation d'un tableau chez ce client
-- (ENT:Initialize du tableau) le relance.
ARK_AUCTION._tableauxPossibles = true

hook.Add("HUDPaint", "ArkAuction_LookPrompt", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if IsValid(ARK_AUCTION.Panel) then return end  -- panel ouvert : pas de prompt

    -- Cherche le tableau visé (visée angulaire, pas l'eye-trace : la boîte de
    -- collision serveur n'est pas la hull cliente). Le FindByClass est
    -- throttle a 0.1s ; entre deux scans on ne re-teste que le board cache.
    local board = _aimBoard
    if IsValid(board) and ARK_AUCTION.IsAimingAt(board) then
        -- toujours vise : rien a rescanner
    elseif CurTime() >= _nextBoardScan then
        _nextBoardScan = CurTime() + 0.1
        board = NULL
        if ARK_AUCTION._tableauxPossibles then
            local tableaux = ents.FindByClass("ark_auction_board")
            for _, e in ipairs(tableaux) do
                if ARK_AUCTION.IsAimingAt(e) then board = e break end
            end
            if tableaux[1] == nil then ARK_AUCTION._tableauxPossibles = false end
        end
        _aimBoard = board
    else
        board = NULL
        _aimBoard = NULL
    end
    if not IsValid(board) then return end

    local state = board:GetState()
    local isOwner = tostring(ARK_AUCTION.LocalCharID()) == board:GetBoardOwner()

    local line1, line2, col
    if state == ARK_AUCTION.STATE_LIVE then
        local rem = math.max(0, (board:GetEndsAt() or 0) - CurTime())
        local cfg = ArkItemConfig and ArkItemConfig[board:GetItemID()]
        line1 = "[E] Enchérir  •  " .. ((cfg and cfg.name) or board:GetItemID())
        line2 = "Mise : " .. ARK_AUCTION.FormatPrice(board:GetCurrentBid()) .. " ₽   —   Temps : " .. ARK_AUCTION.FormatClock(rem)
        col = ARK_AUCTION.Col.accent
    elseif state == ARK_AUCTION.STATE_RESULT then
        line1 = "Enchère terminée"
        line2 = "Résultats affichés sur le tableau"
        col = ARK_AUCTION.Col.text_dim
    else
        if isOwner then
            line1 = "[E] Mettre un objet aux enchères"
            line2 = "Votre tableau d'enchères"
            col = ARK_AUCTION.Col.accent
        else
            line1 = "Tableau d'enchères"
            line2 = "Hôte : " .. (board:GetOwnerName() ~= "" and board:GetOwnerName() or "—") .. "  •  en attente"
            col = ARK_AUCTION.Col.text_dim
        end
    end

    local cx = ScrW() * 0.5
    local cy = ScrH() * 0.82
    surface.SetFont("ArkAuction_Sub")
    local tw = surface.GetTextSize(line1)
    surface.SetFont("ArkAuction_Body")
    local tw2 = surface.GetTextSize(line2 or "")
    local w = math.max(tw, tw2) + 60
    local h = 76

    draw.RoundedBox(12, cx - w / 2, cy - h / 2, w, h, ARK_AUCTION.Col.bg)
    draw.RoundedBox(12, cx - w / 2, cy - h / 2, 5, h, col)
    draw.SimpleText(line1, "ArkAuction_Sub", cx, cy - 14, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(line2 or "", "ArkAuction_Body", cx, cy + 16, ARK_AUCTION.Col.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ── HUD : toasts ───────────────────────────────────────────────

hook.Add("HUDPaint", "ArkAuction_Toasts", function()
    local now = CurTime()
    local x = ScrW() - 30
    local y = ScrH() * 0.30

    for i = #ARK_AUCTION.Toasts, 1, -1 do
        local t = ARK_AUCTION.Toasts[i]
        local age = now - t.born
        if age > t.life then
            table.remove(ARK_AUCTION.Toasts, i)
        else
            local a = 255
            if age < 0.25 then a = (age / 0.25) * 255
            elseif age > t.life - 0.6 then a = ((t.life - age) / 0.6) * 255 end
            a = math.Clamp(a, 0, 255)

            surface.SetFont("ArkAuction_Body")
            local tw = surface.GetTextSize(t.msg)
            local w = tw + 54
            local h = 46
            local bx, by = x - w, y + (i - 1) * (h + 8)

            local col = t.ok and ARK_AUCTION.Col.success or ARK_AUCTION.Col.danger
            draw.RoundedBox(10, bx, by, w, h, Color(12, 14, 18, a * 0.94))
            draw.RoundedBox(10, bx, by, 5, h, Color(col.r, col.g, col.b, a))
            draw.SimpleText(t.msg, "ArkAuction_Body", bx + 18, by + h / 2, Color(248, 250, 252, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end)

-- ── Paddle : HUD persistant pour les inscrits ──────────────────

local Col = ARK_AUCTION.Col

-- Nettoie les inscriptions terminées et renvoie le tableau actif (REGISTER/LIVE).
local function ActivePaddleBoard()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end
    local best, bestD
    for board in pairs(ARK_AUCTION.MyPaddles) do
        if not IsValid(board) then
            ARK_AUCTION.MyPaddles[board] = nil
        else
            local s = board:GetState()
            if s == ARK_AUCTION.STATE_IDLE or s == ARK_AUCTION.STATE_RESULT then
                ARK_AUCTION.MyPaddles[board] = nil   -- enchère finie
            elseif s == ARK_AUCTION.STATE_LIVE or s == ARK_AUCTION.STATE_REGISTER then
                local d = board:GetPos():DistToSqr(lp:GetPos())
                if not bestD or d < bestD then best, bestD = board, d end
            end
        end
    end
    return best
end

local function NextMin(board)
    if (board:GetBidCount() or 0) > 0 then
        return board:GetCurrentBid() + board:GetMinIncrement()
    end
    return board:GetStartPrice()
end

hook.Add("HUDPaint", "ArkAuction_Paddle", function()
    if not (ARK_AUCTION.Config.PADDLE_ENABLED ~= false) then return end
    if IsValid(ARK_AUCTION.Panel) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end

    local board = ActivePaddleBoard()
    if not IsValid(board) then return end

    local live = board:GetState() == ARK_AUCTION.STATE_LIVE

    -- Désinscription auto UNIQUEMENT pendant les mises, et si vraiment très loin
    -- (pendant les inscriptions on ne désinscrit jamais pour distance).
    if live then
        local maxD = ARK_AUCTION.Config.BID_MAX_DISTANCE or 4500
        if board:GetPos():DistToSqr(lp:GetPos()) > maxD * maxD then
            net.Start("ArkAuction_Unregister") net.WriteEntity(board) net.SendToServer()
            ARK_AUCTION.MyPaddles[board] = nil
            return
        end
    end
    local itemID = board:GetItemID()
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local name = (cfg and cfg.name) or itemID
    local rem = math.max(0, (board:GetEndsAt() or 0) - CurTime())

    local pw, ph = 640, live and 172 or 96
    local px, py = ScrW() / 2 - pw / 2, ScrH() - ph - 46

    local flash = (ARK_AUCTION.PaddleFlash and ARK_AUCTION.PaddleFlash[board] or 0) > CurTime()
    draw.RoundedBox(16, px - 4, py - 4, pw + 8, ph + 8, flash and Col.accent or Col.border)
    draw.RoundedBox(16, px, py, pw, ph, Col.bg)

    if not live then
        -- Phase inscription : on attend l'ouverture des mises.
        draw.SimpleText("✔ INSCRIT — " .. name, "ArkAuction_Sub", px + 20, py + 20, Col.success, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Ouverture des mises dans " .. ARK_AUCTION.FormatClock(rem), "ArkAuction_Body", px + 20, py + 56, Col.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("[X] Quitter", "ArkAuction_Small", px + pw - 20, py + 60, Col.text_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        return
    end

    local cur = board:GetCurrentBid()
    local nextMin = NextMin(board)
    local money = lp:GetNWInt("CharacterMoney", 0)
    local canBid = money >= nextMin
    local leading = (board:GetTopBidderCID() == ARK_AUCTION.LocalCharID()) and (board:GetBidCount() or 0) > 0
    local urgent = rem <= (ARK_AUCTION.Config.ANTI_SNIPE_WINDOW or 12)

    draw.SimpleText(name, "ArkAuction_Sub", px + 20, py + 16, Col.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(ARK_AUCTION.FormatClock(rem), "ArkAuction_Sub", px + pw - 20, py + 16, urgent and Col.danger or Col.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    draw.SimpleText("Mise : " .. ARK_AUCTION.FormatPrice(cur) .. " ₽", "ArkAuction_Body", px + 20, py + 58, Col.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if leading then
        draw.SimpleText("★ VOUS MENEZ", "ArkAuction_Body", px + pw - 20, py + 58, Col.success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    else
        local ld = board:GetTopBidderName()
        draw.SimpleText("Meneur : " .. (ld ~= "" and ld or "—"), "ArkAuction_Body", px + pw - 20, py + 58, Col.text_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local bidTxt = canBid and ("[R]  Miser " .. ARK_AUCTION.FormatPrice(nextMin) .. " ₽")
        or ("Fonds insuffisants (" .. ARK_AUCTION.FormatPrice(nextMin) .. " ₽)")
    draw.RoundedBox(10, px + 20, py + ph - 66, pw - 40, 42, canBid and Col.accent_dim or Col.card)
    draw.SimpleText(bidTxt, "ArkAuction_Button", px + pw / 2, py + ph - 45, canBid and Col.accent or Col.text_dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("[F] Montant précis    •    [X] Quitter    •    Solde : " .. ARK_AUCTION.FormatPrice(money) .. " ₽", "ArkAuction_Small", px + pw / 2, py + ph - 14, Col.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ── Raccourcis paddle ──────────────────────────────────────────

hook.Add("PlayerButtonDown", "ArkAuction_PaddleKeys", function(ply, btn)
    if ply ~= LocalPlayer() then return end
    if IsValid(ARK_AUCTION.Panel) then return end
    if vgui.CursorVisible() then return end

    local board = ActivePaddleBoard()
    if not IsValid(board) then return end

    local c = ARK_AUCTION.Config
    if btn == (c.BID_KEY or KEY_R) then
        if board:GetState() ~= ARK_AUCTION.STATE_LIVE then return end
        local nextMin = NextMin(board)
        net.Start("ArkAuction_PlaceBid")
            net.WriteEntity(board)
            net.WriteUInt(nextMin, 32)
        net.SendToServer()
    elseif btn == (c.CUSTOM_KEY or KEY_F) then
        if board:GetState() == ARK_AUCTION.STATE_LIVE and ARK_AUCTION.OpenPanel then
            ARK_AUCTION.OpenPanel(board)
        end
    elseif btn == (c.QUIT_KEY or KEY_X) then
        net.Start("ArkAuction_Unregister")
            net.WriteEntity(board)
        net.SendToServer()
        ARK_AUCTION.MyPaddles[board] = nil
    end
end)

-- ── Interaction E basée sur la visée ───────────────────────────
-- Le +use moteur ne porte qu'à ~72u : on gère E nous-mêmes à la distance du
-- prompt (visée), et on supprime le +use par défaut quand on vise un tableau.
hook.Add("PlayerBindPress", "ArkAuction_UseInteract", function(ply, bind, pressed)
    if not pressed then return end
    if bind ~= "+use" then return end
    if IsValid(ARK_AUCTION.Panel) then return end
    if vgui.CursorVisible() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local best, bestD
    for _, e in ipairs(ents.FindByClass("ark_auction_board")) do
        if ARK_AUCTION.IsAimingAt(e) then
            local d = e:GetPos():DistToSqr(lp:GetPos())
            if not bestD or d < bestD then best, bestD = e, d end
        end
    end
    if not IsValid(best) then return end

    net.Start("ArkAuction_Interact")
        net.WriteEntity(best)
    net.SendToServer()
    return true   -- supprime le +use par défaut (évite double-déclenchement)
end)

