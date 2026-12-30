-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_net.lua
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

-- Réseau côté client : état de la partie reçu du serveur, session (assis à une table), envoi des intentions.
-- Le client ne décide JAMAIS d'un coup : il envoie « de, vers, promotion » et affiche ce que le serveur renvoie.
-- Les coups légaux reçus ne servent qu'à surligner ; le serveur recalcule tout à la réception.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local NET = ArkChess.NET
local ST = ArkChess.STATE

K.Session = K.Session or nil

-- Durée de l'image en secondes, comptée sur l'horloge du jeu (CurTime) : la même qu'avec FrameTime() en jeu normal, mais juste aussi quand le moteur avance à pas
-- fixe (captures du banc : l'image réelle dure plus longtemps que le pas de jeu, et les mouvements allaient alors trop vite). Plusieurs appels dans la même
-- image donnent la même valeur ; jeu en pause : 0.
local dtT, dtF, dtV = nil, nil, 0.016
function K.Dt()
    local f = FrameNumber and FrameNumber() or nil
    if f ~= nil and f == dtF then return dtV end
    local now = CurTime()
    dtV = dtT and math.Clamp(now - dtT, 0, 0.1) or 0.016
    dtT, dtF = now, f
    return dtV
end

function K.GetTable()
    local S = K.Session
    if not S then return NULL end
    local ent = Entity(S.entIdx)
    if IsValid(ent) and ent:GetClass() == C.Table.Class then return ent end
    return NULL
end

-- côté du joueur local : 0 inconnu, 1 blancs, 2 noirs
function K.MySide()
    local S = K.Session
    if not S or S.whiteSeat == 0 then return 0 end
    return (S.whiteSeat == S.seat) and 1 or 2
end

function K.MyTurn()
    local S = K.Session
    return S ~= nil and S.state == ST.PLAYING and S.hasMatch and S.turn == K.MySide() and K.MySide() ~= 0
end

-- Temps restant estimé pour le camp au trait (secondes). L'affichage ne décide de rien.
function K.Remaining()
    local S = K.Session
    if not S or S.state ~= ST.PLAYING or not S.hasMatch then return 0 end
    return math.max(0, S.remaining - (CurTime() - S.recvAt))
end

function K.Toast(text)
    K.Toasts = K.Toasts or {}
    K.Toasts[#K.Toasts + 1] = { text = text, t = CurTime() }
    while #K.Toasts > 3 do table.remove(K.Toasts, 1) end
end

-- ---------------------------------------------------------------------------
-- Session : débute à la première réception, finit quand le serveur le dit
-- ---------------------------------------------------------------------------
function K.BeginSession(S)
    K.Session = S
    if K.View and K.View.Start then K.View.Start() end
    if K.UI and K.UI.Start then K.UI.Start() end
end

function K.EndSession()
    if not K.Session then return end
    if K.View and K.View.Stop then K.View.Stop() end
    if K.UI and K.UI.Stop then K.UI.Stop() end
    if K.Board and K.Board.ClearSession then K.Board.ClearSession() end
    K.Session = nil
end

net.Receive(NET.State, function()
    local entIdx = net.ReadUInt(13)
    if entIdx == 0 then
        K.EndSession()
        return
    end
    local p1, p2 = net.ReadUInt(8), net.ReadUInt(8)
    local lp = LocalPlayer()
    local me = IsValid(lp) and lp:EntIndex() or -1
    local seat = (p1 == me and 1) or (p2 == me and 2) or 0
    local st = {
        entIdx = entIdx, seat = seat, p1 = p1, p2 = p2,
        state = net.ReadUInt(3), whiteSeat = net.ReadUInt(2), recvAt = CurTime(),
    }
    st.hasMatch = net.ReadBool()
    if st.hasMatch then
        st.board = ArkChess.UnpackBoard(net.ReadData(32))
        st.turn = net.ReadUInt(2)
        st.castle = net.ReadUInt(4)
        st.ep = net.ReadUInt(7) - 1
        st.half = net.ReadUInt(8)
        st.full = net.ReadUInt(9)
        st.check = net.ReadBool()
        st.remaining = net.ReadFloat()
        st.lastFrom = net.ReadUInt(7) - 1
        st.lastTo = net.ReadUInt(7) - 1
        st.moveCount = net.ReadUInt(10)
        st.result = net.ReadUInt(4)
        st.winner = net.ReadUInt(2)
        st.drawPending = net.ReadUInt(2)
    else
        st.remaining = 0
        st.turn = 0
        st.moveCount = 0
        st.lastFrom, st.lastTo = -1, -1
        st.result, st.winner, st.drawPending = 0, 0, 0
    end
    st.moveTime = net.ReadFloat()
    st.name1, st.name2 = net.ReadString(), net.ReadString()
    if seat == 0 then return end
    local old = K.Session
    if old and old.entIdx == entIdx then
        st.legal = old.legal
        st.selected = old.selected
        st.hover = old.hover
        st.sentAt = old.sentAt
        st.eventText = old.eventText
        -- le trait a changé ou la partie est finie : on oublie le choix et les coups
        if st.turn ~= old.turn or st.state ~= old.state or st.moveCount ~= old.moveCount then
            st.legal = nil
            st.selected = nil
            st.sentAt = nil
        end
        if st.state ~= ST.OVER and old.state == ST.OVER then st.eventText = nil end
        K.Session = st
        if K.View and K.View.OnState then K.View.OnState(old, st) end
    else
        K.BeginSession(st)
        if K.View and K.View.OnState then K.View.OnState(nil, st) end
    end
end)

-- Coups légaux du joueur au trait : K.Session.legal[de] = { { vers, promotion }, ... }
net.Receive(NET.Moves, function()
    local S = K.Session
    local n = net.ReadUInt(8)
    local legal = {}
    for _ = 1, n do
        local from, to, promo = net.ReadUInt(6), net.ReadUInt(6), net.ReadUInt(3)
        local list = legal[from]
        if not list then list = {} legal[from] = list end
        list[#list + 1] = { to, promo }
    end
    if S then
        S.legal = legal
        S.legalAt = CurTime()
        S.sentAt = nil
    end
end)

local ERR_TEXT = {
    [1] = "Cette case ne porte pas l'une de vos pièces.", [2] = "Coup refusé.", [3] = "Choisissez la pièce de promotion.",
    [4] = "Coup refusé.", [5] = "Ce n'est pas votre tour.", [6] = "Pas de partie en cours.", [8] = "Temps écoulé.",
    [9] = "La partie est terminée.", [11] = "Coup refusé.",
}

net.Receive(NET.Event, function()
    local kind = net.ReadUInt(4)
    local S = K.Session
    local E = ArkChess.EVENT
    if kind == E.Move then
        local from, to, promo = net.ReadUInt(6), net.ReadUInt(6), net.ReadUInt(3)
        local piece, captured = net.ReadUInt(3), net.ReadUInt(3)
        local special = net.ReadUInt(2)
        local check, mate = net.ReadBool(), net.ReadBool()
        local san = net.ReadString()
        if S then S.lastSan = san end
        -- le son part quand la piece touche le plateau (cl_chess_fx.lua, F.Poser), pas ici
    elseif kind == E.Illegal then
        local code = net.ReadUInt(4)
        K.Toast(ERR_TEXT[code] or C.Text.IllegalMove)
        if K.Fx then K.Fx.PlayIllegal() end
        if S then S.selected = nil S.sentAt = nil end
    elseif kind == E.End then
        local result, winner = net.ReadUInt(4), net.ReadUInt(2)
        if S then S.endResult, S.endWinner = result, winner end
        if K.Fx and K.Fx.Fin then K.Fx.Fin() end
    elseif kind == E.DrawOffer then
        local from = net.ReadUInt(2)
        K.Toast(C.Text.DrawOffered)
        if S then S.drawOfferedAt = CurTime() end
        if K.Panels then K.Panels.DrawOffered() end
    elseif kind == E.DrawAnswer then
        local accepted = net.ReadBool()
        if not accepted then K.Toast(C.Text.DrawDeclined) end
    end
end)

net.Receive(NET.Prompt, function()
    local kind = net.ReadUInt(3)
    local text = net.ReadString()
    if kind == 3 then                                    -- table a mise : confirmer avant de s'asseoir (cl_chess_arkaia.lua)
        local montant = net.ReadUInt(32)
        if K.ConfirmerMise then K.ConfirmerMise(montant, text) end
        return
    end
    K.Toast(text)
end)

-- ---------------------------------------------------------------------------
-- Envois (intentions)
-- ---------------------------------------------------------------------------
function K.SendMove(from, to, promo)
    net.Start(NET.Move)
    net.WriteUInt(from, 6)
    net.WriteUInt(to, 6)
    net.WriteUInt(promo or 0, 3)
    net.SendToServer()
end

function K.SendSimple(name)
    net.Start(name)
    net.SendToServer()
end

-- Réponse à une demande du serveur (nulle proposée, revanche...) : une intention, le serveur juge
function K.SendAnswer(kind, accept)
    net.Start(NET.Answer)
    net.WriteUInt(kind, 3)
    net.WriteBool(accept and true or false)
    net.SendToServer()
end

concommand.Add("ark_chess_invoquer", function() K.SendSimple(NET.Summon) end)
concommand.Add("ark_chess_rejoindre", function() K.SendSimple(NET.Join) end)
concommand.Add("ark_chess_renvoyer", function() K.SendSimple(NET.Dismiss) end)
concommand.Add("ark_chess_resign", function() K.SendSimple(NET.Resign) end)
concommand.Add("ark_chess_nulle", function() K.SendSimple(NET.DrawOffer) end)
concommand.Add("ark_chess_answer", function(ply, cmd, args)
    net.Start(NET.Answer)
    net.WriteUInt(ArkChess.ANSWER.Draw, 3)
    net.WriteBool(tonumber(args[1]) == 1)
    net.SendToServer()
end)
concommand.Add("ark_chess_revanche", function(ply, cmd, args)
    net.Start(NET.Answer)
    net.WriteUInt(ArkChess.ANSWER.Rematch, 3)
    net.WriteBool(args[1] ~= "0")
    net.SendToServer()
end)

