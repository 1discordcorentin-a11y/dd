-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_ui.lua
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

-- Interface minimale du jalon M1 : bandeau d'état + minuteur, étiquettes de sélection, messages courts.
-- L'interface complète (menus, mise, règles, fin de partie) arrive au jalon M2.
-- Le dessin n'existe que pendant la session. Géométrie sur ScrH() / 1080. Aucune allocation par image.
--
-- DOUBLURE : ARK_UI (système d'interface du serveur) est absent du banc. Quand il est présent on
-- l'utilise (couleurs, polices, cartes) ; sinon on dessine avec draw.* et des polices ArkChess_*.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local ST = ArkChess.STATE

local UIm = K.UI or {}
K.UI = UIm

local ID = "ArkChess_UI"

local function sc(v) return math.floor(v * ScrH() / 1080 + 0.5) end

local function buildFonts()
    surface.CreateFont("ArkChess_Banner", { font = "Poppins", size = sc(40), weight = 800, extended = true, antialias = true })
    surface.CreateFont("ArkChess_Timer", { font = "Chakra Petch", size = sc(54), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkChess_Small", { font = "Poppins", size = sc(24), weight = 600, extended = true, antialias = true })
    surface.CreateFont("ArkChess_Tiny", { font = "Poppins", size = sc(20), weight = 500, extended = true, antialias = true })
end
buildFonts()
hook.Add("OnScreenSizeChanged", "ArkChess_Fonts", buildFonts)

-- couleurs créées une fois
local COL = {
    gold = Color(236, 188, 70), white = Color(255, 255, 255), dim = Color(190, 198, 210), red = Color(235, 70, 70),
    bg = Color(14, 17, 24, 215), edge = Color(60, 70, 90, 255), shadow = Color(0, 0, 0, 230), green = Color(110, 220, 140),
    toast = Color(20, 24, 32, 230), bar = Color(14, 17, 24, 190),
}

local function useUI() return ARK_UI end   -- rendu par le serveur quand il existe

local function panel(x, y, w, h)
    local UI = useUI()
    if UI and UI.Panel then
        UI.Panel(x, y, w, h)
    else
        draw.RoundedBox(sc(12), x, y, w, h, COL.bg)
    end
end

local timerText, timerSec = "00:00", -1
local function timerString(remaining)
    local sec = math.ceil(remaining)
    if sec ~= timerSec then
        timerSec = sec
        timerText = string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
    end
    return timerText
end

local function sideWord(side)
    return side == 1 and C.Text.White or C.Text.Black
end

-- Texte de fin de partie
local function resultText(S)
    local name = ArkChess.RESULT_NAME[S.result] or "none"
    local fmt = C.Text.Results[name]
    if not fmt then return "" end
    if not string.find(fmt, "%s", 1, true) then return fmt end
    local subject
    if name == "resign" or name == "abandon" then
        subject = (S.winner == 1) and 2 or 1       -- celui qui perd
    else
        subject = S.winner
    end
    return string.format(fmt, "Les " .. sideWord(subject))
end

-- Ligne principale du bandeau
local function bannerText(S)
    if S.state == ST.FREE or S.state == ST.REQUEST or S.state == ST.STAKE then
        return C.Text.WaitOpponent, COL.gold
    elseif S.state == ST.DRAW then
        return C.Text.Drawing, COL.gold
    elseif S.state == ST.PLAYING then
        if K.MyTurn() then return C.Text.YourTurn, COL.gold end
        return C.Text.TheirTurn, COL.dim
    elseif S.state == ST.OVER then
        return resultText(S), COL.gold
    end
    return "", COL.white
end

local miseVal, miseTxt = -1, nil

local function paint()
    local S = K.Session
    if not S then return end
    local w, h = ScrW(), ScrH()
    local bw, bh = sc(560), sc(S.state == ST.PLAYING and 130 or 84)
    local bx, by = (w - bw) * 0.5, sc(26)
    panel(bx, by, bw, bh)
    local text, color = bannerText(S)
    local cy = by + sc(S.state == ST.PLAYING and 36 or 42)
    draw.SimpleTextOutlined(text, "ArkChess_Banner", w * 0.5, cy, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.shadow)
    if S.state == ST.PLAYING and S.hasMatch then
        local rem = K.Remaining()
        local tcol = (rem <= 10 and (math.floor(CurTime() * 2) % 2 == 0)) and COL.red or COL.white
        draw.SimpleText(timerString(rem), "ArkChess_Timer", w * 0.5, by + sc(92), tcol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if S.check then
            draw.SimpleTextOutlined(C.Text.Check, "ArkChess_Small", w * 0.5 + sc(190), by + sc(92), COL.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.shadow)
        end
    end
    -- noms et cotes Élo des deux joueurs (moi à gauche), gain / perte à la fin de la partie
    local ent = K.GetTable()
    if IsValid(ent) and (S.state == ST.PLAYING or S.state == ST.OVER) and S.seat then
        local shown = ent:GetNWBool("ArkChess_EloShown", false)
        for k, seat in ipairs({ S.seat, 3 - S.seat }) do
            local name = (seat == 1) and ent:GetName1() or ent:GetName2()
            -- le nom que CE joueur connait (inconnu, masque) : jamais celui du personnage d'office
            local qui = (seat == 1) and ent:GetSeat1Ply() or ent:GetSeat2Ply()
            if IsValid(qui) and KL_DisplayName then name = KL_DisplayName(LocalPlayer(), qui) or name end
            local elo = ent:GetNWInt("ArkChess_Elo" .. seat, -1)
            local txt = elo >= 0 and string.format(C.Text.EloLine, name, elo) or name
            local x = (k == 1) and (bx - sc(22)) or (bx + bw + sc(22))
            local al = (k == 1) and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT
            draw.SimpleTextOutlined(txt, "ArkChess_Small", x, by + sc(34), (k == 1) and COL.white or COL.dim, al, TEXT_ALIGN_CENTER, 2, COL.shadow)
            if shown then
                local d = ent:GetNWInt("ArkChess_EloD" .. seat, 0)
                local dt = (d >= 0 and "+" or "") .. d
                draw.SimpleTextOutlined(dt, "ArkChess_Banner", x, by + sc(80), d > 0 and COL.green or (d < 0 and COL.red or COL.dim), al, TEXT_ALIGN_CENTER, 2, COL.shadow)
            end
        end
    end
    -- mise en ryos de la table (sv_chess_mise.lua) : sous le bandeau, a droite
    if IsValid(ent) and ent.GetMise and K.Ryos then
        local mise = ent:GetMise()
        if mise ~= miseVal then                           -- texte refait seulement quand la mise change
            miseVal = mise
            miseTxt = mise > 0 and string.format("Mise : %s ryos · le gagnant emporte %s", K.Ryos(mise), K.Ryos(mise * 2)) or nil
        end
        if miseTxt then
            draw.SimpleText(miseTxt, "ArkChess_Tiny", bx + bw - sc(16), by + bh + sc(14), COL.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    -- couleur du joueur
    local side = K.MySide()
    if side ~= 0 and (S.state == ST.PLAYING or S.state == ST.OVER) then
        draw.SimpleText(side == 1 and C.Text.YouWhite or C.Text.YouBlack, "ArkChess_Tiny", bx + sc(16), by + bh + sc(14), COL.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    -- étiquettes du bas : sélection, case survolée, touches
    local by2 = h - sc(54)
    if S.selected and S.board then
        local ch = string.sub(S.board, S.selected + 1, S.selected + 1)
        local def = C.Pieces.Types[({ P = 1, N = 2, B = 3, R = 4, Q = 5, K = 6 })[string.upper(ch)] or 1]
        draw.SimpleTextOutlined(string.format(C.Text.SelectionLabel, def and def.name or "?"), "ArkChess_Small", w * 0.5, by2 - sc(40), COL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.shadow)
    end
    if S.hover then
        draw.SimpleTextOutlined(string.format(C.Text.SquareLabel, ArkChess.SquareName(S.hover)), "ArkChess_Tiny", w * 0.5, by2 - sc(70), COL.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.shadow)
    end
    -- barre d'aide des touches (toujours la même : on la retrouve sans la chercher)
    surface.SetFont("ArkChess_Tiny")
    local kw = surface.GetTextSize(C.Text.Keys)
    draw.RoundedBox(sc(10), (w - kw) * 0.5 - sc(18), by2 - sc(18), kw + sc(36), sc(36), COL.bar)
    draw.SimpleText(C.Text.Keys, "ArkChess_Tiny", w * 0.5, by2, COL.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    -- vue assise pendant mon tour : on dit comment viser (la souris ne vise que sur la vue plateau)
    if S.state == ST.PLAYING and K.MyTurn() and K.View and K.View.target == "seat" then
        draw.SimpleTextOutlined(C.Text.SeatHint, "ArkChess_Small", w * 0.5, by2 - sc(110), COL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.shadow)
    end
    -- messages courts
    local toasts = K.Toasts
    if toasts then
        local now = CurTime()
        local y = by + bh + sc(60)
        for i = #toasts, 1, -1 do
            local t = toasts[i]
            local age = now - t.t
            if age > 4.5 then
                table.remove(toasts, i)
            else
                local a = age > 3.8 and math.max(0, 1 - (age - 3.8) / 0.7) or 1
                COL.toast.a = 230 * a
                COL.gold.a = 255 * a
                local tw = sc(30) + #t.text * sc(11)
                draw.RoundedBox(sc(10), (w - tw) * 0.5, y, tw, sc(40), COL.toast)
                draw.SimpleText(t.text, "ArkChess_Tiny", w * 0.5, y + sc(20), COL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                COL.gold.a = 255
                y = y + sc(48)
            end
        end
    end
end

function UIm.Start()
    hook.Add("HUDPaint", ID, paint)
    if K.Panels then K.Panels.Start() end
end

function UIm.Stop()
    hook.Remove("HUDPaint", ID)
    K.Toasts = nil
    if K.Panels then K.Panels.Stop() end
end

