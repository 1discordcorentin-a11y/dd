-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_panels.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Panneaux du jalon M2a : règles (touche R), choix de la promotion, abandon avec confirmation (touche E), nulle proposée par l'adversaire.
-- Tous passent par ARK_UI (fenêtre, dialogue, bouton, pile d'ÉCHAP du serveur). Sans ARK_UI : aucun panneau (jamais de ChatPrint,
-- jamais de menu maison) ; le banc monte l'ARK_UI du dépôt du serveur en lecture seule.
-- Le client n'envoie que des intentions : le choix de promotion ne fait qu'ajouter le code de la pièce au message de coup.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local ST = ArkChess.STATE
local NET = ArkChess.NET

local P = K.Panels or {}
K.Panels = P
P.open = P.open or {}

-- ARK_UI complet ? (fenêtre, dialogue, bouton, zone défilante, découpe de texte)
local function UI()
    local u = ARK_UI
    if u and u.Frame and u.Dialog and u.Confirm and u.Button and u.Scroll and u.Wrap and u.F and u.S then return u end
    return nil
end

function P.HasUI() return UI() ~= nil end

-- Un panneau du système est-il ouvert ? (les clics et la souris ne vont alors qu'à lui)
function P.AnyOpen()
    for name, p in pairs(P.open) do
        if IsValid(p) then return true end
        P.open[name] = nil
    end
    return false
end

-- Fermeture par le système (état de la partie changé, fin de session) : AUCUNE réponse n'est envoyée (P.silent), même si le panneau
-- appelle son « annuler » en se fermant.
function P.Close(name)
    local p = P.open[name]
    P.open[name] = nil
    if IsValid(p) then
        P.silent = true
        if p.Cancel then p:Cancel() elseif p.Close then p:Close() else p:Remove() end
        P.silent = false
    end
end

function P.CloseAll()
    local names = {}
    for name in pairs(P.open) do names[#names + 1] = name end
    for _, name in ipairs(names) do P.Close(name) end
end

-- ---------------------------------------------------------------------------
-- Règles (touche R) : sections de C.Text.Rules, texte coupé à la largeur de la fenêtre, zone défilante
-- ---------------------------------------------------------------------------
function P.ToggleRules()
    local U = UI()
    if not U then return false end
    if IsValid(P.open.rules) then
        P.Close("rules")
        return true
    end
    local f = U.Frame({ title = C.Text.RulesTitle, sub = C.Text.RulesSub, w = 1240, h = 860, accent = U.GOLD,
        onClose = function() P.open.rules = nil end })
    if not IsValid(f) then return false end
    P.open.rules = f
    local scroll = U.Scroll(f.Body)
    scroll:Dock(FILL)
    local bodyW = f.Body:GetWide() - U.S(24)
    -- texte plus grand que le texte courant d'ARK_UI (même police, taille de la configuration, à l'échelle de l'écran)
    local ech = U.S(100) / 100
    if P.rulesFontScale ~= ech then
        P.rulesFontScale = ech
        surface.CreateFont("ArkChess_RulesT", { font = "Chinese Rocks Rg", size = U.S(C.View.RulesFont.title), weight = 500, antialias = true, extended = true })
        surface.CreateFont("ArkChess_RulesB", { font = "Poppins", size = U.S(C.View.RulesFont.body), weight = 500, antialias = true, extended = true })
    end
    local fontT, fontB = "ArkChess_RulesT", "ArkChess_RulesB"
    surface.SetFont(fontB)
    local _, lh = surface.GetTextSize("A")
    lh = lh + U.S(6)
    local items, y = {}, 0
    for _, sec in ipairs(C.Text.Rules) do
        items[#items + 1] = { title = sec.title, y = y }
        y = y + U.S(46)
        for _, para in ipairs(sec.lines) do
            local lines = U.Wrap(para, fontB, bodyW - U.S(28))
            items[#items + 1] = { lines = lines, y = y }
            y = y + #lines * lh + U.S(8)
        end
        y = y + U.S(14)
    end
    local canvas = vgui.Create("DPanel", scroll)
    canvas:SetSize(bodyW, y)
    local padX = U.S(26)
    canvas.Paint = function()
        for i = 1, #items do
            local it = items[i]
            if it.title then
                draw.SimpleText(it.title, fontT, 0, it.y, U.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            else
                for j = 1, #it.lines do
                    draw.SimpleText(it.lines[j], fontB, padX, it.y + (j - 1) * lh, U.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end
    end
    scroll:AddItem(canvas)
    return true
end

-- ---------------------------------------------------------------------------
-- Promotion : un bouton par pièce légale (1 dame, 2 tour, 3 fou, 4 cavalier)
-- ---------------------------------------------------------------------------
function P.AskPromotion(from, to, codes)
    local U = UI()
    if not U or not codes or #codes == 0 then return false end
    P.Close("promotion")
    local buttons = {}
    for _, code in ipairs(codes) do
        buttons[#buttons + 1] = {
            label = C.Text.PromotionNames[code] or "?",
            style = (code == C.View.PromotionDefault) and "primary" or "ghost",
            onClick = function()
                P.open.promotion = nil
                K.SendMove(from, to, code)
                local S = K.Session
                if S then S.sentAt = CurTime() S.selected = nil end
            end,
        }
    end
    P.open.promotion = U.Dialog({ title = C.Text.PromotionTitle, text = C.Text.PromotionText, w = 640, accent = U.GOLD, buttons = buttons,
        onCancel = function() P.open.promotion = nil end })
    return IsValid(P.open.promotion)
end

-- ---------------------------------------------------------------------------
-- Abandon (touche E) : confirmation obligatoire
-- ---------------------------------------------------------------------------
function P.ConfirmResign()
    local S = K.Session
    if not S or S.state ~= ST.PLAYING then return false end
    local U = UI()
    if not U then return false end
    if IsValid(P.open.resign) then return true end
    P.open.resign = U.Confirm({ title = C.Text.ResignTitle, text = C.Text.ResignText, danger = true,
        confirm = C.Text.ResignConfirm, cancel = C.Text.ResignCancel,
        onConfirm = function() P.open.resign = nil K.SendSimple(NET.Resign) end,
        onCancel = function() P.open.resign = nil end })
    return IsValid(P.open.resign)
end

-- Classement (touche T) : demandé au serveur, affiché dans un panneau ARK_UI
function P.RequestTop()
    if P.topAskedAt and CurTime() - P.topAskedAt < C.Elo.TopCooldown then return false end
    P.topAskedAt = CurTime()
    K.SendSimple(NET.Top)
    return true
end

function P.ShowTop(rows)
    local U = UI()
    if not U then return false end
    P.Close("top")
    local f = U.Frame({ title = C.Text.TopTitle, sub = C.Text.TopSub, w = 720, h = 620, accent = U.GOLD, onClose = function() P.open.top = nil end })
    if not IsValid(f) then return false end
    P.open.top = f
    local canvas = vgui.Create("DPanel", f.Body)
    canvas:Dock(FILL)
    local fontB, fontN = U.F("Body"), U.F("Num")
    canvas.Paint = function(_, w, h)
        if #rows == 0 then
            draw.SimpleText(C.Text.TopEmpty, fontB, w * 0.5, U.S(40), U.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            return
        end
        local lh = U.S(44)
        for i, r in ipairs(rows) do
            local y = U.S(12) + (i - 1) * lh
            local col = (i == 1) and U.GOLD or U.TEXT
            draw.SimpleText(string.format(C.Text.TopRow, i, r.name), fontB, U.S(24), y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(string.format(r.games == 1 and C.Text.TopGame1 or C.Text.TopGames, r.games), fontB, w - U.S(150), y, U.TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText(tostring(r.elo), fontN, w - U.S(24), y - U.S(4), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
    return true
end

net.Receive(NET.Top, function()
    local n = net.ReadUInt(6)
    local rows = {}
    for i = 1, n do rows[i] = { name = net.ReadString(), elo = net.ReadUInt(16), games = net.ReadUInt(16) } end
    P.lastTop = rows
    P.ShowTop(rows)
end)

-- Nulle (touche N) : on envoie l'intention ; le serveur répond par un message court
function P.OfferDraw()
    local S = K.Session
    if not S or S.state ~= ST.PLAYING or not S.hasMatch then return false end
    if S.drawOfferSentAt and CurTime() - S.drawOfferSentAt < 2 then return false end
    S.drawOfferSentAt = CurTime()
    K.SendSimple(NET.DrawOffer)
    return true
end

-- Nulle proposée PAR l'adversaire : accepter ou refuser
function P.DrawOffered()
    local U = UI()
    if not U then return false end
    P.Close("drawoffer")
    P.open.drawoffer = U.Confirm({ title = C.Text.DrawOfferTitle, text = C.Text.DrawOfferText,
        confirm = C.Text.DrawAccept, cancel = C.Text.DrawRefuse,
        onConfirm = function() P.open.drawoffer = nil K.SendAnswer(ArkChess.ANSWER.Draw, true) end,
        onCancel = function() P.open.drawoffer = nil if not P.silent then K.SendAnswer(ArkChess.ANSWER.Draw, false) end end })
    return IsValid(P.open.drawoffer)
end

-- ---------------------------------------------------------------------------
-- Ménage : un panneau n'a plus de raison d'être quand l'état de la partie a changé
-- ---------------------------------------------------------------------------
local ID = "ArkChess_Panels"

local function think()
    local S = K.Session
    if not S then
        P.CloseAll()
        return
    end
    if S.state ~= ST.PLAYING then
        P.Close("resign")
        P.Close("promotion")
        P.Close("drawoffer")
    else
        if not K.MyTurn() then P.Close("promotion") end
        if S.drawPending == 0 and IsValid(P.open.drawoffer) and S.drawOfferedAt and CurTime() - S.drawOfferedAt > 1 then P.Close("drawoffer") end
    end
end

function P.Start()
    hook.Add("Think", ID, think)
end

function P.Stop()
    hook.Remove("Think", ID)
    P.CloseAll()
end

