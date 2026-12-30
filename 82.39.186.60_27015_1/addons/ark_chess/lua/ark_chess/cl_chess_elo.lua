-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_elo.lua
-- ───────────────────────────────────────────────────────────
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
-- ───────────────────────────────────────────────────────────

-- Classement Élo mis en avant (08/11/2026, Slayn) : rangs colorés, fiche « Classement des échecs » (!echecs, !elo,
-- !classement ou une touche du menu des binds), cotes et rangs au-dessus des tables en cours, annonces des résultats.
-- Tout est calculé par le serveur (sv_chess_elo.lua) : ce fichier n'affiche que ce qu'il reçoit.

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(255, 255, 255, 8), Color(255, 255, 255, 6) }

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client

local EC = K.Elo or {}
K.Elo = EC

-- Mêmes seuils que E.RANGS (sv_chess_elo.lua)
EC.RANGS = {
    { min = 1700, nom = "Grand Maître", col = Color(255, 96, 64) },
    { min = 1500, nom = "Maître",       col = Color(242, 196, 70) },
    { min = 1300, nom = "Expert",       col = Color(186, 120, 255) },
    { min = 1100, nom = "Confirmé",     col = Color(86, 168, 255) },
    { min = 900,  nom = "Apprenti",     col = Color(96, 204, 128) },
    { min = -1,   nom = "Novice",       col = Color(172, 176, 186) },
}
function EC.Rang(elo)
    for _, r in ipairs(EC.RANGS) do if (elo or 0) >= r.min then return r end end
    return EC.RANGS[#EC.RANGS]
end

local OR, BLANC, GRIS, VERT, ROUGE = Color(242, 196, 70), Color(235, 238, 244), Color(150, 156, 170), Color(96, 214, 128), Color(236, 92, 84)

-- ── Fiche « Classement des échecs » ─────────────────────────────────────────

local function UI()
    local u = ARK_UI
    if u and u.Frame and u.F and u.S then return u end
    return nil
end

local function pct(a, b) return b > 0 and math.floor(a * 100 / b + 0.5) or 0 end

function EC.Afficher(f)
    local U = UI()
    if not U then
        if f.moi then chat.AddText(OR, "[Échecs] ", BLANC, string.format("Ta cote : %d (%s), %de sur %d.", f.moi.elo, EC.Rang(f.moi.elo).nom, f.moi.place, f.total)) end
        return
    end
    if IsValid(EC.panneau) then EC.panneau:Remove() end
    local fr = U.Frame({ title = "Classement des échecs", sub = "Ton rang et les meilleurs joueurs du serveur", w = 940, h = 640, accent = U.GOLD,
        onClose = function() EC.panneau = nil end })
    if not IsValid(fr) then return end
    EC.panneau = fr
    local body = vgui.Create("DPanel", fr.Body)
    body:Dock(FILL)
    local fB, fN = U.F("Body"), U.F("Num")
    body.Paint = function(_, w, h)
        local m = U.S(16)
        local cw = math.floor(w * 0.36)
        -- carte du joueur
        draw.RoundedBox(U.S(10), 0, 0, cw, h, _CP[1])
        local y = m
        draw.SimpleText("TA COTE", fB, cw * 0.5, y, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + U.S(30)
        if f.moi then
            local r = EC.Rang(f.moi.elo)
            draw.SimpleText(tostring(f.moi.elo), fN, cw * 0.5, y, r.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + U.S(48)
            draw.SimpleText(r.nom, fB, cw * 0.5, y, r.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + U.S(28)
            draw.SimpleText(string.format("%de sur %d joueurs classés", f.moi.place, f.total), fB, cw * 0.5, y, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + U.S(46)
            local mo = f.moi
            local serie = mo.streak > 0 and string.format("%d victoire%s", mo.streak, mo.streak > 1 and "s" or "")
                or (mo.streak < 0 and string.format("%d défaite%s", -mo.streak, mo.streak < -1 and "s" or "") or "—")
            local lignes = {
                { "Parties", tostring(mo.games) },
                { "Victoires", string.format("%d  (%d %%)", mo.wins, pct(mo.wins, mo.games)) },
                { "Nulles", tostring(mo.draws) },
                { "Défaites", tostring(mo.losses) },
                { "Record", tostring(mo.peak) },
                { "Série en cours", serie },
                { "Meilleure série", tostring(mo.best) },
            }
            for _, l in ipairs(lignes) do
                draw.SimpleText(l[1], fB, m, y, GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(l[2], fB, cw - m, y, BLANC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                y = y + U.S(30)
            end
        else
            draw.SimpleText("Pas encore classé", fB, cw * 0.5, y + U.S(20), BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("Joue une partie classée pour entrer au classement.", fB, cw * 0.5, y + U.S(56), GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        -- top 10
        local x0 = cw + U.S(24)
        draw.SimpleText("MEILLEURS JOUEURS", fB, x0, m, GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if #f.top == 0 then
            draw.SimpleText("Personne n'est encore classé.", fB, x0, m + U.S(40), BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            return
        end
        local lh = U.S(50)
        for i, r in ipairs(f.top) do
            local yy = m + U.S(36) + (i - 1) * lh
            local rg = EC.Rang(r.elo)
            if i % 2 == 1 then draw.RoundedBox(U.S(6), x0 - U.S(8), yy - U.S(6), w - x0 + U.S(8), lh - U.S(4), _CP[2]) end
            draw.SimpleText(tostring(i), fN, x0 + U.S(18), yy - U.S(2), i == 1 and OR or GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(r.name ~= "" and r.name or "?", fB, x0 + U.S(52), yy, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(string.format("%s · %d parties · %d %% de victoires", rg.nom, r.games, pct(r.wins, r.games)), fB, x0 + U.S(52), yy + U.S(20), rg.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(tostring(r.elo), fN, w - U.S(10), yy - U.S(2), rg.col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
end

net.Receive("Ark_Chess_EloFiche", function()
    local f = { top = {} }
    if net.ReadBool() then
        f.moi = { elo = net.ReadUInt(16), games = net.ReadUInt(16), wins = net.ReadUInt(16), losses = net.ReadUInt(16), draws = net.ReadUInt(16),
            peak = net.ReadUInt(16), streak = net.ReadInt(12), best = net.ReadUInt(11), place = net.ReadUInt(16) }
    end
    f.total = net.ReadUInt(16)
    for i = 1, net.ReadUInt(6) do
        f.top[i] = { name = net.ReadString(), elo = net.ReadUInt(16), games = net.ReadUInt(16), wins = net.ReadUInt(16) }
    end
    EC.Afficher(f)
end)

-- ── Annonces ────────────────────────────────────────────────────────────────

local function decode(v)
    v = math.abs(v)
    return math.floor(v / 1000), (v % 1000) - 500
end
local function ecart(d) return (d >= 0 and "+" or "") .. d end

net.Receive("Ark_Chess_EloAnnonce", function()
    local typ, a, b, va, vb = net.ReadUInt(3), net.ReadString(), net.ReadString(), net.ReadInt(32), net.ReadInt(32)
    if typ == 1 then
        local ea, da = decode(va)
        local eb, db = decode(vb)
        if vb < 0 then
            chat.AddText(OR, "[Échecs] ", BLANC, a, GRIS, " bat ", BLANC, b, GRIS, "  ·  ",
                EC.Rang(ea).col, tostring(ea), VERT, " (" .. ecart(da) .. ")", GRIS, " / ", EC.Rang(eb).col, tostring(eb), ROUGE, " (" .. ecart(db) .. ")")
        else
            chat.AddText(OR, "[Échecs] ", BLANC, a, GRIS, " et ", BLANC, b, GRIS, " font nulle  ·  ",
                EC.Rang(ea).col, tostring(ea), GRIS, " (" .. ecart(da) .. ") / ", EC.Rang(eb).col, tostring(eb), GRIS, " (" .. ecart(db) .. ")")
        end
    elseif typ == 2 then
        chat.AddText(OR, "[Échecs] ", BLANC, a, OR, " prend la tête du classement des échecs", GRIS, " (" .. va .. ") !")
    elseif typ == 3 then
        local r = EC.Rang(va)
        chat.AddText(OR, "[Échecs] ", BLANC, a, GRIS, " atteint le rang ", r.col, b, GRIS, " (" .. va .. ").")
    end
end)

-- ── Cotes au-dessus des tables en cours ─────────────────────────────────────

surface.CreateFont("ArkChessElo3D", { font = "Roboto", size = 44, weight = 800, extended = true })
surface.CreateFont("ArkChessElo3DPetit", { font = "Roboto", size = 30, weight = 600, extended = true })

local function nomVu(ent, seat)
    local nom, qui
    if seat == 1 then
        nom = ent.GetName1 and ent:GetName1()
        qui = ent.GetSeat1Ply and ent:GetSeat1Ply()
    else
        nom = ent.GetName2 and ent:GetName2()
        qui = ent.GetSeat2Ply and ent:GetSeat2Ply()
    end
    if IsValid(qui) and KL_DisplayName then nom = KL_DisplayName(LocalPlayer(), qui) or nom end
    return (nom and nom ~= "") and nom or nil
end

local function dessinerTable(ent, oeil)
    local n1, n2 = nomVu(ent, 1), nomVu(ent, 2)
    if not n1 and not n2 then return end
    local pos = ent:LocalToWorld(Vector(0, 0, (ent:OBBMaxs().z or 30) + 34))
    local ang = Angle(0, (oeil - pos):Angle().y + 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        local function ligne(nom, seat, y)
            if not nom then return end
            local e = ent:GetNWInt("ArkChess_Elo" .. seat, -1)
            local r = e >= 0 and EC.Rang(e) or nil
            draw.SimpleTextOutlined(nom, "ArkChessElo3D", 0, y, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200))
            if r then
                draw.SimpleTextOutlined(string.format("%d · %s", e, r.nom), "ArkChessElo3DPetit", 0, y + 38, r.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200))
            end
        end
        ligne(n1, 1, -150)
        if n1 and n2 then draw.SimpleTextOutlined("contre", "ArkChessElo3DPetit", 0, -74, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200)) end
        ligne(n2, 2, -30)
    cam.End3D2D()
end

local liste, prochaine = {}, 0
hook.Add("PostDrawTranslucentRenderables", "ArkChess_Elo3D", function(depth, sky)
    if depth or sky then return end
    local now = RealTime()
    if now > prochaine then
        prochaine = now + 1
        liste = ents.FindByClass("ark_chess_table")
    end
    local oeil = EyePos()
    for _, ent in ipairs(liste) do
        if IsValid(ent) and ent:GetPos():DistToSqr(oeil) < 700 * 700 then
            local ok, err = pcall(dessinerTable, ent, oeil)
            if not ok then
                hook.Remove("PostDrawTranslucentRenderables", "ArkChess_Elo3D")   -- jamais une erreur a chaque image
                ErrorNoHalt("[ark_chess] cotes 3D desactivees : " .. tostring(err) .. "\n")
                return
            end
        end
    end
end)

-- ── Touche du menu des binds ────────────────────────────────────────────────

local function Declarer()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
        if b.id == "chess_classement" then return true end
    end
    table.insert(ARK_KEYBINDINGS.Binds, {
        id = "chess_classement", name = "Ouvrir le classement des échecs", default = "", cmd = "ark_chess_classement",
    })
    hook.Run("ARK_KeybindsChanged")
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not Declarer() then hook.Add("InitPostEntity", "ArkChess_ToucheClassement", function() Declarer() end) end

