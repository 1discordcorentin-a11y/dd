-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_panique.lua
--[[-------------------------------------------------------------------------
    lp_police : bouton panique (client) — v1.4

    Déclencher (agent en service) :
      - maintenir la touche (Fin par défaut, Config.Panique.Maintien secondes) ;
        chacun peut la changer : lp_police_panique_touche <touche>  (ex. P, KP_END, F7) ;
      - menu C « Bouton panique », ou le bouton rouge de la tablette ;
      - commande lp_police_panique (à binder si on préfère un appui simple).
    Annuler sa propre alerte : menu C, tablette ou lp_police_panique_annuler.

    Chez les agents en service : son de panique, ligne dans le chat, bandeau rouge en haut
    de l'écran (indicatif, nom, distance, temps restant) et repère FIXE à la dernière
    position connue (celle du déclenchement), posé au sol. Le repère ne suit pas l'agent
    et disparaît quand on arrive sur place (Config.Panique.Arrivee) : aucun logo sur le joueur.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local CP = LPPolice.Config.Panique
local sin, floor = math.sin, math.floor

local PQ = LPPolice.PaniqueUI or {}
LPPolice.PaniqueUI = PQ
PQ.Liste = PQ.Liste or {}   -- [uid] = { n, g, m, i, pos, fin, debut }

---------------------------------------------------------------- envoi
function LPPolice.DeclencherPanique()
    net.Start("LPPolice.Panique")
        net.WriteUInt(1, 2)
    net.SendToServer()
end
function LPPolice.AnnulerPanique()
    net.Start("LPPolice.Panique")
        net.WriteUInt(2, 2)
    net.SendToServer()
end
function LPPolice.PaniqueActive()
    local lp = LocalPlayer()
    return IsValid(lp) and PQ.Liste[lp:UserID()] ~= nil
end
concommand.Add("lp_police_panique", function() LPPolice.DeclencherPanique() end)
concommand.Add("lp_police_panique_annuler", function() LPPolice.AnnulerPanique() end)

---------------------------------------------------------------- réception
local function alarme() LPPolice.JouerSon(CP.Son, CP.SonSecours, 1) end

local function libelle(e)
    local qui = string.Trim((e.g ~= "" and (e.g .. " ") or "") .. (e.n or "?"))
    return (e.i ~= "" and (e.i .. " · ") or "") .. qui .. (e.m ~= "" and (" (" .. e.m .. ")") or "")
end

LPPolice.Recu.panique = function(d)
    local t = RealTime()
    local moi = LocalPlayer():UserID()
    local termine = d.fin and PQ.Liste[d.fin]
    local vus = {}
    for _, a in ipairs(d.l or {}) do
        local e = PQ.Liste[a.u]
        if not e then e = { debut = t } PQ.Liste[a.u] = e end
        e.n, e.g, e.m, e.i = a.n or "?", a.g or "", a.m or "", a.i or ""
        e.pos = Vector(a.x or 0, a.y or 0, a.z or 0)
        e.fin = t + (a.r or 0)
        vus[a.u] = true
    end
    for u in pairs(PQ.Liste) do if not vus[u] then PQ.Liste[u] = nil end end

    if d.nouveau and PQ.Liste[d.nouveau] then
        local e = PQ.Liste[d.nouveau]
        e.debut = t
        if d.nouveau ~= moi then
            alarme()
            chat.AddText(Color(C.Rouge[1], C.Rouge[2], C.Rouge[3]), "[ALERTE PANIQUE] ", Color(243, 239, 227), libelle(e) .. " demande une assistance immédiate !")
        end
    end
    if termine and d.fin ~= moi then
        chat.AddText(Color(C.Gris[1], C.Gris[2], C.Gris[3]), "[Police] Fin de l'alerte panique de " .. libelle(termine) .. ".")
    end
end

local function distance(pos)
    local m = LocalPlayer():GetPos():Distance(pos) * 0.01905
    if m >= 1000 then return string.format("%.1f km", m / 1000) end
    return floor(m) .. " m"
end

---------------------------------------------------------------- touche maintenue
local cv = CreateClientConVar("lp_police_panique_touche", CP.ToucheDefaut or "END", true, false, "Touche à maintenir pour le bouton panique (agents) : END, P, KP_END…")
local codeTouche
local function lireTouche()
    local c = input.GetKeyCode(string.upper(string.Trim(cv:GetString())))
    if not c or c <= 0 then c = KEY_END end
    codeTouche = c
end
lireTouche()
cvars.AddChangeCallback("lp_police_panique_touche", lireTouche, "LPPolice.Panique")

function LPPolice.NomTouchePanique() return string.upper(input.GetKeyName(codeTouche) or "?") end

local maintien, declenche = 0, false
hook.Add("Think", "LPPolice.Panique", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local bas = codeTouche and input.IsKeyDown(codeTouche) and not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() == nil
    if not bas or not LPPolice.EstAgent(lp) or LPPolice.SousSerflex(lp) then
        maintien, declenche = 0, false
        return
    end
    if declenche then return end
    maintien = maintien + FrameTime()
    if maintien >= (CP.Maintien or 0.8) then
        declenche = true
        maintien = 0
        if LPPolice.PaniqueActive() then
            H.Notifier("Ton alerte panique est déjà en cours (annuler : menu C).", 1, 4)
        else
            LPPolice.DeclencherPanique()
            surface.PlaySound("buttons/button17.wav")
        end
    end
end)

---------------------------------------------------------------- dessin
hook.Add("HUDPaint", "LPPolice.Panique", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local P, LH = U.P, U.LH
    local t = RealTime()

    -- jauge de maintien de la touche
    if maintien > 0.05 then
        local f = math.Clamp(maintien / (CP.Maintien or 0.8), 0, 1)
        local w, h = S(260), S(40)
        local x, y = ScrW() / 2 - w / 2, ScrH() * 0.62
        H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Rouge, 235)
        H.Boite(x + S(4), y + S(4), (w - S(8)) * f, h - S(8), (h - S(8)) / 2, C.RougeF, 255)
        H.Icone("siren", x + S(22), y + h / 2, S(16), C.Rouge)
        H.Texte("Bouton panique · maintiens " .. LPPolice.NomTouchePanique(), P.Gras, x + S(40), y + (h - LH.Gras) / 2, C.Texte)
    end

    if not next(PQ.Liste) then return end
    -- hors service, on ne reçoit plus les mises à jour : les alertes périmées disparaissent
    for u, e in pairs(PQ.Liste) do if t > e.fin + 5 then PQ.Liste[u] = nil end end
    if not LPPolice.InfoMetier(lp) then return end
    local moi = lp:UserID()

    -- bandeaux (les plus récents en haut, 3 au plus)
    local ordre = {}
    for u, e in pairs(PQ.Liste) do ordre[#ordre + 1] = { u = u, e = e } end
    table.sort(ordre, function(a, b) return a.e.debut > b.e.debut end)
    local y = S(20)
    for i = 1, math.min(3, #ordre) do
        local u, e = ordre[i].u, ordre[i].e
        local entree = math.Clamp((t - e.debut) / 0.3, 0, 1)
        local pulse = 0.5 + 0.5 * sin(t * 7)
        local w, h = S(520), S(58)
        local x = ScrW() / 2 - w / 2
        local yy = y - S(12) * (1 - entree)
        local a = 255 * entree
        H.BoiteBord(x, yy, w, h, S(16), H.Melange(C.RougeF, { 20, 10, 12 }, 0.35), H.Melange(C.RougeF, C.Rouge, pulse), a)
        H.Rond(x + S(30), yy + h / 2, S(16) + S(3) * pulse, C.Rouge, a * (0.35 + 0.4 * pulse))
        H.Rond(x + S(30), yy + h / 2, S(14), C.Rouge, a)
        H.Icone("siren", x + S(30), yy + h / 2, S(15), C.Blanc, a)
        local restant = math.max(0, e.fin - t)
        local titre = u == moi and "TON ALERTE PANIQUE EST ACTIVE" or ("ALERTE PANIQUE" .. (e.i ~= "" and (" · " .. e.i) or ""))
        H.Texte(titre, P.Gras, x + S(56), yy + S(10), C.Texte, a)
        local sous = u == moi and "Tous les agents en service te voient · annuler : menu C ou tablette"
            or (H.Couper(string.Trim(e.g .. " " .. e.n), P.Petit, S(240)) .. " · dernière position à " .. distance(e.pos))
        H.Texte(sous, P.Petit, x + S(56), yy + S(12) + LH.Gras + S(2), C.RougeC, a)
        H.Texte(string.format("%d:%02d", floor(restant / 60), floor(restant % 60)), P.Moyen, x + w - S(18), yy + (h - LH.Moyen) / 2, C.Texte, a, 2)
        y = y + h + S(8)
    end

    -- repères fixes à la dernière position (pas le mien ; masqués une fois sur place)
    local bord = S(46)
    local ici = lp:GetPos()
    local arrivee = (CP.Arrivee or 400) ^ 2
    for u, e in pairs(PQ.Liste) do
        if u ~= moi and ici:DistToSqr(e.pos) > arrivee then
            local pos = e.pos + Vector(0, 0, 12)
            local sc = pos:ToScreen()
            local px, py = sc.x, sc.y
            local dedans = sc.visible and px > bord and px < ScrW() - bord and py > bord and py < ScrH() - bord
            if not sc.visible then px, py = ScrW() - px, ScrH() - py end
            px, py = math.Clamp(px, bord, ScrW() - bord), math.Clamp(py, bord, ScrH() - bord)
            local o = (t * 1.2) % 1
            H.Rond(px, py, S(16) + S(22) * o, C.Rouge, 150 * (1 - o))
            H.Rond(px, py, S(16), C.Rouge, 255)
            H.Icone("siren", px, py, S(15), C.Blanc)
            local lib = "Panique · " .. (e.i ~= "" and e.i or e.n) .. " · " .. distance(pos)
            local lw = H.Largeur(lib, P.Label) + S(16)
            local ly = dedans and py + S(22) or math.Clamp(py + S(22), bord, ScrH() - bord)
            H.Boite(px - lw / 2, ly, lw, LH.Label + S(8), S(6), C.Fond, 225)
            H.Texte(lib, P.Label, px, ly + S(4), C.RougeC, 255, 1)
        end
    end
end)

---------------------------------------------------------------- menu C
hook.Add("LPHud_MenuC", "LPPolice.Panique", function(items)
    if not LPPolice.EstAgent(LocalPlayer()) then return end
    local actif = LPPolice.PaniqueActive()
    table.insert(items, math.min(2, #items + 1), {
        label = actif and "Annuler l'alerte panique" or "Bouton panique",
        icone = "siren",
        fn = function()
            if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
            if actif then LPPolice.AnnulerPanique() else LPPolice.DeclencherPanique() end
        end,
    })
end)

